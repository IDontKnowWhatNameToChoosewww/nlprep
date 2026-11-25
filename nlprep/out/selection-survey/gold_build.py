#!/usr/bin/env python3
"""Prefill the selection gold set (SELECTION-PLAN.md section 4).

Samples 150 propositions from the hundred-paper runs, stratified like the plan
says, and writes one JSON line per proposition to nlprep/data/selection_gold.jsonl.
Every sentence/context/target carries "keep": true as the prefill and
"by": "select.py"; a person edits the line in place, flips the keeps that are
wrong, and sets "reviewed": true and "by": "person" on that line.

    python3 out/selection-survey/gold_build.py --runs /tmp/sel100
    python3 out/selection-survey/gold_build.py --show 7      # read one line
"""
import argparse
import json
import os
import random
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
SCRIPT = os.path.join(GTED, "nlprep", "scripts", "select.py")
GOLD = os.path.join(GTED, "nlprep", "data", "selection_gold.jsonl")
PAPERS = os.path.join(HERE, "papers.txt")

# plan section 4: 150 propositions; 110 assertions, 25 definitions, the rest a
# few each, and within those thirty with items, thirty unresolved targets or
# introduction restatements are forced in
WANT = {"assertion": 110, "definition": 25, "open": 5, "notation": 5,
        "setup": 5}
EXTRA = {"items": 10, "unresolved": 10, "introduction": 10}


def load(run, pid):
    path = os.path.join(run, pid, "selection.jsonl")
    if not os.path.exists(path):
        return []
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def prefill(rec):
    out = dict(rec)
    out["sentences"] = [dict(s, keep=True, by="select.py") for s in rec["sentences"]]
    out["items"] = [dict(it, keep=True, by="select.py") for it in rec["items"]]
    out["context"] = [dict(c, keep=True, by="select.py") for c in rec["context"]]
    out["conventions"] = [dict(c, keep=True, by="select.py")
                          for c in rec.get("conventions") or []]
    out["carried"] = [dict(c, keep=True, by="select.py") for c in rec["carried"]]
    out["footnotes"] = [dict(c, keep=True, by="select.py") for c in rec["footnotes"]]
    out["reviewed"] = False
    out["by"] = "select.py"
    out.pop("unresolved_refs", None)
    out.pop("owned_by", None)
    return out


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--runs", default="/tmp/sel100")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--show", type=int, default=None, help="print one gold line")
    ap.add_argument("--force", action="store_true",
                    help="overwrite even when the gold set is already reviewed")
    ap.add_argument("--text", action="store_true",
                    help="with --show: print the sentence texts from the run")
    ap.add_argument("--stats", action="store_true", help="review progress")
    ap.add_argument("--todo", action="store_true", help="list unreviewed lines")
    a = ap.parse_args(argv)
    lines = [json.loads(l) for l in open(GOLD, encoding="utf-8") if l.strip()]
    if a.stats:
        done = sum(1 for r in lines if r.get("reviewed"))
        print("%d/%d reviewed" % (done, len(lines)))
        return 0
    if a.todo:
        for i, r in enumerate(lines):
            if not r.get("reviewed"):
                print("%3d  %-10s %-28s %s" % (i, r["paper"], r["id"],
                                               r["purpose"]))
        return 0
    if a.show is not None:
        rec = lines[a.show]
        if not a.text:
            print(json.dumps(rec, ensure_ascii=False, indent=1))
            return 0
        texts = {}
        spath = os.path.join(a.runs, rec["paper"], "sentences.jsonl")
        if os.path.exists(spath):
            for line in open(spath, encoding="utf-8"):
                if line.strip():
                    s = json.loads(line)
                    texts[s["sid"]] = (s.get("text") or "")[:160]
        print("#%d  %s  %s  [%s]" % (a.show, rec["paper"], rec["id"],
                                    rec["purpose"]))
        for s in rec["sentences"]:
            print("  %-5s %-12s keep=%-5s %s" % (s["sid"], s.get("role"),
                                                s.get("keep"), texts.get(s["sid"], "")))
        for it in rec["items"]:
            print("  item %-22s keep=%-5s %s" % (it["unit"], it.get("keep"),
                                                ["%s %s" % (x, texts.get(x, ""))
                                                 for x in it["sids"]]))
        for c in rec["context"]:
            print("  ctx  %-5s keep=%-5s %s" % (c["sid"], c.get("keep"),
                                                texts.get(c["sid"], "")))
        for c in rec["carried"]:
            print("  carry %-6s %-20s keep=%s %s" % (c.get("kind"), c.get("target"),
                                                   c.get("keep"), c.get("sids")))
        print("  reviewed=%s by=%s" % (rec.get("reviewed"), rec.get("by")))
        return 0

    if os.path.exists(GOLD) and not a.force:
        rows = [json.loads(l) for l in open(GOLD, encoding="utf-8") if l.strip()]
        if any(r.get("reviewed") for r in rows):
            print("gold is already reviewed (%d lines): use --force to rebuild "
                  "the prefill, or gold_import.py to bring a review back"
                  % len(rows))
            return 1
    ids = open(PAPERS, encoding="utf-8").read().split()
    pool = []
    for pid in ids:
        run = os.path.join(a.runs, pid)
        if not os.path.isdir(run):
            print("missing run:", pid)
            continue
        subprocess.run([sys.executable, SCRIPT, "--run", run, "--paper", pid],
                       capture_output=True, text=True)
        pool.extend(load(a.runs, pid))
    if not pool:
        print("no propositions: run sel_batch.py or the splitter first")
        return 1
    print("pool:", len(pool), "propositions from", len(ids), "papers")

    rng = random.Random(a.seed)
    picked, seen = [], set()

    def take(rec):
        key = (rec["paper"], rec["id"])
        if key not in seen:
            seen.add(key)
            picked.append(rec)

    # the forced groups first, then fill each purpose up to its share
    for kind in ("items", "unresolved", "introduction"):
        if kind == "items":
            cand = [r for r in pool if r["items"]]
        elif kind == "unresolved":
            cand = [r for r in pool if r.get("unresolved_refs")]
        else:
            cand = [r for r in pool
                    if (r.get("flags") or {}).get("in_introduction")]
        rng.shuffle(cand)
        for r in cand[:EXTRA[kind]]:
            take(r)

    def count(purpose):
        return sum(1 for r in picked if r["purpose"] == purpose)

    for purpose, want in WANT.items():
        cand = [r for r in pool if r["purpose"] == purpose]
        rng.shuffle(cand)
        for r in cand:
            if count(purpose) >= want:
                break
            take(r)

    os.makedirs(os.path.dirname(GOLD), exist_ok=True)
    with open(GOLD, "w", encoding="utf-8") as fh:
        for rec in picked:
            fh.write(json.dumps(prefill(rec), ensure_ascii=False) + "\n")
    print("gold lines:", len(picked), "->", GOLD)
    return 0


if __name__ == "__main__":
    sys.exit(main())
