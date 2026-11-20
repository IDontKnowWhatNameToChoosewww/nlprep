# 读代码的记录

三次读：第一次读从未读过的文件，第二次核对第一次的结论，第三次读“读完之后才写进去”的行。只记录，出问题的都在 `AUDIT.md` 或已修。


---

## 第一部分：第一次通读（42 条）


2026-11-17。范围是仓库里**从未逐行读过**的代码，只读、不改：

| 区域 | 文件 | 行数 |
|:--|:--|--:|
| 管线 | `lexicon.py`、`verify_formulas.py`、`roles.py`（此前只读过一半） | 1,888 |
| 语料维护 | `scripts/`（5 个文件） | 415 |

**范围**：只算本仓库跟踪的文件（`git ls-files`）。`GTED/`、`dsr/`、`DepCCG/`、`SPRING/`
是并排放置的**另外几个 git 仓库**，`.gitignore` 里写明了，不是本项目的代码——第一版误读进来
（34 条），已移除。

三组并行读，每组只报"能给出触发输入"的缺陷。严重度 H/M/L。

> 2026-11-17 由**第二部分**逐条复核（复核时含 `GTED/`、`dsr/` 共 76 条：43 条按原样成立、33 条机制成立但触发条件/数字/严重度要改、0 条凭空；其中 34 条属于那两个项目，已随范围修正移除，剩 42 条）。**下面已按复核改正事实错误**。

**已经修掉的批次**（按第二部分的顺序）：

| 批次 | 内容 | 提交 |
|:--|:--|:--|
| 1 | `scripts/` 的语料销毁链（下载跳过依据、CSV 与检查的退出码、失败记录合并） | `e27f3a4` |
| 2 | `roles.py --reanchor`（缺表算未核对、rc 2、报告、meta、7 条标记）与 `--check-answers` 变成门 | `40037c9` |
| 3 | `verify_formulas.py` 从"永远 0"变成门（并入 `side_conditions`、大小写、控制符号、`allow` 不再免死、重复 id） | `ce0984c` |
| 5 | `roles.py` 答案核对（无 paper 不套用、无 formula 不比、`unsure` 不被覆盖、重复答案、形状、少表报错）＋一次性迁移 | `0249b48`、`3410d70` |
| 6 | `lexicon.py` 分支划分（`\tag`/`\hspace` 的参数不再按数学解析、`\colon` 声明、`\intertext`） | `721c78a` |
| 8 | `lexicon.py` 答案优先级（论文自己的声明赢过旧答案，覆盖可见）与未知构造键可见 | `a1c3487` |
| 11 | `scripts/` 原子写（`meta.json`、`works.jsonl`、失败记录）、id 过期跳过、路径不再写死 `~/gted` | `529d6da` |

| 11 尾巴 | `lexicon`：未知控制符号进"报告"名单、`\not` 否定后一个关系、`!` 是后缀、区间条件不再算公式；`roles`：定义句的列表容忍逗号/and/with、重复 sid 定位、分组键带上下文 | `be669ba` |

**还剩**：批次 4、7–10 属于 `GTED/`、`dsr/`（不是本仓库）；本仓库里还剩 `三.1`（fill_failures 的
"404"）和 `二.6`（`_find` 左边界）。2026-11-20 复核后三条的修法如下，**按顺序做**。

#### 还剩 1：`三.1` fill_failures 写假"404"——**已修（2026-11-20，`d1a2b3c` 之后）**

`scripts/failures.txt`（11-17 写入）有 5 行，原因都是 `[Errno 32] Broken pipe`（一次性网络错误）：
`1207.4224`、`1302.3320`、`1310.1136`、`1401.3309`、`1404.6516`。这 5 篇**现在都已下好源码**
（例：`1207.4224` 的 `meta.json` 是 `has_tex: True`、`tex_files: ['CalegariGeraghty.tex']`）。
此时跑一次 `fill_failures.py`，会把这 5 篇好论文的 `meta.json` 改写成 `has_tex: false`，
原因一律写成 `"arxiv source unavailable (e-print 404)"`（`fill_failures.py:39` 写死）。

