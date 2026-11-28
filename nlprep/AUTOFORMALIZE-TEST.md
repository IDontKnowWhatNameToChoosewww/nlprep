# 自动形式化试验：能不能把选出来的命题变成能过 Lean 的声明

2026-11-28。为了解"形式化侧实际能产出什么"，用项目自己的模型客户端把选句产物里的 12 条命题
形式化，并用 Lean 4 + Mathlib 实际检查。**这是一次小规模试验，不是评测。**

所有文件都在 `nlprep/out/autoformalize/`：`pick.py`（挑命题）、`autoformalize.py`（提问 + Lean 检查）、
`candidates.json`、`results.json`（第 1 轮）、`results_context.json`（第 2 轮）、`lean/*.lean`（模型产出的文件）。

## 0. 环境

| 项 | 值 |
|:--|:--|
| Lean | `/home/roger/.elan/toolchains/leanprover--lean4---v4.30.0-rc2/bin/lean`（4.30.0-rc2） |
| Mathlib | 已编译的 oleans（8,071 个 `*.olean`），通过 `LEAN_PATH` 指向，**不联网、不重新编译** |
| 检查方式 | 每个声明写成 `import Mathlib` + `theorem … := by sorry`，`lean` 单文件编译，rc=0 且无 `error` 记为通过 |
| 耗时 | 每个文件约 56 s（主要是 `import Mathlib`） |
| 模型 | 项目自己的 `pending_names.call_model`（`api-openai`，`qwen3.7-flash`，温度 0） |

**没有安装任何外部工具，也没有用 gted 之外的任何数据**；Mathlib 只作为依赖库的已编译产物被读取。

## 1. 命题怎么挑

从 `/tmp/sel100`（100 篇的切分 + 当前选句）里筛：

- `purpose: assertion`、1–2 句、不在条目里；
- 正文 40–260 字符、不含 `then`（先避开"前提+结论"结构）；
- 至少一条公式，且所有公式都是单行、无 `\begin{}`、长度 ≤ 90、角色不是 `opaque`。

705 条满足条件；按"正文最短优先、每篇最多一条"取 20 个候选，前后两轮各用 6 个。

## 2. 结果

| | 第 1 轮（只给命题 + 公式 LaTeX） | 第 2 轮（另给节标题、`context` 候选、前一句） |
|:--|:--|:--|
| 条数 | 6 | 6 |
| **Lean 通过** | **1** | **1** |
| 模型自称 `faithful: true` | 2 | 0 |

通过的 2 条都不是有效样本：

| 通过的那条 | 问题 |
|:--|:--|
| `2110.07080 theorem#46` | 命题正文只有 `REF32 (Schmid's Nilpotent Orbit Theorem)`，**整条命题就是一个引用**，模型导出了 `theorem trivial_citation : True := by trivial`（或等价），没有信息量 |
| `2111.12660 lem:balay` | 模型自称 `faithful: false`（未把公式里的对象表达出来），编译过只说明语法没崩 |

所以有效结论是：**12 条里 0 条给出了忠实且能编译的声明。**

## 3. 失败原因（按出现次数）

| 原因 | 例子 | 次数 |
|:--|:--|--:|
| **命题本身是残缺的** | `The following holds as …` / `There exists a constant MATH157 such that:` / `MATH1692 for MATH1693 sufficiently small.` —— 引出的公式或条件被切到了别的单元 | 4 |
| **命题正文只是一个引用** | `REF32 (Schmid's Nilpotent Orbit Theorem)` | 1 |
| 依赖的类型/结构不在 Mathlib，模型用 `Type*` 顶替后不成立 | `RotaBaxterLieGroup` 类型推不出、`Icc`/`Iic` 未导入、`mapsto` 记号的编码坏了 | 5 |
| 语法/编码问题 | 模型把 `•` 写成了 `\x08ullet`；binder 注解不合法 | 3（与上条重叠） |

## 4. 这次试验说明了什么

1. **"选句选出来的命题"离"可形式化的命题"还有距离**，而且差距主要不在模型，而在**命题本身不完整**：
   12 条里有 5 条是切开或只剩引用的残片。这说明「命题完整性」应当是选句的一条硬检查
   （例如：命题不得以 `:`、`,`、`such that` 结尾；正文不得只有 `REFn`），目前没有这条检查。
2. **模型自报 `missing` 清单很有用**：它逐条说出了"哪个类型不在 Mathlib、依赖哪个前文的定义"，
   这正是 `TREE-PLAN.md` §0.5.3 说的**继承前提**该提供的东西。第 2 轮加了上下文（`context` 候选 + 前一句）
   之后 `missing` 依然存在，说明**只给相邻句子不够**，真正缺的是"这篇论文自己定义的对象"
   （记号、术语、构造），也就是 `selection_prose.jsonl` 里 `kind: definition` 的那些段落。
3. **Lean 检查链路是可用的**：单文件 56 s、可并行，足以支撑"每条命题过一遍 Lean"的验证。
   这为将来把"编译通过"当成形式化侧的第一个筛子提供了依据。

## 5. 局限

- 12 条、6+6，且都是刻意挑的"短而简单"的命题，比例不能外推；
- 只试了一个模型（`qwen3.7-flash`），没有试更强的模型或多次采样；
- 提示词是一次写成的，没有调优；`faithful` 是模型自评，**没有人工核对**；
- Mathlib 版本固定在 4.30.0-rc2，换版本结论可能变。

## 6. 建议

| 建议 | 依据 |
|:--|:--|
| 选句加"命题完整性"检查：末尾是 `:`/`,`/`such that` 的、正文只有 `REFn` 的，不进命题，改出题或记账 | §3 第一类原因，12 条里 5 条 |
| 形式化时把 `selection_prose.jsonl` 里 `kind: definition` 的段落一起给模型（不只给 `context` 候选） | 第 2 轮加了上下文仍缺定义 |
| 形式化侧的第一个筛子用 Lean 编译（`:= by sorry` 就够，不需要证明） | §0 链路可用，56 s/条 |
| 记录来源在**生成时**写入（论文 id、`unit`、`sids`），事后无法恢复 | 本次产物如果没记，6 个月后完全对不上论文 |
