#!/usr/bin/env python3
"""Ask a model for the sentence roles select.py refused to decide.

select.py labels a sentence only when its wording settles the role; the others
land in selection_role_todo.json.  This script is the model step:

    python3 ask_select_roles.py --run OUT                 # show what is open
    python3 ask_select_roles.py --run OUT --answer        # ask, write answers
    python3 ask_select_roles.py --run OUT --merge         # fold into selection.jsonl

The answer file is OUT/selection_role_answers.json; the model client is the one
the other askers use (pending_names.P), so NL_PREP_BACKEND selects the backend.
"""
from __future__ import annotations

import argparse
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import pending_names as P  # noqa: E402

ROLES = ("premise", "leadin", "conclusion", "continuation", "definition",
         "formula", "reference", "other")
BATCH = 24


def load(path):
    return json.load(open(path, encoding="utf-8"))


def make_prompt(items):
    lines = ["Each item is one sentence from a mathematical paper, inside a",
             "statement (a theorem, lemma, definition, ...). Say what the",
             "sentence does INSIDE the statement:",
             "- premise: introduces an object, assumption or hypothesis",
             "  (Let/Assume/Fix/Define/Given a group G, let ...)",
             "- leadin: a bare 'Then' that announces the items that follow",
             "- conclusion: the claim the statement makes",
             "  (Then/Hence/It follows/This shows/We conclude, or the statement's",
             "  own assertion)",
             "- continuation: an additional claim joined to the conclusion",
             "  (Moreover/Further/In particular/There is also)",
             "- definition: the sentence that defines the term, in a definition",
             "- formula: the sentence is a formula only",
             "- reference: the sentence is a reference only",
             "Answer every sid in this JSON shape:",
             '{"answers":[{"sid":"s12","role":"premise"}]}',
             "", "items:"]
    for it in items:
        lines.append(json.dumps({"sid": it["sid"], "purpose": it.get("purpose"),
                                 "text": it.get("text")}, ensure_ascii=False))
    return "\n".join(lines)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--run", required=True)
    ap.add_argument("--answer", action="store_true")
    ap.add_argument("--merge", action="store_true")
    ap.add_argument("--backend", default=None)
    ap.add_argument("--model", default=None)
    ap.add_argument("--limit", type=int, default=0)
    a = ap.parse_args(argv)

    todo_path = os.path.join(a.run, "selection_role_todo.json")
    if not os.path.exists(todo_path):
        print("no selection_role_todo.json in", a.run)
        return 2
    doc = load(todo_path)
    items = doc.get("items") or []
    ans_path = os.path.join(a.run, "selection_role_answers.json")

    if not a.answer and not a.merge:
        print("%d sentence roles are open" % len(items))
        for it in items[:10]:
            print("  %-6s %-12s %s" % (it["sid"], it.get("purpose"),
                                       (it.get("text") or "")[:70]))
        return 0

    if a.answer:
        cfg = P.backend_config(a.backend)
        if a.model:
            cfg["model"] = a.model
        answers = {}
        if os.path.exists(ans_path):
            answers = {x["sid"]: x for x in load(ans_path).get("answers") or []}
        open_items = [it for it in items if it["sid"] not in answers]
        if a.limit:
            open_items = open_items[:a.limit]
        print("backend %s model %s | %d open" % (cfg["backend"], cfg["model"],
                                                 len(open_items)))
        blocks = [open_items[i:i + BATCH] for i in range(0, len(open_items), BATCH)]
        for n, block in enumerate(blocks, 1):
            try:
                text = P.call_model(cfg, make_prompt(block), timeout=240)
            except Exception as exc:                    # noqa: BLE001
                print("  block %d failed: %r" % (n, exc))
                continue
            got = P._json_from(text) or {}
            for ans in got.get("answers") or []:
                role = str(ans.get("role") or "").strip()
                if role in ROLES:
                    answers[ans["sid"]] = {"sid": ans["sid"], "role": role,
                                           "by": "model:%s" % cfg["model"]}
            print("  block %d: %d answered" % (n, len(answers)))
        json.dump({"answers": list(answers.values())},
                  open(ans_path, "w", encoding="utf-8"), ensure_ascii=False,
                  indent=1)
        print("answers ->", ans_path)
        return 0

    # merge
    answers = {x["sid"]: x["role"] for x in load(ans_path).get("answers") or []}
    sel = os.path.join(a.run, "selection.jsonl")
    rows = [json.loads(l) for l in open(sel, encoding="utf-8") if l.strip()]
    filled = 0
    left = 0
    for rec in rows:
        for s in rec.get("sentences") or []:
            if s.get("role_pending"):
                if s["sid"] in answers:
                    s["role"] = answers.pop(s["sid"])
                    s["role_by"] = "model"
                    s.pop("role_pending", None)
                    filled += 1
                else:
                    left += 1
    with open(sel, "w", encoding="utf-8") as fh:
        for rec in rows:
            fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
    # keep the todo and the meta in step with what is still open
    todo_path = os.path.join(a.run, "selection_role_todo.json")
    if os.path.exists(todo_path):
        doc = load(todo_path)
        open_now = [it for it in doc.get("items") or []
                    if it["sid"] in answers or not _has_role(rows, it["sid"])]
        doc["items"] = open_now
        json.dump(doc, open(todo_path, "w", encoding="utf-8"),
                  ensure_ascii=False, indent=1)
    mpath = os.path.join(a.run, "selection.meta.json")
    if os.path.exists(mpath):
        meta = load(mpath)
        meta["roles_pending"] = left
        if "ledger" in meta:
            meta["ledger"]["select:role-pending"] = left
        json.dump(meta, open(mpath, "w", encoding="utf-8"),
                  ensure_ascii=False, indent=1)
    print("merged %d roles, %d still open" % (filled, left))
    return 0


def _has_role(rows, sid):
    for rec in rows:
        for s in rec.get("sentences") or []:
            if s["sid"] == sid and s.get("role"):
                return True
    return False


if __name__ == "__main__":
    sys.exit(main())
