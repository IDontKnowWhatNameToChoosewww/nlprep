# 切分层：LaTeX → 句子流 + 公式表

这一包只做**切分**：把一篇数学论文的 `.tex` 变成"一句一行的句子流"和"带上下文的公式表"，
公式在句中的位置换成 `MATHn`/`REFn` 占位符。它是整条 nlprep 管线的前两段，
下游（`lexicon`/`roles`/DepCCG/SPRING）都建立在这一层的输出上。

- **不是排版**：不恢复版面，只恢复结构；
- **不是数学理解**：这一层不判断"这个公式在数学上是什么意思"；
- **是一层可追溯的边界**：每个句子、每个公式都能追回原文，并且有账本记录"放过了什么"。

完整管线（含词表、角色、问答队列）见仓库的 `nlprep/README.md`；本包只带切分所需的文件。

---

## 1. 在整个建树中的位置

```
 paper.tex
    │
    ▼  normalize.py       宏展开、环境归类、去注释/排版、固定点
 normalized.tex
    │
    ▼  latex2nl.py       段落 → 单元 → 句子；公式 span；占位符；角色初判
 ┌──────────────┴───────────────┐
 ▼                              ▼
sentences.jsonl                formulas.json
 一句一行，MATHn/REFn           每个公式：raw/expanded/kind/role/label
    │                              │
    ▼  DepCCG / SPRING 解析         ▼  公式解析器建树
 句法树（每句一棵）              公式树（每式一棵）
    └──────────► 按 MATHn 把公式树接回句法树 ◄──────────┘
```

**切分决定了下游的"输入单位"**：一句话被切错，句子解析器就拿到半个句子；一个公式被卷进正文，
下游就少一棵树；占位符对不上，树就接不回去。所以这一层的产出是**句界 + 公式边界 + 占位符**
三件事，而不是"把文本洗干净"。

## 2. 目的（按重要性）

| # | 目的 | 具体表现 |
|--:|:--|:--|
| 1 | **句子可解析** | 一句一行；句末标点、缩写、display 边界都按 TeX 语义判；不把两句话粘成一句 |
| 2 | **公式可分离、可接回** | 行内/行间/引用三类；每个公式在句中留下 `MATHn`；公式表里有 `raw`、`expanded`、`role`、上下文 |
| 3 | **错误可见** | 每处"放过/丢弃/猜测"都记进账本（`issues.json`）；C1–C16 检查；分类清单给出待复核句 |
| 4 | **可复现** | 只用标准库；固定点归一化；探针锁住每条规则；数字可重跑 |

## 3. 原理

### 3.1 两段

| 段 | 脚本 | 输入 → 输出 | 职责 |
|:--|:--|:--|:--|
| 归一化 | `scripts/normalize.py` | `.tex` → `normalized.tex` + `normalize-stats.json` | 宏展开、`\newenvironment`/`\newtheorem` 归类、去掉注释与纯排版、把环境改写成五类规范名、固定点迭代 |
| 切分 | `scripts/latex2nl.py` | `normalized.tex` → `sentences.jsonl`、`formulas.json`、`unresolved.log` | 段落→单元→句子；识别公式 span；写占位符；给公式 role 初判 |

归一化**只改形式，不碰语义**：语义（并置读法、公式角色）留给下游；这也是为什么这一层可以先做、
可以单独验收。

### 3.2 判据：TeX 语义优先

| 现象 | 依据 |
|:--|:--|
| 空行 = 段落边界 | TeX；**只有注释的行不产生输出**，所以注释行不算段落 |
| `\begin{X}` 就是执行 `\X` | TeX 语义；`\begin{section}{T}` 应当成为节标题 |
| `\ensuremath{X}` = "已在数学模式就输出 X，否则进数学" | TeX；不能无条件加 `$`，否则 `$` 奇偶翻转 |
| 环境按类处理，不按名字 | 五类：`display`（公式块）、`statement`（定理/证明）、`list`、`grid`（矩阵/分段）、`diagram`（画图）；名字是别名，类才是有界的 |
| 未知环境先保留、再拆壳 | 不认识的块不能当正文；拆壳不插段落分隔 |

### 3.3 句子边界规则（要点）

