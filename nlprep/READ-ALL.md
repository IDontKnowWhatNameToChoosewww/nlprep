# 没通读过的代码：第一遍通读记录

2026-11-17。范围是仓库里**从未逐行读过**的代码，只读、不改：

| 区域 | 文件 | 行数 |
|:--|:--|--:|
| 管线 | `lexicon.py`、`verify_formulas.py`、`roles.py`（此前只读过一半） | 1,888 |
| 同仓库的另一个项目 | `GTED/`（7 个文件） | 2,021 |
| 同仓库的另一个项目 | `dsr/`（8 个文件） | 1,846 |
| 语料维护 | `scripts/`（5 个文件） | 415 |

五组并行读，每组只报"能给出触发输入"的缺陷。严重度 H/M/L。

---

## 一、`lexicon.py` 与 `verify_formulas.py`（15 条）

1. **H** `verify_formulas.py:132`：`return 0`——**它打印，但永远不会失败**。实测
   `python3 verify_formulas.py nlprep/out` 打印 `numbers lost: 1` / `commands lost: 2`
   （Norin 的 MATH175，`\sum_st_s\ell_h(u_s)=0\quad(1\le h\le i)` 展开后区间条件整段没了，
   `side_conditions` 是 `[]`），退出码仍是 0。上游没法拿它当门。
2. **H** `verify_formulas.py:92-99`：`cl = c.lower()`——命令名按小写比较，**字母根本不比**。
   `\Delta`/`\delta`、`\Gamma`/`\gamma`、`\Pi`/`\pi` 是不同的对象。实测
   `\Delta x` → `\delta x` 报"0 丢失"；`x=1` → `y=1` 也通过。docstring 里"有损改写无法满足的
   两条不变量"对大小写和字母不成立。
3. **H-M** `verify_formulas.py:34`：`CMD_RE = re.compile(r"\\([A-Za-z@]+)")` 只认控制词，
   **控制符号从不检查**（`\{ \} \% \& \, \; \| \_ \#`）。实测 `\{x\}` → `x` 报"0 丢失"：
   一个集合变成了它的元素。定界符是内容。
4. **M-H** `lexicon.py:336-343`（341 行 `self._arg(ctx)`）+ `398-401`（`_ident` 在还不知道参数是散文
   之前就记录）+ `data/latex_lexicon.json:101-102`（`hspace`、`tag` 在 `separator`）：
   **分隔符命令的参数被当数学解析**，于是标签/散文变成论文符号和并置问题。语料证据：
   - `out/arXiv-2610.02325v1` MATH99 `\tag{WPIC} Z_1(T;F):=...` → 符号 W,P,I,C，并置 `W · P`、`P · I`；
     MATH1209 `\tag{VII}` → `V · I`、`I · I`；提交的 `paper_lexicon.json` 里有
     `"W · P": {"reading": "label", "source": "llm"}`——**模型被问过标签字母的数学含义**，答案进了共享空间。
   - `out/arXiv-2412.10879v2` MATH826 `...\hspace{0.5cm}...` → 幻影符号 `c`,`m` 和并置 `"c · m"`
     （提交的读法是 "multiply"）。`\operatorname`/`\label` 走 `_raw_arg`（146-167）不受影响，
     所以问题在分支划分，不在表。
   （另外 `textup/textsl/textsf/texttt/textnormal` 在 `separator` 里但**不在 `arity`**，
   一旦有一个活到这一步，它的参数连消费都不会被消费，字母直接成为顶层因子。）
5. **M** `lexicon.py:409-415`（`if item["t"] == "break" and item["k"] == "colon":`）+
   `data:101`（`"colon"` 在 `separator`）：`:` 是 chars→colon，但 `\colon` 是 separator，
   所以最地道的写法 `f\colon A\to B` **什么都不声明**。实测：`f\colon A\to B` + `f(x)=0` →
   并置 `f (…` 读法 None（仍 open）；写成 `f: A\to B` 则是 `apply`、`source=arrow_decl:F1`。
   自测（752 行）只用了裸 `:`，所以测不到。当前 4 个语料没有这种写法，属结构缺陷。
6. **M** `lexicon.py:530-544`（冲突写在 540-542）：**过期答案静默盖住论文自己已经确定的读法**，
   `conflict` 写进文件但从不打印。实测：第一轮 `p(x)=0` 答 `label`；第二轮加上 `p: A\to B`，
   读法仍是 `label`/`llm`，`conflict: "arrow_decl:F1 says apply"`，而
   `summary["settled_by_paper"]` = 0（报告说"论文定的：0"）。`merge_answers`（677-680）又拒绝改
   arrow_decl 条目——两条优先级规则互相矛盾。
7. **M** `verify_formulas.py:38-56`：`rewritten_names()` 给**任何** action 的已答名字发免死金牌，
   包括 `action: "allow"`（62 个全局里 48 个、291 条按篇里 218 条）以及全部 `L.FORMAT_CMDS`。
   "allow" 意思是"保留这条命令"，它必须出现。实测 `\End(A)` → `(A)` 报"0 丢失"。
   另外 `answers["papers"]` 不分 pid 合并，**一篇的答案会给所有篇的同名命令免死**。
