# DepCCG 现状：能跑，还有哪些问题

2026-11-19。`DEPCCG.md` 记安装与实测，`DEPCCG-PLAN.md` 记修法；本文是**应用层面的问题清单**，
每条都带复验命令或数字。写它是为了避免"以为已经能用"——工程上确实能跑，但接进管线还差四类事。

> **本次修订（当天复验后）**：§2 的原因查清了——不可复现来自**标注阶段按句长排序、每 32 句一批、
> 批内补齐**，已给出逐句标注的实测；"与 CLI 差 8 句"**是设备差异**，不是适配器的问题。
> §3 的 `role` 一条改判：它不是"不可靠"，而是**含义不同**，需要的是新字段而不是改判据；
> 判据的位置也写错了（在 `latex2nl.classify_role`，不在 `roles.py`）。
> §3 的 164 与 84 两个数字标签更正；§4 的 140 MB 实测是 36.2 MB。

---

## 0. 已经解决的（不再讨论）

| 项 | 结果 |
|:--|:--|
| 安装 / 代理 / CUDA | venv 可用；CPU 与 GPU 速度相同（45 s/篇），固定一种设备即可 |
| 根范畴 | 改用 CLI 的 5 个；danmark 分布 `S[dcl]` 1107 / `NP` 253 / `S[q]` 5 / `S[qem]` 1 |
| 类别字典 | 每次解析前应用（名字解析成 tagger 自己的对象，避免 `KeyError`） |
| 宾语规则 | 只认动词性头 `(S…)/NP`；`over/on/by + NP` 不再算宾语（984 → 751） |
| 强制范畴（A 方案） | **否**：425 个标签里只有 17 个原子标签，无 `S[dcl]`/`S[em]`；`--force-propositions` 现在会报错退出（rc 2） |
| 与 CLI 的一致性 | 同一设备上 **1366 / 1366 棵树相同**（见 §2.4） |

---

## 1. 没接进管线（4 处，全为 0）

| # | 问题 | 复验 | 影响 |
|--:|:--|:--|:--|
| 1 | `run_paper.sh` 没有 `parse` 步 | `grep -c parse_depccg nlprep/scripts/run_paper.sh` = **0** | 每篇要手工跑 |
| 2 | 账本没有 `parse:*` | `grep -c 'parse:' nlprep/data/issue_kinds.json` = **0** | 解析失败/叶子不一致不进 `issues.json`，闸门看不见 |
| 3 | `verify_output` 不检查 `parses.jsonl` | `grep -c parses nlprep/scripts/verify_output.py` = **0** | 解析坏了，闸门仍是绿 |
| 4 | `run_corpus` 无解析列 | 没有任何解析统计 | 跨篇无法汇总解析率/叶子一致率/根范畴 |

**`parses.meta.json` 现在只有这 11 个键**：`sentences`、`written`、`failures`、
`skipped_no_tokens`、`forced_sentences`、`seconds`、`processes`、`force_propositions`、
`force_cats`、`failed`、`skipped`。

**缺的是决定结果的那几项**：模型名（`tri_headfirst`）、torch 版本、设备（cpu / gpu0）、
标注批大小、排序方式。没有它们，下面的差异既不能归因也不能复现。

---

## 2. 不可复现：原因已定位到标注阶段

### 2.1 根因

标注器（`torch_supertagger.py:351-369`）对一次送进来的所有句子做了三件事：

1. **按句长升序排序**（`sorted(enumerate(doc), key=lambda item: len(item[1]))`）；
2. 每 32 句一组；
3. 组内**补齐到最长句**再一起过 BiLSTM（`np.full(shape, -1)`，padding 位是 -1）。

所以一句话的标注取决于**它和谁分到同一组**：组内最长的那句决定了补齐长度，而 BiLSTM 的反向
那一路会经过这些 padding 位。同一句话，换一批邻居，标注就可能变。

`parsing.run` 只吃标注结果，所以树也跟着变。

### 2.2 逐句标注能消掉它（实测）

把标注改成**每次只送一句**（`batchsize=1`），再比"前 300 句单独跑"与"放在 1,366 句里跑"：

