# 缺陷记录

两条来源：**管线核心**（`normalize.py`、`latex2nl.py`）与**十二个脚本**。每条都带可复现的
触发输入——这是这份文件存在的唯一理由：`--self-test` 全绿、不动点全绿、保真检查全绿的时候，
下面这些缺陷**依然全部存在**。

阅读方式：2026-11-17，五组并行逐行读（核心 2 组 5,812 行，脚本 3 组 3,198 行），
每条结论都由我在本地复现一遍才收录。

---

# 一、已修

## 1.1 管线核心（`c479f7f`）

| # | 缺陷 | 触发 | 修法 |
|--:|:--|:--|:--|
| 1 | 定义吞掉下一个命令 | `\newcommand{\R}{x}` + `\section{Intro} Text.` → 只剩 `Text.` | 按声明种类收参数 |
| 2 | `BARE_ONE` 收三组 | `{\color{red}{Main Theorem}}` → `{ }` | 一组 |
| 3 | 裸 bibliography 留 `\end` | `\thebibliography{9}…\end{thebibliography} Tail.` | 切除点用 `end.end()` |
| 4 | `\newif\if@x` 留 `@x` | `\newif\if@submit` → `@submit` | 名字类声明 |
| 5 | 间距命令吃后面的组 | `$a \!{+} b$` → `$a b$` | `NO_ARG_DROP`，`limit=0` |
| 6 | `\ifnum` 只删一半 | `\ifnum\mathgroup=\symbold A\else B\fi` → `A\else B\fi` | 整条丢弃 + 跳测试表达式 |
| 7 | 未闭合 DROP 环境删后文 | `Before.\begin{figure}…` → 只剩 `Before.` | 只删标记 |
| 8 | 列表前引导句被丢 | 定理内 `Before list.\begin{enumerate}` | 引导句回到 items 之前 |
| 9 | `\href` 丢链接文字 | `\href{url}{Theorem 3}` | 保留第二参数 |

## 1.2 十二个脚本（A–C 批）

| # | 脚本 | 缺陷 | 触发 | 修法 |
|--:|:--|:--|:--|:--|
| 10 | `ask_roles.py` | `--compare` 用 `fid` 当键，跨篇同名互相覆盖 | 145 条人答里 7 个 fid 跨篇重复，`MATH622`/`MATH804` 答案还**相反**；0708.2512 按人答作答只得 **0/2** | 键改为 `(paper, fid)` |
| 11 | `ask_roles.py` | 未答条目算作“不一致” | `bad` 里混进 `answer is None` | 只比已答的 |
| 12 | `ask_roles.py` | 回复里一个非对象元素就整轮中断 | `{"answers": ["constraint"]}` → `AttributeError`，之前已答的全丢 | `isinstance(ans, dict)` |
| 13 | `ask_roles.py` `pending_names.py` | 原地覆盖答案文件 | Ctrl-C / ENOSPC → 整批已答丢失 | 写 `.tmp` + `os.replace` |
| 14 | `measure.py` `fixpoint.py` `verify_text.py` | `Normalizer()` 没传 `paper=pid` | 55 篇的 296 条按篇答案被忽略（1706.00750 的 `\lfloorj` 残留 9 次） | 传 `paper=pid` |
| 15 | `fixpoint.py` `measure.py` | 第二遍用全新实例，**永远等于第一遍** | `normalize()` 内部已收敛到不动点，`normalize(a)` 必然返回 `a` | 改为 `Normalizer(n.names)._run(a)`，并读 `not_converged` |
| 16 | `measure.py` | `not_converged` 被统计过滤器丢掉 | 过滤器只留 `def_/declared_env/diagram/xymatrix` | 白名单加 `not_converged`、`extra_round` |
| 17 | `pending_names.py` | 答案库损坏被当成空、**整份覆盖**，exit 0 | 截断 `data/name_answers.json` 后 `--merge` | 坏了就拒绝（rc 2），缺文件才当首次；写入改 `tmp`+`os.replace` |
| 18 | `pending_names.py` | 抛异常的论文变成假名字 `__error__` | 任一 `normalize()` 抛错 | `collect()` 把它计入失败并打印，绝不进名字表 |
| 19 | `tex_oracle.py` | 缓存损坏被当成空表重写，exit 0 | 截断 `data/tex_names.json` 后 `--build` | 先解析，坏了拒绝（rc 2）；写入改 `tmp`+`os.replace` |
| 19b | `tex_oracle.py` | `--build` 不带 `--names` 抛 `TypeError` | `tex_oracle.py --build` | 打印用法并 rc 2 |