REVIEW 原说的"永久跳过"**已不成立**：批次 1（`e27f3a4`）后 `download.py:133-135` 按目录里有没有 tex
决定是否下载，不再看 `meta.json`。剩下的是**写错原因**和**改坏已下好的论文**。而且这些 id 已下好、
不会再进下载列表，`download.py:227-232` 合并失败记录时只去掉"本轮成功"的 id，永远清不掉它们。

| # | 修法 | 位置 |
|--:|:--|:--|
| 1 | 目录里已有 tex（`find_tex`）就不动，计为"过期的失败行"并报告数量 | `fill_failures.py:26-29` |
| 2 | 原因照实写：`failures.txt` 第二列已记了错误原因。只有 HTTP 404 写"e-print 404"；其余（Broken pipe、超时、`failed after 5 tries`）写 `download failed: <原因>` 并带 `retry: true` | `fill_failures.py:39` |
| 3 | 合并失败记录时，除了本轮成功的 id，也去掉目录里已有 tex 的 id | `download.py:227-232` |

**探针**（全在 `/tmp`）：假 `works.jsonl` + `failures.txt`，含三种 id——已有 tex 的、真 404 的、
Broken pipe 的；修后分别是"不动"、"写 404"、"写成可重试"。修好后对现在的 `failures.txt` 跑，
应报告"跳过 5 条"，5 篇的 `meta.json` 逐字节不变。

#### 还剩 2：`二.6` `_find` 左边界——**已修（2026-11-20）**

数字先更正：`/tmp/d11` 那批产物（14:09，`\ensuremath` 修复 `f360436` 之前）里有 825 处"占位符粘在
前一个词上"，那是旧缺陷的副作用，不能用。**当前 HEAD 上 21 篇只有 12 处**：1912.05938 有 8 处
`CYMATH1729`（原文是 `CY$_3$`）、2410.11622 2 处、1607.08880 1 处 `O _ZMATH87`、2206.12386 1 处。

| # | 修法 | 位置 |
|--:|:--|:--|
| 1 | `_find` 的 `(?<![\w])` 改成 `(?<![0-9])`；右边界 `(?!\d)` 不变。不会误匹配：占位符一律是 `MATH`/`REF` 加数字，一个 id 不可能是另一个 id 的后缀，唯一要防的是前面紧接数字 | `roles.py:54-55` |
| 2 | `preceding_words` 里的 `\b(?:MATH\|REF)\d+\b` 去掉左边的 `\b`，否则 `CYMATH1729` 被当成一个词 `cymath` | `roles.py:69` |

**探针**：`_find("AFMATH207AFMATH208", "MATH207")` 能找到；`_find("MATH2071", "MATH207")` 返回 None；
`preceding_words("in a CYMATH1733 triangulated", "MATH1733")` 以 `["in", "a", "cy"]` 结尾。

原先"改边界风险大于收益、只记录不改"的判断**撤回**：按上面的分析风险很小。
另：`O _ZMATH87` 说明 1607.08880 有数学内容漏进正文，是另一个缺陷，单独查。

**修完记录（2026-11-20）**

| # | 修法 | 实测 |
|--:|:--|:--|
| 1 | `fill_failures.py`：目录里已有 tex（本地 `find_tex`）就不动，计为"过期的失败行"；原因照 `failures.txt` 第二列写——只有 404 写成 `e-print 404`，其余写成 `download failed: <原因>` 并带 `retry: true` | 假语料：有 tex 的**逐字节不变**、404 写成 404、Broken pipe 写成可重试；对真实 `failures.txt`（6 行，全是 Broken pipe）跑：**filled 0 of 6, skipped 6**，6 篇 `meta.json` 哈希不变 |
| 2 | `download.py` 合并失败记录时，`gone` 也包含"目录里已有 tex"的 id | 同上，失效行不再留下 |
| 3 | `roles._find`：`(?<![\w])` → `(?<![0-9])`，右边界不变；`preceding_words` 去掉左侧 `\b` | `_find("AFMATH207AFMATH208","MATH207")` 命中、`_find("MATH2071","MATH207")` 为 None、`preceding_words("in a CYMATH1733 triangulated","MATH1733")` 以 `["in","a","cy"]` 结尾 |

`probe_audit.py` 新增 6 条（3 条 `_find` + 3 条 fill_failures），现 **28 条**，全绿。

