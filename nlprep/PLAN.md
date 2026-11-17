# 改法：D1–D8 的实施方案

`DECISIONS.md` 说选哪边；这份说**具体怎么改、按什么顺序、拿什么验收**。
每一步都走同一条流水线：**探针跑红 → 改 → 验收 → 单独提交**。

写于 2026-11-17，经两轮只读复核更正。第一轮：D7 与 D5 第一步是缺陷（不需要拍板），
D3/D6/D8 的选项修改。第二轮（在当前 HEAD 重跑 20 篇并模拟 S3/S5）：加 S0 基线；
S3/S5 的验收重写；S4 的规则来源改正；S6 的位置改正；S7 补上逐站点比对；数字按实测更正。
第三轮（查答案库）：过期的答案没有被跳过，而是被套到了别的公式上 —— 加 SA（防护缺陷）
与 SB（对锚 / 重标，已定）。

> 本文里标"模拟"的数字来自一版粗略实现（只在临时进程里替换两个函数，没有改仓库），
> 用来估规模，不是验收结果；真正的数字以每步的 before/after 为准。

---

## 零、先改文档里的数字

| 位置 | 原写法 | 改成 |
|:--|:--|:--|
| D2 现状 | `off_lexicon.tsv` 里出现 `newcommand` | 那是旧文件；#85 之后重跑没有它。现状是 0912.5021 的 **155 处** `\beq…\eeq` 收不到 |
| D5 现状 | `$P\big(x\big)=0$` 与 `$P(x)=0$` 判定不一致 | 只在**不带 `--canonical`** 时成立：`normalize` 已去掉定界符大小，20 篇的 `normalized.tex` 里只有 1 个 `\left`、0 个 `\big` |
| D5 影响面 | 会动到 4,317 条 | 模拟：角色变化约 **439 条**（379 `sequence`→`term`，60 `proposition`→其它），条数与 id 不变 |
| D6 现状 | 590 处 `\operatorname{小写词}`、40 个词 | 590 / 40 是 `expanded` 里的全部；其中 `diagram`(137) 是管线占位符（`latex2nl.py:2626`），其余多是论文自己写的 `\operatorname`。**真正由 `\text{词}` 提升来的是 146 处 / 21 个词**（小写开头 104 / 14，大写开头 42 / 7） |
| D7 | "谁优先"的取舍 | 已定（`HANDOVER.md` §3、`normalize.py:473`），是实现没跟上 |
| D8 现状 | 旧基线 62 / 1256 / 535 / 24 | 仓库 `growth.tsv` 末行 **62 / 1258 / 537 / 35**；少掉的 577 个命令名全部来自 #85（抹定义体） |

---

## 一、步骤与顺序

```
S0      记基线（不改代码）
SA      过期答案的防护：比对覆盖所有公式（缺陷）
S1 D7   按篇覆盖全局（缺陷，输出应不变）
S2 D1   无引擎则失败 + unresolved 两类 + 金丝雀
S3 D5a  \big( / \Big( 配对（缺陷；管线输出不变，只影响非 canonical 输入）
S4 D6   \text 提升只认词表，其余进 slot 队列（会改 expanded）
S5 D5b  括号算深度 + 剥最外层（决定）
SB      过期答案：唯一匹配的自动对锚，其余丢弃重标（已定）
S6 D4   孤儿公式标 orphan + 前一句锚点
S7 D3   verify_text 扩到 BARE_DROP，并逐站点比对
S8 D2   survey 不展开，注明口径
S9 D8   重跑 articles/format_survey（须在 S8 之后，且需放行）
```

S0 必须最先做。SA 紧跟其后：它不依赖别的步骤，而在它之前重跑出来的 `roles.json` 不可用。
S1、S2、S3 互不依赖。S4 与 S5 都改公式判定，按 S4→S5 做，这样每步的 diff 只有一个原因。
SB 在 S5 之后：重标要带机械判定一起导出，而 S5 之后机械判定才定下来。S9 必须在 S8 之后。
SA、SB 不对应 D1–D8 里的任何一条，所以用字母编号，S1–S9 的编号不变。

