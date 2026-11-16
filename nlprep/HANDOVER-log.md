# 交接文档 — 数学论文的自然语言化预处理层

写于 2025-11-15。给接手的人（或下一轮会话）看：现在是什么状态、为什么这么做、哪里会踩坑、下一步做什么。

用户视角的用法看 [`README.md`](README.md)，四篇论文的数字看 [`out/README.md`](out/README.md)。这份文档讲的是**决策和坑**。

---

## 1. 这个项目在做什么

上游是 GTED（Lean 语句 → 算子树 → 树编辑距离）。现在要把它推到**自然语言的数学文本**：先把论文的段落变成"句子里夹着公式占位符"的纯文本，再把每个公式单独解析成算子树，最后按占位符拼回去。

这一步（`nlprep/`）只做**前一半**：`paper.tex → 句子流 + 公式表`。树还没开始建。

目标不是"读懂数学"，而是：
- 句子还能被句法/语义解析器（DepCCG、SPRING）吃得下去；
- 公式带上它在句中扮演的角色和上下文，供后面的公式解析器用；
- 所有判断不了的东西**显式记下来**，不静默丢弃。

四篇论文跑通了：206 / 653 / 843 / 1314 句，公式 313 / 1588 / 2087 / 2987 条，五类局部判断全部判完。

---

## 2. 仓库结构

```
~/gted/
├── Norin_Antipodal-2.tex            25 KB   第 1 篇（最干净）
├── arXiv-2610.02325v1.tar.tex      156 KB   第 2 篇（Ricci 流）
├── arXiv-2412.10879v2.tex          211 KB   第 3 篇（Kervaire 不变量）
├── algtop.sty                        6 KB   第 3 篇依赖的宏包，必须放同目录
├── quasimap.tex                    233 KB   第 4 篇（最长）
├── *.md                                    每篇一份逐句复核表（review_tokens 产物）
├── GTED/  DepCCG/  SPRING/  dsr/           上游项目，本层没动
└── nlprep/
    ├── README.md                   30 KB   用法文档
    ├── HANDOVER.md                         本文档
    ├── scripts/                            只依赖标准库，Python ≥ 3.8
    │   ├── latex2nl.py            112 KB   .tex → 句子流 + 公式表
    │   ├── lexicon.py              36 KB   两层词表（并置读法）
    │   ├── roles.py                16 KB   公式角色第二意见
    │   └── review_tokens.py        14 KB   生成逐句复核表
    ├── data/                               跨论文复用，随仓库保存
    │   ├── latex_lexicon.json       8 KB   LaTeX 层词表（唯一的一份命令表）
    │   ├── slot_roles.json          1 KB   公式里 \text{...} 短语的角色（25 条）
    │   ├── judgements.json         61 KB   并置读法答案（388 条）
    │   └── judgements_roles.json   15 KB   第 1 篇的公式角色答案（35 条）
    └── out/<论文>/                          每篇一个文件夹，可整个删掉重建
```

`out/<论文>/` 里的文件：

| 文件 | 说明 |
|:--|:--|
| `sentences.txt` / `.tok.txt` / `.jsonl` | 句子流、词元流、每句元数据 |
| `formulas.json` | 公式表（角色、上下文、文本槽、行间公式标点） |
| `unresolved.log` | 剩下的 37 条问题，见 §7 |
| `paper_lexicon.json` | 本篇两层词表结果（符号、算子名、并置读法） |
| `roles.json` | 公式角色第二意见，`source` 记谁判的 |
| `judgements.json` | 本篇并置读法答案（重跑用 `--judgements` 传入） |
| `judgements_roles.json` | 本篇公式角色答案（同上） |
| `sentence_answers.json` | 句界答案（只有 2412 有） |
| `*_todo.json` | 各自的待判清单；判完就删掉 |

---

## 3. 流水线

四步，严格按顺序。每一步读上一步的输出，写自己的文件。

```bash
cd ~/gted/nlprep
P=quasimap                      # 换成任一篇的文件夹名
python3 scripts/latex2nl.py "../$P.tex" -o "out/$P/"
python3 scripts/lexicon.py  "out/$P/formulas.json" --judgements "out/$P/judgements.json"
python3 scripts/roles.py    "out/$P/formulas.json" "out/$P/sentences.jsonl" \
        --judgements "out/$P/judgements.json"
python3 scripts/review_tokens.py "out/$P/sentences.jsonl" -o "../$P.md"
```

源文件名不总是 `<文件夹>.tex`：`arXiv-2610.02325v1` 是 `.tar.tex`，`quasimap` 是 `quasimap.tex`。第三篇需要 `algtop.sty` 在同目录（脚本按 `\usepackage` 自动找本地 `.sty`）。

### 各脚本干什么

**`latex2nl.py`** 是主体（约 2700 行）。段落切分 → 公式提成占位符 → 分句 → 分词。关键函数：

| 函数 | 作用 |
|:--|:--|
| `convert` | 入口，编排下面几个阶段 |
| `_load_styles` | 读论文 `\usepackage` 指向的本地 `.sty`，吃进 `\newcommand`、`\DeclareMathOperator`、`\newtheorem` |
| `resolve_conditionals` | `\ifdefined\X … \else … \fi`，按导言区是否定义 `X` 取一支 |
| `_drop_meta` | 丢导言、图、表、`\addcontentsline` 这类文档机械 |
| `_unwrap_unknown_envs` | 不认识的环境当容器：丢标记、留内容 |
| `_segment` / `_units_in_chunk` | 按节、定理环境、`\item` 切成 unit |
| `find_math_spans` | 找 `$..$`、`\[..\]`、`equation` 等 |
| `_make_records` | 一个公式变一条或几条记录（`\qquad` 拆条、`cases`、`diagram`） |
| `extract_text_slots` | `\text{...}` → `<TXTn>`；直立体名字 → `\operatorname{...}` |
| `classify_role` | 判定 term / proposition / constraint / … |
| `_display_end` | 行间公式后断不断句 |
| `_join_sentences` / `_starts_sentence` | 可疑句界导出、按答案合并 |

**`lexicon.py`** 回答"公式里两个东西挨着是什么意思"（`2n` 是乘法、`p(y)` 是作用、`xy` 是一个名字）。两层：LaTeX 层（通用规则，判掉 3000 多处）+ 论文层（判不了的构造签名，交给答案文件）。

**`roles.py`** 给"定义句/假设句"里的公式做第二意见：它是这句话提的条件（`constraint`），还是断言（`proposition`）。

**`review_tokens.py`** 生成给人看的逐句复核表，不参与判断。

---

## 4. 数据文件与判定机制

### 同一套模式，四处复用

凡是"只看局部就能判"的问题，都不写进代码，而是：**导出清单 → 填答案 → 并回数据文件**。

| 判断 | 键 | 答案集 | 答案文件 |
|:--|:--|:--|:--|
| 并置读法 | 构造签名 `x · y`、`X_· (…`、`bare word` | `apply` `multiply` `label` `index` | `data/judgements.json` + `out/<p>/judgements.json` |
| 公式角色 | 公式编号 `MATH65` | `constraint` `proposition` `unsure` | `data/judgements_roles.json` + `out/<p>/judgements_roles.json` |
| 句末断句 | 两侧各 32 字 | `split` `join` | `out/<p>/sentence_answers.json` |
| 文本槽角色 | 归一化短语 | `condition` `proposition` `predicate` `predicate_part` `guard` `consequent` `scope` `connective` `restriction` `default` `label` `text` | `data/slot_roles.json` |

导出和并回的命令（以并置为例）：

```bash
python3 scripts/lexicon.py out/$P/formulas.json --export-pending /tmp/q.json
# 填 items[].answer
python3 scripts/lexicon.py out/$P/formulas.json --merge-answers /tmp/q.json
```

`roles.py` 的 `--merge-answers` 用法相同，待判清单默认写到 `out/<p>/role_todo.json`。

### **最重要的一条**：键不是论文唯一的

`x · y` 在 Norin 里是"用两个端点命名的边"（`label`），在 2610 里是 `x²+y²−xy` 里的乘积（`multiply`）。`MATH65` 在每篇论文里都是不同公式。

所以：

- 换一篇论文必须用 `--judgements out/<p>/judgements.json`（每篇自己的答案），或者 `--no-judgements`；
- 四篇的 `out/README.md` 里，复现命令都带着各自的答案文件；
- `data/judgements.json` 只存**跨论文通用**的签名（现在 388 条），新论文默认读它，可能撞车——发现有冲突就改用论文自己的文件。

### `data/latex_lexicon.json` 是命令的唯一来源

`latex2nl.py` 里原本另有一份 `KNOWN_MATH_COMMANDS`（329 个名字）和一份 `GREEK`（35 个），供 `unknown_commands()` 判断"这个命令认不认识"。两条清单和词表漂移过：`\wedge`、`\simeq` 在词表里有类别，却仍被报"不认识"。

