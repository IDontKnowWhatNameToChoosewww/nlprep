# nlprep — LaTeX 数学论文 → 解析器输入 + 公式表

给 DepCCG / SPRING 喂论文之前的预处理层。目标不是"读懂数学"，而是把一篇 `.tex` 变成两份东西：

- **纯文本句子流**（一句一行），句式还能被句法/语义解析器处理；
- **公式表**（JSON），每个公式带上它在句中扮演的角色和上下文，供后面的公式解析器建树，再按占位符接回去。

第一次接手先看 [`HANDOVER.md`](HANDOVER.md)：状态、设计决策的理由、踩坑清单、下一步。这份 README 讲用法。

**已经跑过四篇论文**，每篇一个文件夹（见 [`out/README.md`](out/README.md)）：

| 文件夹 | 论文 | 句子 | 公式 | 待确认 |
|:--|:--|--:|--:|--:|
| `out/Norin_Antipodal-2/` | `../Norin_Antipodal-2.tex` | 206 | 313 | 5 |
| `out/arXiv-2610.02325v1/` | `../arXiv-2610.02325v1.tar.tex` | 653 | 1588 | 12 |
| `out/arXiv-2412.10879v2/` | `../arXiv-2412.10879v2.tex`（另需 `algtop.sty`） | 843 | 2087 | 30 |
| `out/quasimap/` | `../quasimap.tex` | 1314 | 2987 | 9 |

四篇的并置读法、公式角色、文本槽短语都已经判完，待判清单为空。前三个脚本各带 `--self-test`。

## 目录

```
nlprep/
├── README.md     用法
├── HANDOVER.md   交接：状态、决策理由、踩坑、下一步
├── OPEN.md       还没修的清单：证据、落点、建议顺序
├── DESIGN.md     为什么这么设计（文档索引在 §七）
├── SPLITTING.md  切分层：句子/环境/边界
├── RULES.md      遇到一种构造怎么判
├── GAPS.md       放过点与检查 C1–C16
├── scripts/      可执行脚本，只依赖标准库
│   ├── latex2nl.py     .tex → 句子流 + 公式表
│   ├── lexicon.py      两层词表：并置（2n / p(y) / xy）怎么读
│   ├── roles.py        公式角色：条件还是断言
│   └── review_tokens.py  生成人工复核表
├── data/         跨论文复用的固定数据，随仓库保存
│   ├── latex_lexicon.json   LaTeX 层词表（所有论文共用）
│   ├── slot_roles.json      公式里 `\text{...}` 短语的角色（跨论文复用）
│   ├── judgements.json      并置读法的判定结果
│   └── judgements_roles.json 公式角色的判定结果
└── out/          每篇论文一个文件夹，可以整个删掉重建
    ├── README.md        四篇的数字对照与复现命令
    └── <论文名>/        该篇的全部产物
```

脚本里的默认路径都相对脚本自身解析，不依赖当前目录：在 `nlprep/` 下跑和在其他任何目录下跑结果一样。

## 快速开始

一条命令跑完一篇：归一化 → 切句 → 词表 → 问模型（构造读法、槽角色、公式角色、未知名）
→ 合并答案 → 保真门 → 汇总。

```bash
sh nlprep.sh paper ../selecta.tex              # 全链路（会调用模型）
sh nlprep.sh paper ../selecta.tex --no-ask     # 只跑管线
sh nlprep.sh paper ../selecta.tex --clean      # 先删输出再跑
sh nlprep.sh corpus --limit 20                 # 同一套流程跑语料
sh nlprep.sh check                             # 全部自检 + 探针
sh nlprep.sh status                            # 磁盘上有哪些运行、各多少句/公式
sh nlprep.sh clean all                         # 删掉 test-*/ 下的输出
```

答案文件按批次落盘、可断点续问：网络断了重跑同一条命令即可，不会丢已有答案。

手工分步（调试时用，`cd ~/gted/nlprep`）：

```bash
python3 scripts/latex2nl.py --self-test                    # 合成例子自检
python3 scripts/latex2nl.py ../Norin_Antipodal-2.tex -o out/Norin_Antipodal-2/
python3 scripts/lexicon.py out/Norin_Antipodal-2/formulas.json
python3 scripts/roles.py out/Norin_Antipodal-2/formulas.json \
        out/Norin_Antipodal-2/sentences.jsonl
python3 scripts/review_tokens.py out/Norin_Antipodal-2/sentences.jsonl \
        -o ../Norin_Antipodal-2.md
```