---

## S0 · 记基线

**为什么**：后面每一步的验收都是"相对基线不变差"。有两条原计划当作前提的事今天就不成立：

- `roles.py --check-answers` 在当前 HEAD 的 20 篇上**返回 1**：145 条答案里公式仍相同 **22**、
  不匹配 **88**、没有对应表 **35**（Norin 不在这 20 篇里）。所以"`--check-answers` 通过"
  和"145 条答案的 id 不变"都不能当验收。
- `/tmp/run20r` 不存在，要先跑出来。

**怎么做**（都在改任何代码之前，记下 commit）：

```bash
python3 nlprep/scripts/run_corpus.py --step 280 --limit 20 --out /tmp/run20r
python3 nlprep/scripts/roles.py --check-answers /tmp/run20r/*/formulas.json > /tmp/run20r/check_answers.txt
python3 nlprep/scripts/verify_formulas.py /tmp/run20r > /tmp/run20r/verify_formulas.txt
python3 nlprep/scripts/rules_table.py --check
```

**今天的基线值**（2026-11-17 实测）：

| 项 | 值 |
|:--|--:|
| 公式 / 句子 | 33,938 / 12,160 |
| `--check-answers` 相同 / 不匹配 / 无表 | 22 / 88 / 35 |
| `roles.json` 里被应用的答案：共 / 落在原公式上 / 落在另一条公式上 | 107 / 22 / **85** |
| `verify_formulas`：数字丢失 / 命令丢失 / 引用悬空 / 无句子引用 | 0 / 0 / 0 / 618 |
| `\text{词}` 被提升为算子 | 146 处 / 21 词 |
| `rules_table.py --check` | 一致 |

另外记下每篇的 role 直方图和 `top_relation` 非空数，S4、S5 要用。

**答案库的构成**：`data/judgements_roles.json` 不是一般表，每条绑定"某一篇的某一条公式"，
键是 `paper + fid`，而 `fid` 是位置编号。145 条 = 人写的 35 条（全在 Norin 一篇，对着冻结的
`out/Norin_Antipodal-2/` 35 条都还对得上，这 20 篇里没有它）+ 模型写的 110 条（分布在这 20 篇）。
**不匹配的 88 条全是模型答案。** 怎么处理见 SA 与 SB。

---

## SA · 过期答案的防护（缺陷）

**现状**：`apply_answers` 的"存的公式 vs 这次的公式"比对，只在这个 id **现在仍是候选**时才做
（`roles.py:239`；`current` 是从候选项建出来的，574 与 592）。id 后移后落在一条非候选公式上，
就不比对、直接套用。今天的 20 篇：

| 项 | 条数 |
|:--|--:|
| 被应用的答案 | 107 |
| 落在原来那条公式上 | 22 |
| 落在**另一条公式**上 | 85 |
| 其中把那条公式的角色改掉了 | 72 |
| 88 条过期答案里被拦住的 | 3 |

例：0708.2512 里为 `z\in \mathbb{C}\setminus \{1\}` 写的 `constraint`，现在挂在一个单独的 `m` 上。

**改哪**：`roles.py` 的 `apply_answers`（211-259）与 `main` 里两处建 `current` 的地方（574、592）。

**怎么改**：
1. `current` 改成整张公式表：`{f["id"]: shape(f["expanded"]) for f in formulas}`，不只是候选。
2. 答案的 `fid` 在表里已经不存在，也算过期，不应用。
3. 文本不一致就跳过并打印证据（现有行为），只是不再以"是不是候选"为前提。
4. 同一个洞的第二个入口：`main` 开头会把同目录旧 `roles.json` 里已有 `final` 的条目原样沿用
   （560-563），那些条目只有 id、没有公式文本。给 `roles.json` 的每条存上公式文本，沿用前同样比对。

