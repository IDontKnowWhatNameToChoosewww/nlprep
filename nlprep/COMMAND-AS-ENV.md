# 裸命令当环境用：`\step` 这一类

2026-11-19。由一个具体错判写起：`danmark.tex` 里的 `\step` 被模型判成 `ignore`（删掉命令），
而论文自己声明了它是什么。**这不是“结构枚举可以省略”，是单元边界被省掉了。**

> **本次修订（审计后）**：① 数量从“34 处”改为实测的 **16 处**，`name_ignore:step: 32` 是统计
> 翻倍，见 §7；② “名字层的答案会抢先”**不成立**，顺序是 `_envs` 在前，见 §3；
> ③ 原“落地第 1 步”**达不到它自己的验收标准**——按它实现后句子数、单元数、`env` 分布全不变，
> `env` 是 `step` 的句子仍是 0 条，见 §5；④ 新增两条可选方案，其中 A 不提嵌套、当天可做。

---

## 1. 现象

论文里这样写（`danmark.tex`，**16 处**，全部在 `\begin{proof}` 内）：

```latex
\step First, we have a factorization category …
\step Next, let us prove that …
```

`\step` 是**裸命令**，不是 `\begin{step}…\end{step}`——全文 `\begin{step}` / `\end{step}` 各 0 次。
第 78–79 行写着它的权威：

```latex
\newcounter{steps}[thm]
\newtheorem{step}[steps]{Step}
```

LaTeX 的 `\newtheorem{X}{…}` 同时定义 `\X` 作为这个单元的**开始命令**——`\begin{X}` 调用的
就是 `\X`。所以 `\step` 等价于“开启一个 Step 编号块”，不是排版开关。作者省掉了配对的
`\end{step}`，这在 LaTeX 里是常见写法（留下一个不闭合的 trivlist，排版仍可读）。

实测环境链：16 处 `\step` 的上一层**全是** `('document', 'proof')`。这一点在 §5 里是关键。

---

## 2. 现在发生了什么

| 环节 | 实测 |
|:--|:--|
| 声明读到了吗 | **读到了**：`theorem_envs` 27 个环境里含 `step`；`read_theorem_decls` 对 `\newtheorem{step}[steps]{Step}`、`\newtheorem{step}{Step}`、`\newtheorem{lem}[thm]{Lemma}` 三种写法都能读出 |
| 裸命令走的是哪条路 | 名字表（`_apply_names`），不是环境识别 |
| 谁给的答案 | 模型：`data/name_answers.json` → `papers.danmark.step = {action: ignore, note: "Likely a structural or enumeration command…"}` |
| 后果 | `name_ignore:step: 16`（§7 的翻倍已修，现在报的是真值；修前报 32）；正文没丢字，但**单元边界和 `env` 标签没了** |

`ignore` 的语义是“只删命令、保留后面文字”，所以看起来无害：`\step First, we have …` 变成
`First, we have …`。丢的是两样东西：

1. `\step` 会印出来的编号标题（“Step N.”）——标题按设计本来就会丢，**可以接受**；
2. **单元边界**——后面这段本该是一个 `statement{step}` 单元，现在并进了周围的 `proof`。
   实测：这 16 段的句子 `env` 是 `proof`，unit 是 `proof#N`，和周围的证明正文没有区别。
   下游拿不到“这是第几步”。

---

## 3. 为什么算判错

按 `LLM-SCOPE.md` 的顺序：**有权威来源 → 代码；没有才问模型**。`\step` 有权威（`\newtheorem`
声明，normalize 已经读进 `theorem_envs`），却落进了名字层——等于把确定的事情丢了。

**但上一版说“名字层的答案会抢先：`_apply_names` 先删掉 `\step`，后面任何‘把它当环境’的规则
都碰不到它了”——这一条不成立。** 实测顺序是：

```
_run: … _drop_bare(720) … _envs(728) → _commands(729，其末尾 2114 行才调用 _apply_names) → _tidy
```

`_envs` 在 `_apply_names` **之前**。所以那个 `ignore` 答案不会挡住任何环境规则。

