#!/usr/bin/env python3
"""Run the splitter on a paper list into /tmp/selNNN (generic).

    python3 sel_run.py --list papers200.txt --out /tmp/sel200 --jobs 12
"""
import argparse
import json
import os
import subprocess
import sys
import time
from multiprocessing import Pool

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
S = os.path.join(GTED, "nlprep", "scripts")


def run(job):
    pid, root, out, _skip = job
    d = os.path.join(out, pid)
    if os.path.exists(os.path.join(d, "sentences.jsonl")):
        return pid, 0, 0.0
    os.makedirs(d, exist_ok=True)
    t = time.time()
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    src = os.path.join(GTED, "newarticle", pid, root)
    r1 = subprocess.run([sys.executable, "-X", "utf8", S + "/normalize.py", src,
                         "-o", d + "/normalized.tex", "--stats",
                         d + "/normalize-stats.json", "--paper-id", pid],
                        capture_output=True, text=True, env=env, timeout=1800)
    if r1.returncode:
        return pid, "normalize %d" % r1.returncode, time.time() - t
    r2 = subprocess.run([sys.executable, "-X", "utf8", S + "/latex2nl.py",
                         d + "/normalized.tex", "-o", d, "--canonical",
                         "--paper-id", pid], capture_output=True, text=True,
                        env=env, timeout=1800)
    if r2.returncode:
        return pid, "latex2nl %d" % r2.returncode, time.time() - t
    return pid, 0, time.time() - t


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--jobs", type=int, default=12)
    a = ap.parse_args(argv)
    ids = open(os.path.join(HERE, a.list), encoding="utf-8").read().split()
    man = {}
    with open(os.path.join(GTED, "newarticle", "manifest.tsv"), encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            c = line.rstrip("\n").split("\t")
            if len(c) >= 6:
                man[c[0]] = c[5]
    os.makedirs(a.out, exist_ok=True)
    jobs = [(pid, man[pid], a.out, set()) for pid in ids if pid in man]
    t0 = time.time()
    failed = 0
    with Pool(a.jobs) as pool:
        for pid, rc, sec in pool.imap_unordered(run, jobs):
            if rc:
                failed += 1
                print("FAIL", pid, rc)
    print("papers %d failed %d seconds %.1f" % (len(jobs), failed, time.time() - t0))


if __name__ == "__main__":
    main()
