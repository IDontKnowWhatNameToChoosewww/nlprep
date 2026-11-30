# DepCCG 现状核对（2026-11-24）

本文是一次**实测核对**的记录：把 `DEPCCG-ISSUES.md`、`DEPCCG-PLAN.md` 里列的待办逐项在当前代码上
重新跑了一遍，回答"DepCCG 修完了没有"。

**结论：没有修完。**解析本身已经稳定可用（能跑、可复现、接上了闸门），但让 DepCCG 对公式有意义的
**B 方案（公式角色进入解析结果）没有做**；另有两处是 11-23 清理与上游合并留下的问题，需要先修。

`DEPCCG-ISSUES.md` §1 "没接进管线，4 处全为 0" **已过时**：§4 第 1–5 步已做（§3.5），只剩 §2.3 主谓宾规则与 §2.4 约束类公式的处理需要人或人工看树。

---

## 0.5 2026-11-25：切分已同步到标准仓库，DepCCG 在新切分上复验通过

`gted/nlprep/scripts` 的切分层已与 `fornlprep`（`0105fea`）逐字节一致（19 个文件，`check_splitter_sync.py` 0 差异）。
用同步后的切分重跑 danmark：

| 项 | 结果 |
|:--|:--|
| 切分 | 1,458 句 / 2,983 公式；`verify_output --strict` **rc=1**（8 条 `check:linkage`，见下） |
| DepCCG | **1,427 / 1,427 有树，失败 0**，72.8 s，叶子与词元**全部一致**，主谓宾字段 1,427 条 |
| 根范畴 | `S[dcl]` 1,161 / `NP` 257 / `S[qem]` 5 / `S[q]` 4 |

**rc=1 不是同步造成的**：用标准仓库自己的 `run.sh` 跑同一篇，`issues.json` 的 `counts` 与我们完全相同
（`check:C4` 10、`check:C5` 42、`check:linkage` 8、`check:pending` 353、`formula:diagnostic` 13）。
新版本在 danmark 上本来就报 8 条 `missing or misplaced formula label`（`eq:ranact` 等）和 353 条
`<fid>/relation` 复核项。

另：**公式标签现在会写进 `formulas.json` 了**（作者在 `6712f7c` 里做了）。本文 §2.1 与 §3 里
"公式标签没导出"的说法已过时，`\label{eq:x}` 的 display 记录 `label` 为 `eq:x`。

---

## 0. 核对用的输入与命令

| 项 | 值 |
|:--|:--|
| 切分 | 公开包 `fornlprep/run.sh danmark.tex`（含上游 5 个提交与本分支修复），1,459 句 |
| 解析 | `gted/nlprep/scripts/parse_depccg.py`，`~/venvs/depccg`，CPU，`--processes 12` |
| 模型 | `~/.cache/depccg/tri_headfirst`（`tagger_model.pt` 212 MB，完整） |

```sh
cd /home/roger/gted
sh fornlprep/run.sh danmark.tex /tmp/dm                       # 切分
~/venvs/depccg/bin/python nlprep/scripts/parse_depccg.py --run /tmp/dm   # 解析
```

> 注意：**没有 `run` 子命令**。文件头的说明与 `DEPCCG-PLAN.md` 写的
> `parse_depccg.py run --run OUT` 照抄会报 `unrecognized arguments: run`（见 §3.3）。

---

## 1. 已完成（实测通过）

| 项 | 实测 | 位置 |
|:--|:--|:--|
| 全篇解析 | 1,427 / 1,427 句出树，失败 0；82–87 s | `parse_depccg.py:419` `cmd_run` |
| 纯公式句跳过 | 1,459 − 32 个 `formula_only` = 1,427，正确 | `parse_depccg.py:361` `read_run`（`:370`） |
| 根范畴 | `S[dcl]` 1,161 / `NP` 257 / `S[qem]` 5 / `S[q]` 4 | 用 CLI 的 5 个根 |
| **可复现** | 同一篇跑两次，`parses.jsonl` **逐字节相同**；前 300 句单独跑 vs 全篇 **300 / 300** 相同 | `tag_batchsize=1` 为默认（`:110`、`:576`） |
| A 方案（强制范畴） | 已否；给定范畴一个都不在标签集里时报错退出（rc 2） | `force_map` `:405` |
| 账本 | `parse:coverage` / `parse:failed` / `parse:leaf_mismatch` / `parse:root` 已登记 | `data/issue_kinds.json:130–145` |
| 闸门 | `verify_output` 读 `parses.jsonl` 并检查 | `verify_output.py:75` `_parses`、`:95` `check_parses` |
| 接线 | `run_paper.sh` 有可选解析步，`NL_PREP_PARSE=1` 打开，默认关 | `run_paper.sh:217–224` |
| 主谓宾 | 每条记录带 `spans: {subject, predicate, object, fragment}` | `spans()` `:294` |

