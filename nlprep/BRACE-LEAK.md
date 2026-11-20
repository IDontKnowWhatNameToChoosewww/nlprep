# 裸花括号：54 句的四个真实来源

2026-11-20。由 `SPLIT-AUDIT.md` §5.1 的清单带出来。按 `verify_output` 的 C3（句中含裸花括号）
在 20 篇抽样加 danmark 上全量统计是 **54 句 / 7 篇**；清单里那 14 处只是"同时缺句末标点"的部分。

> **本次修订**：逐条追到源码后，原来三个来源的划分要改。最大的一类（27 句）不是"某个被忽略
> 的名字带了两个组"，而是**论文用 `\@startsection` 重定义了分节命令**，标题因此进不了
> `section` 字段。修法 2（把 `z@` 加进 `PRIMITIVE_EAT`）**方向不对**。另外两条归属也错，
> 见 §5。

---

## 1. 现象（当前 HEAD 实测）

| 输入（`\begin{document}` 内） | 现在的输出 |
|:--|:--|
| `\selectlanguage{english} The text.` | `\selectlanguage{english} The text.` |
| `A title \z@{.5\linespacing}{.5\linespacing} follows.` | `A title {.5 } follows.` |
| `{\unitlength 0.1in $x$} after.` | `{ 0.1in MATH1} after.` |
| `Text {is uniformly bounded.} more.` | `Text {is uniformly bounded.} more.` |

四条都复现了。但前两条的最小输入**不是真实语料的成因**——真实成因见 §2 与 §3。

按论文分布：

| 论文 | 句数 |
|:--|--:|
| 1512.07573 | 23 |
| 1808.01468 | 12 |
| 2011.07716 | 7 |
| 2402.19174 | 7 |
| 1708.05648 | 3 |
| 1504.04132 | 1 |
| 1906.11723 | 1 |

---

## 2. 最大的来源：论文重定义了分节命令（27 句）

1512.07573（`main.tex:198`）与 2011.07716（`lib.sty:297`）都这样写：

```latex
\def\subsection{\@startsection{subsection}{2}%
  \z@{.5\linespacing\@plus.7\linespacing}{.5\linespacing}%
  {\normalfont\bfseries}}
```

宏展开后，`\subsection{标题}` 变成一串 `\@startsection` 的版式参数（层级、缩进、前后间距），
标题排在最后。`\z@` 只是这串参数里的一个。

实测（把上面那段定义放进前言）：

| 输入 | 输出 |
|:--|:--|
| 重定义过的 `\subsection{Background and motivation}` | `{.5 } {Background and motivation} Body text.`，**`section` 字段为空** |
| 同上，带星号 | `{.5 } *{Background and motivation} …` |
| **未**重定义的 `\subsection{…}` | 正确：标题进 `section` 字段，正文是 `Body text.` |

1808.01468 是同一类（`NOS-Ver200312.tex:25`、`27` 的 `\renewcommand\section{\@startsection…}`），
它的 12 句全是 `\subsection` 的标题：

```
*{Acknowledgments.}
{Connected components of MATH1337.}
{Proof of Theorem REF305: part 1.}
{First step in the proof of Theorem REF332.}
```

**规模**：全语料有 **93 篇**用 `\@startsection` 重定义了 section 族命令（`newarticle/*/*.tex`
与 `*.sty` 去重计数）。

**所以修法 2 不对**：把 `z@` 加进 `PRIMITIVE_EAT`、吃掉两个组，只会让 `{.5 }` 消失，
标题组和 `*` 还在，**节标题仍然进不了 `section` 字段**——那是内容错位，不是括号难看。

**正确的修法**：**论文对分节命令的重定义不展开**（或识别 `\@startsection`，取最后一个参数作
标题）。仓库已有同类规则——`_expand_declared_envs` 规则 1 与 `STANDARD_ENVS` 就是"论文重定义
标准名字时不展开"，只是没覆盖到命令。这条修法与"括号"无关，收益比括号本身大：27 句的标题
会回到 `section` 字段。

---

## 3. 其它格式命令与宏展开留下的组（23 句）

| 论文 | 句数 | 机制 | 例 |
|:--|--:|:--|:--|
| 1512.07573 | 15 | `\def\Sdot{{\ensuremath{S_\bullet}}}`（`main.tex:162`）展开后留下双层组 | `… the Waldhausen {S_\bullet}-construction …` |
| 2402.19174 | 7 | `\begin{remark} \rm{…}` 这类格式命令的外层组 | `{Theorem REF69 in the special case …}` |
| 1906.11723 | 1 | `\noindent{\emph{Proof of Theorem \ref{…}}:}` | `{Proof of Theorem REF42:}` |

这一类的共性是：**组是命令或宏带出来的，不是作者写的文字分组**。判据可以机械化——组紧跟在
格式命令（`\rm`、`\em`、`\emph`、`\noindent`）或宏展开之后。

---

## 4. 作者自己写的纯文字组（3 句）

只有 1708.05648 一篇，`main.tex:867`：

```latex
\int_{B_1(0)}F_\lambda (|\nabla u_{x,\lambda}|^2)$ {is uniformly bounded.}
```

作者把一个短语包在花括号里，花括号本身没有语义。3 句，放着无害，可以最后做或进人工表。

---

## 5. 另外两条的归属要更正