当时的修法是把词表**加在**旧清单旁边（`name in KNOWN or name in GREEK or name in LEXICON`），这只保证了不再漏报，两份表还在。后来核对发现旧清单的 329 + 35 个名字**全部**包含在词表的 432 个里，于是删掉旧清单，`unknown_commands()` 现在只查词表。删前后四篇的输出逐字节相同，可以确认是纯冗余。

加一个标准命令，改这一个文件就够。词表文件缺失时 `unknown_commands()` 会把每个命令都报成未知——这是有意的失败方向（吵，但不静默）。

词表的类别（`commands` 下的键）：`relation` `arrow` `logic` `binop` `bigop` `function` `named_operator` `structure` `font` `accent` `open` `close` `size_open` `size_close` `size_any` `fence` `env_begin` `env_end` `letter` `const` `ellipsis` `separator` `thin` `ignore`。一个命令只能属于一个类别，`lexicon.py --self-test` 会查重。

`arity` 记结构命令吃几个参数（`frac: 2`、`sqrt: 1`、`prescript: 3`）；`optional_arg` 记哪些命令带方括号可选参数；`readings` 是并置四个读法的定义。

### `data/slot_roles.json`

公式里 `\text{...}` 的短语 → 语法身份。键是归一化后的短语（压空白、`~` 当空格、纯英文转小写、含 `$` 的保留大小写）。目前 25 条，四篇论文的 86 个文本槽全覆盖。

遇到新短语，`latex2nl.py` 会写 `<out>/slot_todo.json`；填好后用 `--merge-slot-answers` 并回（它直接写 `data/slot_roles.json`，因为是跨论文通用的）。

---

## 5. 设计决策与理由

这些是踩过坑之后定下来的，改之前请先看懂理由。

**不认识的命令不静默丢弃。** 早期版本把没见过的命令直接删掉，结果 33 句正文里带着 LaTeX 残留却没进待确认清单。现在：命令进 `unresolved.log`；环境当容器（丢标记留内容）；公式里的 `\text` 一律提成槽。**规则表只决定质量，不决定是否出声。**

**论文自己的 `.sty` 一定要读。** `arXiv-2412.10879v2` 的定理环境和算子宏全在 `algtop.sty` 里。不读：86 句是纯 LaTeX 垃圾、194 条未知命令。读：两者都是 0。LaTeXML 也一样——它默认不读本地 `.sty`，要加 `--includestyles`，否则同样 393 个 undefined。

**句号一律不补。** 行间公式后断不断句，看后文第一个字符：大写断、小写不断、无后文不动、其余退回看公式自己的标点。两种情况会推翻作者的标点（句号+小写、逗号+大写），各标 `mark_dropped` 并留痕。代价是少数句子结尾没有句号（2610 有 16 句），这是刻意接受的。

**`\ifdefined` 要按 TeX 语义解释。** `quasimap.tex` 用 `\ifdefined\SHOWPROOFS` 开关全部证明（导言区 `\newcommand*{\SHOWPROOFS}{}` 打开了），`\ifdefined\SHOWDETAIL` 没定义。不解释：50 组 `\ifdefined`/`\fi` 变成"句子"。

**交换图整段记成一条 `diagram`。** `xymatrix`、`tikzcd`、`tikzpicture` 里的 `\ar[r]`、`&` 不是公式，但句子需要占位符（"…we have the following commutative diagram MATH17"）。所以记 `expanded = \operatorname{diagram}`，加 `diagram` 标记。

**引用变 `REFn`，不删。** 直接删会在句子里留空位：`We refer the reader to for more details.`

**直立体名字要区分"名字"和"词"。** `\textup{Ric}(S)` 是算子名（改写成 `\operatorname{Ric}`）；`\text{ in }` 是词（留成文本槽）。规则只有两条：括号内不含空格、且不是已判过的短语。**这条规则会误判**：2412 里 `in`、`essential`、`implies`、`possibly` 被当成算子名，`AF`、`Sp` 才是真算子。修法是把这些词判进 `data/slot_roles.json`（已做 25 条），而不是加代码。

---

## 6. 四篇论文的状态

| 文件夹 | 源文件 | 句子 | 公式 | 待确认 | 判完的构造 | 判完的角色 |
|:--|:--|--:|--:|--:|--:|--:|
| `Norin_Antipodal-2` | `../Norin_Antipodal-2.tex` | 206 | 313 | 4 | 20 | 35 |
| `arXiv-2610.02325v1` | `../arXiv-2610.02325v1.tar.tex` | 653 | 1588 | 12 | 221 | 18 |
| `arXiv-2412.10879v2` | `../arXiv-2412.10879v2.tex`（需 `algtop.sty`） | 843 | 2087 | 13 | 131 | 38 |
| `quasimap` | `../quasimap.tex` | 1314 | 2987 | 8 | 173 | 93 |

每篇的逐句复核表在 `~/gted/<论文>.md`，和 `.tex` 并排。

各篇的特点：

- **Norin**：干净，没有自定义宏包，`\text` 很少。判定最早做完，答案在 `data/` 里（不带论文前缀）。
- **2610**：`stmaryrd` 的 `\owedge`（Kulkarni–Nomizu 乘积）、大量 `\textup{Ric}` 直立体名字。`C_{\textup{PIC}1}` 会被读成"PIC 作用于 1"，4 处。
- **2412**：自定义宏包 `algtop.sty` + 14 张 `xymatrix` 图 + 大量表格。`\textup` 那条规则误判了 6 个名字：`in`、`essential`、`implies`、`possibly` 是英文词，`AF`、`Sp` 才是真算子。
- **quasimap**：最长，`\ifdefined` 开关、15 张 `tikzcd`、`\intertext`。

---

## 7. 剩下的 37 条

`unresolved.log` 里的条目，分五类。**这些都不是"判一次就完"的问题，是要补代码能力或改判据。**

| 类型 | 条数 | 分布 | 缺什么 |
|:--|--:|:--|:--|
| `cases` 分段 | 16 | 2/5/5/4 | `cases` 节点：每个分支拆成「条件 + 取值」 |
| 大括号 / 集合构造式 | 8 | 2/4/0/2 | 真正的集合构造式 2 条要「变量 + 域 + 条件」节点；其余 6 条只是 `\left[…\right]` 分组 |
| 标点被改写 | 7 | 0/2/3/2 | 不是缺陷，是断句规则推翻作者标点的留痕 |
| 句界未定 | 5 | 0/0/5/0 | 行间公式后接行内公式，规则按设计不判（2412 同一处算式链） |
| `\intertext` | 1 | 0/1/0/0 | `align` 里夹的正文没抽出来 |

### 已经修掉但值得记的三处

- **`\rightarrow` 里含 `\right`。** 用子串 `"\right" in body` 判大括号，`\rightarrow` 命中，16 条公式被误报成"有集合构造式"。改成 `re.search(r"\\(?:left|right)(?![A-Za-z])", body)`。
- **撇号被替换。** 原文 `Lin’s` 用 U+2019，分词拆所有格时写死成 ASCII `"'s"`，往返检查失败 6 句。改成保留原字符。
- **命令表有两份。** `KNOWN_MATH_COMMANDS` + `GREEK` 与词表并存，靠并集兜底。核对后确认前两者是词表的子集（329 + 35 ⊂ 432），已删除；删前后输出逐字节相同。教训：加检查比替换检查容易，但留下的是一份会漂移的副本。

---

## 8. 踩坑清单

**判定按签名存，跨论文不通用。** 见 §4。换论文一定带 `--judgements` 或 `--no-judgements`。

**`review_tokens.py` 的输出位置。** 默认是 `out/sentences.jsonl`（已不存在），必须显式传路径；找不到时它会列出可选的四篇。

**重建会丢答案吗？** 不会，但有条件：
- `paper_lexicon.json` 和 `roles.json` 会保留已判条目，重跑时读回来；
- 但如果整个 `out/<p>/` 被删，得靠 `out/<p>/judgements*.json` 重建（`--judgements`）；
- `data/` 里的答案不受影响。

**`--judgements` 只属于 `lexicon.py` 和 `roles.py`**，`latex2nl.py` 没有这个参数（它用 `--merge-sentence-answers` / `--merge-slot-answers`）。传错会直接报 `unrecognized arguments`。

**在 WSL 里跑命令时的引号问题。** `wsl --exec bash -c '...'` 里带 `|`、双引号、括号、CJK 很容易被拆开（PowerShell 会吃掉内层双引号）。稳妥做法：把命令写进 `.sh` 文件再 `wsl --exec bash file.sh`，或者用 `python3 - <<` 不行时写 `.py` 文件。

