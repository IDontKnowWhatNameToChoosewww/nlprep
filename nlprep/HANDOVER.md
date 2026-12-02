# nlprep 交接

把一篇数学论文的 LaTeX 变成"句子流 + 公式表"，再在此基础上判符号读法和公式角色。
目标不是排版，是让下游拿到干净、可追溯的结构。

**一句话现状（2026-11-25 更新）**：切分层已与公开包同步（`check_splitter_sync.py`
19 个文件逐字节一致），DepCCG 适配器把公式角色写进 `parses.jsonl`，`run_corpus` 有解析列，
选句层 `selection.py` 已实现，规则是"只有确定无疑才机械判定，其余一律交 LLM"；11-27 修完 11-26 夜核查的4 处错误与 2 处验收漏洞，`probe_select` 38 条、`run_all` 30/30，详见 §13 与 `SELECTION-PLAN.md` §8.5。

**11-16 的旧数字**：四段能自动跑完、全语料收敛、判定可复现；20 篇抽样里**只有一个命令**
既不在词表、TeX 也不认识，而且那是论文自己写错的名字（`\notequiv`）；公式角色的答案库
从 35 条扩到 **145 条**，其中仍是人写的只有 35 条。还剩多少要判、多少要修，见第 6 节
（那里是实测出来的队列，不是清单）。

**五份配套文档**：`DECISIONS.md` 列出**决定**（八条已定并做完，两条开放：D9、D10）；`AUDIT.md` 是**缺陷清单**（逐行通读查出来的 90 余条，带触发输入，已修的移到前面）；`REVIEW.md` 是**读代码的记录**（三次读：从未读过的 42 条、对那 42 条的复核、改完之后又读出的 15 条），`tests/` 里是 81 条验收探针；`DESIGN.md` 说**为什么**这么设计（控制1/控制2 的原始意图、名字层无界而类层有界）；`RULES.md` 说**遇到一种构造怎么判**（六动作、十类、三个结构坑），其中生成段由 `scripts/rules_table.py --write` 从代码生成、`--check` 守门。本文件只说**现在到哪了**。

> **待办的三类**：(a) **要你拍板**的八条见 `DECISIONS.md`，未定之前不动那些代码；
> (b) **结构批**是 `AUDIT.md` 里的 #20–37（正文重复、未闭合 `$$`、`\def` 留正文、
> `REF1REF2` 粘连、孤儿公式、initials 吞句界、图吞正文、控制字符等），每条都要看 20 篇 diff；
> (c) **机械批收尾**还剩 #46（spawn 平台）与 11 个小项，本身不需决定。
>
> **开新会话之前先看 §11**。管线本身没有会话大小的限制，但 DSH 侧有：会话超过 ~30 万
> token 就不能切到声明窗口 262,144 的第三方路由（现象是"输出 token 上限"），压缩也救不
> 回来。§11 有实测数字和已改的配置。

---

## 1. 三十秒上手

```bash
cd /home/roger/gted

# 一篇
python3 nlprep/scripts/normalize.py newarticle/<id>/<root>.tex \
    -o /tmp/n.tex --stats /tmp/s.json --paper-id <id>
python3 nlprep/scripts/latex2nl.py /tmp/n.tex -o /tmp/out --canonical
python3 nlprep/scripts/lexicon.py /tmp/out/formulas.json -o /tmp/out/paper_lexicon.json
python3 nlprep/scripts/roles.py    /tmp/out/formulas.json /tmp/out/sentences.jsonl -o /tmp/out/roles.json

# 一批（推荐）
python3 nlprep/scripts/run_corpus.py --step 280 --limit 20 --out /tmp/run

# 答案库有没有挂错公式
python3 nlprep/scripts/roles.py --check-answers /tmp/run/*/formulas.json

# 自测
for f in normalize latex2nl roles tex_oracle lexicon survey_formats; do
  python3 nlprep/scripts/$f.py --self-test | grep -c FAIL
done
```

`--step N` 是"每 N 篇取一篇"，`--limit` 是取几篇。`run_corpus.py` 每篇每段都记退出码、
耗时和该段的产出数字，写 `summary.json`。

---

## 2. 四段，各自的输入输出

| 段 | 输入 | 输出 | 干什么 |
|:--|:--|:--|:--|
| `normalize.py` | 原始 `.tex` + 本地 `.sty` | `normalized.tex`、`stats.json` | 展开宏、把环境收成 5 种规范形式、删排版、每篇建表 |
| `latex2nl.py` | **规范文本**（`--canonical`） | `sentences.jsonl`、`formulas.json` | 切单元和句子、抽公式、判 speech act |
| `lexicon.py` | `formulas.json` | `paper_lexicon.json` | 并置读法（`x · y` 是乘法还是作用） |
| `roles.py` | `formulas.json` + `sentences.jsonl` | `roles.json` | 公式角色（constraint / proposition） |

规范形式只有五种：`\begin{statement}{kind}`、`display`、`grid`、`list`、`diagram`。
`diagram` 体是不透明的（画图内容不算词）——**两个阶段都要认这个名字**：`normalize` 里
它本来就不透明，`latex2nl` 以前不认识它，于是整套图被当成正文，图里的 `\ar`、`\save`
成了"词"，`\makebox` 里包着的 `$…$` 还变成了一条独立公式（见 §7 第一条）。

> `--canonical` 必须给，否则 `latex2nl` 不认识 `statement`，一整个 127 词的定理会被
> 切成一堆 14 词的碎片（1140 句 vs 839 句，definition 46 vs 65）。

### 脚本清单

| 脚本 | 干什么 |
|:--|:--|
| `normalize.py` | 主规范化器：宏展开、环境收成 5 种、删排版、每篇建表（宏表 + `NameTable`） |
| `latex2nl.py` | 切单元和句子、抽公式、判 speech act；`--canonical` 吃规范文本 |
| `lexicon.py` | 并置读法（apply / multiply / label / index），带导出与合并接口 |
| `roles.py` | 公式角色（constraint / proposition），每条候选带锚定窗口，导出按块分组；`--check-answers` 校验答案有没有挂错公式 |
| `review_tokens.py` | token 化复核 |
| `run_corpus.py` | 批量驱动：四段串联，逐段记退出码、耗时和产出数字 |
| `tex_oracle.py` | 问 TeX 一个名字是什么，生成 `data/tex_names.json` |
| `pending_names.py` | 名字的导出 / 答题 / 合并；模型客户端（本地与云端同一路径） |
| `ask_roles.py` | 角色的按块提问驱动，以及和人工答案的对照 |
| `measure.py` | 语料规模测量：不动点、词表外、未知环境，写 JSON |
| `verify_text.py` | 输出级检查：裸命令旁的文字是否丢、空 display、残留尺寸值 |
| `fixpoint.py` | 诊断：打印非不动点论文第 2 遍的差异（全语料收敛后暂无用，留作回归工具） |
| `survey_formats.py` | 语料格式多样性统计（**独立交付物**，不在管线上） |
| `plot_format_growth.py` | 把格式统计画成图（**唯一需要 matplotlib 的脚本**） |

---

## 3. 谁定什么

| 判断 | 谁定 | 存在哪 |
|:--|:--|:--|
| 一个命令名是什么 | **TeX 自己**（`\meaning`） | `data/tex_names.json`（962 条） |
| 论文自己的记号 | **人 / 模型**，按篇可覆盖 | `data/name_answers.json`（`names` 全局，`papers.<id>` 按篇） |
| 并置读法 | 人 / 模型 | `data/judgements.json` |
| 公式角色 | 机械规则 + 争议项问模型 | `data/judgements_roles.json`（键是 `paper` + `fid`） |
| 宏展开、环境、排版删除 | 代码 | 运行时构造，不落盘 |

**优先级：TeX > 按篇答案 > 全局答案**。模型答案永远不会覆盖 TeX 的判定。

**答案的键里必须带论文。** `MATH65` 只在一篇之内唯一，换一篇就是另一条公式。`roles.py`
现在把 `paper` 写进每条候选，`--paper-id` 默认取 `formulas.json` 所在目录名，答案只在
同一篇上生效。这条以前没有，20 篇抽样的 700 次"已答"全是另一篇（Norin）的答案被套上去
（见 §7）。

模型接口（本地和云端同一套代码）：

```bash
export NL_PREP_API_KEY=sk-...        # 或写进 ~/.config/nlprep/env（chmod 600）
python3 nlprep/scripts/pending_names.py --check-config     # 看解析结果，key 打码
python3 nlprep/scripts/pending_names.py --calibrate --limit 20
```

