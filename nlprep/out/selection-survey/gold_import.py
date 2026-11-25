#!/usr/bin/env python3
"""Import the reviewed gold into the canonical schema (SELECTION-PLAN.md §4).

The reviewer file (selection_gold_reviewed.jsonl) has its own shape -- arxiv_id,
label, kind, sentences with text, items with nested sentences, targets.  This
maps it onto the canonical shape select.py already uses, keeping the fields that
only the prefill knows (env, section, scope, flags, why, scope of a convention),
and writes nlprep/data/selection_gold.jsonl.

    python3 out/selection-survey/gold_import.py --reviewed PATH
"""
import argparse
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
GOLD = os.path.join(GTED, "nlprep", "data", "selection_gold.jsonl")
ARCHIVE = os.path.join(GTED, "nlprep", "data", "selection_gold_reviewed.jsonl")
PREFILL = os.path.join(HERE, "gold_prefill.jsonl")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--reviewed",
                    default="/mnt/c/Users/asus/Desktop/selection_gold_reviewed.jsonl")
    a = ap.parse_args(argv)
    rev = [json.loads(l) for l in open(a.reviewed, encoding="utf-8") if l.strip()]
    pre = [json.loads(l) for l in open(GOLD, encoding="utf-8") if l.strip()]
    pre_by = {(r["paper"], r["id"]): r for r in pre}
    shutil.copy(GOLD, PREFILL)          # the machine prefill, for gold_score.py
    shutil.copy(a.reviewed, ARCHIVE)

    out = []
    for r in rev:
        p = pre_by.get((r["arxiv_id"], r["label"]), {})
        why = {c["sid"]: c.get("why") for c in p.get("context") or []}
        scope = {c["sid"]: c.get("scope") for c in p.get("conventions") or []}
        rec = {"paper": r["arxiv_id"], "id": r["label"], "env": p.get("env"),
               "purpose": r.get("kind"), "asserted": r.get("asserted"),
               "title": p.get("title"), "section": p.get("section"),
               "section_scope": p.get("section_scope") or [],
               "sentences": [{"sid": s["sid"], "role": s.get("role"),
                              "keep": s.get("keep", True), "by": r.get("by")}
                             for s in r.get("sentences") or []],
               "items": [{"unit": it["label"],
                          "sids": [s["sid"] for s in it.get("sentences") or []],
                          "keep": it.get("keep", True)}
                         for it in r.get("items") or []],
               "context": [{"sid": c["sid"], "keep": c.get("keep", True),
                            "why": why.get(c["sid"], "notation-introduction")}
                           for c in r.get("context") or []],
               "conventions": [{"sid": c["sid"], "keep": c.get("keep", True),
                                "scope": scope.get(c["sid"]) or []}
                               for c in r.get("conventions") or []],
               "carried": [{"target": t["label"], "kind": t.get("type"),
                            "formula": t.get("math_id"),
                            "sids": [s["sid"] for s in t.get("sentences") or []],
                            "keep": t.get("keep", True)}
                           for t in r.get("targets") or []],
               "footnotes": [dict(f, keep=True) for f in p.get("footnotes") or []],
               "owned_by": [],
               "flags": p.get("flags") or {},
               "reviewed": r.get("reviewed"), "by": r.get("by")}
        out.append(rec)
    with open(GOLD, "w", encoding="utf-8") as fh:
        for rec in out:
            fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
    print("imported %d lines -> %s" % (len(out), GOLD))
    print("by:", sorted({r.get("by") for r in out}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
