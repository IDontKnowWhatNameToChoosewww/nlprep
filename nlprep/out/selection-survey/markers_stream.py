#!/usr/bin/env python3
"""Run the splitter and the keyword survey in one resumable pass.

/tmp is wiped when WSL restarts, so the run directory lives under
nlprep/out/run-store (gitignored) and is deleted after each chunk; what is kept
is the cumulative count file, which makes the pass resumable and small.

    python3 markers_stream.py --list papers_all.txt --store ../run-store \\
        --chunk 200 --jobs 8 --state markers_all_state.json
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import time
from collections import Counter
from multiprocessing import Pool

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
S = os.path.join(GTED, "nlprep", "scripts")
MARKERS = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
LABEL_RE = re.compile(r"^\s*(?:\((?:\w{1,4})\)|[A-Za-z0-9]{1,4}\.)\s+")
ROLE_KINDS = ("premise", "conclusion", "continuation", "leadin", "definition")
CTX_KINDS = ("context", "convention")


def split_one(job):
    pid, root, store = job
    d = os.path.join(store, pid)
    if os.path.exists(os.path.join(d, "sentences.jsonl")):
        return pid, 0, 0.0
    os.makedirs(d, exist_ok=True)
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    src = os.path.join(GTED, "newarticle", pid, root)
    t = time.time()
    try:
        r1 = subprocess.run([sys.executable, "-X", "utf8", S + "/normalize.py", src,
                             "-o", d + "/normalized.tex", "--stats",
                             d + "/normalize-stats.json", "--paper-id", pid],
                            capture_output=True, text=True, env=env, timeout=300)
    except subprocess.TimeoutExpired:
        return pid, "normalize timeout", time.time() - t
    if r1.returncode:
        return pid, "normalize %d" % r1.returncode, time.time() - t
    try:
        r2 = subprocess.run([sys.executable, "-X", "utf8", S + "/latex2nl.py",
                             d + "/normalized.tex", "-o", d, "--canonical",
                             "--paper-id", pid], capture_output=True, text=True,
                            env=env, timeout=300)
    except subprocess.TimeoutExpired:
        return pid, "latex2nl timeout", time.time() - t
    if r2.returncode:
        return pid, "latex2nl %d" % r2.returncode, time.time() - t
    return pid, 0, time.time() - t


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", default="papers_all.txt")
    ap.add_argument("--store", default=os.path.join(HERE, "..", "run-store"))
    ap.add_argument("--chunk", type=int, default=200)
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--state", default="markers_all_state.json")
    ap.add_argument("--certain-only", action="store_true")
    ap.add_argument("--exclude-new", action="store_true")
    a = ap.parse_args(argv)
    store = os.path.abspath(os.path.join(HERE, a.store))
    os.makedirs(store, exist_ok=True)
    markers = json.load(open(MARKERS, encoding="utf-8"))
    if a.certain_only:
        markers = [m for m in markers if m.get("certainty", "certain") == "certain"]
    if a.exclude_new:
        markers = [m for m in markers
                   if m.get("source") != "1,000 篇普查（2026-11-26）"]
    patterns = [(m, re.compile(m["regex"], re.I)) for m in markers]
    ids = open(os.path.join(HERE, a.list), encoding="utf-8").read().split()
    man = {}
    with open(os.path.join(GTED, "newarticle", "manifest.tsv"), encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            c = line.rstrip("\n").split("\t")
            if len(c) >= 6:
                man[c[0]] = c[5]

    state_path = os.path.join(HERE, a.state)
    if os.path.exists(state_path):
        state = json.load(open(state_path, encoding="utf-8"))
    else:
        state = {"counts": {m["id"]: 0 for m in markers}, "examples": {},
                 "openings": {}, "phrases": {}, "ctx_openings": {},
                 "statements": 0, "covered": 0, "prose": 0, "prose_covered": 0,
                 "papers": 0, "failed": [], "done": []}
    done = set(state["done"])
    todo = [p for p in ids if p not in done]
    print("all %d, done %d, todo %d" % (len(ids), len(done), len(todo)),
          flush=True)

    for start in range(0, len(todo), a.chunk):
        block = todo[start:start + a.chunk]
        jobs = [(pid, man[pid], store) for pid in block if pid in man]
        t0 = time.time()
        with Pool(a.jobs) as pool:
            for pid, rc, sec in pool.imap_unordered(split_one, jobs):
                if rc:
                    state["failed"].append({"paper": pid, "why": str(rc)})
        # scan the chunk
        for pid in block:
            path = os.path.join(store, pid, "sentences.jsonl")
            if not os.path.exists(path):
                state["done"].append(pid)
                continue
            for line in open(path, encoding="utf-8"):
                if not line.strip():
                    continue
                s = json.loads(line)
                text = (s.get("text") or "").strip()
                if not text:
                    continue
                is_prose = s.get("env") == "prose"
                hit = False
                for m, rx in patterns:
                    if m["kind"] in ROLE_KINDS and is_prose:
                        continue
                    if m["kind"] in CTX_KINDS and not is_prose:
                        continue
                    target = text if m["position"] == "whole" else text.lower()
                    if rx.search(target):
                        state["counts"][m["id"]] += 1
                        if len(state["examples"].setdefault(m["id"], [])) < 2:
                            state["examples"][m["id"]].append(text[:110])
                        hit = True
                body = LABEL_RE.sub("", text)
                words = re.findall(r"[A-Za-z][A-Za-z'-]*", body)
                if is_prose:
                    state["prose"] += 1
                    if hit:
                        state["prose_covered"] += 1
                    elif words:
                        k = words[0].lower()
                        state["ctx_openings"][k] = state["ctx_openings"].get(k, 0) + 1
                else:
                    state["statements"] += 1
                    if hit:
                        state["covered"] += 1
                    elif words:
                        k = words[0].lower()
                        state["openings"][k] = state["openings"].get(k, 0) + 1
                        for n in (2, 3):
                            if len(words) >= n:
                                k2 = " ".join(w.lower() for w in words[:n])
                                state["phrases"][k2] = state["phrases"].get(k2, 0) + 1
                                if len(state["examples"].setdefault(k2, [])) < 2:
                                    state["examples"][k2].append(text[:110])
            state["done"].append(pid)
        state["papers"] += len(block)
        for pid in block:
            shutil.rmtree(os.path.join(store, pid), ignore_errors=True)
        tmp = state_path + ".tmp"
        json.dump(state, open(tmp, "w", encoding="utf-8"), ensure_ascii=False)
        os.replace(tmp, state_path)
        print("chunk %d-%d: %d papers, %.1fs | statements %d covered %d (%.1f%%)"
              % (start, start + len(block), len(block), time.time() - t0,
                 state["statements"], state["covered"],
                 100.0 * state["covered"] / max(1, state["statements"])), flush=True)
    print("done: %d papers, failed %d" % (len(state["done"]), len(state["failed"])))


if __name__ == "__main__":
    main()