只用标准库，Python ≥ 3.8。

### 换一篇论文

产物另开文件夹，且**不要**复用 `data/` 里的判定：

```bash
python3 scripts/latex2nl.py ../paper.tex -o out/paper/
python3 scripts/lexicon.py out/paper/formulas.json --no-judgements
python3 scripts/roles.py out/paper/formulas.json out/paper/sentences.jsonl --no-judgements
python3 scripts/review_tokens.py out/paper/sentences.jsonl -o ../paper.md
```

`--no-judgements` 不是可选项：并置读法按构造签名存（`x · y`），公式角色按编号存（`MATH65`），两个键都不是论文唯一的。换一篇论文时 `x · y` 可能正是乘法，`MATH65` 可能是完全另一个公式——复用会把上一篇的答案套到这一篇上，而且不会报错。

判完之后把答案并进 `out/paper/`，再决定是复制进 `data/` 还是另建一份。

## 输出

每篇论文的产物都在自己的文件夹里，下面以 `out/<论文>/` 表示。

| 文件 | 内容 |
|:--|:--|
| `out/<论文>/sentences.txt` | 一句一行，按论文顺序 |
| `out/<论文>/sentences.tok.txt` | 同一批句子，已分好词、用单空格分隔。直接喂 DepCCG |
| `out/<论文>/sentences.jsonl` | 每句的元数据：`sid` / `unit` / `env` / `section` / `title` / `speech_act` / `formulas` / `tokens` / `words` / `flags` |
| `out/<论文>/formulas.json` | 公式表，见下 |
| `~/gted/<论文>.md` | 分词与公式角色的人工复核表，由 `review_tokens.py` 生成（放在论文 `.tex` 旁边，不在 `out/` 里）|
| `out/<论文>/paper_lexicon.json` | 本篇的两层词表结果，由 `lexicon.py` 生成 |
| `out/<论文>/roles.json` / `role_todo.json` | 公式角色的第二意见和待判清单，由 `roles.py` 生成 |
| `out/<论文>/sentence_todo.json` | 待判的句子边界，见「句末标点」；全部判完时这个文件不存在 |
| `out/<论文>/unresolved.log` | 没有把握、留给人看的东西。空文件才是理想的 |

公式表一条记录：

```json
{
  "id": "MATH31",
  "raw": " d=K-1.",
  "expanded": "d=K-1",
  "kind": "display",
  "role": "proposition",
  "env": "equation",
  "label": "eq:goal",
  "affix": null,
  "trailing_punct": ".",
  "side_conditions": ["(1\\le i\\le d)"],
  "text_slots": [],
  "top_relation": {"symbol": "=", "lhs": "d", "rhs": "K-1"},
  "flags": ["relation_chain"],
  "unit": "eq:goal 所在的 unit",
  "context_before": "…and set",
  "context_after": "，",
  "ref_target": null,
  "ref_kind": null
}
```

带文字槽的记录（`\text{...}` 被换成 `<TXT1>`）：

```json
{
  "id": "MATH70",
  "expanded": "u\\longmapsto(\\ell_1(u),\\ldots,\\ell_h(u)) \\quad<TXT1>\\min\\{h,r\\}<TXT2>U",
  "text_slots": [
    {"id": "MATH70.t1", "raw": "has rank ", "role": "predicate",
     "before": ")\\bigr) \\quad", "after": "\\min\\{h,r\\}\\te"},
    {"id": "MATH70.t2", "raw": " on ", "role": "predicate_part",
     "before": "T1>\\min\\{h,r\\}", "after": "U"}
  ]
}
```

`text_slots[].role` 是这段英文在公式里的语法身份，取值封闭在一张表里：

| 角色 | 意思 | 例子 |
|:--|:--|:--|
| `condition` | `\{x \mid …\}` 里的条件 | `the image of $\xi$ … lies in $\mathfrak Z_{(i)}$` |
| `proposition` | 一个完整命题 | `\iff` 两侧的 `$E$ is a fixed tail` |
| `predicate` | 谓词或关系 | `has rank`、`is mapped to`、`is maximal among` |
| `predicate_part` | 谓词的介词部分 | `on` |
| `guard` / `consequent` | if-then 的两半 | `if` / `then` |
| `scope` | 量词 | `for`、`for all`、`for every` |
| `connective` | 连接词 | `and`、`or` |
| `restriction` | 限定 | `where` |
| `default` | 其余分支 | `otherwise` |
| `label` | 下标里的名字，不是陈述 | `-Comod` |
| `text` | 只是行文，不带结构 | `possibly` |

