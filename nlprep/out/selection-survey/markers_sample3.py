#!/usr/bin/env python3
"""Pick another 300 papers for the keyword survey, disjoint from 100 + 200."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MANIFEST = os.path.join(GTED, "newarticle", "manifest.tsv")
USED = [os.path.join(HERE, "papers.txt"), os.path.join(HERE, "papers200.txt")]
OUT = os.path.join(HERE, "papers300.txt")


def main():
    used = set()
    for f in USED:
        if os.path.exists(f):
            used.update(open(f, encoding="utf-8").read().split())
    ids = []
    with open(MANIFEST, encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            parts = line.rstrip("\n").split("\t")
            if len(parts) >= 6:
                ids.append(parts[0])
    ids.sort()
    picked = []
    for step in (14, 10, 7, 5, 4, 3, 2, 1):
        for pid in ids[::step]:
            if pid in used or pid in picked:
                continue
            picked.append(pid)
            if len(picked) >= 300:
                break
        if len(picked) >= 300:
            break
    picked = picked[:300]
    open(OUT, "w", encoding="utf-8").write(" ".join(picked) + "\n")
    print("papers300: %d -> %s" % (len(picked), OUT))


if __name__ == "__main__":
    main()
