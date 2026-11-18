# 现在还有哪些问题

2026-11-18。本文只做一件事：把这一轮实测暴露出来的问题按**修法**分组列清楚，每条带证据和
归属。已有的缺陷台账在 `AUDIT.md`，开放的决定在 `DECISIONS.md` D9–D11，本文不重复它们，
只把新出现的、以及被这轮实测重新定性过的列出来。

判据沿用 `DESIGN.md` 与 `LLM-SCOPE.md`：**封闭的归代码，开放的归模型，没有正确答案的归人**；
删东西之前先问"删掉会不会删掉内容"。

> **本版按 `OPEN-PROBLEMS-review.md` 修订**：撤回"第一个参数是尺寸就整条丢弃"的宽规则
> （它会删掉 `\hollowslash` 这个画出来的运算符），补上 `\hollowslash`（宏体只是画图，不展开）、
> `\notequiv`（真名字题）、答案抽检记录，以及"补 `paper` 字段之前模型答案不进全局表"的前置约束。

图例：**未修** / **待决定**。

---

## 1. 容器层：画图内容漏进公式

| # | 问题 | 证据 | 归属 |
|:--|:--|:--|:--|
| P1 | ~~显示数学里的画图块不透明失效~~ **已修**（根因是 P18，不是容器） | `1512.07573` 的 5 条 `\htext` 公式：修后 **0 条**；公式 1,620 → 1,614 | 容器 |
| P2 | ~~`grid` 容器泄漏~~ **已修** | 根因在 lexicon：表格式环境的**种类参数**（`{bmatrix}`）被当字母读成 `b · m` … `x · 0`，`&`/`\\` 又被当并置。现在种类参数跳过、单元格照扫、行/格边界是屏障 | 容器 |
| P3 | ~~画图环境的认领不全~~ **已修**（随 P18） | 20 篇未知命令 **14 → 9**，10 个 texdraw 命令全部消失（它们只在 `\twoforests` 这类画图宏展开后才出现） | 容器 |
| P18 | ~~宏体只是画图时仍被展开~~ **已修** | `selecta.tex:98` `\newcommand\hollowslash{…\stackengine…}`，用在 `\stHig(…)\hollowslash Z_G`（936–938 行）；修后 normalized 里 `\hollowslash` **4 次**，open 构造 69 → **64**，5 条假构造消失，它本身进名字层 | 宏表 |
| P19 | ~~`\newcommand\name{…}`（名字不带括号）没被删掉~~ **已修** | 修 P18 时暴露：旧的删除逻辑只认 `\newcommand{\name}{…}`，不带括号的定义体留在正文里当散文 | normalize |

**根因**：normalize 已把 `texdraw`/`xypic`/`pspicture` 等映射成 `diagram`（`normalize.py:530`），
但画图块**嵌在 `\begin{eqnarray}`/`$$` 里**时块边界没被完整吃掉；反过来，**宏表把一个
画图宏展开了**，把 `\stackengine`/`\rule`/`\kern` 当数学内容送进下游。

**修法**：

1. 显示数学内的画图块整块不透明；`diagram` 里 `\htext{...$x$}` 的标签也不单独成为公式。
2. **宏体只是画图（含 `\setbox`/`\rule`/`\stackengine`/`\kern` 且无可读内容）时不展开**，
   `\hollowslash` 作为不透明名字留在公式里，进名字层待办。

收益：20 篇的 14 个未知命令去掉 10 个；selecta 的 5 条假构造消失。

---

## 2. 命令层：名字表的 `action` 判错

