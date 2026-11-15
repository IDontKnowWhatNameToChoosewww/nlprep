#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Compare two ways of reading a paper for format statistics.

    root   the manifest's root .tex + everything it \\input's + local .sty
    all    every .tex/.sty under the paper's directory, no root logic

Only the survey needs this comparison: a survey counts ``\\begin{...}`` and
``\\command``, so it does not need the document structure at all.  If ``all``
costs little, a survey never needs ``manifest.tsv``.

    python3 survey_scope.py                      # articles/ and newarticle
    python3 survey_scope.py --corpus DIR [--papers N] [--multi]

``--multi`` restricts to papers whose directory holds more than one candidate
root (old versions, bundled packages), which is where the two differ.
"""
import argparse
import json
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(GTED, "nlprep", "scripts"))
import latex2nl as L            # noqa: E402
import normalize as N           # noqa: E402
import survey_formats as SF     # noqa: E402

NAME_MAP = N.build_name_map(json.load(open(SF.ENV_PATH, encoding="utf-8")))


def read(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            return L.strip_comments(fh.read())
    except OSError:
        return ""


def manifest(corpus):
    path = os.path.join(corpus, "manifest.tsv")
    out = []
    if not os.path.isfile(path):
        return out
    with open(path, encoding="utf-8") as fh:
        next(fh, None)
        for line in fh:
            p = line.rstrip("\n").split("\t")
            if len(p) >= 6:
                out.append((p[0], p[5]))
    return out


def multi_papers(corpus):
    path = os.path.join(corpus, "prep", "root_report.tsv")
    out = []
    if not os.path.isfile(path):
        return out
    with open(path, encoding="utf-8") as fh:
        head = fh.readline().rstrip("\n").split("\t")
        for line in fh:
            r = dict(zip(head, line.rstrip("\n").split("\t")))
            if int(r["candidates"]) > 1:
                out.append((r["id"], r["chosen"]))
    return out


def all_text(base):
    parts = []
    for dp, dn, fns in os.walk(base):
        dn[:] = [d for d in dn if not d.startswith(".")]
        for f in fns:
            if f.endswith((".tex", ".sty")):
                parts.append(read(os.path.join(dp, f)))
    return "\n".join(parts)


def root_text(base, root):
    tex = os.path.join(base, root)
    src = L.strip_comments(N.read_source(tex)) if os.path.isfile(tex) else ""
    for sty in N.local_styles(tex, src):
        src += "\n" + read(sty)
    return src


def stats(text):
    s = SF.survey(text, NAME_MAP)
    return set(s["envs"]), set(s["cmds"]), set(s["math_cmds"]) - s["custom"]


def compare(label, corpus, papers):
    rows = []
    for pid, root in papers:
        base = os.path.join(corpus, pid)
        if not os.path.isdir(base) or not root:
            continue
        a = stats(root_text(base, root))
        b = stats(all_text(base))
        rows.append((pid, len(a[0]), len(b[0]), len(a[2]), len(b[2])))
    if not rows:
        print("%s: nothing to compare" % label)
        return
    same = sum(1 for r in rows if r[1] == r[2])
    te, ta = sum(r[1] for r in rows), sum(r[2] for r in rows)
    me, ma = sum(r[3] for r in rows), sum(r[4] for r in rows)
    print("%s: papers=%d  env set identical: %d (%.0f%%)"
          % (label, len(rows), same, 100.0 * same / len(rows)))
    print("  env  names %d -> %d (%+.1f%%)"
          % (te, ta, 100.0 * (ta - te) / max(1, te)))
    print("  math cmds  %d -> %d (%+.1f%%)"
          % (me, ma, 100.0 * (ma - me) / max(1, me)))
    worst = sorted(rows, key=lambda r: r[2] - r[1], reverse=True)[:4]
    for r in worst:
        if r[2] > r[1]:
            print("    %-14s env %3d -> %3d" % (r[0], r[1], r[2]))


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--corpus")
    ap.add_argument("--papers", type=int, default=200)
    ap.add_argument("--multi", action="store_true")
    ap.add_argument("--seed", type=int, default=7)
    a = ap.parse_args(argv)

    if a.corpus:
        corpus = os.path.abspath(a.corpus)
        papers = multi_papers(corpus) if a.multi else manifest(corpus)
        if a.multi:
            random.seed(a.seed)
            papers = random.sample(papers, min(a.papers, len(papers)))
        compare(os.path.basename(corpus), corpus, papers[: a.papers])
        return 0

    for name in ("articles", "newarticle"):
        corpus = os.path.join(GTED, name)
        if os.path.isdir(corpus):
            compare(name, corpus, manifest(corpus)[: a.papers])
    return 0


if __name__ == "__main__":
    sys.exit(main())
