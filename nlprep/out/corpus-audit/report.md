# 全语料 display 审计（D9 / D10）

2026-11-20。用 `scripts/audit_displays.py` 对 `newarticle/` 下**全部 5,614 篇**跑
`normalize` + `latex2nl`（不跑 lexicon/roles，不调模型），统计每一篇的 display：

- **空 display**（`expanded` 为空）→ D9；
- **display 里带 `$`** → D10 的硬信号；
- **display 读起来像散文**（3+ 连续英文词）→ D10 的尾部。

命令：

```sh
cd /home/roger/gted
python3 nlprep/scripts/audit_displays.py --jobs 16 -o nlprep/out/corpus-audit
```

16 进程，约 10 分钟；产物 `summary.json`、`displays.jsonl`。

---

## 1. 总览

| 项 | 值 |
|:--|--:|
| 论文 | **5,614**（另有 3 个非论文目录，记为 `no .tex`） |
| 句子 | 4,421,007 |
| 公式 | 11,171,537 |
| **空 display** | **0** |
| **display 带 `$`** | **0** |
| display 像散文 | **171**（79 篇） |
| 处理失败 | 3 篇曾崩溃（`AttributeError`），已修；现 0 |

## 2. D9：空 display 归零（关闭）

全语料 **0 个**空 display（`a_label_only` / `b_graphic` / `c_other` 全为 0）。
此前记的 617 来自 `$$` 配对修复之前的快照；这之后 `\ensuremath` 的奇偶翻转、
`\end {env}` 的空格、裸组的清理都已修掉，这一次跑下来一个不剩。

**D9 关闭。** 分类脚本仍然保留，下次出现空 display 会直接按源码归入 a/b/c。

## 3. D10：根因已修，尾巴 171

- **`$` 在公式体里：0**（修 `\ensuremath` 之前，仅 1901.04848 一篇就有 508 个）；
- **像散文的 display：171 / 11,171,537 公式（0.0015%）**，分布在 79 篇，其中两篇占 93：

| 论文 | 条数 | 形状 |
|:--|--:|:--|
| 1803.07553 | 56 | 源文件把 `\begin{equation}` 写成了 `equation]{…` 一类（环境头被吃掉一半），公式体里接着是正文 |
| 1908.00378 | 37 | display 里出现 `\item`（列表套在公式环境里），`\end` 之后正文被卷进公式 |
| 其余 77 篇 | 78 | 每篇 1–2 条，多为孤立的 `\text{…}` 长句或未闭合的 `\left(` |

**完整清单**：`out/corpus-audit/displays.jsonl`（每行 `paper / id / class / raw`）。

**D10 的判定**：根因（`\ensuremath` 不看数学模式）**已修**，硬信号（`$`）全语料为 0；
剩下的 171 条是**另一类**（环境头畸形、列表套公式），量级 0.0015%，暂不逐条修，
需要时按上表两篇先看。

## 4. 顺带查出的两个缺陷（已修）

| 缺陷 | 触发 | 修法 |
|:--|:--|:--|
| 3 篇论文让 normalize **崩溃** | 文本末尾或换行前有一个孤立反斜杠，`_wrap_runs` 的正则返回 `None` | 正则加 `[\s\S]` 兜底，`None` 时按普通字符处理 |
| `\end {equation}`（空格）不识别 | 老论文的写法；display 认不出结束，后面的正文被卷进公式（171 条里相当一部分来自这里） | `find_env_end` 与 normalize 的 3 处 end 正则允许 `\s*` |

两条都进了 `tests/probe_audit.py`（现 **19 条**，全绿）。

## 5. 复现与后续

```sh
python3 nlprep/scripts/audit_displays.py --jobs 16 -o nlprep/out/corpus-audit
cat nlprep/out/corpus-audit/summary.json
```

后续如果要把 171 条也清掉：先看 1803.07553 的环境头为什么被吃掉一半，再看
1908.00378 的列表套公式；两者都需要新的环境规则，不在本次范围内。
