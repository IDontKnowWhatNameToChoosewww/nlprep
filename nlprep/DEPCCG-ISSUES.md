# DepCCG 现状：能跑，还有哪些问题

2026-11-19。`DEPCCG.md` 记安装与实测，`DEPCCG-PLAN.md` 记修法；本文是**应用层面的问题清单**，
每条都带复验命令或数字。写它是为了避免"以为已经能用"——工程上确实能跑，但接进管线还差四类事。

---

## 0. 已经解决的（不再讨论）

| 项 | 结果 |
|:--|:--|
| 安装 / 代理 / CUDA | venv 可用；CPU 与 GPU 速度相同（45 s/篇），固定一种设备即可 |
| 根范畴 | 改用 CLI 的 5 个；danmark 分布 `S[dcl]` 1107 / `NP` 253 / `S[q]` 5 / `S[qem]` 1 |
| 类别字典 | 每次解析前应用（名字解析成 tagger 自己的对象，避免 `KeyError`） |
| 宾语规则 | 只认动词性头 `(S…)/NP`；`over/on/by + NP` 不再算宾语（984 → 751） |
| 强制范畴（A 方案） | **否**：425 个标签里只有 17 个原子标签，无 `S[dcl]`/`S[em]`；`--force-propositions` 现在会报错退出 |

---

## 1. 没接进管线（4 处，全为 0）

| # | 问题 | 复验 | 影响 |
|--:|:--|:--|:--|
| 1 | `run_paper.sh` 没有 `parse` 步 | `grep -c parse_depccg nlprep/scripts/run_paper.sh` = **0** | 每篇要手工跑 |
| 2 | 账本没有 `parse:*` | `grep -c 'parse:' nlprep/data/issue_kinds.json` = **0** | 解析失败/叶子不一致不进 `issues.json`，闸门看不见 |
| 3 | `verify_output` 不检查 `parses.jsonl` | `grep -c parses nlprep/scripts/verify_output.py` = **0** | 解析坏了，闸门仍是绿 |
| 4 | `run_corpus` 无解析列 | 只有 `argparse`，没有解析统计 | 跨篇无法汇总解析率/叶子一致率/根范畴 |

另外 `parses.meta.json` 只记 `processes / seconds / failures` 等，**不记模型名、torch 版本、设备**，
所以下节那 8 句差异无法归因。

---

## 2. 不可复现（最该先修）

| # | 问题 | 实测 |
|--:|:--|:--|
| 5 | **结果依赖批次组成** | 300 句单独跑 vs 混在 1,366 句里跑：树 **254/300 相同**；每 20 句一批：**202/300** |
| 6 | 与 CLI 差 8 句 | 适配器与 `depccg_en` 的树 **1,358/1,366** 相同，差 8 句（与 CPU/GPU 差异量级吻合，未归因） |

含义：现在的"断点续跑"（跳过已解析 sid）会产出与整篇跑**不同**的树。两个可选修法：

- **固定批次划分**（永远按 sid 顺序、每 N 句一批，N 写进 `parses.meta.json`）；
- 或者续跑时**整篇重跑**（贵，但简单）。

验收：同一篇跑两次（一次全跑、一次断点续跑）→ `parses.jsonl` 逐字节相同。**未做**。

---

## 3. 质量层（部分无解）

| # | 问题 | 数据 | 性质 |
|--:|:--|:--|:--|
| 7 | 公式占位符是词表外生词 | 命题公式 **93%** 被当名词；`that` 后 41 处只 **7 处**读对；强制范畴已证否 | 无解，只能 B 或接受 |
| 8a | 虚主语句 | **84 句**（`there has been progress on …` → 主语 `there`、宾语 `progress`） | 可修：`expletive` 已标记，宾语置空 |
| 8b | 系表/被动补语当宾语 | `… is itself motivic` → 宾语 `itself motivic` | 可修：补语位置排除 |
| 8c | 从句宾语不记 | `we prove that …` → 宾语空 | 设计如此，可加 `complement` 字段 |
| 9 | NP 根祈使句 | **164 句**（`Let MATH25 be …` 根是 `NP`）；`imperative` 只是标注补丁 | 树本身错，属解析器 |
| 10 | **没有金标准** | 人工只抽看过 14 句；主语 80.3%、宾语 55.0% 的**精确率未知** | 必须先建 100 句标注集 |
| 11 | `role` 本身不可靠 | 2005.01702：193 条 `proposition`，抽样 10 条只有 **2 条**对（`\mathcal{N}=4`、`X^{reg}⊂X` 都是名词） | 做 B（`sem: clause`）会把错误放大 |

覆盖率现状（danmark 1,366 句）：谓语 100%、主语 **1,097（80.3%）**、宾语 **751（55.0%）**、
祈使句 194、虚主语 84、真片段 **75（5.5%）**。

---

## 4. 资源

| # | 问题 | 数据 |
|--:|:--|:--|
| 12 | 一次把全部句子喂给 `predict_doc` | 1,366 句的打分矩阵约 140 MB；万句级论文会爆——这是**内存**问题，不是速度问题 |
| 13 | `-p 12` 写死 | 不按核数自适应；多篇并行会抢核 |

---

## 5. 建议顺序

| 顺序 | 做什么 | 为什么排这里 |
|--:|:--|:--|
| 1 | 固定批次 + "两次运行逐字节相同"探针（§2） | 决定所有下游产物是否可信；不修，主谓宾不可复现 |
| 2 | `meta` 记 model / torch / device（§1 末） | 顺带把 8/1,366 的差异归因 |
| 3 | 接线：`parse` 步 + `parse:*` 账本 + `verify_output` 检查（§1） | 让闸门能抓住"解析坏了" |
| 4 | 金标准 100 句（§3 #10） | 没有它，任何"改进"都无法证明 |
| 5 | 修 `role` 的位置判据（§3 #11） | B 的前提：`that/if/when/then` 之后才是命题 |
| 6 | 内存分块（§4 #12） | 等真有大论文再说 |

---

## 6. 复验命令

```sh
cd /home/roger/gted

# 接线状态（三个都应为 0）
grep -c parse_depccg nlprep/scripts/run_paper.sh
grep -c 'parse:' nlprep/data/issue_kinds.json
grep -c parses nlprep/scripts/verify_output.py

# meta 里有什么
python3 -c "import json;print(sorted(json.load(open('test-danmark/danmark/parses.meta.json'))))"

# 现成的产物
wc -l test-danmark/danmark/parses.jsonl      # 1,366
python3 - <<'PY'
import json
rows = [json.loads(l) for l in open('test-danmark/danmark/parses.jsonl')]
sp = lambda k: sum(1 for r in rows if r['spans'][k])
print('subject', sp('subject'), '| object', sp('object'),
      '| imperative', sp('imperative'), '| fragment', sp('fragment'))
PY
```

## 7. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| `DEPCCG.md` | 安装、实测、输出形状、适配器规格 |
| `DEPCCG-PLAN.md` | 修法：分块/根范畴的结论、B 方案字段、验收 |
| `GAPS.md` §4 | `parse:*` 的记账口径（本文 §1 #2 要接的） |
| `roles.py` | `role` 判据所在；§3 #11 要改的就是它 |
