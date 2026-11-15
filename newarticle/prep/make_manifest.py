#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Build manifest.tsv for a corpus of arXiv source directories.

Root file = the ``.tex`` that holds ``\\documentclass`` and ``\\begin{document}``
and is not itself pulled in by another such file (``\\input`` / ``\\include`` /
``\\subfile``).  Ties go to the shallowest path, then to the file with the most
included children, then to the longest body.  Depth comes first because the
usual decoy is an older copy parked in a subdirectory (``fig/grids_OLD.tex``
beat the real ``main.tex`` under the old order).

Sources that are not LaTeX 2e are written to the report and left out of the
manifest so a human can decide.  ``--relaxed`` also accepts
``\\documentstyle`` (LaTeX 2.09) and a bare ``\\begin{document}`` with the
header in another file; it changes the manifest, so it is off by default.

Usage:  python3 make_manifest.py CORPUS [--out DIR] [--relaxed] [--manifest P]
Writes  <corpus>/manifest.tsv, <out>/root_report.tsv, <out>/legacy_roots.txt
"""
import argparse
import os
import re
import sys

HEADER = ["arxiv_id", "pages", "definitions", "files", "size", "root_tex"]
DOCSEC = re.compile(r"\\documentclass")
DOCSTYLE = re.compile(r"\\documentstyle")
BEGINDOC = re.compile(r"\\begin\s*\{document\}")
ENDDOC = re.compile(r"\\end\s*\{document\}")
INPUT = re.compile(r"\\(?:input|include|subfile)\s*\{([^}]+)\}")
#: a basename that usually means "not the paper you want"
SUSPECT = re.compile(r"(?i)(^|[_.-])(old|bak|backup|copy|save|tmp|test|"
                     r"draft|prev|orig)([_.-]|$)")


def human(n):
    v = float(n)
    for unit in ("B", "K", "M", "G"):
        if v < 1024 or unit == "G":
            return ("%d%s" % (v, unit)) if unit == "B" else ("%.1f%s" % (v, unit))
        v /= 1024.0


def read(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError:
        return ""


def body_len(t):
    m = BEGINDOC.search(t)
    if not m:
        return 0
    e = ENDDOC.search(t, m.end())
    return (e.start() if e else len(t)) - m.end()


def resolve(name, base, cands_by_abs, cands_by_name):
    name = name.strip()
    if not name:
        return None
    for suffix in ("", ".tex"):
        p = os.path.normpath(os.path.join(base, name + suffix))
        if p in cands_by_abs:
            return p
    return cands_by_name.get(os.path.basename(name).rstrip(".tex"))


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("corpus")
    ap.add_argument("--out")
    ap.add_argument("--manifest")
    ap.add_argument("--relaxed", action="store_true",
                    help="also accept \\documentstyle and a bare "
                         "\\begin{document} (changes the row count)")
    a = ap.parse_args(argv)
    corpus = os.path.abspath(a.corpus)
    outdir = os.path.abspath(a.out or os.path.join(corpus, "prep"))
    manifest = os.path.abspath(a.manifest or os.path.join(corpus, "manifest.tsv"))
    os.makedirs(outdir, exist_ok=True)
    papers = sorted(d for d in os.listdir(corpus)
                    if os.path.isdir(os.path.join(corpus, d))
                    and d not in ("format_survey", "prep")
                    and not d.startswith("."))

    rows, report, legacy = [], [], []
    for pid in papers:
        base = os.path.join(corpus, pid)
        texes = []
        size = 0
        for dp, dn, fns in os.walk(base):
            dn[:] = [d for d in dn if not d.startswith(".")]
            for f in fns:
                full = os.path.join(dp, f)
                try:
                    size += os.path.getsize(full)
                except OSError:
                    pass
                if f.endswith(".tex"):
                    texes.append(full)
        docs = {}
        texts = {}
        n_docstyle = 0
        for full in texes:
            t = read(full)
            texts[full] = t
            if DOCSTYLE.search(t) and not DOCSEC.search(t):
                n_docstyle += 1
            if not BEGINDOC.search(t):
                continue
            if DOCSEC.search(t) or a.relaxed:
                docs[full] = t
        by_abs = set(texts)                     # includes reach any .tex file
        by_name = {}
        for f in sorted(texts):                 # shallower path wins duplicates
            by_name.setdefault(os.path.basename(f)[:-4], f)
        incoming, outdeg = set(), {f: 0 for f in docs}
        for f, t in docs.items():
            for m in INPUT.finditer(t):
                tgt = resolve(m.group(1), os.path.dirname(f), by_abs, by_name)
                if tgt and tgt != f:
                    outdeg[f] += 1
                    if tgt in docs:
                        incoming.add(tgt)
        roots = [f for f in docs if f not in incoming]
        if roots:
            pick = sorted(roots, key=lambda f: (f.count(os.sep), -outdeg[f],
                                                -body_len(docs[f]), f))[0]
        elif docs:
            pick = sorted(docs, key=lambda f: (f.count(os.sep),
                                               -body_len(docs[f]), f))[0]
        else:
            pick = None
            if n_docstyle or texes:
                flag = "legacy_no_documentclass" if n_docstyle else "no_root"
                legacy.append((pid, flag, n_docstyle, len(texes)))
        rel = os.path.relpath(pick, base).replace(os.sep, "/") if pick else "-"
        warn = ""
        # a backup-looking name is only suspicious when the file does not also
        # dominate the include graph (1910.00441/draft.tex includes all 7 others
        # and is the right root)
        if (pick and len(docs) > 1
                and SUSPECT.search(os.path.basename(pick))
                and outdeg[pick] < max(outdeg.values())):
            warn = "suspicious_name"
        report.append("\t".join([
            pid, str(len(texes)), str(len(docs)), rel,
            "" if pick else "NO_ROOT",
            str(outdeg.get(pick, 0)) if pick else "0",
            "|".join(sorted(os.path.relpath(f, base) for f in docs)[:8]),
            warn,
        ]))
        if pick:
            rows.append([pid, "0", "0", str(len(texes)), human(size), rel])

    with open(manifest, "w", encoding="utf-8") as fh:
        fh.write("\t".join(HEADER) + "\n")
        for r in rows:
            fh.write("\t".join(r) + "\n")
    with open(os.path.join(outdir, "root_report.tsv"), "w",
              encoding="utf-8") as fh:
        fh.write("id\ttex_files\tcandidates\tchosen\tflag\tout_degree\t"
                 "all_candidates\twarn\n")
        for line in report:
            fh.write(line + "\n")
    with open(os.path.join(outdir, "legacy_roots.txt"), "w",
              encoding="utf-8") as fh:
        for pid, flag, n1, n2 in legacy:
            fh.write("%s\t%s\tdocumentstyle_tex=%d\ttex=%d\n"
                     % (pid, flag, n1, n2))
    print("papers=%d  in_manifest=%d  legacy=%d  relaxed=%s"
          % (len(papers), len(rows), len(legacy), a.relaxed))
    for pid, flag, n1, n2 in legacy:
        print("  LEGACY %s  %s  (documentstyle files=%d, tex=%d)"
              % (pid, flag, n1, n2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
