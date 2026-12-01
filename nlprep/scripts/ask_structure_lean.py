#!/usr/bin/env python3
"""Ask one sentence for its logical form written directly in Lean 4 syntax.

    python3 ask_structure_lean.py --run OUT --answer
    python3 ask_structure_lean.py --items FILE --limit 10 --answer

The answer is {"id","kind":"structure","atoms":{"A1":"<text>"},"formula":"A1 → (A2 ∧ A3)"}
or {"id","kind":"cannot","reason":...}.  Checks: every atom text is a fragment of the
sentence, every MATHn/REFn is used by exactly one atom, the formula mentions only declared
atoms, and the Lean binary accepts the #check.  Lean checks the shape, not the meaning.
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import hashlib
import json
import os
import re
import subprocess
import sys
import threading
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pending_names as P  # noqa: E402
import ask_structure as S  # noqa: E402

LEAN = os.environ.get(
    "LEAN", os.path.expanduser(
        "~/.elan/toolchains/leanprover--lean4---v4.30.0-rc2/bin/lean"))
ATOM = re.compile(r"\bA\d+\b")
BATCH = 5
PROMPT = """Write the logical form of each sentence directly in Lean 4 syntax.
Return one object per id:
{"id":"<id>","kind":"structure",
 "atoms":{"A1":{"text":"<exact fragment>","fn":"<predicate>","args":["<argument>", ...]},
          "A2":"<exact fragment>"},
 "formula":"A1 ∧ A2",
 "inferences":[{"rule":"<REFn or lemma name>","premises":["A1"],"conclusion":"A2"}]}
Use exactly the names A1, A2, A3, ... -- never descriptive names such as Isomorphism or
perverse.  An atom may be a plain string (opaque proposition) or an object with text plus
optional fn/args (predicate applied to arguments); fn/args are metadata, the formula uses
only the atom name.
Rules:
- each atom text must be copied character for character from the sentence, keeping every
  parenthesis, comma, colon, hyphen and space; do not normalise or re-wrap;
- every MATHn / REFn must appear in exactly one atom text;
- the formula may contain ONLY the atom names (A1, A2, ...) and the symbols → ∧ ∨ ↔ ¬ ∀ ∃
  ( ) , : and Nat; no other identifiers such as Isomorphism or Mathlib names;
- use → ONLY for a genuine conditional (if/then/when/suppose); NEVER use → for "therefore";
- "P, therefore/thus/hence/so/and thus Q" must become an inference:
  {"rule":"<REFn or lemma name>","premises":["<P atom>"],"conclusion":"<Q atom>"};
  if there is no inference, "inferences": [];
- do not write proofs; the formula is a Prop.
- an atom may carry "status": "assertion" (default), "assumption" (adopted after a
  reduction, e.g. "without loss of generality") or "goal" (something the paper says it
  will prove, e.g. "we will prove P");
- "In that case" / "In this case" / "Under this assumption" constrains the atoms after it:
  include the phrase in the atom text of every atom it constrains, do not drop it.
Every atom must be a COMPLETE proposition: a subject and a predicate, copied from the
sentence.  Never make an atom out of:
  * a leading phrase or attribution ("By Torelli Theorem", "More specifically, ...");
  * a discourse marker ("Thus,", "Therefore,", "Hence,", "In that case,", "Now,", "So,");
  * a bare anaphor ("This", "It", "These");
  * a truncated clause ("... to show that", "... such that" with nothing after it).
Attach such words to the atom they belong to, or leave them out; do not give them their
own atom.
Inference examples:
  "X is perverse, and thus is concentrated in one degree." ->
    atoms A1="X is perverse", A2="X is concentrated in one degree";
    formula "A1 ∧ A2";
    inferences [{"rule":"perverse_implies_concentration","premises":["A1"],"conclusion":"A2"}]
  "As we can do this for every automorphism, we can assume without loss of generality that Y." ->
    atoms A1="we can do this for every automorphism", A2="we can assume without loss of
    generality that Y"; formula "A1 ∧ A2";
    inferences [{"rule":"without_loss_of_generality","premises":["A1"],"conclusion":"A2"}]
  "We will prove P, which will then give the desired bound Q." ->
    atoms A1="We will prove P", A2="P gives the desired bound Q";
    formula "A1 ∧ A2";
    inferences [{"rule":"proof_plan","premises":["A1"],"conclusion":"A2"}]