主谓宾的实际输出（danmark 前三句）：

```
s1  主语 we   谓语 prove that complex irreducible rigid MATH2-local systems …
    宾语 a theorem of Katz for MATH3
s2  主语 We   谓语 do so by showing that the Hecke eigensheaf …
    宾语 itself motivic                  ← 错（§2.3 系表补语）
s3  主语 we   谓语 work entirely over the complex numbers
```

---

## 2. 未完成

### 2.1 B 方案：公式角色没有进入解析结果（核心）——**已接，见 §3.5**

`read_roles()`（`:376`）与 `placeholder_roles()`（`:394`）两个函数都写好了，但
**`placeholder_roles()` 在代码里没有任何调用点**。

实测：先跑 `roles.py` 生成 `roles.json`，再解析 60 句，每条记录的字段是

```
['env', 'forced', 'log_prob', 'part', 'sid', 'spans', 'tree', 'unit']
带角色字段的记录: 0 / 60
```

后果：树里的 `MATHn` 叶子只是一个名词，**不知道自己是命题、约束还是项**。按 `DEPCCG.md` §7.1
的结论，CCG 的从句由规则拼出，公式占位符永远当不了从句叶子，所以公式的逻辑地位只能由我们的
`role` 提供——这一步不接上，解析结果对公式没有信息量。

**要做的**（设计见 `DEPCCG-PLAN.md` §3）：

1. `cmd_run` 读 `roles.json`（没有就退回 `formulas.json` 的机械 `role`），对每句调用
   `placeholder_roles()`，把结果写进记录，字段名按 PLAN §3.2 **不要叫 `cat_role`**；
2. 排除粘连占位符（`MATH3th`、`MATH2-local`，PLAN §3.3）；
3. 探针：有 `roles.json` 时字段非空、与 `roles.json` 一致；没有时退回机械角色。

### 2.2 `run_corpus` 没有解析统计——**已加，见 §3.5**

`run_corpus.py` 里 `parses` 出现 0 次。跨篇看不到解析率、叶子一致率、根范畴分布。

### 2.3 已知的主谓宾错误（未修）

| 类型 | 例 | 原因 |
|:--|:--|:--|
| 虚主语 | `there has been progress on …` → 主语 `there`，宾语 `progress …` | 逻辑主语落在宾语位置 |
| 系表 / 被动补语 | s2 `do so by showing … is itself motivic` → 宾语 `itself motivic` | 补语被当成动词宾语 |
| `that` 从句 | `we prove that …` → 宾语空 | `that` 从句不是 `NP`，按设计不猜；可另加 `complement` 字段 |

### 2.4 约束类公式怎么处理（需要决定）

`Let $n\ge 2$` 里的公式是约束，替换成 `this holds` 读不通。可选：换成名词短语（`a number`）、
保持占位符不动并接受被当名词、或者只在角色字段里标注、不改词元。**这是设计选择，等人定。**

### 2.5 它的定位：第二意见，不是机械判定器（2026-11-29）

起因：段落选句现在是**整段**问模型（一段一题）；如果主谓宾可信，就能**拆到句子**判——一段论证里
夹着的定义只取那一句，正合"只用保证包含"的要求。于是先要回答"主谓宾能不能信"。

**结论：不能当机械判定器。** 理由有三条：

1. DepCCG 本身是统计模型，训练语料不是数学文本；`MATHn` 占位符、系表句、`that` 从句、虚主语
   正是它的弱项，而这三类恰好是数学命题句的常见形态（§2.3）；
