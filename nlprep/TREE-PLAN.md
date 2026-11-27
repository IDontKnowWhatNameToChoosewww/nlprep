# 选句与逻辑-标注树：从调研到实现

> **2026-11-25 说明**：本文原名 `SELECTION-PLAN.md`（第 3 版）。其中"选哪些句子"的部分（§1–§3、§5、§6.1、§7 选句层、§10）已由新的 [SELECTION-PLAN.md](SELECTION-PLAN.md) 取代，以那里为准；本文只保留**建树**部分（§4 树格式、§6.2 `tree.py`、模型约束、树的验收）。建树的输入是选句的产物 `selection.jsonl`。


2026-11-24（第 3 版）。本文写清楚"保留哪些句子、怎么组成逻辑-标注树"这件事的现状、规则、格式、步骤和验收。

**定位**：产物是开题书 4.1 的**自然语言逻辑-标注树**——形式化的规范蓝图，后面和形式算子树做跨侧比对
（开题 4.2，加权树编辑距离 + 五个分项），算保真度分并定位失真。选句是建树的前置半步：先决定哪些句子
属于这个命题、要带哪些上下文，再装配成树。跨侧比对另文。

**语料**：只用 `newarticle/`（arXiv 论文的 LaTeX 源码）。开题书 4.3.1 的教材语料不在本文范围内。

本文写在 `gted` 里：选句与建树都在切分之后，不进公开的 `fornlprep` 包。

**第 3 版改了什么**（相对第 2 版）：示例换成核对过的真实数据（原示例两处错）；统一为"一个命题一棵多叉树、
条目作分支"（原文前后矛盾）；树格式改为递归节点（原格式是平铺数组，不是树，算不了树编辑距离）；
模型约束改为"允许机械拆分，但必须确定"（原文"不调模型"与开题 3.2.4 冲突）；体积改为实测；
条目合并限定在陈述环境。

---

## 0. 在项目里的位置

| 开题书 | 内容 | 谁做 |
|:--|:--|:--|
| 4.1 自然语言逻辑-标注树 | 预处理 → 逻辑骨架切分 → 量词辖域 → 前提/结论边界 → 分支结构 → 公式与原子断言抽取 → 树装配 → 忠实性门 → 歧义标注 | **本文** |
| 4.2 前半 形式侧算子树 | 从形式语句提取量词嵌套、连接词、前提集合、结论形态、谓词与公式槽 | 另文 |
| 4.2 后半 跨侧比对与度量 | 数学规范化 + 加权树编辑距离 + 五个分项（前提召回、量词对齐、结论形态、公式槽等价、分支结构） | 另文 |

**两条硬约束**（开题书表 2 与 4.1）：

1. **确定性**：同一输入得到同一棵树。验收方式是同一篇跑两次，树文件逐字节相同；
2. **歧义可追溯、可反转**：按既定优先级选择，留下可撤销的标记。直接复用本项目的 `*_todo.json` + 账本。

**模型的位置**（开题 3.1.1、3.2.4）：大模型**只做机械的分拆**——把一句话拆成子树的那一步，
不做判断、不改写、不补全。为满足约束 1：固定提示词、温度 0、答案闭集、**按输入哈希缓存**；
缓存命中即不再调用，所以第二次运行必然逐字节相同。规则能判的先用规则，规则判不了的才交给模型。

---

## 1. 现状

| 环节 | 状态 | 在哪 |
|:--|:--|:--|
| 调研：需要保留的句子有哪些经典写法 | **完成**：100 篇、71,862 句，66 个句型、18 种单元结构 | `SELECTION-SURVEY.md`、`out/selection-survey/` |
| 选句规则 10 条 | **定过，现存文档里丢了** | `2c0fdb5:nlprep/SELECTION-SURVEY.md` §8 |
| 树的格式 | **本文定**（§4） | 本文 |
| 筛选器、建树、建树标准集 | **都没有** | — |

调研的数字（`SELECTION-SURVEY.md` §0、§6；注意是 11-22 的切分代码 `d0d3a12` 跑的，之后的修复会让数字略变）：

| 项 | 值 |
|:--|--:|
| 样本 | `newarticle/manifest.tsv` 每 56 篇取 1 篇，100 篇 |
| 句子总数 / 陈述类环境里的句子 | 71,862 / 10,532（3,918 个单元） |
| 正文里的上下文句（Let/Denote/Throughout…） | 3,329 |
| **一个句型都没命中** | **1,318 句（12.5%）/ 292 单元（7.5%）** |
| 同句含 ≥2 个量词（辖域正则判不了） | 756 句（7.2%） |