**验收**：
- 探针：一条为 `MATH5`（公式 `a=b`）写的答案，而表里的 `MATH5` 是非候选的 `m` → 不应用，报 stale。
  改之前这条是红的。
- `fid` 不在表里 → 报 stale。
- 20 篇：落在另一条公式上的 85 → **0**；被应用的 107 → 22；stale 报告 88 条。
- 冻结的 Norin（输出写到 `/tmp`，不覆盖 `out/`）：35 条照常应用。
- `roles.py --self-test` 全绿。

**风险**：低。它只会让更多答案被跳过，不会让任何答案落到新的位置。回退 = 恢复 `current` 的建法。

---

## S1 · D7 按篇答案覆盖全局（缺陷）

**改哪**：`normalize.py` 的 `NameTable._add`（481-501）。

**怎么改**：`force=True`（按篇答案）覆盖一条全局答案时，先把这个名字从四个容器
（`allowed`、`unwrap`、`ignore`、`expand`）里移走，再写新记录。**只在按篇记录本身
通过校验之后**再清：动作不认识、或 `expand` 自引用时现在是直接 `return`，
这种情况下不能动全局的决定。`prev == "tex"` 时的提前返回保持不变。

**验收**：
- 全局 `Zz → ignore`，按篇 `p1: Zz → allow/letter`：`paper=p1` 归一化后 `\Zz` 保留；`paper=""` 时仍被删。
- 反方向也测：全局 `expand` + 按篇 `allow`（不再被展开）；全局 `allow` + 按篇 `ignore`（被删，且不再留在 `allowed` 里）。
- 全局 `ignore` + 按篇一条**无效**记录：全局决定仍在。
- 当前 `data/name_answers.json` 无此类冲突，所以 **20 篇输出应与 S0 逐字节相同**。

**风险**：低。回退 = 去掉"移走旧记录"那几行。

---

## S2 · D1 没有 TeX 引擎就失败

**改哪**：`tex_oracle.py` 的 `probe()`（72-132）、`build()`（270-312）与 `main()` 的 `--build` 分支（335-359）。

**怎么改**：
1. 开跑前做**金丝雀**：探一个必然存在的名字。名字不带反斜杠，是 `probe(["relax"])`；
   这次调用要**关掉重试并用短超时**（例如 `timeout=30, _depth=8`），否则引擎挂住时
   会按 240 秒重试多轮。结果里没有 `relax` 就打印原因并退出，**不写文件**。
2. 把 `unresolved` 拆成两类：`undefined`（日志里有这个名字的记录，TeX 说未定义）与
   `no_answer`（日志里**没有**这个名字的记录）。按"有没有记录"判，不按子进程退出码。
3. 跑完若 `no_answer` 非空，打印数量并**非零退出**（表仍写，退出码说明它不完整）。
4. 旧表的 `unresolved`（6,209 条）现在重建时会被丢掉，除非手工把它并进 `--names`。
   趁这次让 `build()` 一并保留：旧 `unresolved` 里这次没被重新探到的名字原样留下。
5. `--build` 的提示里写清合并行为：`keep_path` 会保留旧 `names`，所以引擎缺失时坏的是
   "新名字全进 unresolved"，不是整表清空。

**验收**：
- 引擎找不到时（`env PATH=/nonexistent /usr/bin/python3 nlprep/scripts/tex_oracle.py --build …`）：
  exit ≠ 0，目标文件的内容与修改时间都不变。
- 正常环境：`--build` exit 0，`no_answer` 为 0；`nosuchname` 这类名字进 `undefined`。
- 旧表的 `unresolved` 条数重建后不减少。
- `--self-test` 10/10 不变。

**风险**：中（改变 exit code 语义，表多两个键；`unresolved` 这个键目前只有 `tex_oracle.py` 自己读）。
回退 = 只保留金丝雀。

