#!/usr/bin/env python3
"""Select what a paper keeps: statements, their context, and what they cite.

One run directory in, three files out (SELECTION-PLAN.md):

    selection.jsonl        one line per proposition (statement), sentence ids only
    selection_todo.json    units whose purpose the env table cannot name
    selection.meta.json    counts, for the batch and for the ledger

No model, no downstream import, standard library only.  The plan's rules are
numbered in the comments; the run is deterministic (input order, no sets in
output).
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
from collections import OrderedDict

KEEP = ("assertion", "definition", "setup", "notation", "open")
PURPOSE = [
    ("assertion", r"theorem|lemma|proposition|corollary|claim|fact|observation|"
                  r"property|statement|principle|sublemma|addendum|scholium|"
                  r"criterion|formula"),
    ("definition", r"definition|construction|defn"),
    ("setup", r"assumption|hypothes|setup|set-up|setting|situation|standing|condition"),
    ("notation", r"notation|convention|terminolog"),
    ("open", r"conjecture|question|problem|exercise|open"),
    ("remark", r"remark|example|note|warning|caution|digression|comment|exercise"),
    ("proof", r"^proof"),
]
DROP_PURPOSE = ("acknowledgments", "acknowledgements")
FOOTNOTE_KINDS = ("footnote", "footnotetext", "symbolfootnote")
ITEM_RE = re.compile(r"^(.*?)/item\d+$")
LABEL_RE = re.compile(r"^\s*(?:\((?:\w{1,4})\)|[A-Za-z0-9]{1,4}\.)\s+")
CONTEXT_RE = re.compile(r"^(Let|Denote|Write|Define|Fix|Throughout|Henceforth|"
                        r"From now on|Unless otherwise|We denote|We write|"
                        r"We define|We say)\b|\b(we say|is called)\b", re.I)
CONVENTION_RE = re.compile(r"^(Throughout|Henceforth|From now on|"
                           r"Unless otherwise stated)\b", re.I)
PREMISE_RE = re.compile(r"^(Let|Suppose|Assume|Fix|Given|Consider|Take|Choose|"
                        r"Define|Using|We (fix|assume|suppose|require)|"
                        r"From now on|Henceforth)\b|"
                        r"^For (?!example|instance)\b|"
                        r"^All\b.{0,60}\bassumed\b", re.I)
# "It follows", "this shows", "we conclude" are inference markers: they state
# the conclusion, the same as "Hence".  The review moved thirty-nine sentences
# here, and these were the missing words.
CONCL_RE = re.compile(r"^(Then|Hence|Consequently|Therefore|Thus|It follows|"
                      r"This (shows|implies|gives|proves|means|proves that)|"
                      r"We (conclude|deduce|obtain|get)|"
                      r"As a (consequence|result))\b", re.I)
CONT_RE = re.compile(r"^(Moreover|Furthermore|In addition|In particular|Also|"
                     r"Further|More generally|Similarly|In a similar way|"
                     r"Additionally|The converse)\b", re.I)
DEFIN_RE = re.compile(r"\b(we say|is called|is said to be|denote)\b", re.I)
PLACEHOLDER = re.compile(r"(?:MATH|REF)\d+")
DECL_RE = re.compile(r"^(let|assume|suppose|fix|define|choose|take|"
                     r"we (fix|assume|suppose|define|choose|take))\b", re.I)

LEDGER_KINDS = ("select:no-purpose", "select:no-role", "select:ref-unresolved",
                "select:paper-pending", "select:self-enclosed")


def purpose(env):
    e = (env or "").lower()
    if e in ("prose", "item", ""):
        return e or "prose"
    if e.startswith("acknowledg"):
        return "acknowledgments"
    if e == "caption":
        return "caption"
    for name, pat in PURPOSE:
        if re.search(pat, e):
            return name
    return "other"


def prefix(a, b):
    """Section scopes are ancestor paths: a is a prefix of b."""
    return list(a or []) == list(b or [])[:len(a or [])]


def strip_label(text):
    return LABEL_RE.sub("", text or "", 1)


def role_of(sent, purpose_name, nxt_is_item, after_premise):
    """Rule 4: one role per sentence, no guessing."""
    kind = sent.get("content_kind")
    if kind in ("formula_only", "reference_only"):
        return "formula" if kind == "formula_only" else "reference"
    text = strip_label(sent.get("text") or "")
    low = text.lower()
    if purpose_name == "definition" and DEFIN_RE.search(low):
        return "definition"
    if PREMISE_RE.search(low):
        return "premise"
    if re.match(r"^then\b", low) and nxt_is_item:
        # a bare "Then" is a leadin only when the items it announces follow it;
        # otherwise it is an ordinary conclusion (the 11-25 gold set changed
        # exactly this in sixteen places)
        return "leadin"
    if CONCL_RE.search(low):
        return "conclusion"
    if CONT_RE.search(low):
        return "continuation"
    if after_premise:
        return "conclusion"
    if purpose_name == "definition" and DEFIN_RE.search(low):
        return "definition"
    return "other"


def load_run(out):
    def read(name, default):
        path = os.path.join(out, name)
        if not os.path.exists(path):
            return default
        with open(path, encoding="utf-8") as fh:
            return json.load(fh)

    sents = []
    path = os.path.join(out, "sentences.jsonl")
    if os.path.exists(path):
        for line in open(path, encoding="utf-8"):
            if line.strip():
                sents.append(json.loads(line))
    doc = read("formulas.json", {"formulas": []})
    forms = doc["formulas"] if isinstance(doc, dict) else doc
    return sents, forms, read("content_blocks.json", []), read("split_status.json", {})


def _new_prop(paper, unit, sent, pu):
    return {"paper": paper, "id": unit, "env": sent.get("env"), "purpose": pu,
            "asserted": True, "title": sent.get("title"),
            "section": sent.get("section"),
            "section_scope": sent.get("section_scope") or [],
            "sentences": [], "items": [], "item_order": [],
            "context": [], "conventions": [],
            "carried": [], "unresolved_refs": [], "cites": [],
            "footnotes": [], "owned_by": [], "flags": {}}


def _carry(target, props, item_map, label_fid, resolved, sent_formulas):
    if target in props:
        p = props[target]
        return {"target": target, "kind": "unit",
                "sids": [x["sid"] for x in p["sentences"]]}
    if target in item_map:
        return {"target": target, "kind": "item", "unit": target,
                "sids": list(item_map[target])}
    for unit in props:
        for it in props[unit]["items"]:
            if it["unit"].startswith(target + "/"):
                return {"target": target, "kind": "item", "unit": it["unit"],
                        "sids": list(it["sids"])}
    if target in label_fid:
        f = label_fid[target]
        return {"target": target, "kind": "formula", "formula": f.get("id"),
                "sids": sent_formulas.get(f.get("id"), [])}
    if target in resolved:
        fid = resolved[target]
        return {"target": target, "kind": "formula", "formula": fid,
                "sids": sent_formulas.get(fid, [])}
    return None


def _clean(p):
    return {"paper": p["paper"], "id": p["id"], "env": p["env"],
            "purpose": p["purpose"], "asserted": p["asserted"],
            "title": p["title"], "section": p["section"],
            "section_scope": p["section_scope"],
            "sentences": p["sentences"], "items": p["items"],
            "context": p["context"], "conventions": p["conventions"],
            "carried": p["carried"], "unresolved_refs": p["unresolved_refs"],
            "cites": p["cites"], "footnotes": p["footnotes"],
            "owned_by": p["owned_by"], "flags": p["flags"]}


def select(out, paper):
    sents, forms, blocks, status = load_run(out)
    issues = {k: [] for k in LEDGER_KINDS}
    meta = {"paper": paper, "sentences": len(sents), "formulas": len(forms),
            "propositions": 0, "purposes": {}, "items": 0, "roles": {},
            "carried": {}, "unresolved_refs": 0, "cites": 0,
            "footnotes": 0, "pending_blocks": 0, "skipped": None}

    if len(sents) < 10:
        meta["skipped"] = "paper-pending"
        issues["select:paper-pending"].append({"paper": paper,
                                               "sentences": len(sents)})
        return [], issues, meta

    order = {s["sid"]: i for i, s in enumerate(sents)}
    by_sid = {s["sid"]: s for s in sents}
    by_unit = OrderedDict()
    for s in sents:
        by_unit.setdefault(s.get("unit") or "", []).append(s)

    # ---- rule 1: propositions, items merged back ------------------------
    props = OrderedDict()
    for unit, ss in by_unit.items():
        pu = purpose(ss[0].get("env"))
        m = ITEM_RE.match(unit)
        if m and pu in KEEP:
            base = m.group(1)
            prop = props.get(base)
            if prop is None:
                prop = props[base] = _new_prop(paper, base, ss[0], pu)
            prop["item_order"].append(unit)
            for s in ss:
                prop["sentences"].append({"sid": s["sid"], "role": "item",
                                          "_unit": unit})
            meta["items"] += 1
            continue
        if pu in KEEP:
            prop = props.get(unit)
            if prop is None:
                prop = props[unit] = _new_prop(paper, unit, ss[0], pu)
            else:
                prop["env"] = ss[0].get("env") or prop["env"]
                prop["title"] = ss[0].get("title") or prop["title"]
                prop["section"] = ss[0].get("section") or prop["section"]
            for s in ss:
                prop["sentences"].append({"sid": s["sid"]})
            continue
        if pu in DROP_PURPOSE:
            continue
        if pu == "other":
            issues["select:no-purpose"].append(
                {"paper": paper, "unit": unit, "env": ss[0].get("env"),
                 "sids": [s["sid"] for s in ss]})

    # ---- rule 1.4: nested units --------------------------------------
    for s in sents:
        enc = list(s.get("enclosing_units") or [])
        if not enc:
            continue
        own = s.get("unit") or ""
        if own in enc:
            issues["select:self-enclosed"].append({"paper": paper, "unit": own,
                                                   "sid": s["sid"]})
            continue
        outer = next((u for u in enc if u in props), None)
        if outer is None:
            continue
        if own in props:
            inner = props[own]
            rec = next((x for x in inner["sentences"] if x["sid"] == s["sid"]),
                       None)
            if rec is not None:
                inner["sentences"].remove(rec)
                rec = dict(rec)
                rec.pop("_unit", None)
                rec["nested"] = True
                props[outer]["sentences"].append(rec)
        else:
            got = props[outer]["owned_by"]
            if s["sid"] not in got:
                got.append(s["sid"])

    props = OrderedDict((u, p) for u, p in props.items() if p["sentences"])
    order_sid = lambda sid: order.get(sid, 10 ** 9)
    for p in props.values():
        p["sentences"].sort(key=lambda x: order_sid(x["sid"]))

    # ---- rule 3: purposes ---------------------------------------------
    for p in props.values():
        p["asserted"] = p["purpose"] != "open"
        meta["purposes"][p["purpose"]] = meta["purposes"].get(p["purpose"], 0) + 1
    meta["propositions"] = len(props)

    # ---- rule 4: roles -------------------------------------------------
    for p in props.values():
        first_premise_seen = False
        for i, rec in enumerate(p["sentences"]):
            text = by_sid[rec["sid"]].get("text") or ""
            if rec.get("role") == "item" and LABEL_RE.match(text):
                pass                      # a real "(a)" item keeps its label role
            else:
                nxt = p["sentences"][i + 1] if i + 1 < len(p["sentences"]) else None
                nxt_item = bool(nxt and nxt.get("role") == "item")
                rec["role"] = role_of(by_sid[rec["sid"]], p["purpose"],
                                      nxt_item, first_premise_seen)
            if rec.get("role") == "premise" and i == len(p["sentences"]) - 1 \
                    and p["purpose"] != "definition" \
                    and not DECL_RE.match(strip_label(
                        by_sid[rec["sid"]].get("text") or "")):
                # "Given any X, there is Y" states the claim; "Let/Assume/Fix X"
                # only introduces a premise.  The declaration verb is the line.
                rec["role"] = "conclusion"
            if rec.get("role") == "other" and p["purpose"] == "definition" \
                    and i == len(p["sentences"]) - 1:
                # the defining sentence of a definition unit, even without a
                # "we say"/"is called" marker
                rec["role"] = "definition"
            elif rec.get("role") == "other" and not first_premise_seen \
                    and i == len(p["sentences"]) - 1:
                # a proposition with no premise still has a claim: the sentence
                # at the end of it is that claim, even without "Then"
                rec["role"] = "conclusion"
            if rec.get("role") == "premise":
                first_premise_seen = True
            meta["roles"][rec["role"]] = meta["roles"].get(rec["role"], 0) + 1
            if rec.get("role") == "other":
                issues["select:no-role"].append({"paper": paper, "sid": rec["sid"],
                                                 "unit": p["id"]})

    # item units keep only the sentences that really are items
    for p in props.values():
        collected = []
        keep = []
        for rec in p["sentences"]:
            unit = rec.pop("_unit", None)
            if rec.get("role") == "item" and unit:
                collected.append((unit, rec["sid"]))
            else:
                keep.append(rec)
        p["sentences"] = keep
        p["items"] = [{"unit": u, "sids": [sid for uu, sid in collected if uu == u]}
                      for u in p["item_order"]
                      if any(uu == u for uu, _ in collected)]
        p["items"] = [it for it in p["items"] if it["sids"]]
        p.pop("item_order", None)

    # ---- rule 5 and 6: context and conventions -------------------------
    prose = [s for s in sents if purpose(s.get("env")) == "prose"]
    for p in props.values():
        first = order_sid(p["sentences"][0]["sid"]) if p["sentences"] else 0
        scope = p.get("section_scope") or []
        for s in prose:
            if order[s["sid"]] >= first:
                continue
            sscope = s.get("section_scope") or []
            low = s.get("text") or ""
            if CONTEXT_RE.search(low) and prefix(sscope, scope):
                if CONVENTION_RE.search(low):
                    why = "convention"
                elif re.search(r"\b(is called|we say|is said to be|is defined)\b",
                               low, re.I):
                    why = "definition"
                elif re.match(r"^fix\b", low, re.I):
                    why = "fix"
                else:
                    why = "notation-introduction"
                p["context"].append({"sid": s["sid"], "why": why})
            if CONVENTION_RE.search(low):
                conv_scope = [] if re.search(r"(in|throughout) this paper", low, re.I) \
                    else sscope
                if prefix(conv_scope, scope):
                    p["conventions"].append({"sid": s["sid"],
                                             "scope": conv_scope})

    # ---- rule 7 and 10: references, footnotes --------------------------
    fid_form = {f.get("id"): f for f in forms}
    label_fid, resolved = {}, {}
    for f in forms:
        if f.get("label"):
            label_fid[f["label"]] = f
        for r in f.get("resolved_references") or []:
            if isinstance(r, dict) and r.get("label") and r.get("formula"):
                resolved.setdefault(r["label"], r["formula"])
    item_map = {it["unit"]: it["sids"] for p in props.values()
                for it in p["items"]}
    block_by_ref = {b.get("anchor_ref"): b for b in blocks}
    sent_formulas = {}
    for s in sents:
        for fid in s.get("formulas") or []:
            sent_formulas.setdefault(fid, []).append(s["sid"])

    for p in props.values():
        for rec in p["sentences"] + [{"sid": sid} for it in p["items"]
                                     for sid in it["sids"]]:
            s = by_sid[rec["sid"]]
            for fid in s.get("formulas") or []:
                f = fid_form.get(fid)
                if not f:
                    continue
                kind = f.get("ref_kind")
                if kind == "content":
                    b = block_by_ref.get(fid)
                    if b and b.get("kind") in FOOTNOTE_KINDS \
                            and b.get("status") == "parsed":
                        p["footnotes"].append({"ref": fid, "block": b.get("id")})
                        meta["footnotes"] += 1
                    else:
                        meta["pending_blocks"] += 1
                    continue
                if kind == "cite":
                    p["cites"].append(f.get("ref_target") or "")
                    meta["cites"] += 1
                    continue
                if kind != "ref":
                    continue
                for target in (f.get("ref_target") or "").split(","):
                    target = target.strip()
                    if not target:
                        continue
                    got = _carry(target, props, item_map, label_fid, resolved,
                                 sent_formulas)
                    if got is None:
                        p["unresolved_refs"].append(target)
                        meta["unresolved_refs"] += 1
                        issues["select:ref-unresolved"].append(
                            {"paper": paper, "ref": fid, "target": target})
                    else:
                        got["ref"] = fid
                        p["carried"].append(got)
                        meta["carried"][got["kind"]] = \
                            meta["carried"].get(got["kind"], 0) + 1

    # ---- rule 8: postfix definitions -----------------------------------
    for p in props.values():
        for rec in p["sentences"]:
            text = by_sid[rec["sid"]].get("text") or ""
            if re.search(r",\s*where\b", text):
                tail = text.split(", where", 1)[1]
                if PLACEHOLDER.search(tail):
                    rec["has_where"] = True

    # ---- rule 9: introduction and restatement --------------------------
    def words_of(p):
        text = " ".join((by_sid[r["sid"]].get("text") or "")
                        for r in p["sentences"])
        return set(w.lower() for w in re.findall(r"[A-Za-z]+",
                                                 PLACEHOLDER.sub(" ", text)))

    intro = [p for p in props.values()
             if "introduction" in (p.get("section") or "").lower()]
    later = [p for p in props.values() if p not in intro]
    for p in props.values():
        p["flags"] = {"in_introduction": p in intro,
                      "restated_by": None, "quoted": None}
    for a in intro:
        wa = words_of(a)
        if not wa:
            continue
        best, score = None, 0.0
        for b in later:
            wb = words_of(b)
            if not wb:
                continue
            j = len(wa & wb) / float(len(wa | wb))
            if j > score:
                best, score = b["id"], j
        if score >= 0.8:
            a["flags"]["restated_by"] = best

    return [_clean(p) for p in props.values()], issues, meta


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--run", required=True, help="a split run directory")
    ap.add_argument("--paper", default=None)
    a = ap.parse_args(argv)
    out = a.run
    paper = a.paper or os.path.basename(os.path.normpath(out))
    lines, issues, meta = select(out, paper)
    with open(os.path.join(out, "selection.jsonl"), "w", encoding="utf-8") as fh:
        for rec in lines:
            fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
    with open(os.path.join(out, "selection_todo.json"), "w", encoding="utf-8") as fh:
        json.dump({"items": issues["select:no-purpose"]}, fh,
                  ensure_ascii=False, indent=1)
    meta["ledger"] = {k: len(v) for k, v in issues.items()}
    with open(os.path.join(out, "selection.meta.json"), "w", encoding="utf-8") as fh:
        json.dump(meta, fh, ensure_ascii=False, indent=1)
    print(json.dumps({k: meta[k] for k in ("paper", "sentences", "propositions",
                                           "items", "unresolved_refs",
                                           "footnotes", "skipped")},
                     ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