这些判断**只需要公式本身**，所以不写在代码里，也不靠不断加长的短语表：它们存在 `data/slot_roles.json`（短语 → 角色，跨论文复用）。遇到表里没有的短语，脚本列进 `<out>/slot_todo.json`，判完用 `--merge-slot-answers` 并回表里，下次所有论文都认得。

```bash
python3 scripts/latex2nl.py ../x.tex -o out/x/            # 产出 out/x/slot_todo.json
python3 scripts/latex2nl.py ../x.tex -o out/x/ \
        --merge-slot-answers out/x/slot_todo.json         # 并进 data/slot_roles.json 并重跑
```

四篇论文一共 86 个文本槽、25 个不同短语，已经全部判完。`predicate` 槽算作公式的关系，进 `top_relation`（`symbol` 是原短语）；其他槽不算关系。

**直立体名字不是文字槽。** `\textup{Ric}(S)`、`\textup{id}`、`C_{\textup{PIC}}` 是作者用文本命令排的数学名字，等价于 `\operatorname{Ric}`。判别规则（`is_operator_name`）只有两条：花括号里是**不含空格**的单个词（至少两个字符），且不是 `TEXT_ROLE_HINTS` 里的虚词。满足就原地改写成 `\operatorname{...}` 留在公式里，`raw` 不动；运行结束时打印一行清单（`upright names read as operators: Ric x368, …`），同一份清单也在 `paper_lexicon.json` 的 `operators` 里。清单就是复核入口：里面出现英文实词（`even`、`odd`）说明判错了。

`role` 的取值：

| role | 含义 | 下游怎么用 |
|:--|:--|:--|
| `term` | 名词性的量：`$Q_d$`、`$p(y)$` | 公式树直接挂到占位符处 |
| `proposition` | 一个断言：`$c_0=1$` | 公式树的根就是命题节点 |
| `constraint` | 绑定变量的范围/条件：`$d\ge1$`、`$n\ge2$` | 不进句子，作为假设；`top_relation` 已拆成 lhs/op/rhs |
| `sequence` | 列举：`$C_1,\ldots,C_r$` | 复数名词，或展开成多个量 |
| `modifier` | 连字符修饰语：`$i$-face` | 文本里已合并成 `MATH7-face` 一个词元 |
| `piecewise` | `cases` 分段定义 | 需要单独的 cases 节点 |

## 命令行选项

| 选项 | 作用 |
|:--|:--|
| `--proposition-form {bare,holds}` | 命题占位符是否补一个动词：`MATH12` 或 `MATH12 holds`。默认 `bare` |
| `--max-words N` | 超过 N 词打 `too_long_for_spring` 标记（SPRING 会静默丢弃 >100 词的句子）。默认 90 |
| `--no-merge-display` | 行间公式一律独立成句，不并入前一句 |
| `--no-split-qquad` | 一个行间里的多条公式不再按 `\qquad` 拆开 |
| `--no-tok` | 不写 `sentences.tok.txt` |
| `--tok-mode {ptb,space}` | `ptb`（默认）把标点拆成独立词元，与 CCGbank 一致；`space` 只按空白切 |
| `--sentence-todo PATH` | 待判句末标点的清单，默认 `<out>/sentence_todo.json` |
| `--merge-sentence-answers PATH` | 读回答好句子边界的清单，按 `join` 合并 |
| `--slot-todo PATH` | 待判角色的文本槽短语，默认 `<out>/slot_todo.json` |
| `--merge-slot-answers PATH` | 把回答并进 `data/slot_roles.json` |
| `--slot-table PATH` | 短语 → 角色表，默认 `data/slot_roles.json` |
| `--style PATH` | 额外读一个 `.sty`；论文自己目录里 `\usepackage` 的包会自动读 |

## 换一篇论文

论文的定理环境、算子宏大多不在 `.tex` 里，而在它自己的 `.sty` 里。脚本会自动展开 `\usepackage{…}` 指向的本地 `.sty`（在当前目录里找同名的 `.sty`），把 `\newcommand`、`\DeclareMathOperator`、`\newtheorem` 都吃进来：`\begin{notation}` 才知道是个定理块而不是正文，`\Ext`、`\Sus` 才会展开成 `\mathrm{Ext}`、`\Sigma`。找不到 `.sty` 时用 `--style` 指过去。

