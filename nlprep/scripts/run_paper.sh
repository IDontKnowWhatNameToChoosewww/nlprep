#!/bin/sh
# run_paper.sh PAPER.tex [OUTDIR] [--no-ask] [--no-names]
#
# One paper, whole chain: normalise -> split -> lexicon -> ask what is open
# (constructions, slots, boundaries) -> apply -> names -> roles -> gate.
# Every asking step resumes from its answer file, so re-running is cheap.
set -u

PAPER=""
OUT=""
ASK=1
NAMES=1
for arg in "$@"; do
  case "$arg" in
    --no-ask)   ASK=0 ;;
    --no-names) NAMES=0 ;;
    -*)         echo "run_paper: unknown option $arg" >&2; exit 2 ;;
    *)          if [ -z "$PAPER" ]; then PAPER="$arg"
                elif [ -z "$OUT" ]; then OUT="$arg"
                else echo "run_paper: too many arguments: $arg" >&2; exit 2; fi ;;
  esac
done
[ -n "$PAPER" ] || { echo "usage: run_paper.sh PAPER.tex [OUTDIR] [--no-ask] [--no-names]" >&2; exit 2; }

NAME=$(basename "$PAPER" .tex)
OUT="${OUT:-test-$NAME/$NAME}"
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
cd "$ROOT" || exit 1
PY=python3

step() { printf '\n=== %s\n' "$*"; }
need() { [ -f "$1" ] || { echo "  (no $1: skipped)"; return 1; }; return 0; }

mkdir -p "$OUT"

pipeline() {
  step "normalize"
  $PY nlprep/scripts/normalize.py "$PAPER" -o "$OUT/normalized.tex" \
      --stats "$OUT/normalize-stats.json" --paper-id "$NAME" || return 1

  step "latex2nl --canonical (applying the answers already on disk)"
  set -- --canonical --paper-id "$NAME"
  if [ -f "$OUT/sentence_answers.json" ]; then
    set -- "$@" --merge-sentence-answers "$OUT/sentence_answers.json"
  fi
  if [ -f "$OUT/slot_answers.json" ]; then
    [ -f "$OUT/slot_roles.json" ] || cp nlprep/data/slot_roles.json "$OUT/slot_roles.json"
    set -- "$@" --merge-slot-answers "$OUT/slot_answers.json" \
                 --slot-table "$OUT/slot_roles.json"
  fi
  $PY nlprep/scripts/latex2nl.py "$OUT/normalized.tex" -o "$OUT" "$@" || return 1

  step "lexicon"
  set -- "$OUT/formulas.json" -o "$OUT/paper_lexicon.json" --paper-id "$NAME"
  if [ -f "$OUT/construction_answers.json" ]; then
    set -- "$@" --merge-answers "$OUT/construction_answers.json"
  fi
  $PY nlprep/scripts/lexicon.py "$@" || return 1
}

pipeline || exit 1

if [ "$ASK" -eq 1 ]; then
  step "ask: construction readings"
  if need "$OUT/construction_todo.json"; then
    $PY nlprep/scripts/ask_lexicon.py "$OUT/construction_todo.json" || true
  fi
  step "ask: text-slot roles"
  if need "$OUT/slot_todo.json"; then
    $PY nlprep/scripts/ask_slots.py "$OUT/slot_todo.json" || true
  fi
  step "ask: doubtful sentence boundaries"
  if need "$OUT/sentence_todo.json"; then
    $PY nlprep/scripts/ask_boundaries.py "$OUT/sentence_todo.json" \
        -o "$OUT/sentence_answers.json" || true
  fi
  # apply what was just produced before judging anything downstream
  if [ -f "$OUT/construction_answers.json" ] || [ -f "$OUT/slot_answers.json" ] \
     || [ -f "$OUT/sentence_answers.json" ]; then
    step "apply the answers"
    pipeline || exit 1
  fi
fi

# ---- the name layer ------------------------------------------------------
if [ "$ASK" -eq 1 ] && [ "$NAMES" -eq 1 ]; then
  step "names: what neither TeX nor the paper defines"
  if $PY - "$OUT" "$NAME" <<'PY'
import json, os, sys
out, paper = sys.argv[1], sys.argv[2]
lex = json.load(open(os.path.join(out, "paper_lexicon.json"), encoding="utf-8"))
unknown = lex.get("unknown_commands") or {}
if not unknown:
    print("  none")
    sys.exit(1)
doc = json.load(open(os.path.join(out, "formulas.json"), encoding="utf-8"))
recs = doc["formulas"] if isinstance(doc, dict) else doc
by_id = {r["id"]: (r.get("expanded") or "") for r in recs}
items = []
for name, sites in sorted(unknown.items(), key=lambda kv: -len(kv[1])):
    items.append({
        "name": name.lstrip("\\"),
        "count": len(sites),
        "papers": 1,
        "paper": paper,          # one paper: keep the answer local to it
        "shape": "",
        "examples": [by_id.get(s, "") for s in sites[:2]],
        "action": None, "class": None, "body": None, "note": None,
    })
