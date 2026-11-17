# READ-ALL.md 的核对：76 条里哪些成立、怎么修

2026-11-17。对 `READ-ALL.md`（HEAD `c57958f`，提交信息写"69 findings"，各节编号合计 **76 条**）逐条核对。**只读，仓库文件一个没改**，跑完 `git status --short` 为空。

方法：五个区域各起一组，读代码、用最小输入复现、判定、给修法与"先红后绿"的验收探针。实验都在 `/tmp/ra1`…`/tmp/ra5` 的副本里做；GTED 与 dsr 缺的包（vllm、openai、apted、kimina_client 等）用进程内桩替换；没联网、没启动 Lean/LLM、没跑 `killall`；`/tmp/run20sb` 只读。

探针一律写成"输入 → 修好后的期望"：**修复之前它应当是红的**。

---

## 一、结论

| 区域 | 条数 | 对 | 部分对 | 错 | 无法验证 |
|:--|--:|--:|--:|--:|--:|
| 一 `lexicon.py` / `verify_formulas.py` | 15 | 14 | 1 | 0 | 0 |
| 二 `roles.py` | 15 | 10 | 5 | 0 | 0 |
| 三 `GTED/` | 17 | 5 | 12 | 0 | 0 |
| 四 `dsr/` | 17 | 8 | 9 | 0 | 0 |
| 五 `scripts/` | 12 | 6 | 6 | 0 | 0 |
| **合计** | **76** | **43** | **33** | **0** | **0** |

**没有一条是凭空写出来的。** 43 条按原样成立；33 条的机制成立，但触发条件、数字或严重度要改。报告的总判断站得住：**失败被当成"没有"/"不同"/"能编译"，于是错误的结果看起来像正常结果**。这条在五个区域里都能指到代码行，核对后更硬。

四处应当**调高**：

- **三.10（→H）已经污染了已发布的数字**：重试成功的投票被追加到文件末尾，合并时按下标配对，minif2f 的多数投票有 3 题配错。存档 acc 0.683 / kappa 0.397，按题目对齐后是 0.668 / 0.368。
- **一.5（→M-H）**："语料里没有 `\colon`"只对 `out/` 成立；20 篇里有 80 处 `p \colon M \to N` 声明全被漏掉，修好能多定 58 个读法。
- **五.4（维持 H，但后果更重）**：现在一个 `meta.json` 都没有，重跑 `download.py` 会删掉并重新解压 5,614 篇；抓回最新版，清理被撤销，而语料不在 git 里、无法回退。
- **二.4（与二.2 并列第二）**：正常运行就会触发，不需要人犯错；旧答案缺公式文本时被当成"已核对"保留，问题不再导出。

其余应**调低**：二.2（改的是本次运行的 `roles.json`，不是答案库，且打印了 83 条过期提示）、四.1（修复器写的 `Compile` 字段下游没人读，最终指标不会被虚高）、三.12（当前数据里写死的结果恰好就是真值）、五.1/五.2/五.3/五.6/五.7/五.9/五.10（一次性采集工具）、一.12（大半不是缺陷）。

---

## 二、报告需要更正的事实

| 位置 | 报告的说法 | 实际 |
|:--|:--|:--|
| 五.10 | `newarticle/manifest.tsv` 仓库里根本不存在，真正的索引是 `meta.jsonl` | **存在**。从初始提交 `5df57aa` 起被跟踪（`.gitignore` 用 `!/newarticle/manifest.tsv` 显式放行），由 `newarticle/prep/make_manifest.py` 生成，5,614 行 6 列含 `root_tex`；`measure`、`pending_names`、`env_growth`、`survey_formats` 读的都是它。书目信息在 `meta.jsonl` 与 `newarticle_index.csv`（各 5,640 条），**下游真正用的是 `manifest.tsv`** |
| 三.2 / 三.14 | `accuracy.json` 是"从 0.754 起的另一版本"；当前代码"从来没有赢家" | 1002 项 = **最优阈值一项 + 0.0…1.0 共 1001 项扫描**（gted 0.754/0.501，bleu 0.384/0.251），首项与扫描中最优项完全相同。当前代码重跑会把赢家丢掉（退化），不是"从来没有" |
| 一.9 | `records=%d` 打印约 4 千条 | 打印的是**文件数** 4，实际 6,975 条 |
| 一.7 | 按篇答案 291 条 | **296** 条（其中 allow 218 条） |
| 一.1 | 证据：MATH175 的区间条件丢了 | 证据来自 `out/`——初始提交冻结的旧产物。当前 `split_side_condition` 会把它放进 `side_conditions`，而 verify 第 79-82 行只看 `text_slots`，**照现在的代码这条会变成误报** |
| 二.6 | `_find` 没有左边界 | 有，`(?<![\w])`；问题是这个边界**太严**，`AFMATH207` 的 `F` 是 word 字符 |
| 三.3 | 应改读 `complete` | 不行：被比较的语句本身以 `by sorry` 结尾，`complete` 恒为 False，改用它会让 defeq/BEq 全部变成 different |
| 一.12 | `\operatorname{arg max}` 与 `argmax` 折成同一个键是缺陷 | 数学模式下空格本来就被忽略，合并是对的。真问题只有 `\arg\,max` 与 `argmax` 分成两个键，属外观 |
| 五.5 | "26 个 id 既无目录也无失败记录" | `failures.txt` 本来就不存在，对**所有** id 都是"无记录"，不能当证据。26 个在 `meta.jsonl` 里都有交代：3 个 e-print 404、3 个只有 PDF、20 个清理时删了目录（README:34） |
| 五.4 | 5,616 个论文目录 | 论文目录 **5,614** 个；另两个是 `format_survey` 和 `prep`，不受影响 |
| 三.13 | 第二个例子 `theorem foo : "(" = "("` 会截断 | 不会（冒号先出现）。真正截断的是括号出现在假设里：`theorem foo (h : s = "(") : P` |
| 三.16 | `killall` 是全机 | 非 root 只能杀同一用户的 repl。且没有 `killall` 时会打印 traceback 后退出，不算完全静默 |
| 四.1 | `evaluator.py:26-27` 是"同一个函数" | 是 `Compiler` 里另写的一段内联逻辑 |
| 三.12 | 写死的 `same` 是从没算过的错误指标 | 两个数据集所有子问题 `compiler_check=="success"`，写死恰好等于真值。问题只在写死，换数据才错 |

---

## 三、逐条判定

表中"证据"只写复核时**实跑出来的**关键输出；每条都已在副本上重跑过报告标了"实测"的部分。

### 3.1 `lexicon.py` / `verify_formulas.py`（15 条：对 14 / 部分对 1）

