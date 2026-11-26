#!/usr/bin/env python3
"""S5 sampling, parallel: collect up to N sentences per role marker.

Each worker splits one paper and returns its matching sentences; the parent keeps the
first N per marker across papers (deterministic: papers processed in list order).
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
KEEP = {"theorem": "assertion", "lemma": "assertion", "proposition": "assertion",
        "corollary": "assertion", "claim": "assertion", "sublemma": "assertion",
        "fact": "assertion", "observation": "assertion", "definition": "definition",
        "notation": "notation", "convention": "notation", "terminology": "notation",
        "assumption": "setup", "hypothesis": "setup", "setting": "setup",
        "setup": "setup", "conjecture": "open", "question": "open"}
ROLE_KINDS = ("premise", "conclusion", "continuation", "leadin", "definition")


def purpose(env):
    return KEEP.get((env or "").strip().lower().rstrip("*"))


def work(job):
    pid, root, store, markers, per = job
    rc = split_one((pid, root, store))[1]
    if rc:
        return pid, rc, []
    d = os.path.join(store, pid)
    try:
        sents = [json.loads(l) for l in open(os.path.join(d, "sentences.jsonl"),
                                            encoding="utf-8") if l.strip()]
    except OSError:
        return pid, "no sentences", []
    by_unit = {}
    for i, s in enumerate(sents):
        by_unit.setdefault(s["unit"], []).append(i)
    units_order = sorted(by_unit, key=lambda u: by_unit[u][0])
    next_unit = {}
    for k, u in enumerate(units_order):
        next_unit[u] = units_order[k + 1] if k + 1 < len(units_order) else None
    pats = [(m, re.compile(m["regex"], re.I)) for m in markers]
    got = {}
    for i, s in enumerate(sents):
        text = (s.get("text") or "").strip()
        if not text or s.get("env") == "prose":
            continue
        pu = purpose(s.get("env"))
        order = by_unit[s["unit"]]
        idx = order.index(i)
        nu = next_unit.get(s["unit"])
        nxt_item = bool(nu and ITEM_RE.match(nu)
                        and ITEM_RE.match(nu).group(1) == s["unit"]) \
            and idx == len(order) - 1
        for m, rx in pats:
            if len(got.get(m["id"], [])) >= per:
                continue
            kind = m["kind"]
            if kind in ("premise", "conclusion") and pu == "definition":
                continue
            if kind == "continuation" and idx == 0:
                continue
            if kind == "definition" and pu != "definition":
                continue
            if kind == "leadin" and not nxt_item:
                continue
            target = text if m["position"] == "whole" else text.lower()
            if not rx.search(target):
                continue
            got.setdefault(m["id"], []).append(
                {"marker": m["id"], "kind": kind, "paper": pid, "sid": s["sid"],
                 "purpose": pu or s.get("env"), "text": text[:300]})
    shutil.rmtree(d, ignore_errors=True)
    return pid, 0, [(k, v) for k, v in got.items()]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", default="papers600.txt")
    ap.add_argument("--store", default=os.path.join(HERE, "..", "run-store"))
    ap.add_argument("--per", type=int, default=20)
    ap.add_argument("--jobs", type=int, default=12)
    ap.add_argument("--out", default="s5_items.json")
    a = ap.parse_args(argv)
    store = os.path.abspath(os.path.join(HERE, a.store))
    os.makedirs(store, exist_ok=True)
    markers = [m for m in json.load(open(MARKERS, encoding="utf-8"))
               if m["kind"] in ROLE_KINDS]
    ids = open(os.path.join(HERE, a.list), encoding="utf-8").read().split()
    man = {}
    with open(os.path.join(GTED, "newarticle", "manifest.tsv"), encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            c = line.rstrip("\n").split("\t")
            if len(c) >= 6:
                man[c[0]] = c[5]
    picked = {m["id"]: [] for m in markers}
    jobs = [(pid, man[pid], store, markers, a.per) for pid in ids if pid in man]
    with Pool(a.jobs) as pool:
        for pid, rc, blocks in pool.imap_unordered(work, jobs):
            for marker, rows in blocks:
                room = a.per - len(picked[marker])
                if room > 0:
                    picked[marker].extend(rows[:room])
    out = {"per": a.per, "papers": len(jobs),
           "items": {k: v for k, v in picked.items() if v}}
    json.dump(out, open(os.path.join(HERE, a.out), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    short = [k for k, v in picked.items() if len(v) < a.per]
    print("papers", len(jobs), "| markers", len(picked),
          "| items", sum(len(v) for v in picked.values()),
          "| short", len(short))


if __name__ == "__main__":
    main()