**脚本不能在 Windows 侧直接改。** 工作区在 `\\wsl.localhost\...`，Windows 工具写不进去。做法：在 `C:\Users\asus\AppData\Local\Temp\nlprep_stage\` 里改，再 `cp` 进 WSL。改完记得 `cmp` 确认两份一致。

**`.py` 文件名不能撞标准库。** 临时脚本叫 `enum.py` 会让 `import re` 失败（`enum` 被遮住）。

**自检是三道。** `latex2nl.py --self-test`（101 项）、`lexicon.py --self-test`（含词表一致性、答案集校验）、`roles.py --self-test`。改完都跑一遍。

**别用 `tail -1` 看自检结果。** 自检最后一行不一定是 `all checks passed`（可能是某条 `summary updated …` 之类的调试输出），`tail -1` 会把 FAIL 藏起来。看 `grep -c FAIL`，或者看退出码。这一轮就是用它把 4 条 FAIL 漏掉了，后来才发现。

---

## 9. 下一步

**近期（小改动）**

1. `\intertext` 抽出来当正文（1 条，但这类命令常见）。
2. 把"括号分组"从集合构造式告警里排除（6 条误报）。
3. `cases` 节点和集合构造式节点（24 条：`cases` 16 + 集合构造式 8，四篇都有）——影响下游建树，值得单独设计。

**中期（建树）**

4. 拿 `out/<p>/sentences.tok.txt` 喂 DepCCG。**不要用 `--tokenize`**：它走 spaCy，会把 `MATH95-face` 拆成三个词元，占位符一散就接不回去。用 `--tok-mode ptb` 的输出。
5. SPRING 试 AMR。注意两点：输出按句长排序、用 `nsent` 对回去；先确认 `MATH7` 这类占位符能原样出现在 AMR 图里。
6. 把并置读法写回 `formulas.json` 的树结构（现在只在 `paper_lexicon.json` 里），让公式解析器和句式解析器的输出能拼起来。

**长期**

7. 换前端评估。LaTeXML 实测（同一篇论文、带 `--includestyles`）：2 分半、0 错误、3513 个公式节点全部带原始 LaTeX、正文 0 残留，还能给列表/定理/图表/引用的结构。脚本是 2 秒。**结论：只做句子层面的树，脚本够用；要吃结构，就在建树阶段整体换前端，而不是现在局部替换。** 代价是重写 `find_math_spans` / `_segment` / `_clean_segment` 那一半。

**未验证的假设（不要当事实陈述）**

- DepCCG 的 `--tokenize` 会拆开 `MATH95-face`（读代码得出，没跑过）。
- SPRING 能否保留 `MATHn` 占位符（没跑过）。
- 分词粒度对 supertagging 准确率的影响（没测）。
- `paper_lexicon.json` 里 `default=…` 的默认读法是否正确（没逐条核对）。

## 2026-11-16 修复批次（normalize.py / latex2nl.py / data）

依据 5614 篇语料实测（每 14 篇抽 1 篇，401 篇样本）：

| 指标 | 修复前 | 修复后 |
|:--|--:|--:|
| 词表外命令（篇×命令） | 133977 | 71079 |
| 词表外名字数 | 2094 | 1570 |
| 每篇中位数 | 81 | 43 |
| 不动点失败 | 19 | 2 |
| articles/ 13 篇词表外 | 493（中位数 22） | 309（中位数 17） |

改了什么：

1. `MacroTable` 读定义的方式补齐：`\DeclareMathOperator\Hom{Hom}`（不带花括号）、
   `\NewDocumentCommand` 系列、`\def\x#1{..}`（带参数）、`\newcommand{\x}[2][默认]{..}`
   （带默认值）、`\let\x\y`（目标没被本篇重定义时），以及论文自己给声明命令起的别名
   （`\newcommand{\nc}{\newcommand}` 之后写 `\nc{\Hom}{..}`）。内部宏（名字含 `@`）
   不再展开，避免把 `\@ifstar`、`\tagform@` 扯进正文。
2. `\newenvironment` 按三条规则处理：标准名字不展开；开始代码里打开了环境且结束代码正好
   闭合时展开；其余保留首尾（原来就是这样）。开关由 `\begin`/`\end` 计数决定，不需要运行 TeX。
3. `\xymatrix@C=30pt{..}` 当作图处理（它之前被当成环境名，所以从没匹配上）。
4. 清理：文首信息（`\author`、`\address`、`\email`…）、`\ifthenelse` 取第一分支、
   `\refstepcounter` 之类计数器、`\mkern2mu` 之类尺寸、`\qed`。
5. `vocabulary()` 不再扫描 `diagram` 内部，`\draw`、`\node` 不再算作词表外。
6. `normalize()` 自己迭代到不动点（最多 4 轮），`stats["extra_round"]` 记录多跑了几轮。
   这一步把不动点失败从 19 降到 2。

改数据文件：`env_classes.json` 的 diagram 增加 `xy`、`pgfpicture`、`tikzcd*` 等 11 个名字；
`format_aliases.json` 增加 `mathds`/`mathbbm` → `mathbb`，`EuScript`/`mathpzc` → `mathscr`。
这两个改动会让重新生成的 `articles/format_survey` 数字变化，存盘的基线没有动。

仍未处理：`\over`/`\choose` 中缀写法、`\raisebox`/`\vbox` 盒子、`\hbox` 解包、
`\mathds` 之外的自定义字体宏；2 篇论文仍不是不动点。

## 2026-11-16 第二轮：把上一轮没生效和引入的错误修掉

上一轮报告说"按三条规则实现了环境展开"，这句话当时不成立，这里更正。以下都是
读代码＋跑例子查出来的，不是靠不动点或词表外的验收（那两项看不见内容错位和丢失）。

### 修掉的

| 问题 | 规模（401 篇样本） | 修法 |
|:--|:--|:--|
| `\[...\]`、`$$...$$` 的内容被放到了 `\begin{display}` 外面，环境是空的 | 37553 个行间公式（54%），380 篇 | `_hoist` 返回 `(label, tag, body)`，解包顺序反了；一行 |
| `\newenvironment` 展开从未触发：结束代码单独看必然"多余闭合" | 0 次 → 431 次展开 | 两个代码半段合起来判：`env_stack(b + sep + e)` |
| 带默认可选参数的环境在省略该参数时不展开 | 49 处 | 省略时用默认值填第一个参数 |
| `\ifthenelse` 一律取第一分支 | 969 次调用里 358 次该取第二分支 | `\isempty{}`、`\equal{}{}` 就地判定，判不了才取第一分支 |
| "无参数命令"表会吞掉后面的 `{..}`／`[..]` | 44494 字符，174 篇 | 拆成 `BARE_DROP`（只删名字）和 `BARE_ONE`（连参数一起删，用 `find_group_end`，能处理嵌套） |
| 定义命令按前缀匹配：`\newcount` 命中 `\newcounter`，`\let` 命中 `\letters` | 3 处 | 每个名字后加 `(?![A-Za-z])`；`newcounter` 补进 `DEF_CMDS` |
| 别名按前缀匹配：`\nc` 命中 `\ncong`，`\rc` 命中 `\rceil` | 未在语料中命中，例子可复现 | `_parse_alias` 加 `(?![A-Za-z])` |
| `\let` 交换两个符号时把它们合并成一个 | 1 篇 | 成环的 `\let` 整组放弃，保持原文（`\phi`／`\varphi` 绝不能合并） |
| `\xymatrix@!C{..}`、`\xymatrix@R=3mm{..}` 没被当作图 | 2 例 | 解析 `@!C`、`@(..)`、`@{..}`、`@X=..` 四种选项 |
| `\kern 5pt`、`\vskip .2truein`、`\vskip\baselineskip` 的长度留在正文里 | 879 处 → 0 | 尺寸正则去掉 `\b`，补 `true*` 单位和控制序列形式 |
| `\\[3pt]` 的行距留在公式里 | 2446 → 仍剩少量 | 单独一条正则只保留 `\\\\` |
| `\scalebox{0.7}{\begin{tikzpicture}…}` 整块被删，留下一张空图 | 91 个空 display 降到 91 中的一部分 | 从 `META_CMDS` 移出，改成"保留最后一个参数"；`\resizebox`、`\raisebox` 同样处理 |

### 新增的验收

- `normalize.py --self-test`：12 → 38 项。新增 26 个回归例子，覆盖上表每一条
  （`_toy_cases()`）。之前只有 12 项，且都是"规范形式出现了没有"，这正是环境
  展开坏了却没被发现的原因。
- `scripts/verify_text.py`：在语料上查**输出本身**——裸命令旁边的文字有没有丢、
  空 display／空 statement、残留的 `\ifthenelse`、`\footnote`、尺寸值。用法：
  `python3 nlprep/scripts/verify_text.py --step 14`。

### 当前数字（401 篇样本，每 14 篇取 1 篇）

