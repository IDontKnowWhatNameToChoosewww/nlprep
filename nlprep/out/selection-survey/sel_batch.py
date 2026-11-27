#!/usr/bin/env python3
"""Run selection.py over the hundred-paper sample and aggregate its meta files.

    python3 out/selection-survey/sel_batch.py                # /tmp/sel100
    python3 out/selection-survey/sel_batch.py --runs DIR --twice

Writes out/selection-survey/select_100.json.  With --twice the selection files
are compared byte for byte, which is the plan's determinism gate.
"""
import argparse
import hashlib
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
SCRIPT = os.path.join(GTED, "nlprep", "scripts", "selection.py")
PAPERS = os.path.join(HERE, "papers.txt")


def digest(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()[:16]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--runs", default="/tmp/sel100")
    ap.add_argument("--twice", action="store_true")
    a = ap.parse_args(argv)
    ids = open(PAPERS, encoding="utf-8").read().split()
    total = {"papers": 0, "propositions": 0, "items": 0, "footnotes": 0,
             "unresolved_refs": 0, "cites": 0, "skipped": 0, "roles_pending": 0,
             "llm_pending": 0,
             "purposes": {}, "roles": {}, "carried": {}, "ledger": {},
             "questions": {}}
    same = 0
    for pid in ids:
        run = os.path.join(a.runs, pid)
        if not os.path.isdir(run):
            print("missing run:", pid)
            continue
        r = subprocess.run([sys.executable, SCRIPT, "--run", run, "--paper", pid],
                           capture_output=True, text=True)
        mpath = os.path.join(run, "selection.meta.json")
        if r.returncode != 0 or not os.path.exists(mpath):
            print("select failed for %s rc=%d: %s"
                  % (pid, r.returncode, (r.stderr or "")[-240:]))
            continue
        meta = json.load(open(mpath, encoding="utf-8"))
        total["papers"] += 1
        for k in ("propositions", "items", "footnotes", "unresolved_refs",
                  "cites", "roles_pending", "llm_pending"):
            total[k] += meta.get(k) or 0
        if meta.get("skipped"):
            total["skipped"] += 1
        for field in ("purposes", "roles", "carried", "ledger",
                      "questions"):
            for k, v in (meta.get(field) or {}).items():
                total[field][k] = total[field].get(k, 0) + v
        if a.twice:
            before = digest(os.path.join(run, "selection.jsonl"))
            subprocess.run([sys.executable, SCRIPT, "--run", run, "--paper", pid],
                           capture_output=True, text=True)
            if digest(os.path.join(run, "selection.jsonl")) == before:
                same += 1
    total["identical_twice"] = same if a.twice else None
    # An empty run directory used to produce an all-zero summary and write it over
    # the archived result; refuse instead of publishing zeros.
    if total["papers"] == 0:
        print("no paper was selected under %s; nothing written" % a.runs)
        return 2
    if total["papers"] < len(ids) // 2:
        print("only %d of %d papers were selected; nothing written"
              % (total["papers"], len(ids)))
        return 2
    out = os.path.join(HERE, "select_100.json")
    json.dump(total, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    open(out, "a", encoding="utf-8").write("\n")
    print(json.dumps(total, ensure_ascii=False, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
