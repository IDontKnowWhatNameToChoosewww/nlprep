#!/usr/bin/env python3
"""Ask the model for the role of each S5 sample sentence.

    python3 s5_ask.py --items s5_items.json --answers s5_answers.json [--limit N]

Fixed prompt, one batch of 12 items, answers {"answers":[{"id":..,"role":..}]}.  The
answer options are the role set, so an "other"/"abstain" answer counts as the marker
being wrong on that sentence.
"""
import argparse
import hashlib
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, os.path.join(GTED, "nlprep", "scripts"))
import pending_names as P  # noqa: E402

ROLES = ["premise", "conclusion", "continuation", "definition", "leadin",
         "other", "abstain"]
BATCH = 12
PROMPT = """You label one sentence of a mathematical statement.
Options: premise (introduces an object/assumption: Let/Assume/Fix/Given...),
conclusion (the claim or an inference: Then/Hence/It follows/We conclude),
continuation (an additional claim: Moreover/Further/In particular),
definition (defines the term: We say X is.../X is called...),
leadin (a bare announcement "Then the following hold:"), other, abstain.
Answer every id in JSON: {"answers":[{"id":"<id>","role":"<option>"}]}.
Use only those options.
items:"""


def key(it):
    return hashlib.sha1((it["marker"] + "|" + it["paper"] + "|" + it["sid"] +
                         "|" + it["text"]).encode("utf-8")).hexdigest()[:16]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--items", default="s5_items.json")
    ap.add_argument("--answers", default="s5_answers.json")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--backend", default=None)
    ap.add_argument("--model", default=None)
    a = ap.parse_args(argv)
    doc = json.load(open(os.path.join(HERE, a.items), encoding="utf-8"))
    pending = []
    for marker, rows in doc["items"].items():
        for it in rows:
            it["id"] = key(it)
            pending.append(it)
    if a.limit:
        pending = pending[:a.limit]
    ans_path = os.path.join(HERE, a.answers)
    answers = {}
    if os.path.exists(ans_path):
        answers = {x["id"]: x["role"]
                   for x in json.load(open(ans_path, encoding="utf-8"))["answers"]}
    todo = [it for it in pending if it["id"] not in answers]
    cfg = P.backend_config(a.backend)
    if a.model:
        cfg["model"] = a.model
    print("backend %s model %s | %d open" % (cfg["backend"], cfg["model"],
                                             len(todo)))
    for start in range(0, len(todo), BATCH):
        block = todo[start:start + BATCH]
        text = PROMPT + "\n" + "\n".join(
            json.dumps({"id": it["id"], "text": it["text"]}, ensure_ascii=False)
            for it in block)
        try:
            got = P._json_from(P.call_model(cfg, text, timeout=240)) or {}
        except Exception as exc:                        # noqa: BLE001
            print("  block %d failed: %r" % (start // BATCH, exc))
            continue
        for ans in got.get("answers") or []:
            if str(ans.get("role")) in ROLES:
                answers[ans["id"]] = ans["role"]
        print("  block %d/%d: %d answered" % (start // BATCH + 1,
                                              (len(todo) + BATCH - 1) // BATCH,
                                              len(answers)))
    json.dump({"answers": [{"id": k, "role": v} for k, v in answers.items()]},
              open(ans_path, "w", encoding="utf-8"), ensure_ascii=False,
              indent=1)
    print("answers ->", ans_path, len(answers))


if __name__ == "__main__":
    sys.exit(main())
