# 正文段落调研：选句没碰到的正文里，需要保留的内容多不多

2026-11-27。**调研已按本文跑完（模型标注），人工 40 段待做。**

## 0. 要回答的问题

选句只把定理类环境当作命题，正文段落只能经由规则 5（句首触发词）当上下文候选进来。100 篇实测：
**9,781 个正文段落（24,459 句）没有一句被选句碰到**（既不在命题里，也不是上下文候选、约定或被引用带上的内容）。

本调研只回答一件事：**这些段落里，做形式化需要保留的内容有多少、是什么。**结论决定要不要给正文另开一个
交 LLM 的入口（"每段问一次这段是什么"），以及做到什么程度。

不回答：怎么改 `selection.py`、正文里的结论要不要升格为命题——那是调研之后的决定。

---

## 1. 样本

| 项 | 做法 |
|:--|:--|
| 来源 | `out/selection-survey/papers.txt` 的 100 篇，去掉整篇没切出来的 5 篇，剩 95 篇 |
| 抽法 | 在 95 篇里**等距取 20 篇**（第 0、4.75、9.5 … 篇，取整），不随机，复现时结果相同 |
| 切分 | 当前 `gted/nlprep/scripts` 的切分（与 `fornlprep` 同步的版本）；运行目录 `/tmp/sel100` |
| 选句 | 当前 `scripts/selection.py` |

## 2. 调研对象：一个"没被碰到的正文段落"

一个切分单元同时满足下面三条，才算一个调研对象：

1. 单元的 `env` 是 `prose` 或 `item`（正文段落或正文里的列表项）；
2. 它的**每一句**都不在本篇 `selection.jsonl` 的任何位置：命题句子、条目、`context_candidates`、`conventions`、`carried`；
3. 不是整段都为 `formula_only` / `reference_only`（只有公式或只有引用的段落没有可判的文字）。

证明（`proof`）、remark、example、图注、脚注**不在范围内**：它们是按设计不选的，只在被引用时带上。

## 3. 每段要标什么

### 3.1 类型（`kind`，单选）

| 取值 | 含义 | 例（100 篇里实际出现的） |
|:--|:--|:--|
| `definition` | 定义术语，或引入后文要用的记号、对象 | `Here, we denote the cardinality of a set MATH49 by MATH50.` |
| `assertion` | 陈述一个数学结论或事实（证过的、引用的、声称的都算） | `Generic fiber of MATH42 consists of MATH43 points.` |
| `setup` | 为后文固定一个持续有效的假设或约定 | `We fix our notation first, which is valid throughout Sections REF293 and REF294.` |
| `argument` | 证明、计算、推导或例子的一部分 | `Using standard trigonometry identities, we have MATH926 …` |
| `navigation` | 介绍论文结构、历史、动机、文献或提纲 | `In Section REF112 we give the description of the nodal set …` |
| `other` | 以上都不是 | — |

### 3.2 是否需要保留（`keep`）

问题：**一个要把这篇论文的命题抽出来做形式化的人，需不需要这一段？**

- `yes`：它定义了某个东西、陈述了一个结论，或者固定了某条命题要依赖的假设；
- `no`：它只是论证、动机、综述或导览；
- `abstain`：文字太零碎，判不了。

`kind` 和 `keep` 分开标：同是 `argument`，中间顺手定义了一个后文要用的记号（`We set MATH927 to be the polynomial MATH928.`）
应标 `keep: yes`。

### 3.3 机械特征（不需要人判，脚本直接算，用来解释"为什么现有规则没抓到"）

| 特征 | 怎么算 | 对应现有规则的哪个缺口 |
|:--|:--|:--|
| `has_define_formula` | 段内某条公式的 `expanded` 含 `:=`、`\coloneqq`、`=:`、`\stackrel{\mathrm{def}}{=}` 等 | 规则 5 写了"公式定义"但从未实现 |
| `has_def_words` | 段内**任意位置**有 `we say`、`we define`、`we denote`、`denote by`、`is called`、`we put`、`we set`、`we write`、`stands for` 等 | 规则 5 只认句首 |
| `ctx_trigger_initial` | 段内有句子能被规则 5 现有的句首正则命中 | 命中了却仍没进候选 → 说明是"位置/作用域"限制挡住的 |
| `after_last_statement` | 段落在本篇最后一个命题之后 | 规则 5 只往命题**之前**找 |
| `in_introduction` | 所在节标题含 `Introduction` | 引言里的重述与导览 |

## 4. 谁来标、怎么标