| 变量 | 默认值 |
|:--|:--|
| `NL_PREP_BACKEND` | `api-openai`（另有 `api-anthropic`、`local-openai`） |
| `NL_PREP_API_BASE` | `https://maas.qianwenaiapi.com/compatible-mode/v1` |
| `NL_PREP_ANTHROPIC_BASE` | `https://maas.qianwenaiapi.com/apps/anthropic` |
| `NL_PREP_API_MODEL` | `qwen3.8-flash`（2026-12-01 改；旧结果用 qwen3.7-flash） |
| `NL_PREP_LOCAL_BASE` | `http://127.0.0.1:11434/v1` |

---

## 4. 当前数字（实测，2026-11-16，第三轮）

**20 篇抽样**（`run_corpus.py --step 280 --limit 20`，四段全绿），这一轮开头与现在：

| 指标 | 修前 | 修后 |
|:--|--:|--:|
| 公式里"命令不认识"（`latex2nl`，次 / 名字数） | 580 / 70 | **1 / 1** |
| 规范化阶段词表外（`normalize`，次 / 名字数） | 180 / 26 | **1 / 1** |
| 并置层的未知命令（`lexicon`，名字数） | 5 | **1** |
| TeX 认识、词表没有、且真的出现过（名字数） | 22 | **0** |
| 句 / 公式 | 12660 / 33491 | 12598 / 33530 |
| roles 候选 / 实际应用了答案 / 机械判定被改 | 1237 / 700 / — | 1237 / **110** / 65 |
| `unresolved.log` 行数 | 1093 | 554 |

**三层检查现在给出同一个答案：只剩 `\notequiv`**（1901.04848 第 3141 行）——论文自己写错
的名字，TeX 也说不认识。以前三处各报各的（580 / 180 / 5），因为它们对"认识"的定义不同，
见 §6.3 末尾。

"实际应用了答案"从 700 掉到 110 是**修好了**：700 = 20 × 35，即每篇都套用了 Norin 那 35 条
答案（那些公式在别的论文里根本不存在）。现在每篇只用自己那几条，110 条里有 65 条把机械
判定改了。

**全语料，四段串联**（`run_corpus.py --step 1 --limit 100000 --jobs 8 --cleanup`，
2026-11-16 晚，8 并行约 20 分钟。这是四段**第一次**跑满全部 5614 篇——以前只跑过
`normalize` 的不动点。右边一列是同一天修完 §6.1 之后的重跑，用同一批论文对比）：

| 指标 | 修前 | 现在 |
|:--|--:|--:|
| 四段全绿 | 5614 / 5614 | **5614 / 5614**，0 失败，0 不收敛 |
| 句子 / 公式 | 4,246,547 / 11,676,032 | 4,243,195 / **11,692,462** |
| 角色候选 | 380,263 | 381,375 |
| 并置构造 / 仍未定读法 | 1,151,251 / 879,073（76.4%） | 1,089,176 / **820,656（75.3%）** |
| 词表外用法 | 384,336（p90 80，60% 的篇为 0） | **315,920（−17.8%）**，p90 **66**，p99 1,358，最大 6,003，**62% 的篇为 0** |
| 未知环境 | 10,173 | 10,173 |
| 每段中位 / p90 / 最长 | normalize 0.3 / 0.7 / 11.0s | normalize 0.3 / 0.6 / 10.2s；latex2nl 0.3 / 0.5 / 3.5s；lexicon 0.1 / 0.2 / 3.4s；roles 0.1 / 0.1 / 2.6s |

**那 82 万个未定读法的并置构造，现在没有人消费，所以现在不必处理。** 查过消费方：
`paper_lexicon.json` 只有 `lexicon.py` 自己和 `run_corpus.py`（只是跑它）在读；`roles.py`
不读，下游的建树（DepCCG/SPRING）还没接上。给它们答题**不改变任何输出**——那是为将来
那一层准备的数据。真到要用的时候，先按形状用默认值（`ident paren` → apply 之类，20 篇里
这类 76% 本来就被 LaTeX 层判掉了），不要答 82 万条。

每个签名带一个 `default_if_unanswered`（`apply`/`multiply`/`label`/`index`）；规则表
`latex_lexicon.json` 的 `_juxtaposition` 已覆盖 `number*const`、`paren*const` 这类机械情形。

**有界性实测（600 篇，按 arXiv 号顺序累计，图 `reports/env_growth.png`）**：

| 论文数 | 环境名 | 功能类 | 表里没有的环境名 | 源码命令名 | 词表外 |
|--:|--:|--:|--:|--:|--:|
| 100 | 236 | 27 | 148 | 5,861 | 174 |
| 200 | 355 | 29 | 255 | 11,067 | 329 |
| 400 | 539 | **29** | 428 | 17,028 | 633 |
| 600 | 686 | **29** | 569 | 22,086 | 877 |

功能类到第 200 篇左右封顶在 **29**（另有 569 个环境名是每篇 `\newtheorem` 自己声明的，运行时解析，不在静态表里）；最后 100 篇仍新增 86 个环境名、2,841 个命令名。**要维护的是 29 类，不是 686 个名字**（这就是 `DESIGN.md` 第三节那条判据的实测依据）。复跑：`python3 scripts/env_growth.py --run /tmp/curve --limit 600`。

**全语料，只测 normalize**（`measure.py --step 1 --workers 8`）：**5614 篇全部收敛**；
词表外 385036 对 / 4948 个名字，每篇中位 **0**、p90 80。（上一轮 433920 对 / 6516 个名字，
中位 1、p90 109。）

---

## 5. 验证到了什么程度

| 检查 | 结果 | 方法 |
|:--|:--|:--|
| 不动点 | 全语料 **5614/5614**（第三轮实测，`--workers 8` 约 15 分钟）；20 篇抽样 20/20 | `measure.py --step 1` / `run_corpus` |
| 结构没被破坏 | 20 篇 **0 篇**变差 | 花括号平衡、`\begin`/`\end` 配对，修前 vs 修后 |
| 正文没丢字 | 20 篇 **0 词**丢失（第三轮逐词重查；例外见下） | 剥掉公式、图、命令名后比较词集 |
| 站点检查（全语料） | 5,614 篇 **13,991 个站点，216 丢失（1.54%）**；32,667 个词落在故意丢弃的参数里 | `verify_text.py --step 1`；站点 = 全部 `BARE_DROP`，按整串词序比对，跳过 `DROP_ENVS` 的块 |
| 单 token 参数正确 | 逐条核对 | `\B r x` → `B_{r}(x)`，`\B` 定义 `B_{#1}\pr{#2}` |
| 自测 | normalize 58、latex2nl all（含新加的 13 条）、roles all、tex_oracle 10、lexicon all | `--self-test` |
| 答案库没挂错公式 | 对冻结输出 145/145 逐字相同；重跑 Norin 时 28 条仍落在同一条公式上，**7 条被拒**（见下） | `roles.py --check-answers` / `roles.py` 的 stale 报告 |
| 角色判定 | 模型 14/15 vs 机械 8/15 | 人工 31 条，模型与评分集不重叠（**这 15 条是唯一的人写答案**） |
| **公式内容**（是门，不是报告） | 20 篇：**数字 0 丢失、命令 0 丢失、控制符号 0 丢失、MATH 引用 0 悬空、未标记孤儿 0**，rc 0；冻结的旧 `out/` 报 1 个数字 + 2 个命令丢失，rc 1；空目录 rc 2 | `verify_formulas.py DIR`：`raw` 里的数字/命令/控制符号必须出现在它保留下来的内容里（`expanded` + text slot + `side_conditions`） |

**"数量对、内容错"这一类，现在有检查了——但只在数字和命令名上。** `verify_formulas.py`
是照 `{2}` 那个 bug 写的（那条规则删掉 `\Phi_d^{-1}` 的 `-1`，而不动点、条数、词集全过）。
它有三条不变量：数字、命令、引用完整性。20 篇结果全 0。写它的时候前两版分别报了 5,255 和
4,256 处"丢失"，逐条查下来全是误报——text slot 里的文字、`\textit{pr}`→`\operatorname{pr}`、
图的坐标。**误报的检查比没有检查更危险**，所以这三条白名单是文档化的，不是随手加的。

它顺带查出一个真缺口：**619 条公式（33,345 条中的 1.9%）没有任何句子引用**，几乎全是
display，来自"只有公式的句子被丢掉"那条规则。表里有、句子看不到，建树时它们没有上下文。

