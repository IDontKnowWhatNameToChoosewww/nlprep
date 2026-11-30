#!/usr/bin/env python3
"""Ask the model for a sentence's predicate and ordered arguments, then locate them in
the original text (TREE-PLAN.md §6.2 step 5: the atom is the predicate plus ordered
arguments; the model gives the phrases, rules turn them into spans and check them,
DepCCG cross-checks).

    python3 ask_spans.py --run OUT                 # what is open
    python3 ask_spans.py --run OUT --answer        # ask, validate, write answers
    python3 ask_spans.py --run OUT --report        # acceptance summary
    python3 ask_spans.py --items FILE --answer     # items: {"id","text"} per line

The model answers with exact substrings ("predicate": "...", arguments' "text": "...");
this script turns them into character spans with str.find, so the model never has to
count characters.  Accepted answers are cached by (id, text) hash in
OUT/spans_answers.json; rejected ones stay open and are listed under "invalid".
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

PROMPT = """For each sentence, give the predicate and its ordered arguments as exact substrings
of that sentence (copy the words, do not paraphrase).
Return one object per id:
{"id":"<id>",
 "predicate":"<exact substring of the sentence>",
 "arguments":[{"role":"subject|object|complement|adverbial|other",
               "text":"<exact substring>"}, ...]}
Rules:
- every "text" and "predicate" must be copied character for character from the sentence;
- they must not overlap each other;
- every MATHn / REFn placeholder in the sentence must fall inside exactly one of them;
- arguments are in the order they appear in the sentence;
- if the sentence has no clear predicate (a bare formula, a fragment), return
  {"id":"<id>","predicate":null,"arguments":[]}.
Answer as {"answers":[...]} and nothing else.
sentences:"""


def key(ident, text):
    return hashlib.sha1(("%s|%s" % (ident, text)).encode("utf-8")).hexdigest()[:16]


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
    """Character span of phrase in text, or None.  Prefer the unique occurrence."""
    if not phrase:
        return None
    pos = text.find(phrase)
    if pos < 0:
        pos = text.lower().find(phrase.lower())
    if pos < 0:
        return None
    return (pos, pos + len(phrase))


def validate(text, rec):
    """Return (spans, problems).  spans: {predicate: [s,e], arguments: [...], roles}."""
    probs = []
    if not isinstance(rec, dict):
        return None, ["not an object"]
    pred = rec.get("predicate")
    pred_span = None
    if pred is not None:
        if not isinstance(pred, str) or not pred.strip():
            probs.append("predicate is not a non-empty string")
        else:
            pred_span = locate(text, pred)
            if pred_span is None:
                probs.append("predicate not found verbatim: %r" % pred[:40])
    args = rec.get("arguments") or []
    if not isinstance(args, list):
        probs.append("arguments is not a list")
        args = []
    spans = []
    if pred_span:
        spans.append(("predicate", pred_span[0], pred_span[1]))
    clean = []
    for k, arg in enumerate(args):
        if not isinstance(arg, dict):
            probs.append("argument %d is not an object" % k)
            continue
        role = arg.get("role")
        if role not in ROLES:
            probs.append("argument %d has role %r" % (k, role))
        phrase = arg.get("text")
        if not isinstance(phrase, str) or not phrase.strip():
            probs.append("argument %d has no non-empty text" % k)
            continue
        sp = locate(text, phrase)
        if sp is None:
            probs.append("argument %d not found verbatim: %r" % (k, phrase[:40]))
            continue
        spans.append(("argument %d" % k, sp[0], sp[1]))
        clean.append({"role": role, "text": phrase, "start": sp[0], "end": sp[1]})
    for i in range(len(spans)):
        for j in range(i + 1, len(spans)):
            _, s1, e1 = spans[i]
            _, s2, e2 = spans[j]
            if s1 < e2 and s2 < e1:
                probs.append("%s and %s overlap" % (spans[i][0], spans[j][0]))
    uncovered = []
    for m in PLACEHOLDER.finditer(text):
        covered = sum(1 for _, s, e in spans if s <= m.start() and m.end() <= e)
        if covered != 1:
            uncovered.append(m.group(0))
    if pred is None and args:
        probs.append("no predicate but arguments given")
    if probs:
        return None, probs
    return {"predicate": pred, "predicate_span": pred_span,
            "arguments": clean, "uncovered_placeholders": uncovered}, []



def token_offsets(text, tokens):
    """Character offsets of each token, or None if a token is not found in order."""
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
        print(json.dumps({"sentences": len(items), "accepted": len(answers),
                          "rejected": len(invalid),
                          "open": len(items) - len(answers) - len(invalid)},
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
                ps = to_token_span(item["text"], toks,
                                   parsed.get("predicate_span"))
                if ps:
                    parsed["predicate_tokens"] = ps
                for arg in parsed.get("arguments") or []:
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
