# 合并计划：nlprep（我们）× fornlprep（切分包）

> **执行状态（2026-11-23，分支 `merge/nlprep-2026-11`）**
>
> | 项 | 状态 |
> |:--|:--|
> | §6 第 1、2、3、4、6、7、8 步 | 已完成，各自带探针 |
> | §6 第 5 步（F4，条件选错分支） | **未做**，需要作者提供 `修复记录_2026-11-23/补充核查/` 的复现输入 |
> | §5 下游适配 | 已完成（`gted` `4e62c58`）：角色跳过 `opaque`、`content` 引用、纯公式句、退出码 3 |
> | F1 词缀占位符 | 已修 |
> | F2 裸花括号（安全网） | 已恢复；**根因未动**（`\rm{…}` 这类带括号的旧字体命令仍靠安全网兜着） |
> | F3 保留内容的名字清理 | 已修 |
> | F5 `\th`、F6 空显示名环境 | 已修 |
> | F7 文档与代码不一致 | 已修 |
> | P1 绝对路径、P2 夹具、P6 一键测试、P8 入口、P10 CI | 已做 |
> | P3 许可证 | **待作者决定**（2026-11-23：先不加，提交时再处理） |
> | P4 README 其余项、P5 重新生成示例、P9 `OPEN.md` | 已做 |
> | P7 Python 版本 | 已做（README 写 ≥ 3.9，CI 跑 3.11） |
> | 新增：图片与重音漏进句子（1811.02461 的 8 处 C2） | 已修（`a78f7ef`） |
> | 新增：测试里的 `.tmp/` 临时脚本 | 已忽略（`cd05045`） |
>
> 闸门现状：`tests/run_all.py` **8/8**；三个自测通过；21 篇 + danmark 的硬错误 **1**
> （1901.04848 源文件本身的 C7）；分支比 `origin/main` 多 9 次提交，尚未推送。
> 仍然待办：F4、F2 的根因、许可证、`lexicon` 之外的其它下游对新字段的覆盖。



2026-11-23。本文只是计划，**文中的操作都还没有执行**；`fornlprep/` 目前没有任何改动
（`git status` 干净，HEAD 为 `edf382a`）。下文所有实测都在 `/tmp` 的副本里完成。

---

## 0. 结论

| 问题 | 决定 |
|:--|:--|
| 以谁为基线 | **以 fornlprep 为切分层基线**。它的内容保留、条件处理和检查都更强；按同一把尺子量，它的硬错误只有我们的一半左右（§2） |
| 我们的什么要带进去 | 一处被它删掉的安全网（裸花括号）、两处缺陷修复，以及文档里仍然成立的结论 |
| 下游脚本要不要进推送仓库 | **不进**。推送仓库保持"只做切分"；`lexicon`、`roles`、问答、DepCCG 留在 `gted/nlprep`，按 §5 改成能读新格式 |
| 先修什么 | 7 项（§3）：3 项是 fornlprep 引入的回归或遗留，2 项两边共有，2 项是推送前的整理 |

**分叉点**：fornlprep 是从我们的 `d0d3a12`（11-21 00:32）分出来的。从那以后，我们这边的
`scripts/`、`data/`、`tests/` **一行都没有改**，只多了 `OPEN.md` 和 `SELECTION-SURVEY.md`
两份文档。所以两边代码上的差异全部来自 fornlprep 的两次提交（`9922e74`、`edf382a`），合并方向是
单向的：基线取 fornlprep，再把下面列出的少量东西补进去。

---

## 1. 两边各有什么

### 1.1 文件

| | fornlprep | nlprep（我们） |
|:--|:--|:--|
| 脚本 | 8 个：`normalize`、`latex2nl`、`verify_output`、`issues`、`split_audit`、`sentences_md`，**新增** `conditionals.py`（175 行）、`preserved.py`（38 行） | 29 个：上面 6 个（不含两个新增），加上下游、问答、编排、度量 21 个 |
| 测试 | 8 个：5 个探针加 `probe_review`，**新增** `test_preservation.py`（26 例）、`test_split_contract.py`（15 例） | 29 个套件，由 `run_all.py` 串起来 |
| 数据 | 9 个；与我们相同，只有 `issue_kinds.json` 多出 5 个类别、C7 改为硬闸门 | 12 个（多出 `judgements*.json`、`paper_watch.json`） |
| 文档 | 8 份，新增 `REPAIR-2026-11-23.md` | 24 份 |
| 仓库 | 独立仓库，远程是 `yuejingrui/Latex-Natural-Language-Preprocessor` | `gted` 仓库，远程是 `IDontKnowWhatNameToChoosewww/nlprep` |