2. 即使句法完全正确，**句法主干不等于逻辑结构**：`For every MATH1 there is MATH2 such that …`
   句法主语是 `there`，逻辑上是 ∀∃ 两层；
3. 规则一多就有反例（关键词表 49 个"确定"词里降级了 8 个），把解析结果当规则输入会把错误放大。

**它的用处是"第二意见"**：与模型判断相互独立，两者一致处可信度高，不一致处才值得人看。

**怎么量（改过的方案）**：不再用 50 句人工通读（那只能说明解析质量，不能说明对我们有没有用），
改成**比结果**：

| 步 | 做什么 | 用什么标签 |
|--:|:--|:--|
| 1 | 用主谓宾里可机械识别的形态（祈使句、定义动词、`we prove/show`、`this paper/Section` 主语）写一版**句子级**分类规则 | — |
| 2 | 在同一批段落上判 `kind`，与已有标签比一致率与混淆矩阵 | 100 段人工标注 + 9,498 段模型标注 |
| 3 | 只在**准备机械判**的那几种形态上抽 **10–15 句**核对，确认没有第二种读法 | 人工 |

**试跑已做（2026-11-30，全量 2,094 段）**：按第 1 步写了一版句子级规则
（祈使句 + `Let/Define/Denote…`、任意位置的定义动词、`this paper/section` 主语、
`we prove/show`/`hence` 等谓词），按"一段内优先级最高的一句"汇总成段落 `kind`，
与已有标签比：

| 标签 | 段落 | 一致率 |
|:--|--:|--:|
| 100 段人工标注 | 100 | **37.0%** |
| 2,051 段模型标注 | 2,051 | **33.3%** |

混淆（人工 100 段）：`definition→assertion` 17、`assertion→argument` 9、
`navigation→argument` 9、`navigation→assertion` 6；模型 2,051 段上同样是
`argument→assertion` 273、`definition→assertion` 225、`argument→argument` 245 为主。

结论：**主谓宾里的形态不足以判段落 kind**，规则版只能当"第二意见"的一个信号，不能当分类器。
第 2 步到此为止；要再往前，得换更强的句子特征，或直接让模型给候选句标 kind、DepCCG 只做交叉核对。

实跑成本：5,354 句分 18 块（每块 ≤300 句，句子截到 80 词元）跑完，**约 28 分钟**（个别块
5–9 分钟，长句多）；比按 danmark 句速估的 5–6 分钟慢，原因是这些正文句子比 danmark 平均长得多。

规则脚本与结果文件已按 §2.5.1 删除，数字保留在上表；仍要复现时按 `out/depccg-review/` 的
LLM 实验脚本重跑同一批 100 段。

**换 LLM 判句子、DepCCG 只做交叉核对（2026-11-30，100 段/281 句）**：按上面的替代方案，
让模型给每句标 6 类 `kind`（固定选项、每批 12 句、8 路并发），再按"段内优先级最高的一句"
汇总成段落 `kind`，与 100 段人工标签比：

| 判断者 | 段落一致率 |
|:--|--:|
| **LLM 判句子 → 汇总段落** | **59.0%**（59/100） |
| DepCCG 形态 + 规则 → 汇总段落 | 37.0%（37/100） |

句子级上，LLM 与 DepCCG 规则的一致率只有 **32.6%**（87/267）；DepCCG 规则把大量
`definition`/`argument`/`navigation`/`setup` 都判成 `assertion`（混淆里 39、36、28、23）。

结论：**语义判断用 LLM，DepCCG 只当第二意见**这条分工成立——LLM 明显好于解析形态规则，
但仍只有 59%，说明句子级判断还需要上下文（段落/前一句）和更好的提示，不能只给单句。
脚本与结果：`out/depccg-review/ask_sentkind.py`、`compare_llm.py`、
`llm-vs-depccg-100.json`。

**改成整段判、加标题与前后句（2026-11-30）**：按"只判正文段落"的方案，每段一题，
题里给该段所在节的标题、它前面两段末尾两句、后面两段开头两句（同一篇里相邻的未碰到段落），
让模型给整段一个 `kind`，与 100 段人工标签比：

| 做法 | 段落一致率 |
|:--|--:|
| 逐句判 LLM、再按段汇总 | **59.0%** |
| 整段判 + 标题 + 前后句 | **54.0%** |
| DepCCG 形态 + 规则 | 37.0% |