| 指标 | 本会话开始 | 第一轮后 | 现在 |
|:--|--:|--:|--:|
| 词表外命令（篇×命令） | 133977 | 71079 | 68993 |
| 词表外名字数 | 2094 | 1570 | 1570 |
| 每篇中位数 / p90 | 81 / 918 | 43 / 384 | 44 / 373 |
| 不动点失败 | 19 | 2 | 2 |
| 空 display | 37260 | 37260 | 91 |
| 未知环境名 | 359 | 334 | 334 |

`articles/` 13 篇：词表外 493 → 308，不动点 0 失败。

### 仍然不对的

- 2 篇不是不动点：1601.00932、2003.10934（四轮内不收敛）。
- 91 个空 display，集中在 9 篇：内容是被当作 float 丢掉的 `tabular`，或只有
  `\label` 的公式。前者是设计如此，后者是原文如此。
- `\draw`／`\node` 计数比上一轮高（474→556、117→383）：不是新漏洞，是原先被
  "无参数命令吞参数"删掉的图现在留下来了。其中 64 个 `tikzpicture` 没被收进
  `diagram`（花括号不配对导致找不到 `\end`）。
- `\hbox`（1760）、`\over`（718）、`\raisebox`（1295）之外还有大量论文私有宏
  （`S`、`scr`、`Qoppa`、`VN`、`UN`）没有展开。
- 词表外命令里 `\hbox`／`\vbox` 尚未解包：`\hbox to 3cm{..}` 形式需要单独判断。

## 2026-11-16 第三轮：不动点从 399/401 到全部收敛

三处都是"命名边界"和"自我引用"的问题，自查时看不见，只能靠追问为什么。

| 问题 | 后果 | 修法 |
|:--|:--|:--|
| 控制词边界只排除 `A-Za-z`，没排除 `@`。`@` 在 `.sty`/`\makeatletter` 里是字母 | `\sum` 命中 `\sum@`、`\slimits@` 命中 `\slimits@@`，每轮替换一次前缀，文本无限增长 | 10 处边界改成 `(?![A-Za-z@])` |
| 宏体引用自身时不做保护 | `\def\text#1{\text{$#1$}}` 每轮多包一层 | 求宏引用图的强连通分量（Tarjan），环上的宏一律不展开 |
| 别名会改写论文自己定义过的名字 | `lacromay.sty` 里 `\mathbb` 的定义体含 `\Bbb`，而别名表把 `\Bbb` 改写回 `\mathbb`，于是每轮重新命中 | 别名目标若在本篇有定义，跳过该别名 |

结果：401 篇抽样 401/401 收敛（原先 399/401），13 篇基线 0 失败，
`--self-test` 41 项通过（新增 3 项覆盖上面三条）。

全语料 5614 篇另有 4 篇不收敛（抽样没抽到）：1604.07349、1801.04845、
2004.00522、2010.06272。前两篇是同一处文本在两轮里被解析成不同结果，
后两篇的 `egin{list}{enumerate}` 在一轮之后多渲染一个 `\item` 标签
（`\item[1.] \MessageBreak-\space` → 又多出一个 `[1.]`）。原因尚未查清，
所以没有假装修掉。

### 顺带查清：词表外那些"私有宏"其实是四类东西

以 401 篇抽样里出现最多的几个为例：

| 类别 | 例子 | 为什么还在 | 能不能修 |
|:--|:--|:--|:--|
| 根本不是宏 | `\S`（§，2291 次/133 篇）、`\hbox`（1983 次/51 篇） | 内核命令，不在 432 条词表里 | 补词表即可 |
| 调用时不带花括号 | `\cat`（1478 次/3 篇，全部写作 `\cat C`） | `\newcommand{\cat}[1]{...}` 的参数是单个字符，我们只认 `{..}` | 需要支持"单 token 参数"，改动较大 |
| 没有文本宏体 | `\Qoppa`、`\Bbbk`（`\DeclareMathSymbol` 指向字体槽）；`\VN`、`\chinull`（`\NewDocumentCommand{O{} O{}}`，全可选参数） | 前者无法用文本替换表达；后者我们把两个可选参数当成必选去要，裸调用匹配不上 | 后者可以修：全可选时按 0 个必选参数处理 |
| 本篇没有定义 | `\scr`（2285 次/2 篇）、`\UN`（1065 次/1 篇） | 定义在类文件或未随稿提交的宏包里 | 只能靠补词表 |

`\mathbb`（9 万次）虽然本篇不定义，但它在词表里，不算问题。

### 仍然不做

- 单 token 参数（`\cat C`）、`\hbox to 3cm{..}` 的解包、`\over` 中缀写法。
- `\NewDocumentCommand` 全可选参数（1 篇，1249 次）。

## 2026-11-16 第四轮：全语料 5614/5614 收敛，更正上一节

上一节说剩下 4 篇"原因尚未查清"。现在查清了，**它们都是代码错误，不是开放问题**，
也不该交给 LLM：每一处都能从文本里机械地判定。

| 篇 | 原因 | 修法 |
|:--|:--|:--|
| 2004.00522、2010.06272（另 1604.07349 部分） | `biblatex.sty` 的 `\blx@bbl@warn` 宏体里写了 `\def\item{\MessageBreak-\space}`。这个定义只在该宏运行时、在一个组内生效；我们把它当成全篇定义，于是每个 `\item` 都被改写 | 新增 `definition_spans()`：被另一个定义的体包住的定义一律不读（`\newcommand`、`\def`、`\let`、`\providecommand`、`\newenvironment`、别名声明都适用） |
| 1801.04845 | `\ifthenelse` 处理有 400 次上限；这篇一个引用宏每次展开成二十多个，超限后剩余部分留到第二遍才处理 | 去掉上限；循环自然终止（每步删掉一个或越过一个）。分支内嵌套的 `\ifthenelse` 也一并处理 |
| 1604.07349 | 同上两类叠加 | 同上 |

另加一道保险：`normalize()` 四轮后仍不稳定时，在 `stats["not_converged"]` 置位，调用方不必再跑一遍才知道。

新增 3 项自测（嵌套定义不是全局的；450 个 `\ifthenelse` 全部决出；分支里的 `\ifthenelse`），共 44 项。

结果：全语料 5614/5614 不动点；401 篇抽样词表外 68886 对（上一节 69050）；13 篇基线不变。

### 词表外的名字按"谁能定"重新分类（401 篇抽样，实测）

| 类别 | 名字数 | 出现次数 | 说明 |
|:--|--:|--:|:--|
| 本篇没有定义 | 1261 | 46388 | 其中 100 个出现在 ≥5 篇，254 个在 2–4 篇，907 个只在 1 篇 |
| 本篇定义了但形式没读懂 | 167 | 15255 | `\DeclareMathSymbol`、全可选参数的 `\NewDocumentCommand` 等 |
| 本篇定义了但没展开 | 96 | 4999 | 主要是 `\cat C` 这类不带花括号的调用 |
| 内部名（含 `@`） | 69 | 2244 | `\y@ng`、`\tagform@` 等 |

## 2026-11-16 第五轮：词表外的名字，封闭的由 TeX 判，开放的交给模型

上一节只把名字分了类，没有处理。这一轮把两头都接上了：能问 TeX 的问 TeX，
问不出来的才成为问题，答案回到管线里生效。

### 判据（`scripts/tex_oracle.py`）

对每个名字问 TeX 自己：`\typeout{\meaning\name}`。

| `\meaning` 返回 | 判定 | 处理 |
|:--|:--|:--|
| `\hbox`（名字本身） | 基元命令 | `\hbox{..}` 保留参数（`unwrap`），`\cr` 整条删掉（`ignore`） |
| `\mathchar"256F` | 数学符号，第一位是类 | 保留，类为 `binop`（`allow`） |
| `macro:->\protect\mathbb` | 字体切换 | 保留，类 `font` |
| `macro:->…` | TeX 认识的宏 | 保留，类 `text`；宏体是 TeX 内部记号（`\@ifnextchar`、`##1`），不内联 |
| `undefined` | TeX 不认识 | 进下一步 |

前置导言里每个宏包都用 `\IfFileExists{..}{\usepackage{..}}{}` 包起来：本机没有
`pstricks.sty`，不包的话一次 `\usepackage` 就以 `Emergency stop` 结束，一句
`\typeout` 都到不了（第一次跑就这样丢了全部结果）。一个名字没被报告出来时，
把这一块对半拆开重跑，最多三层。

结果写进 `data/tex_names.json`：1344 个待判名字里 **404 个**由 TeX 直接判定。

TeX 树里没装那个宏包的（`\widecheck` 属 mathabx），再用 `scan_tree()` 扫
`texmf-dist` 的 700 多个 `.sty/.cls/.ltx/.def`，只认类能从定义形式直接读出来的
（`\DeclareMathSymbol`、`\DeclareMathOperator`、`\DeclareMathAlphabet`、
`\DeclarePairedDelimiter`），包在别的宏体里的定义不算。

