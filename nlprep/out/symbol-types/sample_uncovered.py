#!/usr/bin/env python3
"""Which sentence shapes introduce a symbol, for symbols no rule currently covers?

The reliable layer was retired, so every symbol is uncovered.  This samples first
occurrences and asks one question per sample: what shape does the sentence that
introduces this symbol have?  Anything already covered by a retired pattern is
marked as such; what remains is the candidate list for a new marker.

Sampling is seeded and spread over papers so it is not all from one article.

    python3 sample_uncovered.py /tmp/sel100 --n 30 --seed 20261202
"""
import argparse
import collections
import json
import os
import random
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import scan_symbols as S  # noqa: E402

# 已经试过、被踢掉的引入说法，用来把"已知形状"和"新形状"分开
KNOWN = [
    ("denote_write", re.compile(r"\b(?:denote[sd]?|write[s]?|written|notation|abbreviate)\b", re.I)),
    ("let_be", re.compile(r"\b(?:let|suppose|assume|take|fix|choose|consider)\b", re.I)),
    ("call_define", re.compile(r"\b(?:call|called|define|defined|refer|say|shorthand)\b", re.I)),
    ("assign", re.compile(r":=|\\coloneqq|\\triangleq|\bset\b|\bput\b", re.I)),
    ("context_is", re.compile(r"\b(?:where|here|throughout|from now on)\b", re.I)),
    ("is_a", re.compile(r"\b(?:is|are)\s+(?:a|an|the)\b", re.I)),
]


def shapes(text):
    return [name for name, pat in KNOWN if pat.search(text)]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("root")
    ap.add_argument("--n", type=int, default=30)
    ap.add_argument("--seed", type=int, default=20261202)
    ap.add_argument("--out", default="out/symbol-types")
    a = ap.parse_args(argv)
    os.makedirs(a.out, exist_ok=True)

    if os.path.exists(os.path.join(a.root, "sentences.jsonl")):
        targets = [(os.path.basename(a.root.rstrip("/")), a.root)]
    else:
        targets = [(d, os.path.join(a.root, d)) for d in sorted(os.listdir(a.root))
                   if os.path.isdir(os.path.join(a.root, d))]

    per_paper = []
    for pid, run in targets:
        fm = S.formula_map(run)
        sents = S.load_jsonl(os.path.join(run, "sentences.jsonl"))
        first, order = {}, 0
        for s in sents:
            text = s.get("text") or ""
            for fid in (s.get("formulas") or []):
                f = fm.get(fid)
                if not f:
                    continue
                exp = (f.get("expanded") or "").strip()
                if not S.SYMBOL.match(exp):
                    continue
                order += 1
                if exp in first:
                    continue
                first[exp] = {"paper": pid, "sym": exp, "sid": s.get("sid"),
                              "order": order, "text": text,
                              "env": s.get("env"), "shapes": shapes(text)}
        per_paper.extend(first.values())

    rng = random.Random(a.seed)
    # 每篇最多抽 2 条，避免一篇占满
    by_paper = collections.defaultdict(list)
    for o in per_paper:
        by_paper[o["paper"]].append(o)
    pool = []
    for pid, lst in by_paper.items():
        rng.shuffle(lst)
        pool.extend(lst[:2])
    rng.shuffle(pool)
    pick = pool[:a.n]

    print("首现符号 %d 个，抽 %d 个" % (len(per_paper), len(pick)))
    print()
    for i, o in enumerate(pick, 1):
        tag = ",".join(o["shapes"]) or "（无已知标记）"
        print("%2d. [%s] %s | %s" % (i, o["paper"], o["sym"], tag))
        print("    %s" % o["text"][:240])
        print()

    counts = collections.Counter()
    for o in per_paper:
        counts[",".join(o["shapes"]) or "none"] += 1
    print("=== 全库首现句的形状分布（%d 个符号）" % len(per_paper))
    for k, v in counts.most_common(12):
        print("  %-40s %5d  %5.1f%%" % (k, v, 100.0 * v / len(per_paper)))

    json.dump(pick, open(os.path.join(a.out, "uncovered-sample.json"), "w",
                         encoding="utf-8"), ensure_ascii=False, indent=1)
    return 0


if __name__ == "__main__":
    sys.exit(main())