整段判反而低 5 个百分点：一段里常混着定义、断言和论证，整段一个标签必然丢信息；
"前后句"来自相邻的未碰到段落，未必真是原文紧邻的句子。混淆里 `assertion→argument`（9）、
`navigation→assertion`（6）、`navigation→argument`（4）、`setup→argument`（3）。

结论：**逐句判再汇总**比整段判更接近人工；要再抬，得用原文真实的上下文（不是相邻段落），
或者接受"段落 kind 本身有多解"、把人工标签也当作有噪声的目标。
脚本与结果：`out/depccg-review/build_ppc.py`、`ask_ppc.py`、`cmp_ppc.py`、
`paragraph-ctx-100.json`。

**"一致率"在这里的定义**（三次实验共用）：两边标签**完全相等**的条目数 ÷ 两边都有答案的
条目数。`abstain`/没答的不进分母；参照是**人工标签**，不是独立真值，所以 100% 不一定是天花板，
人工标签本身也可能有多解。混淆矩阵按"人工→模型"计数，例如 `definition→assertion: 17`
表示 17 段人工标 `definition`、模型判成 `assertion`。

### 2.5.1 决定（2026-11-30）：停掉规则实验，生产粒度留在段落

三种做法在同一批 100 段人工标签上的结果：

| 做法 | 段落一致率 | 由谁判 |
|:--|--:|:--|
| DepCCG 形态 + 正则规则（已删，脚本曾为 `kind_rules.py`） | **37.0%** | 句法 + 规则，**没有模型** |
| 整段判 + 节标题 + 前后句（`ask_ppc.py`） | **54.0%** | 模型 |
| 逐句判再由模型汇总（`ask_sentkind.py`） | **59.0%** | 模型 |

**停掉 DepCCG 规则这条线**，理由有三条：

1. **它绕过了模型**：整条链只有统计句法和正则，等于用更弱的办法重做模型已经做好的判断
   （100 篇 9,498 段的 `kind` / `keep` 早已由模型答完），而结果还差 22 个百分点；
2. **它把错误放大**：`hence`、`we prove/show` 这类形态被规则一律当 `argument`，模型却常标 `assertion`
   （混淆矩阵 `assertion->argument` 9 条）——"因此 X 成立"在数学上既可以是论证的一步，也可以是断言本身，
   按现有定义不是确定无疑的，不该进机械判；
3. **它的潜在价值本来就小**：句子级细分的用处是"从一段论证里只取夹着的那句定义"，而这种情况很少——

| 类型 | 段数 | 含定义词 | 含断言词 | 多句 |
|:--|--:|--:|--:|--:|
| `argument` 未保留 | 608 | **4%** | 30% | 68% |
| `definition` 保留 | 497 | 28% | 8% | 70% |
| `assertion` 保留 | 369 | **3%** | 25% | 48% |
| `setup` 保留 | 202 | 9% | 11% | 72% |
| `argument` 保留 | 29 | **3%** | 31% | 65% |

608 个未保留的论证段里只有 4% 含定义词；被保留的论证段只有 29 个（占全部保留段的 **0.5%**），
其中 3% 含定义词。也就是说"论证里夹定义"这类样本总共几十段，**为它引入句子级切分不划算**。

**DepCCG 的位置**（2026-11-30 改定）：

| 阶段 | 用不用主谓宾 | DepCCG 做什么 |
|:--|:--|:--|
| 选句（角色题、段落题） | **不用** | 不进题面。11-30 中午曾把 `subject/predicate/object/root` 附进题面作证据，已撤回：选句问的是"这句在命题里干什么"，主谓宾帮不上；提示词也没解释这些字段，模型只能把一个可能错的句法分析当事实 |
| 建树（`atom` = 谓语 + 有序论元） | 由模型切 | **不用**（2026-11-30 改）：`scripts/ask_structure.py` 直接取整段原子命题（不切主谓宾）；原计划的"对拍"撤掉——同提示词重复的一致度只有 0.731、换问法 0.394，拿一个在数学句上已知有错的分析器对拍没有增益 |