---

## S3 · D5a `\big(` 的配对（缺陷）

**改哪**：`latex2nl.py` 的 `_scan_depth`（1559-1600）与 `split_top_level`（1644-1678）。
两处是同一段逻辑的两份拷贝，改成共用一个判方向的函数。

**怎么改**：`\big`、`\Big`、`\bigg`、`\Bigg` 开和关是**同一个名字**，往 `OPEN_DELIMS` /
`CLOSE_DELIMS` 里加名字修不了。方向要看后面跟的定界符：
`(`、`[`、`\{`、`\langle`、`\lfloor`、`\lceil` 是开；对应的右侧形式是关；
`|`、`\|`、`/` 这类两侧相同的不改深度。`\bigl`/`\bigr`、`\left`/`\right` 按名字判，不变。
`big`、`Big` 要从 `OPEN_DELIMS` 里拿掉（`bigg`、`Bigg` 现在两个集合里都没有）。

**验收**：
- 探针（不带 `--canonical`）：`$P\big(x\big)=0$` 与 `$P(x)=0$` 都判成 `proposition`，`top_relation` 都是 `=`。
- `$a\big|b\big|=c$` 的 `top_relation` 是 `=`（两侧相同的定界符不吃深度）。
- display 里 `\big(` 之后的 `\qquad` 仍能切开。
- **20 篇输出与 S0 逐字节相同**。这是预期而不是巧合：`normalize` 已去掉定界符大小，
  规范文本里没有 `\big`（模拟结果：条数、角色、`top_relation` 均 0 变化）。

**风险**：低。回退 = 恢复两个集合与原扫描逻辑。

---

## S4 · D6 `\text{so}` 不再自动成为算子

**改哪**：`latex2nl.py` 的 `SLOT_ANSWERS`（1449-1462）、`is_operator_name`（1498-1507）、
提升处（1536-1541）；`data/slot_roles.json`。

**怎么改**：一个 `\text{词}` 只在下面三种情况下提升为 `\operatorname`：

- （a）`data/slot_roles.json` 里这个词的角色是 **`operator`**。这是新增的第 13 个答案，
  要同时加进 `SLOT_ANSWERS` 与文件的 `allowed_answers`。注意方向：表里现有的 25 个词
  （`connective`、`scope`、`predicate`…）是**判过不是算子**的，现有代码正是把它们排除在外。
  不新建 `data/operator_names.json`，免得多一张会漂移的表。
- （b）同一篇的规范文本里，这个词以 `\operatorname{词}` 的形式出现过。`latex2nl` 看不到
  原始的 `\DeclareMathOperator` 声明，但声明的算子展开后就是这个形式（实现前先用一篇确认）。
- （c）`data/latex_lexicon.json` 里 `function` 类的名字（`log`、`sin`…），不另列词表。

其余的词**不提升**：照普通文本槽处理，`expanded` 里是 `<TXT n>`，角色 `unclassified`，
进 `slot_todo`。

**先做**：把现在被提升的 21 个词审一遍，结果写进 `slot_roles.json`。按 `HANDOVER.md` §10，
不手改 `data/*.json`：答案走 `latex2nl.py --merge-slot-answers`，所以要先让它接受 `operator`。
下面是按字面的初判，待人审：

| 初判 | 词（次数） |
|:--|:--|
| 像算子 | `pr`(15)、`res`(6)、`gcd`(4)、`trace`(1)、`Vol`(7)、`Id`(6)、`GL`(1)、`PSL`(1) |
| 连接词 / 谓词 | `with`(5)、`in`(4)、`is`(2)、`iff`(2)、`either`(1) |
| 要看上下文 | `sw`(38)、`weak`(13)、`spl`(5)、`low`(5)、`constant`(3)、`SSS`(18)、`Smyth`(7)、`SES`(2) |