### 管线里怎么生效（`NameTable`）

`normalize.py` 读两个文件：`data/tex_names.json`（TeX 判的）和
`data/name_answers.json`（人或模型答的）。TeX 优先，答案不会覆盖它。四个动作：

- `allow` / `font`：保留，类记进表里；这类名字不再出现在"词表外"计数中（它们
  是已知符号，不是漏读的单词）。
- `unwrap`：保留参数，丢掉名字（`\hbox to 3cm{x}` → `x`）。
- `ignore`：整条删掉（`\cr`、`\begingroup`）。
- `expand`：替换成给定宏体；宏体提到自己就拒绝。

### 开放的那些怎么答（`scripts/pending_names.py`）

```bash
# 还剩什么，带形状和实例
python3 nlprep/scripts/pending_names.py --report --step 14
python3 nlprep/scripts/pending_names.py --export pending.json --step 14 --limit 0

# 填好每条的 action（allow/font/unwrap/ignore/expand）＋ class 或 body
python3 nlprep/scripts/pending_names.py --merge pending.json
```

`--export` 只列"TeX 不认识、论文自己也没定义"的名字，每条带调用形状
（后面跟几个组、在数学里还是正文里）和最多三个真实上下文。`--merge` 会拒绝：
不属于动作枚举的、`allow` 却没给合法 class 的、`expand` 的宏体为空或提到自己的、
以及已经被 TeX 判过的名字。

本轮我用这套接口答了 18 个（`\VN`、`\UN`、`\calf`、`\Aut`、`\Z`、`\fint`、
`\widecheck`、`\slashed` …），每条都写了判据，存在 `data/name_answers.json`。

### 顺带修掉的四个内容错误

| 问题 | 规模 | 修法 |
|:--|:--|:--|
| `\xymatrix@1{..}` 的 `@1`（行列间距，单位 em）让整个图没被收进 `diagram` | 307 个 `\ar` 漏进正文 | `@` 后允许 `[A-Za-z0-9=+-<>!*.,]` 一串指令 |
| 图里的花括号不配对时 `\end{tikzpicture}` 找不到，整张图留下 | 556 个 `\draw`、383 个 `\node` | 找不到配对时取文中最后一个 `\end{env}` |
| `\labellist … \endlabellist` 是命令不是环境 | 435 个 `\pinlabel` | 单独一条 stash |
| `\mathrel{\tikz[baseline]\draw[->]…;}` 把箭头画在公式里 | 556 个 `\draw` | 行内 TikZ 到 `;` 为止整条删掉 |

### 数字（401 篇抽样，实测）

| 指标 | 本轮开始 | 现在 |
|:--|--:|--:|
| 词表外命令（篇×命令） | 68886 | **31458** |
| 词表外名字数 | 1564 | 1150 |
| 每篇中位数 / p90 | 43 / 373 | **3 / 134** |
| 由 TeX 判定的名字 | 0 | 404（抽样中出现 284 个） |
| 由答案判定的名字 | 0 | 18（抽样中出现 17 个） |
| 仍开放的名字 | 1344 | 917（14896 次） |
| 全语料不动点 | 5614/5614 | 5614/5614 |
| `articles/` 词表外 | 308 | 249 |

`--self-test`：`normalize` 50 项、`tex_oracle` 10 项，其余不变。空 display 91→92
（行内 TikZ 删掉后有一个 display 变空），行间距离散值 2446→2041。

### 仍然不做的

- xparse 全可选参数（`\NewDocumentCommand{\VN}{O{} O{}}`）：`\VN` 裸调用匹配不上，
  这类只能靠答案 `allow`，不能展开。抽样里 8 个名字、约 4000 次。
- 单 token 参数（`\cat C`）：`\cat` 1478 次，需要另写一个参数读取器。
- 剩下 333 个 `\draw`、166 个 `\node`：是行内 TikZ 里不带 `;` 或跨 `\end` 的写法，
  没把握整条删干净，留着。
- 917 个开放名字还没答；`--report` 列出的头几个（`\s`、`\calA`、`\move`、
  `\SN`、`\pSN`、`\widebar`）都是论文自己的记号，答一条就少一批。

### 补记：`pstricks` 装到 `~/texmf`，以及收集名单时踩的三个坑

**`pstricks`**：本机没装，`kpsewhich pstricks.sty` 返回空；语料里 187 篇用了
`\usepackage{pstricks}`、35 篇用了 `\begin{pspicture}`。从 CTAN 下 `base.zip`
（12 MB），用 Python 的 `zipfile` 把 36 个 `.sty/.tex/.con/.pro/.def` 解到
`/home/roger/texmf/tex/latex/pstricks/`（TEXMFHOME，不需要 sudo），`mktexlsr` 之后
`latex` 编译 `pspicture` 通过。`pstricks.sty` 的依赖 `pst-xkey.sty`、`xcolor.sty`
本来就在 `~/texmf` 里。装完之后 `\psline`、`\psframe`、`\rput`、`\uput` 都能被
TeX 判定；`\pnode` 属 `pst-node.sty`（不在 base 里），仍然未定。

**三个坑，都会静默丢名字**：

1. `\typeout` 的长行由 TeX 在任意位置折行，定界符被切开就整条读不出。原来
   `\aligned`、`\alle` 就是这么丢的。现在每个探针前后加 `^^J`，定界符永远独占一行。
2. 一个名字处于"已经被忽略/解包"的状态时，它会从输出里消失，于是下一轮收集
   *收不到它*，重建表时就把这条决定忘了——`\cr`、`\begingroup` 等 98 个基元命令
   一度因此重新出现在计数里，样本数从 31458 涨到 34727。现在收集时关掉名字表
   （`pending_names.EMPTY_TABLE`），且 `--build` 与旧文件合并（`keep_path`）。
3. 探针块里有一个名字会弄坏整次运行（不是"未定义"，是让 TeX 提前结束）。重试
   从对半拆三层改成拆八层，坏名字只连累它自己。

修完：全语料收集到 7159 个词表外名字，TeX 判定 953 个（原先 404/1344）。401 篇
抽样 31442 对 / 1150 个名字，中位数 3、p90 130；`articles/` 238 对 / 40 个。

### 补记：每篇论文自己的名字表（`papers.<id>`）

`data/tex_names.json` 是全局的，这没问题：TeX 说 `\cr` 是基元命令，在哪篇论文里都一样。
但论文自己的记号不是：`\Z` 在一篇里是整数，在另一篇里可能是某个集合。这类名字语料里
有 907 个只出现在 1 篇中，用一条全局答案去覆盖是不对的。

现在 `data/name_answers.json` 分成两节：

```json
{"names":  {"rtimes": {"action": "allow", "class": "binop"}},
 "papers": {"2309.06261": {"VN": {"action": "allow", "class": "const",
                                  "note": "this paper's remainder"}}}}
```

规则：`papers.<id>` 覆盖 `names` 里的同名答案，但**永远不覆盖 TeX 的判定**
（`NameTable._add(..., force=True)` 里唯一被拦下的情况就是 `prev == "tex"`）。

具体操作：

```bash
# 导出：只出现在一篇里的名字会自动带上 "paper": "<id>"
python3 nlprep/scripts/pending_names.py --export pending.json --step 14

# 合并：带 paper 的条目写进 papers.<id>，不带的写进 names
python3 nlprep/scripts/pending_names.py --merge pending.json

# 用某一篇自己的表跑
python3 nlprep/scripts/normalize.py paper.tex --paper-id 2309.06261

# 看某篇自己答过哪些名字
python3 -c "import sys; sys.path.insert(0,'nlprep/scripts'); import normalize as N; \
  print(N.NameTable().paper_names)"
```

自测新增 3 项（全局答案生效、论文覆盖全局答案、论文不能覆盖 TeX），共 53 项。

### 每篇论文里其实已经有一张表了

| 表 | 范围 | 存哪儿 | 谁在读 |
|:--|:--|:--|:--|
| 宏定义表（`MacroTable`） | 每篇（论文＋它自带的 `.sty`） | 运行时构造，不落盘 | `normalize.py` 展开宏 |
| 环境声明（`env_decls`） | 每篇 | 运行时 | 三条 `\newenvironment` 规则 |
| 并置读法（`paper_lexicon.json`） | 每篇 | `nlprep/out/<论文>/` | `lexicon.py`，答案存 `data/judgements.json` |
| 名字判定 | 全局 + 每篇 | `data/tex_names.json`、`data/name_answers.json` | `NameTable` |

### 接模型：本地和云端两套后端，同一条代码路径

驱动在 `pending_names.py --answer-with-model`，协议用标准库 `urllib` 实现，没有第三方依赖。

