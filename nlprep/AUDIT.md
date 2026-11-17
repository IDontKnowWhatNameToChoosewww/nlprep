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

---

# 二、未修：管线核心

| # | 文件 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 20 | latex2nl | 未闭合 unit 环境让前面正文**重复一遍** | `First. Second.\n\begin{lemma}\nUnclosed…` → 4 句，后两句是副本 |
| 21 | latex2nl | 未闭合 `$$` 放弃整段扫描 | `We have $$x=1 and $y$ here.` → 0 条公式 |
| 22 | latex2nl | 未闭合 display 环境变正文 | `\begin{equation}\mathfrak{F}=1` → 句子含 `\mathfrak` |
| 23 | latex2nl | `\newcommand*`/`\def`/`\let`/`\newenvironment` 不在 `META_CMDS` | `\def\foo{bar}` → 正文 `\def bar{bar}` |
| 24 | latex2nl | 相邻占位符粘连 | `\ref{a}\ref{b}` → `REF1REF2`，两条记录失联 |
| 25 | latex2nl | 只有公式的句子被删，公式成孤儿 | `$A$, $B$, $C$.` → 0 句、3 条公式（20 篇里 619 条，1.9%） |
| 26 | latex2nl | initials 规则吞句界 | `We denote the set by A. This set is open.` → 一句 |
| 27 | normalize | 未闭合图吞到**最后一个** `\end` | 缺 `\end` 的 `tikzpicture` + 后文 |
| 28 | normalize | 嵌套图输出控制字符 | `\begin{tikzpicture}\xymatrix{…}` → `\x02DIAG0\x02` |
| 29 | normalize | `$$` 误配行内公式 | `$a$$b$$c$` → `$a` + display + `c$` |
| 30 | latex2nl | 单项 `\text{…}` 升成算子且不进 slot 队列 | `$x \text{so} y$` → `\operatorname{so}` |
| 31 | latex2nl | `\big(` 不计深度 | `$P\big(x\big)=0$` → `term`，`$P(x)=0$` → `proposition` |
| 32 | latex2nl | 括号不计深度 | `$f(x,y,z)$` → `sequence`（与 `\left(…\right)` 不一致） |
| 33 | latex2nl | `count_top_level(body,"\\ldots")` 恒 0 | `$a_1 \ldots a_n$` 被判 `term` |
| 34 | latex2nl | `\ifcase` 无 `\or` 分隔 | 三个分支全留，粘着字面 `\or` |
| 35 | latex2nl | `\ifodd` 测试不跳（`if False` 死代码） | `\ifodd\count0 A\else B\fi` → `\count0 A` |
| 36 | latex2nl | `\tag` 先被丢，`_hoist` 拿不到 | `\begin{equation}\tag{3}x=1\end{equation}` |
| 37 | normalize | 按篇答案不清除全局答案 | 全局 `ignore` + 按篇 `allow` → 仍被删（当前无冲突） |

小项：`TRAILING_PUNCT_RE` 只认 `[.,;]`；`dcases` 未按分段函数处理；`$…$` 留在 display 里原样进
`expanded`；`_clean_heading` 不清数学；`\paragraph{Run-in.}` 被当标题；`proof of lemma#1` 用 uid；
`too_long_for_spring` 把标点算词；`\let\a=a` 留 `a`；`\\%` 当转义百分号；`formulas.json` 不按文档顺序；
`\item[{...}]` 渲染成 `[MATH413]`。

---

# 三、未修：十二个脚本

## pending_names.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 42 | M | 批次失败只打印、不重试、exit 仍 0；HTTP 错误体不读 | `NL_PREP_API_KEY=bad … --answer-with-model` |
| 43 | M | `--calibrate` 默认 `--limit 0` → 只校准 **1** 个名字 | `--calibrate --dry-run --step 400` 打印“on 1 names” |
| 44 | M | `--step 0` 抛 `ValueError`；负 step 静默反向重采样 | `--export x.json --step 0` |
| 45 | M | root_tex 缺失的论文静默消失（`read_source` 返回 `""`） | manifest 行指向不存在的文件 → `one()` 返回 `{}` |
| 46 | M | `CORPUS` 只在 fork 下可见；spawn（macOS/Windows）下全部变 `__error__` | `multiprocessing` 默认 spawn 的平台 |
| 47 | L | 模型答案与导出文件非原子写 | kill/ENOSPC |
| 48 | L | `do_answer` 接受 `allow+font`，`do_merge` 拒绝；`body` 为对象时 `AttributeError` | 模型返回 `{"body": {...}}` |
| 49 | L | if 链分发，后置 flag 被忽略 | `--report --export p.json` 只导出 |
| 50 | L | API key 前 6 + 后 4 字符打到 stdout | 每次 `--answer`/`--check-config` |
| 51 | L | `EMPTY_TABLE` 全局置位后不复位 | 同进程第二次 `main()` |
| 52 | L | `_in_math` 只数 `$` | `$$…$$` 被标成正文，`\[…\]` 不识别 |