`fill_failures.py` 的 `find_tex` 改成脚本内的本地实现：`probe_b11` 的沙箱只拷贝这一个
文件，导入 `download` 会失败。

### 还剩 3：minif2f 多数投票（不在本仓库，未改）

代码在 `C:\Users\asus\Desktop\GTED\src\evaluator.py`；这份副本不是 git 仓库，里面也没有
`vote_*.json`。**本轮没有改它**：修法要动另一个项目，且其中"平票规则"仍是待拍板项（见下）。

#### 还剩 3：`三.10` minif2f 多数投票（GTED 项目，不在本仓库）

代码在 `C:\Users\asus\Desktop\GTED\src\evaluator.py`；这份副本**不是 git 仓库**，里面也**没有**
`vote_*.json`。按代码看，问题仍在：

| 位置 | 问题 |
|:--|:--|
| `generate_batch`（246-273 行） | 重试成功的结果**追加到列表末尾**，返回顺序 ≠ 数据顺序；重试 20 轮后直接 `break`，没答完的题悄悄丢掉；`generate` 用裸 `except` 吞所有异常，鉴权错误也只变成 `"null"` |
| `merge_json_files`（74-87 行） | 按下标交错合并，并用最短文件长度（`min_len`）截断 |
| `majority_voter`（313-332 行） | 每 16 条一组、按位置对应第几题；8 比 8 平票算成 `different` |

修法：

1. 每条投票带上题目下标（或 `(NL, back_translation)` 键），`generate_batch` 按下标回填，不再追加；
2. 聚合按键统计，不用 `merge_json_files` 交错；缺票要记数，超过阈值报错，不用截断掩盖；
3. `generate` 只对限流、超时这类可重试错误返回空；鉴权错误直接抛；
4. `summary` 在 `total == 0` 时报错，不写出全零结果；
5. **平票规则要明确写出来——待拍板**；
6. 用现存的 16 个投票文件重算。复核时算出 minif2f 应从 0.683 / 0.397 改为 **0.668 / 0.368**。
   **要不要更正已发表的数字——待拍板。**

先确认那份代码以哪个副本为准（Desktop 那份不是 git 仓库），再动手。

**顺序**：还剩 1（会改坏数据，一跑就触发）→ 还剩 2（改动小、有探针）→ 还剩 3（另一个项目，先定副本）。

---
---

### 一、`lexicon.py` 与 `verify_formulas.py`（15 条）

1. **H** `verify_formulas.py:132`：`return 0`——**它打印，但永远不会失败**。实测
   `python3 verify_formulas.py nlprep/out` 打印 `numbers lost: 1` / `commands lost: 2`，
   退出码仍是 0。注意那两条证据来自 `out/` 里**冻结的旧产物**（Norin MATH175）；
   当前代码会把那个区间条件放进 `side_conditions`，而检查只合并 `text_slots`，
   **照现在的代码这条会变成误报**——所以修法是先合并 `side_conditions` 再开门。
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
   包括 `action: "allow"`（62 个全局里 48 个、**296** 条按篇里 218 条）以及全部 `L.FORMAT_CMDS`。
   "allow" 意思是"保留这条命令"，它必须出现。实测 `\End(A)` → `(A)` 报"0 丢失"。
   另外 `answers["papers"]` 不分 pid 合并，**一篇的答案会给所有篇的同名命令免死**。
8. **L-M** `verify_formulas.py:79-82`：数字从 `expanded` **加上每个 `text_slots[].raw`** 里数。实测
   `raw: x^2`、`expanded: x`、`slots: [{"raw":"2"}]` 通过——被删掉的指数只要在槽文本里活着就算保留。
9. **L** `verify_formulas.py:66`：`glob(run/*/formulas.json)` 只有一层，且没有"什么都没检查"的保护：
   指向一篇论文目录时打印 `papers=0 records=0`、四个 0、**exit 0**。`records=%d` 打印的是文件数
   （`out` → "records=4"，实际 **6,975** 条记录）。
10. **L** `verify_formulas.py:70`：`{r["id"]: r for r in recs}`——重复 id 静默折叠，被遮住的那条
    既不查孤儿也不查引用。
