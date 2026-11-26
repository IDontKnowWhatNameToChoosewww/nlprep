#!/usr/bin/env python3
"""Render the S5 report from the current table (after demotions)."""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
M = json.load(open(os.path.join(GTED, "nlprep", "data",
                                "selection_markers.json"), encoding="utf-8"))
rows = [m for m in M if m.get("s5") not in (None, "pending")]
rows.sort(key=lambda m: (float(m["s5"]) if isinstance(m["s5"], (int, float))
                         else 1.0, m["id"]))
md = ["# S5：每个词的语义精确率（模型判角色）", "",
      "样本来自 600 篇（`papers600.txt`），每词最多 20 句；模型按 7 类判，"
      "与词表标注一致的算对，`abstain` 不计。≥95% 且 n≥10 才算 S5 通过。", "",
      "| 词 | 类别 | certainty | s5 | 决定 |", "|:--|:--|:--|--:|:--|"]
for m in rows:
    s5 = m["s5"]
    if isinstance(s5, (int, float)):
        verdict = "pass" if s5 >= 0.95 else "demote"
        s5s = "%.0f%%" % (100 * s5)
    else:
        verdict = "insufficient"
        s5s = str(s5)
    md.append("| `%s` | %s | %s | %s | %s |"
              % (m["id"], m["kind"], m["certainty"], s5s, verdict))
certain = sum(1 for m in M if m["certainty"] == "certain")
cand = len(M) - certain
md += ["", "## 汇总", "", "| 项 | 数 |", "|:--|--:|",
       "| 表内条目 | %d |" % len(M),
       "| certain（S4 通过 + S5 ≥95%%） | %d |" % certain,
       "| candidate | %d |" % cand,
       "| S5 通过 | %d |" % sum(1 for m in rows
                               if isinstance(m["s5"], (int, float))
                               and m["s5"] >= 0.95),
       "| S5 低于阈值而降级 | %d |" % sum(1 for m in rows
                                        if (m.get("audit") or "").startswith("S5")),
       "| 样本不足 | %d |" % sum(1 for m in rows
                               if not isinstance(m["s5"], (int, float)))]
open(os.path.join(HERE, "s5_report.md"), "w", encoding="utf-8").write(
    "\n".join(md) + "\n")
print("certin", certain, "candidate", cand,
      "| s5 rows", len(rows))
