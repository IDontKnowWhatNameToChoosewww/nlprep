#!/usr/bin/env python3
"""Find papers that are not fixed points and show where pass 2 differs."""
import difflib
import os
import sys

GTED = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(GTED, "nlprep", "scripts"))
import normalize as N  # noqa: E402

CORPUS = os.path.join(GTED, "newarticle")
STEP = int(sys.argv[1]) if len(sys.argv) > 1 else 14
LIMIT = int(sys.argv[2]) if len(sys.argv) > 2 else 4

with open(os.path.join(CORPUS, "manifest.tsv"), encoding="utf-8") as fh:
    next(fh)
    rows = [(p[0], p[5]) for p in (l.rstrip("\n").split("\t") for l in fh)
            if len(p) >= 6][::STEP]

bad = []
for pid, root in rows:
    tex = os.path.join(CORPUS, pid, root)
    src = N.read_source(tex)
    styles = N.local_styles(tex, src)
    a = N.Normalizer().normalize(src, styles)
    b = N.Normalizer().normalize(a, styles)
    if a != b:
        bad.append((pid, a, b))
print("not fixed: %d of %d" % (len(bad), len(rows)))
for pid, a, b in bad[:LIMIT]:
    print("\n===== %s =====" % pid)
    n = 0
    for line in difflib.unified_diff(a.splitlines(), b.splitlines(), "pass1",
                                     "pass2", lineterm="", n=1):
        print(line[:300])
        n += 1
        if n > 24:
            print("...")
            break