- 句末标点：`.` `?` `!` `:` `;`（带例外：`e.g.`、`i.e.`、单字母首字母、公式里的标点）；
- display 并回：display 前的空行只有**前文有句末标点**时才算分段；display 后紧跟小写继续时并回；
- 容器边界：列表条目之间**不跨条目**（设计取舍，见 §7）；
- 句子过滤：去掉占位符后不足两个字母的片段记为 `drop:empty_sentence`，其公式标 `orphan`；
- `\partmarker`：`\newtheorem` 同时定义的单元命令（如 `\step`）切出 `part` 字段，`env` 不变。

### 3.4 公式 span 与占位符

- 行内：`$…$`、`\(…\)`、`\ensuremath{…}`；行间：`$$…$$`、`\[…\]`、`equation` 等环境；
- 引用：`\ref`/`\eqref`/`\cite` → `REFn`，`ref_target` 保留标签；
- 每个公式：`id`、`kind`、`raw`、`expanded`、`role`、`flags`、`label`、`orphan`；
- 句子文本里的 `MATHn` 就是回接点；`role` 是初判（条件/命题/名词/分段/序列），最终由下游确认。

### 3.5 不变量（当前 HEAD 实测）

| 不变量 | 值 |
|:--|:--|
| 分词无损（`"".join(tokens)` == 句子去空白） | 100% |
| 空 display | 全语料 **0** |
| 公式体残留 `$` | **0** |
| 句子有裸花括号 | 21 篇 **2**（转义括号） |
| 句末标点缺失且下一句小写（C1） | 20 篇 **0** |
| 行内公式括号不配对（C7） | 20 篇 **0** |
| `sid` 唯一 | 是 |
| 硬检查 | 22 篇 **0** |

### 3.6 错误如何可见

| 机制 | 作用 |
|:--|:--|
| `issues.py` + `data/issue_kinds.json` | 每处放过/丢弃/猜测都 `record(kind, site, …)`，未注册的 kind 直接抛错；写 `issues.json` |
| `verify_output.py` | C1–C16：硬检查（切断、控制字、裸括号、`$` 残留、散文公式…）不过即 rc 1；软检查只列 |
| `split_audit.py` | 把"无句末标点"的句子按九类归因（标点在公式里/容器边界/标题/真切断…） |
| 探针 | 每条规则一个最小输入，`tests/probe_*.py` |

## 4. 文件说明

### 文档

| 文件 | 作用 |
|:--|:--|
| `SPLITTING.md` | 本层的长文：五条环境规则、命令当环境、裸花括号、设计取舍、基线清单 |
| `DESIGN.md` | 为什么这么设计；§七 是完整文档索引 |
| `RULES.md` | 遇到一种构造怎么判（六动作、十类、三坑） |
| `GAPS.md` | 哪些地方会放过内容，每处的去处与检查（C1–C16） |
| `README.md`（本文） | 切分包的入口：目的、原理、文件、跑法、数字 |

### 脚本

| 文件 | 作用 | 用法 |
|:--|:--|:--|
| `scripts/normalize.py` | 归一化；写 `normalized.tex`、`normalize-stats.json`、可选 `issues_normalize.json` | `python3 scripts/normalize.py PAPER.tex -o RUN/normalized.tex --stats RUN/normalize-stats.json` |
| `scripts/latex2nl.py` | 句子与公式；写 `sentences.*`、`formulas.json`、`unresolved.log`、可选 `conditional_todo.json`/`issues_latex2nl.json` | `python3 scripts/latex2nl.py RUN/normalized.tex -o RUN --canonical` |
| `scripts/split_audit.py` | 无句末标点句子的九类分类清单 | `python3 scripts/split_audit.py --run 'RUNS/*' -o out/split-audit-baseline.md` |
| `scripts/verify_output.py` | C1–C16 检查，写 `issues.json` | `python3 scripts/verify_output.py RUN` |
| `scripts/issues.py` | 账本机制（kind 注册、record、write、merge） | 被上面三个 import；不单独跑 |

### 数据（`data/`）

| 文件 | 作用 |
|:--|:--|
| `env_classes.json` | 环境名 → 类（display/statement/list/grid/diagram/float/text_block…）；含 `subarray`→grid 等日期注记 |
| `tex_names.json` | 从 TeX 读出的命令含义（`kind`/`class`/`action`）；normalize 判"已知名字"的主要来源 |
| `latex_lexicon.json` | LaTeX 层词表（符号、运算符、名称类别） |
| `name_answers.json` | 名字层答案：全局 `names` + 按篇 `papers`（同名可按篇不同） |
| `name_overrides.json` | **人工更正**：覆盖 `tex_names.json` 的判读（`origin=override`），用于 TeX 读错时纠偏 |
| `issue_kinds.json` | 账本 kind 注册表：`gate`（hard/soft/none）+ `route`（code/human/check/ledger/todo:…） |

