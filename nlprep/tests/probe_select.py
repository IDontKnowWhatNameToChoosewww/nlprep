#!/usr/bin/env python3
"""Probes for select.py (SELECTION-PLAN.md rules 1-10).

Builds a small run directory in /tmp and checks the contract: grouping, roles,
context and conventions, the four reference kinds, footnotes, the todo table and
the whole-paper skip.
"""
import json
import os
import shutil
import subprocess
import sys

GTED = "/home/roger/gted"
SCRIPT = os.path.join(GTED, "nlprep", "scripts", "select.py")
RESULTS = []


def check(label, ok, detail=""):
    RESULTS.append((label, ok))
    print("  %-58s %s%s" % (label, "green" if ok else "RED",
                            ("  " + detail) if not ok else ""))


def write_run(path, sentences, formulas, blocks, status):
    os.makedirs(path)
    with open(os.path.join(path, "sentences.jsonl"), "w", encoding="utf-8") as fh:
        for s in sentences:
            fh.write(json.dumps(s, ensure_ascii=False) + "\n")
    json.dump({"formulas": formulas},
              open(os.path.join(path, "formulas.json"), "w", encoding="utf-8"))
    json.dump(blocks,
              open(os.path.join(path, "content_blocks.json"), "w", encoding="utf-8"))
    json.dump(status,
              open(os.path.join(path, "split_status.json"), "w", encoding="utf-8"))


def sent(sid, text, unit, env, scope, formulas=(), enc=(), kind="prose",
         section="Chap"):
    return {"sid": sid, "text": text, "unit": unit, "env": env,
            "section": section, "title": None, "section_scope": scope,
            "speech_act": "assertion", "formulas": list(formulas),
            "tokens": text.split(), "words": len(text.split()), "flags": [],
            "content_kind": kind, "enclosing_units": list(enc)}


def formula(fid, kind, ref_kind=None, target=None, label=None, resolved=None):
    rec = {"id": fid, "kind": kind, "role": "term", "expanded": "x", "raw": "x",
           "ref_kind": ref_kind, "ref_target": target, "label": label}
    if resolved is not None:
        rec["resolved_references"] = resolved
    return rec


def run(path):
    r = subprocess.run([sys.executable, SCRIPT, "--run", path, "--paper", "p"],
                       capture_output=True, text=True)
    rows = []
    sel = os.path.join(path, "selection.jsonl")
    if os.path.exists(sel):
        rows = [json.loads(l) for l in open(sel, encoding="utf-8")]
    meta = {}
    mp = os.path.join(path, "selection.meta.json")
    if os.path.exists(mp):
        meta = json.load(open(mp, encoding="utf-8"))
    return r, rows, meta


tmp = "/tmp/probe_select"
shutil.rmtree(tmp, ignore_errors=True)
os.makedirs(tmp)

# ---- the main fixture ----------------------------------------------------
run1 = os.path.join(tmp, "run")
status = {"pending": {"content": 0, "boundaries": 0, "unresolved": 0}}
sents = [
    sent("s1", "We denote by MATH1 the set of all maps.", "prose#1", "prose", [1]),
    sent("s2", "Throughout this paper, MATH2 is fixed.", "prose#2", "prose", [1]),
    sent("s3", "Let MATH3 be as in REF1.", "thm:a", "theorem", [1],
         ["MATH3", "REF1"]),
    sent("s4", "Then", "thm:a", "theorem", [1]),
    sent("s5", "(a) MATH4 holds.", "thm:a/item1", "theorem", [1], ["MATH4"]),
    sent("s6", "(b) MATH5 holds.", "thm:a/item2", "theorem", [1], ["MATH5"]),
    sent("s7", "A prose list item.", "prose#3/item1", "prose", [1]),
    sent("s8", "Proof sentence.", "proof#4", "proof", [1],
         enc=["thm:a"]),
    sent("s9", "A sentence in an unknown environment.", "main#5", "main", [1]),
    sent("s10", "Thanks to everyone.", "acknowledgments#6", "acknowledgments", [1]),
    sent("s11", "We use REF2, REF3, REF4 and REF5.", "thm:b", "theorem", [1],
         ["REF2", "REF3", "REF4", "REF5"]),
    sent("s12", "A note is attached REF6.", "thm:b", "theorem", [1], ["REF6"]),
]
forms = [
    formula("MATH1", "display", label="eq:1"),
    formula("MATH2", "inline"),
    formula("MATH3", "display", label="eq:2"),
    formula("MATH4", "display"),
    formula("MATH5", "display"),
    formula("REF1", "ref", "ref", "thm:a"),
    formula("REF2", "ref", "ref", "thm:a"),
    formula("REF3", "ref", "ref", "thm:a/item2"),
    formula("REF4", "ref", "ref", "eq:1"),
    formula("REF5", "ref", "ref", "no:such"),
    formula("REF6", "ref", "content"),
]
blocks = [{"id": "content1", "kind": "footnote", "status": "parsed",
           "anchor_ref": "REF6", "raw": "\\footnote{a note}"}]
