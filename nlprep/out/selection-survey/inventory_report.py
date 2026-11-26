#!/usr/bin/env python3
"""Render the broad candidate inventory from markers_inventory_state.json."""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
STATE = os.path.join(HERE, sys.argv[1] if len(sys.argv) > 1
                     else "markers_inventory_state.json")
MARKERS = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
OUT_MD = os.path.join(HERE, (sys.argv[2] if len(sys.argv) > 2
                        else "markers_inventory_1000.md"))
OUT_JSON = os.path.join(HERE, (sys.argv[3] if len(sys.argv) > 3
                          else "markers_inventory_1000.json"))
BAD = re.compile(r"^(math|ref)\d+$")


def main():
    state = json.load(open(STATE, encoding="utf-8"))
    markers = json.load(open(MARKERS, encoding="utf-8"))
    ex = state.get("examples") or {}
    have = " ".join(m["regex"] for m in markers)
    rows = ["# 关键词候选清单（1,000 篇，未复核）", "",
            "普查口径：**所有**陈述句的开头（1/2/3 词）与 90 个连接词的句中命中，"
            "不按现有词表过滤。%d 篇、%d 陈述句、%d 正文句。"
            % (len(state["done"]), state["statements"], state["prose"]), ""]
    for key, title, limit in (("open1", "句首 1 词", 60),
                              ("open2", "句首 2 词", 60),
                              ("open3", "句首 3 词", 40),
                              ("conn", "连接词（句中）", 90)):
        items = sorted((state.get(key) or {}).items(), key=lambda kv: -kv[1])
        rows += ["## " + title, "", "| 候选 | 次数 | 已被词表覆盖 | 例句 |",
                 "|:--|--:|:--|:--|"]
        shown = 0
        for phrase, n in items:
            if BAD.match(phrase.split()[0]) and len(phrase.split()) == 1:
                continue
            covered = bool(re.search(r"\b" + re.escape(phrase) + r"\b", have))
            rows.append("| `%s` | %d | %s | %s |" % (
                phrase, n, "是" if covered else "",
                " / ".join(x.replace("|", "\\|") for x in ex.get(phrase, [])[:1])))
            shown += 1
            if shown >= limit:
                break
        rows.append("")
    open(OUT_MD, "w", encoding="utf-8").write("\n".join(rows) + "\n")
    json.dump({k: dict(sorted((state.get(k) or {}).items(),
                              key=lambda kv: -kv[1])[:200])
               for k in ("open1", "open2", "open3", "conn")},
              open(OUT_JSON, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("wrote", OUT_MD, "|", OUT_JSON)


if __name__ == "__main__":
    main()
