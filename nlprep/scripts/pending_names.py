#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Names the pipeline cannot settle, and the answers that settle them.

A command name that survives normalisation is settled by whoever can settle it:

* TeX knows it -- ``scripts/tex_oracle.py`` asks the installed TeX and writes
  ``data/tex_names.json``; ``normalize.py`` then keeps, unwraps or drops it.
* The paper defines it -- the macro table expands it.
* Nothing knows it.  Those are exported here as questions, each with the shape
  of the call and a few real contexts, and the answers go to
  ``data/name_answers.json``, which ``normalize.py`` reads.

    # what is still open, with examples
    python3 pending_names.py --export pending.json --step 14 --limit 200

    # fill in "action" (and "class" or "body") for the items you can, then
    python3 pending_names.py --merge pending.json

    # how much is closed by TeX, by answers, and how much is left
    python3 pending_names.py --report --step 14
"""

from __future__ import annotations

import argparse
import collections
import json
import multiprocessing as mp
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import latex2nl as L  # noqa: E402
import normalize as N  # noqa: E402

GTED = os.path.dirname(os.path.dirname(HERE))
ANSWERS_PATH = os.path.join(HERE, "..", "data", "name_answers.json")

CORPUS = None
STEP = 1
#: collect names as if no name table existed.  A name the table already settles
#: (``\cr`` is ignored, ``\hbox`` unwrapped) no longer appears in the output, so
#: collecting from the pipeline as it stands would drop it from the list and the
#: next rebuild would forget the decision.
EMPTY_TABLE = False


def _normaliser(paper: str = ""):
    if EMPTY_TABLE:
        return N.Normalizer(N.NameTable(tex_path="", answers_path=""),
                            paper=paper)
    return N.Normalizer(paper=paper)


def _rows(corpus: str, step: int):
    man = os.path.join(corpus, "manifest.tsv")
    with open(man, encoding="utf-8") as fh:
        next(fh)
        return [(p[0], p[5]) for p in (l.rstrip("\n").split("\t") for l in fh)
                if len(p) >= 6][::step]


def _in_math(text: str, pos: int) -> bool:
    """Cheap: an odd number of unescaped ``$`` before ``pos`` on its line."""
    line_start = text.rfind("\n", 0, pos) + 1
    window = text[line_start:pos]
    return len(re.findall(r"(?<!\\)\$", window)) % 2 == 1


def _shape(text: str, pos: int, end: int) -> str:
    """How the name is called: how many groups follow it, and where it sits."""
    i = end
    groups = 0
    while groups < 3:
        j = i
        while j < len(text) and text[j] in " \t\n":
            j += 1
        if j < len(text) and text[j] in "{[":
            k = L.find_group_end(text, j)
            if k is None:
                break
            groups += 1
            i = k
            continue
        break
    where = "math" if _in_math(text, pos) else "text"
    return "%d group(s) follow, in %s" % (groups, where)


def _excerpt(text: str, pos: int, width: int = 90) -> str:
    lo = max(0, pos - width)
    hi = min(len(text), pos + width)
    return " ".join(text[lo:hi].split())


def one(job):
    pid, root = job
    corpus = CORPUS
    tex = os.path.join(corpus, pid, root)
    try:
        src = N.read_source(tex)
        styles = N.local_styles(tex, src)
        n = _normaliser(pid)
        out = n.normalize(src, styles)
        outside = n.vocabulary(out)
        raw = n.vocabulary(out, count_allowed_names=False)
        if not outside:
            return pid, {}
        full = L.strip_comments(src)
        for st in styles:
            full += "\n" + open(st, encoding="utf-8", errors="replace").read()
        m = L.MacroTable()
        m.parse(full)
        N.augment_macros(m, full)
        m.parse(full)
        rec = {}
        allowed_hits = {k: raw.get(k, 0) for k in raw if k not in outside}
        for name, cnt in outside.items():
            if "@" in name:
                continue
            rec[name] = {
                "count": cnt,
                "papers": [pid],
                "settled": bool(n.names.known(name)),
                "shape": "",
                "examples": [],
            }
            if rec[name]["settled"]:
                continue
            if name in m.macros or name in m._cyclic_names():
                rec.pop(name)
                continue
            if re.search(r"\\(?:[gex]?def|let|(?:re)?newcommand|"
                         r"providecommand|Declare\w+)\*?\s*\{?\s*\\"
                         + re.escape(name) + r"(?![A-Za-z@])", full):
                rec.pop(name)
                continue
            hits = [(mm.start(), mm.end())
                    for mm in re.finditer(r"\\" + re.escape(name)
                                          + r"(?![A-Za-z@])", out)][:3]
            rec[name]["shape"] = _shape(out, *hits[0]) if hits else ""
            rec[name]["examples"] = [_excerpt(out, h[0]) for h in hits]
        for name, cnt in allowed_hits.items():
            rec[name] = {"count": cnt, "papers": [pid], "settled": True,
                         "shape": "", "examples": []}
        return pid, rec
    except Exception as exc:                       # noqa: BLE001
        return pid, {"__error__": {"count": 1, "examples": [repr(exc)],
                                   "shape": ""}}


def collect(step: int, corpus: str) -> dict:
    global CORPUS, STEP
    CORPUS, STEP = corpus, step
    rows = _rows(corpus, step)
    with mp.Pool(min(16, os.cpu_count() or 4), maxtasksperchild=40) as pool:
        recs = pool.map(one, rows, chunksize=4)
    agg: dict = {}
    for pid, rec in recs:
        for name, info in rec.items():
            slot = agg.setdefault(name, {"count": 0, "papers": [] ,
                                         "settled": False,
                                         "shapes": collections.Counter(),
                                         "examples": []})
            slot["count"] += info["count"]
            slot["papers"].extend(info.get("papers") or [pid])
            slot["settled"] = slot["settled"] or info.get("settled", False)
            if info.get("shape"):
                slot["shapes"][info["shape"]] += 1
            for ex in info["examples"]:
                if len(slot["examples"]) < 3 and ex not in slot["examples"]:
                    slot["examples"].append(ex)
    for name, slot in agg.items():
        slot["shapes"] = dict(slot["shapes"].most_common(3))
    return agg


def do_export(a) -> int:
    agg = collect(a.step, a.corpus)
    agg = {n: v for n, v in agg.items() if not v["settled"]}
    order = sorted(agg.items(), key=lambda kv: -kv[1]["count"])
    if a.limit:
        order = order[:a.limit]
    items = []
    for name, slot in order:
        slot["papers"] = sorted(set(slot["papers"]))
        item = {
            "name": name,
            "count": slot["count"],
            "papers": len(slot["papers"]),
            "shape": (list(slot["shapes"]) or [""])[0],
            "examples": slot["examples"],
            "action": None, "class": None, "body": None, "note": None,
        }
        if len(slot["papers"]) == 1:
            # the name appears in one paper only: answer it for that paper, so
            # another paper using the same name differently is not overridden
            item["paper"] = slot["papers"][0]
        items.append(item)
    doc = {
        "_about": "Command names that TeX does not define and the paper does "
                  "not define, so only a reader can say what they are.  Fill "
                  "in `action` (and `class` for allow/font, `body` for "
                  "expand), then merge with `pending_names.py --merge`.",
        "how_to_answer": {
            "allow": "it is a math symbol or an operator: keep it; give "
                     "`class` one of the allowed classes",
            "font": "it only styles its argument (a font switch like "
                    "\\mathbb): keep it; class `font`",
            "unwrap": "it takes one group holding the content: keep the "
                      "group, drop the name",
            "ignore": "it carries nothing of its own: drop the name",
            "expand": "it stands for something expressible in the vocabulary: "
                      "give `body` (no `@`, must not mention itself)",
            "unknown": "cannot be decided without the paper's own convention; "
                       "leave `action` null and say why in `note`",
        },
        "allowed_actions": list(N.NAME_ACTIONS) + ["unknown"],
        "allowed_classes": list(N.NAME_CLASSES),
        "items": items,
    }
    with open(a.export, "w", encoding="utf-8") as fh:
        json.dump(doc, fh, ensure_ascii=False, indent=1)
    print("open names=%d written to %s (showing %d)"
          % (len(agg), a.export, len(items)))
    for name, slot in order[:15]:
        print("  %-16s %5d uses in %3d papers  %s"
              % ("\\" + name, slot["count"], slot["papers"],
                 (list(slot["shapes"]) or [""])[0]))
    return 0


def do_merge(a) -> int:
    with open(a.merge, encoding="utf-8") as fh:
        doc = json.load(fh)
    tex = N.NameTable.__new__(N.NameTable)
    N.NameTable.__init__(tex, answers_path="")     # only TeX decisions
    current = {}
    papers: dict = {}
    try:
        with open(ANSWERS_PATH, encoding="utf-8") as fh:
            doc_old = json.load(fh)
            current = doc_old.get("names") or {}
            papers = doc_old.get("papers") or {}
    except (OSError, ValueError):
        pass
    added, changed, rejected = 0, 0, []
    for item in doc.get("items") or []:
        name = (item.get("name") or "").strip().lstrip("\\")
        action = item.get("action")
        if not name or action in (None, "unknown"):
            continue
        if name in tex.origin:
            rejected.append((name, "TeX already decides it (%s)"
                             % tex.origin[name]))
            continue
        if action not in N.NAME_ACTIONS:
            rejected.append((name, "action %r not allowed" % action))
            continue
        rec = {"action": action, "source": "answer"}
        if action in ("allow", "font"):
            cls = item.get("class") or ("font" if action == "font" else "")
            if cls not in N.NAME_CLASSES:
                rejected.append((name, "class %r not allowed" % cls))
                continue
            if (action == "font") != (cls == "font"):
                rejected.append((name, "action %r with class %r" % (action, cls)))
                continue
            rec["class"] = cls
        if action == "expand":
            body = (item.get("body") or "").strip()
            probe = N.NameTable(tex_path="", answers_path="")
            probe._add(name, {"action": "expand", "body": body}, "answer")
            if name not in probe.expand:
                rejected.append((name, "body missing, empty, or self-referential"))
                continue
            rec["body"] = body
        if item.get("note"):
            rec["note"] = item["note"]
        paper = (item.get("paper") or "").strip()
        if paper:
            bucket = papers.setdefault(paper, {})
            if bucket.get(name, {}).get("action") != action or \
                    bucket.get(name, {}).get("body") != rec.get("body") or \
                    bucket.get(name, {}).get("class") != rec.get("class"):
                changed += 1
            bucket[name] = rec
            continue
        if name in current:
            if current[name].get("action") != action or \
                    current[name].get("body") != rec.get("body") or \
                    current[name].get("class") != rec.get("class"):
                changed += 1
        else:
            added += 1
        current[name] = rec
    out = {
        "_about": "Answers for command names TeX does not define and the paper "
                  "does not define.  `names` applies to every paper; `papers` "
                  "holds what one paper says about its own notation, which "
                  "overrides a general answer but never a TeX decision.  "
                  "Written by `pending_names.py --merge`, read by "
                  "`normalize.py` through NameTable.",
        "names": {k: current[k] for k in sorted(current)},
        "papers": {p: {n: papers[p][n] for n in sorted(papers[p])}
                   for p in sorted(papers)},
    }
    with open(ANSWERS_PATH, "w", encoding="utf-8") as fh:
        json.dump(out, fh, ensure_ascii=False, indent=1)
    print("merged: added=%d changed=%d global=%d papers=%d"
          % (added, changed, len(current),
             sum(len(v) for v in papers.values())))
    for name, why in rejected[:20]:
        print("  rejected \\%s: %s" % (name, why))
    return 0


def do_report(a) -> int:
    agg = collect(a.step, a.corpus)
    names = N.NameTable()
    settled = {n: v for n, v in agg.items() if v["settled"]}
    by_origin = collections.Counter()
    for n in settled:
        by_origin[names.origin.get(n, "paper")] += 1
    print("commands outside the vocabulary: %d distinct, %d uses"
          % (len(agg), sum(v["count"] for v in agg.values())))
    print("commands outside the vocabulary, counting only what TeX or an "
          "answer did not settle:")
    print("  accounted for: %d names %s" % (len(settled), dict(by_origin)))
    print("     (%d of them by an allow/font entry, so they no longer appear "
          "in the count at all)" % sum(
              1 for n in settled if n in names.allowed))
    rest = sorted((v["count"], n) for n, v in agg.items() if not v["settled"])
    print("  still open:    %d names, %d uses" % (len(rest),
                                                  sum(c for c, _ in rest)))
    per_paper = sum(len(v) for v in (names.paper_names or {}).values())
    if per_paper:
        print("  of which answered for one paper: %d (in %d papers)"
              % (per_paper, len(names.paper_names or {})))
    for count, name in list(reversed(rest))[:12]:
        print("     %-16s %5d" % ("\\" + name, count))
    return 0


def main(argv=None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--corpus", default=os.path.join(GTED, "newarticle"))
    ap.add_argument("--step", type=int, default=14)
    ap.add_argument("--export", metavar="FILE")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--merge", metavar="FILE")
    ap.add_argument("--report", action="store_true")
    a = ap.parse_args(argv)
    if a.export:
        return do_export(a)
    if a.merge:
        return do_merge(a)
    if a.report:
        return do_report(a)
    ap.print_help()
    return 2


if __name__ == "__main__":
    sys.exit(main())
