#!/usr/bin/env python3
"""Sample the remaining S5 targets (context/convention/leadin) from the corpus."""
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


def purpose(env):
    return KEEP.get((env or "").strip().lower().rstrip("*"))


def work(job):
    pid, root, store, markers, per = job
    rc = split_one((pid, root, store))[1]
    if rc:
        return pid, []
    d = os.path.join(store, pid)
    try:
        sents = [json.loads(l) for l in open(os.path.join(d, "sentences.jsonl"),
                                            encoding="utf-8") if l.strip()]
    except OSError:
        return pid, []
    by_unit = {}
    for i, s in enumerate(sents):
        by_unit.setdefault(s["unit"], []).append(i)
    units_order = sorted(by_unit, key=lambda u: by_unit[u][0])
    nxt = {u: (units_order[k + 1] if k + 1 < len(units_order) else None)
           for k, u in enumerate(units_order)}
    pats = [(m, re.compile(m["regex"], re.I)) for m in markers]
    got = {}
    for i, s in enumerate(sents):
        text = (s.get("text") or "").strip()
        if not text:
            continue
        is_prose = s.get("env") == "prose"
        pu = purpose(s.get("env"))
        order = by_unit[s["unit"]]
        idx = order.index(i)
        nu = nxt.get(s["unit"])
        nxt_item = bool(nu and ITEM_RE.match(nu)
                        and ITEM_RE.match(nu).group(1) == s["unit"]) \
            and idx == len(order) - 1
        for m, rx in pats:
            if len(got.get(m["id"], [])) >= per:
                continue
            kind = m["kind"]
            if kind in ("context", "convention") and not is_prose:
                continue
            if kind == "leadin" and not nxt_item:
                continue
            if kind in ("premise", "conclusion") and pu == "definition":
                continue
            target = text if m["position"] == "whole" else text.lower()
            if not rx.search(target):
                continue
            got.setdefault(m["id"], []).append(
                {"marker": m["id"], "kind": kind, "paper": pid, "sid": s["sid"],
                 "purpose": pu or s.get("env"), "text": text[:300]})
    shutil.rmtree(d, ignore_errors=True)
    return pid, [(k, v) for k, v in got.items()]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", default="papers_all.txt")
    ap.add_argument("--store", default=os.path.join(HERE, "..", "run-store"))
    ap.add_argument("--per", type=int, default=20)
    ap.add_argument("--jobs", type=int, default=12)
    ap.add_argument("--chunk", type=int, default=200)
    ap.add_argument("--min", type=int, default=12, help="goal per marker")
    ap.add_argument("--max-chunks", type=int, default=15)
    ap.add_argument("--ids", default=None, help="comma separated marker ids")
    ap.add_argument("--ids-file", default=None, help="one marker id per line")
    ap.add_argument("--out", default="s5_extra_items.json")
    a = ap.parse_args(argv)
    store = os.path.abspath(os.path.join(HERE, a.store))
    os.makedirs(store, exist_ok=True)
    allm = {m["id"]: m for m in json.load(open(MARKERS, encoding="utf-8"))}
    base = json.load(open(os.path.join(HERE, "s5_items.json"),
                          encoding="utf-8"))["items"]
    if a.ids_file:
        ids = [x.strip() for x in open(os.path.join(HERE, a.ids_file),
                                       encoding="utf-8") if x.strip()]
    elif a.ids:
        ids = [x for x in a.ids.split(",") if x]
    else:
        targets = []
        for mid, m in allm.items():
            v = m.get("s5")
            ok = isinstance(v, (int, float)) and v >= 0.95
            if m["certainty"] == "certain" and not ok:
                targets.append(mid)
        ids = targets
    have = {mid: len(base.get(mid, [])) for mid in ids}
    markers = [allm[mid] for mid in ids if mid in allm]
    man = {}
    with open(os.path.join(GTED, "newarticle", "manifest.tsv"), encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            c = line.rstrip("\n").split("\t")
            if len(c) >= 6:
                man[c[0]] = c[5]
    papers = open(os.path.join(HERE, a.list), encoding="utf-8").read().split()
    picked = {mid: [] for mid in have}

    goal = min(a.per, a.min)

    def full():
        return all(have[mid] + len(picked[mid]) >= goal for mid in ids)

    for chunk_no, start in enumerate(range(0, len(papers), a.chunk)):
        if full() or chunk_no >= a.max_chunks:
            break
        block = [p for p in papers[start:start + a.chunk] if p in man]
        jobs = [(pid, man[pid], store, markers, a.per) for pid in block]
        with Pool(a.jobs) as pool:
            for pid, blocks in pool.imap_unordered(work, jobs):
                for mid, rows in blocks:
                    room = goal - have[mid] - len(picked[mid])
                    if room > 0 and mid in picked:
                        picked[mid].extend(rows[:room])
    out = {"per": a.per, "items": {k: v for k, v in picked.items() if v}}
    json.dump(out, open(os.path.join(HERE, a.out), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    print("targets", len(ids), "| new items", {k: len(v) for k, v in picked.items()})


if __name__ == "__main__":
    main()