**验证**：`ask_roles --compare` 两篇同 fid 的构造用例由 0/2 变成 **2/2**；
`fixpoint.py` 仍报 0/12，但这次是“一次 `_run` 不变”而不变；
`measure.py` / `verify_text.py` 跑 11 篇无异常。

### 1.4 S7 的第一个"丢字"报告是误报（已修检查，不是修管线）

站点检查扩到全部 `BARE_DROP` 后报出 `1710.07183` 的 `(ii) Choose primes` 缺失。
查下去发现整段在 `\begin{comment}` 里——normalize 丢弃它是**对的**，是检查没跳过
"故意丢弃的块"。`verify_text` 现在先把 `DROP_ENVS` 的块涂白再找站点：19 个站点、
0 丢失。结论：**先查"这处该不该保留"，再报丢失**。

### 1.6 S1–S9 关掉的条目

| # | 修法 | 提交 |
|--:|:--|:--|
| 25 | 孤儿公式：S6 给每条被丢句子里的记录标 orphan + prev_sentence，verify_formulas 拆成已标记/未标记（618 条全部已标记） | `94d337f` |
| 29 | `$$` 误配：`$a$$b$` 改成按 TeX 读法走状态机，空 display 846 → 617 | `e079073` |
| 30 | `\text{so}` 不再自动成为算子：三种依据之外一律进 slot 队列 | `0b7fd3c` |
| 31 | `\big(` 按后面的定界符判方向，深度回得到 0 | `d110a4a` |
| 32 | 括号算深度：`f(x,y,z)` 与 `f\left(x,y,z\right)` 同判 | `f33ca56` |
| 37 | 按篇答案覆盖全局：先校验再从四个容器里移走旧记录 | `4ee4b24` |
| 67 | 没有 TeX 引擎时 `--build` 金丝雀失败即退出，且不写文件 | `405d4a0` |
| 79 | `survey_formats` 不展开宏，口径写进 `growth.md`；只展开 `\begin{X}` 别名 | `de6b11e` |
| 97 | `verify_text` 扩到全部 `BARE_DROP`，整串比对，跳过故意丢弃的块 | `c601f14` |

### 1.5 `$$` 的配对（`$a$$b$` 之前被当成 display）

两个行内公式紧挨着写成 `$a$$b$` 时，`$$` 被当成分隔符，display 从这里开、到下一个 `$$`
才关——那之后整篇的 `$$` 全部错位：公式跑到 display 外面成了正文，正文被包进 display
成了公式。43 篇以上受影响。

改成按 TeX 的读法走：先看行内公式是否打开，行内已开时遇到的 `$` 只负责关闭它，不会和
后面的 `$` 配对成 `$$`。

全语料量到的效果（159 篇有空 display 的论文）：**846 → 617**，32 篇改善，最极端的
1512.02547 从 69 降到 1、2412.11094 从 45 降到 0。

## 1.3 机械批（三段，51 条）：不影响语义

