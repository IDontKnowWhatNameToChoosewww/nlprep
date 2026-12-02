#!/usr/bin/env python3
"""Reliable symbol introductions only: a curated pattern list, no corpus mining.

The four ad-hoc patterns of scan_symbols.py covered 40% of symbols at about three
quarters precision.  This version instead enumerates the phrasings that, in
mathematical writing, have one reading -- "denote by X", "we write X for",
"let X be a", "X is called a", "X :=", "we call X a", "define X to be a" and their
close variants -- and accepts only those.  The list lives in
symbol_intro_patterns.json so it can be extended without touching code.

Coverage will be lower and precision should be near one.  Report both, with a
sample for eyeballing.

    python3 reliable_symbols.py /tmp/sel100 --out out/symbol-types/reliable
"""
import argparse
import collections
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import scan_symbols as S  # noqa: E402

PATTERNS = os.path.join(HERE, "symbol_intro_patterns.json")


def load_patterns():
    spec = json.load(open(PATTERNS, encoding="utf-8"))
    out = []
    for group in spec["trusted_groups"]:
        for pat in spec["groups"].get(group, []):
            # 模板里的 MATHn 换成具体 id
            # 句首大写（「Let X denote」）必须也算；否则只认小写的 let，漏掉一大半
            out.append((group, re.compile(pat.replace("MATHn", r"MATH\d+"),
                                          re.IGNORECASE)))
    return out


CUT_AT_SYMBOL = re.compile(r"(?:MATH|REF)\d+")
TAIL_JUNK = re.compile(
    r"\s+(?:and|or|of|on|over|at|in|with|for|to|by|from|under|the|a|an|"
    r"such|which|where|whose|satisfying|that|is|are|be|was|were)$")
TRAILING_FRAGMENT = re.compile(r"\s+[A-Za-z]$")


CLAUSE = re.compile(
    r"\s+(?:equipped\s+with|such\s+that|which|where|whose|satisfying|"
    r"induced\s+by|generated\s+by|obtained\s+by|defined\s+by|given\s+by|"
    r"constructed\s+in|arising\s+in|appearing\s+in|as\s+in|with\s+respect\s+to)\b")


def clean_phrase(phrase):
    """Cut what a pattern cannot see: clauses, placeholders, dangling words."""
    p = (phrase or "").strip()
    p = p.split("(")[0].strip()                # 「set of convex bodies (compact …)」去掉括号内
    p = CLAUSE.split(p)[0].strip()             # 「variety equipped with …」截到从句词
    p = CUT_AT_SYMBOL.split(p)[0].strip()      # 「… MATH3401-divisible」截到占位符前
    for _ in range(6):
        new = TAIL_JUNK.sub("", p).strip()
        new = TRAILING_FRAGMENT.sub("", new).strip()   # 被截断的单字母
        if new == p:
            break
        p = new
    if len(p.split()) > 8:                     # 太长，说明越过了类型短语
        p = " ".join(p.split()[:6])
    return p


def find_intro(text, fid, patterns):
    """Only the patterns that mention *this* symbol."""
    for group, pat in patterns:
        for m in pat.finditer(text):
            if m.group(0).find(fid) < 0:
                continue
            phrase = ""
            if m.groups():
                phrase = clean_phrase(m.group(1))
            return group, phrase
    return None


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("root")
    ap.add_argument("--out", default="out/symbol-types/reliable")
    ap.add_argument("--examples", type=int, default=30)
    a = ap.parse_args(argv)
    os.makedirs(a.out, exist_ok=True)
    patterns = load_patterns()

    if os.path.exists(os.path.join(a.root, "sentences.jsonl")):
        targets = [(os.path.basename(a.root.rstrip("/")), a.root)]
    else:
        targets = [(d, os.path.join(a.root, d)) for d in sorted(os.listdir(a.root))
                   if os.path.isdir(os.path.join(a.root, d))]

    rows, all_occ = [], []
    for pid, run in targets:
        fm = S.formula_map(run)
        sents = S.load_jsonl(os.path.join(run, "sentences.jsonl"))
        occ, order = [], 0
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
                got = find_intro(text, fid, patterns)
                occ.append({"order": order, "sym": exp, "sid": s.get("sid"),
                            "intro": got[0] if got else None,
                            "phrase": got[1] if got else "",
                            "text": text, "paper": pid})
        if not occ:
            continue
        first, intro_before = {}, {}
        for o in occ:
            first.setdefault(o["sym"], o)
            if o["intro"]:
                intro_before.setdefault(o["sym"], o)
        rows.append({"paper": pid, "symbols": len(first),
                     "introduced": len(intro_before),
                     "by_group": dict(collections.Counter(
                         o["intro"] for o in occ if o["intro"]))})
        all_occ.extend(occ)

    total_sym = sum(r["symbols"] for r in rows)
    total_intro = sum(r["introduced"] for r in rows)
    groups = collections.Counter(o["intro"] for o in all_occ if o["intro"])
    print("论文 %d 篇，不同符号 %d 个" % (len(rows), total_sym))
    print("有可靠引入： %d / %d = %.1f%%"
          % (total_intro, total_sym, 100.0 * total_intro / max(total_sym, 1)))
    print("引入方式：", dict(groups.most_common()))
    print()
    print("%-14s %6s %8s %7s" % ("paper", "符号", "可靠引入", "覆盖率"))
    for r in rows[:12]:
        print("%-14s %6d %8d %6.1f%%"
              % (r["paper"], r["symbols"], r["introduced"],
                 100.0 * r["introduced"] / max(r["symbols"], 1)))

    os.makedirs(a.out, exist_ok=True)
    json.dump({"rows": rows, "total": {"papers": len(rows), "symbols": total_sym,
                                       "introduced": total_intro,
                                       "by_group": dict(groups)}},
              open(os.path.join(a.out, "summary.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    with open(os.path.join(a.out, "intros.jsonl"), "w", encoding="utf-8") as fh:
        for o in all_occ:
            if o["intro"]:
                fh.write(json.dumps(o, ensure_ascii=False) + "\n")

    good = [o for o in all_occ if o["intro"]]
    print()
    print("=== 抽 %d 条可靠引入" % a.examples)
    step = max(1, len(good) // max(a.examples, 1))
    for o in good[::step][:a.examples]:
        print("  %-14s %-10s %-12s 类型=%-26s | %s"
              % (o["intro"], o["sym"][:10], o["sid"], (o["phrase"] or "—")[:26],
                 o["text"][:80]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
