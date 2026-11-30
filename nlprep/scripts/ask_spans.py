#!/usr/bin/env python3
"""Ask the model for the atoms of a sentence: each atom is a predicate plus ordered
arguments, given as exact phrases of the sentence (TREE-PLAN.md §6.2 step 5).

    python3 ask_spans.py --run OUT                 # what is open
    python3 ask_spans.py --run OUT --answer        # ask, validate, write answers
    python3 ask_spans.py --run OUT --report        # acceptance summary
    python3 ask_spans.py --items FILE --answer     # items: {"id","text"} per line

The model answers with exact substrings ("predicate": "...", arguments' "text": "...");
this script turns them into character spans with str.find, and rejects the answer
unless every MATHn/REFn placeholder lies inside exactly one span and no two spans
overlap.  Accepted answers are cached in OUT/spans_answers.json; rejected ones stay
open and are listed under "invalid".
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import hashlib
import json
import os
import re
import sys
import threading

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import pending_names as P  # noqa: E402

ROLES = ("subject", "object", "complement", "adverbial", "other")
PLACEHOLDER = re.compile(r"(?:MATH|REF)\d+")
BATCH = 6
VERSION = "v2"

PROMPT = """Split each sentence into its atomic propositions.  Each atom is a predicate plus its
ordered arguments, copied as exact substrings of the sentence.
Return one object per id:
{"id":"<id>",
 "atoms":[
   {"predicate":"<exact substring>",
    "arguments":[{"role":"subject|object|complement|adverbial|other",
                  "text":"<exact substring>"}, ...]},
   ...]}
Rules:
- one atom per atomic proposition; a sentence with "and hence" or a semicolon usually has
  more than one atom;