最后两行就是"规则判不了、要交给模型机械拆分"的主要来源。

---

## 2. 十条选句规则

来源 `2c0fdb5:nlprep/SELECTION-SURVEY.md` §8（现版把这一节丢了，`OPEN.md` 还在引用"规则 7"）。

| # | 规则 | 依据 |
|--:|:--|:--|
| 1 | **一个命题一棵树**：条目并回所属命题，作为分支 | 70% 的陈述单元多于一句，15% 带条目 |
| 2 | 按环境的**用途**选，不按名字选；自定义名按 `\newtheorem` 的继承关系归类，归不了的进待办 | `taller`、`main`、`step` 这类长尾 |
| 3 | 选五类：断言、定义、记号、设定、未断言（后者标"未断言"） | 调研 §1 |
| 4 | 单元内按句首给句子角色：`Let/Suppose/Assume/Fix/Given/For …` 是前提或变量，`Then …` 之后是结论，条目是并列分支 | `Let` 开头占 41%；59% 的断言单元含 `then` |
| 5 | **正文里的上下文也必须带**：记号引入、正文定义、公式定义、约定、`Fix`；约定要记生效范围 | 每篇都有，量是环境形式的 80 倍 |
| 6 | 约定的判据用 `Throughout / Henceforth / From now on / Unless otherwise stated`，**不用** `In this section` | 后者 385 句几乎都是导览 |
| 7 | **沿引用闭包**：按 `ref_target` 找目标单元或公式，一起带上；类型看目标的环境，不看标签名 | 480/1,172 处标签名看不出类型 |
| 8 | 后置定义（`…, where …`）在同一句内，但树里要作为变量定义 | 508 个单元 |
| 9 | 标题里有出处的标"引述"；引言里的重述按 `\label`/`\ref` 去重 | 3,233 个断言单元里 315 个在 Introduction |
| 10 | 脚注作为独立子树保留，可被引用 | 49 篇、262 条 |

**规则 1 的实现细节**：切分层已经把条目拆成独立单元（实测 `thm:G_ad` → `thm:G_ad/item1` … `/item6`）。
所以"并回"按 **`/item` 前缀合并**，并且**只在陈述类环境里合并**——正文里的列表（`prose#n/item`）
不是命题的分支，按正文处理。

---

## 3. 现在的新前提（这几天的修复改变了什么）

| 规则 | 当时的障碍 | 现在（实测） |
|--:|:--|:--|
| 2 | 空显示名的定理认不出 | **已修**：夹具 `\newtheorem{taller}[lemma]{$\!\!$}` 现在归为 `lemma` |
| 4 | `\th` 漏进句子（73 个单元的第一句） | **已修** |
| 7（单元） | 标签没进产物 | **可用**：单元 id 就是 `\label`（`scripts/latex2nl.py:2990`），句子 `unit` 即标签名，`\ref` 带 `ref_target` |
| 7（公式） | 同上 | **仍不行**：display 的 `label` 是 `None`，§10(b) |
| 10 | 脚注整段丢弃 | **已修**：存成内容块，句中留 `REFn` 锚点 |

另外两点现在能直接用：`content_kind` 区分 `prose`/`formula_only`/`reference_only`；
`content_blocks.json` 让"脚注要保留"和"内容不丢"同时成立。

---

## 4. 逻辑-标注树的格式（已定）

### 4.1 四处决定

| 项 | 决定 | 理由 |
|:--|:--|:--|
| **粒度** | **一个命题 = 一棵多叉树**；带条目的定理是一棵树、条目是它的分支 | 开题 3.1.1 要"多叉树"；"分支结构一致"是比对分项之一，拆成多棵树就没法比 |
| **存储** | **一篇一个文件**：`trees/<paper>.jsonl`，一行一棵树 | 一个单元一个文件太碎，一篇一个大 JSON 不便流式处理；按行存还便于 `diff` 验确定性 |
| **公式** | 叶子上**两种都写**：`id`（`MATHn`）+ `role` + `latex` | 对齐回句子要占位符，"公式槽内容等价"要 LaTeX |
| **条目** | 作为树里的**分支节点**（`branches`），挂在共享前提之下 | 条目是同一前提下的并列结论 |

### 4.2 节点：递归结构

开题 4.2 要算**加权树编辑距离**，这需要有序、带标签、可递归嵌套的树。所以每个节点都是同一个形状：

```
{"type": <节点类型>, <该类型的字段>, "children": [ <节点>, … ], "src": <出处>}
```