| # | 修法 |
|--:|:--|
| 71 | tok 文件缺失时打「未检查」，不再打「是」 |
| 72 | 清单第 2、3 项改为真实比对（整词数 / `'s` 拆分） |
| 73 | 空或坏 jsonl 打印用法错误，不再抛 traceback |
| 74 | 无句子引用的公式显示「（无）」 |
| 75 | 缺 formulas/roles 时打印提示 |
| 76 | `:` 结尾句计数用括号纠正优先级 |
| 77 | 输出改为 jsonl 同级 + 原子写 |
| 78 | 「两句」改为按实数统计 |
| 80 | `\begin`/`\end` 不计入命令（cmd_occ 99,846 → 93,658） |
| 81 | 空源文件跳过并计数，不再算作干净论文 |
| 84 | `\[` 不再误配 `\\[2mm]` 的第二个反斜杠 |
| 87 | `splice` 补换行，END 不再粘在表格行尾 |
| 88 | 标记缺失/重复时给提示，不再 IndexError |
| 89 | 表数从文档里数，不再写死 |
| 91 | 统计时对 fid 做 strip，与写入一致 |
| 93 | manifest 表头跳过（`next(fh)`） |
| 94 | 空源与读不出时跳过并打印 |
| 95 | 曲线下标用真实论文序号；`--run` 不存在时直接报错 |
| 96 | `cum_cmd` 补画进左图 |
| 98 | 空源论文记为错误，不再算「干净且已修」 |
| 42 | 失败的批次重试一次；全部失败时 exit 1；打印 failed_batches |
| 43 | `--calibrate` 默认不再只取 1 个名字（总上限 200、每类 40） |
| 44 | `--step < 1` 直接报错，不再抛 slice ValueError |
| 47 | 导出改 `tmp`+`os.replace` |
| 49 | 同时给两个动作 flag 时报错 |
| 50 | API key 不再打印前后 6/4 位，只报长度 |
| 51 | `EMPTY_TABLE` 用 try/finally 复位 |
| 53 | `formulas.json`/`sentences.jsonl` 比本轮开始时间旧时标 `stale` |
| 54 | `not_converged` 计入 `unconverged` 并在摘要里列出 |
| 55 | `summary.json` 改 `tmp`+`os.replace` |
| 56 | `--only` 加 `choices`，拼错给出合法值 |
| 57 | `--papers` 空值报错；不在 manifest 的 id 打印；全不匹配 rc 2 |
| 58 | `--step < 1` 报错（此前静默跑全部 5,614 篇） |
| 59 | 缺 `normalized.tex` 时打印“喂原始 .tex” |
| 60 | 只有成功且收敛的论文才 `--cleanup` 删除产物 |
| 61 | 子进程输出 `errors="replace"`，非 ASCII 不再顶掉退出码 |
| 62 | 异常路径补 `log`，FAIL 行不再为空 |
| 63 | `newtheorem` 与 `newenvironment` 分开计数 |
| 64 | 默认 `--out` 改到系统临时目录 |
| 68 | 日志 79 列换行不再在命令名里插空格 |
| 69 | `os.walk` 的目录与文件排序，结果可复现 |
| 83 | lexicon 缺失时打印警告 |
| 86 | 多规则行拆成一行一条，删掉任一条 `--check` 都会红 |
| 90 | `outside()` 的 known 加入 `TITLE_CMDS` |
| 92 | 同一 fid 的重复回答只取第一条并提示 |
| 45 | 读不出/空源的论文记为失败并计数，不再静默消失 |
| 48 | `do_answer` 与 `do_merge` 用同一条 `allow/font` 规则 |
| 52 | `_in_math` 认 `$$`、`\[`、`\(`，不再只数 `$` |
| 65 | 带参宏（`macro:#1#2->`、`\protected\long macro:`）不再归 `other/ignore` |
| 82 | manifest 短行、0/2+ 个 .tex 的目录都打印跳过原因 |
| 85 | 计数前先抹掉定义体，`\newcommand` 里的 `\begin` 不再算环境 |

---

## 1.7 管线核心（2026-11-20）

按 §2 的触发输入逐条复现后修掉 9 条；`tests/probe_audit.py` 把它们变成探针。

| # | 触发 | 修法 |
|--:|:--|:--|
| 20 | 未闭合 unit 环境让前文重复 | `cursor` 没跟着 `pos` 前进，尾部又整段输出；未闭合时只输出标记之后的内容并结束 |
| 21 | 未闭合 `$$` 放弃整段扫描 | 把剩余部分当作 display |
| 22 | 未闭合 display 环境变正文 | 同上，`\begin{display}` 到结尾算 display |
| 23 | `\def` 不在 `META_CMDS` | 已修（复现为绿） |
| 24 | 相邻占位符粘连成 `REF1REF2` | 占位符之间补空格 |
| 26 | 单词首字母吞句界（`A. This`） | 只有**两个以上**连写的首字母才保留句点 |
| 28 | 嵌套图输出控制字符 | 已修（复现为绿） |
| 33 | `\ldots` 恒不判序列 | 到判角色时 `\ldots` 已变成 `…`；改判字符本身 |
| 36 | `\tag` 先被丢，标签丢失 | `\tag{X}` 改成 `\taglabel{X}`，由 latex2nl 收进 `label` |

