# “判不了”是什么：一次查表落空

2026-11-18。这篇回答一个具体问题：**机器识别到什么，才会把一项送进模型判决流程**。

结论先说：机器没有“判断”，只有**查表**。“判不了”不是感觉，是**查不到决定性的行**——
这是一组有限、可枚举的情况，所以题目可以在运行时确定性地生成。

> **本次修订**：上一版说“未定项只可能落在表的那 4 行”，不成立——`selecta.tex` 实测 69 个
> 未定项里有 9 个来自表外（下标、裸字母串）。第 5 节的代码也有三处笔误（`owner` 未定义、
> 循环变量 `e` 与 `entry` 混用、`right_kind` 未定义），`assert` 是同义反复。以下按代码实测重写。

---

## 1. 构造读法：11 行的表

`data/latex_lexicon.json` 里有一张并置规则表，按（左因子种类, 右因子种类）查
（`lexicon.py:104` 的 `rule()`）。因子种类共 6 种：`number`、`const`、`paren`、
`struct`、`group`、`ident`。

| 行 | 读法 | 性质 |
|:--|:--|:--|
| `number *`、`const *`、`* const`、`paren *`、`struct *`、`group *`、`ident struct` | `multiply` | **决定** |
| `ident ident` | 无读法，默认 `multiply` | **不定** |
| `ident paren` | 无读法，默认 `apply` | **不定** |
| `ident group` | 无读法，默认 `apply` | **不定** |
| `ident number` | 无读法，默认 `multiply` | **不定** |

7 行决定、4 行只给默认。通配行覆盖了所有以非 `ident` 开头或以 `const` 结尾的组合，所以
**查表落空的并置**确实只可能是 `ident` 配 `ident`/`paren`/`group`/`number`。

**但未定项不只是这 4 行。** `build_paper_lexicon` 还有两处会创建没有读法的条目，
而且它们的默认值**不是表给的**：

| 来源 | 形式 | 默认值 | 代码 |
|:--|:--|:--|:--|
| 下标里的 `ident`·`ident` | `ident ident` | **`index`**（不是 `multiply`） | `lexicon.py:545-546` |
| 整条公式就是一串字母（`xy`、`Nm`、`pd`） | `bare word` | **`label`** | `lexicon.py:556-577` |

所以未定项集是：

```
{ 查表落空的并置 }  ∪  { 纯字母串公式 }
查表落空 = { 左因子 = ident 且 右因子 ∈ {ident, paren, group, number} }
```

`selecta.tex` 实测（`--no-judgements`）：**69** 个未定项 = `ident ident` 47 + `ident paren` 19
+ `bare word` 2 + `ident number` 1；按上下文分 `top` 57、`subscript` 7、`superscript` 3、
`bare` 2。其中 **9 个的默认值来自表外**：下标里的 7 个 `ident`·`ident` 是 `index`，
2 个 bare word 是 `label`。

真实例子（都在 69 个里）：`Dol`（构造 `D · o`，下标，152 次，默认 `index`）、
`\mathcal{H}^i(h…)`（`ident paren`，构造键 `\mathcal H (…`，71 次）、`S · L_·`
（`ident ident`，27 次）、`Nm` 与 `pd`（bare word）。

两处例子要更正：

- `\mathcal{H}^i(h…)` 是 **ident + paren**，不是 ident + group；这篇的 `ident group`
  未定项是 **0**。
- 输出里没有 `R2_a`（`ident number`）这个构造。唯一的 `ident number` 是 `x · 0`，
  它来自 `grid` 容器外泄（`n{grid}{bmatrix}0 & 1 \\ 0 & 0\end{grid} \in` 整段进了
  `expanded`），是容器问题，不是真并置；grid 那条修好后它会消失。

---

## 2. 其他层：表、判据，还是汇总

| 层 | 表 / 判据 | 位置 | “查不到”是什么 |
|:--|:--|:--|:--|
| 构造读法 | 上表 11 行 + 两个表外来源 | `rule()`、`build_paper_lexicon` | 读法为空 → `defaulted` |
| 槽角色 | `data/slot_roles.json` | `classify_text_slot`（`latex2nl.py:1601`） | 短语不在表里 → `unclassified` |
| 未知命令 | `commands` + `control_symbols`，再减去 TeX/答案已认识的 | `_kind`（`lexicon.py:137`）、`ANSWERED_ELSEWHERE`（`lexicon.py:644-647`） | 都没有 → `unknown` |
| 名字动作 | `tex_names.json` + `name_answers.json` | `pending_names.py` | 都没有 → `pending` |
| 公式角色 | **判据**：句子类型 ∈ {定义, 假设}，且公式角色 ∈ {命题, 约束} | `collect_candidates`（`roles.py:135`） | 候选没答 |
| 句界 | **判据**：切点后首词大写？+ 缩写表 | `_starts_sentence`（`latex2nl.py:1318`）、`_ABBREVIATION_KEYS` | 非大写且没答 → 项带 `default: "split"`、`answer: None` |