它不参与机械判定、不产生规则、不进 `selection.py`。§2.3 的三类错误（系表补语、`that` 从句、虚主语）
就是对拍时最可能出现分歧的地方，也正是人工抽检应当优先看的地方。

**生产粒度定为段落**：`paragraph` 题一段一题，答案进 `selection_prose.jsonl`。
句子级逐句判（59%）虽然比整段判（54%）更接近人工，但一是要多问 5,354 道题，二是按上表的混杂率，
它多认出来的东西很少，**暂不采用**；如果以后要提段落 `kind` 的准确率，优先走"用原文真实的上下文"
而不是"拆到句子"。

第 3 步的核对清单仍保留在 `nlprep/out/depccg-review/depccg-review-50.md`
（danmark 50 句正文；实测 3 句祈使、2 句虚主语、14 句宾语为空，其中
`where the action MATH239 is induced by the point MATH240` 把施动者并进了谓语），
只在需要人工看分歧时用，不再作为规则开发的输入。

---

### 2.6 原定的下一轮（**已停止**，2026-11-30）

> 按 §2.5.1 的决定，本节第 1–4 步（20 篇全量解析、句子级规则、三种比法）**不再执行**；
> 下面的内容保留为当时的计划记录，不再更新。

首轮只用了 100 段人工标注、段落级汇总（一段取优先级最高的一句），一致率 37%。
那个数字说明的是"**段落级求和会掩盖句子级信息**"，不是"主谓宾没用"。
下一轮把口径拆开：

| 步 | 做什么 | 输入 | 输出 | 用时 |
|--:|:--|:--|:--|:--|
| 1 | 抽出 20 篇的段落清单（2,094 段、5,354 句） | `PROSE-SURVEY.md` 里的语料 + `out/prose-survey/prose_items.json` | `out/depccg-review/prose-sentences.jsonl`（一段一行，列出句子的 `sid`） | 秒级 |
| 2 | 这 20 篇各自切分 + DepCCG 解析 | 同上 | 每篇 `out/parses.jsonl` | 5–6 分钟（CPU） |
| 3 | 句子级判 `kind`，**不再求和成段落** | 上两步 | `out/depccg-review/sentence-kinds.jsonl` | 秒级 |
| 4 | 三种比法 | 上一步 + 两批标签 | 三个数字，见下 | 秒级 |
| 5 | 人工只看不一致处 | 第 4 步的分歧清单 | 20 条裁决 | 约 1 小时 |

第 4 步的三种比法是关键——它们回答的问题不同：

| 比法 | 问的问题 | 判据 |
|:--|:--|:--|
| (a) 规则 vs 100 段**人工**标签 | 规则判的类型对不对 | 一致率 ≥ 85% 才算可用；37% 那一版明显不够 |
| (b) 规则 vs 9,498 段**模型**标签 | 两者分歧有多大 | 分歧率 < 20% 说明模型和规则基本同向，DepCCG 作为"第二意见"没有额外信息 |
| (c) 只比**准备机械判**的几类 | 那几类形态能不能机械判 | **必须 100%**（与选句 §1.0 同一把尺），错一条就把那一类收回去 |

第 (c) 步是唯一会改动产物的：只有它过关的形态，才允许在 `selection.py` 里机械判句子类型；
(a)(b) 只是了解现状。

**已知要改的两处**：

1. 首轮 `kind_rules.py` 的规则把 `hence`、`we prove/show` 一律当 `argument`，但模型标注里
   这类句子常被标成 `assertion`（混淆矩阵里 `assertion->argument` 9 条）。数学上
   "因此 X 成立"既可以是论证的一步，也可以是断言本身——**这类形态按现在的定义不是确定无疑的**，
   应当从机械判的候选里去掉；
2. 段落级"取最高优先级"会把一段压成一句，丢掉了"段里混着定义和论证"这一情况本身；
   第 3 步改成输出**句子级**标签后，(a)(b) 都要按句对句比，不能再求和。

## 3. 11-23 留下的问题（先修）

### 3.1 `probe_depccg.py` 直接崩溃

夹具是 `test-danmark/danmark/sentences.jsonl`（`probe_depccg.py:46`、`:104`）。11-23 清理 danmark
产物时这个目录被删除，现在探针 `FileNotFoundError` 而不是跳过——**`gted` 的 `run_all` 因此过不了**
（之前的 29/29 是删除前跑的）。