11. **L** `lexicon.py:131`（`return self.lex.csym.get(name, "literal")`）+ 380-383：**未知控制符号
    被猜成标识符**，永远不进 `unknown_commands`（它只收控制词；393 行注释还写着"报告它，不要猜"）。
    实测 `x\/y` → 符号 `x`、`\/`、`y` 和并置 `x · \/`、`\/ · y`。
12. **L** `lexicon.py:167`（`"".join(out)`）+ 349-354：算子名参数无分隔拼接、控制符号原样保留：
    `\operatorname{arg max}` → `argmax`，`\operatorname{arg\,max}` → `arg\,max`。
    **合并本身是对的**（数学模式下空格就被忽略）；只有 `arg\,max` 与 `argmax`
    分成两个键是外观问题。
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


### 二、`roles.py`（15 条；1、2 是数据销毁级）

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
   `_find` **有**左边界 `(?<![\w])`，问题是**太严**（`AFMATH207` 的 `F` 是 word 字符，
   所以 `MATH207` 认不出来）；`mark_sentence` 找不到时**原样返回、不打标记**。真实句子里有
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


### 三、`scripts/`（12 条）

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
   （153-155）→ **重跑一次就把 5,614 个论文目录全部删掉重解压**（另两个是 `format_survey`、`prep`）。另外 `make_index.py:39`
   `fieldnames=list(rows[0].keys())` 在 0 行时抛 IndexError，而不是写表头。
5. **M-H** `download.py:192-193`：`failures.txt` 原地 `"w"` 打开、无 try/finally；`fails` 只覆盖本轮
   `todo` → `download.py 50`（118 行）会**擦掉其他所有待处理论文的失败记录**；中断则留下空文件或
   上一轮的旧列表，而 `fill_failures` 会照它去改错的 id。证据不成立：`failures.txt` 本来就不存在，对所有 id 都是"无记录"；那 26 个在
   `meta.jsonl` 里都有交代（3 个 e-print 404、3 个只有 PDF、20 个清理时删了目录）。
6. **M** `download.py:73, 82`：成功靠字节嗅探——坏 gzip → `raw = b""`（60）→ 73 行把**仍是 gzip 的字节**
   当 `main.tex` 存；HTML/反爬/非 tar 载荷 → 82 行当 `main.tex` 存。两种都会让
   `tex=["main.tex"]` → `has_tex` True（158）、计入成功、永不重试。
7. **M** `make_index.py:9-19`（与 `check.py:5`）：`.part` 目录里有完整的 `meta.json`（151 行写入、
   155 行才 rename），只在 except 分支清理（171），SIGKILL/KeyboardInterrupt 会留下
   `<id>.part` → 产生与真实 `arxiv_id` 重复的**幻影行**；根扫描还把
   `newarticle/format_survey` 与 `newarticle/prep` 当成论文。
8. **M** `check.py` **对"没有东西可查"不失败**：0 个 `meta.json` 时打印
   `papers_with_tex=0 no_documentclass=0` 并 exit 0（坏 JSON 或根目录不存在时它会抛
   traceback、exit 1，只是报错里不带文件名）；`bad[:20]` 截断且不落盘；
   9-11 行 `if not m["tex_files"]: continue` 恰好跳过 `fill_failures` 那些论文，
   所以全失败语料会打印 `papers_with_tex=0 no_documentclass=0`。9 行的无保护 `json.load`
   是唯一会报错的路径，而那时它什么也不报。
9. **M** 写死 `~/gted`：`download.py:4`、`make_index.py:4/37`、`check.py:3`、`fill_failures.py:4`，
   而 `works.jsonl` 是相对 `WORK` 的（`download.py:6`、`harvest.py:59`、`fill_failures.py:7`）。
   换个检出位置或用户 → 读 A 处的 id、往 `~/gted/newarticle` 下载；`download.py:110`
   `makedirs(OUT, exist_ok=True)` 会**静默造出一个空语料**而不是报错。
10. **M** `make_index.py:37-39/51-52`：写的是 `~/gted/newarticle_index.csv`，**从不写**
    `newarticle/manifest.tsv`（**存在**：从初始提交就被跟踪，5,615 行 6 列含 `root_tex`，
   由 `newarticle/prep/make_manifest.py` 生成；`measure`/`pending_names`/`env_growth`/
   `survey_formats` 读的就是它）；`"w"` 截断非原子，短 CSV 看起来也完整；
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