六层里三层是有限表的成员测试（构造、槽、未知命令），三层是判据或汇总（名字、角色、句界）。
没有一处依赖“复杂”或“不确定”。

两处要更正：

- **未知命令要先减掉已经认识的名字**（`ANSWERED_ELSEWHERE`）。`selecta.tex` 的
  `\llap`、`\rlap` 属于这类，落在 `known_outside_the_table`，**不该出题**；真正未知的是
  `\holwd` 与 `\stackengine`。
- **句界的判据不止“首字母大写”一条**：句子在哪里断开先由缩写表决定（`No.`、`e.g.`
  不切断）。另外代码里**没有**名为 `doubtful` 的取值，待判项就是 `default: "split"` 加
  `answer: None`。

---

## 3. `status`：构造项四个值，各层各自的“未定”

构造项只可能处于四个值之一，两个已定、两个待问：

| status | 判据 | 谁给的 |
|:--|:--|:--|
| `settled_by_paper` | `source` 以 `arrow_decl:` 或 `tuple_arg:` 开头 | 论文自己声明（`f: A \to B`、tuple） |
| `settled_by_answer` | 有 `reading`，`source` 是别的（`llm`、`manual`） | 答案文件 / `--merge-answers` |
| **`defaulted`** | 没有 `reading`，但有 `default` | 表的 4 行、下标的 `index`、bare word 的 `label` |
| **`missing`** | 没有 `reading` 也没有 `default` | 理论上不该出现，出现即表有洞 |

**没有 `settled_by_table` 这个值。** 被表决定的并置在 `lexicon.py:530-533` 就 `continue` 了，
根本不进 `constructions`——它们只留在 `summary.decided_by_latex_layer`（这篇 180 处）。
给构造项设一个永远走不到的状态，会让下游以为存在这条路径。上一版把它和另外四种并列，
就是“五个值”这个错数的来源。

其余层的未定值并列在此，但**不混进构造项的 status**：`unclassified`（槽角色）、
`unknown`（未知命令）、`pending`（名字动作），以及句界的“`default` 是 `split` 且未答”。

**题目只从“待问”的那一侧生成**：构造的 `defaulted`/`missing`、槽的 `unclassified`、
命令的 `unknown`、名字的 `pending`、句界的未答项。给定一篇论文和这几张表，
题目集合是唯一确定的，不需要任何判断，也不需要事后扫描。

---

## 4. 现在缺什么

| 缺口 | 现象 | 证据（`selecta.tex`） |
|:--|:--|:--|
| 未定构造不生题 | `reading: None` 只留在结构里，要另跑 `--export-pending` | 默认运行 **62** 个未定，运行后 **0** 条题目 |
| 未知命令不生题 | 写进了 `unresolved.log`，也汇总成 `unknown_commands`，但没变成题目 | 14 行 unresolved 里 **4 行**是命令（`\holwd`、`\stackengine`，各 4 条公式），另 **10 行**是槽（`Iso`、`triv`） |
| `default=` 打印得像结论 | 报告写 `default=multiply` | 62 行里每条都这样 |

**另外两层同样是“识别了但没入账”，本文不内联它们**，理由写在这里：

| 层 | 为什么不内联 |
|:--|:--|
| 名字（`pending_names`） | 题目是**跨篇汇总**的（同一个名字可能出现在多篇），管线是逐篇跑；归并与按篇优先级由 `--export`/`--merge` 显式处理 |
| 公式角色（`roles.py`） | 判定要看**上下文窗口**（上一句/目标句/下一句），而 `lexicon`、`latex2nl` 只持有单句；窗口是 `roles.py` 的职责 |

已经内联的两层是槽角色（`slot_todo.json`）与句界（`sentence_todo.json`），都是
`latex2nl` **在 `main` 里**写出的（`latex2nl.py:3988-3999`），且只在有未答项时才写、
没有就删掉文件。上一版说“convert 时直接写出”不准确。

---

## 5. 改法

**① 给每条构造算 `status`**（`build_paper_lexicon` 返回前）

