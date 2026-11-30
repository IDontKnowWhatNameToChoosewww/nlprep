#!/usr/bin/env python3
"""Ask one sentence for its logical structure, or for "cannot" (TREE-PLAN.md §6.4).

One model call per sentence.  The tree does NOT split subject/predicate/object: a leaf is
the whole text of one atomic proposition, copied from the sentence.  The answer is

    {"id": "...", "kind": "structure", "structure": <node>}
    {"id": "...", "kind": "cannot", "reason": "navigation|motivation|argument|other"}

Node types: implies (children = [premises, conclusion]), and/or/iff (children),
not (one child), forall/exists ("binds" = ["MATHn", ...], one child), leaf ("text" = an
atomic proposition copied verbatim).  The validator checks the shape, that every text is
locatable, and that every MATHn/REFn is used exactly once (in a leaf or a bind).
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

PLACEHOLDER = re.compile(r"(?:MATH|REF)\d+")
NODE_TYPES = ("implies", "and", "or", "iff", "not", "forall", "exists", "leaf")
CANNOT = ("navigation", "motivation", "argument", "other")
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
- "leaf": "text" = the whole text of ONE atomic proposition, copied character for
  character from the sentence; children = [].
Do NOT split a leaf into subject/predicate/object; the leaf is the clause itself.
Every leaf text must be copied exactly from the sentence, and every MATHn / REFn in the
sentence must appear in exactly one leaf or in a bind.
Each item may carry "formulas": {MATHn: LaTeX}.  It is context only -- use it to see what
the mathematical object is (which noun a relative clause modifies, what a condition depends
on), but keep MATHn in the leaf text; never replace a placeholder with its LaTeX.
If the sentence states no mathematics (outline, history, motivation, narration such as
"now we prove MATH5 using REF2"), answer "cannot" with a reason.
Two constructions must keep their relation instead of being flattened:
- a leading condition ("When ...", "If ...", "Suppose ...", "For ...") and the main clause:
  keep them in one leaf, or make the condition a premise of an "implies" node -- never drop
  the condition and never reduce the whole sentence to the main clause alone;
- "A and B ... , respectively, ..." or "respectively" pairs: keep the whole paired
  construction in one leaf -- do not merge both subjects into the first item and do not
  split one pair into two unrelated leaves.
Return only the JSON object for each id, under {"answers":[...]}.
sentences:"""


def key(ident, text):
    return hashlib.sha1(("structure2|%s|%s" % (ident, text)).encode("utf-8")
                        ).hexdigest()[:16]


def load_formulas(run):
    path = os.path.join(run, "formulas.json")
    if not os.path.exists(path):
        return {}
    out = {}
    for rec in json.load(open(path, encoding="utf-8")):
        ident = rec.get("id")
        if not ident:
            continue
        latex = rec.get("raw") or rec.get("expanded") or ""
        if latex:
            out[ident] = latex[:160]
    return out


def load_items(a):
    rows = []
    path = (os.path.join(a.run, "sentences.jsonl") if a.run
            else os.path.join(HERE, a.items))
    formulas = load_formulas(a.run) if a.run else {}
    for line in open(path, encoding="utf-8"):
        if line.strip():
            rec = json.loads(line)
            text = rec.get("text") or ""
            mine = {m.group(0): formulas[m.group(0)]
                    for m in PLACEHOLDER.finditer(text)
                    if m.group(0) in formulas}
            rows.append({"id": rec.get("sid") or str(rec.get("id")),
                         "text": text, "formulas": mine})
    return rows


def locate(text, phrase):
    """Character span of phrase in text, case-insensitive fallback, or None."""
    if not phrase:
        return None
    pos = text.find(phrase)
    if pos < 0:
        pos = text.lower().find(phrase.lower())
    if pos < 0:
        return None
    return (pos, pos + len(phrase))


def check_node(text, node, spans, probs, binds):
    if not isinstance(node, dict):
        probs.append("node is not an object")
        return
    typ = node.get("type")
    if typ not in NODE_TYPES:
        probs.append("unknown node type %r" % (typ,))
        return
    if typ == "leaf":
        phrase = node.get("text")
        if not isinstance(phrase, str) or not phrase.strip():
            probs.append("leaf has no text")
            return
        sp = locate(text, phrase)
        if sp is None:
            probs.append("leaf text not found verbatim: %r" % phrase[:50])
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
        row = {"id": rec["id"], "text": rec["text"]}
        if rec.get("formulas"):
            row["formulas"] = rec["formulas"]
        lines.append(json.dumps(row, ensure_ascii=False))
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
                          "invalid": len(invalid), "kinds": kinds},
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