| 标注方式 | 前 300 句单独跑 vs 混在 1,366 句里 | 全篇耗时（CPU） | 全篇耗时（GPU） |
|:--|--:|--:|--:|
| 每 32 句一批（现状） | **254 / 300 相同** | 42.5 s | 47.6 s |
| **每次 1 句** | **300 / 300 相同** | 78.6 s | 144.5 s |

逐句标注后，"同一句话的树"与批次组成**完全无关**，断点续跑和按句缓存才真正成立。

代价：CPU 上每篇多约 36 秒；并且有 **73 / 1366 句**的树会和现在不同（逐句 vs 每批 32 句，
CPU 上 1293 / 1366 相同）。哪一版更对没有标准答案——逐句算的结果没有补齐污染，更接近模型对
这句话本身的判断，但**未验证**。

**GPU 在逐句模式下反而更慢（144.5 s）**，所以这条要和"固定用 CPU"一起做。

### 2.3 文档里原来的两个修法为什么都不够

| 修法 | 问题 |
|:--|:--|
| **固定批次划分**（按 sid 顺序、每 N 句一批） | 排序是对**整篇**做的。上游只要增删或改动一句，分组就会变，**其它句子的树跟着变**。固定了"每批多少句"仍然固定不了"谁和谁同批" |
| **续跑时整篇重跑** | 只解决续跑，解决不了"改了前文、后文全变" |

逐句标注是唯一让"每棵树只取决于自己那句话"的做法。

### 2.4 与 CLI 的 8 句差异是设备，不是适配器

| 对比 | 相同的树 |
|:--|--:|
| 现有产物 vs 命令行在 **CPU** 上跑 | **1366 / 1366** |
| 现有产物 vs 命令行在 **GPU** 上跑 | 1358 / 1366 |
| 命令行 CPU vs 命令行 GPU | 1358 / 1366 |
| 适配器 CPU vs 适配器 GPU（每批 32） | 1358 / 1366 |
| 适配器 CPU vs 适配器 GPU（每句） | 1360 / 1366 |

现有 `parses.jsonl` 是适配器**默认（CPU）**跑的，而对比用的是 `--gpu 0` 的命令行。同一设备上
两者逐棵相同，所以"差 8 句"不是适配器的缺陷，是 **CPU 与 GPU 的浮点差异**。

推论：**设备必须固定，并写进 meta**。换设备就等于换了数据。

### 2.5 验收

| 检查 | 期望 |
|:--|:--|
| 同一篇跑两次（全跑 / 断点续跑） | `parses.jsonl` **逐字节相同** |
| 前 300 句单独跑 vs 全篇 | 300 / 300 相同 |
| meta | 含 `model`、`torch`、`device`、`tag_batchsize`、`sorted_by_length` |

---

## 3. 质量层

### 3.1 `role` 不是"不可靠"，是**含义不同**（#11 重写）

上一版写"`role` 本身不可靠：193 条 `proposition`，抽 10 条只有 2 条对"。复验后要改判：

- **判据在哪**：不是 `roles.py`，是 **`latex2nl.classify_role`（`latex2nl.py:2139`）**。
  `roles.py` 只处理"定义句/假设句里的候选"（`CANDIDATE_ACTS`、`CANDIDATE_ROLES`）。
- **它判的是什么**：公式**顶层有没有关系符号**。按这个定义它没判错——`\mathcal{N}=4` 里确实有 `=`。
- **缺的是什么**：DepCCG 需要的是另一件事——**这个公式在这个位置是作从句还是作名词**。
  两件事不是一回事，所以这不是"判错"，是"没判"。

`2005.01702` 就是那个例子：350 句、193 条 `proposition`，但公式的实际用法分布是

| 用法 | 例子 |
|:--|:--|
| 名词性（定语、同位语） | `a large class of MATH1 MATH2 gauge theories` |
| 名词性（作主语） | `MATH19 is minuscule and MATH20` |
| 从句 | `When MATH16 , then …` |
| 从句（作宾语） | `recall that MATH14 is a …` |

**改法**：新加一个字段（例如 `usage: clause / noun / modifier`），**不要改 `role`**——
已有 125 条角色答案和下游都按现在的含义在用，改判据会把它们全部作废。

### 3.2 位置分类的实测（新）