write_run(run1, sents, forms, blocks, status)
r, rows, meta = run(run1)
by_id = {p["id"]: p for p in rows}

check("1. the run succeeds", r.returncode == 0, (r.stdout + r.stderr)[-200:])
check("2. an itemized theorem merges its items",
      "thm:a" in by_id
      and [it["unit"] for it in by_id["thm:a"]["items"]]
      == ["thm:a/item1", "thm:a/item2"],
      str(by_id.get("thm:a", {}).get("items")))
check("3. the lead-in sentences stay with the proposition",
      [x["sid"] for x in by_id["thm:a"]["sentences"]] == ["s3", "s4"],
      str(by_id.get("thm:a", {}).get("sentences")))
check("4. Then alone is a leadin",
      by_id["thm:a"]["sentences"][1]["role"] == "leadin",
      str(by_id["thm:a"]["sentences"][1]))
check("5. a prose list is not merged into a proposition",
      not any(p["id"].startswith("prose#3") for p in rows), str(list(by_id)))

check("6. a ref to a unit is carried",
      any(c["kind"] == "unit" and c["target"] == "thm:a"
          for c in by_id["thm:b"]["carried"]),
      str(by_id["thm:b"]["carried"]))
check("7. a ref to an item is carried",
      any(c["kind"] == "item" and c["target"] == "thm:a/item2"
          for c in by_id["thm:b"]["carried"]),
      str(by_id["thm:b"]["carried"]))
check("8. a ref to a formula label is carried",
      any(c["kind"] == "formula" and c["formula"] == "MATH1"
          for c in by_id["thm:b"]["carried"]),
      str(by_id["thm:b"]["carried"]))
check("9. an unknown target is recorded, not guessed",
      by_id["thm:b"]["unresolved_refs"] == ["no:such"]
      and meta["ledger"]["select:ref-unresolved"] >= 1,
      str(by_id["thm:b"]["unresolved_refs"]))
check("10. a parsed footnote is carried",
      by_id["thm:b"]["footnotes"] == [{"ref": "REF6", "block": "content1"}],
      str(by_id["thm:b"]["footnotes"]))

check("11. an unknown purpose goes to the todo table",
      os.path.exists(os.path.join(run1, "selection_todo.json"))
      and any(it["unit"] == "main#5" for it in
              json.load(open(os.path.join(run1, "selection_todo.json"),
                             encoding="utf-8"))["items"]),
      open(os.path.join(run1, "selection_todo.json"), encoding="utf-8").read()[:200])
check("12. acknowledgments are dropped, not asked",
      not any(p["id"].startswith("acknowledgments") for p in rows)
      and not any(it["unit"].startswith("acknowledgments")
                  for it in json.load(open(os.path.join(run1,
                                                        "selection_todo.json"),
                                           encoding="utf-8"))["items"]),
      str(list(by_id)))

# rule 4 after the 11-25 review: inference and continuation words
import importlib.util as _ilu
_spec = _ilu.spec_from_file_location("select_rules", SCRIPT)
_S = _ilu.module_from_spec(_spec)
_spec.loader.exec_module(_S)