8. **L-M** `verify_formulas.py:79-82`：数字从 `expanded` **加上每个 `text_slots[].raw`** 里数。实测
   `raw: x^2`、`expanded: x`、`slots: [{"raw":"2"}]` 通过——被删掉的指数只要在槽文本里活着就算保留。
9. **L** `verify_formulas.py:66`：`glob(run/*/formulas.json)` 只有一层，且没有"什么都没检查"的保护：
   指向一篇论文目录时打印 `papers=0 records=0`、四个 0、**exit 0**。`records=%d` 打印的是文件数
   （`out` → "records=4"，约 4 千条记录）。
10. **L** `verify_formulas.py:70`：`{r["id"]: r for r in recs}`——重复 id 静默折叠，被遮住的那条
    既不查孤儿也不查引用。
11. **L** `lexicon.py:131`（`return self.lex.csym.get(name, "literal")`）+ 380-383：**未知控制符号
    被猜成标识符**，永远不进 `unknown_commands`（它只收控制词；393 行注释还写着"报告它，不要猜"）。
    实测 `x\/y` → 符号 `x`、`\/`、`y` 和并置 `x · \/`、`\/ · y`。
12. **L** `lexicon.py:167`（`"".join(out)`）+ 349-354：算子名参数无分隔拼接、控制符号原样保留：
    `\operatorname{arg max}` → `argmax`，`\operatorname{arg\,max}` → `arg\,max`；
    两种拼法在 `operators` 和 `sig` 里折成同一个键。
13. **L** `lexicon.py:452-454` + 553：每个区间条件都被当成又一条"公式"追加，`summary["formulas"]`
    （打印成"formulas scanned"）每有一个区间条件就多算一条；`f.get("expanded") or ""` 让只有 `raw`
    的记录被当空公式扫描，且不报警。
14. **L** `lexicon.py:668-672` + 892：不存在的键算作"skipped"，而 judgements 路径把 `_skipped`
    整个丢掉。`construction_key` 一变，所有提交的判断会被丢弃，运行时仍打印 "written"；
    "未知键"与"已答过"不可分。
15. **L** `lexicon.py:300-304` + `data:110`（`"not"` 在 ignore）、`data:146`（`"!"`→postfix）：
    `\not` 与 `!` 被吞掉。真实语料 `out/quasimap` MATH549 `\xi_4 \not\in \mathfrak H_{4,4}`、
    MATH559 都判成普通 `\in`（因为关系不落盘，今天看不出）。

**读下来是干净的**：并置表的种类词表与 `_step` 产出的分类一致；`rule()` 里没有通配行遮住后面的
具体行（1-6 行一侧是 `*`，7-11 行只认 ident 在左）；`commands` 的每个类别都被 `_step` 处理；
`commands` 里没有重名（否则 `Lexicon.__init__` 会抛）；`\left|…\right|`、`\right.`、`\left.`、
花括号透明、`\frac12` 的数字拆分、`\operatorname*` 行为都正确；`lexicon --self-test` 通过。


## 二、`roles.py`（15 条；1、2 是数据销毁级）

1. **H** `:544-547`（`data = index.get(paper or "")`；`if data is None: dropped...`）+
   `:592-603`（无条件 `doc["items"] = kept`）+ `:604-611`（`report_path` 才写报告）+
   `:507-511`（只索引 `run_dir/<paper>/`）：**`--reanchor` 会把"这篇没有输出"当成"答案过期"，
   把整篇的答案删掉**，而且报告是可选的。实测（只读 dry run）：
   `python3 nlprep/scripts/roles.py --reanchor --run nlprep/out --dry-run` →
   `answers: 125 | kept as they were: 35 | re-anchored: 0 | dropped: 90`，
   理由全是 "no formulas.json/sentences.jsonl for this paper"。把 `--run` 指错（`out/`、
   `out/quasimap`）而不加 `--dry-run`，库就被改写成只剩 35 条人答，**90 条没了**，
   而且只打印前 5 条。`--dry-run --report X` 也不写报告。
2. **H** `:236-238`（`if paper and item.get("paper") and item["paper"] != paper`）+
   `:245-249`（`stored` 非空才比对）：**没有 `paper`/`formula` 字段的答案会套到任何一篇上**。
   仓库里的运行内答案文件正是这种（`out/quasimap/judgements_roles.json`：93 条，只有
   `fid`/`answer`/`introducer`/`source`）。实测：
   `roles.py out/Norin_Antipodal-2/... --merge-answers out/quasimap/judgements_roles.json`
   按"碰巧同号"应用了 10 条到 Norin、0 条被拒、无警告：quasimap 的 MATH16 `constraint`
   落到 Norin 的 MATH16（`2\le n\le6`，本应是 proposition）；MATH146/249/260（role 是 term）
   被改成 constraint。同一批文件也绕过了 39c06e1 的 `formula` 守卫。