### 1.2 fornlprep 的长处（要保留）

| # | 长处 | 实现 |
|--:|:--|:--|
| A1 | **不丢内容**：脚注、`\footnotetext`、`\marginpar`、浮动体、判不了的条件都整块保留 | `preserved.py` 把内容打包成 `\nlprepcontent{十六进制 JSON}`，写在 `normalized.tex` 里跨进程传递；产物是 `content_blocks.json`，引用记为 `ref_kind=content` |
| A2 | **纯公式句保留** | 句子新增 `content_kind`（`prose`、`formula_only`、`reference_only`），不再按"不足两个字母"丢弃，所以不会再有失联的公式 |
| A3 | **条件有界求值** | `conditionals.py`：字面的 `ifnum`/`ifodd`/`ifcase`/`ifdim`、`\newif` 开关按执行顺序读，`ifthenelse` 的 equal/isempty；判不了就整块保留，**不再取第一支** |
| A4 | **认不出的公式整条保留** | `role=opaque`，诊断写进 `formula_diagnostics.json`，不阻塞切分 |
| A5 | **检查更严** | C7 改为硬闸门，按嵌套深度检查并排除转义括号，行内和 display 都查；C13 排除 cite 和 content；新增 `check:linkage`（编号唯一、占位符双向对应、公式可达、内容块父子关系）、`check:tokens`、`check:artifact`、`check:pending` |
| A6 | **出错就报**：账本文件损坏或类别未登记时直接报错；计数不再截断 | `issues.merge_file` 抛错；`verify_output` 去掉了 `hits[:400]` |
| A7 | **退出码分四档** | 0 干净 / 1 硬错误 / 2 产物损坏 / 3 有待处理 |
| A8 | **自测全过** | normalize 79 项、latex2nl、verify_output 自测都通过（我们这边 normalize 有 4 项失败、latex2nl 有 1 项失败） |

### 1.3 我们的长处（要带过去或保留）

| # | 长处 | 去向 |
|--:|:--|:--|
| B1 | **裸花括号安全网**：句子里残留不成对的 `{`、`}` 时剥掉并计数（`latex2nl.py:3186–3191`） | fornlprep 改写句子过滤时**连这段一起删了**，见缺陷 F2 |
| B2 | 完整的下游：`lexicon`、`roles`、问答、`run_paper.sh`、`tex_oracle`、DepCCG 适配器 | 留在 `gted/nlprep`，按 §5 适配新格式 |
| B3 | 文档里已经验证过的结论：`GAPS.md`、`SPLITTING.md`、`SELECTION-SURVEY.md` 中关于切分的部分，`OPEN.md` §1.8 的 C7 方案 | 关于切分的结论同步进推送仓库的 `OPEN.md`；调研和下游文档不进 |
| B4 | 速度：21 篇共 21 秒，fornlprep 要 32 秒 | 不作为取舍依据，记录在案 |

---

## 2. 实测基线（21 篇 = 20 篇抽样 + danmark，两边都在 `/tmp` 副本里跑）

### 2.1 用同一把尺子（fornlprep 的 `verify_output --strict`）量

| | fornlprep 的输出 | 我们的输出 |
|:--|--:|--:|
| 有硬错误的论文 | 8 / 21 | 14 / 21 |
| 硬错误总数 | **34** | **65** |
| 公式在句子流里找不到（`unreachable`） | 0 | 35（都是被丢掉的纯公式句里的公式：display 24 个，行内 11 个） |
| 句子文本里的占位符和它的公式列表对不上 | 30 | 29 |
| C7（括号不平衡） | 1 | 1 |
| C2/C3（句中出现控制字或裸括号） | **3** | 0 |

我们自己的检查器在 21 篇上全部返回 0，那是因为它查不出上面这些问题。

### 2.2 fornlprep 自己的结果

| 退出码 | 篇数 |
|:--|--:|
| 0 | 1 |
| 1（硬错误） | 8 |
| 3（有待处理） | 12 |

探针 5 组加 `probe_review` 全绿（`probe_audit` 有 2 组因缺夹具跳过）；
`test_preservation` 26 例、`test_split_contract` 15 例全过。**这些测试都没覆盖下面 F1–F3 三个缺陷。**

