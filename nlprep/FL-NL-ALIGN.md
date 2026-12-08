# FL→NL 对齐：用 Lean 依赖树当命题间依赖的金标准

2026-12-08，试点论文 `2106.08119`（Barvinok–Rudelson，formal-papers-2021）。

## 方向

**FL → NL**（拿 Lean 找论文句），因为 Lean 是金标准（`sorry_count: 0`，机器检验过）、是锚；
我们这侧（切分 + 依赖图 + 选句）是**被评测的**。

## 数据

| 侧 | 位置 | 规模 |
|:--|:--|:--|
| Lean | `formal-papers-2021/arxiv/2106.08119/` | 11 个 .lean，335 声明，`sorry=0` |
| 我们 | `~/nlprep-data/symruns` + `graphall/2106.08119` | 12 命题，333 边 |

交集：formal-papers 2000–2023 与我们语料重叠 **13 篇**。

## 方法

1. 抽 Lean 声明 + 引用边（`scripts/lean_deps.py`，纯静态，不用装 Lean）；
2. 过滤"论文级"声明（排除 `Defs` + 初等性质 `quadEval_*` 等），得 ~14/篇；
3. 主定理手工对齐（**内容匹配**：Lean 没有定理编号，编号是空的 ``）；
4. 每条主定理的 Lean 依赖链 vs 我们图的边。

## 四主定理对齐

| 我们 | Lean 声明 |
|:--|:--|
| `th1.3`（迹判据，有解） | `hasQuadSolution_trace_of_exists_orthonormalBasis_le` |
| `th1.5`（迹=0，非零解） | `hasNonzeroQuadSolution_of_exists_orthonormalBasis_le` |
| `th2.1`（Fourier 积分判据） | `hasQuadSolution_of_fourier_integral_ne_zero` |
| `th2.4`（m<n，非零解） | `hasNonzeroQuadSolution_of_fourier_integral_ne_zero` |

## 发现（两条系统性缺口）

| 层 | 现象 |
|:--|:--|
| **选句层** | 中间估计结果（`re_polar_fourier_integral_pos`、`detInvSqrt`、`quadPenaltyIntegral` 等，对应论文 §3/§6 的引理）**没被选成 prop**，落在 prose/unit 里 |
| **连边层** | 我们的 prop→prop 边几乎全是 `position`（相邻序），**没有一条"th1.3 → 中间引理"这种证明依赖边** |

例：Lean 说 th1.3 依赖 §6 的 `re_polar_fourier_integral_pos` + `opNorm_matrixCombo_le_one_div_ten_sqrt`；
我们的图只给了 th1.3 → `unit:prose#19`（"We will be using the following observation"，§6 观测）的 **context 边**。

**例外（抓对的）**：`th2.4 → th2.1`（`ref`："as in Theorem 2.1"）——Lean 也记这条，我们抓到了。

## 修法 1 已验证：proof 内 `\ref` 建边

`doc_graph.py` 的两处 ref 循环原本只放行 `prop/prose/abstract/note`，**proof 节点被排除**，
所以"定理的证明引用了引理"这类边一条都没有。

改动：两处 origin 过滤都加上 `"proof"`。

试点 `2106.08119` 的结果（同一条管线重跑）：

| 指标 | 修前 | 修后 |
|:--|--:|--:|
| proof → prop 的 ref 边 | **0** | **14** |
| 总 ref 边 | 67 | 89 |

14 条边覆盖了论文 proof 里的 `\ref{thm/lem}`：

```
proof#72  -> le2.2 (REF130), le2.2 (REF140)
proof#98  -> le4.4 (REF168), le4.3 (REF169)
proof#113 -> th2.1, le4.2–le4.5, le5.1–le5.3   (th1.3 的证明)
proof#114 -> th2.4, th2.1                       (th2.4 的证明)
```

这正是之前缺的"定理依赖引理"边；`th1.3` 的证明现在能连到 `le4.2…le5.3`。

## 修法 2 已验证：把证明折叠回命题

证明单元 → 引理的边（修法 1）只是中间产物；要变成命题间依赖，需要**归属**：

1. **节标题**：`Proofs of Theorems th1.3 and th1.5` → 该节的 proof 归属 th1.3/th1.5；
2. **位置**：proof 的首句紧接某 prop 的末句 → 归属该 prop（le4.x/le5.x 都靠这条）。

折叠后生成 `proof-ref` 边（prop → prop）。试点结果：

| 指标 | 修前 | 修法 1 | 修法 2 |
|:--|--:|--:|--:|
| proof→prop ref 边 | 0 | 14 | 14 |
| **prop→prop 的 proof-ref 边** | 0 | 0 | **32** |
| th1.3 命中 Lean 依赖 | 0/8 | — | **8/8** |