**同日再修**（`d8f2b71` 之后追加）：

| # | 触发 | 修法 |
|--:|:--|:--|
| 27 | 未闭合 `tikzpicture` 的绘图正文漏进句子 | 未闭合的 diagram 环境丢到**段落末尾**，后文（空行之后）保留 |
| 34 | `\ifcase0 A\or B\or C\fi` 三支全留 | 读整数测试值，按 `\or` 切支，只留第 N 支；`\or` 加入条件 token |
| 35 | `\ifodd\count0 A\else B\fi` 留 `\count0` | `\ifodd` 跳过单个操作数（`NUM_TOKEN_RE`） |
| — | `\let\a=a` 留裸 `a` | `\let\name=<字符>` 整条丢弃 |
| — | `TRAILING_PUNCT_RE` 只认 `[.,;]` | 扩到 `[:!?]`；display 以 `:` 结尾时标点归位 |
| — | `\paragraph{Run-in.}` 被当标题 | 以句点结尾的 run-in 标题作为**正文开头**，不进 `section` |
| — | `too_long_for_spring` 把标点算词 | 只数含字母/数字的 token |

`tests/probe_audit.py` 从 9 条扩到 **17 条**，全绿；`run_all` 28/28。

**仍未修**：无（§2 表里的 17 条已全部复现为绿）；剩下的是 §3 的 46（平台相关，本机不可复现）
与 D9/D10 的全语料测量。


## 1.8 剩下的缺陷怎么修（2026-11-20，HEAD `f360436` 上复现）

用 §1.7 与"小项"里的触发输入在 `f360436` 上逐条重跑：A 组 10 条里 **9 条复现**、**#10 已修**
（但查出一个残留，见 A10）；另有 **2 条不该直接当缺陷修**（A3、A4），要先定依据。
每条都走：探针跑红 → 改 → 21 篇（`sorted(ids)[::280][:20]` + danmark）前后对比 → 单独提交。

### A. 核心管线

| # | 缺陷（触发 → 现在的输出） | 判断 | 修法 | 位置 |
|:--|:--|:--|:--|:--|
| A7 | 裸 `\thebibliography{9} … \endthebibliography \section{Appendix} More text.` → 只剩 `Text.` | **最严重**：附录整段丢失 | 现在只认 `\end{thebibliography}`，找不到就删到文末（`cut = len(body)`）。终点改为依次认 `\endthebibliography`、`\end{thebibliography}`、下一个 `\section`/`\appendix`/`\end{document}`；**任何情况都不删到文末**；删掉的字数记进账本（`drop:bibliography`） | `normalize.py:1057-1065` |
| A1 | 未闭合 `\begin{tikzpicture}[x=1] \draw (0,0) -- (1,1); After.` → 句子 `[x=1] (0,0) - (1,1); After.` | 源文件错误（TeX 自己也报错） | 找不到 `\end{tikzpicture}` 时删到下一个空行或 `\end{figure}`，记 `human:source_error`；绘图代码不进句子 | normalize 的绘图环境处理 |
| A2 | `Start \ifcase0 A\or B\or C\fi end.` → `Start 0 A B C end.` | 确认 | 测试值是**字面数字**：确定情形，选第 n 个分支（以顶层 `\or` 分隔，0 起），越界取 `\else`，都没有就为空；测试值是计数器：代码判不了，**先全语料计数**，再决定记账还是进待答题。同时修 #35 `\ifodd` 的死代码 | 与 `_ifthenelse`（`normalize.py:1171`）放一起 |
| A10 | 1901.04848 的 `\Set` 留 `\{` | **已修**：现在 0 句带 `\{` | **残留**：normalized 里仍有 **88 个** display 内部带 `$`（`\begin{display}$\mathcal A$_{\omega,\beta}…`）——`\ensuremath` 的修复没把 `equation*`/`align` 等 display 环境算作数学模式。`expanded` 后来去掉了 `$`，内容看似正确，所以 C6 查不到。修法：判数学模式时把 display 类环境算进去；**C6 改查 normalized 的 display 内容**，不查 `expanded` | `_ensuremath_to_math`；`verify_output.py` C6 |
| A6 | `\begin{align} a=b \intertext{and} c=d \end{align}` → 公式体 `a=b \intertext{and} c=d` | 确认（C6 也因此报） | 遇 `\intertext{…}`/`\shortintertext{…}` 把 display 拆两段，中间的文字回正文：`a=b \end{display} and \begin{display} c=d` | normalize 里 align 类 → display 那一步 |
| A8 | `\begin{equation} a=b \label{a} \\ c=d \label{b} \end{equation}` → `label: b`，`a` 丢失 | 确认 | `_hoist` 用 `re.search` 只取一个；改成全部取出，公式记录加 `labels` 列表，`\ref` 指向任一个都能解析。会同时减少 C13（引用目标找不到） | `normalize.py:1853-1862`；latex2nl 的 `label` 字段 |
| A9 | `\[ x=1: \]` → 公式体 `x=1:`，`trailing_punct` 为空 | 确认 | `TRAILING_PUNCT_RE` 加 `:`。断句不受影响：`_display_end` 只在 `.!?` 时断句 | `latex2nl.py:1672` |
| A5 | `\let\a=a The text.` → `a The text.` | 确认 | `\let` 的正则要求右边是控制序列；改成也接受单个字符，整条赋值删掉，并记下"`\a` = 字符 a"。与 C18（M8）第三类同一件事，一起做 | `normalize.py:1140` |
| A3 | `\paragraph{Run-in.}` → `section: Main > Run-in.` | **不是缺陷**：LaTeX 的 `\paragraph` 就是第 4 级分节，只是排成行内标题，层级是对的 | 最多去掉标题末尾的句号；要不要让它和后面正文合成一句是设计问题，**待拍板** | — |
| A4 | 88 个词 + 10 个标点 → 98 个词元，触发 `too_long_for_spring` | **先查依据** | 这个标记是为了避开 SPRING 丢弃超长句。若 SPRING 按自己的词元计数（含标点），现在的算法偏保守，反而是对的。**先查 SPRING 的计数单位**，再决定改不改 | `latex2nl.py:2967` |

