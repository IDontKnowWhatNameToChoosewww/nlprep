#!/usr/bin/env python3
"""Ask a sentence for a construction id and its slots, then build the formula mechanically.

    python3 ask_construction.py --items FILE --limit 10 --answer

The model may only pick a construction from data/constructions.json and fill its slots with
atom ids (whose text is a fragment of the sentence).  The formula is generated from the
construction table, never written by the model; Lean checks the generated formula.
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import hashlib
import json
import os
import re
import sys
import tempfile
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pending_names as P  # noqa: E402
import ask_structure_lean as L  # noqa: E402

LEAN = L.LEAN
PLACEHOLDER = L.S.PLACEHOLDER
LOCATE = L.S.locate
BATCH = 5
TABLE = json.load(open(os.path.join(HERE, "..", "data", "constructions.json"),
                       encoding="utf-8"))["constructions"]
BY_ID = {c["id"]: c for c in TABLE}

PROMPT = """Pick ONE construction from this table for each sentence and fill its slots.
The atoms are exact fragments of the sentence; slots refer to atom ids.
TABLE:
%s
Return one object per id:
{"id":"<id>","kind":"structure","construction":<id>,
 "atoms":{"A1":"<exact fragment>", ...},
 "slots":{ ... according to the construction ... },
 "inferences":[]}
Rules:
- construction must be one of the table ids; if no construction fits, use kind "cannot"
  with a reason (navigation|motivation|argument|other);
- "cannot" is ONLY for a sentence with no mathematical content.  A sentence that contains a
  MATHn or REFn and states something must get a construction -- for example:
    "Note that P"                          -> 0 plain_assertion (atom P)
    "The following proposition says P"     -> 0 or 3 (relative clause)
    "Our second main result is P"          -> 0 plain_assertion
    "Since P, it implies Q"                -> 1 conditional (P premise, Q conclusion)
- never write a formula; it is generated from the construction and the slots;
- atom text copied exactly, every MATHn/REFn in exactly one atom (or a bind);
- for a construction with "predicates", give a list of atom ids; with "atom", one id;
  with "binds", a list of MATHn; with "premise"/"conclusion"/"left"/"right", one id.