| 步 | 做什么 | 证据级别 |
|--:|:--|:--|
| 1 | 模型标全部调研对象的 `kind` + `keep`，每批 10 段，固定提示词、温度 0、答案只收选项内的值 | `by: model` |
| 2 | **人**从中按固定随机种子抽 **40 段**独立标注（不看模型答案），量人与模型在 `keep` 和 `kind` 上的一致率 | `by: person` |
| 3 | 若 `keep` 一致率低于 80%，模型结果只作参考，结论以人工 40 段为准，并把人工样本扩到 100 段 | — |

标注时给标注者看：段落原文（公式是 `MATHn`，可另附展开式）、所在节标题。不给机械特征，避免锚定。

脚本草稿：`out/prose-survey/prose_survey.py`（`build` 收集调研对象、`ask` 问模型、`report` 汇总）。
**草稿只跑通过 `build`，`ask` 与 `report` 还没有正式运行，结果文件都已删除。**

```sh
cd /home/roger/gted/nlprep
python3 out/selection-survey/sel_run.py --list papers.txt --out /tmp/sel100 --jobs 12   # 若 /tmp/sel100 不在
python3 out/prose-survey/prose_survey.py build     # -> out/prose-survey/prose_items.json
python3 out/prose-survey/prose_survey.py ask       # -> prose_answers.json（可续跑）
python3 out/prose-survey/prose_survey.py report    # -> prose_survey.json
```

## 5. 要报的数

| 表 | 内容 |
|:--|:--|
| 总量 | 20 篇的正文段落数、没被碰到的段落数与句数、占比 |
| 结果 | `keep: yes / no / abstain` 的段数与句数；按篇列出 |
| 构成 | `keep: yes` 的段落按 `kind` 分布 |
| 缺口 | `keep: yes` 的段落里各机械特征的占比——回答"改规则（机械）能补多少、必须交 LLM 的有多少" |
| 位置 | `keep: yes` 里在引言的、在最后一个命题之后的各多少 |
| 可信度 | 人工 40 段与模型的一致率（`keep`、`kind` 分开报），以及不一致的例子 |
| 例子 | 每个 `kind` 各给 3 个 `keep: yes` 的原文例子 |

## 6. 结论怎么用（事先定好，避免看了结果再找理由）

| 结果 | 决定 |
|:--|:--|
| `keep: yes` 的句数 **< 5%** 的未碰到正文句 | 不另开入口；只把"公式定义"与非句首定义词补进规则 5 |
| **5%–20%** | 只对带机械特征（§3.3 前两项）的段落出 LLM 题，其余不看 |
| **> 20%** | 按 `SELECTION-PLAN.md` §6.7 给每个正文段落出一道 `paragraph` 题，并把"正文段落已判过的比例"列为验收指标；**先过 §4 第 2 步的人工核验，再定稿** |
| `assertion` 在 `keep: yes` 里占多数 | 另议"正文结论是否升格为命题"，因为它改变建树的输入 |

## 7. 局限

- 20 篇、等距抽样，只能估比例，不能保证覆盖所有写法；
- `keep` 的定义依赖"形式化需要什么"，人和模型对引言里的结论重述可能分歧大，需要在一致率里单独看引言部分；
- 调研对象依赖当前选句代码：规则 5 一改，"没被碰到"的集合就变，结论只对当前版本成立。


---

## 8. 结果（2026-11-27，模型标注）

样本 20 篇（`papers.txt` 去掉整篇没切出的 5 篇后等距取 20），`build` 收集到
**2,589 个正文/条目段落**，其中 **2,094 段（80.9%）没有被选句碰到**，共 5,441 句。

模型标了 2,051 段（43 段无有效答案，按 abstain 计）：

| `keep` | 段数 | 句数 |
|:--|--:|--:|
| **yes** | **1,097（52.4%）** | **2,680（49.3%）** |
| no | 951 | 2,714 |
| abstain / 无答案 | 46 | 47 |

`keep: yes` 的构成：

| `kind` | 段数 |
|:--|--:|
| definition | **497** |
| assertion | **369** |
| setup | 202 |
| argument | 29 |

机械特征（在 1,097 个 `keep: yes` 段里）：

| 特征 | 段数 | 占比 |
|:--|--:|--:|
| `has_def_words`（任意位置的定义词） | 202 | 18.4% |
| `in_introduction` | 162 | 14.8% |
| `ctx_trigger_initial`（现有规则 5 的句首触发，但被位置/作用域挡住） | 83 | 7.6% |
| `has_define_formula`（`:=` 类公式定义） | 75 | 6.8% |
| `after_last_statement` | 26 | 2.4% |

**一个 `keep: yes` 段落平均 2.4 句**；按 §6 的判定，`keep: yes` 句数占未碰到正文句的
**49.3%**，远超 20% 的门槛。

