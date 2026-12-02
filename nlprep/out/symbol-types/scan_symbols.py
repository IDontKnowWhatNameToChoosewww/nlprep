#!/usr/bin/env python3
"""How often does the text say what type a symbol is?

Step 1-3 of the survey described in the session: find every formula that is a
single symbol, group the occurrences, look for a phrase that gives its type
("a reductive group MATH1", "Let MATH5 be a sheaf", "MATH5, a variety,", "denote
by MATH5"), and report the share of symbols that get one.

Everything here is formal: no model, no judgement about whether the phrase is
really a type.  A phrase that the patterns pick up wrongly is a false positive
that the later steps will surface; the point of this run is the coverage number.

    python3 scan_symbols.py /tmp/sel100 --out out/symbol-types
"""
import argparse
import collections
import json
import os
import re
import sys

# A formula that names one object: a letter, a greek letter, a decorated letter
# (\\mathcal{M}), with optional sub/superscripts and primes.  Anything with an
# operator or a space is an expression, not a symbol.
GREEK = ("alpha|beta|gamma|delta|epsilon|varepsilon|zeta|eta|theta|kappa|lambda|"
         "mu|nu|xi|pi|rho|sigma|tau|phi|varphi|chi|psi|omega|Gamma|Delta|Theta|"
         "Lambda|Xi|Pi|Sigma|Phi|Psi|Omega")
SYMBOL = re.compile(
    r"^(?:"
    r"[A-Za-z]"
    r"|\\" + GREEK +
    r"|\\math(?:cal|bb|frak|sf|rm|bf|it)\{[A-Za-z]{1,3}\}"
    r"|\\operatorname\{[A-Za-z]{1,12}\}"
    r")"
    r"(?:[\^_]\{?[0-9A-Za-z+\-]{1,6}\}?)*"
    r"'{0,2}$"
)

ARTICLE = r"(?:a|an|the|every|each|any|some|no|another|a unique)"
# 「a reductive group MATH1」—— 类型在符号前
BEFORE = re.compile(r"\b" + ARTICLE + r"\s+((?:[A-Za-z\-]+(?:ly)?\s+){0,5})$")
# 「MATH5 be a sheaf」/「MATH5 is a variety」
AFTER_BE = re.compile(r"^[^.;:]{0,40}?\b(?:is|be|are|denotes|is called)\s+" + ARTICLE +
                      r"\s+((?:[A-Za-z\-]+\s+){1,6})")
# 「MATH5, a smooth variety,」
APPOS = re.compile(r"^[^.;:]{0,20}?,\s*" + ARTICLE +
                   r"\s+((?:[A-Za-z\-]+\s+){1,6}),")
# 「denote by MATH5 the …」「we write MATH5 for …」
NOTATION = re.compile(r"\b(?:denote(?:s)?\s+by|write|let)\s+(?:by\s+)?")


def load_jsonl(path):
    if not os.path.exists(path):
        return []
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def formula_map(run):
    path = os.path.join(run, "formulas.json")
    if not os.path.exists(path):
        return {}
    data = json.load(open(path, encoding="utf-8"))
    if isinstance(data, dict):
        data = data.get("formulas") or list(data.values())
    out = {}
    for f in data:
        fid = f.get("id")
        if isinstance(fid, str) and fid.startswith("MATH"):
            out[fid] = f
    return out


STOP_TAIL = re.compile(r"\s+(?:of|on|over|at|in|with|for|to|by|from|under|and|or)$")


def trim(phrase):
    """Drop trailing prepositions/conjunctions so the phrase ends on a word."""
    while True:
        new = STOP_TAIL.sub("", phrase)
        if new == phrase:
            return phrase.strip()
        phrase = new


def typed_phrase(text, fid):
    """Return (kind, phrase) if the text around fid gives a type, else None."""
    i = text.find(fid)
    if i < 0:
        return None
    head, tail = text[:i], text[i + len(fid):]
    m = AFTER_BE.match(tail)
    if m:
        return "after_be", trim(m.group(1).strip())
    m = APPOS.match(tail)
    if m:
        return "appositive", trim(m.group(1).strip())
    m = BEFORE.search(head)
    if m:
        phrase = m.group(1).strip()
        if phrase:
            return "before", trim(phrase)
    m = NOTATION.search(head[-40:])
    if m and len(head) - head.rfind(m.group(0)) <= 12:
        return "notation", ""
    return None