**验收**：
- `$x \text{so} y$` → `expanded` 是 `x <TXT1> y`，`text_slots` 里 `raw` 为 `so`，`slot_todo` 里出现 `so`。
- `$\operatorname{log} x$` 不受影响；同篇别处写过 `\operatorname{Ric}` 时，`\textup{Ric}` 仍提升。
- 自测 `names reported`（`latex2nl.py:3039`，期望 `{"Ric": 1, "PIC": 1}`）要随规则改写，不能只是删掉。
- 20 篇：被提升的从 146 处降到"表里判为 `operator` 的部分"，差值 = 新进 `slot_todo` 的次数，逐词列出。
- 公式条数、句子数与 S0 相同；`--check-answers` 的三个数与 S0 相同（145 条答案里没有一条含这 21 个词）。

**风险**：低到中。改的是 `expanded` 文本，但只涉及含这 21 个词的公式；人工那 60 条里有 1 条含。
回退 = 恢复 `is_operator_name`，并从 `slot_roles.json` 去掉 `operator` 条目。

---

## S5 · D5b 括号算深度（决定，已选 A）

**改哪**：`latex2nl.py` 的 `_scan_depth`、`split_top_level`（S3 之后共用一个判方向的函数）与
`classify_role`（1697-1747）。

**怎么改**：
1. `(`/`)`、`[`/`]` 计入深度，圆括号和方括号**共用一个计数**，与花括号的计数分开。
   这样半开区间 `(a,b]`、`[a,b)` 是配平的，不需要特殊处理。
2. **不配平就回退**：出现没有对应左括号的右括号，或结尾计数 ≠ 0（`]a,b[`、漏写的括号），
   这条公式退回"括号不算深度"的现有行为，并在 `flags` 里记 `unbalanced`。
3. **剥最外层，与第 1 条在同一次提交里**：整条被一对括号包住的 `(n \geq 2)`、`(p \neq q)`
   先去一层再找 `top_relation`。要确认首尾是**同一对**（`(a)(b)` 不算被包住），
   `\left(…\right)` 包住的同样处理。不带这一条是净退步，见下面的模拟。
4. **花括号集合**：`\{x : f(x)=0\}` 算不算深度 —— 一并决定，建议算，并在 `flags` 标明。
   规模见下。

**模拟结果**（第 1、2 条，不含第 3、4 条；20 篇 33,938 条公式）：

| 项 | 数 |
|:--|--:|
| 角色变化 | 439 |
| 其中 `sequence`→`term`（多是 `(X,m,e)`、`(1,2,2)` 这类元组） | 379 |
| 其中 `proposition`→其它 | 60 |
| 上面 60 条里整条被括号包住的（第 3 条要救回来的） | 35 |
| `top_relation` 变化 | 106 |
| 公式条数变化 / id 移位 | 0 / 0 |
| 不配平的公式（多是作者笔误） | 22 |
| 顶层关系仍落在未闭合 `\{` 里的（第 4 条的规模） | 191 |

`proposition`→`term` 里还有一类要单独看：`w:=\min(…,\leq_v)`。`:=` 本身不算关系，
这些公式原来是靠括号里的 `\leq` 才被判成 `proposition` 的。括号算深度后它们变成 `term`，
这是把一个既有问题（定义式 `:=` 没有 `top_relation`）暴露出来，不是 S5 造成的；
要不要让 `:=` 成为关系另行决定，本步只把这些条目列出来。

**验收**：
- **等价变换**（方向与原计划相反）：对每条公式的 `expanded`，把配平的 `(`…`)` 包成
  `\left(`…`\right)`，两边各调一次 `classify_role`，`role` 与 `top_relation` 应相同。
  改之前这条是红的，改之后是绿的；带 `unbalanced` 的公式不参加。
  原计划的"把 `\left(` 换成 `(`"恒通过，因为规范文本里几乎没有 `\left`。