```python
def status_of(entry):
    owner = (entry.get("source") or "").split(":")[0]
    if entry["reading"]:
        return ("settled_by_paper" if owner in ("arrow_decl", "tuple_arg")
                else "settled_by_answer")
    return "defaulted" if entry.get("default") else "missing"

for entry in constructions.values():
    entry["status"] = status_of(entry)
```

**② 未定项当场写题：复用 `export_pending`，不另造数组**

`export_pending`（`lexicon.py:698`）已经在生成“sig + question + default_if_unanswered +
examples”这一套，只差“默认就写”。在 `main` 里无条件调用，路径
`<out>/construction_todo.json`，没有题目时删掉——与 `slot_todo`/`sentence_todo` 同一套习惯：

```python
todo = os.path.join(os.path.dirname(out) or ".", "construction_todo.json")
open_keys = {k for k, e in result["constructions"].items() if not e["reading"]}
if open_keys:
    export_pending(result, formulas, todo)
    with open(todo, encoding="utf-8") as fh:
        written = {i["key"] for i in json.load(fh)["items"]}
    assert written == open_keys, (len(written), len(open_keys))   # D11 的 I2
    print("open constructions    : %d -> %s" % (len(written), todo))
elif os.path.exists(todo):
    os.remove(todo)
```

两个要点：

- **`assert` 必须放在写完再读回之后**。上一版的断言两边用的是同一个字典、同一个过滤条件，
  恒真，等于没有 I2。这里比的是**磁盘上的题目集合**与**内存里的未定集合**。
- **不要另造 `questions` 数组放进 `paper_lexicon.json`**。那会和 `export_pending` 产生两套
  题目格式，而后者已经是稳定格式（`key`/`question`/`count`/`example`），答案能直接
  `--merge-answers` 回来。

**③ 未知命令不在这里成题**（按 `LLM-SCOPE.md` 的修订）

未知命令属于**权威可查**：`\stackengine` 由 `\usepackage` 决定，`\holwd` 是论文自己
`\def` 的长度。它们该进**名字层**（`pending_names.py` → `name_answers.json`），
不是构造题——构造答案只允许四种读法，`cmd:` 开头的题在 `--merge-answers` 里永远合并不回去
（实测 `answers applied: 0 … unknown construction 1`）。`lexicon` 只保留
`unknown_commands` 列表，并打印一行指向名字层。

**④ 打印改口径**

`open: 62 -> construction_todo.json`，不再逐行打 `default=multiply`。`default` 仍是数据
（`export_pending` 把它写成 `default_if_unanswered`），只是不再打印得像结论。

---

## 6. 验收（`selecta.tex`，已实测）

口径必须写清：**默认运行会先用 `data/judgements.json` 答掉 7 条**，所以要同时给两个数。

| 指标 | 改前 | 改后（实测） |
|:--|--:|--:|
| 构造题目（默认） | 0 | **62** |
| 构造题目（`--no-judgements`） | 0 | **69** |
| 未知命令题目 | 0 | **0**（`\holwd`、`\stackengine` 走名字层，不进构造题） |
| 槽题目 | 2 短语（10 次用法） | 不变（已内联） |
| 句界题目 | 0（这篇没有） | 不变（已内联） |
| 打印 | `default=multiply` ×62 | `open: 62 -> construction_todo.json` |
| 20 篇抽样 | — | 每条构造多一个 `status`，每篇多一个 `construction_todo.json`（无题则不存在）；其余数字不变 |

最后一行上一版写的是“不变（只多一个 questions 数组）”，不对：`paper_lexicon.json` 的每条
构造多一个 `status` 字段，且每篇多一个题目文件。

---

## 7. 与 D11 的分工

| | 本文 | `DECISIONS.md` D11 |
|:--|:--|:--|
| 回答 | **什么时候**进队列（确定性的，可枚举的值） | 队列**答不完**时要不要拦（开放问题） |
| 性质 | 实现细节，可验证 | 策略选择：哪些类必须答、哪些可 defer |
| 状态 | **已实现**（2026-11-18，见第 6 节的两个数） | 开放，需人决定 |

D11 里的 I1–I4：I1（题目由规则生成，模型不自选）由 `export_pending` 的 `key` 落地，已有；
I2（题目集 == 未定集）由第 5 节“写完读回”的断言落地；I3（答案必须被应用）**只有一半**——
`merge_answers` 会把命中不了本片构造的答案记进 `unknown_key` 并打印，但没有退出码；
I4（闸门）和分级策略属于 D11 的选项，不在本文范围。