### B. 检查层

| # | 项 | 做法 |
|:--|:--|:--|
| B11 | C6（公式里有 `$`）21 篇合计 11：2206.12386 6、1607.08880 3、1512.07573 1 | A 组修完后重跑；C6 按 A10 改查 normalized 之后数字会变，再逐条分类 |
| B12 | C16（display 读起来像散文，软检查）1 条 | 人工看一眼 |
| B13 | 硬检查 > 0 的 14 篇（1901.04848 129、2206.12386 67、1512.07573 24、1607.08880 14、1808.01468 10，其余 1–9；以 C9/C1/C7/C2 为主） | A 组修完后在 21 篇上重跑，**按检查类别分诊**：每类抽 5 条，判断是检查误报（改检查）还是真缺陷（改管线）。1901.04848 的 129 条预计大部分来自 A10 残留，先修残留再看 |
| B14 | `pending_names` 的 `CORPUS` 只在 fork 下可见（§三 #46） | 把 `CORPUS` 改成显式参数传进子进程，不依赖全局；加一个 `spawn` 启动方式的探针。Linux 上目前不出问题，优先级低 |

### C. 待决策 / 待测

| # | 项 | 做法 |
|:--|:--|:--|
| C15 | D9 全语料空 display 分类 | 放在 A 组修完之后；方案见 `DECISIONS.md` D10 节末（a/b/c 机械分类） |
| C16 | D10 第 3 步：全语料跑一次 | 与 C15 同一次运行（16 进程约 5 分钟，不调用模型），同时得出空 display 分类与公式里带 `$` 的计数 |
| C17 | DepCCG 相关项 | 与切分分开，见 `DEPCCG-ISSUES.md`，不在本批 |
| C18 | GAPS M8 宏表三类 | `\let\x=a` 并入 A5；`\def\7#1`（控制符号宏）与 `\def\X(#1,#2)`（分隔参数宏）要改宏展开器，**先全语料计数**再决定做不做 |

### 顺序

| 批次 | 内容 | 理由 |
|--:|:--|:--|
| 1 | A7、A1、A2（字面数字）、A10 残留 | 都会**丢内容或塞进垃圾内容** |
| 2 | A6、A8、A9、A5 | 结构不对，但内容还在 |
| 3 | 21 篇重跑，分诊 B11、B13 | 前两批会改变这些数字 |
| 4 | 全语料跑一次，关闭 C15、C16 | 依赖前三批 |
| 5 | A3、A4 先定依据；C18 先计数；B14 | 不是写代码就能定的 |