3. **M-H** `:250-252`（`if only_unset and fid in roles ...`）+ `:253`：`roles` 只按 `fid` 做键，
   **多篇答案集会静默丢答案**。实测 `apply_answers({}, data/judgements_roles.json items)` →
   应用 120 条、**静默跳过 5 条**：MATH15/121/198/804/805 各自被两篇答过
   （MATH804：0708.2512 的 `m=1` 是 constraint，2206.12386 的 `E_\varepsilon=...` 是 proposition）。
   `only_unset` 时先到先得，不设时后到覆盖；没有重复报告。自测 `:411-413` 反而**祝福**了这条路径。
4. **M** `:731-741`（`was = ... (v.get("formula") or "")`；`if was and now and was != now`）：
   仓库里 4 个 `out/*/roles.json` 的 `formula` 字段全是 0 条（0/35、0/38、0/18、0/93），
   所以这个"沿用旧答案前先比对"的守卫**永远不会生效**。上游改了文本、id 没变时，旧的 `final`
   被保留，`pending`（`:787-788`）又把这条候选当成"已答"，于是问题也不导出。
5. **M** `:102-104`（`STIPULATES_RE = ... \s*[.,;:]?\s*$`）+ `:109-119` + `:128`：
   `defined_here` 是整句正则、全有或全无，**大部分"赋值式定义"的公式仍然会变成候选**。
   实测：`We put MATH1504, MATH1505, MATH1506, and MATH1513.` → `set()`（牛津逗号）；
   `We put MATH1, and MATH2.` → `set()`；`Define MATH76 and MATH77, with MATH78.` → `set()`。
   当前运行里有 20 个候选的 id 就紧跟在 put/set/write/define 之后（Norin 的
   MATH39/52/76/121/200/202；quasimap 14 个），而 86-115 行说这类"绝不能成为候选"。
   冻结数据里 Norin MATH76 就是 `Define ...` 的宾语、已经被问过；1512.07573 的 MATH1205
   来自 `Put <<MATH1205>> (...)`。
6. **L-M** `:54-55`（`re.search(r"(?<![\w])%s(?!\d)" % ...)`）+ `:58-62` + `:65-71`：
   `_find` 没有左边界，`mark_sentence` 找不到时**原样返回、不打标记**。真实句子里有
   `AFMATH207AFMATH208`（`out/arXiv-2412.10879v2` s146）和 `theoryREF30`（`out/quasimap` s90）。
   处在那里的候选，导出项的 `sentence`/`window` 里没有 `<<...>>`，`preceding_words` 返回 `[]`
   → group 变成 "(start) | <symbol>"。今天只有"不在任何句子列表里"的 id 会中，尚未影响候选。
7. **L-M** `:158`（`order = {s["sid"]: k for k, s in enumerate(sentences)}`）+ `:160`
   （`k = order.get(sent["sid"], 0)`）：sid→下标映射会把重复 sid 折叠，**公式自己那句可能不在窗口里**。
   实测：`sentences.jsonl` 里 `s1` 出现两次（候选在第一条、另一条 `s1` 在最后）→
   `window == ['Note MATH3.', 'Then MATH3.']`，目标句缺失且没标记，而 `item["sentence"]` 是有标记的。
   `0` 这个默认值还把"sid 根本不存在"藏起来。
8. **M** `:306-465` 自测**测不到窗口、导出、定义排除**。实测用 monkeypatch：
   `anchor_window = lambda *a, **k: []` → 仍 rc 0；`defined_here = lambda t: set()` → 仍 rc 0；
   调用计数显示 `export_todo`、`reanchor`、`_run_index`、`skeleton`、`_target_at_marker`
   **从未被调用**。空转的检查：`:385-388`（相同构造同 group）对任何忽略 fid 的键都通过
   （只有常数 `group_key` 会被 `:346` 的 with/that 子串检查抓住）；`:398-401`
   （"论文是条目的一部分"）读的是 `:172` 刚写进去的字面量 `"paper": paper`，不可能失败。
9. **L-M** `:640-646` + `:663`（`return 1 if bad else 0`）：`check_answers` 对**从没比对过的答案**
   退出 0。实测 `--check-answers out/*/formulas.json` → `answers 125 | identical 35 | mismatched 0 |
   papers without a table 90`，rc 0。自测 `:438-456` 只喂了有表的那种。
10. **L** `:250` 的 `only_unset` 会覆盖冻结的 `unsure`（只看 `final`）。实测
    `{"MATH5":{"final":None,"unsure":True}}` + 一个 `proposition` 答案 → applied 1、final 变成
    proposition。自测 `:374-375` 只覆盖 `final` 那条。
11. **L** `:129-138`、`:187-189`、`:248-252`：重复答案/重复条目静默通过。实测
    `formulas: ["MATH2","MATH2"]` → 两条同 fid 的条目，`blocks` 里列两次；合并文件里同 fid 两条
    都会应用，先/后取决于 flag，不报冲突。
