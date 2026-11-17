#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Check the formula table itself, not just how many rows it has.

Every other check counts: fixed point, sentence count, formula count, the prose
word multiset.  A transform can pass all of them and still destroy content --
that is exactly what the rule that deleted ``{2}`` did: ``\\Phi_d^{-1}`` became
``\\Phi_d^``, the count did not move, and the fixed point held.

Two invariants that a lossy rewrite cannot satisfy:

  numbers   every number in the raw formula must appear in the expanded one
  commands  every control sequence in the raw must either appear in the
            expanded one or be one the handling table says is rewritten
  sites     every MATH/REF in a sentence must exist in the table, and every
            record must be reachable from a sentence

    python3 verify_formulas.py RUN_DIR     # a run_corpus output directory
"""
from __future__ import annotations

import collections
import glob
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)

NUM_RE = re.compile(r"\d+(?:\.\d+)?")
CMD_RE = re.compile(r"\\([A-Za-z@]+)")
SITE_RE = re.compile(r"(MATH\d+|REF\d+)")


def rewritten_names():
    """Names the handling table rewrites or drops; their disappearance is intended."""
    import latex2nl as L
    import normalize as N
    names = set()
    for attr in ("BARE_ONE", "BARE_DROP", "UNWRAP_ONE", "PLUMBING", "DEF_CMDS"):
        names |= set(getattr(N.Normalizer, attr))
    answers = json.load(open(N.ANSWERS_PATH, encoding="utf-8"))
    names |= set(answers.get("names") or {})
    for recs in (answers.get("papers") or {}).values():
        names |= set(recs)
    # formatting commands are rewritten on purpose: \textit{pr} becomes
    # \operatorname{pr}, and the letters are what carries the meaning
    names |= set(L.FORMAT_CMDS)
    # \text and its relatives become <TXT n> slots on purpose: the phrasing
    # leaves the formula and lands in the slot table
    names |= {"text", "textrm", "textup", "textsl", "textsf", "texttt",
              "textnormal", "textbf", "textit", "textsc", "mbox"}
    return {n.lower() for n in names}


def main():
    run = sys.argv[1] if len(sys.argv) > 1 else "/tmp/audit20"
    known = rewritten_names()
    lost_num = lost_cmd = orphan_site = 0
    orphan_marked = orphan_unmarked = 0
    papers = 0
    examples = []
    for fpath in sorted(glob.glob(os.path.join(run, "*", "formulas.json"))):
        pid = os.path.basename(os.path.dirname(fpath))
        doc = json.load(open(fpath, encoding="utf-8"))
        recs = doc["formulas"] if isinstance(doc, dict) else doc
        table = {r["id"]: r for r in recs}
        papers += 1
        for rec in recs:
            raw = rec.get("raw") or ""
            exp = rec.get("expanded") or ""
            # a drawing is one opaque record: its coordinates are not content
            if "diagram" in (rec.get("flags") or []) or \
                    exp.strip() == "\\operatorname{diagram}":
                continue
            # the text slots hold what was lifted out of the formula: a number
            # that left the formula for a slot has not been lost
            for slot in rec.get("text_slots") or []:
                exp += " " + (slot.get("raw") or "")
            have = collections.Counter(NUM_RE.findall(exp))
            for n in NUM_RE.findall(raw):
                if have[n]:
                    have[n] -= 1
                else:
                    lost_num += 1
                    if len(examples) < 6:
                        examples.append((pid, rec["id"], "number %s" % n,
                                         raw[:70], exp[:70]))
            havec = collections.Counter(c.lower()
                                        for c in CMD_RE.findall(exp))
            for c in CMD_RE.findall(raw):
                cl = c.lower()
                if cl in known:
                    continue
                if havec[cl]:
                    havec[cl] -= 1
                else:
                    lost_cmd += 1
                    if len(examples) < 12:
                        examples.append((pid, rec["id"], "\\" + c,
                                         raw[:70], exp[:70]))
        used = set()
        spath = os.path.join(os.path.dirname(fpath), "sentences.jsonl")
        for line in open(spath, encoding="utf-8"):
            for s in SITE_RE.findall(json.loads(line)["text"]):
                used.add(s)
                if s not in table:
                    orphan_site += 1
        for fid in set(table) - used:
            if table[fid].get("orphan"):
                orphan_marked += 1
            else:
                orphan_unmarked += 1

    print("papers=%d records=%d" % (papers, sum(
        1 for f in glob.glob(os.path.join(run, "*", "formulas.json"))
        for _ in [0])))
    print("numbers lost in a formula : %d" % lost_num)
    print("commands lost in a formula: %d" % lost_cmd)
    print("MATH/REF not in the table : %d" % orphan_site)
    print("records no sentence uses  : %d (marked orphan %d, unmarked %d)"
          % (orphan_marked + orphan_unmarked, orphan_marked, orphan_unmarked))
    if orphan_unmarked:
        print("  %d of them carry no anchor; S6 says this should be 0"
              % orphan_unmarked)
    for pid, fid, what, raw, exp in examples:
        print("   %s %s  lost %s\n      raw: %s\n      exp: %s"
              % (pid, fid, what, raw, exp))
    return 0


if __name__ == "__main__":
    sys.exit(main())
