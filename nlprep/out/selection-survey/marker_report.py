#!/usr/bin/env python3
"""Measure the keyword table on the hundred-paper runs.

For every marker in data/selection_markers.json: how often the opening word (or
phrase anywhere) occurs in the sample, and two real sentences.  This is the
keyword standard set in use: each row says what the word marks, and the counts
say how often it really appears.
"""
import json
import os
import re
import sys
from collections import OrderedDict

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MARKERS = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
RUNS = sys.argv[1] if len(sys.argv) > 1 else "/tmp/sel100"
PAPERS = os.path.join(HERE, "papers.txt")
OUT = os.path.join(HERE, "markers_report.md")


def main():
    markers = json.load(open(MARKERS, encoding="utf-8"))
    ids = open(PAPERS, encoding="utf-8").read().split()
    counts = OrderedDict((m["id"], [0, []]) for m in markers)
    for pid in ids:
        path = os.path.join(RUNS, pid, "sentences.jsonl")
        if not os.path.exists(path):
            continue
        for line in open(path, encoding="utf-8"):
            if not line.strip():
                continue
            s = json.loads(line)
            text = (s.get("text") or "").strip()
            low = text.lower()
            for m in markers:
                if m["kind"] in ("conclusion", "continuation", "premise",
                                 "leadin", "convention") and s.get("env") == "prose":
                    # role markers are only meaningful inside statements
                    continue
                rx = re.compile(m["regex"], re.I)
                if rx.search(low if m["position"] != "whole" else text):
                    counts[m["id"]][0] += 1
                    if len(counts[m["id"]][1]) < 2:
                        counts[m["id"]][1].append(text[:120])
    rows = ["# 保留关键词表：在 100 篇里的出现次数", "",
            "表在 `nlprep/data/selection_markers.json`；计数是 100 篇样本里的句子数。", "",
            "| 关键词 | 类别 | 位置 | 含义 | 出现 | 例句 |",
            "|:--|:--|:--|:--|--:|:--|"]
    by_kind = OrderedDict()
    for m in markers:
        n, ex = counts[m["id"]]
        by_kind[m["kind"]] = by_kind.get(m["kind"], 0) + n
        exs = " / ".join(x.replace("|", "\\|") for x in ex)
        rows.append("| `%s` | %s | %s | %s | %d | %s |"
                    % (m["regex"], m["kind"], m["position"], m["meaning"], n,
                       exs))
    rows += ["", "## 按类别", "", "| 类别 | 出现次数 |", "|:--|--:|"]
    for k, v in by_kind.items():
        rows.append("| %s | %d |" % (k, v))
    open(OUT, "w", encoding="utf-8").write("\n".join(rows) + "\n")
    print("markers: %d | %s" % (len(markers), OUT))
    for k, v in by_kind.items():
        print("  %-12s %d" % (k, v))


if __name__ == "__main__":
    main()