12. **L** `:78-83`（key = 前两个词 + `top_relation.symbol`）+ `:289-294`：group 键会把不相关的公式
    并到一起，冲突报告因此不可靠。Norin 候选里的真实碰撞：`and put | =` 覆盖
    MATH39(s49)、MATH121(s106)、MATH202(s154)；`choose | ≥` 覆盖 MATH38 与 MATH128；
    `_find` 定位不到的 id 全落在 `(start) | <symbol>`。于是**假冲突**出现，真冲突也定位不到。
13. **L-M** `:236-238`、`:714-718`、`:752`（`os.path.exists(judgements)`）、`:755`
    （`_skipped` 被丢弃）、`:758`（`if applied:` 才打印）：paper 键可能是错的或空的，被跳过的答案
    不报告。实测模块 docstring 里自己那条命令
    `roles.py out/formulas.json out/sentences.jsonl` 得到 paper="out" → 125 条全部 skipped
    （applied 0、skipped 125），一句话都不打。`--paper-id ""` 让守卫失效；
    `--judgements` 路径拼错则静默忽略。
14. **L** `:592-597` 只更新 `meta["items"]`；提交的数据里 items=125，而 `meta.papers` 求和是 145、
    `meta.answers` 说 98+47=145。`:560-563` 在 `target == fid` 时直接保留、不检查 `<<...>>` 里的 id；
    `_target_at_marker`（`:492-501`）只用序号。提交的 125 条里**有 7 条的标记 ≠ fid**
    （2206.12386 的 MATH804/805/687/688/286/287、2307.14871 的 MATH198）；`--check-answers`
    从不读 `sentence`。
15. **L** 类型假设不一致：`:133`（`f.get("expanded") or f.get("text")`）放过了只有 `text` 的记录，
    接着 `:178` 的 `shape(f["expanded"])` KeyError；`:514`、`:720-723` 假定 formulas.json 是 list，
    而 `check_answers`（`:632-635`）与 `ask_roles`（`:49-50`）接受 dict 形状。

**这一组的结论**：真正没被审过的部分里，最实的是 **5（定义句识别不全，20 个不该问的候选被问了）**、
**6/7（句子定位与窗口）**、**8（自测测不到关键路径）**、**11/12（重复与分组的假冲突）**；
但**最该先修的是 1 和 2**——它们能一次毁掉 90 条答案。


## 三、`GTED/`（17 条）

1. **H** `src/opter.py:86-104 + 229-239`：**抽取失败的树拿满分**。`build_tree([])` 返回单个
   `"theorem"` 节点；90 行的空树保护只跳过占位符那几遍，于是两棵这样的树得到
   `ted=0, size=1, ted_similarity=1.0, subtree_jaccard=1.0`（执行 `OPTBuilder.build([], None, ...)`
   复现）。触发：hover 没取到区间（片段里有 Lean 错误、服务死了、诊断超时）。
   未处理的标签/预测对被计成"相同"且满分。
2. **H** `utils.py:219-220` vs `evaluator.py:20,757`：**写进去的分和读出来的分不是同一个**。
   写到 `test_files/{benchmark}/ted/result.json` 的 `ted_similarity`；`TreeSimilarer` 读的是
   `experiment/{benchmark}/gted/result.json` 的 `subitem["gted"]`。触发 `python main.py`
   （`evaluation_benchmark("minif2f")`）：新的 TED 结果被丢掉，`accuracy.json` 从仓库里那份旧文件
   重算（它只有 `gted`、没有 `ted_similarity`；`test_files/` 不存在、也没有 `experiment/*/ted/`）。
   换新 benchmark → 全量算完之后 FileNotFoundError；把路径修对 → KeyError "gted"。
   仓库里 `accuracy.json` 有 1002 个阈值、从 0.754 起，而当前循环写 1001 个、从 0.0 起——**不是同一版本的产物**。
3. **H** `src/verifier.py:160-168` + `evaluator.py:401-404, 662`：**任何验证失败都静默变成"不同"**。
   裸 `except:` 返回 `{"pass": False, "system_errors": traceback}`，没有 `"errors"`；
   消费方用 `outputs.get("pass") is True` → 指标记成 "different"。`pass = not result["errors"]`
   还忽略 `sorries`，而更严格的 `result["complete"]`（161 行）**没有任何地方读**。
   触发：`~/.elan/bin/lake` 不存在（已验证）、`../ATLAS/src/repl` 不存在（已验证全仓库没有）、
   300s 超时、repl 打出非 JSON。结果：`accuracy.json` 照常写出，失败步骤不可见。
4. **H** `utils.py:11-12`、`src/verifier.py:21-23`、`evaluator.py:733`：**写死本机路径**
   （`~/.elan/bin/lean`、`../ATLAS/src/repl`、`../Models/…internlm2-math-plus-20b`）。
   本机验证：`~/.elan` 下没有 `bin/`，全仓库没有 `ATLAS`，没有 `Models`。
   `hover.py:69-74` 捕获后从 worker 线程 `sys.exit(1)`，还打印错误诊断（"ensure 'lean' is in PATH"）；
   验证器路径退化成第 3 条。
