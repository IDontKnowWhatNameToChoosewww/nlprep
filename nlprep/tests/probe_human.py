#!/usr/bin/env python3
"""Probes for GAPS.md step 3: the three name sources, and the human table."""
import json
import os
import shutil
import subprocess
import sys

GTED = "/home/roger/gted"
HUMAN = os.path.join(GTED, "nlprep", "scripts", "human.py")
RUNNER = os.path.join(GTED, "nlprep", "scripts", "run_paper.sh")
RESULTS = []


def check(label, ok, detail=""):
    RESULTS.append((label, ok))
    print("  %-58s %s%s" % (label, "green" if ok else "RED",
                            ("  " + detail) if not ok else ""))


def run(args, cwd=GTED, timeout=1800):
    return subprocess.run(args, capture_output=True, text=True, cwd=cwd,
                          timeout=timeout)


# ---- 1. the human table's own rules -------------------------------------
r = run([sys.executable, HUMAN, "--self-test"])
check("1. the human table dedupes, counts and classifies",
      r.returncode == 0, r.stdout[-200:] + r.stderr[-120:])

# ---- 2. R1: a prose-only name reaches the name question -----------------
tmp = "/tmp/probe_human"
# the probe borrowed the shared table; put it back
path = os.path.join(GTED, "nlprep/data/name_answers.json")
doc = json.load(open(path, encoding="utf-8"))
if "p" in (doc.get("papers") or {}):
    del doc["papers"]["p"]
    json.dump(doc, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    open(path, "a", encoding="utf-8").write("\n")

shutil.rmtree(tmp, ignore_errors=True)
os.makedirs(tmp)
paper = os.path.join(tmp, "p.tex")
open(paper, "w").write(
    "\\documentclass{article}\n\\begin{document}\n"
    "\\zzznoname First, we have $x$.\n"
    "\\end{document}\n")
out = os.path.join(tmp, "run")
r = run(["sh", RUNNER, paper, out])
names_todo = os.path.join(out, "names_todo.json")
asked = None
if os.path.exists(names_todo):
    asked = [it["name"] for it in
             json.load(open(names_todo, encoding="utf-8"))["items"]]
check("2. a name that only appears in prose is asked",
      asked == ["zzznoname"] or (r.returncode in (0, 1, 3)
                                 and "zzznoname" in r.stdout),
      "todo=%s\n%s" % (asked, r.stdout[-300:]))

# ---- 3. the answer is written under this paper, not the global table ----
answers = json.load(open(os.path.join(GTED, "nlprep/data/name_answers.json"),
                         encoding="utf-8"))
entry = ((answers.get("papers") or {}).get("p") or {}).get("zzznoname") or {}
table = os.path.join(out, "human_todo.json")
human = (json.load(open(table, encoding="utf-8")).get("items") or []
         if os.path.exists(table) else [])
undecided = any(i.get("detail") == "\\zzznoname" for i in human)
check("3. the answer is scoped to the paper, or the refusal goes to a person",
      (bool(entry.get("action")) and "zzznoname" not in (answers.get("names") or {}))
      or undecided,
      "papers.p.zzznoname=%s human=%s" % (entry.get("action"), undecided))

# ---- 4. a clean run is not blocked by an empty human table --------------
clean = os.path.join(tmp, "c.tex")
open(clean, "w").write("\\documentclass{article}\n\\begin{document}\n"
                       "A single sentence, complete.\n\\end{document}\n")
out2 = os.path.join(tmp, "run2")
r = run(["sh", RUNNER, clean, out2])
check("4. an empty human table does not fail the run", r.returncode == 0,
      "rc=%d\n%s" % (r.returncode, r.stdout[-200:]))
check("5. and the file is removed",
      not os.path.exists(os.path.join(out2, "human_todo.json")))

# ---- 5. a role the model refuses twice goes to the human table ----------
roles = os.path.join(tmp, "role_todo.json")
json.dump({"items": [{"fid": "MATH9", "answer": None, "asked": 2}]},
          open(roles, "w"))
table = os.path.join(tmp, "human_todo.json")
r = run([sys.executable, HUMAN, "--from-roles", roles, table])
doc = json.load(open(table, encoding="utf-8")) if os.path.exists(table) else {}
check("6. a twice-refused role lands in the human table",
      any(i["reason"] == "model_refused" for i in doc.get("items") or []),
      str(doc.get("counts")))

shutil.rmtree(tmp, ignore_errors=True)
bad = [x for x in RESULTS if not x[1]]
print("\n%d green, %d red" % (len(RESULTS) - len(bad), len(bad)))
sys.exit(1 if bad else 0)