现在没被当成环境的真正原因是：**没有任何代码把裸 `\X` 和 `theorem_envs` 比对过**。
`theorem_envs` 只用在 `\begin{X}` 那一支（`normalize.py` 的 `_transform` 里）。
`step` 不在 `env_classes.json` 里（它在 `theorem_envs`，是运行时读的），也不在任何命令表里，
所以 `\step` 就是一段没有归属的正文。

`papers.danmark.step` 那条答案**仍然要删**——它本身是错的（见 §5 第 2 步）——但理由不是“抢先”。

---

## 4. 通用的两类方向

`ENV-HANDLING.md` 的规则 2 处理了**一个方向**，本文是**反方向**：

| 方向 | 写法 | 判据 | 现在 |
|:--|:--|:--|:--|
| 环境名当命令 | `\begin{section}{T}` | `section` 是命令 | **已实现**：改写成 `\section{T}`，标题进 `section` 字段（2026-11-19 实测通过） |
| **命令当环境** | `\step …`、`\claim …` | `X` 是声明的定理类（`\newtheorem`） | **未实现**（本文） |
| 都不是 | `\hollowslash` | 无权威可查 | 名字层 → 模型（正确） |

判定表（按顺序）：

1. `X` 在 `theorem_envs`（`\newtheorem` 声明过）→ **单元开始**；
2. `X` 是分节命令（`section` 一族）→ 标题（已实现）；
3. `X` 在 TeX/答案里是 `allow/ignore/unwrap` → 按表；
4. 都没有 → 名字层。

**规模（201 篇抽样，`--step 28`）**：把声明的定理环境当裸命令用的只有 **6 篇、19 处**：

| 论文 | 名字 | 处数 | 声明 | 带参数组 |
|:--|:--|--:|:--|:--|
| 1409.0501 | `\example` | 5 | `\newtheorem{example}` | 否 |
| 1906.11723 | `\examples` / `\remark` | 2 / 2 | `\newtheorem` | 否 |
| 2111.02320、2301.01196 | `\innercustomthm` | 1 / 1 | `\newtheorem` | 否 |
| 2112.14562 | `\conj` | 1 | `\newtheorem` | 否 |

**5 篇、12 处**（复核后）。原表里的 `2011.07716 \defn`（5 处）**不属这一类**：源文件里查不到
`\newtheorem{defn}`，也查不到任何 `\newcommand`/`\def`/`\NewDocumentCommand` 定义，而且它
**带一个参数组**（`\defn{$\gp$-algebra over $R$}`），是"格式化命令"不是"环境当命令"。
它的定义可能在我们没有的 `.sty`/`\input` 里——那属于名字层，不是本文。

加上 `danmark` 的 16 处，全语料量级约**百次以内**。这一类是真的，但**优先级低**：它不该单独立一篇
方向文档，应并入“裸命令当环境”这条规则，按 §5 的 A 方案低成本落地。

---

## 5. 落地：原方案为什么不够，以及两条走得通的

### 5.1 原第 1 步实测达不到验收标准

原规则：“`\X` 且 `X ∈ theorem_envs` → `\begin{statement}{X}`；到下一个 `\X`、`\end{X}` 或
**段落结束时**补 `\end{statement}`”。

我在 `/tmp` 的副本上按这条规则改写了 `danmark.tex`（每个 `\step` 到下一个 `\step` 或
`\end{proof}` 包成 `statement{step}`），跑完整条管线：

| 指标 | 基线 | 包成 `statement{step}` |
|:--|--:|--:|
| normalized 里的 `\begin{statement}` | 109 | **125**（16 个新块确实进去了） |
| 句子数 | 1,366 | **1,366** |
| 单元数 | 630 | **630** |
| `env` 分布 | prose 872 / proof 297 / remark 66 / item 35 … | **完全不变** |
| `env` 是 `step` 的句子 | 0 | **0** |

原因：**`latex2nl` 不支持嵌套 `statement`**。最小输入 `theorem` 里套 `lemma`：

```
\begin{statement}{theorem} Outer. \begin{statement}{lemma} Inner. \end{statement} Tail. \end{statement}
→ 三句的 env 全是 theorem，unit 全是 theorem#1
```

内层被压平。而 16 处 `\step` **全部**在 `\begin{proof}` 内，所以全部被压平。

