#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""Why is each excluded paper excluded, and is it recoverable?

Writes one row per paper listed in ``legacy_roots.txt``:

    id  tex_files  biggest  class  style  begin  ams  biggest_body
    recoverable  why

``recoverable`` is one of

    yes    a one-line rule change brings it back (see --relaxed)
    maybe  needs an older front end (AmS-TeX) or has no body marker
    no     chapter fragments only, there is no top-level file

Usage:  python3 triage_excluded.py [CORPUS] [--out PATH]
"""
import argparse
import collections
import os
import re
import sys

DOCSEC = re.compile(r"\\documentclass")
DOCSTYLE = re.compile(r"\\documentstyle")
BEGINDOC = re.compile(r"\\begin\s*\{document\}")
ENDDOC = re.compile(r"\\end\s*\{document\}")
AMSDOC = re.compile(r"(?m)^[ \t]*\\document[ \t]*$")


def read(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError:
        return ""


def tex_files(base):
    out = []
    for dp, dn, fns in os.walk(base):
        dn[:] = [d for d in dn if not d.startswith(".")]
        out.extend(os.path.join(dp, f) for f in fns if f.endswith(".tex"))
    return sorted(out)


def main(argv=None):
    here = os.path.dirname(os.path.abspath(__file__))
    ap = argparse.ArgumentParser()
    ap.add_argument("corpus", nargs="?", default=os.path.dirname(here))
    ap.add_argument("--out")
    a = ap.parse_args(argv)
    corpus = os.path.abspath(a.corpus)
    out = a.out or os.path.join(corpus, "prep", "triage.tsv")

    legacy_path = os.path.join(corpus, "prep", "legacy_roots.txt")
    if not os.path.isfile(legacy_path):
        legacy_path = os.path.join(corpus, "format_survey", "legacy_roots.txt")
    excluded = [l.split("\t")[0] for l in open(legacy_path, encoding="utf-8")
                if l.strip()]
    if not excluded:
        print("nothing to triage: %s is empty" % legacy_path)
        print("(the papers it used to list have been removed; triage.tsv is the "
              "record of them)")
        return 0

    rows = []
    for pid in excluded:
        base = os.path.join(corpus, pid)
        files = tex_files(base)
        texts = {f: read(f) for f in files}
        n_class = sum(1 for t in texts.values() if DOCSEC.search(t))
        n_style = sum(1 for t in texts.values() if DOCSTYLE.search(t))
        n_begin = sum(1 for t in texts.values() if BEGINDOC.search(t))
        n_ams = sum(1 for t in texts.values() if AMSDOC.search(t))
        both = sum(1 for t in texts.values()
                   if BEGINDOC.search(t) and (DOCSEC.search(t) or DOCSTYLE.search(t)))
        if both:
            recoverable = "yes: header and body in one file"
            why = "blocked only by the header check"
        elif n_begin and (n_class or n_style):
            recoverable = "yes: header and body in different files"
            why = "accept a bare \\begin{document}"
        elif n_ams:
            recoverable = "maybe: AmS-TeX \\document"
            why = "needs an AmS-TeX front end"
        elif n_style:
            recoverable = "maybe: documentstyle, no body marker"
            why = "LaTeX 2.09 source without \\begin{document}"
        else:
            recoverable = "no"
            why = "chapter fragments only, no top-level file"
        biggest = max(files, key=os.path.getsize) if files else ""
        body = 0
        if biggest:
            t = texts[biggest]
            m = BEGINDOC.search(t)
            if m:
                e = ENDDOC.search(t, m.end())
                body = (e.start() if e else len(t)) - m.end()
        rows.append([pid, str(len(files)),
                     os.path.relpath(biggest, base) if biggest else "",
                     str(n_class), str(n_style), str(n_begin), str(n_ams),
                     str(body), recoverable, why])

    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="utf-8") as fh:
        fh.write("id\ttex_files\tbiggest\tclass\tstyle\tbegin\tains\t"
                 "biggest_body\trecoverable\twhy\n")
        for r in rows:
            fh.write("\t".join(r) + "\n")

    c = collections.Counter(r[8].split(":")[0] for r in rows)
    print("excluded=%d  -> %s" % (len(rows), dict(c)))
    for r in rows:
        print("  %-12s files=%-3s %-40s %s" % (r[0], r[1], r[8], r[9]))
    print("\nwrote " + out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