不认识的命令不再静默：每个公式里剩下的未知命令进 `unresolved.log` 的 `formula uses commands not understood`，一次列全。不认识的**环境**默认当容器处理——标记丢掉、内容留成一个独立段落，绝不会把 `\begin{…}` 变成一句话。

### 三种会整块改变文本的东西

| 构造 | 处理 |
|:--|:--|
| `\ifdefined\X … \fi`（可带 `\else`） | `X` 在导言区定义过就保留前一支，否则丢整块。`quasimap.tex` 用它开关全部证明和细节 |
| `\begin{tikzcd}…\end{tikzcd}`、`\xymatrix{…}` | 整段记成一条 `diagram` 公式，句子保留占位符，不解析画图命令 |
| `\cite{…}`、`\citep{…}`、`\citet{…}` | 变成 `REFn` 占位符（`ref_kind="cite"`）。直接丢掉会在句子里留空位：`we refer the reader to for details` |

## 分词（`sentences.tok.txt`）

DepCCG 默认按空格切词，**不要用 `--tokenize`**：它走 spaCy 的分词器，会把 `MATH95-face` 拆成 `MATH95` `-` `face`，占位符一散，公式就接不回去了。所以脚本自己分好词再输出。

规则是 PTB 风格，但为这个流程加了两条：

| 规则 | 例子 |
|:--|:--|
| 占位符整体保留，含连字符词尾 | `MATH95-face`、`REF3` |
| 连字符复合词整体保留 | `red-blue`、`antipodal-coloring` |
| 所有格拆开 | `Norine's` → `Norine` `'s` |
| 缩写整体保留 | `e.g.`、`i.e.`、`cf.`、`s.t.`、`et al.` 的 `al.` |
| 标点各自成词 | `,` `.` `;` `(` `)` |
| 数字整体保留 | `2008` |

实现是一个正则（`TOKEN_RE`），保证**每个非空格字符恰好被匹配一次**，因此 `"".join(tokens)` 等于去掉空白后的原句。脚本对每句都做这个往返检查，不通过会写进 `unresolved.log`。

### 句末标点：断在哪儿，谁来定

切句只看两件事：标点（`.!?` 后跟空白就切）和结构（标题、定理环境、`\item`、空行）。标点到了，切；标点不到，不切。第三件事——这句话到底说完没有——脚本不猜，分三种情况处理。

**行间公式之后**（`_display_end`）由公式后面第一个字符决定：大写断，小写不断，无后文不动，其余（行内公式、数字、括号）退回看公式自己的标点。句号一律不补。

**行内公式之后**不判。作者漏写句号的地方（`… we set $x$ By Proposition …`）会粘成一句，这是已知缺口。

**句号后面不是大写字母**的断点（`_join_sentences`）不做决定，列进待判清单交给 LLM 或人：

```bash
python3 scripts/latex2nl.py ../x.tex -o out_x/            # 产出 out_x/sentence_todo.json
python3 scripts/latex2nl.py ../x.tex -o out_x/ \
        --merge-sentence-answers out_x/sentence_todo.json # 回答后重跑
```

清单里每条是一处断点，`before`/`after` 是断点两侧，`answer` 填 `split`（确实是一句）或 `join`（两句其实是一句，会把句号丢掉再合并）。同一处断点按 `sig`（两侧各 32 字）识别，所以重跑不会错位。答完的断点不再出现在新清单里。

实测两篇论文这类断点都是 0 条：`et al.`、`A.G.` 被缩写表挡住，`MATH1082` 那种句号后接小写的情况已在行间公式那一层判完。清单在别的论文上才可能非空。

### 人工复核

`scripts/review_tokens.py` 把分词结果整理成一份可逐句核对的表，三篇论文各一份，就放在 `~/gted/` 下、和各自的 `.tex` 并排（`Norin_Antipodal-2.md`、`arXiv-2610.02325v1.md`、`arXiv-2412.10879v2.md`）：

```bash
python3 scripts/review_tokens.py out/<论文>/sentences.jsonl -o ../<论文>.md
```

内容：统计、一张带空「结论」列的复核清单（句末标点、带后缀的占位符、所有格、连字符复合词、粘连词元）、13 个 `MATHk-face` 之类的明细表、公式角色复核表，然后是全部 206 句的「原句 + 分词结果」，按节分组，涉及自动判断的句子标 ⚠。改分词器后重新生成，不要手改。