| 环境变量 | 含义 | 默认值 |
|:--|:--|:--|
| `NL_PREP_BACKEND` | 用哪个后端 | `api-openai` |
| `NL_PREP_API_BASE` | 云端 OpenAI 协议 | `https://maas.qianwenaiapi.com/compatible-mode/v1` |
| `NL_PREP_ANTHROPIC_BASE` | 云端 Anthropic 协议 | `https://maas.qianwenaiapi.com/apps/anthropic` |
| `NL_PREP_API_KEY` | key（两种协议共用） | 无 |
| `NL_PREP_API_MODEL` | 模型名 | `qwen3.7-flash` |
| `NL_PREP_LOCAL_BASE` | 本地部署（Ollama 等 OpenAI 兼容） | `http://127.0.0.1:11434/v1` |
| `NL_PREP_LOCAL_KEY` | 本地 key，通常留空 | 无 |
| `NL_PREP_LOCAL_MODEL` | 本地模型名 | `qwen3:8b` |

`NL_PREP_BACKEND` 取 `api-openai`（**OpenAI 协议**）、`api-anthropic`（**Anthropic 协议**）、
`local-openai`（**本地部署**）。三个走同一个函数，区别只有 url 拼接和鉴权头：
OpenAI 是 `POST {base}/chat/completions` + `Authorization: Bearer`，Anthropic 是
`POST {base}/v1/messages` + `x-api-key` + `anthropic-version`。

```bash
export NL_PREP_API_KEY=sk-...
# 1. 先量一下这个后端值不值得信：拿 TeX 已判定的 953 个名字当标注集
python3 nlprep/scripts/pending_names.py --calibrate --limit 40
# 2. 答题
python3 nlprep/scripts/pending_names.py --export pending.json --step 14
python3 nlprep/scripts/pending_names.py --answer-with-model pending.json
# 3. 校验后并入（不合格的会被拒绝并列原因）
python3 nlprep/scripts/pending_names.py --merge pending.json
```

`--dry-run` 只打印将要发送的提示，不联网。回答里每条会带
`"by": "model:<backend>:<model>"`，能看出是谁答的。

已用一个本地假服务器验证过两条协议（url、鉴权头、请求体、解析、写回、合并都走通）。

### 设置 key：三种方式，按可靠程度排

`pending_names.py` 读设置时先看真环境变量，再看环境文件（`$NL_PREP_ENV_FILE`、
`~/.config/nlprep/env`、`./.env`，先命中者生效）。环境变量优先。

**1. 环境文件（推荐）**——`wsl.exe --exec bash -c` 是非交互 shell，不读 `~/.bashrc`，
所以写进 bashrc 的 `export` 在这种调用里看不到；环境文件不受这个影响。

```bash
mkdir -p ~/.config/nlprep
cat > ~/.config/nlprep/env <<'EOF'
NL_PREP_API_KEY=sk-你的key
NL_PREP_API_MODEL=qwen3.7-flash
EOF
chmod 600 ~/.config/nlprep/env     # 只有自己能读
```

**2. 单次命令**——只在这一次运行里有效，不落到任何文件：

```bash
NL_PREP_API_KEY=sk-你的key python3 nlprep/scripts/pending_names.py --calibrate --limit 20
```

注意这会留在 shell 历史里；`echo $NL_PREP_API_KEY` 之后记得 `history -d`。

**3. 从 Windows 侧传进来**——WSL 默认不继承 Windows 环境变量，要显式声明：

```powershell
setx NL_PREP_API_KEY "sk-你的key"
$env:WSLENV = "NL_PREP_API_KEY/u"
wsl.exe --exec bash -c "cd /home/roger/gted && python3 nlprep/scripts/pending_names.py --calibrate --limit 20"
```

`/u` 表示把变量带进 WSL。这条依赖 `WSLENV` 在每次调用时都存在，容易忘，所以只作备选。

`.env`、`nlprep/.env` 已加进 `.gitignore`；`data/` 里存的是答案，不含 key。

## 2026-11-16 整理：删掉旧产物，留下最新结果

删掉的（都在 `.gitignore` 里，`grep` 确认管线代码不引用）：

| 路径 | 大小 | 是什么 |
|:--|--:|:--|
| `.audit/` | 34M | 早前一轮的编译核查产物（`.aux`/`.log`/`.pdf`），15 篇 |
| `.fetch/` | 37M | 下载缓存（`src.bin`）；15 篇里有 8 篇没进 `newarticle/`，arXiv 按 id 可重下 |
| `.tmp/` | 6.2M | 抓取阶段草稿（`cand.tsv`、`feed.xml`、`format_growth.png`） |
| `/tmp/*.json`、`/tmp/*.py`、`/tmp/*.log` | 约 2M | 本次会话的中间测量（`m8`–`m15`）、名字清单、诊断脚本、假服务器 |

留下的（当前结果，不能删）：

| 路径 | 内容 |
|:--|:--|
| `data/tex_names.json` | 7159 个词表外名字，953 个由 TeX 判定 |
| `data/name_answers.json` | 18 条全局答案 + `2309.06261` 的 1 条每篇答案 |
| `data/judgements.json`、`judgements_roles.json` | 人工判定，逐条不可重建 |
| `out/<论文>/` | 4 篇样例输出，含人工判定；重跑会让 `fid` 位移，判定挂到别的公式上 |
| 本文档 | 历次修复与数字 |

删除前后自测都是 53 + 10 项全绿，工作树干净。

## 2026-11-16 端到端：20 篇跑完整流程

选法：`manifest.tsv` 每 280 篇取 1 篇（`--step 280`），得到 20 篇，覆盖面而不是
挑好跑的。驱动是新增的 `scripts/run_corpus.py`，四段依次跑，每段记退出码、耗时和
该段的产出数字，写 `reports/run20-summary.json`。

```bash
python3 nlprep/scripts/run_corpus.py --step 280 --limit 20 --out /tmp/run20
```

### 结果：20/20 全部走完，没有一处需要人工

| 阶段 | 成功 | 中位耗时 | 最长 |
|:--|--:|--:|--:|
| `normalize.py` | 20/20 | 0.2s | 1.6s |
| `latex2nl.py` | 20/20 | 0.2s | 0.8s |
| `lexicon.py` | 20/20 | 0.1s | 0.2s |
| `roles.py` | 20/20 | 0.0s | 0.1s |

合计：2253 条宏定义、260 个 `\newtheorem` 环境、11572 句、30978 个公式；`lexicon` 留给人/
模型的开放构造 1787 条，`roles` 的候选 1239 条——这两类本来就是设计上要人判的，
不是失败。抽样的词表外命令合计 532 次（这 20 篇里没有一篇不收敛）。

| paper | ok | macros | newthm | envdecl | outside | sentences | formulas | lexicon open | roles cand |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|
| 0708.2512 | y | 9 | 13 | 0 | 0/0 | 776 | 2659 | 90 | 83 |
| 1504.04132 | y | 38 | 7 | 0 | 0/0 | 224 | 549 | 99 | 44 |
| 1512.07573 | y | 98 | 8 | 2 | 19/210 | 953 | 1636 | 41 | 2 |
| 1607.08880 | y | 59 | 17 | 0 | 0/0 | 405 | 920 | 65 | 18 |
| 1702.02560 | y | 292 | 19 | 0 | 0/0 | 64 | 217 | 11 | 3 |
| 1708.05648 | y | 100 | 14 | 0 | 3/127 | 566 | 1458 | 201 | 54 |
| 1802.02089 | y | 57 | 7 | 0 | 0/0 | 636 | 1920 | 100 | 105 |
| 1808.01468 | y | 133 | 11 | 1 | 1/36 | 1305 | 3165 | 211 | 421 |
| 1901.04848 | y | 169 | 17 | 1 | 9/81 | 2017 | 6197 | 174 | 160 |
| 1906.11723 | y | 91 | 13 | 0 | 1/3 | 177 | 325 | 9 | 6 |
| 1912.05938 | y | 30 | 2 | 0 | 1/1 | 996 | 2418 | 58 | 62 |
| 2006.04872 | y | 73 | 14 | 1 | 1/3 | 652 | 1237 | 46 | 22 |
| 2011.07716 | y | 175 | 19 | 0 | 7/31 | 351 | 1150 | 75 | 25 |
| 2105.02998 | y | 149 | 15 | 0 | 1/2 | 451 | 1281 | 47 | 50 |
| 2111.12660 | y | 174 | 23 | 0 | 0/0 | 6 | 7 | 0 | 0 |
| 2206.12386 | y | 112 | 13 | 0 | 11/24 | 348 | 1690 | 191 | 36 |
| 2301.01196 | y | 145 | 22 | 1 | 0/0 | 434 | 843 | 51 | 27 |
| 2307.14871 | y | 268 | 9 | 1 | 0/0 | 208 | 492 | 47 | 61 |
| 2402.19174 | y | 38 | 8 | 0 | 2/11 | 585 | 1578 | 76 | 31 |
| 2410.11622 | y | 43 | 9 | 0 | 3/3 | 418 | 1236 | 195 | 29 |

