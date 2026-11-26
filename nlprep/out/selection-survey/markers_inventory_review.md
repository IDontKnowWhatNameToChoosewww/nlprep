# 候选清单 → 统一复核（1,000 篇普查）

普查：`markers_inventory_1000.md`（所有句首 1/2/3 词 + 90 个连接词，不做过滤）。
复核：按“单读法 / 两可”两组处理，**一个都不删**，只标状态。

| 决定 | 条数 | 说明 |
|:--|--:|:--|
| 加到表，`certain` | 15 | 句首、无第二种读法：`we assume/suppose/fix`、`assume/suppose that`、`for all`、`without loss`、`let us`、`we obtain/get/deduce`、`as a result`、`this proves/implies`、`one obtains`、`also`、`similarly`、`in this section`、`in the sequel`、`for the rest` |
| 加到表，`candidate` | 11 | 有覆盖但两可：`notice/remark that`、`we now/will`、`to prove`、`we define`、`define`、`as usual`、`by the`、`by (ref|math)N` |
| 观测到但不加 | 其余 | 见下表 |

## 没加的高频候选与原因

| 候选 | 1,000 篇次数 | 不加的原因 |
|:--|--:|:--|
| `the` | 71,409 | 名词主语，没有固定角色；要看整句结构 |
| `we` | 67,560 | `we` + 动词分布太散（prove/assume/will/show…），已按具体动词拆条 |
| `in` | 39,738 | 介词短语，方向由后词决定（`in particular` 已单列） |
| `for` | 32,692 | `for any/all/each` 已单列；其余是范围公式 |
| `this` | 24,603 | 指代，需前文；`this proves/shows` 已单列 |
| `by` | 24,195 | `by the`/`by lemma` 已单列；其余是方法状语 |
| `if` | 21,935 | 条件句整体是断言还是前提，取决于位置与 `then`，已作为 candidate 单列 |
| `since` | 18,779 | 原因从句 + 结论，整句是结论但证明里可能是步骤，已 candidate |
| `it` | 16,590 | 指代；`it follows`/`it is clear` 已单列 |
| `note` | 10,769 | `note that` 已单列 |
| `as` | 10,051 | `as above/before/usual/result` 已单列 |
| `a` | 10,036 | 冠词，无数值 |
| `to` | 8,830 | `to prove`/`to show` 已单列 |
| `now` | 8,291 | 时间副词；`we now` 已 candidate |
| `math…` | 21,034 | 公式开头，按结构判（formula_only），不是词 |

## 表的变化

| | 之前 | 之后 |
|:--|--:|--:|
| 总条数 | 65 | **91** |
| certain | 49 | **66** |
| candidate | 16 | **25** |

## 覆盖（同一批 1,000 篇、同一口径）

| 表 | 陈述句覆盖 | 覆盖率 |
|:--|--:|--:|
| 普查前的表（65 条） | 193,179 / 396,713 | **48.7%** |
| 普查后的表（91 条，含 candidate） | 200,454 / 396,713 | **50.5%** |
| 普查后的表，只算 certain（66 条） | 138,200 / 396,713 | **34.8%** |

26 条新增（15 certain + 11 candidate）在同一批样本上只多覆盖 **1.8 个百分点**：
剩下的句子大量以 `the/we/in/for/this` 开头，或公式开头（`MATH… is …`），
不是"关键词 → 角色"能覆盖的，要靠整句结构或模型。

## 结论

- 普查（不筛）+ 复核（统一判）产出 **91 条**：66 certain、25 candidate；
- 关键词法在这批样本上的上限约 **50%**（全表），certain 部分约 **35%**；
- 要继续提高，方向不是再加词，而是 ① 给词加 `condition`（非首句、仅定义类、后面跟条目）让 certain 更宽，② 对剩余句子用结构/模型判。

