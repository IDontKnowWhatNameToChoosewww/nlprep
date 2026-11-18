# 裸命令当环境用：`\step` 这一类

2026-11-19。由一个具体错判写起：`danmark.tex` 里的 `\step` 被模型判成 `ignore`（删掉命令），
而论文自己声明了它是什么。**这不是"结构枚举可以省略"，是单元边界被省掉了。**

---

## 1. 现象

论文里这样写（`danmark.tex`，34 处）：

```latex
\step First, we have a factorization category …
\step Next, let us prove that …
```

`\step` 是**裸命令**，不是 `\begin{step}…\end{step}`。而第 78–79 行写着它的权威：

```latex
\newcounter{steps}[thm]
\newtheorem{step}[steps]{Step}
```

LaTeX 的 `\newtheorem{step}{Step}` 同时定义 `\step` 作为这个单元的**开始命令**——`\begin{step}`
调用的就是它。所以 `\step` 等价于"开启一个 Step 编号块"，不是排版开关。

---

## 2. 现在发生了什么

| 环节 | 实测 |
|:--|:--|
| 声明读到了吗 | **读到了**：`theorem_envs` 含 `step`（`['step']`） |
| 裸命令走的是哪条路 | 名字表（`_apply_names`），不是环境识别 |
| 谁给的答案 | 模型：`data/name_answers.json` → `papers.danmark.step = {action: ignore, note: "Likely a structural or enumeration command…"}` |
| 后果 | `name_ignore:step: 32`——32 处 `\step` 被删；正文没丢字，但**单元边界和 `env` 标签没了** |

`ignore` 的语义是"只删命令、保留后面文字"，所以看起来无害：`\step First, we have …` 变成
`First, we have …`。丢的是两样东西：

1. `\step` 会印出来的编号标题（"Step N."）——标题按设计本来就会丢，**可以接受**；
2. **单元边界**——后面这段本该是一个 `statement{step}` 单元，现在并进了周围散文。这一条
   不可接受：下游拿不到"这是第几步"，句子数也会随之少算。

---

## 3. 为什么算判错

按 `LLM-SCOPE.md` 的顺序：**有权威来源 → 代码；没有才问模型**。`\step` 有权威（`\newtheorem`
声明，normalize 已经读进 `theorem_envs`），却落进了名字层——等于把确定的事情丢了。

而且名字层的答案会**抢先**：`papers.danmark.step` 一旦存在，`_apply_names` 先删掉 `\step`，
后面任何"把它当环境"的规则都碰不到它了。

---

## 4. 通用的两类方向

`ENV-HANDLING.md` 的规则 2 处理了**一个方向**，本文是**反方向**：

| 方向 | 写法 | 判据 | 现在 |
|:--|:--|:--|:--|
| 环境名当命令 | `\begin{section}{T}` | `section` 是命令 | **已实现**：改写成 `\section{T}`，标题进 `section` 字段 |
| **命令当环境** | `\step …`、`\claim …` | `step` 是声明的定理类（`\newtheorem`） | **未实现**（本文） |
| 都不是 | `\hollowslash` | 无权威可查 | 名字层 → 模型（正确） |

判定表（按顺序）：

1. `X` 在 `theorem_envs`（`\newtheorem` 声明过）→ **单元开始**：`\begin{statement}{X}`；
2. `X` 是分节命令（`section` 一族）→ 标题（已实现）；
3. `X` 在 TeX/答案里是 `allow/ignore/unwrap` → 按表；
4. 都没有 → 名字层。

---

## 5. 落地四步

| # | 做什么 | 位置 |
|:--|:--|:--|
| 1 | 在**名字应用之前**加规则：`\X` 且 `X ∈ theorem_envs` → `\begin{statement}{X}`；到下一个 `\X`、`\end{X}` 或段落结束时补 `\end{statement}` | `normalize` 的 `_run`，`_apply_names` 之前 |
| 2 | 删掉 `data/name_answers.json` 的 `papers.danmark.step` | 否则名字表抢先删掉命令，规则 1 碰不到 |
| 3 | 探针：`\step A. More.` → 一个 `statement{step}` 单元，正文 `A. More.` 不变 | `tests/probe_envs.py` 或新探针 |
| 4 | 重跑 `danmark`，看 `env_statement:step: 32`、句数、`env` 标签 | `run_paper.sh` |

**验收**：

| 检查 | 期望 |
|:--|:--|
| `stats` | 出现 `env_statement:step: 32`，`name_ignore:step` 归零 |
| 句子 | 32 段各自成句/成单元，句数上升（当前 1,366） |
| `C2` / `C14` | 仍是 **0**（`\step` 不再漏进句子，也不是被忽略） |
| 保真门 | rc 0 |
| 章节标签 | 这些单元的 `env` 是 `step`，不再是 `prose` |

---

## 6. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| `ENV-HANDLING.md` | 规则 2 是反方向（`\begin{X}` → `\X`）；本文补上 `\X` → `\begin{X}` |
| `LLM-SCOPE.md` | 判据来源：权威 → 代码；模型只收没有权威、且答案能从文本推出的题 |
| `GAPS.md` §3.2 | 归在"内容放错位置（代码不自知）"；本文给出这一条的具体症状与修法 |
| `OPEN-PROBLEMS.md` P22 | 同一个名字的来源：正文未知名曾经进不了名字层；现在是"进了名字层，但本不该问" |
