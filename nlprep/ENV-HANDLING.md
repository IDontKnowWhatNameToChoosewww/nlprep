# 未知环境怎么处理

2026-11-18。回答两个问题：**现在对未知环境做了什么**，以及**要不要为它建一套规则/队列**。

结论：已经有一条默认策略（保留 → 拆壳 → 计数），缺口是"表没补全、声明没读全、参数会跟着
漏出来"。**不是开放问题**，TeX 和模型都不需要；要补的只有三处小改动。

---

## 1. 现在做了什么

| 位置 | 处理 | 计数 |
|:--|:--|:--|
| `normalize._envs`（`normalize.py:1634`） | 未知环境**原样保留** `\begin{X}...\end{X}` | `stats["env_unknown:X"]`、`unknown_envs[X]` |
| `latex2nl`（`latex2nl.py:2456`） | **拆壳**：首尾标记换成空行，体保留 | `unwrapped_envs[X]`，打印 `environments unwrapped: …` |

三个缺口：

1. **参数跟着漏出来**：`\begin{section}{Stability of the Kostant section}` 拆壳后剩
   `{Stability of the Kostant section}`，变成一句正文（selecta 实测）。
2. **只计数，不成题**：没有任何待办文件收未知环境。
3. **只有单篇计数，没有语料级名单**（本文第 2 节补上）。

---

## 2. 全语料实测（8,556 个 `.tex`，2,479 个不同环境名）

| 分类 | 数量 | 现状 |
|:--|--:|:--|
| 在 `data/env_classes.json` 里 | 110 | 代码：按类处理（grid/display/diagram/list/statement） |
| `\newtheorem{X}` 声明 | **1,790** | **已经是代码**：normalize 读 `\newtheorem`，当作单元 |
| `\newenvironment{X}` 声明 | 265 | 可静态读，**现在没用上** |
| 两者都没有 | **314**（1,562 次使用） | 拆壳保留内容 |

那 314 个的分布：

| | |
|:--|:--|
| 前 15 名 | **800 次使用（51%）**，全是已知宏包环境 |
| 前几名 | `scope`（tikz，321 次 / 252 篇）、`appendix` 84、`overpic` 65、`multicols` 39、`frontmatter` 38、`keyword` 37、`appendices` 35、`axis` 31、`restatable` 28 |
| 只用过 1 次的名字 | **172 个**，合计 274 次（17.5%） |
| 用过 ≤3 次的名字 | 251 个 |

20 篇抽样里未知环境只有 **1 个名字**（`description*`，2 次）——抽样太小，看不出问题；
全语料才看得见头部的宏包环境。

---

## 3. 为什么不需要 TeX、也不需要模型

| 方案 | 判断 |
|:--|:--|
| **TeX 展开** | 不需要。1,790 个 `\newtheorem` 不用 TeX（已在读）；265 个 `\newenvironment` 的 begin/end code 就在论文源码里，静态读即可；宏包环境靠 `env_classes.json`。探针在本机还跑不通（`listofitems` 缺失） |
| **模型** | 不划算。头部 15 个是已知宏包，答案固定（容器/包装/结构）；尾部 172 个一次性名字，为它们建 `env_todo.json` + asker，等于为 5,614 篇里平均 0.03 次/篇的问题造一套管线 |
| **单独规则** | 不需要单独一套。三处小改即可（第 4 节） |

按 `LLM-SCOPE.md` 的顺序：有权威来源（表、`\newenvironment`/`\newtheorem` 声明）→ 代码；
答案不用从片段推理（环境名 + 规范类即可）→ 不问模型。环境**不是**"名字题"。

---

## 4. 要补的三处

| # | 改什么 | 覆盖 | 风险 |
|:--|:--|:--|:--|
| 1 | `env_classes.json` 补头部宏包环境：`scope`→`diagram`、`multicols`/`mdframed`/`restatable`→包装、`appendices`/`frontmatter`/`appendix`→结构、`overpic`/`axis`→`diagram` | 51% 的使用 | 归类要准，`axis` 是绘图、`restatable` 是包装 |
| 2 | 读 `\newenvironment{X}{begin}{end}`，按 begin code 判"单元/包装/容器" | 265 个名字 | begin code 可能是 `\begin{statement}` 也可能是排版 |
| 3 | 拆壳时**丢掉第一个参数** | 消掉 `{Stability of the Kostant section}` 这类泄漏 | 只对未知环境生效；参数里有数学时保留 |

外加一处归一：**带星号的环境名归一到基名**（`description*` → `description`），这样变体落回已知类。

---

## 5. 验收

| 检查 | 期望 |
|:--|:--|
| 20 篇 | 句数 12,234、公式 33,932、花括号句 59 不变；`description*` 归入 list 后 `unwrapped_envs` 少 1 |
| selecta | `{Stability of the Kostant section}` 那句消失；句数 599 → 598 或该句并入上下文 |
| 探针 | `\begin{section}{标题} 正文 \end{section}` → 正文保留、标题不成为句子 |
| `run_all` | 全绿（现 16/16） |

---

## 6. 与其它文档的关系

| 文档 | 内容 |
|:--|:--|
| `OPEN-PROBLEMS.md` | 问题清单（P2 grid、P3 未知命令、P19 声明删除） |
| `LLM-SCOPE.md` | 什么可以给模型（环境不在此列） |
| `QUESTION-ROUTING.md` | 什么时候一项变成题目（构造/槽/句界/名字四层） |
| 本文 | 未知环境：现状、规模、为什么不用 TeX/模型、要补的三处 |
