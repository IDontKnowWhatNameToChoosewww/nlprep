#!/usr/bin/env python3
"""Broad candidate inventory for the keyword table (survey first, review later).

Unlike markers_stream.py this does NOT filter by the current table: it counts
every sentence opening (1-3 words) and every occurrence of a fixed connective
list, on a paper sample, with examples.  The review pass then decides roles.

    python3 markers_inventory.py --list papers1000.txt --store ../run-store \\
        --chunk 250 --jobs 12 --state markers_inventory_state.json
"""
import argparse
import json
import os
import re
import shutil
from collections import Counter
from multiprocessing import Pool

from markers_stream import split_one

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
LABEL_RE = re.compile(r"^\s*(?:\((?:\w{1,4})\)|[A-Za-z0-9]{1,4}\.)\s+")
WORD = re.compile(r"[A-Za-z][A-Za-z'-]*")

CONNECTIVES = """
we have|we get|we obtain|we conclude|we deduce|we claim|we show|we prove|we see|
we note|we remark|we assume|we suppose|we fix|we define|we denote|we write|we put|
we set|we use|we need|we may|we can|we will|we now|we first|we also|we further|
it follows|it remains|it suffices|it is easy|it is clear|it is well known|
note that|observe that|recall that|notice that|remark that|
moreover|furthermore|further|in addition|in particular|also|similarly|
more generally|on the other hand|on the contrary|in other words|as a result|
as a consequence|as above|as before|as usual|as required|as desired|
therefore|thus|hence|consequently|since|because|so that|if and only if|
there is|there are|there exists|there exist|
for every|for each|for all|for any|for some|
the following|the above|the same|respectively|such that|whenever|
in this section|in this paper|in the sequel|for the rest|throughout|from now on|
unless otherwise|without loss|suppose that|assume that|given that|
this completes|this proves|this shows|this gives|this implies|this means|
one can|one obtains|one has|let us|
""".replace("\n", "").split("|")


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", default="papers1000.txt")
    ap.add_argument("--store", default=os.path.join(HERE, "..", "run-store"))
    ap.add_argument("--chunk", type=int, default=250)
    ap.add_argument("--jobs", type=int, default=12)
    ap.add_argument("--state", default="markers_inventory_state.json")
    a = ap.parse_args(argv)
    store = os.path.abspath(os.path.join(HERE, a.store))
    os.makedirs(store, exist_ok=True)
    conn = [c.strip() for c in CONNECTIVES if c.strip()]
    conn_rx = [(c, re.compile(r"\b" + re.escape(c) + r"\b", re.I)) for c in conn]
    ids = open(os.path.join(HERE, a.list), encoding="utf-8").read().split()
    man = {}
    with open(os.path.join(GTED, "newarticle", "manifest.tsv"), encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            c = line.rstrip("\n").split("\t")
            if len(c) >= 6:
                man[c[0]] = c[5]
    path = os.path.join(HERE, a.state)
    state = (json.load(open(path, encoding="utf-8")) if os.path.exists(path)
             else {"open1": {}, "open2": {}, "open3": {}, "conn": {},
                   "examples": {}, "statements": 0, "prose": 0,
                   "done": [], "failed": [], "papers": 0})
    done = set(state["done"])
    todo = [p for p in ids if p not in done]
    print("todo %d of %d" % (len(todo), len(ids)), flush=True)
    for start in range(0, len(todo), a.chunk):
        block = todo[start:start + a.chunk]
        jobs = [(pid, man[pid], store) for pid in block if pid in man]
        with Pool(a.jobs) as pool:
            for pid, rc, sec in pool.imap_unordered(split_one, jobs):
                if rc:
                    state["failed"].append({"paper": pid, "why": str(rc)})
        for pid in block:
            sp = os.path.join(store, pid, "sentences.jsonl")
            if not os.path.exists(sp):
                state["done"].append(pid)
                shutil.rmtree(os.path.join(store, pid), ignore_errors=True)
                continue
            for line in open(sp, encoding="utf-8"):
                if not line.strip():
                    continue
                s = json.loads(line)
                text = (s.get("text") or "").strip()
                if not text:
                    continue
                is_prose = s.get("env") == "prose"
                state["prose" if is_prose else "statements"] += 1
                body = LABEL_RE.sub("", text)
                words = WORD.findall(body)
                for n, key in ((1, "open1"), (2, "open2"), (3, "open3")):
                    if len(words) >= n:
                        k = " ".join(w.lower() for w in words[:n])
                        d = state[key]
                        d[k] = d.get(k, 0) + 1
                        if len(state["examples"].setdefault(k, [])) < 2:
                            state["examples"][k].append(text[:110])
                for c, rx in conn_rx:
                    if rx.search(text):
                        d = state["conn"]
                        d[c] = d.get(c, 0) + 1
                        if len(state["examples"].setdefault(c, [])) < 2:
                            state["examples"][c].append(text[:110])
            shutil.rmtree(os.path.join(store, pid), ignore_errors=True)
            state["done"].append(pid)
        state["papers"] += len(block)
        tmp = path + ".tmp"
        json.dump(state, open(tmp, "w", encoding="utf-8"), ensure_ascii=False)
        os.replace(tmp, path)
        print("chunk %d: papers %d statements %d"
              % (start, state["papers"], state["statements"]), flush=True)
    print("done", len(state["done"]), "failed", len(state["failed"]))


if __name__ == "__main__":
    main()