### 汇总

三组共 **42 条**（`lexicon`/`verify_formulas` 15、`roles` 15、`scripts` 12，
其中若干条同源）。按"会不会毁掉数据或让错误结果看起来正常"排前七：

| # | 位置 | 后果 |
|--:|:--|:--|
| 1 | `roles.py --reanchor`（二.1） | `--run` 指错就删掉 90/125 条答案并写回文件；实测 dry run 复现 |
| 2 | `roles.py` 无 paper/formula 的答案（二.2） | 按碰巧同号套到别的论文：quasimap 的答案改掉了 Norin 的 term |
| 3 | `scripts/fill_failures.py:25` + `download.py:116` | 一次瞬时 503 被写成"e-print 404"并**永久跳过**该论文 |
| 4 | `verify_formulas.py:132` | 检查器永远 exit 0；实测它已经在 `out/` 上报出 1 个数字、2 个命令丢失 |
| 5 | `lexicon.py:341` + `data:101` | `\tag{WPIC}`、`\hspace{0.5cm}` 的参数被当数学，标签字母进了符号表，还被问过读法 |
| 6 | `verify_formulas.py:34/92` | 只比控制词、且按小写比：`\Delta`→`\delta`、`\{x\}`→`x` 都通过 |
| 7 | `roles.py --check-answers`（二.9） | 90 条"没有表可比"的答案不比对，退出码仍是 0 |

**共同模式**：失败被当成"没有"/"不同"/"不能比"，于是错误的结果看起来像正常结果。
"检查不会失败"出现了三次（`scripts/check.py`、`verify_formulas.py`、`roles.py --self-test`），
"写的东西没人读"出现了两次（`roles.json` 的 `formula` 字段、`verify_formulas` 的退出码）。

**这轮没改任何代码**；下一步按上表顺序修，每条仍走"探针跑红 → 改 → 验收 → 提交"。

---

## 第二部分：对那 42 条的复核


2026-11-17。对**第一部分**（HEAD `c57958f`，当时含 `GTED/`、`dsr/`，编号合计 76 条）逐条核对；其中 34 条属于那两个项目，判完即随范围修正移除。**只读，仓库文件一个没改**，跑完 `git status --short` 为空。

方法：五个区域各起一组，读代码、用最小输入复现、判定、给修法与"先红后绿"的验收探针。实验都在 `/tmp/ra1`…`/tmp/ra5` 的副本里做；GTED 与 dsr 缺的包（vllm、openai、apted、kimina_client 等）用进程内桩替换；没联网、没启动 Lean/LLM、没跑 `killall`；`/tmp/run20sb` 只读。

探针一律写成"输入 → 修好后的期望"：**修复之前它应当是红的**。

---

### 一、结论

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

### 二、报告需要更正的事实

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

### 三、逐条判定

表中"证据"只写复核时**实跑出来的**关键输出；每条都已在副本上重跑过报告标了"实测"的部分。

#### 3.1 `lexicon.py` / `verify_formulas.py`（15 条：对 14 / 部分对 1）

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

#### 3.2 `roles.py`（15 条：对 10 / 部分对 5）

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

#### 3.3 `GTED/`（17 条：对 5 / 部分对 12）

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

#### 3.4 `dsr/`（17 条：对 8 / 部分对 9）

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

#### 3.5 `scripts/`（12 条：对 6 / 部分对 6）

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

### 四、修复批次

按"会毁掉什么"排，不按报告的编号排。每批内仍是**先写探针跑红 → 改 → 验收 → 提交**。

#### 批次 1：会毁掉不可恢复资产的（最先）
**五.4 + 五.10 + 五.8**，一个 PR。
- `download.py:116` 跳过依据改 `os.path.isdir(jdir)`；`OUT` 有目录但无 meta.json 时拒绝运行；加 `--force`。
- `make_index` 0 行时非零退出且**不打开 csv**；写 csv 改 tmp+replace。
- `check.py` 在 `papers_with_tex==0` 或 `bad` 非空时非零退出。
- 同步改 `.gitignore` 与 README:61 的错误说法。
- 语料目录不在 git 里，唯一一条真正无法回退的路径。

