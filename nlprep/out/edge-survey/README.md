# 候选边覆盖：100 篇基线，含已知十类（2026-12-03）

按 `EDGE-SURVEY.md`，先在 100 篇上量两次：只有七种边（基线），以及加上已知十类之后。

## 怎么跑

| 步 | 做法 | 耗时 |
|:--|:--|--:|
| 解压 100 篇（只留 `sentences.jsonl` + `formulas.json`） | `/home/roger/graph100` | 数秒 |
| 选句 | 每篇 `scripts/selection.py --run DIR` | 100 篇 15 s |
| 建图 | 每篇 `scripts/doc_graph.py --run DIR --out DIR/graph.jsonl` | 100 篇 7 s |

## 两次对比

| 项 | 只有七种 | 加已知十类 |
|:--|--:|--:|
| 节点 | 20,814 | 24,584 |
| 候选边 | 38,438 | **76,557** |
| 每条命题平均边数 | 7.92 | **15.78** |
| 没有任何边的命题 | 807（16.6%） | **525（10.8%）** |
| 只有兜底边（`position`/`symbol`）的命题 | 3,612（74.5%） | **1,013（20.9%）** |
| 有 `ref` 边的命题 | 343（7.1%） | 343（7.1%） |

## 加十类之后的种类分布

| 边 | 数量 |
|:--|--:|
| `symbol` | 24,503 |
| `position` | 21,211 |
| `symbol-near`（同符号最近一次） | 18,857 |
| `proof-notation`（证明里引入的记号） | 5,202 |
| `anaphora`（扩充跨节点短语后） | **5,700** |
| `title`（环境标题里的假设） | 607 |
| `ref` | 396 |
| `handnum`（手写编号） | 64 |
| `assume-label`（`(H1)` 等） | 15 |
| `in-section`（`In this section, let`） | 2 |
| `table` / `external` / `section-ref` | 0（这批没有可解析的表格/外部引用/章节编号） |

## 说明与局限

- 已知十类里，`handnum` 只连上 64 条：手写编号到节点的映射依赖 id/title 里出现同一编号，
  没有 `labels.json` 时可用的目标很少；这属于 `rule-gap`，不是这条边没用。
- `convention`/`context`/`restates` 仍为 0：这 100 篇没有答模型题。
- 每条命题边数从 7.92 涨到 15.47，`symbol-near` 与扩充后的 `anaphora` 是主要来源；是否值得留，要看第一轮标注里
  它**单独连上**了多少条（`EDGE-SURVEY.md` §4 的"每种边贡献"）。

## 第一轮标注样本

| 文件 | 内容 |
|:--|:--|
| `sample-round1.json` | 92 篇 × 每篇随机 1 条命题（种子 20261203），共 **92 条** |
| `annotations-round1-template.csv` | 待填：`sid`、`what`、`quote_a`、`quote_b`、`how_found`、`annotator` |



**2026-12-04 决定**：92 条第一轮样本与标注模板**暂停，不标注**。这 100 篇没有 Lean，对忠实度判断无用，为一个中间指标投入标注不划算；改在 OpenAI 稿件（原文 + Lean + 配对齐全）上抽样，同一批标注同时用于量边召回率和端到端实验。100 篇的建图数字（75,055 条边）保留作参考。

标注时**不要看** `graph.jsonl`（`EDGE-SURVEY.md` §3.2）；填完后用 §4 的公式算召回与每种边的贡献。
