# 选句与骨架：从调研到实现

2026-11-24。本文把"保留哪些句子、组成什么骨架"这件事的现状、规则、格式、标准集和实现顺序写清楚。

**结论：调研做完了，实现一步都还没做。** 具体是：10 条选句规则定过，但在 11-22 把调研改写成
"句型目录"时丢了；筛选器、标准集、骨架格式都还不存在。

本文只写在 `gted` 里：选句是切分之后的一步，不进公开的 `fornlprep` 包。

---

## 0. 现状

| 环节 | 状态 | 在哪 |
|:--|:--|:--|
| 调研：需要保留的句子有哪些经典写法 | **完成**：100 篇、71,862 句，66 个句型、18 种单元结构、覆盖率与重叠已量 | `SELECTION-SURVEY.md`、`out/selection-survey/` |
| 选句规则 10 条 | **定过，现存文档里没有** | 原始版 `2c0fdb5:nlprep/SELECTION-SURVEY.md` §8 |
| 骨架格式 | **没定** | 调研 §3 只有"句型 → 字段"的对应 |
| 筛选器 | **没有** | — |
| 标准集 | **没有** | — |

调研的数字（`SELECTION-SURVEY.md` §0、§6）：

| 项 | 值 |
|:--|--:|
| 样本 | `newarticle/manifest.tsv` 每 56 篇取 1 篇，100 篇 |
| 句子总数 | 71,862 |
| 陈述类环境里的句子 | 10,532（3,918 个单元） |
| 正文里的上下文句（Let/Denote/Throughout…） | 3,329 |
| **一个句型都没命中的句子 / 单元** | **1,318（12.5%）/ 292（7.5%）** |
| 补三个句型（C12 状语前置、H10 祈使引入、C5b 光杆主语）后 | 约 9.9% 未命中 |

---

## 1. 十条选句规则

来源：`2c0fdb5:nlprep/SELECTION-SURVEY.md` §8。**现版 `SELECTION-SURVEY.md` 已不含这一节**，
而 `OPEN.md` 还在引用"规则 7"，所以先补回。

| # | 规则 | 依据 |
|--:|:--|:--|
| 1 | **按单元选**，列表条目并回所属单元 | 70% 的陈述单元多于一句，15% 带条目 |
| 2 | 按环境的**用途**选，不按名字选；论文自定义名按 `\newtheorem` 的继承关系与显示名归类，归不了的进待办 | `taller`、`main`、`step` 这类长尾 |
| 3 | 选五类：断言、定义、记号、设定、未断言（后者标"未断言"） | 调研 §1 |
| 4 | 单元内按句首给句子角色：`Let/Suppose/Assume/Fix/Given/For …` 是前提或变量，`Then …` 之后是结论，条目是并列项 | `Let` 开头占 41%；59% 的断言单元含 `then` |
| 5 | **正文里的上下文也必须选**：记号引入、正文定义、公式定义、约定、`Fix`；约定要记生效范围 | 每篇都有，量是环境形式的 80 倍 |
| 6 | 约定的判据用 `Throughout / Henceforth / From now on / Unless otherwise stated`，**不用** `In this section` | 后者 385 句几乎都是导览 |
| 7 | **沿引用闭包**：按 `ref_target` 找到目标单元或公式，把它一起带上；类型看目标的环境，不看标签名 | 480/1,172 处标签名看不出类型 |
| 8 | **后置定义**（`…, where …`）在同一句内，不必另找上下文，但骨架里要作为变量定义 | 508 个单元 |
| 9 | 标题里有出处的标为"引述"；引言里的重述按 `\label`/`\ref` 去重 | 3,233 个断言单元里 315 个（10%）在 Introduction |
| 10 | 脚注保留为单独单元，可被引用 | 49 篇、262 条 |

---

## 2. 现在的新前提（11-23/24 的修复改变了什么）

规则落地需要产物里有相应字段。这几天的修复让其中四条从"做不到"变成"做得到"：

| 规则 | 当时的障碍 | 现在（实测） |
|--:|:--|:--|
| 2 | 空显示名的定理环境认不出（`taller`，1512.07573 里 491 句） | **规则本身已修**：`\newtheorem{taller}[lemma]{$\!\!$}` 现在按共享计数器归为 `lemma`（夹具实测）。但那篇论文现在**因另一个原因整篇没切**：preamble 里的 `\input{txdtools}` 找不到文件，被保守地整篇存成 pending（见 §9），所以"491 句都归了类"这件事还没在真论文上复验 |
| 4 | `\th` 漏进句子，73 个单元的第一句以它开头（全在 1811.02461） | **已修**：只在紧跟 ref/label/cite 的形态下丢弃 |
| 7（单元那一半） | 标签没进产物 | **可用**：单元的 id 就是 `\label`（`scripts/latex2nl.py:2990` `uid = label or "%s#%d"`），句子的 `unit` 字段即标签名；`\ref` 记录带 `ref_target`，可直接对上 |
| 7（公式那一半） | 同上 | **仍不行**：实测 `\label{eq:x}` 的 display 公式记录 `label=None`（`OPEN.md` §1.9 后半未做） |
| 10 | 脚注整段丢弃 | **已修**：脚注存成内容块，句中留 `REFn` 锚点 |

