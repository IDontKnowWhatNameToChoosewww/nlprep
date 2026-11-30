#!/usr/bin/env python3
"""Ask one sentence for its logical structure, or for "cannot" (TREE-PLAN.md §6.4).

One model call per sentence replaces the separate paragraph/role/atom questions.  The
answer is either

    {"id": "...", "kind": "structure", "structure": <node>}
    {"id": "...", "kind": "cannot", "reason": "navigation|motivation|argument|other"}

A node is {"type": ..., "children": [...], ...} with the types of TREE-PLAN §4.2.  The
predicate and arguments of an atom are fragments of the sentence; the validator checks
that every fragment is locatable verbatim and that every MATHn/REFn is used exactly once.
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
from ask_spans import locate  # noqa: E402

PLACEHOLDER = re.compile(r"(?:MATH|REF)\d+")
NODE_TYPES = ("implies", "and", "or", "iff", "not", "forall", "exists", "atom",
              "slot", "ref")
CANNOT = ("navigation", "motivation", "argument", "other")
KIND = ("subject", "object", "complement", "adverbial", "other")
BATCH = 6

PROMPT = """Write the logical structure of each sentence, or answer that it states no
mathematics.  One object per id:
{"id":"<id>","kind":"structure","structure":<node>}
or
{"id":"<id>","kind":"cannot","reason":"navigation|motivation|argument|other"}

A node is {"type":..., "children":[...], ...}:
- "implies": children = [premises, conclusion] (first child is the premises);
- "and" / "or" / "iff": children;
- "not": one child;
- "forall" / "exists": "binds" = ["MATHn", ...]; one child;
- "atom": "predicate" = the verb phrase copied exactly from the sentence,
  "arguments" = [{"role":"subject|object|complement|adverbial|other","text":"<exact substring>"}, ...];
  children = [].
Every predicate/argument text must be copied character for character from the sentence.
Every MATHn / REFn must appear in exactly one atom argument or in a bind.
If the sentence states no mathematics (outline, history, motivation, narration such as
"now we prove MATH5 using REF2"), answer "cannot" with a reason.
Return only the JSON object for each id, under {"answers":[...]}.
sentences:"""


def key(ident, text):
    return hashlib.sha1(("structure|%s|%s" % (ident, text)).encode("utf-8")
                        ).hexdigest()[:16]


def load_items(a):
    rows = []
    if a.run:
        path = os.path.join(a.run, "sentences.jsonl")
    else:
        path = os.path.join(HERE, a.items)
    for line in open(path, encoding="utf-8"):
        if line.strip():
            rec = json.loads(line)
            rows.append({"id": rec.get("sid") or str(rec.get("id")),
                         "text": rec.get("text") or ""})
    return rows


def check_node(text, node, spans, probs, binds):
    if not isinstance(node, dict):
        probs.append("node is not an object")
        return
    typ = node.get("type")
    if typ not in NODE_TYPES:
        probs.append("unknown node type %r" % (typ,))
        return
    if typ == "atom":
        pred = node.get("predicate")
        if not isinstance(pred, str) or not pred.strip():
            probs.append("atom has no predicate")
        else:
            sp = locate(text, pred)
            if sp is None:
                probs.append("atom predicate not found verbatim: %r" % pred[:40])
            else:
                spans.append(sp)
        for arg in node.get("arguments") or []:
            if not isinstance(arg, dict):
                probs.append("argument is not an object")
                continue
            if arg.get("role") not in KIND:
                probs.append("argument has role %r" % (arg.get("role"),))
            phrase = arg.get("text")
            if not isinstance(phrase, str) or not phrase.strip():
                probs.append("argument has no text")
                continue
            sp = locate(text, phrase)
            if sp is None:
                probs.append("argument not found verbatim: %r" % phrase[:40])
            else:
                spans.append(sp)
        return
    if typ in ("forall", "exists"):
        for b in node.get("binds") or []:
            binds.add(str(b))
    for child in node.get("children") or []:
        check_node(text, child, spans, probs, binds)


def validate(text, rec):
    probs = []
    if not isinstance(rec, dict):
        return None, ["not an object"]
    kind = rec.get("kind")
    if kind == "cannot":
        reason = rec.get("reason")
        if reason not in CANNOT:
            return None, ["cannot with reason %r" % (reason,)]
        return {"kind": "cannot", "reason": reason}, []
    if kind != "structure":
        return None, ["kind is %r" % (kind,)]
    spans, binds = [], set()
    check_node(text, rec.get("structure"), spans, probs, binds)
    for x in range(len(spans)):
        for y in range(x + 1, len(spans)):
            s1, e1 = spans[x]
            s2, e2 = spans[y]
            if s1 < e2 and s2 < e1:
                pass  # overlap is not one of the three mechanical checks
    uncovered = []
    for m in PLACEHOLDER.finditer(text):
        if m.group(0) in binds:
            continue
        covered = sum(1 for s, e in spans if s <= m.start() and m.end() <= e)
        if covered != 1:
            uncovered.append(m.group(0))
    if uncovered:
        probs.append("placeholders not used exactly once: %s"
                     % ", ".join(uncovered[:6]))
    if probs:
        return None, probs
    return {"kind": "structure", "structure": rec["structure"]}, []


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
    ans_path = os.path.join(out, "structure_answers.json")
    doc = {"answers": {}, "invalid": {}}
    if os.path.exists(ans_path):
        doc = json.load(open(ans_path, encoding="utf-8"))
    answers, invalid = doc.get("answers") or {}, doc.get("invalid") or {}
    if not a.answer and not a.report:
        print("%d sentences, %d answered, %d invalid" % (len(items),
                                                         len(answers), len(invalid)))
        return 0
    if a.report:
        kinds = {"structure": 0, "cannot": 0}
        for v in answers.values():
            kinds[v.get("kind")] = kinds.get(v.get("kind"), 0) + 1
        print(json.dumps({"sentences": len(items), "answered": len(answers),
                          "invalid": len(invalid),
                          "kinds": kinds}, ensure_ascii=False))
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
        except Exception as exc:  # noqa: BLE001
            return block, "error %r" % (exc,)
        got = P._json_from(text) or {}
        out = {}
        for rec in got.get("answers") or []:
            ident = str(rec.get("id") or "")
            item = next((x for x in block if x["id"] == ident), None)
            if item is None:
                continue
            parsed, probs = validate(item["text"], rec)
            out[key(item["id"], item["text"])] = (parsed, probs)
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
                    print("%d/%d batches, answered %d, rejected %d"
                          % (done, len(blocks), len(answers), len(invalid)),
                          flush=True)
    save()
    print("answers ->", ans_path, "answered", len(answers),
          "rejected", len(invalid), "of", len(items))
    return 0


if __name__ == "__main__":
    sys.exit(main())