**全语料站点检查（2026-11-17）**：5,614 篇，13,991 个站点，**216 个丢失**（1.54%）。
已抽查的第一个是 `1105.5102` 的 `\tt{ddumas@math.uic.edu}`——通讯邮箱，属前沿信息，
被丢是对的；216 条还没逐条分类，分类完才谈得上"丢字率"。同一轮还量到：
**空 display 846 → 617 个**（159 篇；`$a$$b$` 的配对修好后降下来的，`e079073`）、**游离尺寸值 26,382 个（451 篇）**、`\ifthenelse` 残留 1 篇。617 的构成还没分类，见 `DECISIONS.md` D9。

**"没丢字"的两个例外，都是故意的**（第三轮实测，73 词）：

| 论文 | 词数 | 是什么 | 为什么丢 |
|:--|--:|:--|:--|
| 2006.04872 | 69 | `\symbolfootnote[1]{…}` 里的致谢（"supported by grant …"） | 它就是一个脚注，只是换了个拼法；`\footnote` 一直在 `BARE_ONE` 里被整条丢掉 |
| 2402.19174 | 8 | `\dedicatory{\em Dedicated to the memory of …}` | 献词是前置页，`\dedication`/`\thanks` 早就在 `TITLE_CMDS` 里 |

这两条以前"活下来"只是因为拼法不同没被认出来。要不丢，就得把 `\footnote` 一起改成保留，
那是另一个决定——现在的选择是**与既有决定一致**。另外 1901.04848 的 16 词是 `\crefrange`
两个 label 里的字（`isotropic`、`sec`、`prop`…），label 不是正文，`\cref` 早就是这样。

**这一轮改的东西是怎么验的**：改一处、跑 20 篇、比数字，再逐词查有没有丢正文。四次
"修好了"的判据都不是计数下降，而是三件事同时成立：正文词集不变、结构不变差、自测全绿。
第一次只比计数时，`\mathbbe` 数字掉了 84，但同一批里 700 条角色答案悄悄套错了论文——
计数完全看不出来（§7）。逐词检查这一轮还抓回了两次真错：`\ref{a}{\bf (i)}` 的第二组被当成
`\crefrange` 的范围标签，把 "(i)" 删掉了；以及 `\symbolfootnote` 这类脚注被整条删掉。

**答案库只在它写下的那个管线状态上有效**（第三轮实测）。冻结的 `out/` 里 145 条逐字都对，
但把 Norin 今天重跑一遍：`\ref`/`\cref` 处理变了，公式总数从 313 掉到 305，**id 全部后移**，
35 条里
- **28 条仍落在同一条公式上**，照常应用；
- **7 条被拒**，其中 6 条是真的换了公式（`MATH120` 从 `a_h\ne b_h` 变成
  `B=\{b_1,\dots,b_m\}`），1 条只是别名拼法不同（`n\ge2` vs `n\geq2`）。

所以 `roles.py` 现在把"存的公式"和"这次跑出来的公式"逐字比一遍，不一致就**跳过并打印证据**，
而不是套上去。这也说明为什么答案不能当固定资产：任何上游改动都要重新看一遍 stale 报告。

**没验证的**：展开的语义正确性（宏体解析错了文本照样完整）；字体族 → 字体命令的映射是
按族名猜的（`bbold`/`bbm`/`msb` → `\mathbb`，`rsfs`/`pzc`/`cal*` → `\mathcal`，
`euf*`/`eur` → `\mathfrak`），猜不出来的族落成 `\mathrm` 并记进 `stats["alphabet:<族>"]`；
`texdraw` 体里若有说明文字会被一起收进图；只剩单字母变量的句子会被当"无词句"丢掉。

---

## 6. 还有什么要做（20 篇抽样实测的存量，2026-11-16）

先把"要判的"和"要修的"分开。判的东西都有答案接口，修的东西才是代码。

### 6.0 待判的队列（跑一遍 20 篇就能重新数出来）

下面"现在"这一列是**修完 §6.1 之后**的实测（2026-11-16 晚，`run_corpus --step 280 --limit 20`）。
带上"修前"是为了说明为什么有的数字**变大**：原来漏成正文的公式结构现在被认出来了，
候选自然变多——这是变好，不是变坏。

1,123 篇抽样的口径（2026-11-17 凌晨，`run_corpus --step 5 --limit 100000`）：

| 队列 | 起点（11-16 晚） | 现在 | 落在哪 | 谁来答 |
|:--|--:|--:|:--|:--|
| 词表外命令 | 51,694 次 / 1,346 名 | **34,481 次 / 1,165 名** | `normalize_stats.json` | 见下面四桶 |
| 未知环境 | 12,066 次 / 686 名 | **623 次 / 132 名** | 同上 | 只剩单篇个案 |
| 句中残留 LaTeX | 44,847 次 | **32,607 次** | `sentences.jsonl` | 论文自己的括号错 |
| 待答名字（队列口径） | 627 名 / 12,429 次 | **292 名 / 1,541 次** | `pending_names` | 模型或人 |
| 公式角色候选 | — | 1,166（19 篇） | `out/<p>/role_todo.json` | → `judgements_roles.json` |
| `\text{...}` 槽角色 | — | 264（16 篇） | `out/<p>/slot_todo.json` | → `slot_roles.json` |
| 句子边界 | — | 81（17 篇） | `out/<p>/sentence_todo.json` | 人 / 模型 |
| 并置读法未定 | — | 820,656 次 | `paper_lexicon.json` | **暂无消费方，先不动** |

词表外的四桶（`rules_table.py --outside` 直接给）：945 个名字只在一篇出现（进队列）、
162 个跨篇但没有类（进队列）、33 个是漏掉的管道名、19 个像宏但定义没读到、6 个是表与代码不一致。
最头部的私有宏是 `sm` 1,143、`nbd` 951、`qty` 870、`diagArrow` 865、`eps` 757。

**最该先做的两件**（注：另有一件是控制2 seq=4813 问的“每篇的表建出来了吗”——
`paper_lexicon.json` 是有的，但还没有完整性验收，见 §6.2 末尾）：

1. **人工角色答案**。人写的只有 35 条，110 条是助手标的；`reports/roles_todo_human.json`
   已经导好 60 条（13 篇，30 constraint + 30 proposition，每篇最多 5 条、每单元 1 条，
   已答的排除），配一份可读的 `reports/roles_sheet_human.md`。填完
   `roles.py --merge-answers` 合并，`--check-answers` 校验。
2. **text slot 的角色**（264 条）。这是第二大的"未知"，比角色更靠近词表外的语义：
   `\text{no tangent map at}`、`\text{be the smallest}` 这种短语到底是谓词、关系还是标签，
   现在没有答案表就按"无角色"记着。接口现成：`data/slot_roles.json`。

### 6.1 待修的（代码）

1. ~~tokenisation 不是无损~~ **已修**。根因是一个字符：`TOKEN_RE` 的最后一条是 `[^\w\s]`，
   而 `\w` 包含下划线，于是 `_` 落到"任何规则都不匹配"，被静默删掉——`x_1` 切成 `x 1`，
   197 句往返校验全失败。改成 `[^\s]`（其余非空白字符各自成 token）后 197 → **0**。
2. ~~`\section*` 的星号~~ **不是问题**（原记录有误）。`normalize` 保留 `\section{...}` 是
   设计如此（结构要给下一段用），`latex2nl` 的标题正则本来就带 `\*?`；1708.05648 的
   18 个 `\subsubsection*` 全部变成句子的 `section` 元数据，没有一句把标题漏进正文。
3. **容器标记的三处泄漏，已修**（正文里残留的 LaTeX 2904 → 138 次）：
   - `\begin{statement}{proof}[Proof of …]` 只剥命令名，`{proof}[…]` 留在句首（55 句）；
   - `\begin{list}{enumerate}` 的 `{enumerate}` 成了列表第一项，于是每个列表都贡献一句
     `{enumerate}`；顺带把 `\item[(i)]` 的方括号去掉，读作 `(i)`；
   - `\begin{diagram}` 不在公式里时（texdraw 图），整块图变成正文——**108 句全是
     `\move`/`\bsegment`/`\special` 坐标**。现在图是一条 `diagram` 记录，正文只剩占位符。
     真正原因是 display 里的空行被当成段落分隔，把 `\begin{display}` 和 `\end{display}`
     切开了；另外 `\special{…}`（LAMS-TeX 画图指令）在 `normalize` 里连参数丢掉了。
