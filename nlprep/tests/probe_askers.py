#!/usr/bin/env python3
"""Probes for the two askers and for I2 on the boundary and slot layers.

The model call is stubbed; what is tested is the round trip each asker promises --
question file in, answer file in the shape the merge step reads, and the merge
actually applying it.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile

GTED = "/home/roger/gted"
SCRIPTS = os.path.join(GTED, "nlprep", "scripts")
sys.path.insert(0, SCRIPTS)
RESULTS = []


def check(label, ok, detail=""):
    RESULTS.append((label, ok))
    print("  %-58s %s%s" % (label, "green" if ok else "RED",
                            ("  " + detail) if not ok else ""))


def run(script, args):
    return subprocess.run([sys.executable, os.path.join(SCRIPTS, script)] + args,
                          capture_output=True, text=True, cwd=GTED)


tmp = tempfile.mkdtemp()

# ---- 1. constructions: todo -> answers -> merge -------------------------
formulas = os.path.join(tmp, "formulas.json")
json.dump({"formulas": [
    {"id": "MATH1", "expanded": "x y", "kind": "inline", "role": "term"},
    {"id": "MATH2", "expanded": "u v", "kind": "inline", "role": "term"},
]}, open(formulas, "w"))
out = os.path.join(tmp, "lex.json")
r = run("lexicon.py", [formulas, "-o", out, "--no-judgements"])
todo = os.path.join(tmp, "construction_todo.json")
check("1. the lexicon writes a construction todo", os.path.exists(todo))

import ask_lexicon as AL  # noqa: E402
import pending_names as P  # noqa: E402

P.call_model = lambda cfg, user, timeout=180, system="": (
    '{"answers": [{"n": 1, "answer": "label"}, {"n": 2, "answer": "multiply"}]}')
answers = os.path.join(tmp, "construction_answers.json")
rc = AL.main([todo, "-o", answers, "--backend", "local-openai"])
doc = json.load(open(answers, encoding="utf-8")) if os.path.exists(answers) else {}
check("2. the asker writes answers keyed by the construction key",
      rc == 0 and doc.get("items")
      and all("key" in i and "answer" in i for i in doc["items"]),
      str(doc)[:140])
check("3. only allowed readings were written",
      all(i["answer"] in ("label", "multiply", "apply", "index")
          for i in doc.get("items") or []))

r = run("lexicon.py", [formulas, "-o", out, "--no-judgements",
                       "--merge-answers", answers])
after = json.load(open(out, encoding="utf-8"))
settled = [c for c in after["constructions"].values()
           if c.get("status") == "settled_by_answer"]
check("4. the merge applies them and the questions are gone",
      "answers applied" in r.stdout and len(settled) == 2
      and not os.path.exists(todo), r.stdout[-140:])

# ---- 2. slots: todo -> answers -> merge ---------------------------------
import ask_slots as AS  # noqa: E402

image = os.path.join(tmp, "paper")
os.makedirs(image)
tex = os.path.join(tmp, "paper.tex")
open(tex, "w").write(r"We have $x=\text{Iso}(z)$ here. End.")
run("normalize.py", [tex, "-o", os.path.join(image, "normalized.tex")])
r = run("latex2nl.py", [os.path.join(image, "normalized.tex"), "-o", image,
                        "--canonical"])
slot_todo = os.path.join(image, "slot_todo.json")
check("5. latex2nl writes a slot todo", os.path.exists(slot_todo), r.stdout[-160:])

P.call_model = lambda cfg, user, timeout=180, system="": (
    '{"answers": [{"n": 1, "answer": "predicate"}]}')
slot_answers = os.path.join(tmp, "slot_answers.json")
rc = AS.main([slot_todo, "-o", slot_answers, "--backend", "local-openai"])
doc = json.load(open(slot_answers, encoding="utf-8")) if os.path.exists(slot_answers) else {}
check("6. the slot asker answers by sig",
      rc == 0 and doc.get("items") and doc["items"][0]["sig"],
      str(doc)[:140])
check("7. only allowed slot roles were written",
      all(i["answer"] in json.load(open(slot_todo, encoding="utf-8"))["allowed_answers"]
          for i in doc.get("items") or []))

table = os.path.join(tmp, "slot_roles.json")
r = run("latex2nl.py", [os.path.join(image, "normalized.tex"), "-o", image,
                        "--canonical", "--merge-slot-answers", slot_answers,
                        "--slot-table", table])
roles = json.load(open(table, encoding="utf-8"))["roles"] if os.path.exists(table) else {}
check("8. the merge folds the answer into the table",
      r.returncode == 0 and roles, str(roles)[:120])

shutil.rmtree(tmp, ignore_errors=True)
bad = [x for x in RESULTS if not x[1]]
print("\n%d green, %d red" % (len(RESULTS) - len(bad), len(bad)))
sys.exit(1 if bad else 0)