Use "cannot" ONLY when the sentence states no mathematical content at all (outline,
history, motivation, pure narration such as "now we prove MATH5 using REF2").  If a
complete proposition can be extracted -- even when the sentence starts with Thus, In that
case, Therefore or and thus -- you MUST return a structure.
Answer as {"answers":[...]} and nothing else.
sentences:"""

REPAIR = """Your previous answer for one sentence failed validation.  Fix ONLY the
validation problem; keep the same atoms and formula otherwise.  Copy the atom text exactly
from the sentence (parentheses, commas, spaces included).  Return one object:
{"answers":[{"id":"<id>","kind":"structure","atoms":{...},"formula":"..."}]}
sentence: %s
previous answer: %s
validation errors: %s
If the error says "text marks an inference but inferences is empty", add an inferences
entry: {"rule":"<REFn or lemma name>","premises":["<premise atom>"],"conclusion":"<conclusion atom>"},
keep the formula as a conjunction (no →), and make sure both ids are declared atoms and
that the conclusion is a DIFFERENT atom from the premises (not the same id)."""


def key(ident, text):
    return hashlib.sha1(("lean14|%s|%s" % (ident, text)).encode("utf-8")).hexdigest()[:16]


def lean_check(atoms, formula):
    lines = ["set_option linter.unusedVariables false"]
    for name in atoms:
        lines.append("opaque %s : Prop" % name)
    lines.append("#check (%s)" % formula)
    with tempfile.NamedTemporaryFile("w", suffix=".lean", delete=False) as fh:
        fh.write("\n".join(lines) + "\n")
        path = fh.name
    try:
        r = subprocess.run([LEAN, path], capture_output=True, text=True,
                           timeout=120)
        return r.returncode == 0, (r.stdout or r.stderr)[:300]
    finally:
        os.unlink(path)


def validate(text, rec):
    probs = []
    if not isinstance(rec, dict):
        return None, ["not an object"]
    kind = rec.get("kind")
    if kind == "cannot":
        if rec.get("reason") not in ("navigation", "motivation", "argument",
                                     "other"):
            return None, ["cannot with reason %r" % (rec.get("reason"),)]
        return {"kind": "cannot", "reason": rec["reason"]}, []
    atoms_in = rec.get("atoms")
    formula = rec.get("formula")
    inferences = rec.get("inferences") or []
    if not isinstance(atoms_in, dict) or not atoms_in:
        return None, ["no atoms map"]
    if not isinstance(formula, str) or not formula.strip():
        return None, ["no formula"]
    if not isinstance(inferences, list):
        return None, ["inferences is not a list"]
    atoms = {}
    spans = []
    for name, val in atoms_in.items():
        if isinstance(val, str):
            phrase, fn, args = val, None, None
        elif isinstance(val, dict):
            phrase = val.get("text")
            fn = val.get("fn")
            args = val.get("args")
            if fn is not None and not isinstance(fn, str):
                probs.append("atom %s fn is not a string" % name)
            if args is not None and (not isinstance(args, list)
                                     or not all(isinstance(a, str)
                                                for a in args)):
                probs.append("atom %s args is not a list of strings" % name)
        else:
            probs.append("atom %s is not a string or object" % name)
            continue
        if not isinstance(phrase, str) or not phrase.strip():
            probs.append("atom %s has no text" % name)
            continue
        sp = S.locate(text, phrase)
        if sp is None:
            probs.append("atom %s not found verbatim: %r" % (name, phrase[:40]))
        else:
            spans.append(sp)
        atoms[name] = {"text": phrase}
        if isinstance(val, dict):
            status = val.get("status")
            if status is not None and status not in ("assertion", "assumption",
                                                      "goal"):
                probs.append("atom %s has status %r" % (name, status))
            if status:
                atoms[name]["status"] = status
        if fn:
            atoms[name]["fn"] = fn
        if args:
            atoms[name]["args"] = args
    uncovered = []
    for m in S.PLACEHOLDER.finditer(text):
        covered = sum(1 for s, e in spans if s <= m.start() and m.end() <= e)
        if covered != 1:
            uncovered.append(m.group(0))
    if uncovered:
        probs.append("placeholders not used exactly once: %s"
                     % ", ".join(uncovered[:6]))
    MARKER = re.compile(
        r"^(by|as|more specifically|in that case|thus|therefore|hence|so|then|now|"
        r"it follows|similarly|consequently|specifically|finally|first|next)\b",
        re.I)
    BARE = re.compile(r"^(?:MATH|REF)\d+\.?$")
    for name, info in atoms.items():
        plain = " ".join(info["text"].strip().split())
        if BARE.match(plain):
            probs.append("atom %s is a bare formula or reference, not a proposition"
                         % name)
        if len(plain.split()) <= 6 and MARKER.match(plain):
            probs.append("atom %s is a leading phrase or discourse marker: %r"
                         % (name, plain[:40]))
        if plain.rstrip(" .,;:").lower().endswith("show that"):
            probs.append("atom %s is truncated at 'show that'" % name)
    low = text.lower()
    wants_inference = bool(re.search(
        r"\b(and thus|therefore|thus|hence|so)\b", low))
    if wants_inference and not inferences:
        probs.append("text marks an inference but inferences is empty")
    if inferences and "→" in formula:
        probs.append("inference is written as →; use ∧ and an inference entry")
    if wants_inference and "→" in formula:
        probs.append("therefore/thus written with →; use an inference entry")
    seen = set()
    for i, inf in enumerate(inferences):
        if not isinstance(inf, dict):
            probs.append("inference %d is not an object" % i)
            continue
        rule = inf.get("rule")
        if not isinstance(rule, str) or not rule.strip():
            probs.append("inference %d has no rule" % i)
        prem = inf.get("premises")
        if not isinstance(prem, list) or not prem:
            probs.append("inference %d has no premises" % i)
            prem = []
        conc = inf.get("conclusion")
        if not isinstance(conc, str) or conc not in atoms:
            probs.append("inference %d conclusion %r is not a declared atom"
                         % (i, conc))
        for pid in prem:
            if pid not in atoms:
                probs.append("inference %d premise %r is not a declared atom"
                             % (i, pid))
        if conc in prem:
            probs.append("inference %d conclusion is also a premise" % i)
        seen.update(prem)
    used = set(ATOM.findall(formula))
    undeclared = used - set(atoms)
    if undeclared:
        probs.append("formula uses undeclared atoms: %s"
                     % ", ".join(sorted(undeclared)))
    low = text.lower()
    if "without loss of generality" in low and not any(
            a.get("status") == "assumption" for a in atoms.values()):
        probs.append("sentence uses without loss of generality but no atom has "
                     "status assumption")
    GOAL = re.compile(
        r"\b(will|shall)\s+(prove|show)\b"
        r"|\bwill\s+use\b.{0,80}?\bto\s+(show|prove)\b"
        r"|\bwe\s+(aim|need|want|wish)\s+to\s+(show|prove)\b"
        r"|\bit\s+(remains|suffices)\s+to\s+(show|prove)\b"
        r"|\bwe\s+(now\s+)?(prove|show)\b", re.I)
    if GOAL.search(low) and not any(
            a.get("status") == "goal" for a in atoms.values()):
        probs.append("sentence announces a proof but no atom has status goal")
    m = re.match(r"\s*(in that case|in this case|under this assumption)\b", low)
    if m:
        phrase = m.group(1)
        for name, info in atoms.items():
            if phrase not in info["text"].lower():
                probs.append("atom %s does not carry the constraining phrase %r"
                             % (name, phrase))
    if probs:
        return None, probs
    ok, msg = lean_check(atoms, formula)
    if not ok:
        return None, ["lean rejected: %s" % msg]
    return {"kind": "structure", "atoms": atoms, "formula": formula,
            "inferences": inferences}, []


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    src = ap.add_mutually_exclusive_group(required=True)
    src.add_argument("--run", default=None)
    src.add_argument("--items", default=None)
    ap.add_argument("--answer", action="store_true")
    ap.add_argument("--report", action="store_true")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--workers", type=int, default=5)
    ap.add_argument("--backend", default=None)
    ap.add_argument("--model", default=None)
    a = ap.parse_args(argv)
    items = S.load_items(a)
    out = a.run or os.path.dirname(os.path.abspath(os.path.join(HERE, a.items)))
    ans_path = os.path.join(out, "structure_lean_answers.json")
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
            kinds[v["kind"]] = kinds.get(v["kind"], 0) + 1
        print(json.dumps({"sentences": len(items), "answered": len(answers),
                          "invalid": len(invalid), "kinds": kinds},
                         ensure_ascii=False))
        return 0
    todo = [it for it in items if key(it["id"], it["text"]) not in answers]
    if a.limit:
        todo = todo[:a.limit]
    cfg = P.backend_config(a.backend)
    if a.model:
        cfg["model"] = a.model
    print("backend %s model %s | %d open" % (cfg["backend"], cfg["model"],
                                             len(todo)), flush=True)
    lock = threading.Lock()

    def save():
        tmp = ans_path + ".tmp"
        json.dump({"answers": answers, "invalid": invalid},
                  open(tmp, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
        os.replace(tmp, ans_path)

    def ask(block):
        lines = [PROMPT]
        for rec in block:
            row = {"id": rec["id"], "text": rec["text"]}
            if rec.get("formulas"):
                row["formulas"] = rec["formulas"]
            lines.append(json.dumps(row, ensure_ascii=False))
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
            while probs and tries < 3:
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
            found[key(item["id"], item["text"])] = (parsed, probs, tries)
        return block, found

    blocks = [todo[i:i + BATCH] for i in range(0, len(todo), BATCH)]
    done = 0
    with cf.ThreadPoolExecutor(max_workers=a.workers) as pool:
        for fut in cf.as_completed([pool.submit(ask, b) for b in blocks]):
            block, found = fut.result()
            if isinstance(found, str):
                print("batch failed:", found, flush=True)
                continue
            with lock:
                for k, (parsed, probs, tries) in found.items():
                    if probs:
                        invalid[k] = probs
                    else:
                        if tries:
                            parsed["repaired"] = tries
                        answers[k] = parsed
                        invalid.pop(k, None)
                done += 1
                save()
                print("%d/%d batches, answered %d, rejected %d"
                      % (done, len(blocks), len(answers), len(invalid)),
                      flush=True)
    save()
    print("answers ->", ans_path, "answered", len(answers),
          "rejected", len(invalid), "of", len(items))
    return 0


if __name__ == "__main__":
    sys.exit(main())