#### 批次 2：`roles.py --reanchor`
**二.1 + 二.9 + 二.14**。缺表算"未核对"、rc≠0、报告总是写；写回时重算 meta；修 7 条标记≠fid。这是唯一能静默缩减答案库的路径（git 可恢复）。

#### 批次 3：`verify_formulas.py` 从"永远 0"变成门
**一.1 + 一.9 + 一.10**，再做 **一.2 + 一.3 + 一.7**，最后 **一.8**。
- 硬性顺序：**先把 `side_conditions` 并入 `exp`，再让检查失败**，否则一开门就是误报。
- 一.2/一.3/一.7 三处白名单收紧实测在 20 篇与 `out/` 上都是 0 新增，不会重演 HANDOVER:202-206 记录的那种大量误报。
- 字母多重集比对**不要**同批做门（20 篇会多报 24 条）。

#### 批次 4：GTED 的已发布数字
**三.2 + 三.14**，然后 **三.10**。分数写到 `TreeSimilarer` 读的位置、赢家写回 `accuracy.json`（不先修这个，后面的修复都不会反映到结果里）；投票按题目对齐，并**据此更正已发布的 minif2f `majority_vote`（0.683/0.397 → 0.668/0.368）**。

#### 批次 5：`roles.py` 的答案核对
**二.2 + 二.4**（同一根因：把"没有 formula 文本"当成"已核对"），加 **二.3 + 二.11 + 二.13 + 二.10**；每处按 **二.8** 补一条自测。附一次性迁移：给 `out/*/judgements_roles.json` 补 paper 与 formula。

#### 批次 6：`lexicon.py` 的分支划分
**一.4 + 一.5**（同一根因：`separator` 同时装了"参数是散文的命令"和 `\colon`）。最好在 json 里拆成三类：colon、参数原样跳过、参数按数学解析。修完清理已提交的污染答案（`W · P`、`c · m`）。再 **一.6 + 一.14**（答案合并的优先级与可见性）。

#### 批次 7：GTED 基础设施失败三态化
**三.3 + 三.4 + 三.11 + 三.16**。infra 失败单独计数、不计成 different；`sys.exit` 换 raise；超时不无限循环；捕获 stderr。

#### 批次 8：GTED hover/建树失败显式化
**三.1 + 三.5 + 三.7 + 三.8**。空树、TBD、None 都记为 failed，不能互判满分。

#### 批次 9：GTED 三.6 单独一个 PR
**先固定基线**：用当前代码从存档 extract 重算，只有 102/205 与 34/93 与存档一致，最大偏差 0.41/0.14。改之前先存一份基线，改完对比。

#### 批次 10：dsr
1. **四.4**（一个逗号）
2. **四.1**（编译三态，评测端共用）
3. **四.2**（标签数必须够、先 major/minor 后 perfectly）
4. **四.3 + 四.5 + 四.9 + 四.12**（同一原则：解析失败必须显式报出，不能当"没有"也不能当内容）
5. **四.6 + 四.8 + 四.10 + 四.11**（修复循环：加上限、去随机、同步 `fl_*`、按行列换算偏移）

#### 批次 11：原子写与杂项
- 五.2 + 五.3 + 五.7（tmp+replace）；五.1 + 五.12 + 五.5（failures.txt 链路）；五.9 + 五.11。
- 一.11、一.13、一.15；二.5、二.6 + 二.7、二.12、二.15。
- 三.9、三.12、三.13、三.15、三.17；四.7、四.13、四.14、四.15、四.17。

---

### 五、不改的、只写文档的

- **四.16**：粘连很可能与上游官方提示词原样一致，**先核实再决定**；当前不动，只加注释。
- **一.12**：`arg max`/`argmax` 合并是对的；只去掉 `arg\,max` 里的 `\,`，或写进文档。
- **五.x 的采集脚本**：见第三节末尾，二选一（修三条最小集合，或标为已归档并改文档）。
- **三.12**：降到 L，顺手改。
- **一.8**：按槽还原内容的工作量大，放最后。

**需要在文档里同步更正的**：`.gitignore`（语料"rebuilt by download.py from newarticle_index.csv"→实际读 `works.jsonl`）、README:52（只列 6 篇，实际 3 + 3 + 20）、README:61（"可断点续传、已存在 meta.json 会跳过"已不成立）、`meta.jsonl` 的生成来源（仓库里找不到生成它的脚本）。

