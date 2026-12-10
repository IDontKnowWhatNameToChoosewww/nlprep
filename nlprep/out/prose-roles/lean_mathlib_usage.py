#!/usr/bin/env python3
"""What Mathlib does this formalization actually use, and does it cover a claim?

Reads a paper's .lean files and builds three things: the declarations the paper
defines, the Mathlib-ish identifiers it mentions, and the modules it imports.
Then, for each sentence we want to settle, reports whether the concept appears at
all and where -- which is evidence that a claim was used even when no paper
declaration states it.

Text scan only: a name used by a tactic such as simp or positivity never appears,
so absence is weak evidence and presence is strong.

    python3 lean_mathlib_usage.py --lean DIR --audit audit.jsonl --out usage.json
"""
import argparse
import collections
import json
import os
import re
import sys

DEF = re.compile(
    r"(?:^|\n)\s*(?:(?:private|protected|noncomputable|scoped|local)\s+)*"
    r"(?:@\[[^\]]*\]\s+)?"
    r"(theorem|lemma|def|abbrev|structure|inductive|class|instance)\s+"
    r"([A-Za-z_][A-Za-z0-9_\.']*)")
IMPORT = re.compile(r"^\s*import\s+([A-Za-z0-9_.']+)", re.M)
IDENT = re.compile(r"[A-Za-z_][A-Za-z0-9_'.]*")

KEYWORDS = set("""fun let in by at with from have show exact apply intro simp rw
theorem lemma def abbrev structure inductive class instance example section
namespace end open variable variables noncomputable private protected scoped local
if then else match do return pure map filter range init by_contra Prop Type Sort
Nat Int Real Complex String List Option Bool Unit only using real the for and
positivity ring linarith norm_num dsimp rfl omega nlinarith field_simp
nonneg calc obtain refine intro' haveI letI rcases cases simp_all
unfold convert simpa specialize subst trans""".split())

# 概念词 → 用来在 Lean 代码里找对应物的正则
CONCEPTS = {
    "operator-norm": [r"opNorm", r"L2Operator", r"Operator"],
    "eigenvalue": [r"eigen", r"Eigen"],
    "psd": [r"posSemidef", r"PosSemidef"],
    "inner": [r"\binner\b", r"re_inner"],
    "sphere": [r"sphere", r"Sphere"],
    "moment": [r"[Mm]oment"],
    "trace": [r"\btrace\b", r"Trace"],
    "determinant": [r"det", r"Det"],
    "integral": [r"[Ii]ntegral", r"[Ii]ntegrable"],
    "gaussian": [r"Gaussian", r"gaussian"],
    "converse": [r"converse"],
    "complexity": [r"polynomial\s*time", r"PolynomialTime", r"NP"],
}


def expand(text, fmap):
    def sub(m):
        f = fmap.get(m.group(0))
        if not f:
            return m.group(0)
        return " " + str(f.get("expanded") or f.get("raw") or "") + " "
    return re.sub(r"\bMATH\d+\b", sub, text or "")


