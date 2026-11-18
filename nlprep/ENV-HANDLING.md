# 未知环境怎么处理

2026-11-18。回答两个问题：**现在对未知环境做了什么**，以及**要不要为它建一套规则/队列**。

结论：**不是开放问题**，TeX 和模型都不需要——环境的含义都有权威来源：环境表、论文自己的
`\newtheorem`/`\newenvironment` 声明，以及 TeX 自己的一条语义（`\begin{X}` 就是执行 `\X`）。
但现在的默认策略“保留 → 拆壳 → 计数”**并不无害**：数学环境被拆壳后公式变成正文，行内环境
被拆壳后一句话被切成三句。要补的是五处，第一处就是这个。

> **本次修订**：上一版的规模是在**源码**里数 `\begin{X}`，没扣掉 normalize 已经处理掉的
> （图里的 `scope`、声明展开的环境），所以头部名单和“51%”都量错了对象；“`\newenvironment`
> 现在没用上”不对；“拆壳时丢掉第一个参数”会删掉内容；selecta 的验收目标也定错了。
> 以下按 normalize **之后**的实测重写。

---

## 1. 现在做了什么

| 位置 | 处理 | 计数 |
|:--|:--|:--|
| `normalize._expand_declared_envs`（`normalize.py:1142`） | 论文的 `\newenvironment`：begin 代码开了一个环境 → 展开（规则 2）；否则原样保留（规则 3） | `declared_env_kept:X` |
| `normalize._envs`（`normalize.py:1634`） | 表里没有、也没声明成定理的环境**原样保留** `\begin{X}...\end{X}` | `stats["env_unknown:X"]`、`unknown_envs[X]` |
| `latex2nl`（`latex2nl.py:2443-2456`） | **拆壳**：首尾标记各换成一个空行，体保留 | `unwrapped_envs[X]`，打印 `environments unwrapped: …` |

`\newtheorem` 声明的环境走 `read_theorem_decls`，直接成为 `statement`，不会落到未知分支。

---

## 2. 规模：normalize 之后还剩多少

### 2.1 实测（201 篇，`--step 28`）

| 项 | 数值 |
|:--|--:|
| normalize 后仍未知的环境 | **25 个名字、215 次使用、25 篇** |
| 论文自己的 `\newenvironment` 声明 | 64 个，其中 **27 次**落在规则 3（没展开） |

头部（按使用次数）：

| 环境 | 次数 | 是什么 | 该归 |
|:--|--:|:--|:--|
| `forest` | 61 | 画树（forest 宏包） | `diagram` |
| `scope` | 37 | tikz 的作用域，出现在图外的那部分 | `diagram` |
| `medsize` | 36 | 字号/间距包装 | 包装（拆壳） |
| `subeqn` | 13 | 编号的公式组 | **`display`** |
| `IEEEeqnarray*` | 13 | 多行公式 | **`display`** |
| `clmproof` | 11 | 论文自己声明的“断言的证明”（规则 3） | `statement`（proof） |
| `stepproof` | 6 | 同上 | `statement`（proof） |
| `restatable` | 4 | thmtools 的可复述定理，第一个参数是定理种类 | `statement`（种类取参数） |
| `math` | 3 | LaTeX 的**行内公式**环境 | **行内公式** |
| `pNiceArray` | 3 | nicematrix 的矩阵 | `grid` |

### 2.2 上一版的数字为什么不对

上一版在全语料**源码**里数（8,556 个 `.tex`、2,479 个名字、“前 15 名占 51%”），没有扣掉
normalize 已经处理掉的：

| 环境 | 源码里的使用 | normalize 后仍未知 | 差在哪 |
|:--|--:|--:|:--|
| `scope` | 253 | 37 | 绝大多数在 `tikzpicture` 里，随整张图不透明 |
| `overpic` | 28 | 0 | 已经被认领 |
| `axis`、`multicols`、`frontmatter`、`keyword` | — | 0（这一抽样） | — |

照“51% 的使用”去补表，补到的大多是本来就到不了未知分支的名字，真正的头部（数学环境、
画图环境、规则 3 的证明类）反而漏掉。**补表的名单必须从 `unknown_envs` 出，不能从源码出。**

另：`data/env_classes.json` 里有 **124** 个名字（上一版写 110，可能是“表里有、语料也用到的”，
口径没写清）。

---

## 3. 默认策略的三个问题

### 3.1 数学环境被拆壳，公式变成正文

最小输入跑完整条管线（normalize → latex2nl `--canonical`）：

