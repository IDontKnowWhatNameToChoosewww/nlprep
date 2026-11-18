#!/usr/bin/env python3
"""Probes for GAPS.md step 4: the deletion amounts are on the record."""
import json
import os
import shutil
import subprocess
import sys

GTED = "/home/roger/gted"
RESULTS = []


def check(label, ok, detail=""):
    RESULTS.append((label, ok))
    print("  %-58s %s%s" % (label, "green" if ok else "RED",
                            ("  " + detail) if not ok else ""))


def run_paper(tex, outdir):
    return subprocess.run(["sh", "nlprep/nlprep.sh", "paper", tex, outdir,
                           "--no-ask"], cwd=GTED, capture_output=True,
                          text=True, timeout=1800)


tmp = "/tmp/probe_dgroup"
shutil.rmtree(tmp, ignore_errors=True)
os.makedirs(tmp)

# ---- a paper with a footnote and a table --------------------------------
paper = os.path.join(tmp, "p.tex")
open(paper, "w").write(
    "\\documentclass{article}\n\\begin{document}\n"
    "A sentence with a note\\footnote{a remark that leaves the text}. End.\n"
    "\\begin{table}\\begin{tabular}{ll} a & b \\\\ c & d \\end{tabular}"
    "\\caption{gone}\\end{table}\n"
    "After the table we continue. Done.\n"
    "\\end{document}\n")
out = os.path.join(tmp, "run")
r = run_paper(paper, out)
led = os.path.join(out, "issues_normalize.json")
doc = json.load(open(led, encoding="utf-8")) if os.path.exists(led) else {}
counts = doc.get("counts") or {}
check("1. the footnote deletion is counted", counts.get("drop:footnote") == 1,
      str(counts))
check("2. its size is recorded", (doc.get("sizes") or {}).get("drop:footnote", 0) > 0,
      str(doc.get("sizes")))
check("3. the float deletion is counted", counts.get("drop:float", 0) >= 1,
      str(counts))

merged = os.path.join(out, "issues.json")
mdoc = json.load(open(merged, encoding="utf-8")) if os.path.exists(merged) else {}
check("4. the tool ledgers are merged into issues.json",
      (mdoc.get("counts") or {}).get("drop:footnote") == 1,
      str(mdoc.get("counts")))

table = os.path.join(out, "human_todo.json")
h = json.load(open(table, encoding="utf-8")) if os.path.exists(table) else {}
check("5. keeping or dropping footnotes is a question for a person",
      "footnote_strategy" in (h.get("counts") or {}), str(h.get("counts")))
check("6. the run reports it as pending", r.returncode in (1, 3),
      "rc=%d" % r.returncode)

# ---- a paper without deletions writes nothing ---------------------------
clean = os.path.join(tmp, "c.tex")
open(clean, "w").write("\\documentclass{article}\n\\begin{document}\n"
                       "A plain sentence without deletions. Done.\n"
                       "\\end{document}\n")
out2 = os.path.join(tmp, "run2")
run_paper(clean, out2)
led2 = os.path.join(out2, "issues_normalize.json")
doc2 = json.load(open(led2, encoding="utf-8")) if os.path.exists(led2) else {}
check("7. nothing is recorded when nothing is dropped",
      not (doc2.get("counts") or {}), str(doc2.get("counts")))

shutil.rmtree(tmp, ignore_errors=True)
bad = [x for x in RESULTS if not x[1]]
print("\n%d green, %d red" % (len(RESULTS) - len(bad), len(bad)))
sys.exit(1 if bad else 0)