第一版靠这张表抓到一个真错：`Kirchweger et al. improved` 曾分成 `et` `al` `.`。原因是缩写表原来有两份——切句用的 `ABBREVIATIONS` 里有 `et al.`，分词正则的分支却只列了 `e.g|i.e|cf|vs|resp`，两边各写各的。

### 缩写是有限的吗

是有限的，而且短：拉丁缩写加文献引用形式，一篇数学论文通常碰不到 30 个。现在 `ABBREVIATIONS` 一张表，切句和分词都从它取，分词形式由 `TOKEN_ABBREVIATIONS` 派生（多词条目取末词，`et al.` → `al.`），不会再分叉。

但正确性不依赖这张表全不全，因为还有一条通用规则：**句子已经切好了，所以只有句末那个点可能是句号，其余的点都属于前一个词**。碰到表外缩写（`J. Smith`、`al.`）时，点会自动粘回去，不会变成一个假句号。加一条缩写只是让它更早被识别，不是能不能对的前提。

`s.t.` 这类要分开看两层：分词层它就是一个词元，没有歧义；语义层才有歧义——`such that` 是给前置条件的（guard），`subject to` 是约束（constraint），两者进树时的角色不同。这一层由 `text_slots`／谓词映射决定，分词器不管。

### 只按空白切行不行

技术上可以——DepCCG 不会因此报错，它只把一行当一个句子、按空格取词元。代价是可以量化的（本篇实测）：

| | `ptb` | `space` |
|:--|:--|:--|
| 词元总数 | 3032 | 2669 |
| 词元类型数 | 939 | **1032** |
| 带标点的词元 | 0 | 359（13.5%） |
| 占位符被标点粘住 | 0 | **158** |
| 句末独立 `.` | 204 句 | 0 |

词元少了 12%，但类型多了 93 个：`coordinate.`、`consequently,` 这类在 CCGbank 里从不出现，supertagger 只能靠猜；158 个 `MATH12,` 这种形式还会让占位符查表失效。另外 CCGbank 的句末 `.` 是一个独立词元、用 `<rp>` 规则收束成 `S[dcl]`，句号粘在词尾时这条规则永远不触发，树根就跟训练分布不一致。

所以默认用 `ptb`；`space` 只用来做对照实验。

## 实现了哪些规则

规则名对应代码里的处理点，按论文里实际出现的形态分类：

| `.tex` 里的形态 | 处理 | 代码位置 |
|:--|:--|:--|
| 导言区、`\title`、`\author`、`\thanks` | 丢弃 | `_drop_meta` |
| `\cite{}` / `\citep{}` / `\citet{}` | 变成 `REF1` 名词占位符，`ref_kind="cite"` | `_clean_segment` |
| `\ref{}` / `\eqref{}` / `\autoref{}` | 变成 `REF1` 名词占位符，记下 `ref_target` | `_clean_segment` |
| `\ifdefined\X … \else … \fi` | 按 `X` 是否定义取一支，标记丢掉 | `resolve_conditionals` |
| `tikzcd` / `xymatrix` 图 | 整段记成 `diagram` 公式 | `_make_records` |
| `\label{eq:...}` | 公式表记 `label`；unit 的 uid 用它 | `find_math_spans` / `_units_in_chunk` |
| `theorem`/`lemma`/`proof`/… | 抽出成一个 unit，带 `env` 和 `[可选标题]` | `_units_in_chunk` |
| `\section` 等 | 不进句子，进 `section` 元数据 | `_segment` |
| `enumerate` 的每个 `\item` | 各自成一个 unit | `_split_items` |
| `thebibliography` | 整个丢弃 | `_drop_meta` |
| `$..$`、`\(..\)` | 行内公式 → `MATHk` | `find_math_spans` |
| `\[..\]`、`equation`、`align` … | 行间公式；若前面不是句末标点就并回该句 | `_rewrite` |
| `\qquad` 分隔的多条公式 | 拆成多张记录，用 `and` 连接。`split` / `aligned` / `cases` 块内部不拆；`\\ & \qquad + …` 这种行首的 `\qquad` 是续行缩进，也不拆 | `_make_records`、`split_top_level` |
| 行间末尾的 `\qquad(1\le i\le d)` | 拆出来作为 `side_conditions` | `_make_records` |
| 行间公式的句末标点 | 从公式里取出记为 `trailing_punct`；标点后面跟着 `\end{split}`、`\notag` 也认 | `strip_trailing_punct` |
| 行间公式后面断不断句 | 看后文首字母，见下文"行间公式之后" | `_display_end` |
| `\allowdisplaybreaks{ … }` | 去掉外壳，里面的行间公式照常处理 | `unwrap_layout` |
| `$i$-face` | 合并成一个词元 `MATHk-face`，记 `affix` | `_rewrite` |
| 公式里的 `\text{...}` | 换成 `<TXTn>`，原短语与角色进 `text_slots` | `extract_text_slots` |
| `\newcommand` / `\DeclareMathOperator` | 展开后再记表（`\R` → `\mathbb R`） | `MacroTable` |
| 重音 `Solt\'esz`、`--`、`~` | 归一成 `Soltész`、`-`、空格 | `apply_accents` / `normalize_dashes_quotes` |
| `Let` / `Put` / `Suppose` … 开头 | 句子级 `speech_act` = `definition` / `assumption` | `classify_speech_act` |
| 未认识的 `\命令` | 记进 `unresolved.log`，不静默吞掉 | `unknown_commands` |