---

## 3. 要修的缺陷

每一项都要写一个先红后绿的探针，并在 21 篇上做前后对比。

### F1　占位符后面粘着词缀，没登记进句子的公式列表（两边共有，约 30 处）

| 项 | 内容 |
|:--|:--|
| 现象 | `MATH971th`、`MATH738s`、`MATH2480push/pull`：文本里有占位符，`sentence["formulas"]` 里没有 |
| 根因 | `PLACEHOLDER_RE = re.compile(r"\b(MATH\d+\|REF\d+)\b")`（fornlprep `latex2nl.py:239`）。数字和字母之间没有词边界，`\b` 匹配失败，于是 `ids` 漏掉这个占位符 |
| 修法 | 改成 `(?<![A-Za-z0-9])(MATH\d+\|REF\d+)(?!\d)`，并逐个检查所有用到 `PLACEHOLDER_RE` 的地方（分词、空句判断、`ids`）。词缀本身按现有 `affix` 字段记录 |
| 探针 | `$n$th`、`$X$-Segal`、`$f$push` 三个最小输入：句子的 `formulas` 包含该公式，并且 `check:linkage` 为 0 |
| 验收 | 21 篇的 `text/formulas mismatch` 从 30 降到 0；句子数不变 |

### F2　裸花括号安全网被删（fornlprep 引入的回归）

| 项 | 内容 |
|:--|:--|
| 现象 | 2402.19174 的 s439 是 `{Let MATH1102 be a …`，s443 结尾是 `… -partition.}`，命中硬检查 C3 |
| 根因 | 源文件写的是 `\begin{definition} \rm{Let … }`（旧式字体命令后面跟花括号），归一化后留下一个跨越列表的大花括号组，两边的 `normalized.tex` 完全一样。我们的 `latex2nl` 在句子层把不成对的括号剥掉（B1），fornlprep 重写句子过滤时把这段删了 |
| 修法 | ① 先把 B1 原样恢复，放在 payload 判断之前，保留 `brace_unwrapped` 计数，并记一笔账；② 治本的办法是让 normalize 把 `\rm{…}`、`\bf{…}` 这类带括号的旧式字体命令按拆壳处理（`FONT-GROUPS.md` 的老问题） |
| 探针 | `\begin{definition}\rm{Let $x$ be a set. \begin{itemize}\item a\end{itemize} Then $x$ is fine.}\end{definition}`：没有任何句子含裸 `{`、`}` |
| 验收 | 21 篇的 C3 从 2 降到 0；其他论文句子逐条不变 |

### F3　保留下来的内容块跳过了名字清理（fornlprep 引入）

| 项 | 内容 |
|:--|:--|
| 现象 | 1906.11723 的句子 `Date: \today`，命中硬检查 C2 |
| 根因 | 源文件是 `\footnotetext{\emph{Date:} \today}`。`preserved.mask` 让内容块躲过了 `_tidy` 和名字表，latex2nl 解包后直接切分，块里的命令没有被归一化 |
| 修法 | 打包时同时保存两份：`raw` 存原文，保证不丢；`body` 存经过同一套名字和排版清理后的文本，只拿 `body` 去切分。不要在 latex2nl 里另写一套清理 |
| 探针 | 脚注里含 `\today`、`\emph{}`、一个论文自定义宏：切出的句子没有控制字，宏已展开，`raw` 与原文逐字一致 |
| 验收 | 21 篇的 C2 从 1 降到 0；`content_blocks.json` 的 `raw` 不变 |

### F4　条件求值会选错分支，而且严格模式仍返回 0（fornlprep 自己记录的遗留）

| 项 | 内容 |
|:--|:--|
| 现象 | 三种情况（见 `REPAIR-2026-11-23.md` 第 5 行）：后定义的宏被提前判为已定义；分支里的 `\global` 赋值没有越过外层组；宏调用里改变的开关没被跟踪 |
| 修法 | **保守处理**：碰到这三种情况，一律当作"判不了"，整块保留并进入待处理，不去求值。这样宁可严格模式返回 3，也不会静默选错分支 |
| 探针 | 每种情况一个最小输入：条件块保留，严格模式返回 3 |
| 待确认 | 文中说复现输入在"工作区 `修复记录_2026-11-23/补充核查/`"，我在本机没有找到这个目录，需要作者提供 |