4. ~~未知环境~~ **已按频次修完**（`0b55a96`，2026-11-16 晚）。1,123 篇抽样：未知环境
   12,066 次 / 686 名 → **379 次（−96.9%）**；20 篇样本 330 次 / 31 名 → 3 次 / 2 名。三条规则：
   - 读 `\newtheorem{X}{Display}`（三种写法）→ `\begin{X}` 映射为 `\begin{statement}{kind}`；
   - 标准环境的大写形式（`Lemma`、`Theorem`、`Def`）按小写再查一次；
   - 补包环境：`CD`/`CD*`→diagram，`subarray`→inner_display，`ytableau`→grid。
5. ~~包命令长尾~~ **按复现频率修完**（`87d9746`）。1,346 个词表外名字里只有 103 个跨 3 篇以上，
   其中包族明确的都加了规则：`\scalerel*{delim}{ref}` 保分隔符、`\colonequals`/`\coloneqq`/
   `\coloneq`/`\eqqcolon`→`:=`/`=:`、`\mfrac`→`\frac`、`\abs`/`\norm`（论文没定义时）→
   `|x|`/`\|x\|`。20 篇样本与基线**逐字节相同**（这二十篇不用这些包），词表外只剩 1 名
   `\notequiv`（论文笔误）。
6. **正文里还剩 138 次 LaTeX**（35 个名字）：`\SREF` 36（论文自己的宏，定义形式没读到）、
   `\label` 19（正文里的 `\label` 没被剥）、`\bullet` 15、`\mathbf` 6、`\log`/`\hbox` 各 4。
   长尾，逐个看一眼再修。
7. **词表里还有几百个 TeX 判过类、但 20 篇里没出现过的名字**（`\apprge`、`\Vdash`…）。
   出现再补，补的规则按语义不按 atom 类（§6.4、§8 末条）。
6. **`\symbolfootnote`/`\dedicatory` 的正文被故意丢掉**（73 词，§5）。要留就得同时改
   `\footnote`、`\thanks`、`\dedication` 的既有决定。
7. ~~全语料四段串联~~ **已跑**（2026-11-16 晚）：5614/5614 全绿、0 失败、0 不收敛，
   数字见 §4。`run_corpus.py` 的 `--jobs N`（真并行）与 `--cleanup`（记录完就删该篇输出，
   否则 5614 篇约 9GB）就是为这一次加的。重跑约 20 分钟。
8. **最大的待判队列是并置读法，不是角色**：全语料 115 万个并置构造里有 **87.9 万（76%）
   还没有判定**（`lexicon.py` 的 `open`），而 `data/judgements.json` 里只有 **388 个问题、没有一个答案**
   （每个签名带 `default_if_unanswered`，所以运行时不至于卡住，但那条默认值没人核过）。
   想推这一层，先得决定用模型批量答还是按出现频率挑前 N 个。

### 6.2 怎么扩人工答案

**三个答案库，各管一件事**

| 库 | 管什么 | 现在 | 谁读 |
|:--|:--|:--|:--|
| `data/judgements_roles.json` | 公式角色 constraint / proposition | 145 条（35 人 + 110 助手），全答 | `roles.py --judgements` |
| `data/judgements.json` | 并置读法 apply / multiply / label / index | **388 条问题，一条都没答**（`reading` 全为 null） | `lexicon.py --judgements` |
| `data/name_answers.json` | 命令名 | 18 全局 + 6 按篇 | `normalize.py` 的 `NameTable` |

**已经导好、等人来答的一批**（2026-11-16）：

* `nlprep/reports/roles_todo_human.json` —— 60 条，13 篇，30 constraint + 30 proposition；
  每篇最多 5 条、每个单元 1 条，已答过的 (paper, fid) 全部排除，所以不会和现有 145 条撞。
* `nlprep/reports/roles_sheet_human.md` —— 同一批的可读版：编号、机械判定、构造、公式、
  三段锚定窗口，后面留 `introducer`/`answer` 空位。
* 填完合并（每篇一次，`--merge-answers` 是整篇应用，会自动只取该篇的条目）：

```bash
python3 nlprep/scripts/roles.py --merge-answers nlprep/reports/roles_todo_human.json \
        /tmp/run/<论文>/formulas.json /tmp/run/<论文>/sentences.jsonl
python3 nlprep/scripts/roles.py --check-answers /tmp/run/*/formulas.json
```

**扩 roles**

```bash
# 1. 导出候选，每条自带锚定窗口（上一句 / 目标句 / 下一句）
python3 nlprep/scripts/roles.py /tmp/run/<id>/formulas.json \
        /tmp/run/<id>/sentences.jsonl -o /tmp/x.json --todo /tmp/t_<id>.json
#    或者一次导出多篇（每篇带自己的 paper 字段）
python3 nlprep/scripts/ask_roles.py --export /tmp/todo.json /tmp/run/*/formulas.json

# 2. 把几篇的 items 合成一个文件，按优先级挑
# 3. 人逐条填 answer / introducer / note，并写 by / source
# 4. 追加进 data/judgements_roles.json 的 items（字段与 --todo 输出一致），
#    保留 instructions / allowed_answers / answer_meaning 三个键，更新 meta
# 5. 校验
python3 nlprep/scripts/roles.py --self-test
python3 nlprep/scripts/roles.py --check-answers /tmp/run/*/formulas.json
python3 nlprep/scripts/ask_roles.py --compare /tmp/todo.json
```

**挑哪些条目答**：优先答"模型与机械规则不一致"和"模型说 unsure"的，随机抽的收益低得多。
按 `unit` 分层，避免全落在同一篇。

**回答的约定**（这是上一轮踩过的坑）：限制已有变量范围的 → `constraint`；
给对象命名/定义、或断言某事的 → `proposition`；句子不表态 → `unsure`。
判定依据写进 `note`，`introducer` 填决定性的那两三个词。

这轮把这条约定写成了可核对的判据，145 条都按它标：

| 公式在句子里干什么 | 答案 |
|:--|:--|
| 定义式 / 集合构造 / "write X for …"（公式就是被定义的那个东西） | `proposition` |
| "note that …"、"so that …"（句子在断言） | `proposition` |
| `let / assume / suppose / with / such that / if / for each` 里的条件、范围、隶属 | `constraint` |
| 引入的新对象带类型（"choose a hyperplane H⊂P"、"let α∈Q^± be a point"） | `constraint`（隶属就是在下的条件） |

**规矩**

- 标注时**不能先看模型答案**，否则不构成对照；
- 示例集与评分集**不可重叠**（`ask_roles --compare` 按 `fid` 奇偶切分，一半进示例、一半评分）；
- 不要覆盖 `nlprep/out/<论文>/` 里的 `judgements*.json`、`sentence_answers.json`——那是既有
  答案，重跑会让公式 id 位移、判定挂到别的公式上；
- 每加一批答案就跑 `roles.py --check-answers <各篇 formulas.json>`：它逐条比"存的公式"和
  "现在的公式"，id 位移一出现就报错，不会静默套错。`roles.py` 正常跑的时候也做同一件
  事：stale 的答案跳过并在输出里打印 `was … now …`；
- 改 `data/*.json` 之后跑一次对应的 `--self-test`，确认没破坏读取。

**现在的存量**（2026-11-16，第三轮）

| 来源 | 条数 | 今天还有效 | 用途 |
|:--|--:|--:|:--|
| 人（论文读者，`by: "person"`） | 35 | 28（Norin 重跑后 7 条 stale） | 唯一能用来证明模型准确率的对照 |
| 助手（`by: "assistant:deepseek-flash (2026-11-16)"`） | 110 | 110（写的时候就是这个管线状态） | 只能量"跨模型一致率"，不能当人的答案报 |

助手那 110 条的挑法：20 篇全量候选 1237 条里，按（论文 × 单元 × 构造）去重，每篇最多 6 条、
每个单元最多 2 条，得 110 条；**没有看任何模型对这 110 条的答案**，所以它不是模型自评。
它们分布在 20 篇、20 个单元类型上，覆盖了 83 条机械判 `proposition` 和 27 条判
`constraint` 的候选。

**工作量**（实测）：助手一条 10–20 秒（窗口已是代码切好的三段）；人一条 20–40 秒。

**另一条路（要标注清楚）**：先让模型预填、人只做纠正，快 3–5 倍。但这样得到的就不再是
独立对照，只能用于"扩覆盖面"，不能用来证明模型准确率——两者要分开存、分开报。
`data/judgements_roles.json` 的 `by` 字段就是为此存在，`meta.provenance` 写明了这一点。

**每篇论文自己的表，建出来了吗？**（控制2 seq=4813 的原问题）