def guess_concepts(text):
    """这条句子大概在讲什么概念（保守：只给能明确看出来的）。"""
    t = (text or "").lower()
    out = []
    if re.search(r"operator norm|opnorm", t):
        out.append("operator-norm")
    if re.search(r"eigenvalue|eigenvector|spectral", t):
        out.append("eigenvalue")
    if re.search(r"positive semidefinite|psd|semidefinite", t):
        out.append("psd")
    if re.search(r"inner product|inner\b", t):
        out.append("inner")
    if re.search(r"\bsphere\b|spherical", t, re.I):
        out.append("sphere")
    if re.search(r"moment", t):
        out.append("moment")
    if re.search(r"\btrace\b", t):
        out.append("trace")
    if re.search(r"determinant|\bdet\b", t):
        out.append("determinant")
    if re.search(r"integral|integrable", t):
        out.append("integral")
    if re.search(r"gaussian|normal distribution", t):
        out.append("gaussian")
    if re.search(r"converse", t):
        out.append("converse")
    if re.search(r"polynomial time|np-|complexity", t):
        out.append("complexity")
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lean", required=True)
    ap.add_argument("--audit", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--run", default="",
                    help="选句产物目录，用来展开 MATH 占位符")
    a = ap.parse_args()

    fmap = {}
    if a.run:
        import gzip
        fp = os.path.join(a.run, "formulas.json.gz")
        if os.path.exists(fp):
            fmap = {f["id"]: f for f in
                    json.load(gzip.open(fp, "rt", encoding="utf-8"))
                    if f.get("id")}
    print("公式表 %d 条（用于展开 MATH 占位符）" % len(fmap))

    files = {}
    for f in sorted(os.listdir(a.lean)):
        if not f.endswith(".lean"):
            continue
        raw = open(os.path.join(a.lean, f), encoding="utf-8").read()
        # 注释里的英文会冒充"概念出现过"，先删掉
        raw = re.sub(r"/-.*?-/", lambda m: "\n" * m.group(0).count("\n"),
                     raw, flags=re.S)
        raw = re.sub(r"--[^\n]*", "", raw)
        files[f] = raw

    defined = set()
    for t in files.values():
        for m in DEF.finditer(t):
            defined.add(m.group(2))
            defined.add(m.group(2).rsplit(".", 1)[-1])

    imports = collections.Counter()
    for t in files.values():
        for m in IMPORT.finditer(t):
            imports[m.group(1)] += 1

    # 标识符 → 出现位置；同时记下它落在哪个声明体内
    where = collections.defaultdict(list)
    blocks = {}          # (file, 声明名) -> (起行, 止行)
    for f, t in files.items():
        ms = list(DEF.finditer(t))
        for i, m in enumerate(ms):
            start = t[:m.start()].count("\n") + 1
            end = (t[:ms[i + 1].start()].count("\n") + 1
                   if i + 1 < len(ms) else t.count("\n") + 1)
            blocks[(f, m.group(2))] = (start, end)
    for i, (w, locs) in enumerate(list(where.items())):
        pass
    for f, t in files.items():
        for m in IDENT.finditer(t):
            w = m.group(0)
            if w in KEYWORDS or w in defined or len(w) < 3:
                continue
            line = t[:m.start()].count("\n") + 1
            owner = None
            for (bf, bname), (lo, hi) in blocks.items():
                if bf == f and lo <= line <= hi:
                    owner = bname
                    break
            where[w].append((f, line, owner))

    print("文件 %d，论文声明 %d，Mathlib 侧标识符 %d 个" % (len(files), len(defined), len(where)))
    print()
    print("=== import 的模块（前 8）")
    for mod, n in imports.most_common(8):
        print("   %-56s %d" % (mod, n))

    rows = [json.loads(l) for l in open(a.audit, encoding="utf-8") if l.strip()]
    target = [r for r in rows if r.get("verdict") == "needs-human"]
    print()
    print("=== 球面矩/高斯相关模块（import 本身就是覆盖证据）")
    for mod, n in imports.most_common():
        if re.search(r"Sphere|Gaussian|Spectrum|Matrix", mod):
            print("   %s" % mod)

    print()
    print("=== needs-human %d 条：概念在代码里出现没有" % len(target))

    out = []
    for r in target:
        text = r.get("text") or ""
        concepts = guess_concepts(expand(text, fmap))
        detail = {}
        for c in concepts:
            hits = []
            for pat in CONCEPTS.get(c, []):
                rx = re.compile(pat)
                for w, locs in where.items():
                    if rx.search(w):
                        hits.extend([(w, f, ln, own) for f, ln, own in locs[:2]])
            # 去重并只留前 5
            seen, keep = set(), []
            for w, f, ln, own in hits:
                if own is None:          # 不在任何声明体内：模块头、注释残留
                    continue
                if (w, own) in seen:
                    continue
                seen.add((w, own))
                keep.append({"symbol": w, "file": f, "line": ln,
                             "decl": own})
            detail[c] = keep[:5]
        covered = [c for c, v in detail.items() if v]
        verdict = "probably-covered" if covered else "no-trace"
        out.append({"sid": r["sid"], "concepts": concepts, "covered": covered,
                    "verdict": verdict, "detail": detail, "text": text[:200]})
        print("   %-6s %-18s %s" % (r["sid"], verdict,
                                    ", ".join(covered) or "（代码里找不到相关概念）"))
        for c in covered:
            d = detail[c][0]
            print("            %s: %s @ %s:%d  decl=%s"
                  % (c, d["symbol"], d["file"], d["line"], d["decl"]))

    json.dump({"imports": imports.most_common(20),
               "n_identifiers": len(where),
               "items": out},
              open(a.out, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print()
    print("写入 %s" % a.out)
    c = collections.Counter(x["verdict"] for x in out)
    print("结论：", c.most_common())
    return 0


if __name__ == "__main__":
    sys.exit(main())