本节只是方案，**代码没有改**。

# 二、未修：管线核心



| # | 文件 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 20 | latex2nl | 未闭合 unit 环境让前面正文**重复一遍** | `First. Second.\n\begin{lemma}\nUnclosed…` → 4 句，后两句是副本 |
| 21 | latex2nl | 未闭合 `$$` 放弃整段扫描 | `We have $$x=1 and $y$ here.` → 0 条公式 |
| 22 | latex2nl | 未闭合 display 环境变正文 | `\begin{equation}\mathfrak{F}=1` → 句子含 `\mathfrak` |
| 23 | latex2nl | `\newcommand*`/`\def`/`\let`/`\newenvironment` 不在 `META_CMDS` | `\def\foo{bar}` → 正文 `\def bar{bar}` |
| 24 | latex2nl | 相邻占位符粘连 | `\ref{a}\ref{b}` → `REF1REF2`，两条记录失联 |
| 26 | latex2nl | initials 规则吞句界 | `We denote the set by A. This set is open.` → 一句 |
| 27 | normalize | 未闭合图吞到**最后一个** `\end` | 缺 `\end` 的 `tikzpicture` + 后文 |
| 28 | normalize | 嵌套图输出控制字符 | `\begin{tikzpicture}\xymatrix{…}` → `\x02DIAG0\x02` |
| 33 | latex2nl | `count_top_level(body,"\\ldots")` 恒 0 | `$a_1 \ldots a_n$` 被判 `term` |
| 34 | latex2nl | `\ifcase` 无 `\or` 分隔 | 三个分支全留，粘着字面 `\or` |
| 35 | latex2nl | `\ifodd` 测试不跳（`if False` 死代码） | `\ifodd\count0 A\else B\fi` → `\count0 A` |
| 36 | latex2nl | `\tag` 先被丢，`_hoist` 拿不到 | `\begin{equation}\tag{3}x=1\end{equation}` |

小项：`TRAILING_PUNCT_RE` 只认 `[.,;]`；`dcases` 未按分段函数处理；`$…$` 留在 display 里原样进
`expanded`；`_clean_heading` 不清数学；`\paragraph{Run-in.}` 被当标题；`proof of lemma#1` 用 uid；
`too_long_for_spring` 把标点算词；`\let\a=a` 留 `a`；`\\%` 当转义百分号；`formulas.json` 不按文档顺序；
`\item[{...}]` 渲染成 `[MATH413]`。

---

# 三、未修：十二个脚本

> `lexicon.py`、`verify_formulas.py`、`roles.py` 与语料脚本的审查不在本文（本文只覆盖
> `normalize`/`latex2nl` 与 12 个管线脚本），在 **`REVIEW.md`**（42 条，已逐条复核）。
> 截至 2026-11-20 那里仍开着三条：`roles.py:55` 的 `_find` 左边界过严（未按决定改）、
> `minif2f` 多数投票 3 题配错（`GTED/`，不在本仓库）、`fill_failures.py:39` 仍把失败原因写死成
> "e-print 404"（部分修：跳过与原子写已做）。


## pending_names.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 46 | M | `CORPUS` 只在 fork 下可见；spawn（macOS/Windows）下全部变 `__error__` | `multiprocessing` 默认 spawn 的平台 |

## run_corpus.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|

## tex_oracle.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|

## review_tokens.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|

## survey_formats.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|

## rules_table.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|

## ask_roles.py（A–C 之外）

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|

## env_growth.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|

## 其余小的

| # | 脚本 | 缺陷 |
|--:|:--|:--|

---

# 四、怎么继续

1. ~~先修 41 / 40~~ —— 已修（第 17、18 条），并由探针在红→绿两态各验证一次；
2. 再修 20–29（内容重复/丢失/控制字符）；
3. `survey_formats` 的 79 决定它那份 13 篇统计是否可信，修完要重跑 `growth.tsv`；
4. 每修一条：先写触发输入的探针 → 改 → 20 篇 before/after → 自测 → 单独提交。
