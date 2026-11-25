"""Run the current splitter on the 100-paper selection sample and measure what
the selection rules need.  Read-only on the corpus; outputs under /tmp/sel100."""
import json, os, re, subprocess, sys, collections, time
from multiprocessing import Pool

GTED = "/home/roger/gted"
S = GTED + "/nlprep/scripts"
OUT = "/tmp/sel100"
papers = open(GTED + "/nlprep/out/selection-survey/papers.txt").read().split()
man = {}
for line in open(GTED + "/newarticle/manifest.tsv", encoding="utf-8"):
    c = line.rstrip("\n").split("\t")
    if len(c) >= 6: man[c[0]] = c[5]

def run(pid):
    d = os.path.join(OUT, pid)
    if os.path.exists(os.path.join(d, "sentences.jsonl")):
        return pid, 0, 0.0
    os.makedirs(d, exist_ok=True)
    src = os.path.join(GTED, "newarticle", pid, man.get(pid, ""))
    t = time.time()
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    r1 = subprocess.run([sys.executable, "-X", "utf8", S + "/normalize.py", src, "-o", d + "/normalized.tex",
                         "--stats", d + "/normalize-stats.json", "--paper-id", pid],
                        capture_output=True, text=True, env=env, timeout=1800)
    if r1.returncode:
        return pid, "normalize %d" % r1.returncode, time.time() - t
    r2 = subprocess.run([sys.executable, "-X", "utf8", S + "/latex2nl.py", d + "/normalized.tex", "-o", d,
                         "--canonical", "--paper-id", pid],
                        capture_output=True, text=True, env=env, timeout=1800)
    return pid, (r2.returncode or 0), time.time() - t

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    t0 = time.time()
    with Pool(10) as pool:
        res = pool.map(run, papers, chunksize=1)
    bad = [(p, rc) for p, rc, _ in res if rc]
    json.dump({"papers": len(papers), "failed": bad, "seconds": round(time.time() - t0, 1)},
              open(OUT + "/_run.json", "w"), indent=1)
    print("papers", len(papers), "failed", len(bad), "seconds", round(time.time() - t0, 1))
    for p, rc in bad: print("  ", p, rc)
