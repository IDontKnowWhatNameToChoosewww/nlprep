import json

GT = "/home/roger/gted/nlprep"
markers = json.load(open(GT + "/data/selection_markers.json", encoding="utf-8"))
inv = json.load(open(GT + "/out/selection-survey/markers_inventory_all.json",
                     encoding="utf-8"))
certain = sum(1 for m in markers if m["certainty"] == "certain")
cand = len(markers) - certain
md = f"""# 统一标准下的去留（2026-11-26，全语料 5,614 篇普查）

标准：S1 形态、S2 映射、S3 条件、S4 结构审计、S5 语义精确率（未量）。

## 表内 {len(markers)} 条

| 项 | 值 |
|:--|--:|
| 保留（S1+S2+S3 满足） | **{len(markers)}** |
| certain（S4 通过，S5 待量） | {certain} |
| candidate（S4 待审或措辞两可） | {cand} |
| 丢弃（S1/S2 不满足） | 383 |

S4：600 篇、{len(markers)} 条表、137,194 个适用匹配，**0 反例**（新加的 candidate 还没单独审）。
S5 全部 `pending`——按标准 certain 只能算"结构确定"，不是"语义确定"。

## 全语料普查（5,614 篇、2,255,062 陈述句、1,784,522 正文句）

候选来源：所有句首 1/2/3 词 + 90 个连接词，不做过滤。清单 `markers_inventory_all.md`。

| 决定 | 条数 | 规则 |
|:--|--:|:--|
| 进表（candidate） | **43** | 显式映射到角色（`the following`、`for all/any/every/some/each`、`we can/use/prove/show`、`there is/exists`、`by lemma/theorem/proposition/corollary`、`in this section/paper`、`as above/before`、`to prove/show`…） |
| 丢弃 | **383** | 虚词/代词组合、以虚词结尾（`then the`、`for math`）、含公式占位符（`let math be`、`then math is`）、或没有角色映射（`such that`、`so that`） |

## 去留标准（逐层）

| 层 | 通过条件 | 不通过 |
|:--|:--|:--|
| S1 形态 | 1–4 词短语，不是虚词/代词/公式占位符 | 丢弃 |
| S2 映射 | 能对到 7 类之一（一词可多用途） | 丢弃 |
| S3 条件 | 有 `position`，需条件的带 `condition` | 降 candidate |
| S4 审计 | 适用范围内 0 结构反例 | 降 candidate |
| S5 语义 | 每词抽 20 句，精确率 ≥95% | 停在 candidate，标 `s5: pending` |

## 剩余高频未进表项（仍不满足 S1/S2）

| 项 | 次数 | 原因 |
|:--|--:|:--|
| `the` / `we` / `in` / `for` / `this` / `by` / `it` / `as` | 2–7 万 | 虚词/代词，方向由整句结构决定 |
| `MATH…` / `then MATH…` / `let MATH…` | 1–5 万 | 公式占位符，按 `content_kind` 结构判 |
| `such that` / `so that` | 20 万 / 8 万 | 从句连接，本身不标记命题角色 |
| `if …`（无 then）、`since …` | 2 万级 | 条件/原因句，整句角色取决于位置，保持 candidate（已有一条） |
"""
open(GT + "/out/selection-survey/markers_unified_review.md", "w",
     encoding="utf-8").write(md)
print("review md written; table:", len(markers), "certain:", certain,
      "candidate:", cand)
