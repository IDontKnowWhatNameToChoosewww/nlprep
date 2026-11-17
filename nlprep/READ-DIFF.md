# 修改过的 1,312 行：第一遍复审

2026-11-17。范围是**被独立读者读过之后才写进仓库**的行，只读、不改：

| 区间 | 文件 | 新增行 |
|:--|:--|--:|
| A：审计之后、S1–S9（`048ee67..c57958f`） | `latex2nl.py`（+453/−55）、`normalize.py`（+89/−7） | 542 |
| B：READ-ALL 之后、11 个批次（`c57958f..HEAD`） | `lexicon.py`、`roles.py`、`verify_formulas.py`、`scripts/` 5 个 | 770 |

两组读者，一组读一段。判据与上一轮相同：只报能给出触发输入的缺陷。

---

## A：S1–S9


| # | 位置 | 触发 | 后果 | 修法 |
|--:|:--|:--|:--|:--|
| 1 | `normalize.py` `_bracket_doubles` | `Let $x\in[0,1)$ and` 后面跟两段 `$$…$$` | 它用 `skip_control_sequence` 跳 `\in[0,1)`，把 `[` 当成命令参数一路吃到后面的 `]`，**中间的 `$` 全被吞**，`in_inline` 翻转 → 后面所有 `$$` 原样留在正文里（作者抽样：506/4,152 个含 `$$` 的文件受影响；1307.7168 只剩 18/68 个 display） | 新写 `_skip_command`：只跳命令名和星号，**不吃括号组** |
| 2 | `latex2nl.py` 未标记检查 | `the $k$th power`（占位符粘着单词） | `sent.formulas` 用 `\b` 边界匹配，粘着的 `MATH931th` 进不去 → **用到的记录被报成"没有句子引用"** | 改成按句子文本无边界扫描，与 `verify_formulas` 一致 |
| 3 | `latex2nl.py` `\DeclareMathOperator` | 导言区声明、正文用 `\Ric` | 声明扫描的是已被 `_drop_meta` 剥掉的 `body`，**这个分支永不命中** | 改扫 `tex`（原始源码） |
| 4 | `latex2nl.py` `lexicon_functions()` | `$\text{Im}(z)$` | `slot_key` 转小写，函数表返回 `Im`/`Pr`/`Re` 原样 → **三条永远匹配不上** | 表里统一转小写 |
| 5 | `latex2nl.py` 引用记录 | 只有 `\ref{a}.` 的句子被丢 | REF 记录直接 append 到 `self.formulas`，不进 `_by_id` → **永远标不上 orphan**，`verify_formulas` 判红 | 记录同时登记进 `_by_id` |

## 验收

- 触发器：修前 **0 个 display、4 个 `$$` 残留**；修后 **2 个 display、0 残留**；
- 真实论文 1307.7168：138 个 `$$` → 85 个 display，**输出里 0 个 `$$`**；
- 200 篇含 `$$` 的抽样：仍残留 `$$` 的 11 篇，逐条看过都是**源文件里 `$$` 本身没配对**
  （`$$u\geq 0$`、`\subsubsection{ $$ Proof…}`、`..._k$$ = ...`），不是扫描器的问题；
- 20 篇：12,160 句 / 33,938 公式，与修前**完全一致**（这 20 篇没吃到这个 bug）；
- `verify_formulas` 全绿（0 丢失、618 孤儿全标记、rc 0）；`normalize 79/79`、`latex2nl` 自测通过。


## B：11 个批次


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

## 汇总

两段 diff 共 2,957 行，读者报 **15 条**，**全部复现、全部修好**：

| 段 | 条数 | 其中高危 |
|:--|--:|:--|
| A（S1–S9） | 5 | 1（`\in[0,1)` 吞掉后续 `$$`，影响 506 个文件） |
| B（11 个批次） | 10 | 1（`--force 50` 变成全量重下） |

**这 15 条没有一条被探针抓到**，包括我写的那 68 条探针：它们测的是"我想得到的行为"，
而这里的每一条都是"我没想到的输入"——`\in[0,1)`、`--force` 在 argv[1]、`	ag*`、
粘着单词的占位符、`\ldotp`。这正是逐句读与探针的分工。

修复都带探针（`probe_a` 6 条、`probe_b12` 10 条），加上原有 9 组 58 条，全绿。
