# “判不了”是什么：查表的三态

2026-11-18。这篇回答一个具体问题：**机器识别到什么，才会把一项送进模型判决流程**。

结论先说：机器没有“判断”，只有**查表**。“判不了”不是感觉，是**查不到决定性的行**——
这是一组有限、可枚举的情况，所以题目可以在运行时确定性地生成。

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

7 行决定、4 行只给默认。因为通配行（`number *` 等）覆盖了所有以非 `ident` 开头或
以 `const` 结尾的组合，**没被决定的并置只可能落在这 4 行**。

所以“判不了”的构造集是：

```
{ 左因子 = ident 且 右因子 ∈ {ident, paren, group, number} }
```

`selecta.tex` 里的真实例子：`Dol`（ident+ident，152 次）、`\mathcal{H}^i(h…)`（ident+group）、
`R2_a`（ident+number）、`SL_2`、`GL_2`。

---

## 2. 其他层：同样是表，或者一条判据

| 层 | 表 / 判据 | 位置 | “查不到”的定义 |
|:--|:--|:--|:--|
| 槽角色 | `data/slot_roles.json` | `classify_text_slot` | 短语不在表里 → `unclassified` |
| 未知命令 | `latex_lexicon.json` 的 `commands` + `control_symbols` | `_kind` | 两个表都没有 → `unknown` |
| 名字动作 | `data/tex_names.json` + `name_answers.json` | `pending_names` | 都没有 → `pending` |
| 句界 | **判据**：切点后的下一词（跳过括号）首字母大写？ | `_starts_sentence` | 不是大写，且没有答案 → `doubtful` |

四层里三层是有限表的成员测试，第四层是一条两行代码的判据。没有一处依赖“复杂”或“不确定”。

---

## 3. 统一成 `status`：五个值

每一项只可能处于以下状态之一，前三个是**已定**，后两个是**待问**：

| status | 含义 | 谁给的 |
|:--|:--|:--|
| `settled_by_table` | 表里有决定性的一行 | `rule()` 返回了读法 |
| `settled_by_paper` | 论文自己声明了（`f: A \to B`、`:=`、tuple） | 构造表的证据通道 |
| `settled_by_answer` | 答案文件里有 | `--merge-answers` |
| **`defaulted`** | 表里那行只给了默认值 | 上面 4 行 |
| **`missing`** | 表里连默认都没有 | 理论上不该出现，出现即是表有洞 |
| `unknown` / `unclassified` / `doubtful` / `pending` | 另外四层各自的“查不到” | 见第 2 节 |

**题目只从后五个值生成。** 这是确定的：给定一篇论文和这几张表，题目集合是唯一确定的，
不需要任何判断，也不需要事后扫描。

---

## 4. 现在的三处缺口

| 缺口 | 现象 | 证据（`selecta.tex`） |
|:--|:--|:--|
| 4 行 `defaulted` 不生题 | `reading: None` 只留在结构里，要另跑 `--export-pending` | 69 个开放构造，运行后**0 条题目** |
| `unknown` 命令不生题 | 只写进 `unresolved.log` | 14 条 unresolved，`\holwd`、`\stackengine` 从未成题 |
| `default=` 打印得像结论 | 报告写 `default=multiply` | 69 行里每条都这样 |

已经内联的两层是例外：槽角色（`slot_todo.json`）和句界（`sentence_todo.json`）都是
`latex2nl` 在 convert 时直接写出的——这两层已经满足“识别即入账”。

---

## 5. 改法：三处，都是确定性的

**① 每条构造带 `status`**

```python
status = ("settled_by_answer" if entry["source"] and entry["source"].startswith(...)
          else "settled_by_paper" if owner in ("arrow_decl", "tuple_arg")
          else "settled_by_table" if entry["reading"]
          else "defaulted" if entry["default"]
          else "missing")
```

**② `defaulted` / `missing` 当场生成题目**

在 `build_paper_lexicon` 返回前：

```python
questions = [{"sig": key, "kind": "ident_%s" % right_kind,
              "question": _question(entry), "default": entry["default"],
              "examples": entry["sites"][:3], "count": entry["count"]}
             for key, e in constructions.items()
             if e["status"] in ("defaulted", "missing")]
assert len(questions) == sum(1 for e in constructions.values()
                             if e["status"] in ("defaulted", "missing"))
result["questions"] = questions
```

那条 `assert` 是运行时的**完整性检查**（D11 的 I2）：题目数与未定项数不等就当场失败。

**③ 未知命令成题**

`latex2nl` 的 `unresolved` 里已经带命令名和站点；`lexicon` 侧把它们汇总成
`kind: "unknown_command"` 的题目，带出现位置和上下文。

打印也要改：`open: 69 → questions.jsonl`，不再输出 `default=multiply`。

---

## 6. 验收（`selecta.tex`）

| 指标 | 现在 | 改后 |
|:--|--:|--:|
| `paper_lexicon.json` 的题目 | 0 | **69**（等于 `defaulted` 数，assert 守门） |
| 未知命令题目 | 0 | **2** |
| 槽题目 | 2 短语 | 不变（已内联） |
| 句界题目 | 0（这篇没有） | 不变（已内联） |
| 打印 | `default=multiply` ×69 | `open: 69 → questions.jsonl` |
| 20 篇抽样 | — | 不变（只多一个 `questions` 数组） |

---

## 7. 与 D11 的分工

| | 本文 | `DECISIONS.md` D11 |
|:--|:--|:--|
| 回答 | **什么时候**进队列（确定性的，五个枚举值） | 队列**答不完**时要不要拦（开放问题） |
| 性质 | 实现细节，可验证 | 策略选择：哪些类必须答、哪些可 defer |
| 状态 | 待实现（第 5 节三处） | 开放，需人决定 |

D11 里的 I1–I4：I1（题目由规则生成）与 I2（题目集 == 未定集）由本文第 5 节的
`assert` 落地；I3（答案必须被应用）和 I4（闸门）属于 D11 的选项，不在本文范围。