有，但没有验收。`out/<篇>/paper_lexicon.json` 已经按篇给出符号、算子、并置构造和读法；
`data/name_answers.json` 的 `papers` 段是按篇答案（296 条），`normalize_stats.json` 的
`outside_vocabulary` 是按篇的词表外清单。缺的是**一句"这篇的表完整吗"的判据**，例如：
四类（命令、环境、符号、并置）各有多少条、多少已定、多少在队列——现在要人肉去数。
建议下一步做 `--audit`：给每篇出一行这样的账，20 篇一起看，才回答得了当时那个问题。

### 6.3 `\mathbbe` 和 `\Set` 为什么没被展开（已修，附整个长尾的根因）

上一版交接把这两个列成"下一个该查的"。查完的结论：**它们不是一个问题，是四个**，而
20 篇剩余的 580 次"命令不认识"全部落在这四个桶里，没有一个需要问模型。

| 桶 | 次数 | 根因 | 修法 |
|:--|--:|:--|:--|
| `\mathbbe` 84 | 84 | 论文用 `\DeclareMathAlphabet{\mathbbe}{U}{bbold}{m}{n}` 声明，**这种声明形式没被读成宏**（宏表只认 `\newcommand`/`\def`/`\let`/`\DeclareMathOperator`） | 读 `\DeclareMathAlphabet` 与 `\DeclareSymbolFontAlphabet`（后者经 `\DeclareSymbolFont` 解析族名），按族名映射到字体命令：`bbold`/`bbm`/`msb` → `\mathbb`，`rsfs`/`pzc`/`cmsy`/`calligra`… → `\mathcal`，`euf*`/`eur` → `\mathfrak`，认不出的落 `\mathrm` 并计数 |
| 绘图命令 118 | `\ar` 44、`\save`/`\restore` 40、`\arrow` 21… | **`\begin{diagram}` 只有 `normalize` 认**，`latex2nl` 把它当未知环境拆掉，整套 xy/tikz 落到正文；图里 `\makebox{$…$}` 的公式还单独成了一条记录 | `use_canonical_names()` 加上 `diagram`，判定正则加 `\begin\{diagram\}` |
| 已答过的名字 227 | 208 + 19 | `unknown_commands()` 只查词表，**不查 TeX 的判定和答案文件**；TeX 说 `\ncong` 是关系、`\bigm` 是文本命令，照样报"不认识" | 认识的来源并列：词表 ∪ `tex_names.json` ∪ `name_answers.json` |
| 自己造的名字 71 | `\betan`、`\betap`、`\lambdau`、`\sigmau`、`\inftyr`、`\varepsilonV`… 12 个 | 细间距 `\, \; \: \!` 是**无条件字符串删除**：`\e^{\b\,n}` 展开成 `\varepsilon^{\beta n}` 后再删 `\,`，就成了 `^{\betan}`——一个不存在的命令。上一轮修的是宏展开时的粘接，同一类错误在删间距时又发生了一次 | 删间距时若两侧都是字母（或 `}` + 字母）就留一个空格；`\ ` 同样处理 |
| `\Set` 40 | 40 | **不是论文宏**：它是 `braket` 宏包的一参数定界符，定义了 `\Set{x \| p(x)}` = `\{x \mid p(x)\}`，论文只 `\usepackage{braket}`，正文里没有定义 | 进 LaTeX 词表（`structure`，arity 1）——它是宏包语义，任何加载它的论文都一样 |
| 其余 4 | `\s`、`\xymatrixrowsep`、`\xymatrixcolsep`、`\notequiv` | `\\s_0` 被读成 `\s`（扫描没跳换行）；`\xymatrix` 的 `@…` 选项；`\notequiv` 是论文自己写错的名字（TeX 也说不认识） | 扫描器改成 `control_words()`，换行与控制符号跳过；后两个留在 §6.1 |

**验证方式**：每改一处跑一次 20 篇，比"公式里不认识"的次/名字数：

| 步 | 改了什么 | 次 / 名字 |
|:--|:--|--:|
| 0 | 修前 | 580 / 70 |
| 1 | 答案来源并列 + 绘图不透明 + 字母表声明（+ `\Set` 进词表） | 90 / 25 |
| 2 | 细间距删除不再粘名字 | 71 / 11 |
| 3 | 用 TeX 判掉剩下 9 个标准命令（`\lesssim`、`\Re`、`\Im`、`\coth`、`\choose`、`\ltimes`、`\coloneqq`、`\sharp`、`\lefteqn`） | 2 / 2 |
| 4 | `\\` 不再读成命令 | **1 / 1**（`\notequiv`） |

第 3 步是照设计走的：这 9 个名字本来该由 `tex_oracle.py` 答，它们只是**从来没被问过**
（`tex_names.json` 里既不在 `names` 也不在 `unresolved`）。重跑 `tex_oracle.py --build`
需要把旧表一起喂回去（`--names` 传旧 `names` + 旧 `unresolved` 的并集），否则
`unresolved` 那 6209 条会被清空。

### 6.3b 逐行通读发现的缺陷（2026-11-17，**还剩 13 条**）

`--self-test` 全绿、不动点全绿、保真检查全绿的情况下，五组子代理逐行读
`normalize.py`、`latex2nl.py` 与十二个脚本，报出 **90 余条可复现缺陷**，
全部带触发输入，记在 **[AUDIT.md](AUDIT.md)**。到本文件落笔时：

| 状态 | 条数 | 说明 |
|:--|--:|:--|
| 已修 | **80** | 间距/`\ifnum` 2、核心 9、A–C 7、数据销毁 4、机械批 51、S1–S9 关掉的 9 条（见 `AUDIT.md` 1.6） |
| 结构批 | **12** | #20–24、26–28、33–36：正文重复、未闭合的 `$$`/display/图、`\def` 类不在 META_CMDS、占位符粘连、initials 吞句界、`\ifcase`/`\ifodd`/`\tag`、`count_top_level` 恒 0 |
| 机械收尾 | **1** | #46（spawn 平台） |
| 未定量的 | 2 | `DECISIONS.md` D9（617 个空 display 的构成）、D10（display 里是否还有正文） |

结构批里最该先做的四条（都是"输出里出现了不该有的东西"）：

1. 未闭合的 unit 环境让前面的正文**重复一遍**（`_units_in_chunk` 不推进 `cursor`）；
2. 嵌套图输出控制字符 `\x02DIAG0\x02`；
3. 相邻占位符粘连（`REF1REF2`），公式记录与句子失联；
4. 未闭合的 `$$` 放弃整段扫描，数学原样留在句子里。

读代码这条路的结论：**它找到的东西比测试多一个量级**。所以以后两件事都要做——
自测/保真检查守住回归，逐行通读发现新缺陷；每修一条，先把触发输入写成探针。

### 6.4 剩下的七个名字：哪些该丢，哪些绝不能丢

修完 §6.3 还剩 7 个，其中 6 个属于"该丢或该转占位符"的文档命令，1 个是论文笔误。
处理它们之前要先分清两件经常被混为一谈的事：

| 问题 | 判据 | 例子 |
|:--|:--|:--|
| 它是**内容**还是**排版**？ | 删掉会不会删掉公式里的东西 | `\Re`、`\Bbbk`、`\mho`、`\ncong` 是内容（是符号），`\Needspace`、`\xymatrixrowsep`、`\lefteqn` 是排版 |
| 它该归**哪一类**？ | 在我们这边它是什么意思 | `\Re` 是实部（`\Re z` 是取值，照 `\sin` 归 `function`），`\Bbbk` 是域 k（一个符号，归 `const`），`\ncong` 是不全等（归 `relation`） |

**TeX 的 atom 类回答的是第一个问题的反面**：它只说排版时怎么留空（`\Bbbk` 是 close、
`\Re` 是 binop、`\sharp` 是 bigop），所以照搬会把 `\Bbbk` 变成右括号。因此：

* `\Im`/`\Re`/`\coth` → `function`，`\Bbbk`/`\mho`/`\sharp` → `const`，
  `\ncong`/`\lesssim`/`\coloneqq` → `relation`，`\ltimes`/`\choose` → `binop`，
  `\lefteqn` 与 `\ref` 一族 → `ignore`（词表里加，`_about` 写明按语义不按 atom 类）；
* `\Needspace`/`\symbolfootnote`/`\dedicatory`/`\xymatrixrowsep`/`\xymatrixcolsep`
  → `normalize.py` 的 `BARE_ONE`（连参数一起丢）；
* `\crefrange{a}{b}` → 一条 REF，`ref_target` 记两个 label。