| 输入 | 现在的输出 |
|:--|:--|
| `Let \begin{math}{\mathcal M}\end{math} be a moduli space.` | **3 句**：`Let` / `{\mathcal M}` / `be a moduli space.`；公式 **0** 条 |
| `We have \begin{IEEEeqnarray*}{rCl} a &=& b+c \end{IEEEeqnarray*} for all $x$.` | `{rCl} a &=& b+c` 成了一句正文 |

数学环境不在表里时，拆壳把公式放进了句子流——这是改数学，不是“保留内容”。

### 3.2 拆壳插空行，行内环境把句子切开

`latex2nl.py:2451-2455` 把首尾标记各换成 `\n\n`，也就是段落分隔。对 `\begin{math}` 这类
行内环境，结果就是上表第一行：一句话被切成三句。拆壳应当只去掉标记，不新增分隔。

### 3.3 参数跟着漏出来，但“删掉第一个参数”不是修法

201 篇加 selecta 里，未知环境后面紧跟花括号参数的有 **27 处、8 种写法**：

| 写法 | 参数是什么 | 删掉会怎样 |
|:--|:--|:--|
| `\begin{pfof}{Theorem~\ref{thm:fol}}` | 证明的是哪个定理 | **丢内容** |
| `\begin{math}{\mathcal M}` | 公式本身 | **丢数学** |
| `\begin{section}{Stability of the Kostant section}`（selecta:1123） | 节标题 | **应当成为节标题**，不是消失 |
| `\begin{restatable}{thm}` | 定理种类 | 应当成为 `statement` 的种类 |
| `\begin{IEEEeqnarray*}{rCl}`、`\begin{pNiceArray}{ccc}` | 列格式 | 可以删（归类后由类处理） |
| `\begin{adjustbox}{width=…}` | 选项 | 可以删 |
| `\begin{title}{…}`、`\begin{author}{…}` | 前言 | 走前言丢弃，本来就对 |

一半不能删。“参数里有数学时保留”是按内容猜，挡不住 `pfof` 和 `section`。

**selecta 现在的实际输出**：`{Stability of the Kostant section} Body text here.`——标题和正文
并成一句，带着花括号，句子的 `section` 字段为空。

---

## 4. 为什么不需要 TeX、也不需要模型

| 方案 | 判断 |
|:--|:--|
| **TeX 展开** | 不需要。`\newtheorem` 已在读；`\newenvironment` 的 begin/end 代码就在源码里，静态读（规则 2 已在做）；宏包环境靠 `env_classes.json`；`\begin{X}` 等于 `\X` 是 TeX 的语义本身，代码直接用。探针在本机还跑不通（`listofitems` 缺失），也不需要它 |
| **模型** | 不需要，**理由是有权威来源**，不是“题少不划算”：环境的含义来自 TeX 语义、宏包文档、论文自己的声明，是封闭问题。规则 3 的 `clmproof`/`stepproof` 也有声明文本可读（begin 里的 `Proof`、end 里的 `\qed`） |
| **单独一套规则/队列** | 不需要。第 5 节的五处改动即可 |

按 `LLM-SCOPE.md` 的顺序：有权威来源 → 代码；环境**不是**“名字题”。

---

## 5. 要补的五处（**已实现**，2026-11-18）

| # | 改什么 | 覆盖（201 篇） | 风险 |
|:--|:--|:--|:--|
| 1 | **补数学环境**：`math` → 行内公式；`IEEEeqnarray`/`IEEEeqnarray*`/`subeqn` → `display`；`pNiceArray` 一族 → `grid` | 32 次，且每次都在把公式变成正文 | 低。归类错的代价是公式被当公式处理，可见可查 |
| 2 | **`\begin{X}` 在 `\X` 是已知命令时改写成 `\X`**（TeX 语义）：`section` → 节标题；`title`/`author` → 前言丢弃；`math` → `\(…\)` | selecta 的节标题；前言环境 | 只对已知命令生效；`\X` 带参数时按它的参数个数取 |
| 3 | **补画图环境**：`forest`、图外的 `scope` → `diagram` | 98 次 | 低 |
| 4 | **规则 3 的声明按代码文字归类**：begin 里有 `Proof`、end 里有 `\qed`/`\square` → `statement{proof}`；`restatable` → `statement`，种类取第一个参数 | `clmproof`、`stepproof`、`pfof`、`customthm`、`Prf`、`restatable` | 中：文字规则要配探针；判不了的仍拆壳，不猜 |
| 5 | **拆壳只去标记**：不插空行；紧跟的花括号**只去括号、保留文字**，不删除 | 其余未知环境 | 低：不删任何字 |

