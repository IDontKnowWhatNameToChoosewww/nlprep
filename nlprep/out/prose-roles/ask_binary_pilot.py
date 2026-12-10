#!/usr/bin/env python3
"""Binary: does this sentence state mathematical content at all?

Six-way role assignment flipped on nine of forty-nine sentences, but every flip
stayed inside the mathematical roles -- between claim, proof step and narrative
about mathematics -- and none crossed from mathematical to non-mathematical.  So
the question worth asking may be the coarse one, with the restatement as the
evidence that the answer is not a guess.

    python3 ask_binary_pilot.py --run DIR --section SEC --tag b1
"""
import argparse
import gzip
import json
import os
import re
import sys
import time
import urllib.request

sys.path.insert(0, "/home/roger/gted/nlprep/scripts")
import pending_names  # noqa: E402

SYSTEM = """You are given sentences from a mathematics paper. For each one, answer a
single yes/no question:

    Does this sentence state mathematical content that could be written as a
    formal statement on its own?

Answer yes if the sentence says something about mathematical objects -- a
definition, a hypothesis, a bound, an identity, an existence or uniqueness claim,
a convergence, a counterexample. A yes answer must be accompanied by a restatement
of that content as a formal statement: objects, any condition, and the assertion.

Answer no if the sentence does not state mathematical content: motivation,
overview of the paper, comparison with other work, a pointer to where something is
proved, a remark about exposition, or a purely organisational sentence.

Rules:
1. A sentence that is a step inside a proof still gets yes if it states a
   mathematical fact; being a step does not make it no.
2. Restatement must use the mathematics of the sentence, not a summary of it.
   If you cannot restate it, answer no.
3. One entry per sentence, same ids, same order.

Answer as JSON: {"items": [{"sid": "...", "math": true, "restate": ""}]}"""

DECL_JUMP = None


def load_gz_jsonl(path):
    with gzip.open(path, "rt", encoding="utf-8") as fh:
        return [json.loads(l) for l in fh if l.strip()]


def expand(text, fmap):
    def sub(m):
        f = fmap.get(m.group(0))
        if not f:
            return m.group(0)
        if m.group(0).startswith("REF"):
            tgt = f.get("ref_target") or f.get("label")
            return "[%s]" % (tgt or f.get("raw") or m.group(0))
        return "$%s$" % (f.get("expanded") or f.get("raw") or m.group(0))
    return re.sub(r"\b(?:MATH|REF)\d+\b", sub, text or "")


def ask(cfg, user, timeout=900):
    url = cfg["base"].rstrip("/") + "/chat/completions"
    payload = {"model": cfg["model"], "temperature": 0, "max_tokens": 8000,
               "messages": [{"role": "system", "content": SYSTEM},
                            {"role": "user", "content": user}]}
    req = urllib.request.Request(
        url, data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json",
                 "Authorization": "Bearer " + cfg["key"]})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        out = json.loads(r.read().decode())
    text = (out.get("choices") or [{}])[0].get("message", {}).get("content", "")
    for cand in (text,
                 (re.search(r"\{.*\}", text, re.S) or
                  type("x", (), {"group": lambda *_: ""})()).group(0)):
        try:
            return json.loads(cand).get("items") or []
        except Exception:  # noqa: BLE001
            continue
    return []


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    ap.add_argument("--section", required=True)
    ap.add_argument("--tag", required=True)
    ap.add_argument("--batch", type=int, default=15)
    ap.add_argument("--out", default="/home/roger/gted/nlprep/out/prose-roles")
    ap.add_argument("--model", default="")
    a = ap.parse_args()

    sents = load_gz_jsonl(os.path.join(a.run, "sentences.jsonl.gz"))
    forms = json.load(gzip.open(os.path.join(a.run, "formulas.json.gz"),
                                "rt", encoding="utf-8"))
    fmap = {f["id"]: f for f in forms if f.get("id")}

    pick = [s for s in sents
            if (s.get("section") or "") == a.section
            and (s.get("env") or "") == "prose"]
    print("节 %r：%d 句" % (a.section, len(pick)))

    cfg = pending_names.backend_config()
    if a.model:
        cfg["model"] = a.model

    got = {}
    for i in range(0, len(pick), a.batch):
        part = pick[i:i + a.batch]
        body = "\n".join("%s | %s" % (s["sid"], expand(s.get("text"), fmap))
                         for s in part)
        user = "Sentences as '<sid> | text':\n\n%s" % body
        items = ask(cfg, user)
        for it in items:
            got[str(it.get("sid"))] = it
        print("  批次 %d–%d：%d 条（累计 %d）"
              % (i + 1, i + len(part), len(items), len(got)), flush=True)
        time.sleep(1)

    os.makedirs(a.out, exist_ok=True)
    path = os.path.join(a.out, "binary-%s.jsonl" % a.tag)
    with open(path, "w", encoding="utf-8") as fh:
        for s in pick:
            it = got.get(s["sid"]) or {}
            val = it.get("math")
            if isinstance(val, str):
                val = val.strip().lower() in ("true", "yes", "1")
            fh.write(json.dumps({
                "sid": s["sid"], "unit": s.get("unit"),
                "math": val, "restate": it.get("restate"),
                "speech_act": s.get("speech_act"), "text": s.get("text"),
            }, ensure_ascii=False) + "\n")
    rows = [json.loads(l) for l in open(path, encoding="utf-8")]
    yes = sum(1 for r in rows if r["math"] is True)
    print("yes %d / %d → %s" % (yes, len(rows), path))
    return 0


if __name__ == "__main__":
    sys.exit(main())
