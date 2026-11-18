#!/bin/sh
# run_paper.sh PAPER.tex [OUTDIR] [--no-ask]
#
# The whole chain for one paper, in one command: normalise, split, lexicon, ask the
# model for every open question, merge the answers back, judge formula roles, and
# report the fidelity gate.  Each asking step is resumable, so re-running after a
# network failure continues where it stopped.
set -u

PAPER="${1:?usage: run_paper.sh PAPER.tex [OUTDIR] [--no-ask]}"
NAME=$(basename "$PAPER" .tex)
OUT="${2:-test-$NAME/$NAME}"
ASK=1
for arg in "$@"; do
  [ "$arg" = "--no-ask" ] && ASK=0
done

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
cd "$ROOT" || exit 1
PY=python3

step() { printf '\n=== %s\n' "$*"; }
need() { [ -f "$1" ] || { echo "  (no $1: skipped)"; return 1; }; return 0; }

mkdir -p "$OUT"

step "1/9 normalize"
$PY nlprep/scripts/normalize.py "$PAPER" \
    -o "$OUT/normalized.tex" --stats "$OUT/normalize-stats.json" || exit 1

step "2/9 latex2nl --canonical"
$PY nlprep/scripts/latex2nl.py "$OUT/normalized.tex" -o "$OUT" --canonical || exit 1

step "3/9 lexicon"
$PY nlprep/scripts/lexicon.py "$OUT/formulas.json" \
    -o "$OUT/paper_lexicon.json" || exit 1

if [ "$ASK" -eq 1 ]; then
  step "4/9 ask: construction readings"
  if need "$OUT/construction_todo.json"; then
    $PY nlprep/scripts/ask_lexicon.py "$OUT/construction_todo.json" || true
  fi
  step "5/9 ask: text-slot roles"
  if need "$OUT/slot_todo.json"; then
    $PY nlprep/scripts/ask_slots.py "$OUT/slot_todo.json" || true
  fi
else
  step "4-5/9 asking skipped (--no-ask)"
fi

step "6/9 merge text-slot answers (local table)"
if need "$OUT/slot_answers.json"; then
  [ -f "$OUT/slot_roles.json" ] || cp nlprep/data/slot_roles.json "$OUT/slot_roles.json"
  $PY nlprep/scripts/latex2nl.py "$OUT/normalized.tex" -o "$OUT" --canonical \
      --merge-slot-answers "$OUT/slot_answers.json" \
      --slot-table "$OUT/slot_roles.json" || exit 1
else
  echo "  (no slot answers: formulas stay as they are)"
fi

step "7/9 merge construction answers"
if need "$OUT/construction_answers.json"; then
  $PY nlprep/scripts/lexicon.py "$OUT/formulas.json" \
      -o "$OUT/paper_lexicon.json" \
      --merge-answers "$OUT/construction_answers.json" || exit 1
fi

step "8/9 formula roles"
$PY nlprep/scripts/roles.py "$OUT/formulas.json" "$OUT/sentences.jsonl" \
    -o "$OUT/roles.json" --todo "$OUT/role_todo.json" --paper-id "$NAME" || exit 1
if [ "$ASK" -eq 1 ] && need "$OUT/role_todo.json"; then
  # answers are filled into the todo file itself, then merged below
  $PY nlprep/scripts/ask_roles.py --answer "$OUT/role_todo.json" || true
  if [ -f "$OUT/role_todo.json" ]; then
    $PY nlprep/scripts/roles.py "$OUT/formulas.json" "$OUT/sentences.jsonl" \
        -o "$OUT/roles.json" --todo "$OUT/role_todo.json" --paper-id "$NAME" \
        --merge-answers "$OUT/role_todo.json" || true
  fi
fi

step "9/9 fidelity gate"
$PY nlprep/scripts/verify_formulas.py "$(dirname "$OUT")"
echo "gate rc=$?"

step "summary"
$PY - "$OUT" <<'PY'
import json, os, sys
out = sys.argv[1]
sents = sum(1 for _ in open(os.path.join(out, "sentences.jsonl"), encoding="utf-8"))
doc = json.load(open(os.path.join(out, "formulas.json"), encoding="utf-8"))
recs = doc["formulas"] if isinstance(doc, dict) else doc
lex = json.load(open(os.path.join(out, "paper_lexicon.json"), encoding="utf-8"))
cons = lex.get("constructions") or {}
asks = os.path.join(out, "construction_answers.json")
print("  sentences      :", sents)
print("  formulas       :", len(recs))
print("  constructions  :", len(cons),
      "| open:", sum(1 for c in cons.values() if not c.get("reading")))
print("  answers on disk:", (len(json.load(open(asks, encoding="utf-8"))["items"])
                            if os.path.exists(asks) else 0))
print("  unknown cmds   :", ", ".join(lex.get("unknown_commands") or {}) or "none")
for name in ("construction_todo.json", "slot_todo.json", "role_todo.json"):
    print("  %-22s %s" % (name, "pending" if os.path.exists(os.path.join(out, name)) else "-"))
PY