换成用 `list` 包（`\begin{list}{enumerate}\item …`）：句子 1,365、单元 638，`env` 仍是 `proof`，
也没有 `step`。两条路都得先动单元模型。

### 5.2 原第 1 步的收尾条件还会把一步拆散

“到段落结束就补 `\end{statement}`”不可用：相邻 `\step` 之间的跨度里有 **2–280 个空行段落**
（最少 2 个，常见 4–6 个；最长的一个跨度 68,622 字符、280 段）。按段落收尾，16 步会变成几十块，
单元反而更碎。

收尾条件应是：**下一个 `\step`、`\end{step}`，或外层环境结束**。

### 5.3 A 方案（**已实现，2026-11-19**，不动嵌套）

把 `\step` 记成 **proof 内部的分段标记**，不冒充定理类单元：

- 在 `_envs` 处理单元体时，遇到 `\X`（`X ∈ theorem_envs`）就在规范化文本里留下一个标记
  （例如 `\begin{part}{step}`，或复用现有 `list` 的 item 机制但不改 `env`）；
- `latex2nl` 把标记变成句子的 `parts`/`step` 序号字段，`env` 仍是 `proof`，`unit` 仍是 `proof#N`；
- 下游拿到“这是第 3 步”，且证明的完整性没有被切成 16 个假命题。

代价：不产生 `statement{step}`，`RULES.md` 的 25 种 `statement_kinds` 不用动。
这条能立刻回答“这是第几步”，而且不需要先改单元模型。

**实现与实测**：

| 位置 | 做什么 |
|:--|:--|
| `normalize._part_markers` | 在 `_commands` 之前（即在名字表之前）把裸 `\X`（`X ∈ theorem_envs`，不含 `*` 与 `proof`/`document`）换成 `\partmarker{X}`；计数 `part_marker:X` |
| `latex2nl.PART_MARKER_RE` | 把标记换成私有区哨兵 `\ue000X\ue001`，其他 pass 看不到 |
| `latex2nl._process_unit` | 按哨兵切段，段号从 1 起（每个 unit 各自计数），句子写 `part: {kind, index}` |
| `Sentence.part` | 序列化时**没有就不写**（不是 `null`），`sentences.txt`/`tok` 不变 |

`danmark` 实测：

```
normalize-stats.json   stats.part_marker:step = 16
normalized.tex          \partmarker{step} 16 处
sentences.jsonl         1,366 句（不变），其中 118 句带 part
                        其 env 全是 proof，unit 7 个，index 1–3（每个证明各自计数）
unknown_commands        none（标记不漏进名字层）
C2 / C14                0 / 0
```

`tests/probe_part.py` 8 条（序号 1/2、`env` 仍是 `proof`、正文不变、标记与标题词都不进句子、
计数 16、proof 外的 `\step` 也成立、danmark 的 118 句与 index 3、没有句子提到标记）。
`run_all` **25/25**。

### 5.4 B 方案（正确但要先改单元模型）

让 `latex2nl` 支持嵌套单元：内层 `statement` 有自己的 `unit` 与 `env`，父单元记 `sub_units`。
之后再按原规则包 `statement{step}`，验收标准（句子 `env` 是 `step`）才有意义。

代价：单元编号规则要改（现在是 `thm:main`、`proof#N` 这类扁平 id），所有依赖 `unit` 的下游
（`roles.py` 的锚定窗口、`GAPS.md` 的账本）都要跟着看一遍。

### 5.5 无论哪条方案都要做的

1. **删掉 `data/name_answers.json` 的 `papers.danmark.step`**（答案是 `ignore`，错的）。
   理由不是“抢先”，而是它本身就是错的：`\step` 有权威来源，不该问模型。
2. **`step` 要不要进 `statement_kinds`**：现在 25 种里没有 `step`。实测 `\begin{statement}{step}`
   能跑，kind 原样带到 `env` 字段，所以扩表不会崩；但这是一次词表扩充（25 → 26），
   得写明语义：论文用 `\newtheorem` 声明了它，按“论文声明即权威”可以进。
   若选 A 方案，则**不需要**扩表。

---

## 6. 探针与验收（按 A 方案）

