#!/usr/bin/env python3
"""Ask the selection questions and write the answers back.

select.py leaves a question in selection_llm_todo.json whenever the wording
does not settle a decision.  This script asks a model, in fixed batches, and
writes answers to selection_answers.json; --merge re-runs select.py with that
file, which fills only the empty places (answer keyed by the question's id).

    python3 ask_select.py --run OUT               # what is open, by kind
    python3 ask_select.py --run OUT --answer      # ask the model
    python3 ask_select.py --run OUT --merge       # re-run select.py with answers

The answers file is the cache: a second --answer asks only what is still open.
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import pending_names as P  # noqa: E402

BATCH = 16
PROMPTS = {
    "role": ("Each item is one sentence inside a mathematical statement. Say what it "
             "does: premise (introduces an object/assumption), leadin (a bare Then "
             "announcing items), conclusion (the claim or an inference such as Then/"
             "It follows), continuation (an additional claim: Moreover/Further/In "
             "particular), definition (the sentence that defines the term), or abstain."),
    "purpose": ("Each item is an environment from a paper. Say what it is: assertion, "
                "definition, notation, setup, open (conjecture/question), drop (remark/"
                "example/proof or no mathematical statement), or abstain."),
    "nested": ("An inner unit sits inside an outer one. Should its sentences be merged "
               "into the outer statement (merge), kept separate (separate), or abstain?"),
    "context": ("For each pair, say whether understanding the statement needs that "
                "candidate sentence (need), not (not-needed), or abstain."),
    "convention_scope": ("Say how far the convention applies: paper (whole paper), "
                         "section (its section), from-here (this point on), or abstain."),
    "restated": ("Two statements are compared. Are they the same statement (same), "
                 "different (different), or abstain?"),
}


def load(path, default):
    if not os.path.exists(path):
        return default
    return json.load(open(path, encoding="utf-8"))


def prompt_for(items):
    text = [PROMPTS[items[0]["kind"]], "",
            'Answer as JSON: {"answers":[{"id":"<id>","answer":"<option>"}]}. '
            "Use only the options given, and abstain when unsure.", "", "items:"]
    for it in items:
        text.append(json.dumps({"id": it["id"], "options": it["options"],
                                "evidence": it["evidence"]}, ensure_ascii=False))
    return "\n".join(text)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--run", required=True)
    ap.add_argument("--answer", action="store_true")
    ap.add_argument("--merge", action="store_true")
    ap.add_argument("--backend", default=None)
    ap.add_argument("--model", default=None)
    ap.add_argument("--limit", type=int, default=0)
    a = ap.parse_args(argv)
    todo_path = os.path.join(a.run, "selection_llm_todo.json")
    if not os.path.exists(todo_path):
        print("no selection_llm_todo.json; run select.py first")
        return 2
    items = (load(todo_path, {}) or {}).get("items") or []
    ans_path = os.path.join(a.run, "selection_answers.json")
    answers = (load(ans_path, {}) or {}).get("answers") or {}

    if not a.answer and not a.merge:
        counts = {}
        for it in items:
            counts[it["kind"]] = counts.get(it["kind"], 0) + 1
        print("%d questions open" % len(items))
        for k in sorted(counts):
            print("  %-18s %d" % (k, counts[k]))
        return 0

    if a.answer:
        cfg = P.backend_config(a.backend)
        if a.model:
            cfg["model"] = a.model
        open_items = [it for it in items if it["id"] not in answers]
        if a.limit:
            open_items = open_items[:a.limit]
        print("backend %s model %s | %d open" % (cfg["backend"], cfg["model"],
                                                 len(open_items)))
        by_kind = {}
        for it in open_items:
            by_kind.setdefault(it["kind"], []).append(it)
        asked = 0
        for kind, group in by_kind.items():
            for start in range(0, len(group), BATCH):
                block = group[start:start + BATCH]
                try:
                    text = P.call_model(cfg, prompt_for(block), timeout=240)
                except Exception as exc:                # noqa: BLE001
                    print("  %s block failed: %r" % (kind, exc))
                    continue
                asked += 1
                got = P._json_from(text) or {}
                for ans in got.get("answers") or []:
                    ident = str(ans.get("id") or "")
                    option = str(ans.get("answer") or "").strip()
                    want = {it["id"]: it["options"] for it in block}.get(ident)
                    if want and option in want and option != "abstain":
                        answers[ident] = option
                print("  %-18s block %d/%d: %d answered"
                      % (kind, start // BATCH + 1,
                         (len(group) + BATCH - 1) // BATCH, len(answers)))
        json.dump({"answers": answers}, open(ans_path, "w", encoding="utf-8"),
                  ensure_ascii=False, indent=1)
        print("%d answers -> %s" % (len(answers), ans_path))
        return 0

    # merge: re-run select.py with the answers; it fills only empty places
    if not answers:
        print("no answers to merge")
        return 1
    r = subprocess.run([sys.executable, os.path.join(HERE, "select.py"),
                        "--run", a.run, "--answers", ans_path],
                       capture_output=True, text=True)
    print(r.stdout.strip() or r.stderr[-300:])
    return r.returncode


if __name__ == "__main__":
    sys.exit(main())