| 原判 | 实际 |
|:--|:--|
| `\selectlanguage` "不在任何表里" | 它在 `tex_names.json` 里：`kind: macro`、`class: text`、**`action: allow`**（宏体是一段报错信息）。所以是 **GAPS M2 的同一个缺陷**——`tex_oracle` 对所有宏一律给 `allow`。修法 1（加进 `BARE_ONE`）能立刻见效，但根子在分类。全语料 **44 篇**用到它 |
| `{\unitlength 0.1in …}` 是"某个长度参数漏出" | `\unitlength` 在 `tex_names.json` 里**已经是 `ignore`**。漏出 `0.1in` 是因为它不在 `PRIMITIVE_EAT` 里，**操作数没被吃掉**。而且真实语料里它包着整个 `picture` 环境（1808.01468 的 `QBG-A2.tex:2`，经 `\input` 在第 6065 行引入），normalized 里是 `{ 0.1in\n\begin{diagram}{picture}…`——**那一对外层括号包着整张图**，不是单独成句。全语料 **169 篇**用到 `\unitlength` |

---

## 6. 修法（按收益与风险排序）

| # | 做什么 | 消掉 | 风险 |
|--:|:--|--:|:--|
| 1 | **分节命令的重定义不展开**（或识别 `\@startsection` 取最后一个参数作标题） | 27 句 + 标题归位 | 低。与 `STANDARD_ENVS` 同一套思路；要确认不会连正常的 `\section` 也被跳过 |
| 2 | `\selectlanguage` 加进 `BARE_ONE`；`tex_oracle` 对"宏体是报错/版式"的宏改判 `ignore`（M2） | 1 句 + 同类 | 低 |
| 3 | `unitlength` 加进 `PRIMITIVE_EAT`；**连同包着 `picture` 的外层组一起去掉** | 潜在（本样本 0 句） | 低 |
| 4 | 格式命令引出的组：在 **latex2nl 识别出数学区之后**去掉平衡的纯文字组 | 23 句 | 中。判据是"组里没有数学、没有命令残留"；不能放在 normalize——那时公式还是 `$…$`，含公式的组会被误判 |
| 5 | 作者写的纯文字组（3 句） | 3 句 | 低；也可进人工表 |

**不做**：不做"删掉所有花括号"的全局规则——数学里的 `\{`、`a_{i}`、矩阵分组都靠花括号。

---

## 6.1 已实现（2026-11-20）

| # | 修法 | 落点 | 结果 |
|--:|:--|:--|:--|
| 1 | 分节命令的论文重定义**不读** | `MacroTable._store` + `STANDARD_SECTION_NAMES` | 1512 的 `Background and motivation` 等标题回到 `section` 字段（嵌套形式 `Introduction > …`）；1808 的 12 句标题不再进正文 |
| 2 | `selectlanguage` 丢名字 + 一个组 | `normalize.BARE_ONE` | 1504 的 `\selectlanguage{english}` 消失 |
| 3 | `unitlength` 吃 `=<dimen>` | `normalize.PRIMITIVE_EAT` | `0.1in` 不再漏出 |
| 4 | 纯文字平衡组在**数学抽取之后**去掉 | `latex2nl._strip_text_groups` + 句子级兜底 | `{Theorem …}`、`{is uniformly bounded.}`、`{{S_\bullet}}` 的括号消失 |
| 5 | `\ensuremath` 改成 `$…$` | `normalize._ensuremath_to_math` | 之前它被当普通组展开，`{S_\bullet}` 因此留着括号；现在变成公式 |

**实测**（20 篇 + danmark，13,299 句）：句中有花括号的 **54 → 2**。剩下的 2 句都在 1901.04848：

```
S_1:=\{ \varpi_*(I_W) \mid I_W \in \mathop{\mathrm{Hilb}}\nolimits^2(\widetilde{X}) \}
```

来自论文自定义的 `\Set{…}` 宏（`\left\{…#1\right\}`），展开后没有进入数学模式。这是**另一个缺陷**
（宏体是数学但没被识别成数学），不属于本文三条修法；先记录，不在这里追。

标题归位抽查：1512 的 section 字段 19 个（源码 20 处调用）、2011 10 个（12）、1808 40 个（38）——
差异来自 `.sty`/注释里的调用，以及 `\input` 进来的文件；嵌套标题（`Introduction > Background and
motivation`）正是原先漏进正文的那批。

探针：`tests/probe_brace.py` 7 条（selectlanguage、重定义 `\subsection` 的标题进 `section` 且正文干净、
`\unitlength`、纯文字组、`\ensuremath`），全绿；`run_all` 27/27。

## 7. 验收

| 检查 | 现状 | 期望 |
|:--|--:|--:|
| C3（20 篇 + danmark） | **54 → 2**（见 §6.1；剩 1901.04848 的 `\{`） | 0 或逐条列出 |
| 清单里的 brace-leak | 14 | 0（清单重新生成） |
| **节标题归位** | 1512 / 2011 / 1808 的标题都进了正文 | 三篇的 `section` 字段数量 == 源码里 `\subsection`/`\section` 的条数 |
| 探针 | — | 五条：§1 的四个输入 + 一条"重定义过的 `\subsection` 标题进 `section` 字段" |
| `verify_output` 硬检查 | danmark 0 | 仍 0 |
| `run_all` | 26 / 26 | 仍绿 |

**C3 = 0 不够。** 第一条修好之后，标题必须真正进 `section` 字段；只让括号消失、标题仍留在正文里，
是把缺陷换了个样子。

---

## 8. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| `SPLIT-AUDIT.md` §5.1 | 本缺陷是在那份清单里发现的；**该节已同步更正**（beamer → 分节命令重定义） |
| `GAPS.md` §3.2 | M2（`tex_oracle` 一律 allow）、M3（原语操作数）、M10（裸组） |
| `RULES.md` | "论文重定义标准名字"的处理规则；本文第 1 条修法要并进去 |
| `ENV-HANDLING.md` | 环境层的组处理；本文只管命令与裸组 |
| `verify_output.py` C3 | 硬闸门：句中有裸花括号 |