**还有一种是"参数要拆"，加类解决不了**：`\raisebox{-0.25ex}[0ex][0ex]{x}`、
`\rotatebox[origin=c]{180}{x}` 里只有**最后一组**是内容，前面是抬高量、角度、以及可选的
`[0ex]` 高度/深度。给它们一个类没有用——`ignore` 会连内容一起删，`structure` 会把
`-0.25ex` 留在公式里。要做的是保留最后一组花括号、跳过 `[...]` 和前面的尺寸组
（`_unwrap_last_arg`，现在也认 `[..]` 和 `rotatebox`/`reflectbox`）。这类"参数里有内容"
的命令是单独一类，判据是"哪一组参数是读者要看的"。

**为什么不能直接丢掉 `\Bbbk`/`\Re`**：`\Re\frac{Z(\w)}{Z(\v)}` 丢成
`\frac{Z(\w)}{Z(\v)}`，"实部为零"就变成"这个商为零"，是另一条（而且通常不成立的）命题。
它们不是排版，它们是数学内容，只是恰好也被 TeX 排版类登记了一次。

---

## 7. 踩过的坑（每一条都是实际发生的）

| 坑 | 教训 |
|:--|:--|
| 一次 `\usepackage` 失败（`pstricks` 没装）→ `Emergency stop` → 1344 个探针全丢 | 外部工具调用要隔离每个危险步骤，并检查"报告出来的比送进去的少" |
| 重建名字表时把已判定的名字忘了（它们已从输出消失，收集不到） | **重建必须与旧表合并**，不能覆盖 |
| 加了 `--paper-id` 参数却忘了接线 | 端到端跑一遍才能发现；单测发现不了"参数没接上" |
| 提示词把"定义"写成 `unsure`，模型照着执行 | 提示词里的约定必须是论文读者真正的约定 |
| `\typeout` 长行被折行切开 | 定界符要独占一行，不能靠位置 |
| 一次 `cp` 把改好的文件覆盖回去 | 暂存目录与仓库要 `cmp` 确认，再提交 |
| 减法式修复（删名字）可能连内容一起删 | 每次减少都要配一个"内容没少"的检查 |
| **`diagram` 只在 `normalize` 里不透明，`latex2nl` 不认识它** | 同一份规范形式，两个阶段都得认；否则整套图变成正文，图里的 `\ar` 成了词，`\makebox{$…$}` 里的公式还单独成了一条 |
| **`\,` 被无条件删掉** | 细间距不是分隔符：`\beta\,n` 删掉后成了 `\betan`（`\lambdau`、`\sigmau`、`\inftyr`、`\varepsilonV` 同理，12 个不存在的地名全是这么造的）。删间距要留一个空格，不然就造出新名字 |
| **`\\s_0` 被读成 `\s`** | 扫描命令名要跳过 `\\`（换行）和控制符号；`latex2nl` 与 `normalize` 现在共用一个 `control_words()` |
| **角色答案只按 `fid` 存，跨论文套用** | 20 篇抽样的 700 次"已答"全是 Norin 的答案套到别的论文上，因为键里没有论文。键改成 `paper` + `fid` 后降到 110 次，且每条都对得上自己的论文 |
| **只比计数就宣布修好** | 这一轮四次修复，每次都要三个判据同时成立（正文词集不变、结构不变差、自测全绿）才算数 |
| **一个正则同时吃两种写法** | `\crefrange{a}{b}` 和 `\ref{a}{\bf (i)}` 长得一样：把第二组当范围标签，就把参考文献后面的 "(i)" 删掉了。逐词检查抓回来的，不是计数 |
| **把"他是排版类"当成"他是排版"** | `\Bbbk` 的 TeX atom 类是 close（排版时当右括号留空），但它本身是域 k，是内容。删不删看它是不是符号，归哪类看它在论文里是什么意思——两件事，两个判据（§6.4） |
| **答案写下来就会腐坏** | 公式 id 是位置索引：Norin 重跑后公式从 313 变 305，35 条答案里 7 条已经指向别的公式。所以 `roles.py` 现在逐字比公式，不一致就跳过并打印证据 |
| **"看起来处理了一半"最骗人** | `\raisebox{-0.25ex}[0ex][0ex]{x}` 出来的结果是 `\raisebox [0ex][0ex]{x}`：`{-0.25ex}` 被"删掉纯数字组"那条规则顺手删了，命令名和 `[...]` 留着。半截的痕迹让人以为已经处理过，其实是两条规则各做了一半。拆参数要整条一起看 |
| 顺手把同类命令一起丢 | `\symbolfootnote` 与 `\footnote` 一致地丢掉是对的，但那 69 词致谢确实没了。丢内容要写进交接、给出词数，不能只报"数字变好了" |
| `tail -1` 看自测结果，把 FAIL 藏了起来 | 看 `grep -c FAIL` 或退出码 |

---

## 8. 设计决定

- **封闭的归代码，开放的归模型**。TeX 能回答的不问模型；模型只答"论文自己的约定"。
- **模型输出永远是数据文件，不是运行时依赖**。仓库不装任何第三方包就能跑。
- **默认值不算结论**。`lexicon` 的 `default_if_unanswered` 只是回退，`open` 计数才是事实。
- **`--canonical` 是开关**，默认关闭，原始输入的行为一字不变（4 篇样例和 19 条角色判定
  依赖它）。
- **答案的键带论文**：`paper` + `fid`。宁可让一条答案因为"没写是哪篇"而少生效，也不要
  让它悄悄套到另一篇的同名 id 上。
- **一个不动的验收**：不动点 + 词表封闭。但它们看不见"内容错位"，所以另有
  `verify_text.py`（裸命令旁的文字是否丢）、`roles.py --check-answers`（答案有没有挂错
  公式）和每次减少时的内容对比。
- **命令名的"认识"不只来自词表**：词表、TeX 的判定、人/模型的答案，三者任一认识就算
  认识。判"认不认识"的地方要和其它检查共用同一套表，否则会报出一批已经答过的名字。
- **词表的类按语义定，不按 TeX 的 atom 类**。atom 类是"排版时两侧留多少空"，回答不了
  "这个东西是什么"：`\Bbbk` 是 close、`\Re` 是 binop、`\sharp` 是 bigop，照抄只会得到一堆
  排版类别。遇到 TeX 认识、词表不认识的名字，问的是"它在论文里指什么"。
- **删除要分两类**：符号（`\Re`、`\Bbbk`）在公式里有位置，删了就是改数学；排版命令
  （`\Needspace`、`\lefteqn`）连参数一起丢。判断前者用"删掉会不会删掉东西"，判断后者用
  "它有没有语义"。

---

## 9. 历史

按时间的详细记录看 `git log`（原 `HANDOVER-log.md` 已并入 §12）。要点与对应提交：