### 8.1 按事先约定得到的结论（**暂定，等人工核验**）

| §6 规则 | 本次结果 | 结论 |
|:--|:--|:--|
| < 5% | — | 不适用 |
| 5%–20% | — | 不适用 |
| **> 20%** | **49.3%** | **倾向**给每个正文段落出一道 `paragraph` 题，并把"正文段落已判过的比例"列为验收指标 |

**人工 100 段已完成（2026-11-27）**：`keep` 一致率 **69.4%**（去掉双方 abstain 为 71.6%），
`kind` 一致率 **54.1%**——低于 80% 的线，按 §4 第 3 步**以人工 100 段为准，模型数字不采用**。

人工 100 段自己的 `keep: yes` 是 **78/100 段**、**232/278 句 = 83.5%**；模型在同一批 100 段上只判了
61/100 段、**164/278 句 = 59.0%**——模型系统性地**少保留**（人 yes/模型 no 有 22 段，人 no/模型 yes 5 段）。
所以本调研的结论数字用 **83.5%**，不是模型全量的 49.3%。

补充：`assertion` 在 `keep: yes` 里占 369/1,097 = **33.6%**（不是多数，但足够大），
按 §6 要"另议正文结论是否升格为命题"——这改变建树输入，不在本次调研内；在升格决定之前，
保留下来的正文段落写进单独的 `selection_prose.jsonl`，不进命题流（`SELECTION-PLAN.md` §6.7）。

**与后续实现的口径一致**：本调研问的是两个字段（`kind` + `keep`，§3.1、§3.2），
`SELECTION-PLAN.md` §6.7 的实现也照这两个字段问，不再合成单一选项——所以这里的 49.3%
可以直接当成那道新题的验证数据。

### 8.2 可信度与待做

| 项 | 状态 |
|:--|:--|
| 模型标注 | ✅ 2,051 段，`kind`+`keep` |
| 人工 100 段 | ✅ 已标（`prose_human_sample100.csv`），与模型比：**keep 69.4%、kind 54.1%** |
| 定义 | 一致率 = 两边标签完全相等的条目数 ÷ 两边都有答案的条目数；`abstain` 不进分母；参照是人工标签，不是独立真值 |
| 一致率结论 | `keep` < 80% → **以人工 100 段为准**；结论数字改为人工的 **83.5%** |

人工 40 段与模型的分歧不是随机的：

| 分歧 | 数量 | 说明 |
|:--|--:|:--|
| 人 `yes` / 模型 `no` | 8 | 模型**少保留**，主要漏掉定义/约定式段落 |
| 人 `no` / 模型 `yes` | 2 | 模型多保留 |
| `kind` 不一致 | 21/39 | 模型把 `navigation` 判成 `argument`/`assertion`，把 `assertion` 判成 `definition`/`setup` |

人工 100 段的构成：`keep: yes` **78 段**，句数 **232/278 = 83.5%**；按 kind：

| kind | 段数 | keep: yes |
|:--|--:|--:|
| assertion | 26 | 26 |
| definition | 29 | 28（1 段 abstain） |
| setup | 7 | 7 |
| argument | 13 | 10 |
| navigation | 22 | 7 |
| other | 3 | 0（2 abstain、1 no） |

`argument` 10/13 段 yes，`navigation` 只 7/22 段 yes——这与"形式化需要什么"的直觉一致：
定义、结论、假设要留；纯导览不要；论证段里含定义/结论的才要。

`kind` 一致率 54.1%，说明"这一段主要做什么"的边界仍需更明确的定义；但 **`keep` 的一致率不达标时
以人工为准**，这个分歧不影响"要不要留"的结论。

**模型在 100 篇上的实际保留率（2026-11-28，四轮答题后收敛）**：9,498 个正文段落候选，
判完 **100%**，`keep: yes` **6,252 段（65.8%）**；按 kind：argument 2,111、definition 1,631、
assertion 1,284、setup 1,207、navigation 15、other 4；definition/setup 段落带出 2,254 句
上下文被接受。人工 100 段是 78% 段 / 83.5% 句，模型仍偏保守，且把 `argument` 留得过多
（人工口径里论证段只有 10/13 该留）。剩余 106 道题是 abstain/无效答案，不是没跑。
明细：`out/prose-survey/prose_model_100.json`。

**结论（2026-11-27 定稿）**：人工 100 段的 `keep: yes` 句数占比 **83.5%**，远超 §6 的 20% 门槛 →
给每个没被选句碰到的正文段落出一道 `paragraph` 题；设计已实现，见 `SELECTION-PLAN.md` §6.7。