按前后词做的粗分类（词表是我临时写的，只能看量级）：

| 位置 | 2005.01702（183 个命题类占位符） | danmark（416 个） |
|:--|--:|--:|
| 前面是从句引导词，后面从句结束 | 36（20%） | 72（17%） |
| 前面是从句引导词，**但公式是主语** | 13（7%） | 30（7%） |
| 前面没有从句引导词 | **134（73%）** | **314（75%）** |

第三行的例子：`large class of MATH1 MATH2 gauge theories`（`\mathcal{N}=4` 作定语）、
`with Lie algebra MATH38`（作同位语）、`MATH116 naturally acts on MATH117`（作主语）。

两条结论：

1. **"`that/if/when/then` 之后才是命题"这条规则不够**——它只覆盖约 20%，四分之三的命题类公式
   根本不在从句位置；
2. 规则必须**同时看前后两侧**，否则第二行（`recall that MATH14 is a …`）会被错标成从句。

上一版"抽 10 条只有 2 条对"与这里的 20% 量级一致，可以互相印证。

### 3.3 两个数字的标签更正（#8a、#9）

**#9「164 句 NP 根祈使句」→ 164 是"NP 根且没找到主语"的句子**，由两部分组成：

| 项 | 数 |
|:--|--:|
| NP 根 | 253 |
| 　其中祈使句 | 112 |
| 　其中真片段 | 52 |
| 　其余（NP 根、有主语） | 89 |
| 祈使句总计（含 `S[dcl]` 根的） | **194** |
| 　其中根为 `S[dcl]` | **82** |

所以"祈使句的树本身错"这个说法要收窄：194 句祈使句里，82 句的根是正常的 `S[dcl]`，
问题只在另外 112 句（`Let MATH25 be …` 被公式当了中心词）。

**#8a「虚主语 84 句」→ 84 是"主语首词是 it/there"**：

| 首词 | 数 |
|:--|--:|
| `it` | 58 |
| `there` | 26 |

两点要分开看：

- `it` 有 58 句，但**有指代的 `it` 是真主语**（`it follows that …` 里是虚的，`take it` 里不是）。
  代码把两者都算虚主语，**没细分过**。
- `there has been progress on …` 里，`progress` 是**逻辑主语**。把宾语置空会把它丢掉，
  更合适的做法是把它记成主语，加 `expletive: true` 说明表面主语是填充词。

### 3.4 其余质量项

| # | 问题 | 数据 | 性质 |
|--:|:--|:--|:--|
| 7 | 公式占位符是词表外生词 | 命题公式 **93%** 被当名词；`that` 后 41 处只 **7 处**读对；强制范畴已证否 | 无解，只能加 `usage` 字段或接受 |
| 8b | 系表/被动补语当宾语 | `… is itself motivic` → 宾语 `itself motivic` | 可修：补语位置排除 |
| 8c | 从句宾语不记 | `we prove that …` → 宾语空 | 设计如此，可加 `complement` 字段 |
| 10 | **没有金标准** | 人工只抽看过 14 句；主语 80.3%、宾语 55.0% 的**精确率未知** | 必须先建 100 句标注集 |

覆盖率（danmark 1,366 句）：谓语 100%、主语 **1,097（80.3%）**、宾语 **751（55.0%）**、
祈使句 194、虚主语 84、真片段 **75（5.5%）**。

---

## 4. 资源

| # | 问题 | 数据 |
|:--|:--|:--|
| 12 | 打分矩阵比想象的小 | 1,366 句合计 **36.2 MB**（float32），按比例一万句约 **265 MB**；内存不是当前的瓶颈 |
| 13 | `-p 12` 是默认值，不是写死 | `--processes` 就是这个默认值；多篇并行时按核数传小一点即可 |

上一版写"1,366 句约 140 MB、万句级会爆"——实测是 36.2 MB，**结论撤回**。

---

## 4.1 已实现（2026-11-20）