| 检查 | 期望 |
|:--|:--|
| 探针（**看结果，不看规范化文本**）：`\begin{statement}{proof} \step A. More. \step B. \end{statement}` | 两段的 `parts`/`step` 是 1 与 2，`env` 都是 `proof`；修之前两句没有 step 标记 |
| 探针：`\step` 在 proof 外 | 记进账本（这一类现在没有出处） |
| `stats` | `name_ignore:step` 归零（且 §7 的翻倍修好后数字是真值） |
| 句子数 / 单元数 | **不变**（1,366 / 630）。上一版写“句数上升”与实测冲突：包成 statement 也不会上升 |
| `env` 标签 | 仍是 `proof`（A 方案）；若走 B 方案才应变成 `step` |
| 账本 | 出现 `kind: part_marker:step`，数量 16 |
| C2 / C14 | 仍是 0 |
| 保真门 | rc 0 |

**关键**：上一版的探针是“`\step A. More.` → 一个 `statement{step}` 单元”，它只检查 normalized
文本，实现后会变绿，而真正的单元在下一层并不存在——这正是这个项目反复踩的“看起来修好了”。
探针必须查 `sentences.jsonl` 的 `env`/`unit`（或 A 方案的 `step` 字段）。

---

## 7. 顺带查出的缺陷：`name_ignore:*` 统计翻倍

`normalize.py:2277`：

```python
out.append(" ")
pos = end
# …
k = len(out) - 1
```

循环里每次匹配往 `out` 追加**两**段（匹配前的文本、一个空格），循环后追加一段，
所以 N 次匹配得到 `len(out) = 2N + 1`，`k = 2N`。

最小输入：一个 `\step` 删一次，报 `name_ignore:step = 2`；同一句里两个 `\step`，报 4。
`danmark` 的 16 处报 32——这就是上一版“34 处 / 32 处”的来源。

影响：**所有引用 `name_ignore:*` 的数字都要除以 2**。已见于 `GAPS.md`、`AUDIT.md` 转述的
（`cr` 159、`uppercase 106`、`setbox` 55 等）。

**已修（2026-11-19）**：`_apply_names` 改为每次匹配 `count += 1`，`self.stats[...] += count`。
修后 `danmark` 报 `name_ignore:step: 16`（修前 32），与源码的 16 处吻合。此前引用过的
翻倍数字按 ÷2 读。

---

## 7.1 复核记录（2026-11-19，逐条核）

| 文档的说法 | 怎么核 | 结论 |
|:--|:--|:--|
| 16 处 `\step`，全在 `\begin{proof}` 内 | 源码计数 + 证明区间求交 | **对**：16 / 16 |
| `\begin{step}` / `\end{step}` 各 0 | 计数 | **对** |
| `\newtheorem{step}{Step}` 定义 `\step` | `pdflatex` + `\meaning\step` | **对**：`\@thm{…}{step}{Step}` |
| 顺序是 `_envs` 在 `_apply_names` 之前 | `_run` 里 `_envs` 3415、`_commands` 3961（末尾调 `_apply_names`） | **对**（上一版"抢先"的说法错） |
| 嵌套 `statement` 被压平 | 最小输入 `statement{theorem}` 套 `statement{lemma}` | **对**：三句全是 `env=theorem`、`unit=theorem#1` |
| `danmark` 规范化里 109 个 `\begin{statement}` | 计数 | **对** |
| §4 规模 6 篇 19 处 | 逐篇查声明与参数组 | **错**：`2011.07716 \defn` 不属此类（未声明、带参数组），应为 **5 篇 12 处** |
| §7 计数翻倍 | 改前 32 / 改后 16 | **对**，且已修 |

---

## 8. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| `ENV-HANDLING.md` | 规则 2 是反方向（`\begin{X}` → `\X`）；本文补上 `\X` → 单元/分段标记 |
| `LLM-SCOPE.md` | 判据来源：权威 → 代码；模型只收没有权威、且答案能从文本推出的题 |
| `GAPS.md` §3.2 | 归在“内容放错位置（代码不自知）”；本文给出这一条的具体症状、实测与修法 |
| `OPEN-PROBLEMS.md` P22 | 同一个名字的来源：正文未知名曾经进不了名字层；现在是“进了名字层，但本不该问” |
