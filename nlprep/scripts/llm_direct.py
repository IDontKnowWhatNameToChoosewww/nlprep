#!/usr/bin/env python3
"""LLM-direct single-paper pass: classify every sentence, then assemble.

    # 1) classify every sentence (no regex pre-filter)
    python3 llm_direct.py --papers LIST --classify --answer --out classes.jsonl

    # 2) assemble a definitions table and scoped assumption edges
    python3 llm_direct.py --run DIR --assemble --classes classes.jsonl \\
        --out-def definitions.jsonl --out-edge edges.jsonl

The classification answers: what in {definition, notation, assumption,
convention, claim, prose}; scope in {paper, section, from-here, local, none};
confidence in {high, low}.  Assumption/convention carry a scope and become
edges; definition/notation become the definitions table.  Nothing is dropped by
a regex candidate filter.
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import gzip
import json
import os
import re
import sys
import threading

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)
import pending_names as P  # noqa: E402

WHATS = ("definition", "notation", "assumption", "convention", "claim", "prose")
SCOPES = ("paper", "section", "from-here", "local", "none")
CONF = ("high", "low")
MATH_ONLY = re.compile(r"MATH\d+")
BATCH = 12
SYS = ("You read one sentence of a mathematics paper. Classify it and, for a "
       "standing assumption, give its scope.\n"
       "what:\n"
       "  definition = introduces a concept (\"X is called Y\", \"X is said to be\").\n"
       "  notation = introduces an object, symbol or abbreviation, INCLUDING a bare "
       "\"Let X be ...\" (\"Let G be a finite group\", \"Let Q be a subgroup\"), "
       "\"we write dz(G) for\", \"we denote by X\", \"X stands for\".\n"
       "  assumption = a standing hypothesis or condition, NOT a mere object "
       "introduction.  Only \"Throughout...\", \"In this paper/section, we assume...\", "
       "\"From now on...\", \"we assume/suppose that ...\", \"For the next lemma, "
       "assume ...\" count.  A bare \"Let X be ...\" is notation, not assumption.\n"
       "  convention = a choice or convention the paper adopts (\"we always have "
       "G=NH\", \"we identify X and Y\").\n"
       "  claim = a theorem/lemma/proposition/corollary statement.\n"
       "  prose = anything else.\n"
       "scope (only for assumption/convention, else none):\n"
       "  paper / section / from-here / local / none\n"
       "confidence: high or low.\n"
       "Answer JSON only: {\"answers\":[{\"id\":\"<id>\",\"what\":\"<what>\","
       "\"scope\":\"<scope>\",\"confidence\":\"<confidence>\"}]}")


def _open(path):
    return gzip.open(path, "rt", encoding="utf-8") if path.endswith(".gz") \
        else open(path, encoding="utf-8")


def load_jsonl(path, default):
    if not os.path.exists(path):
        return default
    out = []
    with _open(path) as fh:
        for line in fh:
            if line.strip():
                out.append(json.loads(line))
    return out


def load_json(path, default):
    if not os.path.exists(path):
        return default
    with _open(path) as fh:
        return json.load(fh)


def load_sents(paper, root):
    for ext in ("", ".gz"):
        path = os.path.join(root, paper, "sentences.jsonl" + ext)
        if os.path.exists(path):
            return load_jsonl(path, [])
    return []


def load_formulas(paper, root):
    for ext in ("", ".gz"):
        path = os.path.join(root, paper, "formulas.json" + ext)
        if os.path.exists(path):
            data = load_json(path, [])
            if isinstance(data, list):
                return {f.get("id"): f for f in data if isinstance(f, dict)}
            return data if isinstance(data, dict) else {}
    return {}


def expand(text, fmap):
    if not fmap:
        return text
    return MATH_ONLY.sub(lambda m: (fmap.get(m.group(0)) or {}).get("expanded")
                         or m.group(0), text)


def cut(text, n=240):
    text = " ".join((text or "").split())
    return text[:n] + ("…" if len(text) > n else "")


def prompt_for(items):
    lines = [SYS, "", "items:"]
    for it in items:
        lines.append(json.dumps({"id": it["id"], "text": it["text"]},
                                ensure_ascii=False))
    return "\n".join(lines)


def parse(text, items):
    got = P._json_from(text) or {}
    want = {it["id"] for it in items}
    out = {}
    for a in got.get("answers") or []:
        ident = str(a.get("id") or "").strip()
        what = str(a.get("what") or "").strip()
        scope = str(a.get("scope") or "none").strip()
        conf = str(a.get("confidence") or "high").strip()
        if ident in want and what in WHATS and scope in SCOPES and conf in CONF:
            out[ident] = {"what": what, "scope": scope, "confidence": conf}
    return out


def do_classify(a):
    papers = [l.strip() for l in open(a.papers, encoding="utf-8") if l.strip()]
    items = []
    for paper in papers:
        sents = load_sents(paper, a.sents_root)
        fmap = load_formulas(paper, a.formulas_root)
        for s in sents:
            text = expand(s.get("text") or "", fmap)
            items.append({"id": "%s::%s" % (paper, s["sid"]),
                          "paper": paper, "sid": s["sid"],
                          "section": s.get("section") or "", "text": cut(text)})
    print("%d sentences from %d papers" % (len(items), len(papers)), flush=True)
    if a.limit:
        items = items[:a.limit]
    if a.dry_run:
        print(prompt_for(items[:BATCH])[:1600])
        return 0
    cfg = P.backend_config(a.backend)
    if a.model:
        cfg["model"] = a.model
    print("backend %s model %s" % (cfg["backend"], cfg["model"]), flush=True)

    def ask(block):
        try:
            text = P.call_model(cfg, prompt_for(block), timeout=240, system=SYS)
        except Exception as exc:                       # noqa: BLE001
            return block, "error %r" % (exc,)
        return block, parse(text, block)

    tasks = [items[i:i + BATCH] for i in range(0, len(items), BATCH)]
    answers = {}
    lock = threading.Lock()

    def save():
        tmp = a.out + ".tmp"
        with open(tmp, "w", encoding="utf-8") as fh:
            for ident, val in sorted(answers.items()):
                src = next(it for it in items if it["id"] == ident)
                fh.write(json.dumps({"paper": src["paper"], "sid": src["sid"],
                                     "section": src["section"], **val},
                                    ensure_ascii=False) + "\n")
        os.replace(tmp, a.out)

    done = 0
    with cf.ThreadPoolExecutor(max_workers=a.workers) as pool:
        for fut in cf.as_completed([pool.submit(ask, b) for b in tasks]):
            block, out = fut.result()
            if isinstance(out, str):
                print("  batch failed:", out, flush=True)
                continue
            with lock:
                answers.update(out)
                done += 1
                if done % 10 == 0 or done == len(tasks):
                    save()
    with lock:
        save()
    from collections import Counter
    print("classified", len(answers), "->", a.out)
    print("what", dict(Counter(v["what"] for v in answers.values())))
    return 0


def do_assemble(a):
    classes = {}
    for line in open(a.classes, encoding="utf-8"):
        if line.strip():
            r = json.loads(line)
            classes[(r["paper"], r["sid"])] = r
    run = a.run
    paper = a.paper or os.path.basename(os.path.normpath(run))
    props = load_jsonl(os.path.join(run, "selection.jsonl"), [])
    all_sents = load_jsonl(os.path.join(run, "sentences.jsonl"), [])
    sid_pos = {s["sid"]: i for i, s in enumerate(all_sents)}
    sents = {s["sid"]: s for s in all_sents}

    # prop -> (section, first-sentence document position)
    prop_info = {}
    for p in props:
        node = "prop:" + p["id"]
        sids = [x.get("sid") for x in (p.get("sentences") or [])
                if x.get("sid") in sid_pos]
        pos = min(sid_pos[s] for s in sids) if sids else 10 ** 9
        prop_info[node] = (p.get("section") or "", pos)
    prop_order = sorted(prop_info, key=lambda n: prop_info[n][1])

    def top(sec):
        return (sec or "").split(" > ")[0].strip()

    definitions, edges = [], []

    # ref: a MATHn/REFn carrying a ref_target resolves mechanically to the target
    # theorem's node (no model call).  This is the one edge kind that is purely
    # structural.
    fmap = {}
    fp = os.path.join(run, "formulas.json")
    if os.path.exists(fp):
        for f in json.load(open(fp, encoding="utf-8")):
            if isinstance(f, dict) and f.get("id"):
                fmap[f["id"]] = f

    def norm_label(text):
        text = (text or "").strip().lower()
        text = re.sub(r"^(?:thm|lem|prop|cor|def|sec|eq|tab|fig|rem|ex)[:.\-]",
                      "", text)
        return text

    label_node = {}
    for p in props:
        node = "prop:" + p["id"]
        label_node.setdefault(norm_label(p["id"]), node)
        for x in (p.get("sentences") or []):
            for fid in (sents.get(x.get("sid")) or {}).get("formulas") or []:
                lab = (fmap.get(fid) or {}).get("label")
                if lab:
                    label_node.setdefault(norm_label(lab), node)
    for p in props:
        node = "prop:" + p["id"]
        for x in (p.get("sentences") or []):
            sid = x.get("sid")
            text = (sents.get(sid) or {}).get("text") or ""
            for m in re.finditer(r"(?:MATH|REF)\d+", text):
                f = fmap.get(m.group(0))
                if not f:
                    continue
                target = f.get("ref_target")
                if not target:
                    continue
                dst = label_node.get(norm_label(target))
                if dst and dst != node:
                    edges.append({"from": node, "to": dst, "kind": "ref",
                                  "ref": m.group(0), "label": target})

    # section setup: a "Let/We let/We set" sentence before the section's first
    # proposition fixes objects the whole section uses, so it is a section-scope
    # convention (the human's model), even when the classifier calls it notation.
    prop_sids = set()
    for p in props:
        for x in (p.get("sentences") or []):
            if x.get("sid"):
                prop_sids.add(x["sid"])
    seen_setup = set()
    for sid, sp in sorted(sid_pos.items()):
        if sid in seen_setup:
            continue
        srec = sents.get(sid) or {}
        text = srec.get("text") or ""
        is_setup = bool(re.match(
            r"\s*(?:Let|We let|We set|Set|We fix|Fix)\b", text))
        if not is_setup:
            # section-level case splits / existence claims: "If ... REFn" and
            # "In addition, there is ..." also fix objects for the section
            is_setup = bool(re.match(r"\s*If\b", text)
                             and re.search(r"REF\d+", text))
            is_setup = is_setup or bool(re.match(
                r"\s*(?:In addition|Furthermore|Moreover),? there (?:is|are)\b",
                text))
        if not is_setup:
            continue
        if sid in prop_sids:
            continue
        st = top(srec.get("section"))
        seen_setup.add(sid)
        for node in prop_order:
            sec, pos = prop_info[node]
            if top(sec) == st:
                edges.append({"from": node, "to": "sent:" + sid,
                              "kind": "convention", "scope": "section",
                              "confidence": "high"})
            if pos > sp and top(sec) == st:
                # a running "Let" setup holds from here onward, but only within
                # the same top-level section
                edges.append({"from": node, "to": "sent:" + sid,
                              "kind": "convention", "scope": "from-here",
                              "confidence": "high"})

    for (p, sid), r in sorted(classes.items()):
        if p != paper:
            continue
        what, scope = r["what"], r["scope"]
        text = (sents.get(sid) or {}).get("text") or ""
        if what in ("definition", "notation"):
            definitions.append({"paper": paper, "type": what, "sid": sid,
                                "text": text,
                                "confidence": r["confidence"]})
            continue
        if what not in ("assumption", "convention") or scope == "none":
            continue
        src_pos = sid_pos.get(sid, 10 ** 9)

        def top(sec):
            return (sec or "").split(" > ")[0].strip()

        src_top = top(r.get("section"))
        for node in prop_order:
            sec, pos = prop_info[node]
            if scope == "section" and top(sec) != src_top:
                continue
            if scope == "from-here" and (pos <= src_pos
                                         or top(sec) != src_top):
                continue
            if scope == "local":
                if pos <= src_pos:
                    continue
                edges.append({"from": node, "to": "sent:" + sid,
                              "kind": what, "scope": scope,
                              "confidence": r["confidence"]})
                break
            edges.append({"from": node, "to": "sent:" + sid,
                          "kind": what, "scope": scope,
                          "confidence": r["confidence"]})
    with open(a.out_def, "w", encoding="utf-8") as fh:
        for d in definitions:
            fh.write(json.dumps(d, ensure_ascii=False) + "\n")
    seen = set()
    uniq = []
    for e in edges:
        k = (e["from"], e["to"], e["kind"])
        if k in seen:
            continue
        seen.add(k)
        uniq.append(e)
    with open(a.out_edge, "w", encoding="utf-8") as fh:
        for e in uniq:
            fh.write(json.dumps(e, ensure_ascii=False) + "\n")
    print("definitions", len(definitions), "->", a.out_def)
    print("edges", len(uniq), "->", a.out_edge)
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--papers", help="file, one paper id per line (classify)")
    ap.add_argument("--run", help="run dir (assemble)")
    ap.add_argument("--paper", default=None)
    ap.add_argument("--classify", action="store_true")
    ap.add_argument("--assemble", action="store_true")
    ap.add_argument("--classes", default="classes.jsonl")
    ap.add_argument("--out-def", default="definitions.jsonl")
    ap.add_argument("--out-edge", default="edges.jsonl")
    ap.add_argument("--sents-root", default=os.path.expanduser("~/symruns"))
    ap.add_argument("--formulas-root", default=os.path.expanduser("~/symruns"))
    ap.add_argument("--answer", action="store_true")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--backend", default=None)
    ap.add_argument("--model", default=None)
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--out", default="classes.jsonl")
    a = ap.parse_args(argv)
    if a.classify:
        if not a.answer and not a.dry_run:
            return 0
        return do_classify(a)
    if a.assemble:
        return do_assemble(a)
    ap.print_help()
    return 0


if __name__ == "__main__":
    sys.exit(main())