payload = {
    "allowed_actions": ["allow", "font", "unwrap", "ignore", "expand", "unknown"],
    "allowed_classes": ["const", "letter", "font", "named_operator", "fence",
                        "accent", "text", "binop", "relation", "bigop",
                        "open", "close", "separator", ""],
    "items": items,
}
json.dump(payload, open(os.path.join(out, "names_todo.json"), "w",
                        encoding="utf-8"), ensure_ascii=False, indent=1)
print("  %d name(s): %s" % (len(items), ", ".join("\\" + i["name"] for i in items)))
sys.exit(0)
PY
  then
    $PY nlprep/scripts/pending_names.py --answer-with-model "$OUT/names_todo.json" || true
    $PY nlprep/scripts/pending_names.py --merge "$OUT/names_todo.json" || true
    rm -f "$OUT/names_todo.json"
    step "re-run the pipeline so the name answers take effect"
    pipeline || exit 1
  fi
fi

step "formula roles"
$PY nlprep/scripts/roles.py "$OUT/formulas.json" "$OUT/sentences.jsonl" \
    -o "$OUT/roles.json" --todo "$OUT/role_todo.json" --paper-id "$NAME" || exit 1
if [ "$ASK" -eq 1 ] && need "$OUT/role_todo.json"; then
  $PY nlprep/scripts/ask_roles.py --answer "$OUT/role_todo.json" || true
  # one retry: a block the model skipped often comes back the second time
  if $PY - "$OUT/role_todo.json" <<'PY'
import json, sys
items = (json.load(open(sys.argv[1], encoding="utf-8")).get("items") or [])
sys.exit(0 if any(not i.get("answer") for i in items) else 1)
PY
  then
    $PY nlprep/scripts/ask_roles.py --answer "$OUT/role_todo.json" || true
  fi
  $PY nlprep/scripts/roles.py "$OUT/formulas.json" "$OUT/sentences.jsonl" \
      -o "$OUT/roles.json" --todo "$OUT/role_todo.json" --paper-id "$NAME" \
      --merge-answers "$OUT/role_todo.json" || true
fi

step "fidelity gate"
$PY nlprep/scripts/verify_formulas.py "$(dirname "$OUT")" >/dev/null 2>&1
VF=$?
echo "  verify_formulas rc=$VF"

step "output checks (GAPS.md C1-C14)"
$PY nlprep/scripts/verify_output.py "$OUT" --strict >"$OUT/output_checks.txt" 2>&1
VO=$?
tail -3 "$OUT/output_checks.txt"

PEND=0
for f in construction_todo.json slot_todo.json sentence_todo.json \
         role_todo.json names_todo.json human_todo.json; do
  [ -f "$OUT/$f" ] && PEND=1
done

if [ "$VF" -ne 0 ] || [ "$VO" -ne 0 ]; then
  STATUS="failed"
elif [ "$PEND" -ne 0 ]; then
  STATUS="questions pending"
else
  STATUS="clean"
fi

step "summary"
echo "  status         : $STATUS"
$PY - "$OUT" <<'PY'
import json, os, sys
out = sys.argv[1]
sents = sum(1 for _ in open(os.path.join(out, "sentences.jsonl"), encoding="utf-8"))
doc = json.load(open(os.path.join(out, "formulas.json"), encoding="utf-8"))
recs = doc["formulas"] if isinstance(doc, dict) else doc
lex = json.load(open(os.path.join(out, "paper_lexicon.json"), encoding="utf-8"))
cons = lex.get("constructions") or {}
def count(name):
    path = os.path.join(out, name)
    if not os.path.exists(path):
        return "-"
    d = json.load(open(path, encoding="utf-8"))
    return len(d.get("items") or d.get("formulas") or [])
print("  sentences      :", sents)
print("  formulas       :", len(recs))
print("  constructions  :", len(cons),
      "| open:", sum(1 for c in cons.values() if not c.get("reading")))
print("  answers        : constructions %s, slots %s, boundaries %s"
      % (count("construction_answers.json"), count("slot_answers.json"),
         count("sentence_answers.json")))
print("  unknown names  :", ", ".join(lex.get("unknown_commands") or {}) or "none")
unresolved = os.path.join(out, "unresolved.log")
if os.path.exists(unresolved):
    print("  unresolved     :", sum(1 for _ in open(unresolved, encoding="utf-8")))
for name in ("construction_todo.json", "slot_todo.json", "sentence_todo.json",
             "role_todo.json", "names_todo.json", "human_todo.json"):
    print("  %-22s %s" % (name, "pending" if os.path.exists(os.path.join(out, name)) else "-"))
PY

case "$STATUS" in
failed) exit 1 ;;
questions\ pending) exit 3 ;;
esac
exit 0