另有两条与选句直接相关、现在已经能用的：

- `content_kind` 区分 `prose` / `formula_only` / `reference_only`，选句不会把"只有一条公式"的
  句子当成前提或结论；
- `content_blocks.json` 让规则 10（脚注）和"内容没丢"可以同时成立。

---

## 3. 骨架格式（**需要先确认**）

格式不定，标准集没法标，筛选器也不知道该输出什么。下面是草案，字段来自调研 §3 的对应表。

一个**单元**（不是句子）是输出的基本单位：

```json
{
  "unit": "lem:a",                    // 单元 id：有 \label 就是标签名，否则 env#n
  "env": "lemma",                     // 环境名（规范后的）
  "purpose": "assertion",             // assertion / definition / notation / setup / open
  "title": "Main",                    // 可选标题；带出处时标 quoted: true
  "quoted": false,                    // 规则 9：标题里有出处 → 视为引述
  "sentences": [
    {"sid": "s12", "role": "premise",  "text": "Let MATH1 be a finite group."},
    {"sid": "s13", "role": "premise",  "text": "Assume MATH2 holds."},
    {"sid": "s14", "role": "claim",    "text": "Then MATH3."},
    {"sid": "s15", "role": "item",     "text": "1. MATH4."}
  ],
  "variables": [{"name": "MATH1", "kind": "group", "range": null}],
  "premises":  ["s12", "s13"],
  "conclusion": ["s14"],
  "quantifiers": [{"form": "forall", "scope": "MATH1", "sid": "s12"}],
  "definitions": [],
  "notation": [],
  "conventions": [{"text": "Throughout, MATH5 is a field.", "scope": "section:3"}],
  "references": [{"target": "lem:b", "kind": "unit", "carried": true}],
  "context": [{"unit": "prose#7", "why": "notation-introduction", "sids": ["s41"]}],
  "footnotes": [{"ref": "REF3", "block": "content3"}]
}
```

要点：

| 字段 | 来源 | 说明 |
|:--|:--|:--|
| `purpose` | 环境名 → 用途（规则 2、3） | 不用原始环境名，因为名字无界 |
| `sentences[].role` | 句首触发词（规则 4） | `premise` / `claim` / `item` / `definition-body` / `other` |
| `variables` / `quantifiers` | H1/H2/H5/H6/H8、Q1–Q11 | 变量名就是 `MATHn`，再带一句自然语言的类型 |
| `references` + `carried` | 规则 7 | `carried: true` 表示目标单元/公式已经选进来 |
| `context` | 规则 5、6 | 正文里的上下文句，带"为什么选它" |
| `footnotes` | 规则 10 | 指到内容块，不复制原文 |

**没定的三处，需要你拍板：**

1. **输出粒度**：一个单元一条 JSON（如上的数组），还是每个单元一个 `.md`/`.json` 文件（便于人工看）？
2. **骨架里的公式**：只留 `MATHn` + 角色，还是把 `expanded`（LaTeX）也写进去？写进去体积大但自包含。
3. **条目（`(a) (b)`）**：作为 `sentences` 里的 `role: "item"`，还是单独的 `items` 数组？

---

## 4. 标准集

目的：量召回归与精确率。调研 §7 明确写了"规则能覆盖多少前文，只能在标准集上量"。

| 项 | 提议 | 理由 |
|:--|:--|:--|
| 规模 | **150 个单元** | 100 篇样本里抽 30 篇 × 每篇 5 个单元；够区分"改一条规则差 5 个百分点" |
| 抽样 | 按 `papers.txt` 分层：断言、定义、记号、设定、未断言各占一定比例，另固定挑 10 个"没命中任何句型"的单元 | 覆盖 12.5% 的未命中区 |
| 标注内容 | 每个单元：①留还是不留；②每句的角色；③引用了谁、要不要一起带上；④脚注要不要 | 对应规则 1、4、7、10 |
| 标注形式 | 一个 JSON（与 §3 同形），`answer: null` 待填 | 与题目文件的既有风格一致 |
| 谁标 | 我先按规则预填，**人来改** | 与其它答案表的约定一致：模型/助手预填的只能量一致率，不能当人的答案 |
| 存放 | `nlprep/data/selection_gold.json`（不进公开包） | 与 `judgements*.json` 同级 |

---

## 4.5 核对时发现的两件事

**(a) 1512.07573 现在整篇切不出来。** 实测：`fornlprep/run.sh newarticle/1512.07573/main.tex`
只得到 **1 句 / 1 条公式**，`content_todo.json` 里是一个
`kind: tex_execution, reason: unread_setup_include` 的 pending 块。原因在该文 preamble 的
`\input{txdtools}`——语料里只有 `main.tex`，没有这个文件；`conditionals.py:757` 认为
"preamble 里读不到的文件"会让整篇的宏环境不可信，于是整篇保留。