外加一处归一：**带星号的名字未知、基名已知时**，回退到基名（`description*` → `description`）。
基名也未知的（`IEEEeqnarray*`）靠第 1 条。

上一版的“拆壳时丢掉第一个参数（参数里有数学时保留）”**撤回**，由第 2、4、5 条取代。

---

### 5.1 实现之后

| # | 落点 | 结果 |
|:--|:--|:--|
| 1 | `env_classes.json`：`IEEEeqnarray`/`*`/`subeqn`→`display`；nicematrix 一族→`grid`；`forest`→`diagram`（version 3） | 列格式在 display/grid 分支里被吞掉 |
| 2 | `normalize._envs`：`math`→`\(…\)`（去掉外层括号）；`title`/`author`/`date`→丢弃；`section` 一族→`\section{…}`（heading 扫描器接管，成为后续句子的 `section`） | selecta 的标题进 `section` 字段，**正文里 0 次** |
| 3 | `env_classes.json`：`forest`、`scope`（图外的） | — |
| 4 | `_expand_env_uses` 的规则 3：begin 含 `Proof` **或** end 含 `\qed/\square/\blacksquare/\Box` → `statement{proof}`，标题参数取文字不取括号；`restatable` → `statement`，种类取第一参数 | `prooff` 这类不再进未知 |
| 5 | `latex2nl._unwrap_unknown_envs`：只去标记、**不插空行**；紧跟的参数**只去括号、保留文字** | `math` 一句一条公式，`{rCl}` 不再成正文 |

顺带修掉两个旧缺陷：

- `\newtheorem{Def}[theorem]{Definition}` 的声明文本会留下 `{Definition}`——声明吞参数时现在按声明符取个数（`newtheorem` 3 个，`newenvironment` 4 个）；
- paralist 一族（`compactitem`/`compactenum`/`compactdesc`）归入 `list`。

**实测（201 篇，与 §2.1 同一抽样）**：

| 量 | 改前（§2.1） | 改后 |
|:--|--:|--:|
| normalize 后仍未知的环境 | 25 名 / **215 次** | **27 名 / 117 次**（−46%） |
| 规则 3 保留的声明 | 27 次 | 36 次（更多声明被读出后交给第 4 条判） |

剩下的 27 名几乎都是"一篇一个"的论文自定义块，头部是：`prooff` 23、`Def` 13、`fct` 11、`ex` 10、`dfn` 9、`rmk` 9、`customthm` 6、`Th` 6、`prp` 3、`figurehere` 3、`Co` 3、`reptheorem` 2、`footnote` 2、`framed` 2、`obs` 2。它们要么是论文在 `.sty` 里声明的（我们只读 `\newenvironment`/`\newtheorem` 的源文件），要么用了别的声明语法（`\declaretheorem`）——这是下一轮的输入，不是模型题。

---

## 6. 验收

| 检查 | 期望 |
|:--|:--|
| 探针：`Let \begin{math}{\mathcal M}\end{math} be a moduli space.` | **一句**，含 1 条公式 `\mathcal M` |
| 探针：`\begin{IEEEeqnarray*}{rCl} a &=& b+c \end{IEEEeqnarray*}` | 1 条 display，正文里没有 `{rCl}` |
| 探针：`\begin{section}{T} Body. \end{section}` | `Body.` 一句，`section` 字段为 `T` |
| 探针：`\begin{pfof}{Theorem 3} The proof is short. \end{pfof}`（含论文的 `\newenvironment`） | `statement{proof}`，`Theorem 3` 保留为文字，不带花括号 |
| selecta | `Stability of the Kostant section` 成为后续句子的 `section`，不再出现在句子正文里 |
| 201 篇 | `unknown_envs` 25 名 / 215 次 → **27 名 / 117 次**；剩下的逐个列在 §5.1 |
| 20 篇 | 句数、公式数、花括号句**以改前重跑的值为准**比较（上一版写的 33,932 未复核，前几轮实测是 33,938） |
| `run_all` | 全绿 |

前四条探针现在都是红的（见 3.1、3.3 的实测输出）。

---

## 7. 与其它文档的关系

| 文档 | 内容 |
|:--|:--|
| `OPEN-PROBLEMS.md` | 问题清单（P2 grid、P3 未知命令、P19 声明删除） |
| `LLM-SCOPE.md` | 什么可以给模型（环境不在此列：有权威来源） |
| `QUESTION-ROUTING.md` | 什么时候一项变成题目（构造/槽/句界/名字四层） |
| 本文 | 未知环境：现状、normalize 之后的规模、默认策略的三个问题、要补的五处 |
