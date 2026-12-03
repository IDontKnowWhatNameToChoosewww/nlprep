#!/usr/bin/env python3
"""Build the dependency graph's candidate edges for one run (TREE-PLAN 6.8).

    python3 doc_graph.py --run OUT --out OUT/graph.jsonl

Nodes are propositions (selection.jsonl), prose paragraphs (selection_prose.jsonl)
and, where they can be told apart, abstracts.  Edges are all *candidates*: ref,
convention, context, restates, symbol, anaphora, position.  Nothing here decides
that an edge is a real dependency; that is what the sampling in 6.8.4 is for.
"""
from __future__ import annotations

import argparse
import collections
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "..", "out", "symbol-types"))

PLACEHOLDER = re.compile(r"(?:MATH|REF)\d+")
SYMBOL = re.compile(
    r"^(?:[A-Za-z]|\\[A-Za-z]+|\\math(?:cal|bb|frak|sf|rm|bf|it)\{[A-Za-z]{1,3}\})"
    r"(?:[\^_]\{?[0-9A-Za-z+\-]{1,6}\}?)*'{0,2}$")
ANAPHORA = re.compile(
    r"\b(as above|as before|in this case|in that case|under these assumptions|"
    r"the previous (section|result|lemma|proposition)|the above|"
    r"this (section|paper))\b", re.I)
EDGES = ("ref", "convention", "context", "restates", "symbol", "anaphora",
         "position")