for text, want in (("It follows that MATH1 holds.", "conclusion"),
                   ("This shows that MATH1 is finite.", "conclusion"),
                   ("We conclude that MATH1 holds.", "conclusion"),
                   ("Further, MATH1 holds.", "continuation"),
                   ("More generally, MATH1 holds.", "continuation"),
                   ("Using the same notation as in REF1, we assume MATH1.",
                    "premise"),
                   ("For example, MATH1 holds.", None)):
    got = _S.certain_role({"text": text, "content_kind": "prose"}, "assertion",
                          False)
    check("role of %-22r is %s" % (text.split(",")[0], want), got == want,
          repr(got))

check("13. the context sentence is carried",
      {"sid": "s1", "why": "notation-introduction"}
      in by_id["thm:a"]["context"], str(by_id["thm:a"]["context"]))
check("14. a convention is carried with its scope",
      any(c["sid"] == "s2" for c in by_id["thm:a"]["conventions"]),
      str(by_id["thm:a"]["conventions"]))
check("15. a nested proof sentence is owned by the statement, not selected",
      by_id["thm:a"]["owned_by"] == ["s8"]
      and not any(p["id"].startswith("proof") for p in rows),
      str(by_id["thm:a"]["owned_by"]))

# ---- the claim of a proposition with no premise --------------------------
run3 = os.path.join(tmp, "solo")
fillers = [sent("s%d" % (100 + k), "A prose sentence number %d." % k,
                "prose#%d" % (100 + k), "prose", [1])
           for k in range(9)]
solo = fillers + [sent("s200", "The group MATH1 is generated by MATH2.",
                       "thm:solo", "theorem", [1], ["MATH1", "MATH2"])]
write_run(run3, solo, [formula("MATH1", "display"),
                       formula("MATH2", "display")], [], status)
r3, rows3, meta3 = run(run3)
solo_rec = next((p for p in rows3 if p["id"] == "thm:solo"), None)
# a declaration verb keeps a "Given/For" sentence a premise, but "Given any X,
# there is Y" states a claim (the 11-25 review's sixteen cases)
run4 = os.path.join(tmp, "given")
fill4 = [sent("s%d" % (300 + k), "Filler sentence %d." % k,
              "prose#%d" % (300 + k), "prose", [1]) for k in range(8)]
given = fill4 + [
    sent("s400", "Given any MATH1, there is MATH2.", "thm:given", "theorem",
         [1], ["MATH1", "MATH2"]),
    sent("s401", "Let MATH3 be a set.", "thm:let", "theorem", [1], ["MATH3"]),
]
write_run(run4, given, [formula("MATH1", "display"), formula("MATH2", "display"),
                        formula("MATH3", "display")], [], status)
r4, rows4, meta4 = run(run4)
by4 = {p["id"]: p for p in rows4}
_given = by4.get("thm:given", {}).get("sentences", [{}])[0]
check("18. Given any X, there is Y is left for the model",
      _given.get("role") is None and _given.get("role_pending") is True,
      str(_given))
check("19. Let X be ... stays a premise",
      by4.get("thm:let", {}).get("sentences", [{}])[0].get("role") == "premise",
      str(by4.get("thm:let", {}).get("sentences")))

_solo = (solo_rec or {}).get("sentences", [{}])[0]
check("17. a claim without a marker is left for the model",
      bool(solo_rec) and _solo.get("role") is None
      and _solo.get("role_pending") is True, str(_solo))

# ---- a whole paper that must be skipped ----------------------------------
run2 = os.path.join(tmp, "pending")
write_run(run2, [sent("s1", "One sentence.", "prose#1", "prose", [1]),
                 sent("s2", "Another.", "prose#2", "prose", [1])],
          [], [], {"pending": {"content": 2}})
r2, rows2, meta2 = run(run2)
check("16. a paper that did not split is skipped",
      rows2 == [] and meta2.get("skipped") == "paper-pending"
      and meta2["ledger"]["select:paper-pending"] == 1, str(meta2))

bad = [x for x in RESULTS if not x[1]]
print("\n%d green, %d red" % (len(RESULTS) - len(bad), len(bad)))
sys.exit(1 if bad else 0)
