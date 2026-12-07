# 命题间依赖管线（三条路径）

2026-12-07。本文只讲**命题之间依赖边**的抽取与判定：现在有哪三条路径、各自在哪个分支、
量出来的数字是多少。LaTeX→NL 与选句部分见 `TREE-PLAN.md`、`SELECTION-PLAN.md`。

## 0. 一句话

输入一篇论文的句子与公式；输出「命题 A 需要哪句上下文 B」的边，以及一张定义/记号表。

```
句子 ──► 分类(what/scope) ──► 装配(定义表 + 候选边) ──► 组窗口 ──► 判定(要不要) ──► 真值测量
```

中间的「分类」和「判定」是两次模型调用，其余是机械步骤。

## 1. 三条路径

| 路径 | 分类 | 判定 | 分支 | 状态 |
|:--|:--|:--|:--|:--|
| **主线** | `llm_direct.py`（qwen 聊天） | `scan_window.py --brief`（枚举） | `merge/fornlprep-split` | **已量：边 89.7%** |
| **Jev 变体** | `jev_classify.py`（类型化 Choice） | `jev_check.py`（类型化 Choice） | `variant/jev` | 代码就绪，jevmodel.org 配额用完 |
| **两阶段** | 同上（主线） | `scan_two_stage.py`（先筛后分） | `variant/two-stage` | 能工作，qwen 太慢未跑全 |

主线三个变体的**装配、组窗口、测量脚本完全共用**：
`llm_direct.py --assemble` → `build_windows.py` → `edge_metrics.py`。

## 2. 主线怎么跑

```bash
cd nlprep/scripts
# 1 逐句分类（带位置上下文）
python3 llm_direct.py --papers LIST --classify --answer \
    --sents-root ~/symruns --selection-root ~/one --out classes.jsonl
# 2 装配（机械 + 模型 scope 合并；不一致记 disagreements.jsonl）
python3 llm_direct.py --run RUN --assemble --classes classes.jsonl \
    --out-def definitions.jsonl --out-edge edges.jsonl
# 3 组窗口
python3 build_windows.py --edges edges.jsonl --definitions definitions.jsonl \
    --run RUN --out context_windows.jsonl
# 4 判定（枚举输出，无 quote）
python3 scan_window.py --windows context_windows.jsonl --chunk 12 --brief \
    --answer --out answers.jsonl
# 5 补答（模型分块会少答）
python3 retry_missing.py --windows context_windows.jsonl --answers answers.jsonl \
    --answer --out answers.jsonl
# 6 测
python3 edge_metrics.py --answers answers.jsonl --classes classes.jsonl \
    --keep premise+notation
```

## 3. Jev 变体怎么跑

```bash
export JEVMODEL_API_KEY=...
cd nlprep/scripts && ./jev_pipeline.sh LIST RUN
```

- endpoint `https://jevmodel.org/v1/systemone`，模型 `jev-latest`（解析到 1.14.0）；
- 每次请求最多 8 个问题 → check 按 8 候选、classify 按 4 句分批；
- 问题名只能是字母/数字/下划线（`q0_what`）；
- 输出形状与主线一致，`edge_metrics.py` 直接读。

## 4. 两阶段变体怎么跑

```bash
python3 scan_two_stage.py --windows context_windows.jsonl --answer --out two_stage.jsonl
```

阶段 1 二选一「有没有依赖」，阶段 2 只对幸存者判类型（premise/notation/both/reference）。
带超时重试。qwen 单次 2–3 分钟，全量跑不动，换快模型再测。

## 5. 量出来的数字（单篇 2103.00377，对人工真值 101 条）

真值：39 条边 + 53 条定义 + 9 条排除（`out/edge-survey/ground-truth-2103.00377.jsonl`）。

| 指标 | 主线（brief） |
|:--|--:|
| 边召回（premise+notation） | **35/39 = 89.7%** |
| CompleteRecall（命题全恢复） | **16/19 = 84.2%** |
| 定义/记号召回 | **47/53 = 88.7%** |
| 边精确率（对真值样本） | 4.7%（样本只覆盖 101 条，不可当真） |

两阶段小样本（6 窗口）：阶段 1 保留 30%，真值召回 11/14（2 条超时、1 条 ref 未入窗）。

## 6. 从 25.6% 到 89.7% 修的都不是模型能力

| 修的东西 | 性质 |
|:--|:--|
| 约束枚举输出（无 quote） | 证明格式损耗≈0 |
| premise+notation 合并保留 | 召回翻倍 |
| 补答漏项（retry_missing） | 12/29 条「漏」其实是没答 |
| ref 边入窗口（节点目标展开） | 6 条 ref 边本来被静默丢弃 |
| 补分类漏句（retry_classify） | 777 句只答 765 |
| Suppose / 条件分支设定 | 最后 2 条边 |

## 7. 已知未做

| 项 | 状态 |
|:--|:--|
| 概率阈值（`p_keep`） | 未做；Jev 返回 probabilities，代码可存但未用于阈值 |
| 自一致性投票 | 未做（qwen 太慢） |
| 两阶段全量 | 未跑（API 慢） |
| Jev 全量 | 未跑（配额） |
| 外样本（178 篇） | 未跑 |
| 精确率 | 真值是样本，测不准 |