def load_jsonl(path):
    if not os.path.exists(path):
        return []
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def load_json(path, default):
    if not os.path.exists(path):
        return default
    return json.load(open(path, encoding="utf-8"))


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--run", required=True)
    ap.add_argument("--out", default=None)
    ap.add_argument("--paper", default=None)
    a = ap.parse_args(argv)
    run = a.run
    paper = a.paper or os.path.basename(os.path.normpath(run))
    props = load_jsonl(os.path.join(run, "selection.jsonl"))
    prose = load_jsonl(os.path.join(run, "selection_prose.jsonl"))
    sents = {s["sid"]: s for s in load_jsonl(os.path.join(run, "sentences.jsonl"))}
    formulas = load_json(os.path.join(run, "formulas.json"), [])
    fmap = {}
    for f in formulas:
        if isinstance(f, dict) and f.get("id"):
            fmap[f["id"]] = f

    nodes = {}
    sid_node = {}
    order = []

    def add_node(node, sids, section, origin):
        nodes[node] = {"node": node, "origin": origin, "section": section,
                       "sids": list(dict.fromkeys(sids))}
        order.append(node)
        for sid in sids:
            sid_node.setdefault(sid, node)

    for p in props:
        sids = [x["sid"] for x in p.get("sentences") or []]
        for it in p.get("items") or []:
            sids.extend(it.get("sids") or [])
        add_node("prop:" + p["id"], sids, p.get("section") or "", "prop")
    for r in prose:
        origin = "abstract" if not (r.get("section") or "") else "prose"
        add_node(r.get("node") or ("prose:" + r["unit"]), r.get("sids") or [],
                 r.get("section") or "", origin)
    # notes, examples, footnotes: units that are neither propositions nor prose
    covered = {sid for n in nodes.values() for sid in n["sids"]}
    extra = collections.OrderedDict()
    for sid, s in sents.items():
        if sid in covered:
            continue
        env = (s.get("env") or "").lower()
        if env in ("remark", "example", "note", "footnote"):
            extra.setdefault(s.get("unit") or sid, []).append(sid)
    for unit, sids in extra.items():
        add_node("unit:" + unit, sids, (sents[sids[0]].get("section") or ""),
                 "note")

    edges = []

    def edge(frm, to, kind, evidence):
        if frm == to or frm not in nodes or to not in nodes:
            return
        edges.append({"from": frm, "to": to, "kind": kind,
                      "status": "candidate", "evidence": evidence})

    # ref: carried targets and prose REFn resolved through the props' ref map
    ref_target = {}
    for p in props:
        for c in p.get("carried") or []:
            ref = c.get("ref")
            target = "prop:" + (c.get("target") or "")
            if ref and target in nodes:
                ref_target[ref] = target
    for p in props:
        for c in p.get("carried") or []:
            target = "prop:" + (c.get("target") or "")
            if target in nodes:
                edge("prop:" + p["id"], target, "ref",
                     {"ref": c.get("ref"), "sids": c.get("sids")})
    for node, info in nodes.items():
        if info["origin"] not in ("prose", "abstract", "note"):
            continue
        text = " ".join(sents[s].get("text") or "" for s in info["sids"]
                        if s in sents)
        for m in PLACEHOLDER.finditer(text):
            ref = m.group(0)
            if ref in ref_target:
                edge(node, ref_target[ref], "ref",
                     {"ref": ref, "sid": next((s for s in info["sids"]
                                               if ref in (sents.get(s, {}).get(
                                                   "text") or "")), None)})

    # convention and context from the selection layer
    for p in props:
        for c in p.get("conventions") or []:
            target = sid_node.get(c.get("sid"))
            if target:
                edge("prop:" + p["id"], target, "convention",
                     {"sid": c.get("sid"), "why": c.get("why")})
        for c in (p.get("context") or []) + (p.get("context_candidates") or []):
            target = sid_node.get(c.get("sid"))
            if target:
                edge("prop:" + p["id"], target, "context",
                     {"sid": c.get("sid"), "why": c.get("why")})

    # restates
    for p in props:
        target = (p.get("flags") or {}).get("restated_by")
        if target:
            edge("prop:" + p["id"], "prop:" + target, "restates",
                 {"restated_by": target})

    # symbol: first node that mentions a single-symbol formula; later nodes point
    # back to it
    first = {}
    for node in order:
        for sid in nodes[node]["sids"]:
            for fid in (sents.get(sid) or {}).get("formulas") or []:
                f = fmap.get(fid)
                if not f:
                    continue
                exp = (f.get("expanded") or "").strip()
                if SYMBOL.match(exp) and exp not in first:
                    first[exp] = node
    for node in order:
        seen = set()
        for sid in nodes[node]["sids"]:
            for fid in (sents.get(sid) or {}).get("formulas") or []:
                f = fmap.get(fid)
                if not f:
                    continue
                exp = (f.get("expanded") or "").strip()
                if SYMBOL.match(exp) and first.get(exp) not in (None, node):
                    seen.add((exp, first[exp]))
        for exp, target in sorted(seen):
            edge(node, target, "symbol", {"symbol": exp})

    # anaphora / position: within a section, look back at up to two nodes
    by_section = collections.defaultdict(list)
    for node in order:
        by_section[nodes[node]["section"]].append(node)
    for section, seq in by_section.items():
        for i, node in enumerate(seq):
            if i:
                edge(node, seq[i - 1], "position", {"section": section})
            text = " ".join(sents[s].get("text") or ""
                            for s in nodes[node]["sids"] if s in sents)
            m = ANAPHORA.search(text)
            if m and i:
                for prev in seq[max(0, i - 2):i]:
                    edge(node, prev, "anaphora", {"phrase": m.group(1),
                                                  "section": section})

    seen = set()
    unique = []
    for e in edges:
        k = (e["from"], e["to"], e["kind"])
        if k in seen:
            continue
        seen.add(k)
        unique.append(e)

    out = a.out or os.path.join(run, "graph.jsonl")
    with open(out, "w", encoding="utf-8") as fh:
        for n in nodes.values():
            fh.write(json.dumps({"type": "node", **n}, ensure_ascii=False) + "\n")
        for e in unique:
            fh.write(json.dumps({"type": "edge", **e}, ensure_ascii=False) + "\n")
    counts = collections.Counter(e["kind"] for e in unique)
    print(json.dumps({"paper": paper, "nodes": len(nodes),
                      "edges": len(unique), "by_kind": dict(counts),
                      "out": out}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