| 节点类型 | 内部/叶子 | 字段 | 对应开题 4.2 的分项 |
|:--|:--|:--|:--|
| `proposition` | 根 | `paper`、`id`、`env`、`purpose`、`title`、`quoted` | — |
| `implies` | 内部 | 第一个子节点是 `premises`，其余是结论 | 前提召回、结论形态 |
| `premises` | 内部 | 子节点是各条前提（与关系） | 前提召回 |
| `forall` / `exists` | 内部 | `binds`：绑定的变量（`MATHn` 或词） | 量词结构对齐 |
| `and` / `or` / `iff` / `not` | 内部 | — | 跨侧比对的骨架 |
| `branches` | 内部 | 子节点是各分支 | 分支结构一致 |
| `branch` | 内部 | `label`（`a`、`b`…）、`unit` | 分支结构一致 |
| `slot` | 叶子 | `id`、`role`、`latex` | 公式槽内容等价 |
| `atom` | 叶子 | `text`：去掉公式后的谓词文字 | 结论形态、前提内部 |
| `ref` | 叶子 | `target`、`kind`（`unit`/`formula`/`cite`）、`resolved` | 前提召回（引用闭包） |

每个节点都带 `src: {"sid": …, "span": [起, 止]}`，指回 `sentences.jsonl` 里的原句——这是"可追溯"的最小实现。

**标注层**不挂在树里，单独一个数组 `annotations`，每条指向一个节点路径（如 `[0, 2, 1]`）。
这样树编辑距离只算逻辑结构，标注层用于失真归因与人工检查，两者不互相干扰。

### 4.3 一个真实例子（已逐字核对）

`newarticle/1208.1590` 的 `thm:G_ad`。切分产物里是 6 个条目单元、7 句：

```
s122  thm:G_ad/item1  Let MATH263 be as in REF139.
s123  thm:G_ad/item1  Then
s124  thm:G_ad/item2  (a) MATH264 is independent of MATH265.
s125  thm:G_ad/item3  (b) MATH266 is smooth.
s126  thm:G_ad/item4  (c) MATH267 is of pure codimension MATH268; it consists of divisors …
s127  thm:G_ad/item5  (d) The boundary MATH269 consists of MATH270 normal crossing divisors MATH271 and …
s128  thm:G_ad/item6  (e) Any MATH276 equivariant MATH277 determines and is determined by a fan …
```

`s123` 只有一个 `Then`，它引出的就是后面的条目 (a)–(e)，**不是歧义**，是"Then + 列表"这一常见结构。

树（节选，(c)–(e) 省略）：

```json
{"type": "proposition", "paper": "1208.1590", "id": "thm:G_ad", "env": "theorem",
 "purpose": "assertion", "title": null, "quoted": false,
 "children": [
  {"type": "implies", "src": {"sid": "s123"}, "children": [
    {"type": "premises", "children": [
      {"type": "atom", "text": "be as in", "src": {"sid": "s122"}, "children": [
        {"type": "slot", "id": "MATH263", "role": "constraint",
         "latex": "X = \\overline{G}_{ad}", "src": {"sid": "s122"}},
        {"type": "ref", "target": "Gad", "kind": "formula", "resolved": false,
         "src": {"sid": "s122"}}
      ]}
    ]},
    {"type": "branches", "children": [
      {"type": "branch", "label": "a", "unit": "thm:G_ad/item2", "children": [
        {"type": "atom", "text": "is independent of", "src": {"sid": "s124"}, "children": [
          {"type": "slot", "id": "MATH264", "role": "term", "latex": "X"},
          {"type": "slot", "id": "MATH265", "role": "term", "latex": "\\lambda"}
        ]}
      ]},
      {"type": "branch", "label": "b", "unit": "thm:G_ad/item3", "children": [
        {"type": "atom", "text": "is smooth", "src": {"sid": "s125"}, "children": [
          {"type": "slot", "id": "MATH266", "role": "term", "latex": "X"}
        ]}
      ]}
    ]}
  ]}
 ],
 "annotations": [
  {"path": [0, 0, 0, 1], "kind": "ref-unresolved",
   "note": "Gad is the label of an align environment (WELG.tex:220), i.e. a formula; formula labels are not yet exported, so the definition of X cannot be carried"},
  {"path": [0, 0, 0, 0], "kind": "role-doubt",
   "note": "role 'constraint' comes from the top-level '='; in context 'X = \\overline{G}_{ad}' names X rather than restricting it"}
 ]}
```