- `$f(x,y,z)$` 判成 `term`；`$(n \geq 2)$` 仍是 `proposition`；`$x\in(a,b],\ y=1$` 的 `top_relation` 是 `=` 且**不带** `unbalanced`；`$]a,b[$` 带 `unbalanced`。
- **逐条看 diff**：规模只有几百条。`proposition`→其它的全部看；`sequence`→`term` 抽 50 条。
- 公式条数、句子数与 S0 相同。

**风险**：中。回退 = 一个模块级开关关掉括号深度（留着这个开关，before/after 可以在同一个 commit 上跑）。

---

## SB · 过期答案：对锚与重标（已定）

**决定**（2026-11-17）：公式文本和所在句子都对得上、且只有一处的，**自动对锚**；
其余**丢弃重标**。只按公式文本匹配不够（那样唯一的只有 43 条），而且答案本来就取决于句子。

**今天的实测**（88 条过期答案，对当前 HEAD 的 20 篇输出；实数以 S5 之后那次运行为准）：

| 匹配结果 | 条数 | 处理 |
|:--|--:|:--|
| 公式文本和句子都对得上，且唯一 | 72 | 对锚 |
| 句子对得上，但公式文本变了（上游修复改了文本，如 `\dots` → `…`） | 10 | 丢弃重标 |
| 同样的句子和公式出现多处，分不出是哪一处 | 4 | 丢弃重标 |
| 找不到 | 2 | 丢弃（没有对象可标） |

**改哪**：`roles.py` 新增 `--reanchor`；`data/judgements_roles.json`。
库里已有 30 条带 `reanchored_from`，说明这件事手工做过一次，但仓库里没有做它的脚本。
结构批（`AUDIT.md` #20–37）还会再移 id，所以写成命令，每次上游改动后重跑。

**怎么改**：
1. **匹配规则**（同一篇内）：公式文本（空白归一后）相同，**并且**句子骨架相同。
   骨架 = 句子里目标公式做上记号、其余 `MATH n` / `REF n` 去掉编号。恰好一处命中才对锚；
   多处命中不自动选。
2. 目标取句子里的 `<<…>>` 记号，不取 `fid`：那 30 条对过锚的条目，句子里记的还是旧 id。
3. 对锚时改 `fid`、`sid`、`unit`、`block`，并按这次的输出重写 `sentence`，使记号与 `fid` 一致；
   原 id 记进 `reanchored_from`（已有值的不覆盖，保留最初的 id）。
4. 其余的从库里移出，连同原因写进一份报告（原条目全文），不静默删除。
5. **重标**：被丢弃的公式如果仍是候选，会自然回到 `role_todo`；按 `HANDOVER.md` §6.2 的流程
   导出、问同一路模型、合并，`by` 写明模型与日期，不混进 `person`。
6. 写入用 `tmp` + `os.replace`，更新 `meta`（条数、对锚所依据的 commit）。
   `by: person` 的 35 条本步不动（`HANDOVER.md` §10）。

**验收**：
- 对 S5 之后的 20 篇跑 `--check-answers`：不匹配为 **0**（无表的 35 条不变）。
- 35 条人写的条目逐字节不变。
- `--reanchor` 连跑两次，第二次无改动。
- 对锚的条目逐条打印新旧句子对照，人看一遍。骨架相同是构造保证的，这一遍防的是脚本写错。
- 条数对得上：145 = 35（人）+ 仍相同的 + 对锚的 + 丢弃的；重标新增的另记。
- 之后重跑 20 篇：`roles.json` 里落在另一条公式上的答案为 0。

**风险**：中（改答案库）。回退 = 用 git 恢复 `data/judgements_roles.json`。

---

## S6 · D4 孤儿公式

**改哪**：`latex2nl.py` 的 `_process_unit`（2298-2330）—— 句子是在 **2314-2315** 被丢的，
不是生成记录的地方；`FormulaRecord`（291-315）加字段；`verify_formulas.py` 的计数。

