#!/usr/bin/env python3
"""Check the output itself: did any prose disappear, and what is left?

The word filter skips command names (it used to count ``\\bf`` as a lost word,
which made the earlier numbers meaningless).

usage: verify_text.py [--step 14]
"""
import multiprocessing
import os
import re
import sys

GTED = os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(GTED, "nlprep", "scripts"))
import latex2nl as L  # noqa: E402
import normalize as N  # noqa: E402

CORPUS = os.path.join(GTED, "newarticle")
STEP = 14          # replaced by main() once the arguments are parsed

SITES = re.compile(r"\\(noindent|quad|qquad|rm|bf|it|sf|tt|sc|em|small|tiny)"
                   r"\s*(\{[^{}]{4,80}\}|\[[^\[\]]{4,80}\])")
WORD = re.compile(r"[A-Za-z]{4,}")
STOP = {"begin", "end", "item", "label", "text", "frac", "left", "right",
        "mathrm", "textbf", "emph", "quad", "qquad", "displaystyle", "limits",
        "operatorname", "mathbb", "mathcal", "hline", "nonumber", "proof"}
STOP |= {c.lower() for c in N.Normalizer.BARE_DROP}
STOP |= {c.lower() for c in N.Normalizer.BARE_ONE}


def work(row):
    pid, root = row
    tex = os.path.join(CORPUS, pid, root)
    rec = {"pid": pid}
    try:
        src = N.read_source(tex)
        out = N.Normalizer(paper=pid).normalize(src,
                                                N.local_styles(tex, src))
    except Exception as exc:                      # noqa: BLE001
        rec["error"] = repr(exc)
        return rec
    body = L.split_document(L.strip_comments(src))[1]
    lost, tested, examples = 0, 0, []
    for m in SITES.finditer(body):
        inner = m.group(2)[1:-1]
        words = [w for w in WORD.findall(inner) if w.lower() not in STOP]
        if not words:
            continue
        tested += 1
        if words[0] not in out:
            lost += 1
            if len(examples) < 2:
                examples.append((m.group(0)[:60], words[0]))
    rec.update(tested=tested, lost=lost, lost_examples=examples)
    rec["ifthenelse_left"] = out.count("\\ifthenelse")
    rec["footnote_left"] = len(re.findall(r"\\footnote(?![A-Za-z])", out))
    rec["empty_display"] = len(re.findall(
        r"\\begin\{display\}\s*\\end\{display\}", out))
    rec["empty_statement"] = len(re.findall(
        r"\\begin\{statement\}\{[^{}]*\}\s*\\end\{statement\}", out))
    rec["display"] = out.count("\\begin{display}")
    nodiag = N.Normalizer.DIAGRAM_RE.sub(" ", out)
    rec["dimen_left"] = len(re.findall(
        r"\\(?:hskip|vskip|kern|mkern|mskip)(?![A-Za-z])", nodiag))
    rec["dimval_left"] = len(re.findall(
        r"(?<![\w\\.])[\d.]+\s?(?:pt|mu|truein|truept)\b", nodiag))
    return rec


def main():
    import argparse
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--step", type=int, default=14)
    ap.add_argument("--workers", type=int, default=os.cpu_count() or 4)
    a = ap.parse_args()
    global STEP
    STEP = a.step
    with open(os.path.join(CORPUS, "manifest.tsv"), encoding="utf-8") as fh:
        next(fh)
        rows = [(p[0], p[5]) for p in (l.rstrip("\n").split("\t") for l in fh)
                if len(p) >= 6][::STEP]
    with multiprocessing.Pool(a.workers) as pool:
        recs = pool.map(work, rows, chunksize=4)
    good = [r for r in recs if "error" not in r]
    print("papers=%d errors=%d" % (len(recs), len(recs) - len(good)))
    t = sum(r["tested"] for r in good)
    l = sum(r["lost"] for r in good)
    print("prose next to a bare command: %d sites, %d lost (%.2f%%)"
          % (t, l, 100.0 * l / t if t else 0))
    for r in good:
        if r["lost"]:
            for site, word in r["lost_examples"][:1]:
                print("   e.g. [%s] %-50s word %r missing" % (r["pid"], site, word))
            break
    print("still in the output:")
    for key, label in (("ifthenelse_left", "\\ifthenelse"),
                       ("footnote_left", "\\footnote"),
                       ("dimen_left", "\\hskip/\\kern commands"),
                       ("dimval_left", "loose dimension values"),
                       ("empty_display", "empty display"),
                       ("empty_statement", "empty statement")):
        n = sum(r[key] for r in good)
        p = sum(1 for r in good if r[key])
        print("   %-28s %6d in %d papers" % (label, n, p))


if __name__ == "__main__":
    main()