`th1.3` 现在的 `proof-ref` 依赖：`th2.1`、`le4.2`、`le4.3`、`le4.4`、`le4.5`、
`le5.1`、`le5.2`、`le5.3`——**和 Lean 的 8 个目标完全一致**（另多一条 `th2.4`，可能是真依赖或过连）。

## 全 13 篇的结果

同一条管线（latex2nl → selection → doc_graph）在 13 篇 Lean 交集论文上重跑：

| 论文 | 旧图 proof-ref | 新图 proof-ref | 覆盖的 prop |
|:--|--:|--:|--:|
| 1904.12262 | 0 | 28 | 15 |
| 1912.13253 | 0 | 17 | 9 |
| 2104.02692 | 0 | 11 | 2 |
| 2106.08119 | 0 | 22 | 5 |
| 2202.07772 | 0 | 3 | 3 |
| 2203.07696 | 0 | 14 | 6 |
| 2204.10309 | 0 | 24 | 12 |
| 2205.12921 | 0 | 10 | 4 |
| 2206.07804 | 0 | 7 | 3 |
| 2301.12110 | 0 | 19 | 18 |
| 2303.17134 | 0 | 4 | 2 |
| 2304.12839 | 0 | 4 | 2 |
| 2305.00246 | 0 | 31 | 13 |
| **合计** | **0** | **194** | |

**修前 0，修后 194 条**；13 篇全部有覆盖（最少 3 条，最多 31 条）。

一处失败：`2303.17134` 的 proof 全在普通节里（没有 "Proofs of Theorems…" 标题），
按位置也接不上，加了"最近的前一个命题"兜底后才得到 4 条。

## 13 篇的 Lean 核对：自动匹配失败，README 表可用

想自动把"我们的命题 ↔ Lean 声明"对上，先用**词元重叠**（去 MATH/REF、去 LaTeX 命令、
去停用词，按 overlap 系数 ≥ 0.34 匹配）。结果：

```
13 篇合计: 4/105 = 3.8%
```

**这是匹配失败，不是管线失败**——LaTeX 陈述（带 `MATHn`）和 Lean 陈述的词表差太远，
而且"论文级"过滤每篇仍剩 100–600 个辅助声明，匹配基本落到错的声明上。

真正的可靠配对源是 **formal-papers 每个仓库的 README**，其中 7/13 篇带
`## Source-to-Lean Correspondence` 表：

| 论文 | 表 | 行数 |
|:--|:--|--:|
| 1904.12262 | 有 | 44 |
| 1912.13253 | 有 | 26 |
| 2104.02692 | 有 | 15 |
| 2204.10309 | 有 | 19 |
| 2205.12921 | 有 | 17 |
| 2206.07804 | 有 | 15 |
| 2304.12839 | 有 | 13 |
| 其余 6 篇 | 无 | — |

表里有 `main.tex` 行号 + Lean 声明名（定理编号仍是空的 ``，但行号能定位）。
**下一步应改成解析 README 表**，而不是词元匹配。

## 召回计算（表解析器 + 顺序对齐）

写了 `scripts/lean_recall7.py`：解析 README 的 correspondence 表（行号 + 声明名），
按顺序对齐到我们的 prop，再算"Lean 论文级依赖里我们连对的比例"。

7 篇自动结果：**3/22 = 13.6%**——但这是**对齐失败的产物**：
表行数与我们 prop 数对不上（如 1912 表 11 行 vs 我们 32 个 prop），
顺序对齐把 prop[0..10] 硬配到表行[0..10]，基本配错。

可靠的两个数据点（手工对齐）：

| 论文 | 方式 | Lean 论文级依赖 | 我们连对 | 召回 |
|:--|:--|--:|--:|--:|
| 2106.08119 | 手工 | 11 | 11 | **100%** |
| 2104.02692 | 手工（按表逐条对） | 2 | 1 | 50% |

2104 的论文级依赖本身很稀疏（13 个命题之间只有 2 条 Lean 依赖：
`theoupper → pigeonhole`、`main lemma upper → szekeres`），样本太小。

**结论**：论文级依赖是稀疏的，简单的顺序/词元对齐都不可靠；
要给出可信的 13 篇召回，必须做语义配对（LLM），或逐篇手工。

## 下一步

1. 把中间估计结果对应句提为 prop（修选句层）；
2. 全 13 篇跑 FL→NL，量化两层缺口的比例；
3. 脚本：`scripts/lean_pair_extract.py`（抽取）、`scripts/lean_deps.py`（依赖树）、`scripts/fl_nl_align.py`（对分）。