## 本次运行结果（`Norin_Antipodal-2.tex`）

```
sentences : 206
formulas  : 299  (inline 229 / display 40 / ref 30)
text slots: 6     (分布在 5 条公式里)
unresolved: 5
```

`out/<论文>/sentences.tok.txt` 同时产出，206 行，往返检查全部通过。

`formulas.json` 里的角色是机械先验：`term` 150、`proposition` 102、`constraint` 21、`modifier` 13、`sequence` 11、`piecewise` 2。`roles.py` 复核后（见「角色复核」）：`constraint` 28、`proposition` 95，其余不变。
句子语气：`assertion` 182、`definition` 20、`assumption` 4。最长句未超过 90 词，SPRING 不会丢弃。

5 条待确认项，都是真问题，没有误报：

| 记录 | 内容 | 为什么留着 |
|:--|:--|:--|
| `MATH8` | `xy` | 边还是乘积，要看符号表 |
| `MATH52` | `W=\left\{z:\sum z_a=0\right\}` | 集合建式的内部关系未展开 |
| `MATH98` | `c_i=\#\{(F,P):\ldots\}` | 集合建式 |
| `MATH157` | `\alpha_i(\ldots)=\begin{cases}…` | 需要 cases 节点 |
| `MATH166` | `\alpha_i(\ldots)+\alpha_i(-u)=\begin{cases}…` | 需要 cases 节点 |

原先列为“公式夹文字”的 4 条（`MATH30`、`MATH70`、`MATH245`、`MATH268`）已经用槽位处理掉了，不再需要人工看：`\text{if }` → `guard`，`\text{has rank }` → `predicate`，`\text{ on }` → `predicate_part`，`\text{ facet of }` → `predicate`，`\text{otherwise}` → `default`。

行间公式之后断不断句，由公式后面那个字符决定（`_display_end`）：大写字母断，小写不断，没有后文就不动，其余（行内公式、数字、括号、引用）退回看公式自己的标点。两种情况会推翻作者的标点并标 `mark_dropped`：句号后面接小写（句子其实没完）、逗号后面接大写（其实是两句）。记进 `unresolved.log`，原文标点仍留在 `trailing_punct` 里。句号一律不补，所以少数句子结尾没有标点。

## 两层词表（`scripts/lexicon.py`）

公式里"两个东西挨着"（`2n`、`\dim U`、`p(y)`、`\pi x`、`xy`）是乘法、函数作用还是一个名字，分两层决定：

| 层 | 文件 | 范围 | 内容 |
|:--|:--|:--|:--|
| LaTeX 层 | `data/abbreviations.json` | 句末缩写表（`always` 无条件保护，`before_digit` 只在其后跟数字/括号时保护） |
| `data/latex_lexicon.json` | 所有论文共用，手工维护 | 每个命令/字符的类别（关系、二元运算、大算子、前缀函数、定界符、字母……）、参数个数、并置判定表 |
| 论文层 | `out/<论文>/paper_lexicon.json` | 每篇论文生成一份 | 本篇的符号清单、`\operatorname` 名字、LaTeX 层判不了的并置构造及其读法 |

```bash
python3 scripts/lexicon.py --self-test
python3 scripts/lexicon.py out/<论文>/formulas.json   # 生成/更新 paper_lexicon.json
```

LaTeX 层能直接判的：数字在前（`2n`）、括号在前（`(a+b)c`）是乘法；`\dim`、`\sum`、`\operatorname{conv}` 这类前缀后面跟的是它的参数。判不了的是 **标识符 + 标识符**（`\pi x`、`xy`、`Mt`）和 **标识符 + 括号**（`p(y)`、`o(1)`），它们按构造归并后进论文层：