### 每篇的表确实建起来了

`normalize.py` 每篇都从"论文 + 它自带的 `.sty`"读宏定义，`table` 一列是读到的条数
（9–98 条不等），`newthm` 是 `\newtheorem` 声明的环境。这些是运行时构造的，
不落盘；要留下证据就把 `--stats` 的 JSON 存下来。

### 这一跑抓出两个真 bug

| bug | 现象 | 根因 | 修法 |
|:--|:--|:--|:--|
| `--paper-id` 没接线 | 加了参数但每篇的答案完全不生效：1512.07573 的词表外占用 880 次，答了 5 个 `ignore` 也没变 | `main()` 里先 `Normalizer(paper=…)`，紧接着又 `n = Normalizer()` 覆盖了 | 删掉重复赋值；`--check` 与收敛检查也改用同一张表 |
| 模型的 `expand` 可能是占位符 | Qwen 给 `\Set` 的宏体是 `\left\{ \begin{array}{} ... \end{array} \right.`——中间是三个点 | 合并时只检查了非空、不自引用 | 新增 `_plausible_body()`：含省略号、花括号不配对、含 `@`、超过 160 字符一律拒绝；已把这条从数据里删掉 |

修完再跑同一批：1512.07573 从 880 次降到 210 次，20 篇合计 532 → 532 次，四段仍然全绿。

### Qwen 能不能胜任（`--calibrate`，12 个 TeX 已判定的名字）

| 指标 | 结果 |
|:--|:--|
| 动作一致 | 10/12 = 83.3% |
| 类一致 | 8/12 = 66.7% |

答错的 5 处：

| 名字 | Qwen | TeX |
|:--|:--|:--|
| `\xspace` | ignore | allow/text（是个文本宏，该保留） |
| `\bigm` | allow/separator | allow/text |
| `\multicolumn` | unwrap | ignore |
| `\Bbbk` | allow/const | allow/close |
| `\heartsuit` | allow/const | allow/binop |

其中 `\Bbbk`、`\heartsuit`、`\bigm` 三处的"不一致"其实是**TE 的原子类 ≠ 语义类**：
TeX 记的是排版类（`\Bbbk` 在 amssymb 里声明成 close），Qwen 给的是"域 k 这个符号"。
所以类一致率 66.7% 偏低是度量问题，动作一致率 83.3% 才有意义。真正该记在模型账上
的是 `\xspace`（该保留却判成丢弃）和 `\multicolumn`（两个答案都不对）。

实际答题 6 个：5 个 texdraw 画图命令（`\bsegment`、`\esegment`、`\fcir`、`\lvec`、
`\move`）判 `ignore` 并写明"texdraw 环境里的画图命令，不属于数学内容"——**判对了**，
但更该在代码里把 `texdraw` 归成 `diagram` 类环境；1 个 `\Set` 给了占位符宏体，已被拒。

结论：动作层面够用（83% 且错的地方可识别），但不能直接信任它的 `expand` 宏体；
`texdraw` 这类问题说明"先修代码、再问模型"的顺序不能颠倒。

## 2026-11-16 步骤 2、3：接上规范输入，并给开放问题切锚定窗口

### 步骤 2：`latex2nl.py --canonical`

问题：normalize 把 `\begin{lemma}` 变成 `\begin{statement}{lemma}`，latex2nl 不认识，
整块退化成普通文字，被句号切成 14 词一片。

做法：

1. `--canonical` 把 `statement` 加进 `unit_envs`；
2. `_units_in_chunk` 读 `\begin{statement}{lemma}` 的花括号，**unit 名取 `lemma`**
   （外面那层 `statement` 只用来找 `\end`），这样标题、`proof of …`、角色规则都照旧；
3. `display`/`grid`/`list` 不进 unit，而是分别进 `MATH_ENVS`/`MATH_INNER_ENVS`/`LIST_ENVS`。
   这一条一开始我归错了（把三个都当单元），结果 1504.04132 的公式从 549 掉到 434；
   改正后回到 548。

单篇（0708.2512）：

| 输入 | 句 | 公式 | 词/句 | definition | assumption |
|:--|--:|--:|--:|--:|--:|
| 原始 `.tex` | 776 | 2659 | 16.7 | 60 | 7 |
| normalize 后，不加开关 | 1140 | 2588 | 14.6 | 46 | 6 |
| normalize 后 `--canonical` | 839 | 2580 | 19.7 | 65 | 7 |

20 篇（`--l2n canonical`，管线已接上）：

| 指标 | 原始输入 | 规范输入 |
|:--|--:|--:|
| 句 | 11572 | 13177 |
| 公式 | 30978 | 33494 |
| roles 候选 | 1245 | 1328 |

2111.12660 原来在原始输入上只出 6 句 7 个公式（几乎没读到），规范输入下是 828 句、
2415 个公式——这是接上之后最实质的一处修复。句数涨 7%（扣掉这篇）里有一部分没解释清楚，
比如 1912.05938 从 996 涨到 1163。

### 步骤 3：`roles.py` 的锚定窗口 + 按块分组

`build_todo` 现在给每条候选带 `window`：**上一句 + 标好目标公式的这一句 + 下一句**。
三段都是既有句子边界切的，没有任何判断：

```json
"window": ["It can be carried out in finitely many steps, and often by hand.",
           "Let MATH15 be … with degree <<MATH16>>, and MATH17 the set …",
           "Then the aim of this paper is to give a description …"]
```

导出时按块分组：`meta` 里给出 `blocks` 和 `items_per_block`。0708.2512 是 **94 条候选
分在 37 个块里**（每块 2.5 条，最大一块 11 条），所以按块提问是 37 次而不是 94 次。

试跑一块（`eq.6.1.1/item5`，11 个公式）：Qwen 一次请求答完 11 条，introducer 一律
`We put`；合并后 `roles.json` 从 35 条变 46 条，11 条 `final=constraint` 写进去了。

**但有个警告**：这 11 条机械角色全是 `proposition`，模型全判成 `constraint`，11/11 不一致。
要么这一块里机械启发式确实错了，要么模型对"约束"过于宽松。要判定得拿 `data/judgements.json`
里已有人工判定的 388 条做对照，这一步还没做。

### 已知的粗糙处

- `--canonical` 在 `main()` 里改 `MATH_ENVS` 等模块级元组（命令行路径专用，进程结束即弃）；
  库调用要走这个开关得自己设置。
- 句数在个别论文上反而变多，没查清。
- 按块提问的驱动还是临时脚本，没进仓库；`roles.py` 只提供了 `window` 和 `blocks`。

### 收尾：那 11 条、"句数变多"、按块提问的驱动、`--canonical` 的全局量

**11 条 `We put …` 的正确处理是不问。** 原文是 `We put Z := \{…\}` 和
`We put #(I_u)=r_u+1, (x_i)=…, …, |x|=\max…`——这是**用赋值定义对象**，公式本身就是被
定义的那个，既不是"条件"也不是"断言"。`roles.py` 的答案集只有
`constraint/proposition/unsure`，机械判 `proposition`、Qwen 判 `constraint`，两边都被迫选错。

修法两步，都机械：

1. 公式体里有 `:=` / `\coloneqq` / `\overset{def}{=}` → 它在定义，不是候选；
2. 句子本身是"put/set/write/define + 一串公式占位符"（`We put MATH1457.`，
   `We put MATH1504, …, and MATH1513.`）→ 这些公式都在被定义。

第 2 条一开始只写了"单个公式"的形式，结果 11 条里还剩 10 条在问——多公式那一句
（`We put MATH1504, …, and MATH1513.`）没被识别。改成提取整串 id 后，11 条全部消失
（0708.2512 候选 76 → 59）。

**"句数变多"查清了：整段只有公式的"句子"。** 占位符本身是 `MATH1000`，四个字母，
所以"这一句里至少要有两个字母"的过滤放过了它。1912.05938 的 996 → 1163 里多出来的
正是这些只在段落里独立成行的 display。修法：判断前先把占位符去掉再查字母。
20 篇合计句数 13177 → 12570（原始输入 11572），roles 候选 1240。

**按块提问的驱动进了仓库**：`scripts/ask_roles.py`

```bash
python3 nlprep/scripts/ask_roles.py --export /tmp/todo.json nlprep/out/*/formulas.json
python3 nlprep/scripts/ask_roles.py --answer /tmp/todo.json      # 一块一次请求
python3 nlprep/scripts/ask_roles.py --compare /tmp/todo.json     # 和人工答案对照
```