### F5　`\th` 漏进句子（两边共有）

| 项 | 内容 |
|:--|:--|
| 现象 | 1811.02461：75 句以 `\th` 开头，173 句含 `\th`；**两边结果完全一样，而且两边的 C2 都没报** |
| 根因（推测，待核实） | `\th` 在 TeX 里本来是一个字符命令（þ），名字表把它当成已知命令放过了；论文重定义了它（定理编号），而这个重定义没有被读到 |
| 修法 | 先找到论文里 `\th` 的定义写法，再决定是补宏读取，还是让"论文自己重定义的名字"优先于 TeX 的含义 |
| 验收 | 1811.02461 句子里不再出现 `\th` |

### F6　环境显示名为空时认不出（两边共有）

| 项 | 内容 |
|:--|:--|
| 现象 | 1512.07573：`\newtheorem{taller}[lemma]{$\!\!$}`，492 句的 `env` 是 `taller`，没有被识别为定理类 |
| 修法 | `\newtheorem{X}[Y]{…}` 共用 Y 的计数器时，X 继承 Y 的类别；显示名为空时也按这条处理 |
| 验收 | 这 492 句的环境归入定理类；其他论文不变 |

### F7　文档与代码不一致（fornlprep）

| 位置 | 问题 |
|:--|:--|
| `README.md` §5.3 表格 | C7 仍写"软"，代码里是硬；C13 的说明没写已排除 cite 和 content；没列 `check:linkage`、`check:tokens`、`check:artifact`、`check:pending` |
| `README.md` 开头 | 链接 `../../切分规则调整_2026-11-23/规则调整与运行对比.md` 指向仓库外，推送后会失效 |
| `README.md` §7.11 | `cp /home/roger/gted/nlprep/scripts/…`：绝对路径，而且引用的脚本不在包里 |
| `README.md` §8、§11 | 测试数字和"当前数字"是分叉前的，需要用修完后的结果更新 |

---

## 4. 推送前的整理（在 fornlprep 里做）

### 4.1 必须处理

| # | 项 | 现状 | 处理 |
|--:|:--|:--|:--|
| P1 | 测试里的绝对路径 | `probe_audit.py:193/201/211` 引用 `/home/roger/gted/scripts/fill_failures.py`；`probe_part.py:72` 引用 `/home/roger/gted/test-danmark/danmark` | 改为相对仓库根的夹具；没有夹具就明确跳过（`probe_audit` 已经这样做），并在输出里写明跳过原因 |
| P2 | 夹具 | `probe_part` 依赖 danmark 的一次运行 | 把需要的那一小段运行结果放进 `tests/fixtures/`，或者改成测试时现跑一个最小样例 |
| P3 | 许可证 | 没有 `LICENSE` | 由作者决定许可证；不定就不要公开推送 |
| P4 | README | §3 的 F7 各项 | 按修完后的代码改写；`REPAIR-2026-11-23.md` 中仍有效的内容并入 README 和 `OPEN.md`，其余标成历史记录 |
| P5 | 示例运行 | `out/example/2005.01702/`（约 1 MB）是修复前的产物 | 用修完的代码重新生成；附上生成命令 |
| P6 | 一键测试 | 没有 `run_all` | 加一个 `tests/run_all.py`（或 `make test`），串起 6 个探针和 2 个 unittest，失败就返回非 0 |

### 4.2 建议处理

| # | 项 | 处理 |
|--:|:--|:--|
| P7 | Python 版本 | README 写明最低版本（代码用了 `from __future__ import annotations`、`dataclasses`）；只依赖标准库这一点要保持 |
| P8 | 入口 | 加一个小的 `run.sh`（或 `python -m`），封装 normalize、latex2nl、verify 三步，返回统一的退出码 |
| P9 | `OPEN.md` | 合并我们 `OPEN.md` 里仍然成立的切分项（§1.8 C7 已由 A5 实现，可以关掉），再加上 F4–F6 |
| P10 | CI | 加一个 GitHub Actions 工作流：只跑 P6 的测试，不跑语料 |

### 4.3 不进推送仓库

`newarticle/`、`articles/` 的论文源码（版权）；`data/judgements*.json`、`paper_watch.json`
（属于下游）；任何 `.env` 或 API key（`.gitignore` 已覆盖 `.env`）；`/tmp` 下的实验脚本。

---

## 5. 我们这边（gted/nlprep）要做的适配