这个例子正好暴露了两件实际要处理的事，都进了标注层：

1. **`REF139` 指向公式，不是单元**：`\label{Gad}` 在 `\begin{align}` 上，定义了 `X`。
   这正是 §3 说的"公式那一半做不到"——`X` 的定义带不进来；
2. **机械角色不可靠**：`MATH263` 的角色 `constraint` 来自顶层 `=`，但这里是在**命名** `X`。
   同一篇里 `(d)` 的 `MATH273`（`I \subset [1,r]`）被判为 `proposition`，实际是限定 `I` 的范围。
   这说明叶子的 `role` 不能直接信，后面要用 `roles.py` 的结果或标注集来修。

### 4.4 体积（实测）

`1208.1590`：1,080 句，合并 `/item` 后 403 个单元，其中正文 312、证明 26、**陈述类约 56 个**
（定理 10、命题 10、引理 7、remark 21 等）。所以一篇约 **50–60 棵树**，加上带进来的上下文，
树文件预计 **0.1–0.3 MB**；对比同一篇的 `formulas.json` **1.43 MB**、`sentences.jsonl` 0.56 MB。

---

## 5. 建树标准集

| 项 | 提议 |
|:--|:--|
| 来源 | `newarticle/` 的 100 篇调研样本（`out/selection-survey/papers.txt`） |
| 规模 | **150 个命题**（30 篇 × 每篇 5 个） |
| 分层 | 断言/定义/记号/设定/未断言各占一定比例；另固定挑 10 个"没命中任何句型"的、10 个"多量词"的 |
| 标注 | ①带哪些句子（含上下文、引用闭包）；②每句角色；③树的形状（§4.2 的节点）；④叶子角色是否正确 |
| 形式 | 与 §4 同形的 JSONL；先用规则预填，人工修正 |
| 存放 | `nlprep/data/tree_gold.jsonl`（不进公开包） |

预填只能量"规则与人的一致率"，不能当人的答案——与 `judgements_roles.json` 的约定一致
（`by: "person"` 与 `by: "assistant:…"` 分开存、分开报）。

---

## 6. 两段实现

### 6.1 `selection.py`：命题分组与句子角色（不建树）

| 项 | 设计 |
|:--|:--|
| 输入 | 一次运行的 `sentences.jsonl`、`formulas.json`、`content_blocks.json`、`split_status.json` |
| 输出 | `OUT/selection.jsonl`：一个命题一行，含 `id`/`purpose`/`sentences[]`（带 `role`）/`context[]`/`refs[]` |
| 分组 | 陈述类环境内按 `/item` 前缀合并（§2）；`purpose` 由 `env` 映射，归不了的进 `selection_todo.json` |
| 角色 | 句首触发词表；命中不了的记 `other`，不猜 |
| 引用 | `ref_target` → 单元 id 索引；命中单元则 `kind: unit, resolved: true`，否则 `resolved: false` |
| 账本 | `select:no-purpose`、`select:no-role`、`select:ref-unresolved`；不阻塞切分层退出码 |
| 模型 | **不用**：这一步全部规则可判 |

### 6.2 `tree.py`：装配逻辑-标注树

| 步 | 做什么 | 规则 | 规则判不了时 |
|--:|:--|:--|:--|
| 1 | 句子角色 → `premises` / 结论 | 触发词表 | — |
| 2 | 分支结构 | `/item` 前缀 + 标签 | — |
| 3 | 连接词与蕴含/等价形态 | 调研 §2.2、§2.4 的 C2–C11、E1–E5 | 模型机械拆分 |
| 4 | 量词与辖域 | 调研 §2.3 的 Q1–Q11 | **模型机械拆分**（7.2% 的多量词句） |
| 5 | 公式/谓词落成叶子 | 占位符 + `role` | — |
| 6 | 歧义与存疑进标注层 | 固定优先级表 | — |
| 7 | **忠实性门** | 固定检查点（下） | 不过就记账、进待办 |

模型调用的约束（§0）：固定提示词、温度 0、答案只能是若干**节点类型 + 文字区间**、按输入哈希缓存。
模型的输出只决定"怎么拆"，叶子上的文字和公式必须是原句里的原样片段，检查点 3 会验。

**忠实性门的检查点**（第一版）：

