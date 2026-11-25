#!/usr/bin/env python3
"""All 5,614 paper ids, and the ones the first three samples did not use."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MANIFEST = os.path.join(GTED, "newarticle", "manifest.tsv")
USED_FILES = ["papers.txt", "papers200.txt", "papers300.txt"]
ALL = os.path.join(HERE, "papers_all.txt")
REST = os.path.join(HERE, "papers_rest.txt")


def main():
    ids = []
    with open(MANIFEST, encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            parts = line.rstrip("\n").split("\t")
            if len(parts) >= 6:
                ids.append(parts[0])
    ids.sort()
    used = set()
    for name in USED_FILES:
        path = os.path.join(HERE, name)
        if os.path.exists(path):
            used.update(open(path, encoding="utf-8").read().split())
    rest = [p for p in ids if p not in used]
    open(ALL, "w", encoding="utf-8").write(" ".join(ids) + "\n")
    open(REST, "w", encoding="utf-8").write(" ".join(rest) + "\n")
    print("all %d | used %d | rest %d" % (len(ids), len(used), len(rest)))


if __name__ == "__main__":
    main()
