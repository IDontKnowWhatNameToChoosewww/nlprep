#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Inspect the root file chosen for each paper.

    python3 check_roots.py                 # summary + the multi-candidate table
    python3 check_roots.py --summary       # corpus-level counts only
    python3 check_roots.py --multi         # chosen vs longest, flags short picks
    python3 check_roots.py --warn          # rows whose chosen name looks like a backup
    python3 check_roots.py --paper 2103.08394
    python3 check_roots.py --corpus DIR

Reads ``root_report.tsv`` and re-reads only the papers it has to.
"""
import argparse
import os
import re
import sys

BEGINDOC = re.compile(r"\\begin\s*\{document\}")
ENDDOC = re.compile(r"\\end\s*\{document\}")
DOCSEC = re.compile(r"\\documentclass")
DOCSTYLE = re.compile(r"\\documentstyle")
INPUT = re.compile(r"\\(?:input|include|subfile)\s*\{([^}]+)\}")


def read(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError:
        return ""


def body(t):
    m = BEGINDOC.search(t)
    if not m:
        return ""
    e = ENDDOC.search(t, m.end())
    return t[m.end(): e.start() if e else len(t)]


def rows(corpus):
    path = os.path.join(corpus, "prep", "root_report.tsv")
    if not os.path.isfile(path):
        path = os.path.join(corpus, "format_survey", "root_report.tsv")
    with open(path, encoding="utf-8") as fh:
        head = fh.readline().rstrip("\n").split("\t")
        return [dict(zip(head, l.rstrip("\n").split("\t"))) for l in fh]


def summary(corpus, rs):
    no_doc = [r for r in rs if r["chosen"] == "-"]
    multi = [r for r in rs if int(r["candidates"]) > 1]
    nested = [r for r in rs if "/" in r["chosen"]]
    print("papers=%d  in_manifest=%d  excluded=%d  multi_candidate=%d  "
          "root_in_subdir=%d" % (len(rs), len(rs) - len(no_doc), len(no_doc),
                                 len(multi), len(nested)))
    if no_doc:
        print("excluded (see legacy_roots.txt / triage.tsv): %d" % len(no_doc))
    if nested:
        print("roots not at the top level:")
        for r in nested:
            print("  %-12s %s" % (r["id"], r["chosen"]))


def multi(corpus, rs):
    bad = 0
    for r in rs:
        if int(r["candidates"]) <= 1:
            continue
        base = os.path.join(corpus, r["id"])
        bl = {}
        for c in r["all_candidates"].split("|"):
            if c == "-":
                continue
            bl[c] = len(body(read(os.path.join(base, c))))
        if not bl:
            continue
        order = sorted(bl.items(), key=lambda kv: -kv[1])
        pick_len = bl.get(r["chosen"], 0)
        short = pick_len < order[0][1] * 0.8
        bad += short
        print("%-12s pick=%-38s %7d  longest=%-34s %7d out=%s%s"
              % (r["id"], r["chosen"], pick_len, order[0][0], order[0][1],
                 r["out_degree"], "   <-- SHORT" if short else ""))
        if short:
            print("             all:", ", ".join("%s:%d" % kv for kv in order[:4]))
    print("multi-candidate papers with a short pick: %d" % bad)


def warn(rs):
    hits = [r for r in rs if (r.get("warn") or "").strip()]
    print("rows whose chosen root looks like a backup: %d" % len(hits))
    for r in hits:
        print("  %-12s %s  %s" % (r["id"], r["chosen"], r["warn"]))


def paper(corpus, pid):
    base = os.path.join(corpus, pid)
    texes = []
    for dp, dn, fns in os.walk(base):
        dn[:] = [d for d in dn if not d.startswith(".")]
        texes.extend(os.path.join(dp, f) for f in fns if f.endswith(".tex"))
    if not texes:
        print("no .tex files under " + base)
        return
    docs, texts = {}, {}
    for full in texes:
        t = read(full)
        texts[full] = t
        if DOCSEC.search(t) and BEGINDOC.search(t):
            docs[full] = t
    print("paper %s: %d tex files, %d root candidates" % (pid, len(texes), len(docs)))
    for full in sorted(texes):
        t = texts[full]
        mark = "ROOT?" if full in docs else "     "
        print("  %s %-52s %8d  class=%d style=%d begin=%d body=%d"
              % (mark, os.path.relpath(full, base), len(t),
                 bool(DOCSEC.search(t)), bool(DOCSTYLE.search(t)),
                 bool(BEGINDOC.search(t)), len(body(t))))
    if len(docs) > 1:
        by_abs = set(texts)
        by_name = {}
        for f in sorted(texts):
            by_name.setdefault(os.path.basename(f)[:-4], f)
        for f, t in docs.items():
            tgts = []
            for m in INPUT.finditer(t):
                g = m.group(1).strip()
                cands = [os.path.normpath(os.path.join(os.path.dirname(f), g)),
                         os.path.normpath(os.path.join(os.path.dirname(f), g + ".tex"))]
                hit = next((c for c in cands if c in by_abs), None) \
                    or by_name.get(os.path.basename(g).rstrip(".tex"))
                tgts.append((g, os.path.relpath(hit, base) if hit else "?"))
            if tgts:
                print("  %s includes: %s" % (os.path.relpath(f, base),
                                             ", ".join("%s->%s" % kv for kv in tgts)))


def main(argv=None):
    here = os.path.dirname(os.path.abspath(__file__))
    default_corpus = os.path.dirname(here)
    ap = argparse.ArgumentParser()
    ap.add_argument("--corpus", default=default_corpus)
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--multi", action="store_true")
    ap.add_argument("--warn", action="store_true")
    ap.add_argument("--paper")
    a = ap.parse_args(argv)
    corpus = os.path.abspath(a.corpus)
    if a.paper:
        return paper(corpus, a.paper) or 0
    rs = rows(corpus)
    everything = not (a.summary or a.multi or a.warn)
    if everything or a.summary:
        summary(corpus, rs)
    if everything or a.warn:
        print()
        warn(rs)
    if everything or a.multi:
        print()
        multi(corpus, rs)
    return 0


if __name__ == "__main__":
    sys.exit(main())
