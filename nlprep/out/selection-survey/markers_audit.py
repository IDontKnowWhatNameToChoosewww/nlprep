#!/usr/bin/env python3
"""Audit the keyword table against the artifacts: when does a "certain" word fail?

For every marker match we know the unit, the env and (for leadin/continuation) the
neighbouring sentence.  That is enough to check the word's own preconditions:

  premise in a definition unit          -> may be a definition, not a premise
  conclusion whose next sentence is an item -> it is a leadin
  continuation as the first sentence    -> nothing to continue
  definition outside a definition unit  -> may be a convention or a premise
  leadin whose next sentence is not an item -> wrong shape
  convention/context outside prose      -> wrong unit

Counts of violations are a per-word error lower bound, measured without a model.
"""
import argparse
import json
import os
import re
from collections import OrderedDict

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MARKERS = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
LABEL_RE = re.compile(r"^\s*(?:\((?:\w{1,4})\)|[A-Za-z0-9]{1,4}\.)\s+")
KEEP = {"theorem": "assertion", "lemma": "assertion", "proposition": "assertion",
        "corollary": "assertion", "claim": "assertion", "sublemma": "assertion",
        "fact": "assertion", "observation": "assertion", "definition": "definition",
        "notation": "notation", "convention": "notation", "terminology": "notation",
        "assumption": "setup", "hypothesis": "setup", "setting": "setup",
        "setup": "setup", "conjecture": "open", "question": "open"}
ROLE_KINDS = ("premise", "conclusion", "continuation", "leadin", "definition")
CTX_KINDS = ("context", "convention")


def purpose(env):
    e = (env or "").strip().lower().rstrip("*")
    return KEEP.get(e)


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", default="papers300.txt")
    ap.add_argument("--scope", default="/tmp/sel300")
    ap.add_argument("--out", default="markers_audit_300.md")
    a = ap.parse_args(argv)
    markers = json.load(open(MARKERS, encoding="utf-8"))
    ids = open(os.path.join(HERE, a.list), encoding="utf-8").read().split()
    stats = OrderedDict((m["id"], {"matches": 0, "bad": 0, "why": {}}) for m in markers)
    examples = {}
    patterns = [(m, re.compile(m["regex"], re.I)) for m in markers]
    for pid in ids:
        path = os.path.join(a.scope, pid, "sentences.jsonl")
        if not os.path.exists(path):
            continue
        sents = [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]
        by_unit = {}
        for i, s in enumerate(sents):
            by_unit.setdefault(s["unit"], []).append(i)
        for i, s in enumerate(sents):
            text = (s.get("text") or "").strip()
            if not text:
                continue
            pu = purpose(s.get("env"))
            is_prose = s.get("env") == "prose"
            idx = by_unit[s["unit"]].index(i)
            nxt = by_unit[s["unit"]][idx + 1] if idx + 1 < len(by_unit[s["unit"]]) else None
            nxt_item = bool(nxt is not None and LABEL_RE.match(
                sents[nxt].get("text") or ""))
            first = idx == 0
            for m, rx in patterns:
                if m["kind"] in ROLE_KINDS and is_prose:
                    continue
                if m["kind"] in CTX_KINDS and not is_prose:
                    continue
                target = text if m["position"] == "whole" else text.lower()
                if not rx.search(target):
                    continue
                st = stats[m["id"]]
                st["matches"] += 1
                why = None
                if m["kind"] == "premise" and pu == "definition":
                    why = "premise in a definition unit"
                elif m["kind"] == "conclusion" and pu == "definition":
                    why = "conclusion in a definition unit"
                elif m["kind"] == "conclusion" and nxt_item:
                    why = "conclusion before items (leadin shape)"
                elif m["kind"] == "conclusion" and re.search(
                        r"\bthe following\b", text, re.I):
                    why = "conclusion then the following (leadin shape)"
                elif m["kind"] == "continuation" and first:
                    why = "continuation as first sentence"
                elif m["kind"] == "definition" and pu != "definition":
                    why = "definition word outside a definition unit"
                elif m["kind"] == "leadin" and not nxt_item:
                    why = "leadin without items next"
                elif m["kind"] in CTX_KINDS and not is_prose:
                    why = "context word outside prose"
                if why:
                    st["bad"] += 1
                    st["why"][why] = st["why"].get(why, 0) + 1
                    if m["id"] not in examples:
                        examples[m["id"]] = [(pid, s["sid"], text[:100], why)]
    rows = ["# 关键词表审计：certain 词在什么情况下不成立", "",
            "每条“违反”都是产物能直接判定的反例（定义单元里的 Let、后面跟条目的 Then 等），"
            "不是模型意见。", "", "| 词 | 类别 | certain | 匹配 | 违反 | 违反率 | 反例 |",
            "|:--|:--|:--|--:|--:|--:|:--|"]
    for m in markers:
        st = stats[m["id"]]
        rate = st["bad"] / st["matches"] if st["matches"] else 0
        ex = examples.get(m["id"], [])
        rows.append("| `%s` | %s | %s | %d | %d | %.1f%% | %s |" % (
            m["regex"], m["kind"], m.get("certainty", "certain"), st["matches"],
            st["bad"], 100.0 * rate,
            ("%s %s" % (ex[0][1], ex[0][3])) if ex else ""))
    open(os.path.join(HERE, a.out), "w", encoding="utf-8").write("\n".join(rows) + "\n")
    print("audit ->", a.out)
    for m in markers:
        st = stats[m["id"]]
        if st["bad"]:
            print("  %-28s %-12s matches=%-6d bad=%-5d %s" % (
                m["id"], m["kind"], st["matches"], st["bad"],
                ", ".join("%s=%d" % kv for kv in st["why"].items())))


if __name__ == "__main__":
    main()
