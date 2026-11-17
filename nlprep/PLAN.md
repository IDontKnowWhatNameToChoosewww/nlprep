# 改法：D1–D8 的实施方案

`DECISIONS.md` 说选哪边；这份说**具体怎么改、按什么顺序、拿什么验收**。
每一步都走同一条流水线：**探针跑红 → 改 → 验收 → 单独提交**。

写于 2026-11-17，已按只读复核更正：D7 与 D5 第一步是缺陷（不需要拍板），
D3/D6/D8 的选项按复核修改，四处数字按实测更正。

---

## 零、先改文档里的四处数字

| 位置 | 原写法 | 改成 |
|:--|:--|:--|
| D2 现状 | `off_lexicon.tsv` 里出现 `newcommand` | 那是旧文件；#85 之后重跑没有它。现状是 0912.5021 的 **154 处** `\beq…\eeq` 收不到 |
| D6 现状 | 590 处 `\operatorname{小写词}`、40 个词 | **453 处 / 39 个词**；`diagram`(137) 是管线占位符（`latex2nl.py:2626`） |
| D8 现状 | 旧基线 62 / 1256 / 535 / 24 | 仓库 `growth.tsv` 末行 **62 / 1258 / 537 / 35**；577 个命令来自 #85（抹定义体） |
| D7 | “谁优先”的取舍 | 已定（`HANDOVER.md` §3、`normalize.py:473`），是实现没跟上 |

---

## 一、步骤与顺序

```
S1 D7   按篇覆盖全局（缺陷，输出应不变）
S2 D1   无引擎则失败 + unresolved 两类 + 金丝雀
S3 D5a  \big( / \Big( 配对（缺陷，纯修）
S4 D6   \text 提升只认词表，其余进 slot 队列（会改 expanded）
S5 D5b  括号算深度（决定）
S6 D4   孤儿公式标 orphan + 位置锚点
S7 D3   verify_text 扩到 BARE_DROP
S8 D2   survey 不展开，注明口径
S9 D8   重跑 articles/format_survey（须在 S8 之后，且需放行）
```

S1–S2 互不依赖；S3→S4→S5 有依赖（都会改公式判定）；S9 必须在 S8 之后。

---

## S1 · D7 按篇答案覆盖全局（缺陷）

**改哪**：`normalize.py` 的 `NameTable._add`（约 473-501）。

**怎么改**：加入按篇答案时，若该名字已存在于全局 `ignore`/`allowed`/`font` 等集合里，
先把旧记录移走，再写新记录；**但只在按篇记录本身通过校验之后**再清，
否则一条无效的按篇答案会把全局决定删掉。

**验收**：
- 构造：全局 `Zz → ignore`，按篇 `p1: Zz → allow/letter`，`paper=p1` 归一化后 `\Zz` 保留；`paper=""` 时仍被删。
- 当前 `data/name_answers.json` 无此类冲突，所以 **20 篇输出应逐字节不变**。

**风险**：低。回退 = 恢复 `_add` 的提前返回。

---

## S2 · D1 没有 TeX 引擎就失败

**改哪**：`tex_oracle.py` 的 `probe()` 与 `main()` 的 `--build` 分支。

**怎么改**：
1. 开跑前用一个必然存在的名字（`\relax`）做**金丝雀**；`probe(["\relax"])` 为空就打印原因并退出（不写文件）。
2. 把 `unresolved` 拆成两类：`undefined`（TeX 明确说未定义）与 `no_answer`（超时、无日志、子进程非零退出）。
3. 跑完若 `no_answer` 非空，打印数量并**非零退出**（表仍可写，但退出码说明它不完整）。
4. 说明合并行为：`keep_path` 会保留旧 `names`，所以坏的是“新名字全进 unresolved”，不是整表清空 —— 在 `--build` 的提示里写清。

**验收**：
- `PATH=/usr/bin` 但改名 `pdflatex` 不存在时（用一个空 PATH 的临时环境）：exit ≠ 0，且**不写**目标文件。
- 正常环境：`--build` exit 0，`no_answer` 为 0。
- `--self-test` 10/10 不变。