这件事和选句的关系：**选句的输入是切分产物，整篇 pending 的论文没有句子可选**。所以规则 2
（按用途归类）真正要验的是"这篇能正常切出来之后，491 句是否都归到 `lemma`"，现在验不了。

**(b) 公式标签仍然没进 `formulas.json`。** 实测 `\begin{equation}\label{eq:x}…\end{equation}`：
`\label` 在 `normalized.tex` 里被提到了 display 之前，但公式记录的 `label` 是 `None`，
`\ref{eq:x}` 的记录只有 `ref_target: "eq:x"`。单元那一半是好的（`unit` 就是标签名）。

---

## 5. 筛选器

一个脚本 `nlprep/scripts/select.py`，**先只做规则，不调模型**。

| 项 | 设计 |
|:--|:--|
| 输入 | 一次运行的 `sentences.jsonl`、`formulas.json`、`content_blocks.json`、`split_status.json` |
| 输出 | `OUT/selection.jsonl`（每个单元一条，格式见 §3）+ `OUT/selection.meta.json` |
| 选单元 | 按 `unit` 分组；`purpose` 由 `env` 映射；`env` 归不了类的单元进 `selection_todo.json`（规则 2） |
| 选句角色 | 句首触发词表（`Let/Suppose/Assume/Fix/Given/For/Then/Hence/Moreover/In particular/We say/…`），命中不了的记 `other`（规则 4） |
| 引用闭包 | 从 `formulas.json` 的 `ref_target` 建"标签 → 单元"索引，把目标单元标 `carried: true` 并递归一层（规则 7）。**公式标签这一半现在做不到**（§2），要到 `OPEN.md` §1.9 修完 |
| 上下文 | 正文里命中记号引入 / 定义 / 约定 / `Fix` 的句子，按规则 5、6 收进 `context` |
| 脚注 | 句中 `REFn` 且 `ref_kind == content` 的，指到内容块（规则 10） |
| 去重 | 单元 id 相同（引言重述）时保留环境里的那份，另一个标 `restated: true`（规则 9） |
| 账本 | 新增 kind：`select:no-purpose`、`select:no-role`、`select:ref-unresolved`、`select:gold-missing`；都不阻塞切分层的退出码，只进 `selection.meta.json` |

---

## 6. 验证口径

| 指标 | 怎么算 | 目标 |
|:--|:--|:--|
| 单元召回 | 标准集里"该留"的单元，被选中的比例 | 先量，不预设 |
| 单元精确率 | 选中的单元里"标准集说该留"的比例 | 先量，不预设 |
| 角色准确率 | 每句角色的正确率（前提/结论/条目） | 先量 |
| 引用闭包完整性 | `carried: true` 的目标是否真的出现在输出里 | 100%，否则是有 bug |
| 覆盖率 | 100 篇样本上，没命中任何句型的单元/句子占比 | 从 12.5% / 7.5% 往下压 |

必须报"没命中"那部分，不能只报命中率——调研的 12.5% 才是下一步要收的地方。

---

## 7. 顺序与依赖

| 步 | 做什么 | 依赖 | 量级 |
|--:|:--|:--|:--|
| 0 | 把 §1 的 10 条规则补回 `SELECTION-SURVEY.md`，`OPEN.md` 的引用才对得上 | — | 很小 |
| 1 | **定骨架格式**（§3 的三处待定） | — | 需要你定 |
| 2 | 写 `select.py` 的骨架：分组、`purpose` 映射、角色触发词、账本 | 1 | 中 |
| 3 | 引用闭包（单元那一半）；公式那一半等 `OPEN.md` §1.9 | 2 | 小 |
| 4 | 标准集：抽 150 个单元、预填、标注 | 1 | 中（要人标） |
| 5 | 在标准集上量 §6 的指标，改规则 | 2–4 | 中 |
| 6 | 补调研 §6.1 的三个句型（C12/H10/C5b），把未命中压到 ~10% | 5 | 小 |
| 7 | 剩下约 1,000 句：靠解析树还是模型 | 5、6 | 大，另议 |

第 7 步会用到 DepCCG：辖域（7.2% 的多量词句）正则判不了，只能靠解析树或模型
（`DEPCCG-STATUS.md` 的 B 方案做的正是"公式角色进树"）。

---

## 8. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| `SELECTION-SURVEY.md` | 调研正文：66 个句型、18 种单元结构、覆盖率与重叠。本文的 §1 规则应补回该文 |
| `OPEN.md` §1.9 | 标签没出到产物：**单元那一半已可用**（`unit` = 标签），**公式那一半仍缺**，卡住规则 7 的后半 |
| `DEPCCG-STATUS.md` | 解析能跑但公式角色还没进树；选句的第 7 步依赖它 |
| `HANDOVER.md` §6.2 | 人/模型答角色时的约定（限制变量范围 → `constraint` 等），与规则 4 的角色表同源 |
| `GAPS.md` | 账本口径；`select:*` 的四种 kind 按那里的写法登记 |
| `OPEN.md`（preamble 的 `\input`） | 整篇 pending 会直接砍掉选句的输入，见 §4.5(a)；这一条目前没有对应条目，需要补 |