```json
"\\pi · x": {
  "form": "ident ident", "left": "\\pi", "right": "x", "context": "top",
  "count": 2, "sites": ["MATH45"], "example": "q(x)=\\bigl(p(\\pi x),…",
  "reading": "apply", "source": "arrow_decl:MATH40", "default": "multiply"
}
```

- `reading` 只能取 `apply` / `multiply` / `label`（一个名字，如边 `xy`）/ `index`（下标里的多重指标），其他值会被拒绝。
- 论文自己能定的会自动填：公式里写了 `f: A \to B`（`source: arrow_decl:…`），或括号里是逗号分隔的多个参数（`source: tuple_arg:…`）。
- 其余 `reading: null`，这就是要交给人或 LLM 的全部问题；`default` 只是没人回答时的回退猜测，不算结论。
- 答案写在 `data/judgements.json`（随仓库保存），也写在 `out/<论文>/paper_lexicon.json` 里。重跑时先读 `judgements.json`，已被 `paper_lexicon.json` 回答过的条目不会被它覆盖——所以产物删了也不会丢判定，只是新填的答案要记得回写到 `data/judgements.json`。
- `note` 记判定依据（行号、定义），方便以后复核。

### 交给人或 LLM 的接口

```bash
# 1. 导出待判问题（只含未定的构造，本篇 15 条）
python3 scripts/lexicon.py out/<论文>/formulas.json --export-pending pending.json

# 2. 填 pending.json 里每条的 answer 和 note（answer 只能取上面四个值）

# 3. 合并回来，写进 paper_lexicon.json
python3 scripts/lexicon.py out/<论文>/formulas.json --merge-answers pending.json
```

`pending.json` 的形状：

```json
{
  "allowed_readings": ["apply", "multiply", "label", "index"],
  "items": [
    {"key": "x · y",
     "question": "'x' and 'y' stand side by side with no operator. Does the paper read that as one applied to the other (apply), a product (multiply), or one name for a single object (label)?",
     "count": 1, "default_if_unanswered": "multiply",
     "examples": [{"id": "MATH8", "formula": "xy"}],
     "answer": null, "note": null}
  ]
}
```

每条只带构造本身、一句问句和最多三个公式实例，不带全文。合并时会拒绝四值以外的答案、拒绝覆盖论文自身能定的条目（`arrow_decl` / `tuple_arg`），并重算 `summary`。

本篇结果：274 段公式（含 5 条 `side_conditions`），59 个符号；LaTeX 层直接判定 37 处；剩 19 个构造，论文自身定了 4 个（`p(…)`、`\ell_i(…)`、`\pi x`、`\alpha_i(…)`），其余 **15 个已判完**，`open: 0`：

| 读法 | 构造 |
|:--|:--|
| `apply` | `v(…)` `\mathcal P(…)` `f_i(…)` `S(…)` `q(…)` `o(…)` `\#\{…\}` |
| `multiply` | `Mt` `Mc` `t_su_s` `\lambda_hu_h` `c_su_s` `t_s\ell_h` |
| `label` | `xy` `\bar x\bar y`（都是边的名字） |

两条 `label` 是唯一与回退值不同的：不判的话会被当成乘法，多出两个节点。其余 13 条的回退猜测正好是对的，这算运气，不能当规律用。

已知限制：`|…|` 不配对，只当分隔符，所以 `2|X|` 这类并置不会被记录；符号签名只看下标不看上标（`H_i^+` 与 `H_i` 同签名）；同一符号两种含义（本篇 `\pi` 既是投影又是圆周率）在 `symbols` 里是同一条，但并置读法按构造记，不受影响。

## 角色复核（`scripts/roles.py`）

`latex2nl.py` 判角色用的是"公式前一个词 + 公式形状"，这是个便宜的机械先验，在引导词离得远时会错：

```
Choose linear maps MATH61 such that, for every independent tuple MATH62
from MATH63, with MATH64, MATH65.
```

`MATH65` 是 `\det(\ell_a(u_b))\ne0`，受句首那个 `such that` 约束，但只看前一个词永远看不到它。这类判断需要读整句，适合交给人或小模型。

candidates 的选法不含任何词表，只看已有字段：

```python
speech_act in ("definition", "assumption") and role in ("proposition", "constraint")
```

本篇是 35 条公式、17 句。