5. **H** `src/parser.py:60-64`：**任何不是字面 `theorem` 的声明都 IndexError**。
   `find("theorem")` → -1 → `formal_statement[-1:]`（一个字符）→ `split_theorem_content[1]`。
   实测 `"lemma foo : True"` 与 `"example : True := trivial"` 都抛。触发：lemma/example 的 FL，
   或 "theorem" 只出现在注释里。
6. **H** `src/opter.py:65-80`：`placeholders = " _" * (num_children - 1)` 对 0/1 个子节点是空串，
   接着的正则把 `…_ <text> :` 折成 `_ :`，80 行 `replace("_:", ":")` 再加重。实测
   `"x _ y : α"` → `"x : α"`、`"f _ _ : α"` → `"f : α"`、`"_: _"` → `": _"`。
   任何含 `_` 和 `:` 且 ≤1 个子节点的节点都会**静默丢子树文本** → TED/Jaccard 假差异。
7. **M** `src/hover.py:184-186, 212-214, 383`：超时只警告然后崩。`process_range_contents` 可返回 `[]`，
   接着 `process_results[-1]` IndexError（`HoverRewriter().rewrite([])` 复现）。触发：Mathlib 45 秒内
   没加载完、didChange 15 秒没应答（10 个 worker 抢 Mathlib）。
8. **M** `src/hover.py:333-339`：失败的片段变成 `None`（`except Exception: pass`），`utils.py:162`
   随后 `HoverProcessor.process(None)` → `TypeError: 'NoneType' is not iterable`。
   触发：205 条批次里一个 worker 抛错——整批在所有 Lean 工作之后崩，且不记哪条失败。
9. **M** 扁平化后的子问题下标不一致：`evaluator.py:391-397` 每个子问题建一条语句，但 402-404 写
   `data[index]["sub_questions"][0]`；`utils.py:217-219` 用 `data[index]`；`evaluator.py:329`
   用 `data[total_groups]`；`evaluator.py:636` 按子问题过滤、656 按条目过滤。仓库数据每项正好 1 个
   子问题（205/205、93/93），所以是潜在的；一旦 ≥2 个子问题 → 写错条目、`data[index]` IndexError、
   `summary()` 静默只算一部分。
10. **M** `evaluator.py:243-244, 266-272, 80-84, 288`：**多数票可以静默产出全零指标**。
    `api_key="sk-xxx"` + `except: return "null"` → 每次调用都失败 → 20 轮后任务被丢弃 →
    每个 `vote_i.json` 是 `[]` → `min_len = 0` → `majority_vote.json = []` → 没有 `majority_vote`
    键 → `summary` 总数为 0 → `accuracy` 写成零。`min_len` 还会静默截断；文件长度不等时，
    322-331 的 16 条分组会把不同问题的票配到一起。
11. **M** `src/verifier.py:58-69, 105-116, 118-119`：**无界等待**。`get()` 先把任务从
    `waiting_list` 移除再验证，`get_request_outputs` 无限循环且没有超时；worker 死掉（OOM /
    `memory_limit`）或 `close()` 时还有在途工作（`p.join()` 不返回）→ 整个评估挂死。
12. **M** `evaluator.py:161-169`：Typechecker 把每个 `typecheck` 都写成 "same" 再算 accuracy
    （仓库数据上 recall 1.0、precision 0.59）——**写了一个从没算过的指标**，`main.py:48` 会调它。
13. **M-L** `src/parser.py:75-93`：括号不平衡时静默截断，循环结束时 `temp` 没被消费、没有 else/raise。
    实测 `"theorem foo (h : P) (k : Q : R"` → `"theorem foo (h : P) "`（结论没了）。
    也可能是合法 Lean 里字符串带括号（`theorem foo : "(" = "(" := by sorry`）。
14. **L-M** `evaluator.py:67-72`：`print(final_best_element)` 就返回 None；`bleuer`/`treesimilarer`
    都不接。**选中的阈值从不落盘**（`accuracy.json` 里 1001 个候选、没有赢家），报出来的数字
    无法从产物复现。
15. **L-M** `evaluator.py:589-604, 707-709`：`[[o.text for o in response.outputs] …]` 可以是 `[]` →
    708 行 `response[0]` IndexError；代码块被拒时文本仍是 `"null"`，708 把它当证明追加
    （`:= by \nnull`）→ Lean 报错 → 静默 "different"。
16. **L** `src/verifier.py:143, 188-195, 228-231`：重试循环是死的（`system_messages` 置成 `""`
    从不填，traceback 进了 `system_errors`），"failed to create thread"/bad_alloc 永不重试、
    变成永久假阴性；`killall repl --older-than=…` 是**按进程名全机杀**（会打断别的验证器/notebook），
    输出还被忽略，没有 killall 的机器上静默无效。
