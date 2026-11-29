#!/usr/bin/env python3
"""Build ``labels.json`` for a leanarticle paper: label -> the number it prints as.

    python3 aux_labels.py <paper-dir> [...]      # leanarticle/<bucket>/<id>

Compiles a scratch copy of the paper with pdflatex and reads the ``\\newlabel``
lines out of the ``.aux`` file (``\\newlabel{thm:main}{{1.1}{3}...}`` says the
label prints as 1.1).  That table is what lets a Lean declaration that cites
"Theorem 1.1" be paired with our unit ``thm:main``.

Font packages are the usual reason a compile dies, and they do not affect
numbering, so a package that fails with "File `X' not found" is commented out and
the compile retried; what was removed goes into the ``note`` field.  Only the
scratch copy is modified, never the paper under ``tex/``.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

NEWLABEL = re.compile(r"\\newlabel\{([^}]*)\}\{\{([^}]*)\}")
PACKAGE = re.compile(r"\\usepackage(?:\[[^\]]*\])?\{([^}]*)\}")
FONTS = ("newtx", "newtxtext", "newtxmath", "mathptmx", "txfonts", "pxfonts",
         "mtpro2", "stix", "stix2", "libertine", "mathpazo", "txfonts")


def compile_once(work, main):
    # pdflatex writes its log in whatever encoding the paper used; an umlaut in
    # a package message must not kill the run
    r = subprocess.run(["pdflatex", "-interaction=nonstopmode", main],
                       cwd=work, capture_output=True, text=True,
                       encoding="utf-8", errors="replace", timeout=900)
    log = (r.stdout or "") + (r.stderr or "")
    missing = set(re.findall(r"File `([^']+)' not found", log))
    return r.returncode, log, missing


def strip_fonts(work, main, log):
    """Comment out every \\usepackage that names a font package."""
    removed = []
    path = os.path.join(work, main)
    src = open(path, encoding="utf-8", errors="replace").read()
    for m in PACKAGE.finditer(src):
        names = [x.strip() for x in m.group(1).split(",")]
        if any(n.lower() in FONTS or n.lower().startswith("newtx") for n in names):
            removed.append(m.group(0))
    for decl in removed:
        src = src.replace(decl, "% [aux_labels] " + decl)
    open(path, "w", encoding="utf-8").write(src)
    return removed


def one(paper_dir):
    paper_dir = os.path.abspath(paper_dir)
    pid = os.path.basename(paper_dir.rstrip("/"))
    tex_dir = os.path.join(paper_dir, "tex")
    out_dir = os.path.join(paper_dir, "out")
    os.makedirs(out_dir, exist_ok=True)
    result = {"labels": {}, "by_number": {}, "note": ""}
    if not os.path.isdir(tex_dir):
        result["note"] = "no tex/ directory"
        return pid, result
    work = tempfile.mkdtemp(prefix="auxlabels-")
    try:
        # copy the tree, not just its files: a main.tex may \input{tex/sections/...}
        shutil.copytree(tex_dir, work, dirs_exist_ok=True)
        mains = [n for n in os.listdir(work) if n.endswith(".tex")
                 and "\\documentclass" in open(os.path.join(work, n),
                                              encoding="utf-8",
                                              errors="replace").read()]
        if not mains:
            result["note"] = "no main .tex with \\documentclass"
            return pid, result
        main = mains[0]
        notes = []
        for attempt in range(4):
            rc, log, missing = compile_once(work, main)
            aux = os.path.join(work, os.path.splitext(main)[0] + ".aux")
            found = {}
            if os.path.exists(aux):
                text = open(aux, encoding="utf-8", errors="replace").read()
                for m in NEWLABEL.finditer(text):
                    found.setdefault(m.group(1), m.group(2))
            if found:
                result["labels"] = dict(sorted(found.items()))
                for label, num in result["labels"].items():
                    result["by_number"].setdefault(num, []).append(label)
                if notes:
                    notes.append("read from a copy with font packages removed")
                result["note"] = "; ".join(notes) or "compiled as is"
                return pid, result
            if not missing:
                result["note"] = "pdflatex produced no labels (rc=%d)" % rc
                return pid, result
            removed = strip_fonts(work, main, log)
            notes.append("removed font packages: " + ", ".join(removed))
            if not removed:
                result["note"] = "missing files, none of them a font package: %s" \
                                 % ", ".join(sorted(missing)[:4])
                return pid, result
        result["note"] = "still no labels after removing font packages"
        return pid, result
    finally:
        shutil.rmtree(work, ignore_errors=True)
        json.dump(result, open(os.path.join(out_dir, "labels.json"), "w",
                               encoding="utf-8"), ensure_ascii=False, indent=1)


def main(argv):
    if not argv:
        raise SystemExit(__doc__.strip().splitlines()[2])
    for paper_dir in argv:
        pid, res = one(paper_dir)
        print("%-12s 标签 %3d  编号 %3d  %s"
              % (pid, len(res["labels"]), len(res["by_number"]), res["note"]))


if __name__ == "__main__":
    main(sys.argv[1:])