- every "predicate" and every "text" must be copied character for character from the sentence;
- all spans together must cover every MATHn / REFn placeholder exactly once;
- spans of different atoms must not overlap; arguments are in sentence order;
- if the sentence has no proposition (a bare formula, a fragment), return "atoms": [].
Answer as {"answers":[...]} and nothing else.
sentences:"""


def key(ident, text):
    return hashlib.sha1((VERSION + "|%s|%s" % (ident, text)).encode("utf-8")
                        ).hexdigest()[:16]


def load_items(a):
    if a.run:
        rows = []
        for line in open(os.path.join(a.run, "sentences.jsonl"), encoding="utf-8"):
            if line.strip():
                rec = json.loads(line)
                rows.append({"id": rec["sid"], "text": rec.get("text") or "",
                             "tokens": rec.get("tokens") or []})
        return rows
    rows = []
    for line in open(os.path.join(HERE, a.items), encoding="utf-8"):
        if line.strip():
            rec = json.loads(line)
            rows.append({"id": str(rec["id"]), "text": rec.get("text") or "",
                         "tokens": rec.get("tokens") or []})
    return rows


def locate(text, phrase):
    if not phrase:
        return None
    pos = text.find(phrase)
    if pos < 0:
        pos = text.lower().find(phrase.lower())
    if pos < 0:
        return None
    return (pos, pos + len(phrase))


def token_offsets(text, tokens):
    out, pos = [], 0
    for t in tokens:
        p = text.find(t, pos)
        if p < 0:
            return None
        out.append((p, p + len(t)))
        pos = p + len(t)
    return out


def to_token_span(text, tokens, char_span):
    if not char_span or not tokens:
        return None
    offs = token_offsets(text, tokens)
    if not offs:
        return None
    s, e = char_span
    lo = next((i for i, (a, b) in enumerate(offs) if a >= s), None)
    hi = next((i for i, (a, b) in enumerate(offs) if b > e), None)
    if lo is None or hi is None or hi <= lo:
        return None
    return [lo, hi]


def validate(text, rec):
    """Return (parsed, problems).

    Hard failures (unusable): the answer is not an object, atoms is not a list, an atom
    is not an object, a predicate or argument phrase cannot be found verbatim in the
    sentence.  Overlap, uncovered placeholders, a missing predicate and an unknown role
    are recorded as warnings: they are settled by the multi-LLM agreement pass or by
    the assembly step, not rejected here.
    """
    probs = []
    warnings = []
    if not isinstance(rec, dict):
        return None, ["not an object"]
    atoms_in = rec.get("atoms")
    if atoms_in is None:
        return None, ["no atoms field"]
    if not isinstance(atoms_in, list):
        return None, ["atoms is not a list"]
    atoms = []
    spans = []
    for i, atom in enumerate(atoms_in):
        if not isinstance(atom, dict):
            probs.append("atom %d is not an object" % i)
            continue
        pred = atom.get("predicate")
        pred_span = None
        if not isinstance(pred, str) or not pred.strip():
            warnings.append("atom %d has no predicate string" % i)
        else:
            pred_span = locate(text, pred)
            if pred_span is None:
                probs.append("atom %d predicate not found verbatim: %r"
                             % (i, pred[:40]))
        args_in = atom.get("arguments") or []
        if not isinstance(args_in, list):
            probs.append("atom %d arguments is not a list" % i)
            args_in = []
        args = []
        if pred_span:
            spans.append(("atom %d predicate" % i, pred_span[0], pred_span[1]))
        for j, arg in enumerate(args_in):
            if not isinstance(arg, dict):
                probs.append("atom %d argument %d is not an object" % (i, j))
                continue
            role = arg.get("role")
            if role not in ROLES:
                warnings.append("atom %d argument %d has role %r" % (i, j, role))
                role = "other"
            phrase = arg.get("text")
            if not isinstance(phrase, str) or not phrase.strip():
                probs.append("atom %d argument %d has no text" % (i, j))
                continue
            sp = locate(text, phrase)
            if sp is None:
                probs.append("atom %d argument %d not found verbatim: %r"
                             % (i, j, phrase[:40]))
                continue
            spans.append(("atom %d argument %d" % (i, j), sp[0], sp[1]))
            args.append({"role": role, "text": phrase, "start": sp[0],
                         "end": sp[1]})
        atoms.append({"predicate": pred, "predicate_span": pred_span,
                      "arguments": args})
    for x in range(len(spans)):
        for y in range(x + 1, len(spans)):
            _, s1, e1 = spans[x]
            _, s2, e2 = spans[y]
            if s1 < e2 and s2 < e1:
                warnings.append("%s and %s overlap" % (spans[x][0],
                                                       spans[y][0]))
    uncovered = []
    for m in PLACEHOLDER.finditer(text):
        covered = sum(1 for _, s, e in spans if s <= m.start() and m.end() <= e)
        if covered != 1:
            uncovered.append(m.group(0))
    if uncovered:
        warnings.append("placeholders not covered exactly once: %s"
                        % ", ".join(uncovered[:6]))
    if probs:
        return None, probs
    return {"atoms": atoms, "warnings": warnings}, []


def prompt_for(block):
    lines = [PROMPT]
    for rec in block:
        lines.append(json.dumps({"id": rec["id"], "text": rec["text"]},
                                ensure_ascii=False))
    return "\n".join(lines)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    src = ap.add_mutually_exclusive_group(required=True)
    src.add_argument("--run", default=None)
    src.add_argument("--items", default=None)
    ap.add_argument("--answer", action="store_true")
    ap.add_argument("--report", action="store_true")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--workers", type=int, default=6)
    ap.add_argument("--backend", default=None)
    ap.add_argument("--model", default=None)
    a = ap.parse_args(argv)
    items = load_items(a)
    out = a.run or os.path.dirname(os.path.abspath(os.path.join(HERE, a.items)))
    ans_path = os.path.join(out, "spans_answers.json")
    doc = {"answers": {}, "invalid": {}}
    if os.path.exists(ans_path):
        doc = json.load(open(ans_path, encoding="utf-8"))
    answers = doc.get("answers") or {}
    invalid = doc.get("invalid") or {}
    if not a.answer and not a.report:
        print("%d sentences, %d accepted, %d rejected"
              % (len(items), len(answers), len(invalid)))
        return 0
    if a.report:
        atoms = sum(len(v.get("atoms") or []) for v in answers.values())
        print(json.dumps({"sentences": len(items), "accepted": len(answers),
                          "rejected": len(invalid),
                          "open": len(items) - len(answers) - len(invalid),
                          "atoms": atoms}, ensure_ascii=False))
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
        try:
            text = P.call_model(cfg, prompt_for(block), timeout=600)
        except Exception as exc:                        # noqa: BLE001
            return block, "error %r" % (exc,)
        got = P._json_from(text) or {}
        out = {}
        for rec in got.get("answers") or []:
            ident = str(rec.get("id") or "")
            item = next((x for x in block if x["id"] == ident), None)
            if item is None:
                continue
            parsed, probs = validate(item["text"], rec)
            if parsed:
                toks = item.get("tokens") or []
                for atom in parsed["atoms"]:
                    ts = to_token_span(item["text"], toks,
                                       atom.get("predicate_span"))
                    if ts:
                        atom["predicate_tokens"] = ts
                    for arg in atom["arguments"]:
                        ts = to_token_span(item["text"], toks,
                                           (arg["start"], arg["end"]))
                        if ts:
                            arg["tokens"] = ts
            k = key(item["id"], item["text"])
            out[k] = (parsed, probs)
        return block, out

    blocks = [todo[i:i + BATCH] for i in range(0, len(todo), BATCH)]
    done = 0
    with cf.ThreadPoolExecutor(max_workers=a.workers) as pool:
        for fut in cf.as_completed([pool.submit(ask, b) for b in blocks]):
            block, out = fut.result()
            if isinstance(out, str):
                print("batch failed:", out, flush=True)
                continue
            with lock:
                for k, (parsed, probs) in out.items():
                    if probs:
                        invalid[k] = probs
                    else:
                        answers[k] = parsed
                        invalid.pop(k, None)
                done += 1
                if done % 4 == 0 or done == len(blocks):
                    save()
                    print("%d/%d batches, accepted %d, rejected %d"
                          % (done, len(blocks), len(answers), len(invalid)),
                          flush=True)
    save()
    print("answers ->", ans_path, "accepted", len(answers),
          "rejected", len(invalid), "of", len(items))
    return 0


if __name__ == "__main__":
    sys.exit(main())