### 测试（`tests/`）

| 文件 | 作用 |
|:--|:--|
| `probe_split.py` | 句界、缩写、注释行、分段（26 条） |
| `probe_envs.py` | 五条环境规则与回归 |
| `probe_brace.py` | 裸花括号五条 + `\ensuremath` 三条 |
| `probe_part.py` | `\partmarker`、`part` 字段、`env` 不变 |
| `probe_audit.py` | AUDIT §2 的 39 条复现（未闭合环境、`\ifcase`、孤立反斜杠、`\end {env}`…） |
| `run_all.py` | 串起全部套件（**需要完整 nlprep**，本包只保证前四个探针可单独跑） |

### 报告（`out/`）

| 文件 | 内容 |
|:--|:--|
| `split-audit-baseline.md` | 21 篇、13,300 句里 **324 句无句末标点**的九类分类 |
| `ledger-baseline.md` | 22 篇的账本按 kind 汇总（`unresolved:line` 671、`drop:empty_sentence` 265…；hard 0） |

## 5. 怎么跑（只用这一包）

```sh
cd nlprep-切分            # 或仓库里的 nlprep/
mkdir -p /tmp/run

# 1. 归一化
python3 scripts/normalize.py PAPER.tex -o /tmp/run/normalized.tex \
        --stats /tmp/run/normalize-stats.json --issues /tmp/run/issues_normalize.json

# 2. 切分
python3 scripts/latex2nl.py /tmp/run/normalized.tex -o /tmp/run --canonical \
        --issues /tmp/run/issues_latex2nl.json

# 3. 检查
python3 scripts/verify_output.py /tmp/run

# 4. 分类清单（对一批已跑过的 run 目录）
python3 scripts/split_audit.py --run '/tmp/run' -o out/split-audit-baseline.md

# 5. 探针
python3 tests/probe_split.py
python3 tests/probe_envs.py
python3 tests/probe_brace.py
python3 tests/probe_part.py
```

`--canonical` 表示输入是归一化后的文本（宏已展开、定理类已标在环境名里）；不给它则按原始
`.tex` 处理，只适合调试。

## 6. 现在的数字（2026-11-20）

| 指标 | 值 |
|:--|--:|
| 22 篇基线 | 硬检查 **0**；`unresolved:line` 671、`drop:empty_sentence` 265、`display:orphan` 179 |
| 全语料（5,614 篇） | 空 display **0**、公式体带 `$` **0** |
| 20 篇 C7（行内公式括号） | **0** |
| 21 篇无句末标点 | 324 句，九类清单见 `out/split-audit-baseline.md` |
| 探针 | `probe_split` 26、`probe_brace` 9、`probe_part` 8、`probe_envs` 全绿；完整包 `run_all` 28/28 |

## 7. 边界与取舍（不是缺陷）

| 现象 | 处理 |
|:--|:--|
| 列表条目之间的句子不跨条目 | 设计取舍；要改就得允许句子跨条目，那是容器模型的改动 |
| 句末标点在公式/括号内部（`\operatorname{rigidity.}`） | 判为良性，`trailing_punct` 为空 |
| `Proof of Proposition REF257` 这类标题 | 判为非句子 |
| 公式角色只做初判 | 最终角色由 `roles` 与下游确认，本层不猜数学语义 |
| 未修项 | 见完整包的 `OPEN.md`（本包不复制它） |

## 8. 这一包能跑什么、不能跑什么

| 能做 | 不能做 |
|:--|:--|
| `normalize.py` + `latex2nl.py`（切分主链） | `lexicon.py`/`roles.py`（不在此包） |
| `verify_output.py`（C1–C16） | `run_all.py` 全套（需要完整包的探针与脚本） |
| `split_audit.py`（对已跑过的 run） | 全语料下载/重建（`scripts/download.py` 不在本包） |
| `probe_split/probe_envs/probe_brace/probe_part` | `probe_audit`（import `roles`，需要完整包） |