| # | 问题 | 证据 | 归属 |
|:--|:--|:--|:--|
| P4 | 排版命令被标成"保留" | `tex_names.json`：`\rlap`/`\llap`/`\raisebox` = `class: text` + `action: allow`（423 条 allow 且 class=text） | 名字表 |
| P5 | 那 423 条混着四种东西，且没有去处 | 盒子命令 23、字形 32、钩子 26、其余 342；单按 `class` 批量删会把 `\Arrowvert`、`\AA`、`\Breve` 一起删掉 | 名字表 |
| P6 | `\stackengine` 类：装了包也探不出来 | 40 篇 87 个宏包里 **11 个没装**；`stackengine.sty` 在 `~/texmf`，但它依赖的 `listofitems.sty` 没装 | 探针 |
| P7 | `\holwd` 类：宏体内的 `\def` 不收 | `selecta.tex:98` `\def\holwd{3pt}` 写在 `\newcommand\hollowslash` 体内 | normalize |

**`action` 是生成的，不是人写的**：`tex_oracle.py:164` 对所有宏一律给 `allow`。手改
`tex_names.json` 会被下一次 `--build` 冲掉，也违反"不手改 `data/*.json`"的约定。

**修法**：

1. **形状规则只用于全部参数都是尺寸的调用**（纯间距、纯移位）：`\hspace{1em}`、`\vspace{2pt}`、
   `\rule{2pt}{3pt}`、`\kern3pt`。第一个参数是尺寸、后面还有内容参数的（`\raisebox{2pt}{X}`、
   `\stackengine{-.3pt}{/}{…}`）**不丢**，否则会删掉内容。
2. **改判写进 `tex_oracle.classify`，或放一张覆盖表由代码合并**：`\rlap`/`\llap`/`\clap`/
   `\smash`/`\hbox`/`\mbox` → `unwrap`；钩子（`\AtBeginDocument` 等）→ `ignore`。
3. **342 条"其余"先按 body 形状判**（仍是代码、仍是权威）：body 含 `\delimiter` → 定界符；
   body 是 `\protect \X` → 按 `\X` 再查一次；body 是 `\r A` 这类重音 → 符号。判不了的，
   带 `\meaning` 作证据进名字层，由模型从闭集（`allow/font/unwrap/ignore/expand`）里选。
4. **宏体扫描**：`\def\name{...}` 出现在 `\newcommand` 体内时也登记（尺寸/宏），`\holwd` 属此列。
5. 探针只作补充（依赖装不齐，见 P6）。

---

## 3. 未知命令的去向：漏斗没建起来

| # | 问题 | 证据 | 归属 |
|:--|:--|:--|:--|
| P8 | 所有未知命令都进名字层待办 | 20 篇 14 个未知命令全部会进 `pending_names`，包括 10 个 texdraw 画图命令 | 漏斗 |
| P9 | 构造队列里曾有一批收不回的题 | `cmd:\avec` 答 `math`/`layout`/`multiply` 三次都是 `answers applied: 0 … unknown construction 1` | 已修 |

**性质区分**（`LLM-SCOPE.md` §1–§3）：

| 类 | 例子 | 去处 |
|:--|:--|:--|
| 容器内 | `\avec`/`\htext`（texdraw） | **容器**，整块不透明 |
| 权威可查（包/声明） | `\holwd`（`\def`） | **代码**，不问模型 |
| **真名字题** | **`\hollowslash`**（画出来的二元运算符，`\meaning` 只给画图指令）、**`\notequiv`**（论文自定义关系） | **名字层 → LLM** |

`\stackengine` 本身探针答不了（P6），它只出现在 `selecta.tex`；真正的名字是 `\hollowslash`。

**修法**：`unresolved` 进名字层之前先过两道筛（容器内 → 权威表），剩下的才进 `pending.json`。

---

## 4. 答案层：问出去的答案管不住

