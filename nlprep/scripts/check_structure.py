#!/usr/bin/env python3
"""Mechanical checks for the structural mistakes found in review-30.

    python3 check_structure.py --answers out/structure-100/answers-100.json \
        --items /tmp/st100b/items.jsonl --review out/structure-100/review-30-verdicts.csv

Rules (form-level only; they flag, they do not decide):
  R1  a leading In this case / In that case / Under this assumption must appear in every
      atom text it constrains;
  R2  a sentence starting with Let that names two objects must keep "Let" in each atom
      (or stay one atom);
  R3  "if and only if" requires ↔ in the formula;
  R4  a "where" clause must appear in at least one atom text;
  R5  an atom may not start with "as induced by" (missing subject);
  R6  a leading While / Although / Whereas is a concessive marker: flag for review.
"""
from __future__ import annotations

import argparse
import csv
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import ask_structure_lean as L  # noqa: E402


def atom_texts(rec):
    out = []
    for val in (rec.get("atoms") or {}).values():
        out.append(val.get("text") if isinstance(val, dict) else val)
    return [t for t in out if isinstance(t, str)]


def check(text, rec):
    flags = []
    low = text.lower()
    phrases = atom_texts(rec)
    m = re.match(r"\s*(in that case|in this case|under this assumption|"
                 r"in the case)\b", low)
    if m:
        for t in phrases:
            if m.group(1) not in t.lower():
                flags.append("R1 condition phrase %r missing from atom %r"
                             % (m.group(1), t[:40]))
    if re.match(r"\s*let\b", low) and " and " in low and len(phrases) > 1:
        for t in phrases:
            if not t.lower().startswith("let"):
                flags.append("R2 Let does not govern atom %r" % t[:50])
    if "if and only if" in low and "↔" not in (rec.get("formula") or ""):
        flags.append("R3 if-and-only-if without ↔")
    if " where " in low and not any("where" in t.lower() for t in phrases):
        flags.append("R4 where clause not attached to any atom")
    if " in which " in low and not any("in which" in t.lower()
                                       for t in phrases):
        flags.append("R4b in-which scope not attached to any atom")
    if m and "→" not in (rec.get("formula") or "") and not rec.get("inferences"):
        flags.append("R8 leading condition not represented in the formula")
    if ", which " in low and len(phrases) <= 1:
        flags.append("R9 a second assertion after ', which' may be missing")
    VERB = re.compile(
        r"^(is|are|was|were|has|have|had|applies|holds|gives|give|induces|"
        r"exists|exist|forms|form|satisfies|contains|follows|remains|"
        r"concentrated|trivial)\b")
    for t in phrases:
        if VERB.match(t.strip()):
            flags.append("R7 atom starts with a verb, no subject: %r" % t[:40])
    for t in phrases:
        if t.lower().startswith("as induced by"):
            flags.append("R5 atom starts with 'as induced by' (no subject)")
    if re.match(r"\s*(while|although|whereas)\b", low):
        flags.append("R6 concessive lead: check the relation is not an implication")
    return flags


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--answers", required=True)
    ap.add_argument("--items", required=True)
    ap.add_argument("--review", default=None)
    ap.add_argument("--out", default=None)
    a = ap.parse_args(argv)
    items = [json.loads(l) for l in open(a.items, encoding="utf-8") if l.strip()]
    by_key = {L.key(it["id"], it["text"]): it for it in items}
    doc = json.load(open(a.answers, encoding="utf-8"))
    answers = doc.get("answers") or {}
    rows = []
    for k, rec in answers.items():
        it = by_key.get(k)
        if not it:
            continue
        flags = check(it["text"], rec)
        rows.append({"id": it["id"], "flags": flags})
    summary = {"answers": len(rows), "flagged": sum(1 for r in rows if r["flags"])}
    if a.review:
        verdict = {r["id"]: r["verdict"] for r in
                   csv.DictReader(open(a.review, encoding="utf-8-sig"))}
        known = [r for r in rows if r["id"] in verdict]
        wrong = [r for r in known if verdict[r["id"]] == "结构错"]
        right = [r for r in known if verdict[r["id"]] == "结构对"]
        summary.update({
            "reviewed": len(known),
            "wrong": len(wrong), "wrong_flagged": sum(1 for r in wrong if r["flags"]),
            "right": len(right), "right_flagged": sum(1 for r in right if r["flags"]),
        })
        summary["wrong_ids_flagged"] = [r["id"] for r in wrong if r["flags"]]
        summary["wrong_ids_missed"] = [r["id"] for r in wrong if not r["flags"]]
        summary["right_ids_flagged"] = [r["id"] for r in right if r["flags"]]
    if a.out:
        json.dump(summary, open(a.out, "w", encoding="utf-8"),
                  ensure_ascii=False, indent=1)
    print(json.dumps(summary, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main()
