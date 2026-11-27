#!/usr/bin/env python3
"""Build the certain standard set: only facts that hold by construction.

The 150-line AI review is kept as evidence (out/selection-survey/selection_review_ai.jsonl)
but it is not truth.  This script writes nlprep/data/selection_gold.jsonl from the split
artifacts alone, one line per paper:

    items        /itemN units that must merge into their base proposition
    kinds        content_kind -> the role the sentence must get (formula/reference)
    refs         every REF: target and the only possible kind (unit/item/formula/unresolved)
    footnotes    a content REF whose block is a parsed footnote
    conventions  convention sentences and the scope stated in the sentence (null = ask)
    intro        propositions whose section says Introduction
    has_where    sentences carrying ", where MATHn"

Every expectation is a structural fact of the artifacts, not a judgement, so the
mechanical side of selection.py must reproduce it 100%.
"""
import json
import os
import re
import sys

GTED = os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.dirname(os.path.abspath(__file__)))))
RUNS = sys.argv[1] if len(sys.argv) > 1 else "/tmp/sel100"
PAPERS = os.path.join(GTED, "nlprep", "out", "selection-survey", "papers.txt")
OUT = os.path.join(GTED, "nlprep", "data", "selection_gold.jsonl")

ITEM_RE = re.compile(r"^(.*?)/item\d+$")
LABEL_RE = re.compile(r"^\s*(?:\((?:\w{1,4})\)|[A-Za-z0-9]{1,4}\.)\s+")
CONV_RE = re.compile(r"^(Throughout|Henceforth|From now on|"
                     r"Unless otherwise stated)\b", re.I)
KEEP = ("theorem", "lemma", "proposition", "corollary", "claim", "sublemma",
        "fact", "observation", "definition", "notation", "convention",
        "terminology", "assumption", "hypothesis", "setting", "setup",
        "conjecture", "question")


def load(path, default):
    if not os.path.exists(path):
        return default
    if path.endswith(".jsonl"):
        return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]
    return json.load(open(path, encoding="utf-8"))


def purpose(env):
    e = (env or "").strip().lower().rstrip("*")
    return e if e in KEEP else None


