# 符号类型调研：结论是"不做"

2026-12-02。为建依赖图准备的一步：符号出现在原文里时，能不能机械地知道它是什么（簇、层、态射……）。
在三轮尝试后**放弃**，理由与数字记在这里。

## 试过什么

| 轮 | 做法 | 覆盖率（6,738 个符号） | 抽样精度 |
|--:|:--|--:|:--|
| 1 | 四个宽泛句式（`a … X`、`X be a …`、同位语、`denote by`） | 65.7% 有提及 / 46.4% 首次出现前 | 约 6/20 对（大量"X 是短语的宾语"被当成类型） |
| 2 | 加三条拒绝规则（关系名词收尾、介词收尾、含动词） | 59.9% / 40.2% | 约 12/20 |
| 3 | 人工扩充到 58 个"只有一种读法"的引入句式 | 27.9% / — | 约 13/20 |
| 4 | 踢掉 7 个会抓错的（`if/when/for/with X is a`、`consider/choose`） | 18.0% | 约 15/24 |

第 4 轮剩下的错误集中在 `context_is` 一组（`where X is a`——抓到的是题目条件而不是引入）、
短语越界到从句（`bijection which makes the following diagram commuta…`）、
以及 `for any X, denote by Y` 这种符号与短语错位的结构。这些错法**无法用规则区分干净**。

## 之后的第三次调研：找还有没有可靠的标志句

按 `../../../SURVEY-METHOD.md` 的流程，从"没有被任何规则覆盖"的符号里抽 24 个（固定种子，
每篇最多 2 个），看它们**首次出现**的那句长什么样。24 条里**超过一半那句根本没写类型**——
这个数字是人工逐条看的，不同人判可能差一两条，只能当"大约一半"用，不要当精确值。
剩下的分两类：一部分是 `where X is a …`（已退役的句式），另一部分是三种没试过的说法。

（下表的抽样数与结局才是硬数字：每种候选都在固定种子的样本上逐条判过。）

| 候选 | 说法 | 命中 | 抽样 | 结局 |
|:--|:--|--:|:--|:--|
| M1 | `there is / exists a T X` | 1,660 | 10 | **踢掉**：2 条错——`there is a Zariski-closed subscheme of X`（X 是被取子概形的对象）、`there is a birational map induced by … X`（X 是自等价，不是那个映射） |
| M2 | `let X denote (any/a/an/the) T` | 340 | 24 + 24 | **采用**：两轮独立抽样（种子 20261202、777）共 48 条，**零反例** |
| M3 | `some T X` | 622 | 10 | **踢掉**：`remove some of the restrictions placed on X`——`some of` 不是类型 |

M2 的类型短语质量明显比之前各类好：`quotient map`、`ordinary locus`、`set of minimal coset
representatives`、`exceptional fibers`、`Teichmüller space`、`maximum norm`、`connected component`、
`probability measure`、`linear operator`、`vector subspace`、`right-handed trefoil`。
边界仍有瑕疵（截到占位符、`equipped with` 之后被切掉），已用三条与个例无关的规则收拾：
去掉括号内容、在从句词处截断、截到占位符前。

**覆盖率 1.0%**（70 / 6,738 个符号）。很低，但这是目前唯一过了零反例的说法。

## 决定（2026-12-02 修订）

| 项 | 结论 |
|:--|:--|
| 从原文抽取符号类型 | **只保留 M2**（`let X denote a T`），覆盖 1.0% |
| 其余符号 | 不抽类型；连"首次出现"的边，加同节兜底 |
| 类型信息的主要来源 | **Lean 一侧**：配对后类型是显式的，不需要从自然语言猜 |

### 原先的整层退役（保留作记录）

| 项 | 结论 |
|:--|:--|
| 类型抽取 | 不做 |
| 符号的边 | 只连"首次出现"，加上同节兜底 |
| 类型信息从哪来 | **Lean 一侧**：配对之后，Lean 声明里的类型是显式的（`(X : Stack)`），可以直接与原文段落对照。不需要我们从自然语言里猜 |

`symbol_intro_patterns.json` 里保留了全部 58 个被踢掉的模式（`_retired_patterns`）与三个候选的
抽样结论（`_adopted`）；`trusted_groups` 只含 `let_denote` 一组。

## 文件

| 文件 | 作用 |
|:--|:--|
| `scan_symbols.py` | 第 1 轮：宽泛句式 + 单符号判定（`SYMBOL` 正则仍有用） |
| `strict_symbols.py` | 第 2 轮：加三条拒绝规则 |
| `reliable_symbols.py` | 第 3–4 轮：读 `symbol_intro_patterns.json` 的句式表；现在表已空，输出 0 |
| `symbol_intro_patterns.json` | 58 个模式 + 退役说明 |
| `summary.json`、`symbols.jsonl`、`reliable/` | 各轮的产物 |

`scan_symbols.py` 里仍有用的是两点：判断"这个公式是不是单个符号"的正则，以及
`symbols.jsonl`（每个符号每次出现的句子），建图时连"首次出现"的边可以直接用。