| 日期 | 事 | commit |
|:--|:--|:--|
| 11-16 | 初版：管线、语料台账、13 篇基线 | `5df57aa` |
| 11-16 | 修第一轮的错：display 内容在环境外、环境展开从未触发、`\ifthenelse` 取错分支 | `5b76d9a` |
| 11-16 | 全部不动点：`@` 边界、宏引用环、别名覆盖论文定义 | `908474c` |
| 11-16 | 嵌套定义不读、`\ifthenelse` 去上限 | `b6ada35` |
| 11-16 | 问 TeX 名字：`tex_oracle.py`、`NameTable`、答案回灌 | `8385557` |
| 11-16 | 全语料覆盖、三个静默丢名字的坑 | `ff882e9` |
| 11-16 | 每篇可以有自己的答案 | `a2d79de` |
| 11-16 | 模型驱动（本地 + 云端 + 两种协议） | `78716be` |
| 11-16 | 环境文件读 key | `3769f91` |
| 11-16 | 20 篇端到端，抓出 `--paper-id` 没接线、占位符宏体 | `6b89198` |
| 11-16 | 规范文本接进 `latex2nl`、锚定窗口 | `38ca7f0` |
| 11-16 | 定义不当问题问、去掉只有公式的句子、驱动入库 | `e6d7dca` |
| 11-16 | 提示词写对约定、三类残留清理 | `8282a16` |
| 11-16 | 单 token 参数 | `32763fc` |
| 11-16 | 第二轮：`\DeclareMathAlphabet`、`diagram` 两个阶段都认、答案来源并列、`\Set` 进词表、细间距删除不再造名字、`\\` 不再读成命令、TeX 补判 9 个名字 | `2330edb` |
| 11-16 | 第二轮：角色答案带论文（`paper`+`fid`）、`--check-answers`、答案 35 → 145 | `8dc4311` |
| 11-16 | 第三轮：TeX 认识的名字按语义进词表、文档命令进 `BARE_ONE`、`\crefrange` 变 REF | `b5b5a44` |
| 11-16 | 第三轮：`\raisebox`/`\rotatebox` 拆参数、公式里的 `\(..\)` 去掉 | `0d86355` |
| 11-16 | 第四轮：交接补运行环境（会话大小、切模型、压缩实测） | `e3fda82` |
| 11-16 | 第五轮：tokeniser 下划线、容器标记、texdraw、`\special`、`\xspace` | `c1e7ad5` |
| 11-16 | 第五轮：答案按新 id 重锚定、§6 重写 | `05dc4f7` |
| 11-16 | 全语料四段跑通（5614/5614）、`--jobs`/`--cleanup` | `bfc4e65` |
| 11-16 | **花括号里的数字被当长度删掉**（`\Phi_d^{-1}`→`\Phi_d^`）、`@` 管道、`\nicefrac`/`\accentset` | `49e97bb` |
| 11-16 | mathstyle 占位符、`\newlength` 声明的名字是寄存器 | `1606542` |
| 11-16 | 环境按频次修：`\newtheorem`（含 `*`）、大写回退、`CD`/`subarray`/矩阵变体 | `1925e97` |
| 11-16 | 名字队列跑通模型（400 导出 → 333 答 → 合并），待答 627 → 292 | `f091220` |
| 11-17 | `\addcontentsline` 一族以外的散文命令：`\hyperref`/`\marginpar`/`\tag`/`\proof`/省略号 | `48d086b` |
| 11-17 | 未闭合 `$`/`\(`/`\[` 仍是公式；整块 bibliography 被正确丢弃 | `5714e2e` |
| 11-17 | 声明驱动的寄存器（`\newsavebox` 等）、`\@` 名、`\m@thV` | `bffd369` |
| 11-17 | 规则总表 `RULES.md`（六动作、十类、三坑） | `b3ce22e` |
| 11-17 | 规则表由代码生成，`--check` 守门 | `18fbddd` |
| 11-17 | `--outside` 分诊报告（945 私有 / 162 队列 / 33 管道 / 19 宏 / 6 不一致） | `4d6bf9e` |
| 11-17 | 增长曲线（600 篇：功能类封顶 30，名字层不收敛）+ 机器可读表 `handling_table.json` | `0c86a22` |
| 11-17 | 逐行通读：间距命令吃组、`\ifnum` 只删一半 | `739ce9e` |
| 11-17 | 逐行通读第二批：定义吞命令、`\color` 吃正文、bibliography 残 `\end`、`\newif` 尾巴、未闭合图删全文、列表引导句、`\href` | `c479f7f` |
| 11-17 | 缺陷清单 `AUDIT.md`（已修 9、未修 20+，每条带触发输入） | 见本表 |
| 11-17 | A–C：`ask_roles` 按 `(paper,fid)` 取人答、原子写、工具传 `paper=pid` | `d856d3a` |
| 11-17 | 数据销毁三条：答案库不被覆盖、`__error__` 不进名字表、oracle 缓存坏了拒绝 | `de81292` |
| 11-17 | 机械批三段 51 条（工具层：校验、原子写、陈旧产物、计数、日志换行） | `b72061f` `6a9e047` `b819a60` |
| 11-17 | 机械批的补验：20 篇回归 + 四处单元检查 | `41d3c48` |
| 11-17 | 需要拍板的八条写成 `DECISIONS.md` | 见本表 |

---

## 10. 仓库约定

- `articles/` 与 `articles/format_survey/` 是基线，不随每次改动重跑。2026-11-17 按 S9 重跑过一次（口径变了：`\begin`/`\end` 不再算命令、定义体不再计数、`\beq` 类别名展开），旧版在 tag `survey-baseline`（5df57aa），要对比 `git show survey-baseline:articles/format_survey/growth.tsv`。
- 不改 `data/*.json` 里的人工判定；新判定走 `--export` / `--merge` 接口，并在加完后跑
  `roles.py --check-answers`。
- `data/judgements_roles.json` 里 `by` 是 `person` 的那些是**唯一能做独立对照的答案**；
  加新条目时不要把助手的标注混进去，`by` 和 `source` 要写清。
- `out/<论文>/` 里的 `judgements*.json`、`sentence_answers.json` 是人工答案，重跑会
  让公式 id 位移、判定挂错，**不要覆盖**。
- 兄弟仓库 `GTED/`、`dsr/`、`DepCCG/`、`SPRING/` 是独立仓库，不要动。
- Windows 侧编辑要用暂存目录 `/mnt/c/Users/asus/AppData/Local/Temp/nlprep_stage/`，
  `write` 工具写不了 `\\wsl.localhost` 路径（`read` 可以）。

---

## 11. 运行环境：会话大小、切模型与压缩（2026-11-16 实测）

这一节不属于管线，但它能让一整轮工作白做，所以写在这里。

**症状**：切到 `ifapi/claude-opus-5-5`，每个 turn 立刻结束，界面报输出 token 上限，回答空白。

**根因不是"模型输出太多"，是输入就超窗**：

| 事实 | 数值 |
|:--|--:|
| 那个 turn 发出去的 prompt | 574,629 token（`usage`: input 4 + cacheWrite 574,624） |
| 该路由声明的窗口 | 262,144（插件默认值，见下） |
| provider 的返回 | `stopReason: "length"`，`outputTokens: 1` |
| 切模型后第一个 turn 压缩了吗 | **没有**，直接发 |
| 第二个 turn 压缩了吗 | 压了，摘要撞上 65,536 上限 → `summarization truncated at the token cap` |

**为什么窗口只有 262,144**：`cordis.patch.yml` 里的第三方 provider（`ifapi`、`codexforme`、
`sub2api`）在 `models:` 下只写了 `id/name/input`，没有 `contextWindow`/`maxTokens`。
`@deepseek-ai/dsh-llm-pi-ai` 的解析顺序是
`entry.contextWindow ?? base?.contextWindow ?? defaultContextWindow`，而这些 id 不在 DSH
自带目录里，于是落到插件默认 `DEFAULT_CONTEXT_WINDOW = 262144`、`DEFAULT_MAX_TOKENS = 32768`。
`deepseek-official/deepseek-flash` 在自带目录里，是 `contextWindow 1000000` / `maxTokens 256000`。

**为什么压缩救不回来**：`dsh-compaction-basic` 的摘要输出预算默认 `maxTokens = headroomTokens
= 65,536`，压缩失败是 fail-closed（`error.code = MAX_TOKENS`），失败后照样发原请求。
控制1 会话的记录给出阈值：197k / 322k / 330k 时会话能压进去（成功），488k / 570k 起全部失败。
**结论：会话 ≲33 万 token 才压得动。**

**已改的配置**（2026-11-16，用户定的方案）：`cordis.patch.yml` 末尾加

```yaml
- id: compaction-basic
  name: "@deepseek-ai/dsh-compaction-basic"
  config:
    modelPolicies:
      - provider: deepseek-official
        model: deepseek-flash
        thresholdRatio: 0.2
```

`dsh-compaction-basic` 的算法与代入值：

```
messageBudget  = contextWindow - reservedCompletionTokens = 1,000,000 - 256,000 = 744,000
pressureBudget = messageBudget - headroomTokens(65,536)                        = 678,464
threshold      = min(contextWindow * thresholdRatio, pressureBudget)
retainTokens   = messageBudget * retainRatio(0.16)                             = 119,040
```

所以触发点 678,464（ratio 0.8）→ **200,000**（ratio 0.2），保留尾巴 119,040 < 触发点
（插件有 `retainTokens < thresholdTokens` 的断言，不满足会直接报配置错误）。目的是让
会话长期待在 20 万以下，任何 262k 窗口的路由都能切过去。原文件备份在
`cordis.patch.yml.bak-20261116-171615`。

**实测结果（2026-11-16 17:30，改完配置之后）**：

| 观察 | 数值 | 说明 |
|:--|:--|:--|
| 压缩有没有触发 | **有**，`compaction/start turn=13` | 当时 prompt 579,814：低于旧阈值 678,464、高于新阈值 200,000 —— **所以 `patchReload: live` 确实生效，不用重启应用** |
| 压缩结果 | 仍报 `summarization truncated at the token cap` | 摘要预算已经提到 120,000，还是被截断 |
| 之后 | 原样发送，turn 13 正常完成（prompt ~543,000） | 在 1M 窗口的模型上不影响使用 |