17. **L** `main.py:12` 与 `utils.py:81`：`re.sub(r"\n+","\n",header).replace("import Mathlib\n","")`
    把 `import Mathlib.Tactic` 变成 `import .Tactic`（仓库里的头文件 0 例，任何子模块导入都会中），
    产出坏片段并喂给第 1/7 条。`utils.py:81` 的裸 `except:` 把所有校验/解析缺陷都报成
    `json_error`，还吞掉 KeyboardInterrupt。

**没有一个文件是干净的**；`main.py` 自己的缺陷是第 17 条与第 2 条背后的
`evaluation_benchmark` 顺序问题。


## 四、`dsr/`（17 条）

1. **H** `utils.py:110-130` `check_compile_status`：`except: return True, None, []`（129-130）包住
   `result["response"]["messages"]`。Kimina 超时（response 为 null）或字段改名 → 判成"能编译"；
   `repairer.py:697-703` 据此写 `Compile="Originally True"` 并返回，本地/全局修复把一个**验证超时的候选**
   当成成功（569-577）。同一个函数在 `evaluator.py:26-27` 却返回 False——两处不一致，且没有"基础设施失败"计数。
2. **H** `evaluator.py:87-100, 146-152` `parse_llm_labels`：一个 `\box{Perfectly match}` → labels 只有
   `["A"]` → `sugeno_integral` 1.0 → `is_pass` True（alpha 0.6），其余条件对根本没审。没有"标签数 =
   条件对数"的检查。反过来，无法识别的 box 文本映射成 "C"（硬失败），所以解析失败与真实重大不一致不可区分。
3. **H** `decomposer.py:18-30`：条件正则只认 `^\d+\.\s+`；提示词自己的示例用的是项目符号/缩进
   （`config_prompt.py:57-70`）→ `conditions=[]` → `["No conditions"]`（25 行），**前提全被静默丢掉**，
   与"本来就没有前提"不可分；一个没有假设的定理也能编译、也能被判成匹配。结论正则
   `-\s*(.*)`（DOTALL）取全文第一个连字符：`**Conclusion:**\nThe answer is $x - y$.` 得到 `y$.`（左操作数丢失）。
4. **H** `main.py:95-96` 少一个逗号：`"prime"` 与 `"fate_x"` 拼成 `"primefate_x"`，
   `fate_x` 与 `prime` 两条路径**从不运行**；`data_infomal_stmt_key` 只保护第一次读，
   `read_jsonl` 的 `FileNotFoundError` 会在 `fate_h`/`fate_m` 之前中止整轮。
5. **H** `repairer.py:19-23/42-48/113-114`：条件被**静默删除**。`_extract_components` 在"有
   `###Operator tree` 但没有 `###Lean4 code`"时返回 `""`；`_assemble_from_tree` 的
   `ValueError`（47-48）回退成 `""`（93-95）；`_construct_theorem` 的 `if code:`（113）不写、不记日志，
   而 `updated_raw_list`/`fl_conditions` 仍列着它 → 得到一个更弱的定理，能编译、能判"Perfectly match"，
   且 `fl_conditions` 与实际语句不再对应（后续按组件检索会错）。
6. **M-H** `repairer.py:705-746`：`while True`（710）没有轮数上限；`partial_success` 时
   `node_retry_counts.clear()`（572）把唯一的"节点耗尽"出口（723）清掉，而
   `is_partial`（562-567）在 `formal_statement.find(sub_code)`（514）返回 -1 时会**误判为 true**。
   没有每条目的尝试上限 → 两个组件互相 ping-pong 时可以无限调用 LLM/编译。
7. **M-H** `repairer.py:754-774` 续跑：`if item.get("Compile") is not None: skip`（772）——
   跑过一轮后每条都有 `Compile`（True/False/"Originally True"），续跑**永久跳过失败条目**、从不重试，
   也没有最终汇总；续跑文件损坏时被吞掉并覆盖（754-762）。
8. **M** `utils.py:120` 只保留 `pos.column`、丢掉 `pos.line`；`repairer.py:205` 与 `268` 把
   行内列号与整串偏移比较（`theorem test ...` 拼接后的字符串），任何含换行的组件都会**定位到错误的组件**
   （199-201 在 find==-1 时还编造 `start_index`）。
9. **M** `repairer.py:42-43` `_assemble_from_tree`：`if "<SLOT>" not in template: return template`——
   子节点被静默丢弃（如 `{"formal_content":"Continuous f","children":[...]}`）。
10. **M** `repairer.py:631-694` 全局修复：缺 `**Corrected Formal Statement:**` 标记时 `else: pass`
    （645-646）静默沿用上一个候选；`is_lucky_equal`（673）在接受"错误数相同"的候选时有一半概率
    通过，日志写 "PARTIAL SUCCESS ... accepted by chance" 并覆盖 `formal_statement`（677-679）→
    **同一输入两次运行结果不同**，且可能更差。
