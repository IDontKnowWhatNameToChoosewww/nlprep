#!/usr/bin/env python3
"""Ask the model for the S5 labels, concurrently and with a checkpoint per batch.

    python3 s5_ask2.py --items s5_items.json --answers s5_answers.json --workers 8

Answers are appended to the answers file after every batch, so a kill loses at most
one batch; a re-run asks only what is still open.
"""
import argparse
import concurrent.futures as cf
import hashlib
import json
import os
import sys
import threading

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
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--backend", default=None)
    ap.add_argument("--model", default=None)
    a = ap.parse_args(argv)
    doc = json.load(open(os.path.join(HERE, a.items), encoding="utf-8"))
    items = []
    for rows in doc["items"].values():
        for it in rows:
            it["id"] = key(it)
            items.append(it)
    path = os.path.join(HERE, a.answers)
    answers = {}
    if os.path.exists(path):
        answers = {x["id"]: x["role"]
                   for x in json.load(open(path, encoding="utf-8"))["answers"]}
    todo = [it for it in items if it["id"] not in answers]
    cfg = P.backend_config(a.backend)
    if a.model:
        cfg["model"] = a.model
    print("backend %s model %s | %d open of %d"
          % (cfg["backend"], cfg["model"], len(todo), len(items)), flush=True)
    lock = threading.Lock()

    def save():
        tmp = path + ".tmp"
        json.dump({"answers": [{"id": k, "role": v}
                               for k, v in sorted(answers.items())]},
                  open(tmp, "w", encoding="utf-8"), ensure_ascii=False)
        os.replace(tmp, path)

    def ask(block):
        text = PROMPT + "\n" + "\n".join(
            json.dumps({"id": it["id"], "text": it["text"]}, ensure_ascii=False)
            for it in block)
        try:
            got = P._json_from(P.call_model(cfg, text, timeout=240)) or {}
        except Exception as exc:                        # noqa: BLE001
            return block, "error %r" % (exc,)
        out = {}
        for ans in got.get("answers") or []:
            if str(ans.get("role")) in ROLES:
                out[ans["id"]] = ans["role"]
        return block, out

    blocks = [todo[i:i + BATCH] for i in range(0, len(todo), BATCH)]
    done = 0
    with cf.ThreadPoolExecutor(max_workers=a.workers) as pool:
        futs = [pool.submit(ask, b) for b in blocks]
        for fut in cf.as_completed(futs):
            block, out = fut.result()
            if isinstance(out, str):
                print("  batch failed:", out, flush=True)
                continue
            with lock:
                answers.update(out)
                done += 1
                if done % 5 == 0 or done == len(blocks):
                    save()
                    print("  %d/%d batches, %d answers"
                          % (done, len(blocks), len(answers)), flush=True)
    with lock:
        save()
    print("answers ->", path, len(answers), "of", len(items))


if __name__ == "__main__":
    sys.exit(main())