def scan(run, paper):
    fm = formula_map(run)
    sents = load_jsonl(os.path.join(run, "sentences.jsonl"))
    occ = []          # (order, fid, sym, mention)
    order = 0
    for s in sents:
        text = s.get("text") or ""
        env = (s.get("env") or "").lower()
        for fid in (s.get("formulas") or []):
            f = fm.get(fid)
            if not f:
                continue
            exp = (f.get("expanded") or "").strip()
            if not SYMBOL.match(exp):
                continue
            order += 1
            occ.append({"order": order, "fid": fid, "sym": exp, "sid": s.get("sid"),
                        "env": env, "mention": typed_phrase(text, fid),
                        "text": text})
    return occ


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("root")
    ap.add_argument("--out", default="out/symbol-types")
    ap.add_argument("--examples", type=int, default=25)
    a = ap.parse_args(argv)

    os.makedirs(a.out, exist_ok=True)
    # root 本身可以是一次运行的目录（有 sentences.jsonl），也可以是多篇的父目录
    if os.path.exists(os.path.join(a.root, "sentences.jsonl")):
        targets = [(os.path.basename(a.root.rstrip("/")), a.root)]
    else:
        targets = [(d, os.path.join(a.root, d)) for d in sorted(os.listdir(a.root))
                   if os.path.isdir(os.path.join(a.root, d))]
    rows = []
    all_occ = []
    for pid, run in targets:
        occ = scan(run, pid)
        if not occ:
            continue
        all_occ.extend([dict(o, paper=pid) for o in occ])
        # 每个符号：首次出现，以及首次出现之前有没有类型提及
        first = {}
        for o in occ:
            first.setdefault(o["sym"], o)
        typed_any = collections.defaultdict(bool)
        typed_before = collections.defaultdict(bool)
        for o in occ:
            if o["mention"]:
                typed_any[o["sym"]] = True
                if o["order"] <= first[o["sym"]]["order"]:
                    typed_before[o["sym"]] = True
        n = len(first)
        rows.append({"paper": pid, "symbols": n, "occurrences": len(occ),
                     "typed_any": sum(typed_any.values()),
                     "typed_before": sum(typed_before.values()),
                     "untyped": [s for s in first if not typed_any[s]][:12]})

    total_sym = sum(r["symbols"] for r in rows)
    total_any = sum(r["typed_any"] for r in rows)
    total_before = sum(r["typed_before"] for r in rows)
    total_occ = sum(r["occurrences"] for r in rows)
    kinds = collections.Counter(o["mention"][0] for o in all_occ if o["mention"])

    print("论文 %d 篇，单符号公式出现 %d 次，不同符号 %d 个"
          % (len(rows), total_occ, total_sym))
    print("有类型提及（全文任意位置）： %d / %d = %.1f%%"
          % (total_any, total_sym, 100.0 * total_any / max(total_sym, 1)))
    print("有类型提及（首次出现及之前）： %d / %d = %.1f%%"
          % (total_before, total_sym, 100.0 * total_before / max(total_sym, 1)))
    print("提及方式分布：", dict(kinds.most_common()))
    print()
    print("%-14s %6s %7s %7s %7s" % ("paper", "符号", "有提及", "之前有", "覆盖率"))
    for r in rows[:12]:
        print("%-14s %6d %7d %7d %6.1f%%"
              % (r["paper"], r["symbols"], r["typed_any"], r["typed_before"],
                 100.0 * r["typed_before"] / max(r["symbols"], 1)))

    json.dump({"rows": rows, "total": {"papers": len(rows), "symbols": total_sym,
                                       "occurrences": total_occ,
                                       "typed_any": total_any,
                                       "typed_before": total_before,
                                       "by_kind": dict(kinds)}},
              open(os.path.join(a.out, "summary.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    with open(os.path.join(a.out, "symbols.jsonl"), "w", encoding="utf-8") as fh:
        for o in all_occ:
            fh.write(json.dumps({k: o[k] for k in
                                 ("paper", "order", "sym", "sid", "env", "mention",
                                  "text")}, ensure_ascii=False) + "\n")

    # 抽一些有类型提及的例子，人工看抽得对不对
    good = [o for o in all_occ if o["mention"]]
    print()
    print("=== 抽 %d 条类型提及的例子" % a.examples)
    step = max(1, len(good) // max(a.examples, 1))
    for o in good[::step][:a.examples]:
        kind, phrase = o["mention"]
        print("  [%s] %-14s %-8s 类型=%-28s | %s"
              % (kind, o["sym"], o["sid"], phrase[:28], o["text"][:90]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
