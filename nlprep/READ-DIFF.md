# 修改过的 1,312 行：第一遍复审

2026-11-17。范围是**被独立读者读过之后才写进仓库**的行，只读、不改：

| 区间 | 文件 | 新增行 |
|:--|:--|--:|
| A：审计之后、S1–S9（`048ee67..c57958f`） | `latex2nl.py`（+453/−55）、`normalize.py`（+89/−7） | 542 |
| B：READ-ALL 之后、11 个批次（`c57958f..HEAD`） | `lexicon.py`、`roles.py`、`verify_formulas.py`、`scripts/` 5 个 | 770 |

两组读者，一组读一段。判据与上一轮相同：只报能给出触发输入的缺陷。

---

## A：S1–S9

（待填）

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

（待填）