11. **M** `repairer.py:737-741`：本地 COMPLETE SUCCESS 之后清空 `error_message`/`all_error_messages`，
    却仍执行"Mandatory"全局修复，提示里的 `**Error Message:** []` 是空的；一个能编译的候选会替换
    已通过验证的语句（656），而 `Compile` 仍是 "True"。
12. **M** 哨兵值被当成内容：`utils.py:158` `[LLM ERROR]`、`utils.py:70` `No Lean code block found.\n{text}`、
    `utils.py:83`、`decomposer.py:55-56` `[DECOMPOSITION ERROR]`；`structurer.py:25-36` 不跳过它，
    把哨兵**翻译成 Lean 的条件/结论**。文件看起来完整，也没有失败计数。
13. **M-L** `utils.py:53-85`：`matches[-1]` 只留最后一个代码块（回答里两个块时丢掉 `import Mathlib` 头，
    `evaluator.py:228-230`）；`extract_code` 的回退（64-68）在行首是 theorem/import 时把整段含说明文字
    当代码存；`extract_code_opt`（75-85）没有回退，缺任一标记就整段变成哨兵。而
    `config_prompt.py:111-114` 从未规定这两个标记——`Splicer`/`Repairer`/`extract_code_opt` 解析的契约没写。
14. **M-L** `main.py:84/89`：修复入口用模块级 `num_to_generate`，它只在
    `if __name__ == "__main__":` 里赋值 → 被 import 时 `NameError`；且取 4 时 115-117 的 `continue`
    让两个修复函数与 `global_repair_turns=4` **不可达**。
15. **L** `utils.py:38-50` `data_infomal_stmt_key` 只看 `data[0]`；三个候选键都不存在时
    `informal_statement_key` 未绑定 → `UnboundLocalError`；裸 `except` 把坏 JSON 静默降级成 `.jsonl`。
16. **L** `config_model.py:66-67, 82-83`：`{informal_statement_content}` 与
    "Think before you provide the lean statement." 之间缺 `"\n"`，语句与指令粘连（goedel_8b/32b）。
17. **L** `repairer.py:169`：else 分支缺 f 前缀（`"LeanRepair_{benchmark}_{model_name}"`），只影响 logger 名。

**没有发现**：跨条目的共享可变状态（修复计数器每轮/每条重建；`_MODEL_CONFIGS_RAW` 先拷贝再改）、
`generate_batch` 的顺序对齐（dict 迭代即提交顺序）——这两处是干净的。

## 五、`scripts/`（12 条）

1. **H** `fill_failures.py:25` + `download.py:116`：**所有**失败原因（429/403 耗尽、120s 超时、解压错误、
   磁盘错误——`download.py:169` 不记错误码）都被写成 `"arxiv source unavailable (e-print 404)"`；
   而它建出的 `meta.json` 让 `download.py:116`（`if not os.path.exists(.../meta.json)`）**永远跳过**这篇。
   一次瞬时 503 就变成一篇永久排除、原因还是假的、无法恢复的论文。
2. **H** `fill_failures.py:27`：`json.dump(meta, open(<final>/meta.json,"w"))` 在**最终路径**上非原子
   （`download.py` 用 `.part`+rename）。中断留下截断 JSON，而那正是 `download.py:116` 信任"完整"的路径；
   `make_index.py:17`/`check.py:9` 的 `json.load` 无保护 → 一个坏文件中止整个索引构建和整个检查。
3. **H** `harvest.py:62`（`with open(out_path, "w")`）：`works.jsonl` 逐期刊**原地截断**写入；
   `get()` 重试 5 次后抛异常且无 handler。一次 OpenAlex 500 中途失败 → 只剩前 N 个期刊、
   上一版文件已被毁、`harvest_summary.json`（107）永远不写。没有 tmp+rename、没有检查点。
4. **H** `download.py:116` 与目录状态：`newarticle` 里 **0 个** `meta.json`（真正的索引是仓库根的
   `meta.jsonl`，这些脚本都不读），所以 `todo` = 全部 5,640 个 id，每个成功都 `rmtree(jdir)`+rename
   （153-155）→ **重跑一次就把 5,616 个目录全部删掉重解压**。另外 `make_index.py:39`
   `fieldnames=list(rows[0].keys())` 在 0 行时抛 IndexError，而不是写表头。
5. **M-H** `download.py:192-193`：`failures.txt` 原地 `"w"` 打开、无 try/finally；`fails` 只覆盖本轮
   `todo` → `download.py 50`（118 行）会**擦掉其他所有待处理论文的失败记录**；中断则留下空文件或
   上一轮的旧列表，而 `fill_failures` 会照它去改错的 id。证据：26 个 id 既没有目录也没有任何失败记录。
6. **M** `download.py:73, 82`：成功靠字节嗅探——坏 gzip → `raw = b""`（60）→ 73 行把**仍是 gzip 的字节**
   当 `main.tex` 存；HTML/反爬/非 tar 载荷 → 82 行当 `main.tex` 存。两种都会让
   `tex=["main.tex"]` → `has_tex` True（158）、计入成功、永不重试。