Answer as {"answers":[...]} and nothing else.
sentences:"""

REPAIR = """Your previous answer failed validation.  Fix ONLY the problem and return the
same object with a valid construction from the table.
sentence: %s
previous answer: %s
validation errors: %s
If the error says the sentence contains a MATHn/REFn and has no navigation cue, you must
pick a construction (0 plain_assertion, 3 relative_clause_independent, or 1 conditional
for "Since P, it implies Q") instead of cannot."""


def table_text():
    lines = []
    for c in TABLE:
        lines.append(json.dumps({"id": c["id"], "name": c["name"],
                                 "slots": c["slots"],
                                 "example": c["example"]}, ensure_ascii=False))
    return "\n".join(lines)


def key(ident, text):
    return hashlib.sha1(("constr5|%s|%s" % (ident, text)).encode("utf-8")
                        ).hexdigest()[:16]


def generate(cid, slots):
    c = BY_ID[cid]
    if cid == 1:
        return "%s → %s" % (slots["premise"], slots["conclusion"])
    if cid in (2, 3, 6):
        return "(" + " ∧ ".join(slots["predicates"]) + ")"
    if cid == 12:
        return "%s ↔ %s" % (slots["left"], slots["right"])
    if cid == 5:
        return "(∃ x : Nat, %s)" % slots["body"]
    if cid in (9, 10):
        return "(∀ x : Nat, %s)" % slots["body"]
    return slots["atom"]


def validate(text, rec):
    probs = []
    if not isinstance(rec, dict):
        return None, ["not an object"]
    if rec.get("kind") == "cannot":
        if rec.get("reason") not in ("navigation", "motivation", "argument",
                                     "other"):
            return None, ["cannot with reason %r" % (rec.get("reason"),)]
        CUE = re.compile(
            r"we (prove|show|recall|outline)|in (this|the) (section|paper)|"
            r"see section|the proof|now we|we now|the introduction|"
            r"this (section|paper)", re.I)
        if PLACEHOLDER.search(text) and not CUE.search(text):
            return None, ["cannot but the sentence contains a MATHn/REFn and no "
                          "navigation cue; pick a construction"]
        return {"kind": "cannot", "reason": rec["reason"]}, []
    cid = rec.get("construction")
    if cid not in BY_ID:
        return None, ["construction %r is not in the table" % (cid,)]
    c = BY_ID[cid]
    atoms_in = rec.get("atoms")
    if not isinstance(atoms_in, dict) or not atoms_in:
        return None, ["no atoms map"]
    spans, atoms = [], {}
    for name, phrase in atoms_in.items():
        if not isinstance(phrase, str) or not phrase.strip():
            probs.append("atom %s has no text" % name)
            continue
        sp = LOCATE(text, phrase)
        if sp is None:
            probs.append("atom %s not found verbatim: %r" % (name, phrase[:40]))
        else:
            spans.append(sp)
        atoms[name] = phrase
    slots = rec.get("slots")
    if not isinstance(slots, dict):
        return None, ["no slots"]
    binds = []
    for slot, kind in c["slots"].items():
        val = slots.get(slot)
        if kind == "atom":
            if val not in atoms:
                probs.append("slot %s is not a declared atom" % slot)
        elif kind == "[atom]":
            if not isinstance(val, list) or not val:
                probs.append("slot %s is not a non-empty atom list" % slot)
            else:
                for v in val:
                    if v not in atoms:
                        probs.append("slot %s refers to undeclared atom %r"
                                     % (slot, v))
        elif kind == "REFn":
            if not isinstance(val, str) or not re.fullmatch(r"REF\d+", val):
                probs.append("slot %s is not a REFn" % slot)
            elif val not in text:
                probs.append("slot %s REFn %r not in the sentence" % (slot, val))
        elif kind == ["MATHn"]:
            if not isinstance(val, list) or not val:
                probs.append("slot %s is not a non-empty bind list" % slot)
            else:
                for v in val:
                    if not isinstance(v, str) or not PLACEHOLDER.fullmatch(v):
                        probs.append("slot %s has non-MATHn bind %r" % (slot, v))
                    else:
                        binds.append(v)
    uncovered = []
    for m in PLACEHOLDER.finditer(text):
        if m.group(0) in binds:
            continue
        covered = sum(1 for s, e in spans if s <= m.start() and m.end() <= e)
        if covered != 1:
            uncovered.append(m.group(0))
    if uncovered:
        probs.append("placeholders not used exactly once: %s"
                     % ", ".join(uncovered[:6]))
    referenced = set(re.findall(r"\bA\d+\b", generate(cid, slots)))
    for slot, kind in c["slots"].items():
        val = slots.get(slot)
        if kind == "atom" and isinstance(val, str):
            referenced.add(val)
        elif kind == "[atom]" and isinstance(val, list):
            referenced.update(v for v in val if isinstance(v, str))
    for name in atoms:
        if name not in referenced:
            probs.append("atom %s is declared but no slot or formula uses it"
                         % name)
    # 2) a sentence opening with a conclusion marker must use construction 17
    m = re.match(r"\s*(therefore|thus|hence|then|consequently|accordingly|so)"
                 r"\b", text.lower())
    if m and cid != 17:
        probs.append("sentence opens with %r but construction is %s, not 17 "
                     "(conclusion_from_context)" % (m.group(1), cid))
    if probs:
        return None, probs
    formula = generate(cid, slots)
    lines = ["set_option linter.unusedVariables false"]
    lines += ["opaque %s : Prop" % a for a in atoms]
    lines.append("#check (%s)" % formula)
    with tempfile.NamedTemporaryFile("w", suffix=".lean", delete=False) as fh:
        fh.write("\n".join(lines) + "\n")
        path = fh.name
    try:
        r = subprocess.run([LEAN, path], capture_output=True, text=True,
                           timeout=120)
    finally:
        os.unlink(path)
    if r.returncode:
        return None, ["lean rejected: %s" % (r.stdout or r.stderr)[:200]]
    return {"kind": "structure", "construction": cid, "atoms": atoms,
            "slots": slots, "formula": formula}, []


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    src = ap.add_mutually_exclusive_group(required=True)
    src.add_argument("--run", default=None)
    src.add_argument("--items", default=None)
    ap.add_argument("--answer", action="store_true")
    ap.add_argument("--report", action="store_true")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--workers", type=int, default=5)
    a = ap.parse_args(argv)
    items = L.S.load_items(a)
    out = a.run or os.path.dirname(os.path.abspath(os.path.join(HERE, a.items)))
    ans_path = os.path.join(out, "construction_answers.json")
    doc = {"answers": {}, "invalid": {}}
    if os.path.exists(ans_path):
        doc = json.load(open(ans_path, encoding="utf-8"))
    answers, invalid = doc.get("answers") or {}, doc.get("invalid") or {}
    if not a.answer and not a.report:
        print("%d sentences, %d answered, %d invalid"
              % (len(items), len(answers), len(invalid)))
        return 0
    if a.report:
        kinds = {}
        for v in answers.values():
            kinds[v.get("construction") or v["kind"]] = kinds.get(
                v.get("construction") or v["kind"], 0) + 1
        print(json.dumps({"sentences": len(items), "answered": len(answers),
                          "invalid": len(invalid), "kinds": kinds},
                         ensure_ascii=False))
        return 0
    todo = [it for it in items if key(it["id"], it["text"]) not in answers]
    if a.limit:
        todo = todo[:a.limit]
    cfg = P.backend_config(None)
    print("backend %s model %s | %d open" % (cfg["backend"], cfg["model"],
                                             len(todo)), flush=True)

    def ask(block):
        lines = [PROMPT % table_text()]
        for rec in block:
            lines.append(json.dumps({"id": rec["id"], "text": rec["text"]},
                                    ensure_ascii=False))
        try:
            raw = P.call_model(cfg, "\n".join(lines), timeout=600)
        except Exception as exc:  # noqa: BLE001
            return block, "error %r" % (exc,)
        got = P._json_from(raw) or {}
        found = {}
        for rec in got.get("answers") or []:
            ident = str(rec.get("id") or "")
            item = next((x for x in block if x["id"] == ident), None)
            if item is None:
                continue
            parsed, probs = validate(item["text"], rec)
            tries = 0
            while probs and tries < 2:
                try:
                    fix = P.call_model(
                        cfg, REPAIR % (json.dumps({"id": item["id"],
                                                   "text": item["text"]},
                                                  ensure_ascii=False),
                                       json.dumps(rec, ensure_ascii=False),
                                       json.dumps(probs, ensure_ascii=False)),
                        timeout=600)
                except Exception:                    # noqa: BLE001
                    break
                fixed = P._json_from(fix) or {}
                rec2 = next((x for x in fixed.get("answers") or []
                             if str(x.get("id")) == item["id"]), None)
                if rec2 is None:
                    break
                rec = rec2
                parsed, probs = validate(item["text"], rec)
                tries += 1
            found[key(item["id"], item["text"])] = (parsed, probs)
        return block, found

    blocks = [todo[i:i + BATCH] for i in range(0, len(todo), BATCH)]
    done = 0
    with cf.ThreadPoolExecutor(max_workers=a.workers) as pool:
        for fut in cf.as_completed([pool.submit(ask, b) for b in blocks]):
            block, found = fut.result()
            if isinstance(found, str):
                print("batch failed:", found, flush=True)
                continue
            for k, (parsed, probs) in found.items():
                if probs:
                    invalid[k] = probs
                else:
                    answers[k] = parsed
                    invalid.pop(k, None)
            done += 1
            tmp = ans_path + ".tmp"
            json.dump({"answers": answers, "invalid": invalid},
                      open(tmp, "w", encoding="utf-8"), ensure_ascii=False,
                      indent=1)
            os.replace(tmp, ans_path)
            print("%d/%d batches, answered %d, rejected %d"
                  % (done, len(blocks), len(answers), len(invalid)), flush=True)
    print("answers ->", ans_path, "answered", len(answers),
          "rejected", len(invalid), "of", len(items))
    return 0


if __name__ == "__main__":
    sys.exit(main())