---

### 六、核对方法与可复现

| 区域 | 副本 | 替身/限制 |
|:--|:--|:--|
| 一 | `/tmp/ra1/nlprep` | 纯 Python，无外部依赖 |
| 二 | `/tmp/ra2/nlprep` | 只读 `/tmp/run20sb`；`--reanchor` 仅在副本内跑 |
| 三 | `/tmp/ra3/GTED` | tqdm/graphviz/easydict/apted/openai/vllm/torch/nltk 全桩；apted 换成自写森林 TED |
| 四 | `/tmp/ra4/dsr` | openai/vllm/kimina_client/transformers/tqdm 全桩；LLM 与 Lean 用 monkeypatch |
| 五 | `/tmp/ra5/scripts` | `HOME=/tmp/ra5/home`，每次 import 前断言 OUT 在 `/tmp/ra5/` 下；只读统计真实语料 |

五组结束时都确认过 `git status --short` 为空。GTED 与 dsr 没有启动 Lean/LLM/`killall`，没有联网；唯一未核实的点是四.16 与上游提示词的一致性（本环境取不到 HuggingFace 页面）与三.11 的 Kimina 返回顺序（本机没装 `kimina_client`）。

---

## 第三部分：改完之后的 1,312 行再读（15 条）


2026-11-17。范围是**被独立读者读过之后才写进仓库**的行，只读、不改：

| 区间 | 文件 | 新增行 |
|:--|:--|--:|
| A：审计之后、S1–S9（`048ee67..c57958f`） | `latex2nl.py`（+453/−55）、`normalize.py`（+89/−7） | 542 |
| B：第一部分之后、11 个批次（`c57958f..HEAD`） | `lexicon.py`、`roles.py`、`verify_formulas.py`、`scripts/` 5 个 | 770 |

两组读者，一组读一段。判据与上一轮相同：只报能给出触发输入的缺陷。

---

### A：S1–S9


| # | 位置 | 触发 | 后果 | 修法 |
|--:|:--|:--|:--|:--|
| 1 | `normalize.py` `_bracket_doubles` | `Let $x\in[0,1)$ and` 后面跟两段 `$$…$$` | 它用 `skip_control_sequence` 跳 `\in[0,1)`，把 `[` 当成命令参数一路吃到后面的 `]`，**中间的 `$` 全被吞**，`in_inline` 翻转 → 后面所有 `$$` 原样留在正文里（作者抽样：506/4,152 个含 `$$` 的文件受影响；1307.7168 只剩 18/68 个 display） | 新写 `_skip_command`：只跳命令名和星号，**不吃括号组** |
| 2 | `latex2nl.py` 未标记检查 | `the $k$th power`（占位符粘着单词） | `sent.formulas` 用 `\b` 边界匹配，粘着的 `MATH931th` 进不去 → **用到的记录被报成"没有句子引用"** | 改成按句子文本无边界扫描，与 `verify_formulas` 一致 |
| 3 | `latex2nl.py` `\DeclareMathOperator` | 导言区声明、正文用 `\Ric` | 声明扫描的是已被 `_drop_meta` 剥掉的 `body`，**这个分支永不命中** | 改扫 `tex`（原始源码） |
| 4 | `latex2nl.py` `lexicon_functions()` | `$\text{Im}(z)$` | `slot_key` 转小写，函数表返回 `Im`/`Pr`/`Re` 原样 → **三条永远匹配不上** | 表里统一转小写 |
| 5 | `latex2nl.py` 引用记录 | 只有 `\ref{a}.` 的句子被丢 | REF 记录直接 append 到 `self.formulas`，不进 `_by_id` → **永远标不上 orphan**，`verify_formulas` 判红 | 记录同时登记进 `_by_id` |

### 验收

- 触发器：修前 **0 个 display、4 个 `$$` 残留**；修后 **2 个 display、0 残留**；
- 真实论文 1307.7168：138 个 `$$` → 85 个 display，**输出里 0 个 `$$`**；
- 200 篇含 `$$` 的抽样：仍残留 `$$` 的 11 篇，逐条看过都是**源文件里 `$$` 本身没配对**
  （`$$u\geq 0$`、`\subsubsection{ $$ Proof…}`、`..._k$$ = ...`），不是扫描器的问题；