| # | 问题 | 证据 | 归属 |
|:--|:--|:--|:--|
| P10 | I3 未实现（答案是否被应用） | 只打印不判定；口径要按**语料**：20 篇里 383 条已答 key，出现 342、其中 95 被论文声明盖掉、真正应用 **247**、未命中 7,318 | 机械检查 |
| P11 | 构造答案没有 `paper` 归属 | `judgements.json` 383 条是**全局** key（`x · y`），283 条（74%）在这 20 篇里一次都没出现——可能是别的论文的答案，也可能已失效，无法区分 | 数据结构 |
| P12 | 名字层没有 I2 | `pending.json` 写完不回读；构造/句界/槽三层都有断言 | 机械检查 |
| P13 | 槽角色表是全局的 | selecta 的 2 个短语答完只能写本地副本，否则污染 `data/slot_roles.json` | 数据结构 |

**P11/P13 是闸门，不是后续步骤**：在 `paper` 字段补上之前，模型给出的构造答案与槽角色答案
**一律只留在本地副本**，不写进 `data/` 下的全局表——否则一个泄漏构造（`O · r`）的 `label`
会在模型没看过的论文里生效。

---

## 5. 闸门与复核

| # | 问题 | 证据 | 归属 |
|:--|:--|:--|:--|
| P14 | 未答完是否 rc≠0 未决定 | `D11` 的 A（严格）/ B（分级，建议）/ C（只报告） | 人 |
| P17 | 模型答案没有抽检记录 | `660200d`：槽短语 `triv`（`g^{-1}(triv)`）答成 `operator`，"doubtful"；62 条构造只做了"抽查一致"，没有比例、没有记录 | 人定比例 + 代码留痕 |

P14 与 P17 一起拍板：抽检比例是质量与成本的权衡，但"每批模型答案留抽检记录"本身应成为固定步骤。

---

## 6. 残留的小问题

| # | 问题 | 证据 | 处置 |
|:--|:--|:--|:--|
| P20 | 表格里的构造数 | 20 篇 16 篇受影响，构造 150 → 143（selecta）、270 → 245（1808.01468）：去掉的是 `c · a`、`a · s`、`x · 0` 这类种类名碎片，单元格内部的 `a · b`、`e_· (…)` 保留 | 已修随 P2 |
| P15 | 数字命令残留 | 修完 P3 后它是**最大的未知命令**：`\7` 50 次、`\2` 5 次、`\6` 4 次（都在 `2410.11622`），是控制符号不是控制字 | 查解析路径 |
| P16 | selecta 的 5 条垃圾构造 | `O · r`、`U · l`、`l · F`、`p · t`、`S · Z_·` 各 4 次，来自 P18 的展开泄漏；模型答了 `label` | **作废这 5 条答案**；P1–P3、P18 修好后 selecta 重跑再问 |

---

## 6.5 2026-11-18 `danmark.tex` 实测：新发现三条

第一条完整跑通 `sh nlprep/nlprep.sh paper danmark.tex`（252 KB 源码）的论文，主干干净，
但暴露三个问题。

### 跑出来的基线（以后回归对照）

| 指标 | 值 |
|:--|--:|
| 句子 / 公式 | 1,492 / 2,860 |
| 构造 | 102，开放 **0**（29 论文声明 + 73 答案，其中 66 条本次问的） |
| 答案 | 构造 66、槽 2、句界 12 |
| 未知名字 | **none**（`\curvearrowright` 问完写进 `papers.danmark`） |
| 句长 | 中位 12 词，最长 60，>90 词 0 |
| 言语行为 | assertion 1274 / definition 206 / assumption 12 |
| 保真门 | rc 0，孤儿 355 全标记、未标记 0 |
| `unresolved` | 12 —— **不是未答的题**，是 12 条诊断（display 未以标点结尾、句界靠启发式） |

### P21 `\frenchspacing` 漏成一句

```latex
466: \frenchspacing
```

第 466 行的排版声明不在 `BARE_DROP` 里，于是成了整篇的**第一句** `\frenchspacing`。
修法：`frenchspacing`/`nonfrenchspacing` 归入 `BARE_DROP`（间距开关，无内容）。

### P22 正文里的未知名**进不了名字层**

```
outside_vocabulary: {"step": 16}
```