```bash
python3 scripts/roles.py --self-test
python3 scripts/roles.py out/<论文>/formulas.json out/<论文>/sentences.jsonl
                                            # 生成 roles.json + role_todo.json
python3 scripts/roles.py out/<论文>/formulas.json out/<论文>/sentences.jsonl \
        --merge-answers answers.json
```

未决问题写成 `out/<论文>/role_todo.json`，每条带整句（目标公式标成 `<<MATH65>>`）、公式本体、当前角色、机械分组：

```json
{"group": "such that | =", "fid": "MATH129", "sid": "s111",
 "sentence": "Choose <<MATH128>> such that <<MATH129>> and <<MATH130>>.",
 "formula": "\\sum_h\\lambda_h=1", "role_now": "proposition",
 "introducer": null, "answer": null}
```

回答只收三个值：`constraint` / `proposition` / `unsure`。要求先写 `introducer`（引出这个词或短语，没有就写 `none`）再给答案——先看位置再下结论，能压住"见到 `such that` 就答 constraint"的跟风；`unsure` 保留原判并标 `condition_maybe`。

结果分成两栏保存：`role_now` 是机械先验，`final` 是第二意见，谁判的看 `source`。同一分组里出现两个互相矛盾的答案会在 `summary.groups_with_conflicting_answers` 里列出来。判定写到 `data/judgements_roles.json`（随仓库保存），重跑先读它，已被 `roles.json` 回答过的不覆盖——产物删了也不会丢。

本篇 35 条已判完，`pending: 0`，其中 11 条与机械先验不同：

| 公式 | 先验 → 判定 | 为什么 |
|:--|:--|:--|
| `MATH65` | proposition → constraint | 句首 `such that` 约束所选的线性映射，中间隔了三个从句 |
| `MATH77` `MATH162` `MATH197` | proposition → constraint | 索引或成员条件（`0\le i\le d`、`u_0,\ldots,u_i\in\mathcal V`、`0\le s\le i+1`） |
| `MATH129` `MATH130` `MATH173` `MATH201` `MATH128` | proposition → constraint | `such that` / `where` / `if` 引出的条件 |
| `MATH124` `MATH196` | constraint → proposition | 其实是定义（`A=\{a_1,\ldots,a_m\}`、`u_s=e_{a_s}-e_{b_s}`） |

`MATH78`（`with H_0=W`）是边界情形，按"附着在定义上的附加条件"判为 constraint，`note` 里记了这一点。

## 已知边界（有意留到后续阶段）

- **不判定符号是函数还是常数。** `$xy$`、`$\pi x$`、`$\lambda_h u_h$` 的读法由 `lexicon.py` 的论文层决定（本篇已判完），但 `latex2nl.py` 本身不判，公式表里仍是原文。
- **不展开定义、不做代数化简。** `$n$ 是 3 和 5 的倍数` 与 `$15\mid n$` 不会被统一，那属于语义归一化，不属于本层。
- **嵌套环境只按同名配对。** `theorem` 里套 `proof` 会把 proof 一起算进 theorem 的 unit。
- **文字槽只标注位置和角色，不翻译成算子。** `<TXT1>` 说明“这里有一个 `has rank` 式的谓词”，但 `HasRank(map, k, U)` 这样的具体算子要等映射表；角色猜不出来的才进 `unresolved.log`。
- **句子切分是启发式的。** 缩写表和"单大写字母 + 句点"的规则覆盖常见情形，罕见的写法会切错，需要抽查。
- **行间公式的独立成句判定**只看前一个非空字符是不是句末标点；紧跟在冒号后的公式会被当成独立句。
- **行间公式之后断不断句**只看后文第一个字符的大小写，不看语义。行内公式后面漏写句号的地方（`… we set $x$ By Proposition …`）不会被发现。
- **`\quad(…)` 尾条件**只有括号内出现关系符号时才拆成 `side_conditions`，避免把 `f(x)` 这样的函数调用误拆。

## 下一步

1. 抽查 `out/Norin_Antipodal-2/sentences.txt` 里定理 1.1、引理 2.1/2.2 的几句，以及 `out/Norin_Antipodal-2/formulas.json` 里上面那 5 条。
2. 拿 `out/Norin_Antipodal-2/sentences.tok.txt` 试 DepCCG（已分好词；DepCCG 自带的 `--tokenize` 会不会拆开 `MATH7-face` 还没验证过）。
3. 试 SPRING 时注意两点：输出按句长排序、用 `nsent` 字段对回去；先确认 `MATH7` 这类占位符能原样出现在 AMR 图里，否则接不回去。
