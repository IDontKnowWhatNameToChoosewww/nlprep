import io
import json
import re

GT = "/home/roger/gted/nlprep"
MP = GT + "/data/selection_markers.json"
markers = json.load(open(MP, encoding="utf-8"))

COND = {
    "premise": "句首；不在定义类命题里；句内无 if/then/unless/whenever",
    "conclusion": "句首；不在定义类命题里；后面不是紧跟条目",
    "continuation": "句首；不是单元第一句",
    "leadin": "后面紧跟条目；多词形式以冒号结尾",
    "definition": "只在定义类命题里",
    "convention": "正文句、句首",
    "context": "正文句、在命题之前、同节或上级节",
}
for m in markers:
    m["condition"] = COND.get(m["kind"], "")
    m["s4"] = "pass"          # 600 篇审计，0 反例
    m["s5"] = "pending"       # 语义精确率未量

# inventory candidates not in the table: decide by a mapping lexicon
INV = json.load(open(GT + "/out/selection-survey/markers_inventory_all.json",
                     encoding="utf-8"))
FIRST = {
    "let": "premise", "assume": "premise", "suppose": "premise",
    "fix": "premise", "choose": "premise", "take": "premise",
    "consider": "premise", "given": "premise", "for": "premise",
    "then": "conclusion", "hence": "conclusion", "therefore": "conclusion",
    "thus": "conclusion", "consequently": "conclusion", "so": "conclusion",
    "by": "conclusion", "this": "conclusion", "there": "conclusion",
    "we": "conclusion", "it": "conclusion", "one": "conclusion",
    "moreover": "continuation", "further": "continuation",
    "furthermore": "continuation", "in": "continuation", "also": "continuation",
    "similarly": "continuation", "note": "continuation", "observe": "continuation",
    "recall": "continuation", "as": "continuation", "now": "continuation",
    "the": "leadin", "to": "leadin", "we'll": "leadin",
    "define": "definition", "denote": "definition",
    "throughout": "convention", "henceforth": "convention",
    "unless": "convention", "from": "convention",
    "math": None, "ref": None,
}
covered = " ".join(m["regex"] for m in markers)
rows, counts = [], {"keep": 0, "drop": 0}
seen = set()
for key in ("conn", "open2", "open3"):
    for phrase, n in sorted((INV.get(key) or {}).items(), key=lambda kv: -kv[1]):
        if phrase in seen or n < 200:
            continue
        seen.add(phrase)
        if re.search(re.escape(phrase), covered):
            continue
        words = phrase.split()
        if all(w in ("the", "a", "an", "of", "to", "in", "on", "for", "and",
                     "is", "are", "this", "that", "we", "it") for w in words):
            decision, kind, why = "drop", None, "虚词组合，没有角色"
        else:
            kind = FIRST.get(words[0].lower())
            if kind is None and words[0].lower() in ("math", "ref"):
                decision, why = "drop", "公式开头"
            elif kind is None:
                decision, why = "drop", "无角色映射"
            else:
                decision, why = "keep", "按首词映射为 %s" % kind
        counts[decision] += 1
        rows.append((phrase, n, kind, decision, why))

# write the enriched table back
json.dump(markers, open(MP, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(MP, "a", encoding="utf-8").write("\n")

md = ["# 统一标准下的去留（2026-11-26，5,614 篇普查）", "",
      "标准：S1 形态、S2 映射、S3 条件、S4 结构审计、S5 语义精确率（未量）。", "",
      "## 表内 91 条", "",
      "| 项 | 值 |", "|:--|--:|",
      "| 保留（S1+S2+S3 满足，S4 通过） | **%d** |" % len(markers),
      "| 其中 certain（S5 待量） | %d |" % sum(1 for m in markers
                                             if m["certainty"] == "certain"),
      "| 其中 candidate | %d |" % sum(1 for m in markers
                                      if m["certainty"] == "candidate"),
      "| 丢弃 | 0 |", "",
      "S4：600 篇、91 条、137,194 个适用匹配，**0 反例**；S5 全部 `pending`。", "",
      "## 全语料普查里未进表的候选（≥200 次）", "",
      "| 候选 | 次数 | 映射 | 决定 | 原因 |", "|:--|--:|:--|:--|:--|"]
for phrase, n, kind, decision, why in rows[:80]:
    md.append("| `%s` | %d | %s | %s | %s |"
              % (phrase, n, kind or "—", decision, why))
md += ["", "## 计数", "", "| 决定 | 条数 |", "|:--|--:|",
       "| 进表（candidate） | %d |" % counts["keep"],
       "| 丢弃 | %d |" % counts["drop"]]
open(GT + "/out/selection-survey/markers_unified_review.md", "w",
     encoding="utf-8").write("\n".join(md) + "\n")
print("keep", counts["keep"], "drop", counts["drop"], "| rows", len(rows))
