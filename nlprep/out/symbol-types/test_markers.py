#!/usr/bin/env python3
"""Three candidate markers seen in the uncovered sample, tested one by one.

The 24-symbol sample showed only three shapes that state a type and are not one of
the retired patterns:

  M1  there is/are/exists (a|an) T X        "there exists a constant X such that"
  M2  let X denote (any|a|an|the) T         "let X denote any Artin local A-algebra"
  M3  some T X                              "for some divisor X"

Each is listed with a seeded sample of its matches so a person can look for the
one counterexample that kills it.

    python3 test_markers.py /tmp/sel100 --per 12
"""
import argparse
import json
import os
import random
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import scan_symbols as S  # noqa: E402

T = r"((?:[A-Za-z][A-Za-z\-]*\s+){0,5}[A-Za-z][A-Za-z\-]*)"
MARKERS = {
    "M1_there_exists": (re.compile(
        r"\bthere\s+(?:is|are|exists?)\s+(?:a|an|the)\s+" + T + r"\s+(MATH\d+)", re.I),
        2, 1),   # 第 2 组是符号，第 1 组是类型
    "M2_let_denote_any": (re.compile(
        r"\blet\s+(MATH\d+)\s+denote\s+(?:any|a|an|the)\s+" + T, re.I),
        1, 2),
    "M3_some": (re.compile(r"\bsome\s+" + T + r"\s+(MATH\d+)\b", re.I), 2, 1),
}


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("root")
    ap.add_argument("--per", type=int, default=12)
    ap.add_argument("--seed", type=int, default=20261202)
    ap.add_argument("--out", default="out/symbol-types")
    a = ap.parse_args(argv)
    os.makedirs(a.out, exist_ok=True)

    if os.path.exists(os.path.join(a.root, "sentences.jsonl")):
        targets = [(os.path.basename(a.root.rstrip("/")), a.root)]
    else:
        targets = [(d, os.path.join(a.root, d)) for d in sorted(os.listdir(a.root))
                   if os.path.isdir(os.path.join(a.root, d))]
    sents = []
    for pid, run in targets:
        for s in S.load_jsonl(os.path.join(run, "sentences.jsonl")):
            sents.append((pid, s.get("sid"), s.get("text") or ""))

    rng = random.Random(a.seed)
    report = {}
    for name, (pat, sym_group, phrase_group) in MARKERS.items():
        hits = []
        for pid, sid, text in sents:
            for m in pat.finditer(text):
                sym = (m.group(sym_group) or "").strip()
                phrase = (m.group(phrase_group) or "").strip()
                if not sym.startswith("MATH"):
                    continue
                hits.append({"paper": pid, "sid": sid, "sym": sym,
                             "phrase": phrase, "text": text})
        rng.shuffle(hits)
        pick = hits[:a.per]
        report[name] = {"total": len(hits), "sample": pick}
        print("=== %s：命中 %d 次" % (name, len(hits)))
        for h in pick:
            print("   %-10s %-8s 类型=%-30s | %s"
                  % (h["sym"], h["sid"], h["phrase"][:30], h["text"][:100]))
        print()

    # M1 里符号和短语的位置：确认短语紧邻符号，没有被别的词隔开
    json.dump(report, open(os.path.join(a.out, "marker-tests.json"), "w",
                           encoding="utf-8"), ensure_ascii=False, indent=1)
    return 0


if __name__ == "__main__":
    sys.exit(main())