**风险**：中（会改变 exit code 语义）。回退 = 只保留金丝雀，去掉非零退出。

---

## S3 · D5a `\big(` 的配对（缺陷）

**改哪**：`latex2nl.py` 的 `OPEN_DELIMS` / `CLOSE_DELIMS`（约 167-168）与 `_scan_depth`（1559-1600）。

**怎么改**：`\big(`/`\Big(` 的右括号形式是 `\big)`/`\Big)`；把 `bigr/Bigr` 之外，补上
`big(`↔`big)` 的配对（同样处理 `\Big`、`\bigg`、`\Bigg`、`\bigl`/`\bigr` 的对称）。

**验收**：
- `$P\big(x\big)=0$` 与 `$P(x)=0$` 都判成 `proposition`，`top_relation` 都是 `=`。
- `$P\big(x\big)=0$` 的深度在结尾回到 0。
- 20 篇公式条数、句子数不变。

**风险**：低。回退 = 恢复 `CLOSE_DELIMS`。

---

## S4 · D6 `\text{so}` 不再自动成为算子

**改哪**：`latex2nl.py` 的 `is_operator_name`（约 1490-1510）与提升处（1536-1541）。

**怎么改**：算子名只认（a）`data/slot_roles.json` 里的既有词、（b）各篇 `\DeclareMathOperator` 声明的名字、
（c）一张基础算子词表（`log`、`sgn`、`ord`、`div`、`vol`…）。其余单词（`so`、`hence`）**留在
`\text{…}` 里并进 `slot_todo`**，不再静默变成 `\operatorname`。

**先做**：把 39 个词一次性审核，作为种子词表（`data/operator_names.json`）。

**验收**：
- `$x \text{so} y$` → `x \text{so} y`，且 `slot_todo` 里出现 `so`。
- `$\operatorname{log}$`/`\DeclareMathOperator{\sgn}{sgn}` 仍是算子。
- 20 篇：`\operatorname{小写词}` 从 453 降到“词表内的部分”，差值 = 新进队列的数量（应可逐条列出）。
- `roles.py --check-answers` 通过（expanded 变了，要重新对锚）。

**风险**：中（改 `expanded`，145 条答案的锚点可能移动）。回退 = 恢复 `is_operator_name`。

---

## S5 · D5b 括号算深度（决定，已选 A）

**改哪**：`latex2nl.py` 的 `_scan_depth`（1597）与 `split_top_level`。

**怎么改**：
1. `(`/`)`、`[`/`]` 计入深度。
2. **不配平就回退**：若结尾深度 ≠ 0（半开区间 `(a,b]`），退回当前行为，并在 `flags` 里记 `unbalanced`。
3. **剥最外层**：整条被括号包住的 `(x<y)` 先去一层再找 `top_relation`。
4. **花括号集合**：`\{x : f(x)=0\}` 是否算深度 —— 一并决定，建议算（与 `(` 一致），但要在 `flags` 标明。

**验收（不看 diff，做等价变换）**：
- 把 20 篇公式里的 `\left(`/`\right)` 机械替换成 `(`/`)`，两次运行的 `role` 与 `top_relation` 应**完全相同**。
- `$f(x,y,z)$` 与 `$f\left(x,y,z\right)$` 同为 `term`。
- `(a,b]` 的公式 `top_relation` 不变，且带 `unbalanced` 标记。

**风险**：高（影响 4,317 / 10,176 条带括号公式的判定）。回退 = 关闭括号深度。

---

## S6 · D4 孤儿公式

**改哪**：`latex2nl.py` 生成记录处（约 2593-2633）与 `FormulaRecord` 的字段。

**怎么改**：句子被丢弃时不要静默留下记录；给记录加
`"orphan": true`，并写 `"unit"`（所在单元 id）与 `"prev_sentence"`（前一句 id），
因为 `formulas.json` 不按文档顺序，只有 `orphan` 标志下游找不到上下文。

**验收**：
- `$A$, $B$, $C$.` → 3 条记录，都带 `orphan: true`、`unit`、`prev_sentence`。
- 20 篇：619 条孤儿全部带锚点；其余记录不带 `orphan` 字段（不污染正常输出）。
- 145 条答案的 id 不变。