| # | 判定 | 严重度 | 证据（实测） | 修法与探针 |
|--:|:--|:--|:--|:--|
| 1 | 对 | H | `verify_formulas.py out` 打印 numbers lost 1 / commands lost 2，rc=0；单篇目录打印 `papers=0`，rc 仍 0 | **顺序不能反**：① 79-82 行把 `side_conditions` 也并入 `exp`（实测 20 篇仍 0/0）② 再把 132 行改成丢失/悬空/未标记孤儿任一 >0 或 `papers==0` 就返回 1。探针：raw `a=0\quad(1\le h)`、exp `a=0`、side `["(1\le h)"]` → 0 丢失 rc 0；去掉 side → rc 1 |
| 2 | 对 | H→M | `\Delta x`→`\delta x`、`x=1`→`y=1` 都报 0/0/0 | 92-95 行与 56 行去掉 `.lower()`（实测 20 篇与 out/ 无新增误报）。**字母多重集不要直接做成门**：20 篇会多报 24 条，多为 `\text`，须先分类。docstring 收窄为"只保证数字和命令名"。探针：`\Delta x`→`\delta x` 应报 1 处 |
| 3 | 对 | M | `\{x\}`→`x` 报 0 丢失 | 加 `CSYM_RE = r"\\([{}%&#_$\|])"` 按计数比对；`\, \; \: \! \ ` 间距不比（实测 0 新增）。探针：`\{x\}`→`x` 应报 2 处 |
| 4 | 对 | M-H | `\tag{WPIC} Z_1…` → 符号 W/P/I/C 与并置 `W·P`、`P·I`；`a\hspace{0.5cm}b` → 符号 c,m 与 `c·m`。提交的答案确已污染：2610 的 `W · P`=label/llm（MATH99/106）、2412 的 `c · m`=multiply/llm（MATH826/830） | 336 行分支里 `hspace`/`vspace`/`tag`/`text*`/`mbox` 改用 `_raw_arg()`；`pmod`/`mathrel`/`mathbin`/`mathpunct`/`xrightarrow` 必须继续 `_arg`（`\pmod{p}` 现在是对的）；给 `textup/textsl/textsf/texttt/textnormal` 补 arity 1。修完清理已提交的污染答案。探针：`\tag{WPIC} x` → 只有符号 x，无并置 |
| 5 | 对 | M→**M-H** | `f\colon A\to B` + `f(x)=0` → reading None；写成 `:` → apply/arrow_decl:F1。20 篇有 85 处 `\colon`，80 处是声明，全漏；换成 `:` 后 5 篇 settled_by_paper 多 58（2410.11622 open 218→195） | `declared_functions`(409) 把 `k=="separator" and text=="\\colon"` 也当冒号；或在 json 里给 colon 单开一类（要先确认 `normalize.py:436` 与 `survey_formats` 不受影响）。探针：`f\colon A\to B`+`f(x)=0` → apply/arrow_decl:F1 |
| 6 | 对 | M | 第二轮仍 label/llm，`conflict: "arrow_decl:F2 says apply"`，`settled_by_paper`=0。与 `merge_answers:677-680` 的规则互相矛盾 | 535 行后加判断：新条目已由 arrow_decl/tuple_arg 定下时保留论文读法，旧答案记 `stale_answer`/conflict 后 continue；main 打印所有 conflict。探针：该两轮场景 → apply/arrow_decl，settled_by_paper=1，打印 1 条冲突 |
| 7 | 对 | M | `\End(A)`→`(A)` 报 0（`End` 的 action 是 allow）；换未知命令 `\foozzq` 会报 1。全局 62 条中 allow 48；按篇 296 条（非 291）中 allow 218 | `rewritten_names` 不再收 allow；改为按 pid 取各篇自己的答案；`FORMAT_CMDS` 保留（HANDOVER 有依据）。实测 20 篇与 out/ 0 新增。探针：`\End(A)`→`(A)` 应报 1 处 |
| 8 | 对 | L-M | raw `x^2`、exp `x`、slots `[{"raw":"2"}]` → 0 丢失 | 只认 `\text` 类参数里的数字；或按槽在 expanded 里的位置把内容替换回去再比（工作量大，放最后）。探针：同输入应报 1 处数字丢失 |
| 9 | 对 | L | 打印 `records=4`，实际 6,975 条；单篇目录 → `papers=0` 且 rc 0 | 支持直接传单篇目录；`papers==0` 返回非 0；records 打印真实条数。与 #1 一起改。探针：单篇目录 → `papers=1`；空目录 → rc≠0 |
| 10 | 对 | L | 重复 id 在 `table` 里静默折叠，但数字/命令检查仍逐条跑；4 篇里重复 0 | 建表时发现重复 id 就计数并让检查失败。探针：两条都叫 MATH1 → 报 dup 1，rc≠0 |
| 11 | 对 | L | `x\/y` → 符号 `\/`、并置 `x·\/`、`\/·y`，`unknown_commands` 为空 | 131 行默认值改 `"unknown"`，由 393 行的分支上报；`\/`/`\-`/`\@` 归 thin。探针：`x\/y` 不再产生并置 |
| 12 | 部分对 | L（再降） | `\operatorname{arg max}` 与 `argmax` 都得到键 `argmax`；`arg\,max` 单独成键 | "合并"不是缺陷（空格在数学模式被忽略）。只做一件事：`_raw_arg` 结果里对 named_operator 去掉 `\, \; \: \!`，或写进文档。探针：`\operatorname{arg\,max}` → 键 `argmax` |
| 13 | 对 | L | 1 条公式带 2 个区间条件 + 1 条只有 raw 的记录 → `formulas=4`；raw 里的 `yz` 未扫描且无警告 | summary 里公式数与区间条件数分开计；缺 `expanded` 时计数并警告（不要回退去扫 raw）。探针：同输入 → formulas=2、side=2、missing_expanded=1 |
| 14 | 对 | L | judgements 里放一个不存在的 key：无任何提示，仍打印 `written`，rc 0 | `merge_answers` 把未知 key 单独返回（`missing`）；892 行非空就打印数量与前几个。探针：只含 1 个未知 key → 打印 "unknown keys: 1" |
| 15 | 对 | L | `\not\in` 与 `\in` 产出无差别；quasimap MATH549/559 原文核实无误 | `!` 改成给 sig 加后缀（同 prime 的处理）；`\not` 与后面的关系合成否定关系（可等关系落盘时做）。探针：`n!m` → 键 `n! · m` |

**"读下来是干净的"一段：基本成立，但要加两点保留。** `rule()` 的行序核对过（一侧是 `*` 的 1-6 行不遮 7-11 行）；并置表覆盖 `_step` 产出的全部因子种类；每个 commands 类别都有分支；`--self-test` 实测通过。保留：① "花括号透明"本身没错，但它正是 #4 里 `textup` 类命令参数泄漏的通道（缺 arity 时 `{ab}` 被当透明组）② self-test 只用裸 `:` 测声明，覆盖不到 #5。

### 3.2 `roles.py`（15 条：对 10 / 部分对 5）