- 20 篇：12,160 句 / 33,938 公式，与修前**完全一致**（这 20 篇没吃到这个 bug）；
- `verify_formulas` 全绿（0 丢失、618 孤儿全标记、rc 0）；`normalize 79/79`、`latex2nl` 自测通过。


### B：11 个批次


| # | 位置 | 触发 | 后果 | 修法 |
|--:|:--|:--|:--|:--|
| 1 | `scripts/download.py` 参数 | `download.py --force 50` | `--force` 占住 `argv[1]`，限额被忽略 → **全量重下 5,640 篇**（我上一批引入的） | 先把 `--force` 从 argv 里摘掉，再取第一个数字参数 |
| 2 | `download.py` + `fill_failures.py` | 先失败、后成功 | `failures.txt` 只增不减，`fill_failures` 用那行把**已下好的论文**写成 `tex_files: []` + “404” | 本轮成功的 id 从失败记录里删掉 |
| 3 | `lexicon.py` `\intertext` | `\intertext{for every n} x=1` | 表格把 `intertext` 归为 `ignore`，我的守护写在 unknown 分支里**永不执行**，散文仍被当数学 | 守护同时放进 `ignore` 分支 |
| 4 | `lexicon.py` `\ldotp` | `a \ldotp b` | `\ldotp` 不吃参数却被列进 raw-arg 表 → **吞掉下一个 token**（`b` 消失） | 从两张表里删掉 |
| 5 | `lexicon.py` 星号形式 | `x=1 \tag*{WPIC}` | `*` 当成了参数被吃掉，`{WPIC}` 仍按数学解析（W,P,I,C） | 先消费 `*` 再取参数 |
| 6 | `roles.py` 重复答案 | 第一条过期、第二条正确 | `seen` 在核对前就登记，**正确的第二条被当重复丢掉** | 登记移到所有检查之后 |
| 7 | `fill_failures.py` 路径 | 仓库不在 `~/gted` | 只有它改成跟检出目录，其它三个仍写死 → 写进第二个语料 | 四个脚本统一 `GTED_NEWARTICLE` / 检出目录 |
| 8 | `harvest.py` 收尾 | OpenAlex 返回空 | 用**空文件替换** `works.jsonl`（5,640 条），打印 `TOTAL works=0` 并 exit 0 | 结果为 0 时拒绝替换并报错 |
| 9 | `roles.py --reanchor` | `--dry-run` 且缺论文 | 先报“拒绝写回”再查 dry-run → **预览也要授权**，rc 2 | dry-run 判断提前 |
| 10 | `make_index.py` | 无 `meta.json` | 打印 “N directories” 用的是 missing 数；退出码 1 与别处 2 不一致 | 数扫描过的目录；统一 exit 2 |

**读者确认干净的部分**：`verify_formulas.py` 新白名单（按篇、区分大小写）在四个 `out/` 上
0 条新增误报；退出码阶梯可达；`check.py`、`make_index` 原子写、`harvest` 抑制逻辑无可触发缺陷。

**探针**：新增 `probe_b12`（10 条），加上原有 9 组（共 68 条）全绿；其中 3 条探针本身写错了
（期望值、测试顺序、stub 环境），改正后才真正确认缺陷已修。


---

### 汇总

两段 diff 共 2,957 行，读者报 **15 条**，**全部复现、全部修好**：

| 段 | 条数 | 其中高危 |
|:--|--:|:--|
| A（S1–S9） | 5 | 1（`\in[0,1)` 吞掉后续 `$$`，影响 506 个文件） |
| B（11 个批次） | 10 | 1（`--force 50` 变成全量重下） |

**这 15 条没有一条被探针抓到**，包括我写的那 68 条探针：它们测的是"我想得到的行为"，
而这里的每一条都是"我没想到的输入"——`\in[0,1)`、`--force` 在 argv[1]、`	ag*`、
粘着单词的占位符、`\ldotp`。这正是逐句读与探针的分工。

修复都带探针（`probe_a` 6 条、`probe_b12` 10 条），加上原有 9 组 58 条，全绿。