修法二选一：重新生成夹具；或缺夹具时跳过并写明原因（与公开包探针的做法一致）。

### 3.2 `gted` 的切分副本与公开包分叉

`check_splitter_sync.py`：12 同、**5 不同**（`verify_output.py`、`conditionals.py`、`preserved.py`
等）。原因：上游 5 个提交只合进了 `fornlprep`，`gted/nlprep/scripts/` 停在合并之前；公开包新增的
`tex_execution.py`、`format_names.py` 也不在同步清单里。

后果：DepCCG 吃的切分产物，用 `gted` 自己的副本生成时与公开包不一致。本次核对用公开包切分、
`gted` 适配器解析，能跑通，但两边已不是同一份代码。

修法：把公开包的切分文件同步进 `gted`，并把两个新文件加进 `check_splitter_sync.py`。

### 3.3 文档里的命令写错

`parse_depccg.py` 文件头与 `DEPCCG-PLAN.md` 写 `parse_depccg.py run --run OUT` 和
`parse_depccg.py experiment --run OUT`；实际参数是 `--run OUT`（`:570`），实验模式是
`--experiment` 开关，没有子命令。

---

## 3.5 修复记录（2026-11-25）

§4 的第 1–5 步已做，第 6、7 步仍需人或人工看树：

| 步 | 内容 | 结果 |
|--:|:--|:--|
| 1 | `probe_depccg` 缺夹具时跳过（写明原因） | 探针恢复；角色层 7 条检查不再依赖模型 |
| 2 | 切分副本同步：5 个差异文件 + 新增 `tex_execution.py`、`format_names.py` 进同步清单 | `check_splitter_sync.py`：**19 同、0 不同、0 缺** |
| 3 | 文档命令改为 `--run OUT`、`--run OUT --experiment` | `parse_depccg.py` 头与 `DEPCCG-PLAN.md` 已改 |
| 4 | **B 方案接线**：`load_roles()` + `semantic_types()`；`sem: {token: "clause"}` 写进 `parses.jsonl`，无答案写 `role_unsure`；粘连占位符（`MATH2-local`）不加 `sem`；角色来源写进 `parses.meta.json` 的 `roles_source` | danmark 前 40 句：**9 条带 `sem`**，0 条 `role_unsure`，`roles_source=formulas.json`（无答案时的机械角色） |
| 5 | `run_corpus.parse_column()`：解析率、叶子一致率、根范畴分布，进 `summary.json` 的 `parse` 列并打印汇总 | 同一份 danmark：40/1427 句、叶子 **40/40**、根 `S[dcl] 37 / NP 3` |

**仍然是未决项**：§2.4 约束类公式怎么处理（设计选择）；§2.3 主谓宾规则（要先人工看 50 棵树）。

## 4. 建议顺序

| 步 | 做什么 | 量级 | 依赖 |
|--:|:--|:--|:--|
| 1 | §3.1 恢复 `probe_depccg`（缺夹具跳过，或重建夹具） | 小 | — |
| 2 | §3.2 同步切分副本，补同步清单 | 小 | — |
| 3 | §3.3 改文档里的命令 | 很小 | — |
| 4 | §2.1 B 方案：角色写进 `parses.jsonl` + 探针 | 中 | 1、2 |
| 5 | §2.2 `run_corpus` 加三列 | 中 | 4 |
| 6 | §2.4 约束类公式的处理 | — | **需要人决定** |
| 7 | §2.3 主谓宾规则：先人工看 50 棵树再改 | 中 | 4 |

DepCCG 的全部工作都在 `gted` 里，**不进公开仓库**：模型 212 MB 不能入库，公开化只能写成
"自己安装、自己下载权重"的可选步骤，另议。

---

## 5. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| `DEPCCG.md` | 安装、实测、A 方案为何不行（§7.1）、适配器规格（§6） |
| `DEPCCG-PLAN.md` | B 方案设计（§3）、顺序（§5）；§4 的 `--force-propositions` 描述已过时（现已报错退出） |
| `DEPCCG-ISSUES.md` | §1 接线一节**已过时**，以本文 §1 为准；§2 可复现性的修法已落地并通过（本文 §1） |