| # | 判定 | 严重度 | 证据（实测） | 修法与探针 |
|--:|:--|:--|:--|:--|
| 1 | 对 | H | `--reanchor --run out --dry-run` → 输出 125 条：kept 35、re-anchored 0、dropped 90，rc=0，理由全是"no formulas.json/sentences.jsonl"，只打印 5 条，`--report` 没生成文件。正确目录 `/tmp/run20sb` → 125/125/0/0 | 缺表的论文归"未核对"、原样保留并单独计数，不再算 dropped；只要缺表就拒绝写回（rc≠0），除非显式 `--allow-missing-papers`；报告总是写（dry-run 也写）；dropped 按理由汇总不截断。探针：`--run out --dry-run` → dropped 0、未核对 90、rc≠0、报告存在；副本上不加 dry-run 跑，库仍 125 条 |
| 2 | 部分对 | M-H | quasimap 的 93 条合进 Norin：打印 83 条 stale，却对跨论文应用的 10 条一字不提（MATH16 变 constraint、MATH146/249/260 变 constraint） | 影响的是本次运行的 `roles.json`，不是答案库。`apply_answers:236`：调用方给了 paper 而 item 无 paper 就跳过并计数；`:245`：`current` 非 None 时 item 无 formula 也要跳过、不能放行。写一次性迁移脚本给 `out/*/judgements_roles.json` 补 paper 与 formula。探针：quasimap 合进 Norin → applied 0，打印"10 条无 paper/formula 被跳过" |
| 3 | 部分对 | L-M | `apply_answers({}, items)`：only_unset=True → 120 applied/5 skipped；False → 125 applied 而 roles 只有 120 键，5 条被静默覆盖（MATH15/121/198/804/805）；MATH804 两篇分别是 constraint 与 proposition | 正常路径到不了（main 里 paper 取目录名），只有 `--paper-id ""` 或直接调函数会触发。`apply_answers` 不再接受空 paper（raise）；同一次调用里同一 fid 多答案记入 conflicts 并返回。探针：`paper=""` → 报错；同篇同 fid 两答案 → conflicts=1、applied=0 |
| 4 | 对 | M | 4 个 `out/*/roles.json` 的 formula 字段是 0/35、0/38、0/18、0/93。篡改 Norin MATH10 的 expanded 后重跑：打印 judgements 的 stale 警告，但沿用旧 final，answered 仍 35，MATH10 不进 pending，formula 仍 0/35 | 736-741 行：旧条目无 formula 时不直接沿用——先拿答案库里同 paper+fid 且带 formula 的答案核对，过了才保留并补上 formula，否则丢掉回 pending；`apply_answers` 判 stale 的 fid 同时从 roles 删掉。新运行目录（run20sb）字段齐全，不受影响。探针：重做上面的篡改 → MATH10 进 pending，answered 34 |
| 5 | 对 | M | 三个含牛津逗号/尾随从句的句子都返回 `set()`；`We put MATH1, MATH2 and MATH3.` 能识别。紧跟 put/set/write/define 的候选：Norin 6、quasimap 14，合计 20；另 Norin MATH53/77 是第二个列表项 | 不再整句锚定：在句中任意位置找 `\b(put\|set\|write\|define)\s+`，再吃掉由 `,`/`, and`/`and` 分隔的一串 MATH id；动词前是冠词/限定词时不算（排除 "the set MATH3"）。副作用：这 20 个不再被提问，Norin 人答留库不受影响。探针：三句都返回完整集合；`Let MATH1 be the set MATH2.` → `set()` |
| 6 | 部分对 | L | `_find("AFMATH207AFMATH208","MATH207")` → None；`preceding_words("theoryREF30 …")` → []。粘连：2412 有 13 处、quasimap 1 处；当前候选受影响 0 | 方向与报告相反：去掉 `(?<![\w])` 只留 `(?!\d)`（MATHn 不可能是另一占位符的子串）。`build_todo` 标记失败时加 `unmarked: true` 并归入 "(unmarked)" 组。探针：`mark_sentence("AFMATH207AFMATH208","MATH208")` 含 `<<MATH208>>` |
| 7 | 对 | L | 构造 sid=s1 出现两次的 5 句输入：窗口是 `['Bar.', 'Then MATH3.']`，目标句不在窗口内。4 个 out 目录无重复 sid | `collect_candidates` 返回句子下标，`build_todo` 不再按 sid 反查；入口断言 sid 唯一；sid 不存在时报错而非默认 0。探针：重复 sid 输入 → 窗口含目标句，或直接报 "duplicate sid" |
| 8 | 对 | M | 打三个补丁（anchor_window 返回 []、defined_here 返回 set()、DEFINES_RE 永不匹配）后自测 rc 仍 0。调用计数：defined_here 3、anchor_window 6、check_answers 2；export_todo/reanchor/_run_index/skeleton/_target_at_marker 都是 0 | 每修一条就补一条对应测试：窗口内容、定义排除、export_todo 的 blocks、reanchor（缺表/移动/多处匹配）、skeleton、_target_at_marker。偏差两处：含 "with" 的常量 group_key 也能过 346；398-401 并非不可能失败，只是检查很弱。探针：上述三个补丁都应让自测 rc=1 |
| 9 | 对 | L | `--check-answers out/*/formulas.json` → 输出 `125 / 35 / 0 / 90`，rc=0（缺表清单确实打印了，不是完全静默） | 663 行：`absent` 非空时返回非 0（如 2），除非 `--allow-missing`。探针：同命令 rc≠0；run20sb 加 Norin 的表 → rc 0（实测 125 条全部相同） |
| 10 | 对 | L | `{"MATH5":{"final":None,"unsure":True}}` + 一个 proposition 答案，only_unset 下 applied 1，final 被改，unsure 丢失 | 250 行条件改成 `final or unsure`。探针：同输入 applied 0，unsure 保留 |
| 11 | 对 | L | formulas 写成 `["MATH2","MATH2"]` → 2 个条目，同一 fid 两个答案都应用，后者生效且无冲突提示 | `collect_candidates` 句内按 fid 去重；冲突检测见 #3。探针：同输入只出 1 条；两个不同答案 → conflicts=1 |
| 12 | 部分对 | L | 碰撞都在（Norin 以 `and put` 为前缀、`=` 为分隔符的一组对应 MATH39/121/202，`choose` 配 `≥` 的一组对应 MATH38/128），但都是同一种构造（"and put W = …"），归一组正是 group 的本意；Norin 的 `groups_with_conflicting_answers` 是 `{}` | 真风险只是键太粗（quasimap 里 `let` 配 `⊂` 的一组有 12 个）。冲突报告列出 fid 与 sid；前缀词从最近的引导词（let/such that/with/put）起截，不再固定取 2 个词；定位失败用 "(unmarked)"。探针：`Let MATH1 with MATH2 ⊂ X` 与 `Let MATH3 ⊂ Y` 不应同组 |
| 13 | 部分对 | L-M | docstring 里那条命令原样跑直接 FileNotFoundError（out/ 下没有 formulas.json）。把表放进 out/ 再跑：paper 取到 "out"，125 条全跳过且一声不吭；`--judgements /tmp/nonexist.json` 也静默忽略；`--paper-id ""` 让守卫失效 | 717 行：paper 为空报错；paper 在库里一篇也没有时打印 `0 answers for paper X`；显式给的 `--judgements` 不存在时报错；758 行总是打印 applied/skipped/stale；更新 docstring 示例路径。探针：表放 out/ 时打印 `no answers for paper 'out'`；缺失 judgements → rc≠0 |
| 14 | 对 | L | `meta.items=125` 而 `meta.papers` 求和、`meta.by`、`meta.answers` 都是 145；标记与 fid 不一致的正好 7 条：2206 的 804→810、805→811、687→693、688→694、286→292、287→293，2307 的 198→197。2206 这 6 条的标记恰等于 `reanchored_from`——SB 移动时句子标记没跟着改 | `reanchor` 写回时重算整个 meta；562 行在 target==fid 时也核对标记里的 id；`check_answers` 增加"标记==fid"一项；用一个一次性脚本修好这 7 条（副本验证后再改库）。探针：`check_answers` 应报出这 7 条 |
| 15 | 对 | L | 只有 `text` 字段的记录在 178 行抛 `KeyError 'expanded'`；720 与 514 对 list/dict 两种形状处理不一致 | 加 `_load_formulas(path)` 统一两种形状，取值统一 `f.get("expanded") or f.get("text")`；main/_run_index/check_answers 都改用它。探针：只有 text 的公式能正常出题；`{"formulas":[…]}` 形状也能直接作为 main 输入 |