def main():
    ids = open(PAPERS, encoding="utf-8").read().split()
    rows = []
    for pid in ids:
        run = os.path.join(RUNS, pid)
        sents = load(os.path.join(run, "sentences.jsonl"), [])
        if len(sents) < 10:
            rows.append({"paper": pid, "skipped": "paper-pending"})
            continue
        doc = load(os.path.join(run, "formulas.json"), {"formulas": []})
        forms = doc["formulas"] if isinstance(doc, dict) else doc
        blocks = load(os.path.join(run, "content_blocks.json"), [])
        labels = {f["label"] for f in forms if f.get("label")}
        resolved = {}
        for f in forms:
            for r in f.get("resolved_references") or []:
                if isinstance(r, dict) and r.get("label"):
                    resolved[r["label"]] = r.get("formula")
        units = {s["unit"] for s in sents}
        keep_units = {u for u in units
                      if u.split("/item")[0] and purpose(
                          next(s["env"] for s in sents if s["unit"] == u))}
        items = []
        for unit in sorted({u for u in units if ITEM_RE.match(u or "")}):
            m = ITEM_RE.match(unit)
            # The splitter numbers the lead-in before "(a)" as /itemN as well; a
            # piece with no item label is the statement's own text, not an item.
            sids = sorted({x["sid"] for x in sents
                           if x["unit"] == unit and LABEL_RE.match(x["text"] or "")})
            if not sids:
                continue
            env = next(x["env"] for x in sents
                       if x["unit"] == unit and x["sid"] in sids)
            items.append({"unit": unit, "base": m.group(1), "sids": sids,
                          "env": env})
        kinds = {s["sid"]: ("formula" if s.get("content_kind") == "formula_only"
                            else "reference")
                 for s in sents
                 if s.get("content_kind") in ("formula_only", "reference_only")}
        unit_of = {s["sid"]: s["unit"] for s in sents}
        item_units = {it["unit"] for it in items}
        base_of = {it["base"]: it["unit"] for it in items}
        # what a reference has to resolve to, by the same priority selection.py
        # uses: a kept statement -> its sentences; an item of one -> the item;
        # a label -> the formula; anything else -> unresolved
        prop_units = set(keep_units)
        merged_items = set()
        for unit in (u for u in units if ITEM_RE.match(u or "")):
            base = ITEM_RE.match(unit).group(1)
            # selection.py merges an item unit whose own environment is a kept
            # kind even when the paper has no base unit of its own
            env = next(x["env"] for x in sents if x["unit"] == unit)
            if base in keep_units or purpose(env):
                prop_units.add(base)
                merged_items.add(unit)
        # a proposition's own text = the sentences of its unit and of its item
        # units that carry no item label (the lead-in before "(a)")
        def own_text(u):
            for x in sents:
                if x["unit"] == u or x["unit"].startswith(u + "/item"):
                    if not LABEL_RE.match(x.get("text") or ""):
                        return True
            return False

        own_sentences = {u: own_text(u) for u in prop_units}

        def want_of(t):
            # same priority as selection.py's _carry: a proposition first, then a
            # merged item unit, then any other unit of the paper, then a label
            if t in prop_units:
                return "unit" if own_sentences.get(t) else "item"
            if t in merged_items:
                return "item"
            if any(u.startswith(t + "/") and u in merged_items for u in units):
                return "item"
            if t in units:
                return "unit"
            if t in labels or t in resolved:
                return "formula"
            return "unresolved"

        refs = []
        for s in sents:
            for fid in s.get("formulas") or []:
                f = next((x for x in forms if x.get("id") == fid), None)
                if not f or f.get("ref_kind") != "ref":
                    continue
                for t in (f.get("ref_target") or "").split(","):
                    t = t.strip()
                    if not t:
                        continue
                    refs.append({"sid": s["sid"], "ref": fid, "target": t,
                                 "want": want_of(t)})
        block_by_ref = {b.get("anchor_ref"): b for b in blocks}
        footnotes = []
        for s in sents:
            for fid in s.get("formulas") or []:
                f = next((x for x in forms if x.get("id") == fid), None)
                if f and f.get("ref_kind") == "content":
                    b = block_by_ref.get(fid)
                    if b and b.get("kind") in ("footnote", "footnotetext",
                                               "symbolfootnote") \
                            and b.get("status") == "parsed":
                        footnotes.append({"ref": fid, "block": b.get("id")})
        convs = []
        for s in sents:
            if s.get("env") != "prose":
                continue
            t = s.get("text") or ""
            if not CONV_RE.search(t):
                continue
            scope = None
            if re.search(r"\b(?:in|throughout|for)\s+(?:this|the)\s+"
                         r"(?:paper|article|note|thesis|monograph)\b", t, re.I):
                scope = []
            elif re.search(r"\b(?:in|throughout|for)\s+(?:this|the)\s+"
                           r"(?:section|subsection|chapter|paragraph)\b", t,
                           re.I):
                scope = s.get("section_scope") or []
            convs.append({"sid": s["sid"], "scope": scope})
        intro = [s["unit"] for s in sents
                 if "introduction" in (s.get("section") or "").lower()]
        has_where = []
        for s in sents:
            parts = re.split(r",\s*where\b", s.get("text") or "", maxsplit=1)
            if len(parts) == 2 and re.search(r"(?:MATH|REF)\d+", parts[1]):
                has_where.append(s["sid"])
        rows.append({"paper": pid, "skipped": None, "items": items,
                     "kinds": kinds, "refs": refs, "footnotes": footnotes,
                     "conventions": convs, "intro": sorted(set(intro)),
                     "has_where": has_where})
    with open(OUT, "w", encoding="utf-8") as fh:
        for r in rows:
            fh.write(json.dumps(r, ensure_ascii=False) + "\n")
    n_items = sum(len(r.get("items") or []) for r in rows)
    n_refs = sum(len(r.get("refs") or []) for r in rows)
    n_conv = sum(len(r.get("conventions") or []) for r in rows)
    print("papers %d | items %d | refs %d | conventions %d -> %s"
          % (len(rows), n_items, n_refs, n_conv, OUT))


if __name__ == "__main__":
    main()