**怎么改**：
1. 2314 处丢弃一句时，取出这句里的占位符 id，给对应记录写 `"orphan": true` 和
   `"prev_sentence"`（最近一条已输出句子的 `sid`；还没有句子时为 `null`）。
   `unit` 字段已经有了，不用加。`formulas.json` 不按文档顺序，所以锚点必须在这一刻记下。
2. `convert` 结尾再扫一遍：没有任何句子引用、又没带 `orphan` 的记录单独计数并打印。
   618 条是否全部来自"只有公式的句子"这条规则没有核实过，这一步就是核实。
3. `FormulaRecord.to_dict` 现在输出全部字段。要让正常记录不带这两个键，得在 `to_dict` 里
   省掉取默认值的 `orphan` / `prev_sentence`。
4. `verify_formulas.py` 的"records no sentence uses"拆成"已标记"与"未标记"，后者应为 0。

**验收**：
- `Text. $A$, $B$, $C$.` → 3 条记录都带 `orphan: true`，`prev_sentence` 是 `s1`。
- 20 篇：618 条无引用的记录全部带标记和锚点（或者第 2 步报出不带的那几条及其原因）；
  其余记录与 S0 逐字节相同。
- 公式条数、id、句子数与 S0 相同。

**风险**：低。回退 = 去掉字段。

---

## S7 · D3 `verify_text` 扩到 `BARE_DROP`

**改哪**：`verify_text.py` 的 `SITES`（23-24）与判定（46-55）、输出措辞（90-91）。

**怎么改**：
1. 站点集合 = 全部 `BARE_DROP`（只删名字，后面的字应保留）。
2. **逐站点比对整段**：现在是"站点的第一个词在整篇输出里出现过"，常见词总能找到，
   站点再多也查不出东西。改成：站点里的词序列（去掉命令名之后）要在输出里**按顺序连续出现**。
3. `BARE_ONE` **不查参数里的字**（它的参数是故意丢的），改查"参数之后的字还在不在"，
   被丢的参数另记一份词数账。判定"参数到哪结束"要与 `normalize` 一致（星号、可选参数）。
4. 取词之前先去掉站点文本里的控制词（`\arabic`、`\baselineskip`…），不靠往 `STOP` 里加名字。
5. 措辞从"0 词丢失"改成"检查了 N 个站点，其中 M 个丢字"。

**验收**：
- `\noindent{\bf Step 1.} Text` 的 `Step` 在；人为把输出里的 `Step` 删掉，这个站点报丢失。
- `\vspace{2pt}Main Theorem` 保留 `Main Theorem`；`\footnote{x y z}Text` 只要求 `Text` 在，账上记 3 个词。
- `\bf{P\arabic*}` 不再把 `arabic` 算成词。
- 抽样重跑：站点数高于现在的 21（实数以跑出来为准），`lost` 逐条可查。

**风险**：低（只读检查）。回退 = 恢复 `SITES`。

---

## S8 · D2 survey 不展开，注明口径

**改哪**：`survey_formats.py` 的 `math_bodies`（73-86）与生成 `growth.md` 的代码。

**怎么改**：保持不展开；在脚本生成的 `growth.md` 说明段与 `--help` 里注明"按源码里的写法统计，
`\beq`/`\eeq` 这类定义别名未展开"。说明要写在**脚本里**：`growth.md` 是生成的，手写会被下次重跑覆盖。

**建议加上的窄规则**：只对"宏体恰好是 `\begin{X}`/`\end{X}`"的别名划公式边界
（含 `\def\beq{\begin{equation}}` 的写法）。定义从未抹定义体的原文里读；替换只作用于
`math_bodies` 的输入，`cmds` 与 `envs` 两列不受影响。它不依赖 `normalize`，也不抹拼写多样性。
实测：语料级数学命令 529 → 533，词表外仍 22，只有 0912.5021 的数学命令出现次数 2,121 → 3,326。