7. **M** `make_index.py:9-19`（与 `check.py:5`）：`.part` 目录里有完整的 `meta.json`（151 行写入、
   155 行才 rename），只在 except 分支清理（171），SIGKILL/KeyboardInterrupt 会留下
   `<id>.part` → 产生与真实 `arxiv_id` 重复的**幻影行**；根扫描还把
   `newarticle/format_survey` 与 `newarticle/prep` 当成论文。
8. **M** `check.py` **不会失败**：直线打印、永远 exit 0、`bad[:20]` 截断且不落盘；
   9-11 行 `if not m["tex_files"]: continue` 恰好跳过 `fill_failures` 那些论文，
   所以全失败语料会打印 `papers_with_tex=0 no_documentclass=0`。9 行的无保护 `json.load`
   是唯一会报错的路径，而那时它什么也不报。
9. **M** 写死 `~/gted`：`download.py:4`、`make_index.py:4/37`、`check.py:3`、`fill_failures.py:4`，
   而 `works.jsonl` 是相对 `WORK` 的（`download.py:6`、`harvest.py:59`、`fill_failures.py:7`）。
   换个检出位置或用户 → 读 A 处的 id、往 `~/gted/newarticle` 下载；`download.py:110`
   `makedirs(OUT, exist_ok=True)` 会**静默造出一个空语料**而不是报错。
10. **M** `make_index.py:37-39/51-52`：写的是 `~/gted/newarticle_index.csv`，**从不写**
    `newarticle/manifest.tsv`（仓库里根本不存在）；`"w"` 截断非原子，短 CSV 看起来也完整；
    不记行数；`missing`（26 个 id）只打印前 20 个 → 清单不完整对消费者不可见。
11. **L-M** `harvest.py:74-76`：去重按 `w["id"]`，但 `cnt+=1` 在检查前、`arx+=1` 在检查后 →
    每期刊计数含重复、`with_arxiv` 不含；交叉列出的论文只写在第一个期刊下。
    `download.py:142`/`fill_failures.py:22` 把 `journals` 建成 list 期待重复，实测 0 个 id 有 >1 条记录，
    所以它永远是长度 1。
12. **L** `fill_failures.py:15` `by_id[aid][0]`：`failures.txt` 过期或异常串多行（`download.py:169`
    写 `%s`，193 行按行拼）→ KeyError 中止整个填充；`harvest.py:107` 在不关闭的 handle 上 dump；
    `harvest.py:95` 死代码 `cursor = None`、99-100 的 `page > 50` 把每期刊静默截断在 1 万条；
    `make_index.py:26` 作者名为 null 时 `"; ".join` TypeError（当前 0 例，潜在）；
    `download.py:154-155` 先 rmtree 再 rename 是两步非原子切换。

**结论**：这 5 个文件没有一个是干净的；`check.py` 最主要的缺陷是**它不会失败**。

---

## 汇总

五组共 **69 条**（`lexicon`/`verify_formulas` 15、`roles` 15、`GTED` 17、`dsr` 17、`scripts` 12，
其中若干条同源）。按"会不会毁掉数据或让错误结果看起来正常"排前八：

| # | 位置 | 后果 |
|--:|:--|:--|
| 1 | `roles.py --reanchor`（本报告二.1） | `--run` 指错就删掉 90/125 条答案并写回文件；实测 dry run 复现 |
| 2 | `roles.py` 无 paper/formula 的答案（二.2） | 按碰巧同号套到别的论文：quasimap 的答案改掉了 Norin 的 term |
| 3 | `scripts/fill_failures.py:25` + `download.py:116` | 一次瞬时 503 被写成"e-print 404"并**永久跳过**该论文 |
| 4 | `dsr/utils.py:129` | 编译验证超时被当成"能编译"，修好的候选其实是坏的 |
| 5 | `GTED/src/opter.py:86-104` | 抽取失败的两棵树互相判 1.0（TED 满分） |
| 6 | `GTED/utils.py:219` vs `evaluator.py:757` | 写进去的 TED 分从不被读，accuracy 从旧文件重算 |
| 7 | `verify_formulas.py:132` | 检查器永远 exit 0；实测它已经在 `out/` 上报出 1 个数字、2 个命令丢失 |
| 8 | `lexicon.py:341` + `data:101` | `\tag{WPIC}`、`\hspace{0.5cm}` 的参数被当数学，标签字母进了符号表，还被问过读法 |

**共同模式**：失败被当成"没有"/"不同"/"能编译"，于是错误的结果看起来像正常结果。
在这四个区域里，"检查不会失败"出现了三次（`check.py`、`verify_formulas.py`、
`roles.py --self-test`），"写的东西没人读"出现了两次（GTED 的 TED、roles 的 `formula`）。

**这轮没改任何代码**；下一步按上表顺序修，每条仍走"探针跑红 → 改 → 验收 → 提交"。