**"最该先修的是 1 和 2"**：基本成立，但改两点——1 排第一没问题（唯一能静默缩减答案库的路径，误把 `--run` 指错就触发；不过 git 能恢复）；2 不是"数据销毁级"，**该与它并列第二的是 4**，因为 4 在正常操作下就触发。2 与 4 根因相同（把"没有 formula 文本"当成"已核对"），应一起修。

### 3.3 `GTED/`（17 条：对 5 / 部分对 12）

| # | 判定 | 严重度 | 证据（实测） | 修法与探针 |
|--:|:--|:--|:--|:--|
| 1 | 部分对 | H（潜在） | `build([])` → 单 theorem 节点，两棵这样的树得 ted=0、sim=1.0；空树对 3 节点真树得 0.25。触发条件更窄：hover 完全没有时会先在 `process_results[-1]` 处 IndexError（即 #7）；只有 hover 只覆盖定理名再加 ≤2 个区间时 `[i+1:-2]` 才成 `[]`。仓库现存 298×2 个 extract 里空树 0 例 | `opter.build` 在 nodes 为空时抛异常或返回哨兵；`OPTSimilarer` 任一侧为空时返回 None/failed；下游按"未评估"计数，不能当 1.0。探针：两棵 `build([])` 树 → 抛错或 failed，不是 1.0 |
| 2 | 部分对 | H | 写/读不一致成立：`utils.py:219` 把 item 级 `ted_similarity` 写进 `test_files/{b}/ted/result.json`，读的是 `experiment/{b}/gted/result.json` 的子问题 `gted`；`test_files/` 不存在，两边 result.json 都没有该字段。版本另有证据：存档 ast 用 `"content"` 键、无 `hover_information`；用当前代码从存档重算，只有 102/205 与 34/93 与存档一致（最大偏差 0.41/0.14） | `test_benchmark` 把分数写进 `sub["gted"]`，落到 `experiment/{b}/gted/result.json`（或让 TreeSimilarer 读同一路径），按 (item, sub) 双重循环。探针：桩 build_opt/similarer 返回 0.123 → 每个 `sub["gted"]` 都是 0.123 |
| 3 | 部分对 | H | lake 不存在时 `verify_lean4_file` 返回 `{pass: False, system_errors: …, system_messages: ''}`，**没有 errors 键**；驱动 defeq 后静默写出 acc 0.405、TP=0 | except 分支补 `"errors": None`、`"infra_error": True`；消费方（`evaluator.py:401`、`662`）三态处理：infra 计入 failed、不计入 different；failed>0 时 accuracy.json 写出 failed 数或直接报错。探针：verify_statement 全桩成 infra → 报错或 failed=205，不能写出 acc 0.405 |
| 4 | 对 | H→M | `~/.elan` 下没有 `bin/`（只有 settings.toml、tmp、toolchains、update-hashes）；仓库无 `ATLAS`、无 `Models`；但 `/usr/bin/lean`、`/usr/bin/lake` 存在（elan 代理），所以"ensure lean in PATH"的提示误导。另：hover 里的 `sys.exit(1)` 会经 `executor.map` 传到主线程，**整个进程退出码 1**（已复现） | 用环境变量或参数配置路径，缺省取 `shutil.which("lean"/"lake")`；启动前检查路径与 cwd，不存在直接 raise；hover 里 `sys.exit` 换成 raise。README 第 3 步只写了要改 `DEFAULT_LEAN_WORKSPACE`/`MATHLIB_PATH`，lake 与 Models 路径没写。探针：`LEAN_PATH` 设为不存在 → 立即抛出含该路径的异常，不是 SystemExit(1) |
| 5 | 部分对 | M→L（潜在） | 直接调用时 `lemma foo : True`、`example : True := trivial` 都抛 IndexError；管线里 parse 的输入恒为 `f"theorem {value} := by sorry"`，走不到；"theorem 只在注释里"不报错而是**从注释开始错解析**。真正的同源静默路径：`rewrite` 取不到 ```` ```lean ```` 时输出 `theorem TBD: something wrong! := by sorry`（按存档 extract 近似：minif2f 1 例、proofnet 19 例） | find 返回 -1 或出现 TBD 就 raise，并按条目记失败。探针：rewrite 返回 TBD → syntax_standardization 记失败，不继续建树 |
| 6 | 对 | M | `x _ y : α` 在 0/1 子节点时都变成 `x : α`、`f _ _ : α` → `f : α`、`_ : _` → `: _`、2 子节点时 `x _ y : α` → `x _ : α`。真实数据：minif2f 77 个、proofnet 29 个 `_ : _`（1 子节点）节点变成 `": _"`，分布在 31/46 与 19/11 个文件；还有 `{re:=0_,im:=1_}` → `{re:=0:=1_}`。方向：多数是两侧一致的改名，主要造成**假"相同"**而非假差异 | `num_children ≤1` 时跳过；正则限定 `_` 为独立 token 且 `:` 不是 `:=` 的一部分；删掉全局 `replace("_:", ": ")`。探针：`_ : _`（1 子节点）与 `{re:=0_,im:=1_}` 都应保持不变 |
| 7 | 对 | M | `rewrite([])` 与只含无 hover 条目的输入都抛 IndexError；45s/15s 超时只打印警告；崩溃发生在主线程的 syntax_standardization | 超时就 raise 或重试并把该条标记失败；`process_range_contents` 为空时 raise，异常里带条目编号。探针：`rewrite([])` → 含条目编号的清晰异常，或 failed 标记 |
| 8 | 部分对 | M | `process(None)`、`rewrite(None)` 都抛 TypeError；**第一个崩溃点在 `utils.py:133`，不是 162** | `process_all` 保留异常对象、返回失败下标列表，调用方跳过并记录。探针：桩一个 worker 抛错 → 得到失败下标，其余条目照常算完 |
| 9 | 对 | M（潜在） | 行号对得上；数据每项正好 1 个子问题（205/205、93/93），`evaluator.py:298` 也只取 `sub_questions[0]` | 先扁平化成 (i, j) 对，所有回写按 (i, j)；或在入口断言 `len(sub_questions)==1`。探针：造一项 2 个子问题 → 各自拿到自己的 defeq/ted/vote |
| 10 | 部分对 | **H（上调）** | 全零链路已复现（`vote_1=[]`、total=0、acc 全 0）。更严重且**已在仓库发生**：`generate_batch` 把重试成功的任务追加到末尾，`vote_i.json` 顺序≠数据顺序（模拟 33 个首轮失败 → 203/205 错位）。现存 `vote_2/5/12` 分别 52/133/71 处错位，proofnet `vote_11` 60 处。合并按下标配对：minif2f 有 3 题投票配错，存档 acc 0.683 / kappa 0.397 → 按题目对齐后 0.668 / 0.368（proofnet 恰好不受影响） | 投票按 (NL, back_translation) 键保存与聚合；缺票计数后报错，不用 min_len 截断；generate 不再吞所有异常（鉴权错误直接抛）；summary 的 `total==0` 时抛错。探针：用现有 16 个 vote 文件重算 → minif2f 得 0.668/0.368；全 "null" → 报错而不是写出零 |
| 11 | 部分对 | M | `get()` 先移除任务，worker 死掉后 `get_request_outputs` 会无限循环（代码确认，未实跑） | "`close()` 时 `p.join()` 不返回"不成立：close 在取完结果后才调用，且有 300s timeout。真卡住只在 worker 死掉/卡住时。`get_request_outputs` 加总超时并检查 `p.is_alive()`；死 worker 的请求标 infra 失败（与 #3 同源）。探针：所有 worker 都不启动时 submit 一个请求 → 超时内返回 failed |
| 12 | 部分对 | M→L | minif2f precision 0.595 / recall 1.0（proofnet 0.527）；两个数据集所有子问题 `compiler_check=="success"` | 写死恰好等于真值，不是"从没算过的错误指标"。改为按 `sub["compiler_check"]=="success"` 判定。探针：把一条改成 "fail" → typecheck 变成 different |
| 13 | 部分对 | M-L | `theorem foo (h : P) (k : Q : R` → `theorem foo (h : P) `（截断成立）；报告第二个例子不会截断 | 循环结束后 temp 非空则 raise；括号计数跳过字符串字面量。探针：`theorem foo (h : P) (k : Q : R` 与 `theorem foo (h : s = "(") : P` 都应 raise |
| 14 | 部分对 | L-M | 当前 `find_best_element` 返回 None，accuracy.json 写 1001 项、首项阈值 0.0；存档 accuracy.json 首项存的是赢家（0.754） | 返回赢家，写成 `{"best": …, "sweep": […]}`；阈值用 `round(i/1000, 3)` 避免 `0.007000000000000001`。重跑当前代码会让已有产物**退化**，不是"从来没有赢家"。探针：跑完 `best.threshold` == 0.754 |
| 15 | 部分对 | L | `generate_batch` 对 BANNED 或无代码块返回 `['null']`；outputs 为空时返回 `[]`，之后 708 行 IndexError（构造输入复现） | vLLM 在 n=1 时不会返回空 outputs；"null" 被拼进代码后 Lean 报错、记 different，正是"没有有效证明"的正确语义，只是多浪费一次验证。改为遇 "null" 跳过验证直接判 different；outputs 为空显式处理。探针：桩成全部 "null" → `verify_statement` 收到 0 条 |
| 16 | 部分对 | L | 两个分支 `system_messages` 恒为 `""`，retry 分支是死代码；stderr 没被捕获，所以 "failed to create thread" 根本看不到 | 非 root 的 killall 只杀同一用户的 repl；没有 killall 时会因 FileNotFoundError 打印 traceback 后退出。把 `outputs.stderr` 放进 system_messages；用 pid/进程组超时代替 killall。探针：stderr 含 "failed to create thread" → 重试 ≥2 次 |
| 17 | 对 | L | `"import Mathlib\nimport Mathlib.Tactic"` → `".Tactic"`；只影响 `main.py:12`；`utils.test_benchmark`(185/189) 只替换 `"import Mathlib\n"` 不会坏；仓库 596 个 header 中 0 例 | 逐行过滤，只删整行等于 `import Mathlib` 的行；`utils.py:81` 的裸 except 收窄为 `(KeyError, IndexError, TypeError)`。探针：该 header 保留 `import Mathlib.Tactic` |

**"没有发现"一段：基本成立，补两点。** `node_retry_counts` 每轮每条重建属实；`_MODEL_CONFIGS_RAW` 是浅拷贝但 `sampling_params` 另拷了一份，`template_args` 没拷也没被改；`generate_batch` 按提交顺序取结果，对齐正确（这与 #10 不矛盾：#10 错在**投票文件的持久化顺序**，不是 `generate_batch` 的返回顺序）。补充：① 所有本地+全局修复共用一个 logger（#17），按顺序跑无害 ② `Compiler.compile` 按下标对齐 Kimina 返回结果，是否保序取决于 `kimina_client`，本机没装该包，**这一点无法验证**。

### 3.4 `dsr/`（17 条：对 8 / 部分对 9）

| # | 判定 | 严重度 | 证据（实测） | 修法与探针 |
|--:|:--|:--|:--|:--|
| 1 | 部分对 | H→M | `check_compile_status` 对 `response=None`、`{}`、`{"messages":None}`、`{"messages":[]}` 全部返回 `(True,None,[])`；同一超时输入在 `Compiler.compile` 里得到 `"False"` | 修复器写的 `Compile` 字段下游**没人用**（grep 确认），Evaluator 会重新编译，最终指标不会被虚高。实际危害两条：超时条目被跳过修复；评测端把超时算成模型失败，**指标被静默压低**。改成三态 ok/fail/infra：`response is None` 或 `error` 有值 → infra；`messages` 为 None/[] → ok。infra 重试 k 次仍失败记 `"InfraError"` 并计数；Compiler 改用同一函数。探针：`{"response":None,"error":"timeout"}` → infra；Compiler 写 "InfraError" |
| 2 | 对 | H | `\box{Perfectly match}` → `['A']` → 1.0 通过；`\box{Perfectly match} \box{unclear}` → `['A','C']` → 0；另发现 `\boxed{not a perfectly match; major inconsistency}` 被判成 A（子串先命中 "perfectly match"） | 从 stage1 输出数出条件数与结论数 N，要求标签数 ≥ N+1（含缺失条件审核项），否则记 parse_failure、不判通过、单独计数；无法识别的标签记 `UNK` 而非映射成 C；先匹配 major/minor 再匹配 perfectly。探针：stage1 有 3 条、stage2 只给一个 A → `is_pass=False` 且 `parse_failure=1` |
| 3 | 部分对 | H→M-H | 缩进的 `"    1. …"` → `['No conditions']`，`"- …"` 项目符号同样；`**Conclusion:**\nThe answer is $x - y$.` → `'y$.'`；条件后的 "Note: …" 被吞进最后一个条件，结论后的说明也被 DOTALL 吞进结论 | 提示词的 Output Format 与主示例都是不缩进编号，只有对比示例是缩进/项目符号，所以要模型偏离格式才触发；"也能被判成匹配"是推测（stage2 会专审缺失条件）。条件正则改 `^\s*(?:\d+[.)]\|[-*•])\s+`；"No conditions" 显式匹配（忽略大小写）；解析出空列表时返回 PARSE ERROR，不当"没有前提"；结论只去行首项目符号、取第一条非空行。探针：两个缩进编号条件 → 解析出 2 条；那句结论 → 整句 |
| 4 | 对 | H | 列表实际是 `['proverbench','proofnet','primefate_x','fate_h','fate_m']`；`data_infomal_stmt_key('primefate_x')` 抛 FileNotFoundError，整轮在 fate_h 之前中止；6 个真实 benchmark 都可读，键都是 `informal_statement` | 补上逗号；启动时先校验每个 benchmark 文件存在；每个 benchmark 单独 try、记日志后继续。探针：`len(benchmarks)==6` 且每个都有对应文件 |
| 5 | 对 | H | 5 个条件只拼出 3 个 binder（`theorem test (h : x > 0) (h : x > 0) (h : z > 0) : True`），而 `fl_conditions` 仍 5 项；被丢的两条是"无 Lean4 标记 + 坏 JSON"与"无标记 + 槽数与子节点数不符"。另两个报告没写的：树在时**无条件覆盖**线性代码（`(h : y > 0)` 变成 `(h : x > 0)`）；走树的路径时 h 改名失效（根节点 formal_content 是 `"(h : <SLOT>)"`），出现重复 `h` | 单靠 `_extract_components` 返回 "" 不会丢条件（无标记但树合法时能正常拼出），必须"树也失败"才丢。`_construct_theorem` 里 code 为空时报错，或给条目打 `splice_error` 标记并计数，不能静默跳过；合并树结果时校验与线性代码一致；h 改名改成对拼好的代码做。探针：上面 5 个条件 → 得到 splice_error，或 binder 数 = 5 |
| 6 | 对 | M-H | 两个组件轮流"部分成功"时，40 次 LLM 调用、41 次编译后循环仍未结束；`find` 返回 -1 时 col=10、len=3 → `is_partial=True`；`should_reset` 算出来但从没用 | 每个条目设本地尝试上限；部分成功时不清零计数，或另设总计数器；`is_partial` 要求 `original_sub_start_idx != -1`。探针：同样的 ping-pong 桩 → 在 N 次内结束并走到 `Compile=False` |
| 7 | 部分对 | L-M | `Compile` 为 False 或 "Originally True" 的条目，续跑时都不再处理 | 跳过已处理条目是续跑的正常语义；`Compile` 下游没人用、Evaluator 会重编译出报告，"没有最终汇总"不成立。真问题是失败/infra 条目无法重试，裸 except 会把损坏的续跑文件吞掉再用新结果覆盖。只跳过 "True"/"Originally True"，或加 `retry_failed` 开关；只有 FileNotFoundError 才从头开始，遇到 JSONDecodeError 就备份并报错退出。探针：续跑文件里一条 `Compile="False"`，开 retry 后被重新处理 |
| 8 | 对 | M | 真实错误在 h1（第 3 行第 15 列）却被定位到 `(x : Nat)`（组件 1，相对列 2）；`is_partial`(564-566) 用同一套错误偏移 | 保留 `pos.line` 与可用时的 `endPos`；按 `"import Mathlib\n"+stmt` 把 (行, 列) 换算成 stmt 内偏移；`find` 返回 -1 时放弃定位转全局修复。探针：该输入应定位到组件 2 |
| 9 | 部分对 | M→L | 无槽但有子节点 → 返回 `'Continuous f'`、子节点被丢；1 个槽配 2 个子节点抛 ValueError | 与修复端 `_reconstruct_and_map` 自洽，模板本身就是输出代码，只在模板不完整时才有害；更要紧的是 #5 的"树覆盖线性代码而无校验"。无槽但有子节点时也抛 ValueError，回退到线性代码。探针：该树 → 回退到 `###Lean4 code` 里的代码 |
| 10 | 对 | M | 种子 0-5 的结果是 failed/partial/failed/partial/partial/failed，同一输入结果随机；没有标记时编译的就是原语句（重复编译）；部分成功时只改 `formal_statement`，`fl_*` 未同步 | 没有标记就直接算本轮失败、不编译；去掉随机接受，只在错误数**严格减少**时接受；接受时标记 `fl_*` 已失效。探针：错误数相同、换 10 个种子 → 结果都是 failed |
| 11 | 部分对 | M | 全局修复提示里是 `**Error Message:** []`；最终语句被改成 a = 3 而 `fl_conditions` 仍 a = 2，`Compile` 是 "True" | "Mandatory" 是明确设计，stmt 提示词的 CASE B 专门处理"错误为空时只做语义校对"，空错误信息是有意的信号。真缺陷：用未经语义检查的改写替换了已验证的语句，`fl_*` 没同步，也没记录最终语句来自哪一阶段。同时保存 `local_statement` 与 `global_statement`，记来源字段；改写后同步或清空 `fl_*`。探针：该场景 → 两个语句都保留且有来源字段 |
| 12 | 部分对 | M | Structurer 把 `"[DECOMPOSITION ERROR]"` 当条件和结论发给 LLM，输出文件看起来完整 | `utils.py:70/83` 的哨兵会被当 formal_statement 去编译，结果是编译失败而非静默成功；decomposer 已把 `[LLM ERROR]` 转成 DECOMPOSITION ERROR。漏掉一处：LeanScorer stage1 返回 `[LLM ERROR]` 时会当 math_conditions 送进 stage2，仍可能判通过。错误统一放 error 字段、内容置 None；Structurer 与 LeanScorer 遇错就跳过并计数。探针：`nl_conditions=["[DECOMPOSITION ERROR]"]` → 0 次 LLM 调用、error 计数 1 |
| 13 | 部分对 | M-L | 两个代码块（先 import 块、后 theorem 块）只返回 theorem 那块；`qwen`/`codex` 不在 `header_needed` 列表，会在没有 Mathlib 时编译失败，使基线对比有偏；正文夹 theorem 行时整段说明文字被当代码；`extract_code_opt` 缺任一标记就返回哨兵 | "config_prompt.py:111-114 没规定标记"不算缺陷——两个标记是微调模型 nlcomp2flcomp(opt/cl) 训练出来的输出格式。另一点未验证：kimina 与 nlstmt2flstmt 的 `post_process=None`，原始输出（可能带 ``` 围栏）会直接存成语句。改法：选含 theorem 的代码块，缺 import 就补；回退时只截代码部分。探针：两块输入 → 输出以 `import Mathlib` 开头 |
| 14 | 部分对 | L | import main 后调用 `run_lg_repairs` → `NameError: num_to_generate` | 取 4 时修复不可达是有意开关（第 105 行注释 "4 For pass@4 and 1 For repair@4"）。把它作为参数传入或做成 CLI 参数。探针：`run_lg_repairs(…, num_to_generate=1)` 不再 NameError |
| 15 | 对 | L | 三个键都没有时抛 UnboundLocalError；`.json` 坏了会静默改读 `.jsonl`；当前 6 个 benchmark 每行都有 `informal_statement`，眼下无影响 | 逐行检查键；找不到时抛明确的 KeyError；只在 FileNotFoundError 时才退 `.jsonl`。探针：`{"problem":…}` → 明确的 KeyError |
| 16 | 部分对 | L | 拼出来是 `"…Prove 1+1=2.Think before you provide…"`，确实粘连 | 搜索结果指示上游 Goedel-Formalizer-V2 的官方 README 用同样的拼接（本环境取不到 HF 页面，**未直接核实**）。若"修好"它反而偏离官方评测提示词。先核实上游，保持一致，只加一行注释 |
| 17 | 对 | L | `log_name` 字面就是 `"LeanRepair_{benchmark}_{model_name}"`；所有 lg 修复器共用一个 logger，按顺序执行时无影响 | 加 f 前缀。探针：两个 benchmark → logger 名不同 |

**"没有发现"一段：基本成立。** `node_retry_counts` 每轮每条重建；`_MODEL_CONFIGS_RAW` 浅拷贝但 `sampling_params` 另拷；`generate_batch` 按提交顺序回填。补两点：共用 logger（#17）；Kimina 返是否保序取决于 `kimina_client`，未装该包，无法验证。

### 3.5 `scripts/`（12 条：对 6 / 部分对 6）

| # | 判定 | 严重度 | 证据（实测） | 修法与探针 |
|--:|:--|:--|:--|:--|
| 1 | 部分对 | H→M | `/tmp` 复现：`failures.txt` 写 "failed after 5 tries"，`fill_failures` 产出的 status 仍是 "arxiv source unavailable (e-print 404)"，之后 download 的 todo 不再含该 id；解压出错的路径也走到这里（截断 tgz 抛 EOFError 被 except 记进 fails） | "169 行不记错误码"只说对一半：169 行记的是 `str(e)`，真 404 会留 "HTTP Error 404"；丢错误码的只有重试耗尽（47 行）。问题在 `fill_failures` 根本不读第 2 列。现在没有 meta.json，所以"永久跳过"眼下不成立；真实数据只有 3 条带 404 状态，与 README 列出的 3 篇一致。改：`fill_failures.py:13` 同时解析第 2 列，status 写真实原因并加 `retryable` 字段；`download.py:116` 遇 retryable 照样放进 todo。探针：`X\tfailed after 5 tries` → status 不含 "404"，且 X 仍在 todo |
| 2 | 对 | H→L-M | `fill_failures.py:27` 直接在最终路径上 `"w"`；放一个截断的 meta.json，`make_index` 在 17 行抛 JSONDecodeError（exit 1），`check` 在 9 行同样崩，报错里都不带文件名 | 写入量很小、一次性工具、现在根本没有 meta.json，故降级。改：写 `.tmp` 再 `os.replace`；`make_index`/`check` 的 `json.load` 加 try，坏文件记 `bad_meta` 列出来，最后非零退出。探针：截断的 meta.json → check 退出非零且输出带文件路径 |
| 3 | 对 | H→M | 给 `get()` 打桩让第 2 次调用抛异常：works.jsonl 从 6,029 行变成 **1 行**，harvest_summary.json 没写出来 | works.jsonl 被 git 跟踪、能恢复，故降级。改：`harvest.py:62` 写 `out_path+".tmp"`，全部期刊成功后再 `os.replace`，summary 同样。探针：桩第 2 页抛错 → 原 works.jsonl 的 sha 不变 |
| 4 | 部分对 | **H（维持）** | 目录里没有 meta.json，pending 就等于全部；成功的那篇被 rmtree 后重新解压，清理前就有的文件消失、fig.pdf 之类又回来 | 受影响是 5,614 个论文目录（非 5,616）；抓取失败的目录不会被删（B 目录原样保留）。报告漏掉的后果更重：清理被撤销；e-print 不带版本号，抓回最新版使 root_tex 与 nlprep 结果悄悄失效；20 篇已清理的、3 篇只有 PDF 的会重新冒出来；语料不在 git 里无法回退。改：`download.py:116` 跳过依据改成 `os.path.isdir(jdir)` 或 id 出现在 `meta.jsonl`/`manifest.tsv`；加 `--force`；OUT 里有目录却一个 meta.json 都没有时直接拒绝运行。探针：假 OUT 里放一个不带 meta.json 的论文目录 → pending=0 且目录未被改动 |
| 5 | 部分对 | M-H→M | argv=2 时 failures.txt 被覆盖成只剩本轮记录；更糟：过期列表里有已成功的 id 时，`fill_failures` 会把它好的 meta.json 改写成 `has_tex=false` | "26 个 id 既无目录也无失败记录"不能当证据（见第二节）。改：failures.txt 按 id 合并已有记录并 tmp+replace；`fill_failures` 遇已有 `has_tex=true` 就跳过。探针：给一个已有好 meta 的 id 跑 → `has_tex` 仍为 true |
| 6 | 对 | M→L-M | 坏 gzip 被存成 main.tex（开头 `\x1f\x8b`），HTML 也被存成 main.tex，两者都算 has_tex；截断的 tgz 不会走到这里而是 EOFError 进失败分支 | 真实语料 5,640 篇里 main.tex 为 gzip 或 HTML 的都是 0 例，故降级。改：73/82 行先检查内容像不像 TeX（含 `\documentclass`/`\input`/`\begin`/`\def`），不像就 raise。探针：`extract(b"<!DOCTYPE html>…")` 应 raise |
| 7 | 部分对 | M→L | `<id>.part` 里的 meta.json 会让 csv 出现两行 0708.2512；真实语料中 .part 目录 0 个 | `format_survey`/`prep` 并没有被当论文（make_index 记为 missing，check 直接跳过）。改：`make_index:9`、`check:5` 跳过以 `.part` 结尾的目录，并只接受符合 arXiv id 格式的目录名。探针：同时放 X 与 X.part → csv 只有 1 行 X |
| 8 | 部分对 | M | 0 个 meta.json 时输出 `papers_with_tex=0 … no_documentclass=0`，exit 0——**现在对真实语料跑就是这个"全绿"结果** | "永远 exit 0"不对：坏 JSON 与根目录不存在都会抛 traceback、exit 1，只是不报是哪个文件。改：`papers_with_tex==0` 或 `bad` 非空时非零退出；完整 bad 列表写文件；统计 tex_files 为空的论文数并单独打印。探针：对空语料跑 → rc≠0 |
| 9 | 对 | M→L-M | 行号全部对得上；本次复现能指向 /tmp 靠的正是 HOME 覆盖，这本身就说明副本里的脚本照样写 `~/gted` | 单用户仓库，位置恰好是 `~/gted`，故降级。改：`ROOT=dirname(WORK)`，可用 env 或参数覆盖；`download.py:110` 在 OUT 不存在时直接报错，不要 makedirs。探针：`HOME=/nonexistent` 运行 → 写入仓库自身路径或报错退出 |
| 10 | 部分对 | M→L-M | `make_index` 用 `"w"` 截断、非原子；复现中 `newarticle_index.csv` 被截成 0 字节（5,641 行 → 0），然后才报 IndexError；也不记录行数 | 三处更正见第二节（manifest.tsv 存在；"从不写 manifest.tsv"不是缺陷，归 `make_manifest.py`；`missing` 是"有目录但没有 meta.json"，不是那 26 个无目录 id）。改：写 `csv+".tmp"` 再 replace，打印行数，完整 missing 写文件；同时修正 `.gitignore` 里"from newarticle_index.csv"的说法（实际 download.py 读 `works.jsonl`）与 README:61 的断点续传说法。探针：同 #4 的 csv 不变断言 |
| 11 | 对 | L-M→L | 73-76 行顺序与报告一致；实测 openalex 重复 0、arxiv_id 重复 0，所以当前计数偏差为 0，journals 长度始终 1 | 把 `cnt+=1` 移到 `seen` 检查之后；或按 arxiv_id 合并、把 journal 追加进去。探针：桩返回同一个 W 两次 → works=1 |
| 12 | 对 | L | 异常串多行 → `KeyError: 'line2 of message'`（复现）；作者为 null → TypeError（真实 0 例）；`page>50` 意味着每刊上限 10,000 条而最大一刊只有 4,196 条，暂无截断；95 行死代码、107 行未关闭 handle、154-155 两步切换属实 | 改：169 行写 `repr(e)` 或去掉换行；`fill_failures` 用 `by_id.get` 并跳过找不到的 id；作者用 `a or ""`；到上限打印警告；107 行改 `with`。探针：多行原因的 failures.txt 不应崩溃 |

**这些脚本是否还值得修**：`scripts/` 只在初始提交 `5df57aa` 出现过，下载在 2026-11-15 19:44–20:40 一小时内一次性完成，之后语料被清理、meta.json 全部删除，脚本的假设已与磁盘状态脱节。但 `.gitignore` 明写语料靠 `download.py` 重建、README:61 还在教人重跑。所以二选一：**只修 #4、#10、#8 三条最小集合**，或在 README 与 `.gitignore` 里把脚本标为"已归档，勿重跑"并删掉复现命令。其余只在重新采集时才有意义。

---

## 四、修复批次

按"会毁掉什么"排，不按报告的编号排。每批内仍是**先写探针跑红 → 改 → 验收 → 提交**。

### 批次 1：会毁掉不可恢复资产的（最先）
**五.4 + 五.10 + 五.8**，一个 PR。
- `download.py:116` 跳过依据改 `os.path.isdir(jdir)`；`OUT` 有目录但无 meta.json 时拒绝运行；加 `--force`。
- `make_index` 0 行时非零退出且**不打开 csv**；写 csv 改 tmp+replace。
- `check.py` 在 `papers_with_tex==0` 或 `bad` 非空时非零退出。
- 同步改 `.gitignore` 与 README:61 的错误说法。
- 语料目录不在 git 里，唯一一条真正无法回退的路径。

### 批次 2：`roles.py --reanchor`
**二.1 + 二.9 + 二.14**。缺表算"未核对"、rc≠0、报告总是写；写回时重算 meta；修 7 条标记≠fid。这是唯一能静默缩减答案库的路径（git 可恢复）。

### 批次 3：`verify_formulas.py` 从"永远 0"变成门
**一.1 + 一.9 + 一.10**，再做 **一.2 + 一.3 + 一.7**，最后 **一.8**。
- 硬性顺序：**先把 `side_conditions` 并入 `exp`，再让检查失败**，否则一开门就是误报。
- 一.2/一.3/一.7 三处白名单收紧实测在 20 篇与 `out/` 上都是 0 新增，不会重演 HANDOVER:202-206 记录的那种大量误报。
- 字母多重集比对**不要**同批做门（20 篇会多报 24 条）。

### 批次 4：GTED 的已发布数字
**三.2 + 三.14**，然后 **三.10**。分数写到 `TreeSimilarer` 读的位置、赢家写回 `accuracy.json`（不先修这个，后面的修复都不会反映到结果里）；投票按题目对齐，并**据此更正已发布的 minif2f `majority_vote`（0.683/0.397 → 0.668/0.368）**。

### 批次 5：`roles.py` 的答案核对
**二.2 + 二.4**（同一根因：把"没有 formula 文本"当成"已核对"），加 **二.3 + 二.11 + 二.13 + 二.10**；每处按 **二.8** 补一条自测。附一次性迁移：给 `out/*/judgements_roles.json` 补 paper 与 formula。

### 批次 6：`lexicon.py` 的分支划分
**一.4 + 一.5**（同一根因：`separator` 同时装了"参数是散文的命令"和 `\colon`）。最好在 json 里拆成三类：colon、参数原样跳过、参数按数学解析。修完清理已提交的污染答案（`W · P`、`c · m`）。再 **一.6 + 一.14**（答案合并的优先级与可见性）。

### 批次 7：GTED 基础设施失败三态化
**三.3 + 三.4 + 三.11 + 三.16**。infra 失败单独计数、不计成 different；`sys.exit` 换 raise；超时不无限循环；捕获 stderr。

### 批次 8：GTED hover/建树失败显式化
**三.1 + 三.5 + 三.7 + 三.8**。空树、TBD、None 都记为 failed，不能互判满分。

### 批次 9：GTED 三.6 单独一个 PR
**先固定基线**：用当前代码从存档 extract 重算，只有 102/205 与 34/93 与存档一致，最大偏差 0.41/0.14。改之前先存一份基线，改完对比。

### 批次 10：dsr
1. **四.4**（一个逗号）
2. **四.1**（编译三态，评测端共用）
3. **四.2**（标签数必须够、先 major/minor 后 perfectly）
4. **四.3 + 四.5 + 四.9 + 四.12**（同一原则：解析失败必须显式报出，不能当"没有"也不能当内容）
5. **四.6 + 四.8 + 四.10 + 四.11**（修复循环：加上限、去随机、同步 `fl_*`、按行列换算偏移）

### 批次 11：原子写与杂项
- 五.2 + 五.3 + 五.7（tmp+replace）；五.1 + 五.12 + 五.5（failures.txt 链路）；五.9 + 五.11。
- 一.11、一.13、一.15；二.5、二.6 + 二.7、二.12、二.15。
- 三.9、三.12、三.13、三.15、三.17；四.7、四.13、四.14、四.15、四.17。

---

## 五、不改的、只写文档的

- **四.16**：粘连很可能与上游官方提示词原样一致，**先核实再决定**；当前不动，只加注释。
- **一.12**：`arg max`/`argmax` 合并是对的；只去掉 `arg\,max` 里的 `\,`，或写进文档。
- **五.x 的采集脚本**：见第三节末尾，二选一（修三条最小集合，或标为已归档并改文档）。
- **三.12**：降到 L，顺手改。
- **一.8**：按槽还原内容的工作量大，放最后。

**需要在文档里同步更正的**：`.gitignore`（语料"rebuilt by download.py from newarticle_index.csv"→实际读 `works.jsonl`）、README:52（只列 6 篇，实际 3 + 3 + 20）、README:61（"可断点续传、已存在 meta.json 会跳过"已不成立）、`meta.jsonl` 的生成来源（仓库里找不到生成它的脚本）。

---

## 六、核对方法与可复现

| 区域 | 副本 | 替身/限制 |
|:--|:--|:--|
| 一 | `/tmp/ra1/nlprep` | 纯 Python，无外部依赖 |
| 二 | `/tmp/ra2/nlprep` | 只读 `/tmp/run20sb`；`--reanchor` 仅在副本内跑 |
| 三 | `/tmp/ra3/GTED` | tqdm/graphviz/easydict/apted/openai/vllm/torch/nltk 全桩；apted 换成自写森林 TED |
| 四 | `/tmp/ra4/dsr` | openai/vllm/kimina_client/transformers/tqdm 全桩；LLM 与 Lean 用 monkeypatch |
| 五 | `/tmp/ra5/scripts` | `HOME=/tmp/ra5/home`，每次 import 前断言 OUT 在 `/tmp/ra5/` 下；只读统计真实语料 |

五组结束时都确认过 `git status --short` 为空。GTED 与 dsr 没有启动 Lean/LLM/`killall`，没有联网；唯一未核实的点是四.16 与上游提示词的一致性（本环境取不到 HuggingFace 页面）与三.11 的 Kimina 返回顺序（本机没装 `kimina_client`）。
