# 逐行通读发现的缺陷

2026-11-17 凌晨，两个子代理逐行读 `normalize.py`（2,241 行）与 `latex2nl.py`（3,531 行），
要求每条都给出**可复现的输入**。这里收录全部条目：已修的、未修的，以及各自怎么验证。

> 这份文件的存在理由：**自测通过不等于没问题**。同一批代码在 `--self-test` 全绿、
> 不动点全绿、保真检查全绿的情况下，仍然有 30 余处可复现缺陷。凡是"读出来"的，
> 都带触发输入；凡是"测出来"的，都带数字。

## 一、已修（`c479f7f`）

| # | 文件 | 缺陷 | 触发 | 修法 |
|--:|:--|:--|:--|:--|
| 1 | normalize | 定义吞掉下一个命令 | `\newcommand{\R}{x}` + `\section{Intro} Text.` → 只剩 `Text.` | 按声明种类收参数：两组，或一个名字 |
| 2 | normalize | `BARE_ONE` 收三组 | `{\color{red}{Main Theorem}}` → `{ }` | 一组 |
| 3 | normalize | 裸 bibliography 留 `\end` | `\thebibliography{9}…\end{thebibliography} Tail.` | 切除点用 `end.end()` |
| 4 | normalize | `\newif\if@x` 留 `@x` | `\newif\if@submit` → `@submit` | 按名字类声明处理（允许 `@`） |
| 5 | normalize | 间距命令吃后面的组 | `$a \!{+} b$` → `$a b$` | 移入 `NO_ARG_DROP`，`limit=0` |
| 6 | normalize | `\ifnum` 只删测试的一半 | `\ifnum\mathgroup=\symbold A\else B\fi` → `A\else B\fi` | 整条条件丢弃，保留第一分支；`resolve_conditionals` 补跳测试表达式 |
| 7 | latex2nl | 未闭合 DROP 环境删掉后文 | `Before.\begin{figure}…` → 只有 `Before.` | 只删标记 |
| 8 | latex2nl | 列表前引导句被丢 | 定理里 `Before list.\begin{enumerate}…` → `Before list.` 消失 | 引导句回到 items 之前 |
| 9 | latex2nl | `\href` 丢链接文字 | `\href{url}{Theorem 3}` → `url{Theorem 3}` | 保留第二个参数 |

**验证**：20 篇 +258 条真句子（逐条能在原文找到）、−4 条垃圾句子、公式 +593（跟着恢复的句子走）、
保真检查 0 数字丢失 / 0 命令丢失 / 0 悬空引用、五套自测全绿。

## 二、未修（已复现，按严重度）

### 内容丢失 / 结构错乱

| # | 文件 | 缺陷 | 触发 | 现象 |
|--:|:--|:--|:--|:--|
| 10 | latex2nl | 未闭合的 unit 环境导致**前面的正文重复一遍** | `First. Second.\n\begin{lemma}\nUnclosed…` | 4 句，后两句是前两句的副本（`_units_in_chunk` 未推进 `cursor`） |
| 11 | latex2nl | 未闭合的 `$$` 放弃整段扫描 | `We have $$x=1 and $y$ here.` | 0 条公式，句子保留裸 LaTeX |
| 12 | latex2nl | 未闭合的 display 环境变正文 | `We have\n\begin{equation}\mathfrak{F}=1` | 句子含 `\mathfrak`，无记录、无提示 |
| 13 | latex2nl | `\newcommand*` / `\def` / `\let` / `\newenvironment` 等不在 `META_CMDS` | `\def\foo{bar}` | 正文出现 `\def bar{bar}` |
| 14 | latex2nl | 相邻占位符粘连 | `See \ref{a}\ref{b} here.` | 文本 `REF1REF2`，`formulas` 为空，两条 REF 记录失联 |
| 15 | latex2nl | 只有公式的句子被删，公式成孤儿 | `$A$, $B$, $C$.` | 0 句、3 条公式，无处记录 |
| 16 | latex2nl | 句首大写字母 + 句号的句界被 initials 规则吞掉 | `We denote the set by A. This set is open.` | 合成一句，且不进 `sentence_todo` |
| 17 | normalize | 未闭合图环境吞到**最后一个** `\end{...}` | 缺 `\end` 的 `tikzpicture` + 后文 | 中间正文变成图的一部分 |
| 18 | normalize | 嵌套图输出控制字符 | `\begin{tikzpicture}\xymatrix{…}\end{tikzpicture}` | 输出 `\x02DIAG0\x02` |
| 19 | normalize | `$$` 误配相邻行内公式 | `$a$$b$$c$` | `$a` + display + `c$` |

### 语义 / 分类

| # | 文件 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 20 | latex2nl | 单项 `\text{…}` 被升成算子且不进 slot 队列 | `$x \text{so} y$` → `\operatorname{so}` |
| 21 | latex2nl | `\big(` 不计深度 | `$P\big(x\big)=0$` → `term`，而 `$P(x)=0$` → `proposition` |
| 22 | latex2nl | 括号不计深度 | `$f(x,y,z)$` → `sequence`（与 `f\left(…\right)` 不一致） |
| 23 | latex2nl | `count_top_level(body, "\\ldots")` 永远为 0 | `$a_1 \ldots a_n$` 被判 `term` |
| 24 | latex2nl | `\ifcase` 无 `\or` 分隔 | 三个分支全保留，粘着字面 `\or` |
| 25 | latex2nl | `\ifodd` 测试不跳（`if False` 死代码） | `\ifodd\count0 A\else B\fi` → `\count0 A` |
| 26 | latex2nl | 句子里的 `\tag` 先被丢，`_hoist` 拿不到 | `\begin{equation}\tag{3}x=1\end{equation}` → 无 tag |
| 27 | normalize | 按篇答案未清除全局答案 | 全局 `ignore` + 按篇 `allow` → 名字仍被删（当前数据无冲突，潜在） |

### 小项
- `TRAILING_PUNCT_RE` 只认 `[.,;]`，display 以 `?`/`!`/`:` 结尾时标点丢失；
- `\begin{dcases}` 未按分段函数处理；
- `[[ math ]]` 式的 `$…$` 留在 display 里会原样进 `expanded`；
- `_clean_heading` 不清数学，标题里保留 `The $k$-th case`；
- `\paragraph{Run-in.}` 被当标题，正文离开句子流；
- `title = "proof of " + last_claim` 用的是 uid，出现 `proof of lemma#1`；
- `words = len(toks)` 把标点算作词，`too_long_for_spring` 提前触发；
- `\let\a=a` 留下 `a`；
- `\\%` 被当转义百分号，`%` 后的注释保留；
- `formulas.json` 不按文档顺序（同一单元里 REF 全在 MATH 前）；
- `\item[{...}]` 的列表标签渲染成 `[MATH413]`。

## 三、怎么继续

1. 每修一条，先写触发输入的探针，再改代码，再跑 20 篇 diff（新增句子逐条对原文）；
2. 优先 10–19（内容丢失/错乱），其次 20–27（语义），小项按出现频率；
3. 修完一批，回来把这张表的状态改掉，并在 `HANDOVER.md` §9 记一笔。