| 项 | 做法 | 验收结果 |
|:--|:--|:--|
| **逐句标注**（§2.2） | `parse_many(tag_batchsize=1)`：每句单独过 supertagger | danmark **1,366 / 1,366**，失败 0，耗时 **71.2 s**（CPU，`-p 12`） |
| **meta 记决定性字段**（§2.5） | 新增 `model`、`torch`、`device`、`tag_batchsize`、`sorted_by_length` | 实测记录为 `tri_headfirst` / `2.15.0+cu132` / `cpu` / `1` / `false` |
| **批次无关**（§2.5） | 探针：同样 6 句"单独跑"与"混在 12 句里跑" | **6 / 6 棵树相同** |
| **接线**（§1 #1–#3） | `run_paper.sh` 加 `NL_PREP_PARSE=1` 的 `parse` 步；账本新增 `parse:coverage`/`parse:failed`/`parse:leaf_mismatch`/`parse:root`；`verify_output` 读 `parses.jsonl` | 故意去掉一条记录并把一个根改成 `S[dcl]/NP` → 抓到 `parse:coverage` 1、`parse:root` 1，`hard` 1 |

**代价**：逐句标注比每批 32 句慢约 30 s/篇（71.2 s 对 42.5 s），换来"一棵树只取决于自己那句话"。
现有 `parses.jsonl` 已按新方式重新生成。

**仍未做**：§3 的 `usage` 字段（规则需同时看前后两侧）、金标准 100 句、`run_corpus` 的三列汇总。

## 5. 建议顺序

| 顺序 | 做什么 | 为什么排这里 |
|--:|:--|:--|
| 1 | **标注改逐句 + 固定 CPU + meta 记设备/批大小**（§2） | 决定所有下游产物是否可信；一次同时解决 #5 与 #6 |
| 2 | 探针："同一篇跑两次逐字节相同"（§2.5） | 上一条的守门 |
| 3 | 接线：`parse` 步 + `parse:*` 账本 + `verify_output` 检查（§1） | 让闸门能抓住"解析坏了" |
| 4 | 金标准 100 句（§3.4 #10） | 没有它，任何"改进"都无法证明 |
| 5 | 新增 `usage` 字段（§3.1、§3.2），规则同时看前后两侧，剩下的问模型 | 这才是 DepCCG 需要的"从句还是名词" |
| 6 | 内存分块（§4 #12） | 按实测一万句才 265 MB，不急 |

---

## 6. 复验命令

```sh
cd /home/roger/gted

# 接线状态（三个都应为 0）
grep -c parse_depccg nlprep/scripts/run_paper.sh
grep -c 'parse:' nlprep/data/issue_kinds.json
grep -c parses nlprep/scripts/verify_output.py

# meta 里有什么（应看到 model / torch / device / tag_batchsize）
python3 -c "import json;print(sorted(json.load(open('test-danmark/danmark/parses.meta.json'))))"

# 现成的产物
wc -l test-danmark/danmark/parses.jsonl      # 1,366
python3 - <<'PY'
import json, collections
rows = [json.loads(l) for l in open('test-danmark/danmark/parses.jsonl')]
sp = lambda k: sum(1 for r in rows if r['spans'][k])
print('subject', sp('subject'), '| object', sp('object'),
      '| imperative', sp('imperative'), '| expletive', sp('expletive'),
      '| fragment', sp('fragment'))
print('NP root', sum(1 for r in rows if r['tree']['cat'] == 'NP'),
      '| NP root & imperative', sum(1 for r in rows if r['tree']['cat'] == 'NP' and r['spans']['imperative']),
      '| imperative with S[dcl] root', sum(1 for r in rows if r['tree']['cat'] != 'NP' and r['spans']['imperative']))
PY

# 批次依赖：同一段句子单独跑与混在全篇里跑，树是否相同
# （用 parse_depccg.py 的 --limit 与不带 --limit 各跑一次，再比对）
```

---

## 7. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| `DEPCCG.md` | 安装、实测、输出形状、适配器规格 |
| `DEPCCG-PLAN.md` | 修法：根范畴与类别字典的结论、B 方案字段、验收 |
| `GAPS.md` §4 | `parse:*` 的记账口径（本文 §1 #2 要接的） |
| `latex2nl.py` `classify_role` | `role`（命题/约束/项）的判据所在；§3.1 说的是**不要改它**，另加 `usage` |
| `roles.py` | 只收"定义句/假设句"的候选（`CANDIDATE_ACTS`/`CANDIDATE_ROLES`），不是角色判据本身 |
