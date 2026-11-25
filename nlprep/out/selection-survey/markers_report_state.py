#!/usr/bin/env python3
"""Render markers_report_all.md from the cumulative state of markers_stream.py."""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MARKERS = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
STATE = os.path.join(HERE, "markers_all_state.json")
OUT = os.path.join(HERE, "markers_report_all.md")


def main():
    state = json.load(open(STATE, encoding="utf-8"))
    markers = json.load(open(MARKERS, encoding="utf-8"))
    counts = state["counts"]
    ex = state.get("examples") or {}
    st, cov = state["statements"], state["covered"]
    pr, pcov = state["prose"], state["prose_covered"]
    rows = ["# 关键词表：全语料 %d 篇" % len(state["done"]), "",
            "表：`nlprep/data/selection_markers.json`（%d 条，%d certain）。"
            % (len(markers), sum(1 for m in markers
                                 if m.get("certainty") == "certain")), "",
            "| 面 | 覆盖 | 总句 | 覆盖率 |", "|:--|--:|--:|--:|",
            "| 陈述句 | %d | %d | %.1f%% |" % (cov, st, 100.0 * cov / max(1, st)),
            "| 正文 | %d | %d | %.1f%% |" % (pcov, pr, 100.0 * pcov / max(1, pr)),
            ""]
    rows += ["## 词表（出现次数）", "", "| 关键词 | 类别 | certainty | 出现 | 例句 |",
             "|:--|:--|:--|--:|:--|"]
    for m in markers:
        rows.append("| `%s` | %s | %s | %d | %s |" % (
            m["regex"], m["kind"], m.get("certainty", "certain"),
            counts.get(m["id"], 0),
            " / ".join(x.replace("|", "\\|") for x in ex.get(m["id"], []))))
    rows += ["", "## 陈述句未覆盖的两/三词开头", "", "| 开头 | 次数 |",
             "|:--|--:|"]
    for w, n in sorted((state.get("phrases") or {}).items(),
                       key=lambda kv: -kv[1])[:40]:
        rows.append("| `%s` | %d |" % (w, n))
    rows += ["", "## 正文未覆盖的开头", "", "| 开头 | 次数 |", "|:--|--:|"]
    for w, n in sorted((state.get("ctx_openings") or {}).items(),
                       key=lambda kv: -kv[1])[:25]:
        rows.append("| `%s` | %d |" % (w, n))
    open(OUT, "w", encoding="utf-8").write("\n".join(rows) + "\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
