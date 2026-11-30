#!/usr/bin/env python3
"""One item per human-labelled prose paragraph: title, two sentences before and after."""
import csv
import json
import os
import re

SURVEY = "/home/roger/gted/nlprep/out/prose-survey"
OUT = "/tmp/ppc"
items = json.load(open(os.path.join(SURVEY, "prose_items.json"),
                       encoding="utf-8"))["items"]
human = {}
with open(os.path.join(SURVEY, "prose_human_sample100.csv"),
          encoding="utf-8") as fh:
    for r in csv.DictReader(fh):
        if r["kind"].strip():
            human[r["id"]] = r["kind"].strip()
SPLIT = re.compile(r"(?<=[.!?])\s+(?=[A-Z(])")
by_paper = {}
for it in items:
    by_paper.setdefault(it["paper"], []).append(it)
os.makedirs(OUT, exist_ok=True)
rows = []
for paper, group in by_paper.items():
    order = {it["id"]: i for i, it in enumerate(group)}

    def sents(it):
        return [p.strip() for p in SPLIT.split(it["text"]) if p.strip()]

    for it in group:
        if it["id"] not in human:
            continue
        i = order[it["id"]]
        prev = sents(group[i - 1])[-2:] if i > 0 else []
        nxt = sents(group[i + 1])[:2] if i + 1 < len(group) else []
        rows.append({"id": it["id"], "paper": paper,
                     "title": it.get("section") or "",
                     "previous": prev, "text": it["text"], "next": nxt})
with open(os.path.join(OUT, "paragraphs.json"), "w", encoding="utf-8") as fh:
    json.dump({"items": rows}, fh, ensure_ascii=False, indent=1)
print("paragraphs", len(rows))