## run_corpus.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 53 | M | 复用 outdir 时直接读上一轮的 `formulas.json` 等，`ok` 只看退出码 | 同一 `--out` 重跑且 latex2nl 被杀 → 仍显示 formulas=N |
| 54 | M | `not_converged`、`build_table` 异常都不影响 `ok` | 论文“finished every stage”但归一化未收敛 |
| 55 | M | `summary.json` 是唯一记录，却在 `rmtree` 之后非原子重写 | SIGKILL/ENOSPC + `--cleanup` → 无输出可恢复 |
| 56 | M | `--only` 无 `choices`，拼错抛裸 `KeyError` | `--only normlaize --limit 1` |
| 57 | M | `--papers` 空值当成“未指定” | `run_corpus.py --papers` 跑了 20 篇；`--papers 9999.99999` exit 0 |
| 58 | M | `--step 0`/负数被 `max(1, step)` 吞掉 | `--step 0 --limit 0` 静默跑全部 5,614 篇（约 9 GB） |
| 59 | L | `--l2n canonical` 缺 `normalized.tex` 时静默退化 | `--only latex2nl` / `--cleanup` 之后 |
| 60 | L | 失败论文也 `rmtree`，且 `OSError` 被吞 | 诊断所需的产物被删 |
| 61 | L | `text=True` 严格解码，非 ASCII 输出抛 `UnicodeDecodeError` | `LC_ALL=C` + 非 ASCII 路径 |
| 62 | L | 跳过阶段没有 `log`/`sec`，FAIL 行原因为空 | `FAIL pid lexicon: ` |
| 63 | L | `newtheorem` 计数混入 `newenvironment`；`name_answers_used` 对 allow/font 恒 0 | 报表数字 |
| 64 | L | 默认 `--out` 是安装树里的 `.run`（约 9 GB） | 只读安装直接失败 |

## tex_oracle.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 65 | H | 带参宏的前缀没匹配 → 归 `other/ignore` | `bordermatrix` → `macro:#1->…`；`typeout` → `\protected\long macro:#1->…`；现有表里 **137 条** |
| 67 | H | 子进程返回码被丢弃，引擎缺失/超时/前导失败都当“未定义” | 无 pdflatex 时 `probe()` 0.0s 返回 `{}`，全表 `unresolved` |
| 68 | L | 日志 79 列换行被 `split()` 变成控制词中间的空格 | `\hype r@link`、`\@kernel@after @enddocument` |
| 69 | L | `os.walk` 首个命中胜出，类与来源依赖文件系统顺序 | 两个包声明同名 |

## review_tokens.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 71 | H | `sentences.tok.txt` 缺失/截断时 `zip()` 截断，一致性检查报“是” | 删掉 tok 文件 → 仍打印“逐行一致 \| 是” |
| 72 | M | 清单第 2、3 行恒真（期望值与实际值是同一个数） | 永远打勾 |
| 73 | M | 空/坏 `sentences.jsonl` → `max()` ValueError / JSONDecodeError | 空文件 → rc 1 traceback |
| 74 | M | 无句子引用的公式显示为 `s0` 并排最后 | `"s%d" % sid_order.get(fid, 0)` |
| 75 | M | 缺 `formulas.json`/`roles.json` 时整节省略且不提示 | 复核单看起来仍然完整 |
| 76 | L | `"…%s…" % join(…) or "（无）"` 优先级错，恒打印前缀 | 没有以 `:` 结尾的句子 |
| 77 | L | 输出恒为 `out/review_tokens.md`，各篇互相覆盖、非原子 | 先跑 A 再跑 B → A 的复核单没了 |
| 78 | L | 清单里“两句”是写死的 | 句数不是 2 |