**验收**：13 篇重跑两次（开/关窄规则）：差异只在 0912.5021 的数学命令列；
环境名、命令名两列逐字相同。

**风险**：低。

---

## S9 · D8 重跑基线（需放行）

**前置**：`HANDOVER.md` §10 写着"不改 `articles/` 与 `articles/format_survey/`（基线）"，
覆盖需要明确放行。**先打 tag**：`git tag survey-baseline 5df57aa`（该目录只在这个提交里动过）。

**怎么做**：`python3 nlprep/scripts/survey_formats.py`（默认就写到 `articles/format_survey`），
然后重画 `plot_format_growth.py`（需要 matplotlib）。

**`growth.md` 里要说明的三个原因**（由脚本生成，见 S8）：
1. 缺陷修复（`\begin`/`\end` 不计入命令、`\\[` 误配）；
2. **口径变化**：命令名只数定义体之外用到的（#85），1,258 → 约 679 少掉的 577 个全部来自这里，
   `cum_cmd` 曲线会减半；
3. 词表外 35 → 约 22 里有一部分很可能来自这几轮词表扩充（推断，重跑时顺手核实）。

**验收**：
- 末行从 62 / 1258 / 537 / 35 变成新值（预期 60 / 约 679 / 约 529 或 533 / 约 22，取决于 S8 的窄规则）。
- 图与表一致；旧版可由 tag 找回。

**风险**：低（数据），但会**改基线**，所以单独提交并写明原因。

---

## 全局验收（全部步骤之后）

```bash
# 1. 自测
for f in normalize latex2nl lexicon roles tex_oracle survey_formats; do
  python3 nlprep/scripts/$f.py --self-test | grep -c FAIL
done

# 2. 规则表与代码一致
python3 nlprep/scripts/rules_table.py --check

# 3. 20 篇 after
python3 nlprep/scripts/run_corpus.py --step 280 --limit 20 --out /tmp/run20s

# 4. 答案：查的是新跑的这次，与 S0 的三个数比
python3 nlprep/scripts/roles.py --check-answers /tmp/run20s/*/formulas.json

# 5. 保真
python3 nlprep/scripts/verify_formulas.py /tmp/run20s
```

与 S0（`/tmp/run20r`）比：

| 项 | 要求 |
|:--|:--|
| 公式数 / 句子数 | 相同（33,938 / 12,160） |
| `--check-answers` 相同 / 不匹配 / 无表 | SB 之前不变差（22 / 88 / 35，本来就返回 1）；SB 之后不匹配为 0 |
| 答案落在另一条公式上 | SA 之后为 0（S0 是 85） |
| 数字、命令丢失，引用悬空 | 仍为 0 |
| 无句子引用的记录 | 618 条全部带 `orphan`，未标记的为 0 |
| role 直方图、`top_relation` 非空数 | 差异只来自 S4 与 S5，且与各步列出的清单对得上 |

做完后把 `AUDIT.md` 里对应条目的状态改掉。

---

## 人工那 60 条什么时候重导

`reports/roles_sheet_human.md`（同批的 `reports/roles_todo_human.json`）是按**当时的机械判定**
导出的。S4 会改其中 1 条的公式文本，S5 会改判定，所以**等 S5 做完再重新导出**，
否则表里的"机械判定"一栏是旧的。重导命令见 HANDOVER §6.2。
填完后的合并要在 SA 之后做，否则这批人写的答案同样可能被套到别的公式上。

---

## 需要你点头的两件事

1. **S9 是否放行**（覆盖 `articles/format_survey/` 基线）；
2. **S5 的花括号集合**算不算深度（我建议算，并标 `flags`；规模约 191 条）。

**已定**（2026-11-17）：过期的 88 条答案，唯一匹配的 72 条自动对锚，其余 16 条丢弃重标，见 SB。
