#!/usr/bin/env python3
"""Generate the fixed-seed forty-paragraph human sheet (markdown + csv).

The markdown is for reading, the csv is for filling: kind and keep are empty.
Run this after prose_items.json exists; the seed never changes, so the sample is
reproducible.
"""
import csv
import json
import os
import random

HERE = os.path.dirname(os.path.abspath(__file__))
ITEMS = os.path.join(HERE, "prose_items.json")
MD = os.path.join(HERE, "prose_human_sample.md")
CSV = os.path.join(HERE, "prose_human_sample.csv")
SEED = 20261127


def main():
    items = json.load(open(ITEMS, encoding="utf-8"))["items"]
    rng = random.Random(SEED)
    picked = rng.sample(items, min(40, len(items)))
    with open(CSV, "w", encoding="utf-8", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["id", "paper", "unit", "section", "text", "kind", "keep"])
        for it in picked:
            w.writerow([it["id"], it["paper"], it["unit"], it["section"],
                        it["text"], "", ""])
    lines = ["# 正文调研人工样本（40 段，固定种子 %d）" % SEED, "",
             "**怎么填**：只填 `kind` 和 `keep` 两列，不看模型答案，也不看机械特征。",
             "",
             "- `kind` ∈ `definition` / `assertion` / `setup` / `argument` / "
             "`navigation` / `other`",
             "- `keep` ∈ `yes` / `no` / `abstain`",
             "",
             "填完后运行：`python3 out/prose-survey/prose_agreement.py`，"
             "它会算人与模型的一致率。", "",
             "可编辑文件：`prose_human_sample.csv`（下表同内容，方便阅读）。", "",
             "| # | paper | section | text | kind | keep |",
             "|--:|:--|:--|:--|:--|:--|"]
    for i, it in enumerate(picked, 1):
        text = it["text"].replace("|", "\\|")[:260]
        lines.append("| %d | %s | %s | %s |  |  |"
                     % (i, it["paper"], (it["section"] or "")[:40], text))
    open(MD, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print("wrote", MD, "and", CSV, "| rows", len(picked))


if __name__ == "__main__":
    main()