**所以这个会话压不动，换新会话是唯一出路**：把 58 万 token 的历史压成"一次响应装得下"的
完整摘要，超出了单次能力——120k 输出也不够。配置对未来是对的：20 万触发时，需要摘要的
旧历史只有 `200,000 - 119,040 = 80,960` token，一次普通摘要绰绰有余。

另：turn 12 在 `ifapi/claude-opus-5-5` 上（prompt ~57 万 对 窗口 262,144）仍然是 max-tokens，
和预期一致。

**两个 DSH 侧的问题（都复现过，不是我们的代码）**：

1. 切模型后的**第一个** turn 不拿新窗口做检查，直接发；压缩要等下一个 turn 才开始。
2. 压缩失败后照原样发送，不拒发，也不强制重压——所以"失败"只表现为一次空的回答。

**判据**：写论文处理任务时，会话 prompt 超过 ~30 万就不要往 262k 的路由上切；要切就先在
1M 窗口的模型上压到 20 万以下。`request/context` 事件里有每次请求的实际窗口值，
`assistant/message` 的 `usage` 里有实际 token 数，两个数一比就知道能不能切。

## 13. 最近一轮（2026-11-25）

| 事 | 结果 | 证据 |
|:--|:--|:--|
| 切分层与公开包同步 | 19 个文件逐字节一致 | `scripts/check_splitter_sync.py` |
| DepCCG B 方案：公式角色进解析结果 | `sem: {token: clause}`、`role_unsure`、`roles_source` | `DEPCCG-STATUS.md` §3.5；danmark 前 40 句 9 条带 `sem` |
| `run_corpus` 解析列 | 解析率、叶子一致率、根范畴分布 | 40/1427 句、叶子 40/40、根 `S[dcl] 37 / NP 3` |
| 选句层 `selection.py` | 规则 1–10；100 篇 3,711 命题、2,141 条目；角色只判确定无疑的，其余 4,391 句出题 | `SELECTION-PLAN.md` §6.5 |
| 关键词表 | 135 条（41 certain / 94 candidate），已接进 `selection.py`；5,614 篇普查、S4 0 反例、S5 41 条全过 | `SELECTION-PLAN.md` §4.2 |
| LLM 接入 | `ask_select.py` 已接：证据换成原句、8 路并发、每 5 批落盘；5 篇端到端 480 题答 466（97%），角色题 227→19 | `SELECTION-PLAN.md` §4.2.9 |
| 正文段落 | 调研 20 篇：2,094/2,589 段（80.9%）未被选句碰到；人工 100 段：keep 一致 69.4%、kind 54.1%（<80%）→ 以人工为准；人工 keep 句数 83.5% → 已实现并跑完 `paragraph` 题：100 篇 9,498 段候选，判完 **100%**，`keep: yes` 6,252 段（65.8%）；段落记录在 `selection_prose.jsonl`，未升格 | `SELECTION-PLAN.md` §6.7、`PROSE-SURVEY.md` §8 |
| Lean 配对 | 5 篇真实仓库、3,737 条声明；机械配对率 7.4%（14/188）；人工核对 **0 yes / 13 partial / 1 no**；编号→单元 92.9%、整条命题 0% → 需条目级配对 | `LEAN-PAIRING-PLAN.md` §6 |
| 脚本改名 | `select.py` → `selection.py`：conda python3.13 下 `select` 非内置，被仓库同名文件遮蔽导致 `--merge` 崩；复测 38/38、30/30 | §4.2.10 |
| 角色判定改为保守 | 机械 6,164/9,880（62.4%），精确率 95.8%；3,716 句交模型 | `ask_select_roles.py` |
| 选句标准集 | 150 条，AI 复核（`by: AI`），可读版 `gold_review.md` | `data/selection_gold.jsonl` |

| 选句规则改为"确定才机械" | `SELECTION-PLAN.md` §1.0、规则 2/4/5/6/9、§2 的 `selection_llm_todo.json` | 100 篇：机械 4,301 句、待答 5,514 句 |
| 选句代码核查与修复 | `SELECTION-PLAN.md` §8（11-26 夜问题清单）与 §8.5（11-27 修法与复验） | 结构标准集 3,720/3,720；两次运行 100/100 逐字节相同；`probe_select` 38 条、`run_all` 30/30 |

**接着做什么**：按 `SELECTION-PLAN.md` §8.5 之后的三步——问 LLM（`ask_select.py --answer`，13,046 道）、
人工抽检 40–50 条把 `by: model` 变成可报的准确率、最后进 `TREE-PLAN.md`。

**2026-12-02：整树生成这一层已推翻**（`TREE-PLAN.md` §6 顶部横幅与 §6.6）。13 轮实测人工判整树正确率
在 25%–54% 之间无趋势，换 `qwen3.8-flash` 后 14/26（53.8%）且错误类型不变；机械检查样本内 10/10、
held-out 召回 0.071。脚本 `ask_structure*.py`、`ask_construction.py`、`check_structure.py`、`lean_formula.py`
与 `data/constructions.json` 已删，人工判定留在 `out/structure-archive/`。改为只为比较的五个分项
（分支结构、公式槽、前提/结论、量词、结论形态）各产出一个可检验的片段。选句层不受影响。

## 12. 已合并：`HANDOVER-log.md` 的要点（2026-11-20）

逐次会话日志已删，仍有用处的部分在这里；逐轮的完整记录看 `git log`。

**修掉但值得记的三处（根因，不只是教训）**

- **`\rightarrow` 里含 `\right`。** 用 `"\right" in body` 判大括号，16 条公式被误报"有集合
  构造式"；改成 `re.search(r"\\(?:left|right)(?![A-Za-z])", body)`。
- **撇号被替换。** `Lin’s` 用 U+2019，分词拆所有格时写死 ASCII `"'s"`，往返失败 6 句；改为保留原字符。
- **命令表有两份。** `KNOWN_MATH_COMMANDS`+`GREEK` 与词表并存，实为子集（329 + 35 ⊂ 432）；
  删除前后输出逐字节相同。

**模型评估（同一批 15 条评分项，样本不重叠）**

| 提示词 | 与人工一致 |
|:--|--:|
| bare（一句话） | 7/15 = 47% |
| taught（写清判据表） | 14/15 = 93% |
| few-shot（+6 示例） | 14/15 = 93% |

动作一致 10/12 = 83.3%，类一致 8/12 = 66.7%（12 个 TeX 判过的名字上校准）。

**两条机械规则：`We put …` 的正确处理是不问。** 公式体含 `:=`/`\coloneqq`/`\overset{def}{=}`
→ 在定义；句子是 "put/set/write/define + 一串占位符"（多公式也要识别）→ 都在被定义。
第二条一开始只认单个公式，11 条里还剩 10 条；改成提取整串 id 后全部消失（0708.2512 候选 76 → 59）。

**"句数变多"的根因**：只有公式的"句子"——占位符 `MATH1000` 是四个字母，`[A-Za-z]{2,}` 放过了
它；判断前先去占位符再查字母（1912.05938 996 → 1163）。

**环境与仍然不做的**

- `pstricks` 本机没装（`kpsewhich` 空），语料 187 篇用 `\usepackage{pstricks}`、35 篇用
  `pspicture`；从 CTAN `base.zip` 解 36 个文件到 `~/texmf` 后 `\pnode` 仍 undefined；
- **LaTeXML 评估**：同一篇论文 2 分半、0 错误、3,513 个公式节点全带原始 LaTeX、正文 0 残留，
  但脚本只要 2 秒——**结论：只做句子层面的树，脚本够用；要吃结构，在建树阶段整体换前端**，
  而不是局部替换（代价是重写 `find_math_spans`/`_segment`/`_clean_segment` 那一半）；
- **不做**：xparse 全可选参数（`\NewDocumentCommand{\VN}{O{} O{}}` 裸调用匹配不上，抽样 8 个
  名字约 4,000 次）；单 token 参数（`\cat C` 1,478 次，需另写参数读取器）；行内 TikZ 里不带 `;`
  的 333 个 `\draw`/166 个 `\node`。

**仓库约定补两条**：`.py` 文件名不能撞标准库（`enum.py` 会让 `import re` 失败）；
脚本在 `C:\Users\asus\AppData\Local\Temp\nlprep_stage\` 里改、`cp` 进 WSL、`cmp` 确认一致。
**env 表补两行**：`NL_PREP_LOCAL_MODEL`（本地模型名，`qwen3:8b`）、`NL_PREP_LOCAL_KEY`（本地 key，
通常留空）。
