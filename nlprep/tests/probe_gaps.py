#!/usr/bin/env python3
"""Probes for the ledger and the output checks (GAPS.md step 1)."""
import json
import os
import shutil
import subprocess
import sys

GTED = "/home/roger/gted"
SCRIPT = os.path.join(GTED, "nlprep", "scripts", "verify_output.py")
RESULTS = []


def check(label, ok, detail=""):
    RESULTS.append((label, ok))
    print("  %-58s %s%s" % (label, "green" if ok else "RED",
                            ("  " + detail) if not ok else ""))


def run(args, cwd=GTED):
    return subprocess.run(args, capture_output=True, text=True, cwd=cwd)


# ---- 1. the registry refuses an unregistered kind ------------------------
r = run([sys.executable, SCRIPT, "--self-test"])
check("1. the ledger refuses an unregistered kind",
      r.returncode == 0 and "unregistered kind is refused" in r.stdout,
      r.stdout[-160:] + r.stderr[-120:])

# ---- 2. every kind in the table has a route and a gate ------------------
kinds = json.load(open(os.path.join(GTED, "nlprep/data/issue_kinds.json"),
                       encoding="utf-8"))["kinds"]
bad = [k for k, v in kinds.items()
       if v.get("route") not in ("code", "human", "check", "ledger")
       and not str(v.get("route", "")).startswith("todo:")]
check("2. every registered kind has a destination", not bad, str(bad))
check("3. every registered kind declares a gate",
      all(v.get("gate") in ("hard", "soft", "none") for v in kinds.values()),
      str([k for k, v in kinds.items() if v.get("gate") not in
           ("hard", "soft", "none")]))

# ---- 3. C1 catches a lead-in that was cut -------------------------------
tmp = "/tmp/probe_gaps"
shutil.rmtree(tmp, ignore_errors=True)
os.makedirs(tmp)
paper = os.path.join(tmp, "m1.tex")
open(paper, "w").write("In the following, we consider the map\n"
                       "\\[ f\\colon X\\to Y \\]\n"
                       "defined by $f(x)=x^2$.\n")
out = os.path.join(tmp, "run")
r = run(["sh", "nlprep/nlprep.sh", "paper", paper, out, "--no-ask"])
check("4. the runner exits 1 when a hard check hits", r.returncode == 1,
      "rc=%d\n%s" % (r.returncode, r.stdout[-200:]))
issues_path = os.path.join(out, "issues.json")
doc = json.load(open(issues_path, encoding="utf-8")) if os.path.exists(issues_path) else {}
check("5. the ledger is written with counts",
      doc.get("counts", {}).get("check:C1", 0) >= 1, str(doc.get("counts")))
check("6. the summary prints the status",
      "status         : failed" in r.stdout, r.stdout[-160:])

# ---- 4. a clean run with pending questions exits 3 ----------------------
clean = os.path.join(tmp, "clean.tex")
# a text slot no role table knows: with --no-ask it stays a question
open(clean, "w").write("We have $f(x)=\\text{qqqq}(y)$. The result follows.\n")
out2 = os.path.join(tmp, "run2")
r = run(["sh", "nlprep/nlprep.sh", "paper", clean, out2, "--no-ask"])
check("7. pending questions exit 3 (not 1)", r.returncode == 3,
      "rc=%d\n%s" % (r.returncode, r.stdout[-200:]))

shutil.rmtree(tmp, ignore_errors=True)
bad = [x for x in RESULTS if not x[1]]
print("\n%d green, %d red" % (len(RESULTS) - len(bad), len(bad)))
sys.exit(1 if bad else 0)
