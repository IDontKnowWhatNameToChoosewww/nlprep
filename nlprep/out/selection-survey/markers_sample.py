#!/usr/bin/env python3
"""Pick 200 papers for the keyword survey, disjoint from the first 100.

Deterministic: ids sorted, every 28th, minus the ids already used, until 200.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MANIFEST = os.path.join(GTED, "newarticle", "manifest.tsv")
FIRST = os.path.join(HERE, "papers.txt")
OUT = os.path.join(HERE, "papers200.txt")


def main():
    used = set(open(FIRST, encoding="utf-8").read().split())
    ids = []
    with open(MANIFEST, encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            parts = line.rstrip("\n").split("\t")
            if len(parts) >= 6:
                ids.append(parts[0])
    ids.sort()
    picked = []
    for step in (28, 20, 14, 10):
        for pid in ids[::step]:
            if pid in used or pid in picked:
                continue
            picked.append(pid)
            if len(picked) >= 200:
                break
        if len(picked) >= 200:
            break
    picked = picked[:200]
    open(OUT, "w", encoding="utf-8").write(" ".join(picked) + "\n")
    print("papers200: %d (step-free set, disjoint from the first 100) -> %s"
          % (len(picked), OUT))


if __name__ == "__main__":
    main()