1. 根下至少有一个结论；`implies` 的 `premises` 非空；
2. 分支数等于原命题的条目数；
3. 每个叶子的 `src` 能在 `sentences.jsonl` 里定位，且叶子文字是原句的子串；
4. 每个 `slot` 的 `id` 在 `formulas.json` 里存在，`latex` 与 `expanded` 一致；
5. `forall`/`exists` 的 `binds` 都在其子树里出现；
6. 原命题里的每个 `MATHn` 都在树里出现恰好一次（不丢、不重）；
7. `ref` 叶子的 `resolved` 为假时，`annotations` 里有对应条目。

---

## 7. 验收口径

**选句层**

| 指标 | 怎么算 |
|:--|:--|
| 命题分组正确率 | 与标准集比：条目是否并回、跨命题是否误合并 |
| 句子召回 / 精确率 | 标准集里"该带"的句子被带上的比例 / 带上的句子里"该带"的比例 |

**树层**

| 指标 | 怎么算 |
|:--|:--|
| 树正确率 | 与标准集的树比：精确匹配率 + 树编辑距离均值，两个口径都报 |
| 确定性 | 同一篇跑两次（含模型那一步，第二次走缓存），`trees/*.jsonl` **逐字节相同** |
| 可追溯 | 每个节点的 `src` 能定位；目标 100% |
| 忠实性门 | 在标准集里人为改坏的树上，被门挡下的比例 |
| 叶子角色 | `slot.role` 与标准集一致的比例（§4.3 已看到机械角色会错） |

**覆盖率**：100 篇样本上，需要模型才能拆的句子占比；从 12.5% 往下压，模型那部分单独报。

---

## 8. 顺序与依赖

| 步 | 做什么 | 依赖 | 量级 |
|--:|:--|:--|:--|
| 0 | 把 §2 的 10 条规则补回 `SELECTION-SURVEY.md` | — | 很小 |
| 1 | `selection.py`：命题分组、`purpose` 映射、角色、引用、账本 | — | 中 |
| 2 | 建树标准集：150 个命题，规则预填 + 人工修正 | 1 | 中（要人标） |
| 3 | `tree.py` 第一版：步骤 1、2、5 + 忠实性门 | 1、2 | 中 |
| 4 | 连接词与量词：先规则（步骤 3、4） | 3 | 中 |
| 5 | 规则判不了的交给模型：提示词、闭集、缓存、确定性探针 | 4 | 中 |
| 6 | 公式标签进 `formulas.json`（`OPEN.md` §1.9），补全规则 7 | — | 小 |
| 7 | 叶子角色：接 `roles.py` 的结果，量与标准集的一致率 | 3 | 小 |
| 8 | 补三个句型（C12/H10/C5b），压低需要模型的比例 | 4 | 小 |

树对了之后才轮到开题 4.2 的跨侧比对。

---

## 9. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| 开题书《形式化保真度自动判定》 | 4.1 是本文范围；4.2 的五个分项决定 §4.2 的节点类型；表 2 的"确定性"、3.2.4 的"模型只做机械分拆"是约束。语料以本文为准（只用 `newarticle/`） |
| `SELECTION-SURVEY.md` | 调研正文；§2 的规则应补回该文 |
| `OPEN.md` §1.9 | 标签：单元那一半可用，公式那一半仍缺（§3、§4.3） |
| `roles.py` / `judgements_roles.json` | 叶子 `role` 的第二意见与人工答案（§4.3 第 2 点） |
| `DEPCCG-STATUS.md` | 解析树可作为第 4 步量词辖域的另一个信号；它的 B 方案（公式角色进树）与本文的叶子角色同源 |
| `GAPS.md` | 账本口径；`select:*`、`tree:*` 按那里登记 |

---

## 10. 核对时发现的问题

**(a) 1512.07573 整篇切不出来**：`newarticle/1512.07573/main.tex` 只得到 1 句 / 1 条公式，
`content_todo.json` 里是 `kind: tex_execution, reason: unread_setup_include`。preamble 的
`\input{txdtools}` 在语料里没有对应文件，`conditionals.py:757` 因此整篇保留。整篇 pending 的论文没有句子可建树。
语料里主文件含 `\input`/`\include` 的论文很多，需要量一下其中多少篇因此整篇 pending。

**(b) 公式标签没进 `formulas.json`**——**2026-11-25 已修**（作者 `6712f7c`）。现在
`\begin{equation}\label{eq:x}` 的 display 记录 `label` 是 `eq:x`，规则 7 的公式那一半可以做了。
§4.3 的例子里 `REF139 → \label{Gad}` 现在能解析到那条 `align`。

**(c) 机械角色会错**：§4.3 的 `MATH263`（命名被判成约束）、`MATH273`（范围限定被判成命题）。
叶子 `role` 不能直接当真值用。
