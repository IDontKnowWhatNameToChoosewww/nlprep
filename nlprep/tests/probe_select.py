#!/usr/bin/env python3
"""Probes for select.py and the question/answer cycle (SELECTION-PLAN 1-2).

Builds one run directory, checks that the mechanical decisions are exactly the
certain ones, that every other decision is a question of the right kind, that
answers fill only empty places, and that two runs are byte-identical.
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


def sent(sid, text, unit, env, scope=(1,), formulas=(), enc=(), kind="prose",
         section="1 Introduction"):
    return {"sid": sid, "text": text, "unit": unit, "env": env,
            "section": section, "title": None, "section_scope": list(scope),
            "speech_act": "assertion", "formulas": list(formulas),
            "tokens": text.split(), "words": len(text.split()), "flags": [],
            "content_kind": kind, "enclosing_units": list(enc)}


def formula(fid, kind, ref_kind=None, target=None, label=None, resolved=None):
    rec = {"id": fid, "kind": kind, "role": "term", "expanded": "x", "raw": "x",
           "ref_kind": ref_kind, "ref_target": target, "label": label}
    if resolved is not None:
        rec["resolved_references"] = resolved
    return rec


def write_run(path, sentences, formulas, blocks, status):
    os.makedirs(path)
    with open(os.path.join(path, "sentences.jsonl"), "w", encoding="utf-8") as fh:
        for s in sentences:
            fh.write(json.dumps(s, ensure_ascii=False) + "\n")
    json.dump({"formulas": formulas},
              open(os.path.join(path, "formulas.json"), "w", encoding="utf-8"))
    json.dump(blocks, open(os.path.join(path, "content_blocks.json"), "w",
                           encoding="utf-8"))
    json.dump(status, open(os.path.join(path, "split_status.json"), "w",
                           encoding="utf-8"))


def run(path, answers=None):
    cmd = [sys.executable, SCRIPT, "--run", path, "--paper", "p"]
    if answers:
        cmd += ["--answers", answers]
    r = subprocess.run(cmd, capture_output=True, text=True)
    rows = []
    sel = os.path.join(path, "selection.jsonl")
    if os.path.exists(sel):
        rows = [json.loads(l) for l in open(sel, encoding="utf-8") if l.strip()]
    todo = {}
    tp = os.path.join(path, "selection_llm_todo.json")
    if os.path.exists(tp):
        todo = json.load(open(tp, encoding="utf-8"))
    meta = {}
    mp = os.path.join(path, "selection.meta.json")
    if os.path.exists(mp):
        meta = json.load(open(mp, encoding="utf-8"))
    return r, rows, todo.get("items") or [], meta


# ---- the table drives certain_role -------------------------------------
import importlib.util as _ilu
_spec = _ilu.spec_from_file_location("select_rules", SCRIPT)
_S = _ilu.module_from_spec(_spec)
_spec.loader.exec_module(_S)


def _role(text, purpose="assertion", nxt_item=False, first=False):
    return _S.certain_role({"text": text, "content_kind": "prose"}, purpose,
                           nxt_item, first)[0]


_t = [("Hence MATH1 holds.", "assertion", False, False, "conclusion"),
      ("Then MATH1 holds.", "assertion", False, False, None),
      ("Let G be a group.", "assertion", False, False, "premise"),
      ("We say X is compact.", "assertion", False, False, None),
      ("We say X is compact.", "definition", False, False, "definition"),
      ("Moreover X is open.", "assertion", False, True, None),
      ("Hence X is open.", "assertion", True, False, None),
      ("Let X be a set if Y.", "assertion", False, False, None)]
for text, purpose, nxt, first, want in _t:
    got = _role(text, purpose, nxt, first)
    check("table role %-28r -> %s" % (text[:26], want), got == want, repr(got))

tmp = "/tmp/probe_select"
shutil.rmtree(tmp, ignore_errors=True)
os.makedirs(tmp)
run1 = os.path.join(tmp, "run")
status = {"pending": {"content": 0, "boundaries": 0, "unresolved": 0}}
sents = [
    sent("s1", "We denote by MATH1 the set of all maps.", "prose#1", "prose"),
    sent("s2", "Throughout this paper, MATH2 is fixed.", "prose#2", "prose"),
    sent("s3", "Throughout, MATH3 is fixed.", "prose#3", "prose"),
    sent("s4", "Let MATH4 be as in REF1.", "thm:a", "theorem",
         formulas=("MATH4", "REF1")),
    sent("s5", "Then", "thm:a", "theorem"),
    sent("s6", "(a) MATH5 holds.", "thm:a/item1", "theorem", formulas=("MATH5",)),
    sent("s7", "(b) MATH6 holds.", "thm:a/item2", "theorem", formulas=("MATH6",)),
    sent("s8", "We use REF2, REF3, REF4 and REF5.", "thm:b", "theorem",
         formulas=("REF2", "REF3", "REF4", "REF5")),
    sent("s9", "A note is attached REF6.", "thm:b", "theorem", formulas=("REF6",)),
    sent("s10", "A prose list item.", "prose#4/item1", "prose"),
    sent("s11", "Some sentence in an unknown environment.", "main#m", "main"),
    sent("s12", "Thanks to everyone.", "acknowledgments#a",
         "acknowledgments"),
    sent("s13", "Outer statement.", "thm:outer", "theorem"),
    sent("s14", "Inner statement.", "thm:inner", "lemma", enc=("thm:outer",)),
    sent("s15", "The main theorem shows that MATH8 is true.", "thm:intro",
         "theorem", formulas=("MATH8",)),
    sent("s16", "The main theorem shows that MATH8 is true.", "thm:later",
         "theorem", formulas=("MATH8",), section="2 Results"),
]
forms = [
    formula("MATH1", "display", label="eq:1"),
    formula("MATH2", "inline"), formula("MATH3", "inline"),
    formula("MATH4", "display"), formula("MATH5", "display"),
    formula("MATH6", "display"), formula("MATH8", "display"),
    formula("REF1", "ref", "ref", "thm:b"),
    formula("REF2", "ref", "ref", "thm:a"),
    formula("REF3", "ref", "ref", "thm:a/item2"),
    formula("REF4", "ref", "ref", "eq:1"),
    formula("REF5", "ref", "ref", "no:such"),
    formula("REF6", "ref", "content"),
]
blocks = [{"id": "content1", "kind": "footnote", "status": "parsed",
           "anchor_ref": "REF6", "raw": "\\footnote{a note}"}]
write_run(run1, sents, forms, blocks, status)
r, rows, todo, meta = run(run1)
by_id = {p["id"]: p for p in rows}
kinds = {}
for it in todo:
    kinds.setdefault(it["kind"], []).append(it)

check("1. the run succeeds", r.returncode == 0, (r.stdout + r.stderr)[-200:])
check("2. items merge, and their sentences are items",
      [it["unit"] for it in by_id["thm:a"]["items"]] == ["thm:a/item1",
                                                         "thm:a/item2"]
      and {x["sid"] for x in by_id["thm:a"]["sentences"]} == {"s4", "s5"},
      str(by_id["thm:a"]))
roles = {x["sid"]: x.get("role") for p in rows for x in p["sentences"]}
check("3. a bare Then before items is a leadin", roles.get("s5") == "leadin",
      str(roles))
check("4. a sentence-initial Let is a premise", roles.get("s4") == "premise",
      str(roles))
check("5. an ambiguous sentence is a role question",
      roles.get("s8") is None
      and any(it["sid"] == "s8" for it in kinds.get("role", [])),
      str(roles.get("s8")))
check("6. an unknown environment is a purpose question, not a proposition",
      "main#m" not in by_id
      and any(it["unit"] == "main#m" for it in kinds.get("purpose", [])),
      str(list(by_id)))
check("7. acknowledgments are dropped", "acknowledgments#a" not in by_id,
      str(list(by_id)))
check("8. context is a candidate plus a question, not a decision",
      any(c["sid"] == "s1" for c in by_id["thm:a"]["context_candidates"])
      and by_id["thm:a"]["context"] == []
      and any(it["kind"] == "context" and it["sid"] == "s1" for it in todo),
      str(by_id["thm:a"]["context_candidates"]))
check("9. an explicit convention scope is mechanical",
      any(c["sid"] == "s2" and c["by"] == "rule"
          for c in by_id["thm:a"]["conventions"]),
      str(by_id["thm:a"]["conventions"]))
check("10. a convention without a scope is a question",
      any(it["kind"] == "convention_scope" for it in todo)
      and not any(c["sid"] == "s3" for c in by_id["thm:a"]["conventions"]),
      str([c["sid"] for c in by_id["thm:a"]["conventions"]]))
check("11. a nested unit is a question",
      any(it["kind"] == "nested" and it["unit"] == "thm:inner" for it in todo),
      str(kinds.get("nested")))
check("12. an introduction restatement is a question",
      by_id["thm:intro"]["flags"]["restated_by"] is None
      and any(it["kind"] == "restated" for it in todo),
      str(by_id["thm:intro"]["flags"]))

carried = by_id["thm:b"]["carried"]
check("13. unit, item and formula targets are carried",
      {c["kind"] for c in carried} == {"unit", "item", "formula"},
      str(carried))
check("14. an unknown target is recorded",
      by_id["thm:b"]["unresolved_refs"] == ["no:such"],
      str(by_id["thm:b"]["unresolved_refs"]))
check("15. a parsed footnote is carried",
      by_id["thm:b"]["footnotes"] == [{"ref": "REF6", "block": "content1"}],
      str(by_id["thm:b"]["footnotes"]))

# determinism
before = open(os.path.join(run1, "selection.jsonl"), "rb").read()
run(run1)
check("16. two runs are byte-identical",
      before == open(os.path.join(run1, "selection.jsonl"), "rb").read())

# ---- answers fill only the empty places ---------------------------------
ans = {}
for it in todo:
    if it["kind"] == "role" and it["sid"] == "s8":
        ans[it["id"]] = "conclusion"
    elif it["kind"] == "purpose" and it["unit"] == "main#m":
        ans[it["id"]] = "assertion"
    elif it["kind"] == "context" and it["sid"] == "s1":
        ans[it["id"]] = "need"
    elif it["kind"] == "convention_scope" and it["sid"] == "s3":
        ans[it["id"]] = "section"
    elif it["kind"] == "nested" and it["unit"] == "thm:inner":
        ans[it["id"]] = "merge"
    elif it["kind"] == "restated":
        ans[it["id"]] = "same"
ans_path = os.path.join(run1, "selection_answers.json")
json.dump({"answers": ans}, open(ans_path, "w"), ensure_ascii=False)
r2, rows2, todo2, meta2 = run(run1, ans_path)
by2 = {p["id"]: p for p in rows2}
roles2 = {x["sid"]: (x.get("role"), x.get("role_by"))
          for p in rows2 for x in p["sentences"]}
check("17. an answer fills the role with by=model",
      roles2.get("s8") == ("conclusion", "model"), str(roles2.get("s8")))
check("18. an answered purpose creates the proposition",
      by2.get("main#m", {}).get("purpose") == "assertion", str(list(by2)))
check("19. an answered context joins the context",
      any(c["sid"] == "s1" and c["by"] == "model"
          for c in by2["thm:a"]["context"]),
      str(by2["thm:a"]["context"]))
check("20. an answered convention scope attaches the convention",
      any(c["sid"] == "s3" and c["by"] == "model"
          for c in by2["thm:a"]["conventions"]),
      str(by2["thm:a"]["conventions"]))
check("21. an answered nested unit merges",
      any(x["sid"] == "s14" and x.get("nested") and x.get("by") == "model"
          for x in by2["thm:outer"]["sentences"]),
      str(by2["thm:outer"]["sentences"]))
check("22. an answered restatement is written",
      by2["thm:intro"]["flags"]["restated_by"] == "thm:later",
      str(by2["thm:intro"]["flags"]))
check("23. answered questions leave the todo",
      len(todo2) < len(todo), "%d -> %d" % (len(todo), len(todo2)))
check("24. a rule role is not overwritten",
      roles2.get("s4") == ("premise", "rule"), str(roles2.get("s4")))

# ---- a paper that must be skipped --------------------------------------
run2 = os.path.join(tmp, "pending")
write_run(run2, [sent("s1", "One sentence.", "prose#1", "prose"),
                 sent("s2", "Another.", "prose#2", "prose")],
          [], [], {"pending": {"content": 2}})
r3, rows3, todo3, meta3 = run(run2)
check("25. a paper that did not split is skipped",
      rows3 == [] and meta3.get("skipped") == "paper-pending", str(meta3))

bad = [x for x in RESULTS if not x[1]]
print("\n%d green, %d red" % (len(RESULTS) - len(bad), len(bad)))
sys.exit(1 if bad else 0)