**`--canonical` 的全局量**：`display`/`grid`/`list` 被没有 `self` 的模块级函数读取
（数学区间查找、列表切分），只能加在模块级。现在收成一个具名入口
`use_canonical_names()`，注释写明"按设计是进程级，本文档一条论文一个进程"。

**对照实验（决定性的一次）**：`judgements_roles.json` 里人工判过 35 条，清洗后可与
模型比较的有 31 条（6 条被上面两条规则正确地移出候选）：

| 谁 | 与人工一致 |
|:--|--:|
| Qwen（按块提问 + 锚定窗口） | 21/31 = **68%** |
| 机械角色（前一个词 + 公式形状） | 19/31 = **61%** |

差 2 条，n=31，**不足以说明模型更好**。而且模型的错法有系统偏向：10 处错误里 8 处是
"机械说 proposition、人工也说 proposition，模型说 constraint"——它对"约束"过于宽松。
上一轮（过滤前，n=37）它还是 57% 对 68%，说明这个差异在样本量下不稳定。

结论：角色判定这一层，**先把机械规则修好（这次两条规则就是），模型只作为争议项的
第二意见，不要全量替换**。全量跑 1240 条候选目前没有依据。

### 提示词：能预定，而且决定成败

上一轮我说"模型 68%、机械 61%，不足以说明模型更好"。那是**提示词写错**的结论。

人工判定的 `note` 里写明了他们的约定：

| 句子 | 人工 | note |
|:--|:--|:--|
| `Let <<n≥2>>.` | constraint | 对 n 的范围限制 |
| `and put <<[K]>>` | proposition | 定义了 [K] |
| `and set <<W>>` / `and <<d>>` | proposition | 定义了 W / d |
| `with <<h∈…>>` | constraint | 对 h 的范围条件 |

即：**限制已有变量范围的 → constraint；命名/定义一个对象、或断言某事 → proposition**。
我上一版提示词写成"只是命名或定义 → unsure"，模型照做，于是错的全是 `unsure`。

改成正确约定后，同一批 15 条评分项（few-shot 示例取自另外 16 条，评分集不重叠）：

| 提示词 | 与人工一致 |
|:--|--:|
| bare（一句话） | 7/15 = 47% |
| **taught（写清上面那张表）** | **14/15 = 93%** |
| few-shot（+6 个示例） | 14/15 = 93% |
| 机械规则（前一个词 + 公式形状） | 8/15 = 53% |

示例并不额外加分（93% 已经是上限附近），**关键是把约定写清**。剩下那一条：
`Let <<MATH10>> be the substack where the domain curve is smooth.` 人工说 constraint，
模型说 proposition——这句本身两可。

新措辞已写进 `roles.py` 的 `INSTRUCTIONS`，导出的 `todo.json` 自带这段说明，所以
"预定提示词"是默认行为，不需要每次额外拼。

样本只有 15 条，全量之前应当把人工答案扩到 100 条以上再测一次。

### 这一轮修掉的机械规则

按 20 篇输出把剩余的词表外名字分桶（共 488 次）：

| 桶 | 次数 | 例子 | 处理 |
|:--|--:|:--|:--|
| 真·未知 | 309 | `B` 125、`mathbbe` 91、`Set` 42 | 未修，见下 |
| 导言残留 | 60 | `linespacing` 36、`z@` 12、`@plus` 12 | 已修：`\@startsection` 连同其参数、`\z@{…}` 整组、长度名、只剩数字的组 |
| 图画命令 | 57 | `htext`、`avec`、`clvec`、`setunitscale` | 已修：`texdraw`/`xypic`/`pspicture`/`asy` 等归入 `diagram` |
| 内部名 | 48 | 含 `@` 的名字 | 部分随上面两条消失 |
| 宏包设置 | 10 | `ytableausetup` | 已修：加进 `BARE_ONE`，连参数一起删 |
| 图画环境内 | 4 | `arrowheadsize` | 归入图后不再出现在计数里 |

合计 **488 → 325 次，49 → 32 个名字**（单篇 1512.07573 从 210 降到 129）。

**还没修的大头**：`\B C`、`\mathbbe…`、`\Set{x|…}` 这类**不带花括号的单 token 参数**
（`\B` 125 次、`mathbbe` 91、`Set` 42）。这不是"未知名字"，是我们只认 `{…}` 当参数。
要修就得给 `_expand_one` 加一个单 token 参数读取器，是下一步该做的事。

### 提示词：能预定，而且决定成败

上一轮我说"模型 68%、机械 61%，不足以说明模型更好"。那是**提示词写错**的结论。

人工判定的 `note` 里写明了他们的约定：

| 句子 | 人工 | note |
|:--|:--|:--|
| `Let <<n≥2>>.` | constraint | 对 n 的范围限制 |
| `and put <<[K]>>` | proposition | 定义了 [K] |
| `and set <<W>>` / `and <<d>>` | proposition | 定义了 W / d |
| `with <<h∈…>>` | constraint | 对 h 的范围条件 |

即：**限制已有变量范围的 → constraint；命名/定义一个对象、或断言某事 → proposition**。
我上一版提示词写成"只是命名或定义 → unsure"，模型照做，于是错的全是 `unsure`。

改成正确约定后，同一批 15 条评分项（few-shot 示例取自另外 16 条，评分集不重叠）：

| 提示词 | 与人工一致 |
|:--|--:|
| bare（一句话） | 7/15 = 47% |
| **taught（写清上面那张表）** | **14/15 = 93%** |
| few-shot（+6 个示例） | 14/15 = 93% |
| 机械规则（前一个词 + 公式形状） | 8/15 = 53% |

示例并不额外加分（93% 已经是上限附近），**关键是把约定写清**。剩下那一条：
`Let <<MATH10>> be the substack where the domain curve is smooth.` 人工说 constraint，
模型说 proposition——这句本身两可。

新措辞已写进 `roles.py` 的 `INSTRUCTIONS`，导出的 `todo.json` 自带这段说明，所以
"预定提示词"是默认行为，不需要每次额外拼。

样本只有 15 条，全量之前应当把人工答案扩到 100 条以上再测一次。

### 这一轮修掉的机械规则

按 20 篇输出把剩余的词表外名字分桶（共 488 次）：

| 桶 | 次数 | 例子 | 处理 |
|:--|--:|:--|:--|
| 真·未知 | 309 | `B` 125、`mathbbe` 91、`Set` 42 | 未修，见下 |
| 导言残留 | 60 | `linespacing` 36、`z@` 12、`@plus` 12 | 已修：`\@startsection` 连同其参数、`\z@{…}` 整组、长度名、只剩数字的组 |
| 图画命令 | 57 | `htext`、`avec`、`clvec`、`setunitscale` | 已修：`texdraw`/`xypic`/`pspicture`/`asy` 等归入 `diagram` |
| 内部名 | 48 | 含 `@` 的名字 | 部分随上面两条消失 |
| 宏包设置 | 10 | `ytableausetup` | 已修：加进 `BARE_ONE`，连参数一起删 |
| 图画环境内 | 4 | `arrowheadsize` | 归入图后不再出现在计数里 |

合计 **488 → 325 次，49 → 32 个名字**（单篇 1512.07573 从 210 降到 129）。

**还没修的大头**：`\B C`、`\mathbbe…`、`\Set{x|…}` 这类**不带花括号的单 token 参数**
（`\B` 125 次、`mathbbe` 91、`Set` 42）。这不是"未知名字"，是我们只认 `{…}` 当参数。
要修就得给 `_expand_one` 加一个单 token 参数读取器，是下一步该做的事。

### 单 token 参数：`\B C` 这类调用现在能展开了

TeX 的参数不一定要花括号：`\def\B#1{\mathbf{#1}}` 既可以用 `\B{C}` 调用，也可以用
`\B C`。我们原来只认 `{…}`，于是 `\B C`、`\mathbbe n`、`\Set{x \mid …}` 全都没展开，
这些名字就被当成"论文的未知命令"（20 篇里 `\B` 125 次、`\mathbbe` 91、`\Set` 42）。

新增 `_single_token_end()`：按 TeX 的规则取一个 token——一个字符，或一个控制序列
（`\B\Gamma`）。同时立了道闸门 `NOT_AN_ARGUMENT`：`\B}`、`\B\end{x}`、`\B&` 不算参数，
否则会把文档结构（右花括号、`\end`、对齐符）当成参数吃掉。

自测加了 7 条覆盖：字母、控制序列、前置空格、两个单 token 参数、右花括号、`\end`。

结果（20 篇）：

| 指标 | 之前 | 现在 |
|:--|--:|--:|
| 词表外命令（篇×命令） | 317 | **180** |
| 词表外名字数 | 31 | **26** |

单篇：1708.05648 从 125 降到 0，2105.02998 从 2 降到 0。

验收：`latex2nl`/`normalize`/`roles`/`tex_oracle` 自测全通过，20 篇四段全绿。