**风险**：低。回退 = 去掉字段。

---

## S7 · D3 `verify_text` 扩到 `BARE_DROP`

**改哪**：`verify_text.py` 的 `SITES`（约 22-23）与判定（50-53）。

**怎么改**：
1. 站点集合 = 全部 `BARE_DROP`（只删名字，后面的字应保留）。
2. `BARE_ONE` **不查丢字**（它的参数是故意丢的），改查“第一个参数之后的字还在不在”，
   被丢的参数另记一份词数账。
3. 措辞从“0 词丢失”改成“检查了 N 个站点”。

**验收**：
- 构造：`\vspace{2pt}Main Theorem` 保留 `Main`；`\footnote{x}Text` 只要求 `Text` 在。
- 11 篇抽样：站点数从 21 上升到几百，`lost` 逐条可查。
- 不再出现 `\bf{P\arabic*}` 这类把 TeX 机制算成词的误报（把 `\arabic` 这类加入 STOP）。

**风险**：低（只读检查）。回退 = 恢复 `SITES`。

---

## S8 · D2 survey 不展开，注明口径

**改哪**：`survey_formats.py` 的 `math_bodies`（约 73-89）与输出（`growth.md` 的说明段）。

**怎么改**：保持不展开；在 `growth.md` 与 `--help` 里注明“按源码里的写法统计，
`\beq`/`\eeq` 这类定义别名未展开，0912.5021 一类论文的公式次数偏低”。
**可选**：只对“宏体恰好是 `\begin{X}`/`\end{X}`”的别名划边界（实测：数学命令 529→533，
词表外仍 22，只有该篇次数 2,121→3,326）。这条窄规则不依赖 `normalize`，也不抹拼写多样性，
建议**加上**。

**验收**：13 篇重跑两次（开/关窄规则），对比末行；差异只在 0912.5021。

**风险**：低。

---

## S9 · D8 重跑基线（需放行）

**前置**：`HANDOVER.md` §10 写着“不改 `articles/` 与 `articles/format_survey/`（基线）”，
覆盖需要明确放行。**建议先打 tag**：`git tag survey-baseline 5df57aa`。

**怎么做**：`python3 nlprep/scripts/survey_formats.py --out articles/format_survey`，
然后重画 `plot_format_growth`，在 `growth.md` 里写明新口径（只数定义体之外用到的名字）。

**验收**：
- 末行从 62 / 1258 / 537 / 35 变成新值（预期 cum_env 60、cum_cmd 约 679、cum_math 约 529）。
- 图与表一致；旧版可由 tag 找回。

**风险**：低（数据），但会**改基线**，所以单独提交并写明原因。

---

## 全局验收（S1–S9 之后）

```bash
# 1. 自测
for f in normalize latex2nl lexicon roles tex_oracle survey_formats; do
  python3 nlprep/scripts/$f.py --self-test | grep -c FAIL
done

# 2. 判定没挂错公式
python3 nlprep/scripts/roles.py --check-answers /tmp/run20r/*/formulas.json

# 3. 20 篇 before/after：句子、公式、角色分布
python3 nlprep/scripts/run_corpus.py --step 280 --limit 20 --out /tmp/run20s
#    与 /tmp/run20r 比：句子数、公式数、role 直方图、top_relation 非空数

# 4. 保真
python3 nlprep/scripts/verify_formulas.py /tmp/run20s
```

---

## 人工那 60 条什么时候重导

`out/roles_sheet_human.md` 是按**现在的机械判定**导出的。S4（`\text` 提升）与
S5（括号深度）会改判定，所以**等 S5 做完再重新导出**，否则表里的“机械判定”一栏是旧的。
重导命令：`python3 nlprep/scripts/ask_roles.py --export ...`（见 HANDOVER §6.2）。

---

## 需要你点头的两件事

1. **S9 是否放行**（覆盖 `articles/format_survey/` 基线）；
2. **S5 的花括号集合**算不算深度（我建议算，并标 `flags`）。