`\step` 全文出现 16 次，**论文没有 `\newcommand{\step}`、TeX 也不定义它**——可能是缺失的
宏包或没读进来的 `\input`。结果 16 句带着 `\step First, …` 这样的前缀。

根因：单篇链的名字层只读 `paper_lexicon.json` 的 `unknown_commands`，那是**公式里**的命令；
`outside_vocabulary` 是 **normalize 层的正文未知名**，两条路没接上。

修法：`run_paper.sh` 组装 `names_todo.json` 时合并这两个来源，答案仍按篇存
（`papers.<id>`）。

### P23 有些角色题模型两次都返回空

```
block danmark|prose#533   1 items, 0 answered   （重试一次仍是 0）
pending: 2 -> role_todo.json
```

`ask_roles` 按块问，模型对个别块返回空/无法解析。现在只重试一次，仍空的留在
`role_todo.json`，不阻塞。要么放宽解析（例如允许按 fid 逐条重问），要么接受它作为"模型拒答"
并在汇总里单列。

### 顺带确认（不是缺陷）

| 现象 | 判断 |
|:--|:--|
| `372 answers name a construction this paper does not have` | `data/judgements.json` 是全局库，本篇没有那些 key，正常 |
| `conflicting groups` 2 组 | 同一引入语组里拿到 `constraint` 与 `proposition` 两种答案；`roles.py` 报出来，不静默选一个 |
| 17 句带 LaTeX | 1 条 `\frenchspacing`（P21）+ 16 条 `\step`（P22） |

---

## 7. 顺序与前置约束

**前置约束（从现在起生效）**：补上 P11 的 `paper` 字段之前，模型答案只留本地副本，不进 `data/`。

| 序 | 做什么 | 一次去掉什么 | 依据 |
|:--|:--|:--|:--|
| 1 | **P1/P2/P3/P18 容器与画图宏** | 20 篇未知命令 14 → 4；5 条带 `\htext` 的公式；5 条假构造；180 条 grid 记录 | 覆盖最大，不动语义 |
| 2 | **P4/P5 名字表改判**（改 `classify` 或覆盖表） | `\rlap` 一族不再活进公式；342 条各有去处 | 表驱动，可枚举 |
| 3 | **P7 宏体内 `\def`** | `\holwd` 类尺寸名 | 静态扫描，不依赖 TeX |
| 4 | **P11 `paper` 字段 → P10 I3 → P13 槽表** | 答案可审计、可判定 | 纯机械 |
| 5 | **P12 名字层 I2** | 名字题目丢失可见 | 现有断言照抄 |
| 6 | **P21 间距开关**、**P22 正文未知名进名字层** | `\frenchspacing` 一句、`\step` 16 处 | 都是一行到几行的改动 |
| 7 | **P14/P17 闸门与抽检** | —（要人定） | D11 |

P6（探针）只在前五步之后作为补充：依赖装不齐，收益最低。

---

## 8. 与已有文档的关系

| 文档 | 内容 |
|:--|:--|
| `AUDIT.md` | 旧缺陷台账（80 已修 / 13 未修，结构性 #20–24、26–28、33–36） |
| `DECISIONS.md` | D9/D10（未测）、D11（闸门，开放） |
| `QUESTION-ROUTING.md` | 什么时候一项变成题目（查表落空） |
| `LLM-SCOPE.md` | 什么可以给模型（权威/机械/语义/策略）+ 分诊负面 |
| `OPEN-PROBLEMS-review.md` | 对本文件的审计：形状规则越界、342 条去处、顺序与缺项 |
| `ENV-HANDLING.md` | 未知环境：全语料规模、为什么不用 TeX/模型、要补的三处 |
| `run_paper.sh` / `nlprep.sh` | 一条命令跑完整链（四类问答题、断点续问、保真门、汇总） |
| 本文 | **这一轮实测暴露的问题清单**，按修法分组 |
