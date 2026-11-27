#!/usr/bin/env python3
"""Audit the keyword table on a paper list, chunk by chunk, resumable.

A match is only audited where selection.py would assign that role at all:
a premise/conclusion word inside a definition unit is not applicable, nor a
continuation as the first sentence, nor a definition word outside a definition
unit, nor a leadin whose next unit is not an item.  Within that scope a
violation is a real contradiction (a "conclusion" that is followed by the
items it announces, a leadin with nothing to announce, ...).

    python3 markers_audit_stream.py --list papers600.txt --store ../run-store \\
        --chunk 200 --jobs 10 --state markers_audit_600_state.json
"""
import argparse
import json
import os
import re
import shutil
from multiprocessing import Pool

from markers_stream import split_one

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MARKERS = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
ITEM_RE = re.compile(r"^(.*?)/item\d+$")
LABEL_RE = re.compile(r"^\s*(?:\((?:\w{1,4})\)|[A-Za-z0-9]{1,4}\.)\s+")
KEEP = {"theorem": "assertion", "lemma": "assertion", "proposition": "assertion",
        "corollary": "assertion", "claim": "assertion", "sublemma": "assertion",
        "fact": "assertion", "observation": "assertion", "definition": "definition",
        "notation": "notation", "convention": "notation", "terminology": "notation",
        "assumption": "setup", "hypothesis": "setup", "setting": "setup",
        "setup": "setup", "conjecture": "open", "question": "open"}
ROLE_KINDS = ("premise", "conclusion", "continuation", "leadin", "definition")
CTX_KINDS = ("context", "convention")


def purpose(env):
    return KEEP.get((env or "").strip().lower().rstrip("*"))


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", default="papers600.txt")
    ap.add_argument("--store", default=os.path.join(HERE, "..", "run-store"))
    ap.add_argument("--chunk", type=int, default=200)
    ap.add_argument("--jobs", type=int, default=10)
    ap.add_argument("--state", default="markers_audit_600_state.json")
    a = ap.parse_args(argv)
    store = os.path.abspath(os.path.join(HERE, a.store))
    os.makedirs(store, exist_ok=True)
    markers = json.load(open(MARKERS, encoding="utf-8"))
    patterns = [(m, re.compile(m["regex"], re.I)) for m in markers]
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
             else {"stats": {m["id"]: {"matches": 0, "applicable": 0, "bad": 0,
                                       "why": {}} for m in markers},
                   "examples": {}, "done": [], "failed": [], "papers": 0})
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
            sents = [json.loads(l) for l in open(sp, encoding="utf-8") if l.strip()]
            by_unit = {}
            for i, s in enumerate(sents):
                by_unit.setdefault(s["unit"], []).append(i)
            units_order = sorted(by_unit, key=lambda u: by_unit[u][0])
            next_unit = {}
            for k, u in enumerate(units_order):
                next_unit[u] = units_order[k + 1] if k + 1 < len(units_order) else None
            for i, s in enumerate(sents):
                text = (s.get("text") or "").strip()
                if not text:
                    continue
                pu = purpose(s.get("env"))
                is_prose = s.get("env") == "prose"
                order = by_unit[s["unit"]]
                idx = order.index(i)
                first = idx == 0
                nu = next_unit.get(s["unit"])
                nxt_item = bool(nu and ITEM_RE.match(nu)
                                and ITEM_RE.match(nu).group(1) == s["unit"])
                last = idx == len(order) - 1
                nxt_item = nxt_item and last
                for m, rx in patterns:
                    if m["kind"] in ROLE_KINDS and is_prose:
                        continue
                    if m["kind"] in CTX_KINDS and not is_prose:
                        continue
                    target = text if m["position"] == "whole" else text.lower()
                    if not rx.search(target):
                        continue
                    st = state["stats"][m["id"]]
                    st["matches"] += 1
                    applicable = True
                    why = None
                    if m["kind"] in ("premise", "conclusion") and pu == "definition":
                        applicable = False
                    elif m["kind"] == "continuation" and first:
                        applicable = False
                    elif m["kind"] == "definition" and pu != "definition":
                        applicable = False
                    elif m["kind"] == "leadin" and not nxt_item:
                        applicable = False
                    elif (m["kind"] == "conclusion" and nxt_item
                          and text.rstrip().endswith(":")):
                        # only an announcement ending in ":" is a leadin shape;
                        # "Therefore X holds." before an item list is a normal
                        # conclusion
                        why = "conclusion before the items it announces"
                    if not applicable:
                        continue
                    st["applicable"] += 1
                    if why:
                        st["bad"] += 1
                        st["why"][why] = st["why"].get(why, 0) + 1
                        if len(state["examples"].setdefault(m["id"], [])) < 2:
                            state["examples"][m["id"]].append(
                                [pid, s["sid"], text[:100], why])
            shutil.rmtree(os.path.join(store, pid), ignore_errors=True)
            state["done"].append(pid)
        state["papers"] += len(block)
        tmp = path + ".tmp"
        json.dump(state, open(tmp, "w", encoding="utf-8"), ensure_ascii=False)
        os.replace(tmp, path)
        bad = sum(v["bad"] for v in state["stats"].values())
        app = sum(v["applicable"] for v in state["stats"].values())
        print("chunk %d: papers %d | applicable %d bad %d"
              % (start, state["papers"], app, bad), flush=True)
    print("done", len(state["done"]), "failed", len(state["failed"]))


if __name__ == "__main__":
    main()