## survey_formats.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 79 | H | `MATH_BODY_RE` 在未展开源码里配对，把 `\newcommand{\beq}{\begin{equation}}` 的两个定义当一段公式 | `articles/0912.5021/ArchimZ.tex`：155 个 `\beq…\eeq` 公式**一个都没收集**，`off_lexicon.tsv` 里出现 `newcommand 1` |
| 80 | M | `\begin`/`\end` 被当命令计两次 | 13 篇里 12 篇的 `math_cmds` 含 `begin`/`end`，`math`/`in_lex` 各 +2/次 |
| 81 | M | root .tex 缺失/CRLF manifest → 全零行仍计入 `papers=N` | `ArchimZ.tex\r` → isfile False |
| 82 | M | 短 manifest 行、0 或 2+ 个 .tex 的目录被静默丢弃 | 无跳过计数 |
| 83 | M | lexicon 缺失 → `build_lexicon()` 返回空集，所有数学命令都成“词表外” | `in_lex`=0，无警告 |
| 84 | L | `"\\["` 误配 `\\[2mm]` 的第二个反斜杠 | 本语料 0 次，潜在 |
| 85 | L | 计数包含 `\newcommand` 体内的 `\begin` | 1205.3189：290 个 `\begin` 里 16 个在定义体内 |

## rules_table.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 86 | M | 一行写多条规则，只核对第一条字面量 | 删掉 `\mfrac`/`\eqqcolon`/`\vdots`/`\ddots` 四条改写后 `--check` 仍 exit 0 |
| 87 | L | `splice` 少一个换行，`END` 粘在最后一行表格上 | 已提交的 RULES.md 可见 `…\|<!-- END GENERATED -->` |
| 88 | L | `split(BEGIN,1)[1]` 无保护；重复标记只校验第一块 | 删标记 → IndexError；第二块陈旧仍绿 |
| 89 | L | `actions` 词表与数据零重叠；写死“5 张表” | 数据里是 allow/ignore/unwrap/expand/font |
| 90 | L | `outside()` 的 `known` 漏掉 `TITLE_CMDS` | 标题类名字落到“队列”桶 |

## ask_roles.py（A–C 之外）

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 91 | L | 应用时 `strip()`，统计时不 strip → 打印“0 answered” | 回复里 `" MATH12"` |
| 92 | L | 同一 fid 两条回复重复计数、后者覆盖、无冲突提示 | `filled` 大于实际条目 |

## env_growth.py

| # | 严重度 | 缺陷 | 触发 |
|--:|:--|:--|:--|
| 93 | M | manifest 表头被当成一篇论文 | 无 `next(fh)`；`rows["arxiv_id"]="root_tex"`，在 `articles/` 上成为第 14 篇，曲线右端多一个零点 |
| 94 | M | `read_source` 返回 `""` 而不抛错，`except: continue` 永不触发 | 语料路径写错 → 平线 PNG + “written:”，`SystemExit` 不可达 |
| 95 | L | `continue` 跳过 `append` 但 `enumerate` 继续，`xs` 出现空洞 | `curve[m-1]` 与第 m 篇错位 |

## 其余小的

| # | 脚本 | 缺陷 |
|--:|:--|:--|
| 96 | `plot_format_growth.py` | `cum_cmd` 算了却没画（文档说左图有命令名） |
| 97 | `verify_text.py` | 只在**整篇**里查每个站点第一个词，且只查第一个词；站点只覆盖 12 个命令 → “0 词丢失”是抽样，不是保证 |
| 98 | `measure.py`/`fixpoint.py` | 读不到 root_tex 的论文被算成“干净且已修”（`a == b == "\n"`） |

---

# 四、怎么继续

1. ~~先修 41 / 40~~ —— 已修（第 17、18 条），并由探针在红→绿两态各验证一次；
2. 再修 20–29（内容重复/丢失/控制字符）；
3. `survey_formats` 的 79 决定它那份 13 篇统计是否可信，修完要重跑 `growth.tsv`；
4. 每修一条：先写触发输入的探针 → 改 → 20 篇 before/after → 自测 → 单独提交。