切分层以 fornlprep 为准之后，`gted/nlprep` 的下游要能读新格式：

| 下游 | 要改的地方 |
|:--|:--|
| `lexicon.py`、`roles.py` | 认识 `role=opaque`：跳过并记账，不要当成 term |
| 所有读句子的脚本 | 读取 `content_kind`；`formula_only`、`reference_only` 的句子不送 DepCCG；`content_blocks.json` 里的脚注参与选句（见 `SELECTION-SURVEY.md`：2005.01702 主定理用到的 λ* 只在脚注里定义） |
| `run_paper.sh` | 把切分层的退出码 3 当作"有待处理"，与现有的问答待办合并统计 |
| `parse_depccg.py` | 叶子对齐时跳过 `content` 类的 REF |
| `verify_formulas.py` | 认识 `ref_kind=content` |
| 同步方式 | `gted/nlprep/scripts` 里切分层的 6 个脚本改为从 fornlprep 拷贝或作为子模块引入，**不再两边各改**；在 `gted` 里加一个检查，切分层文件与 fornlprep 不一致时报警 |

---

## 6. 执行顺序（建议的提交划分）

在 fornlprep 里开一个分支（例如 `merge/nlprep-2026-11`），每一步一次提交，每次提交前都跑一遍 §7 的闸门。

| # | 提交 | 内容 |
|--:|:--|:--|
| 1 | `test: make probes self-contained` | P1、P2、P6；确认修复前的基线是绿的 |
| 2 | `fix(latex2nl): register placeholders glued to affixes` | F1 及其探针 |
| 3 | `fix(latex2nl): restore the stray-brace guard` | F2 第①步及其探针 |
| 4 | `fix(normalize): clean preserved bodies with the same name pass` | F3 及其探针 |
| 5 | `fix(conditionals): treat unsafe cases as pending` | F4（拿到复现输入之后再做） |
| 6 | `fix: \th and empty-named theorem environments` | F5、F6（各自先核实根因） |
| 7 | `docs: README/OPEN in line with the code` | F7、P4、P9 |
| 8 | `chore: regenerate example, add LICENSE and CI` | P3、P5、P7、P8、P10 |

F2 第②步（`\rm{…}` 按拆壳处理）牵涉 `FONT-GROUPS.md` 的整套规则，单独开一个分支做。

---

## 7. 每次提交的闸门

| 闸门 | 标准 |
|:--|:--|
| 单元与探针 | `tests/run_all.py` 全绿；三个 `--self-test` 全过 |
| 21 篇对比 | 与上一次提交相比：硬错误不增加；句子、公式只在本次修复针对的地方变化，并把变化的条目列出来 |
| 修完 F1–F3 后的目标（21 篇） | `check:linkage` 0、C2 0、C3 0；C7 只剩源文件本身的 1 处（1901.04848）；严格模式不再有返回 1 的论文 |
| danmark | 句子数的变化只来自修复本身；`content_blocks` 的 `raw` 与原文逐字一致 |
| 仓库卫生 | `git grep -n '/home/roger'` 无结果；没有 `__pycache__`；没有超过 1 MB 的新文件 |

---

## 8. 推送清单

1. 分支上的提交都通过 §7 的闸门；
2. `git -C fornlprep status` 干净，`git log origin/main..HEAD` 只包含 §6 的提交；
3. README 的快速开始在一个全新的克隆里照着做能跑通（只用标准库）；
4. 许可证已确定；
5. 推送分支并开 PR，不直接推到 `main`；PR 描述附上 §7 的 21 篇对比表。

---

## 附：本文用到的实测命令与产物

| 内容 | 位置 |
|:--|:--|
| 两边副本 | `/tmp/fnp`（fornlprep，去掉了 `.git`）、`/tmp/onp`（我们的 `scripts` 和 `data`） |
| 21 篇的运行结果 | `/tmp/cmpA/<pid>/`（fornlprep）、`/tmp/cmpB/<pid>/`（我们）、`/tmp/cmpBx/<pid>/`（用 fornlprep 的检查器量我们的输出） |
| 论文列表 | `/tmp/cmp_list.tsv`（`manifest.tsv` 按 id 排序后每 280 篇取 1 篇，取 20 篇，再加 danmark） |

`/tmp` 下的内容重启后会丢失；需要留存的话，复制到 `gted/nlprep/out/merge-baseline/`。
