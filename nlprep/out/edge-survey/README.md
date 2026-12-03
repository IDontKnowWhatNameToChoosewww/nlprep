# 候选边覆盖：100 篇基线（2026-12-03）

按 `EDGE-SURVEY.md` 的第 1 步之前，先在 100 篇上量一次**只有现有七种边**的基线，
作为补已知十类、再做第一轮标注的对照。

## 怎么跑

| 步 | 命令 | 耗时 |
|:--|:--|--:|
| 从压缩的切分结果解压 100 篇（只留 `sentences.jsonl` + `formulas.json`） | `python3 /tmp/prep100.py` → `/home/roger/graph100` | 数秒 |
| 选句 | 每篇 `python3 scripts/selection.py --run DIR` | 100 篇 **15 s** |
| 建图 | 每篇 `python3 scripts/doc_graph.py --run DIR --out DIR/graph.jsonl` | 同上 |

## 数字

| 项 | 数值 |
|:--|--:|
| 论文 | 100 |
| 节点 | 20,814（命题 4,851、正文段落 14,350、摘要 245、注记 1,368） |
| 候选边 | 38,438 |
| 每条命题平均边数 | **7.92** |
| `position` | 18,050 |
| `symbol` | 17,215 |
| `anaphora` | 2,777 |
| `ref` | **396** |
| `convention` / `context` / `restates` | 0（选句没有对应答案，规则不产生） |
| 没有任何边的命题 | **807（16.6%）** |
| 只有兜底边（`position`/`symbol`）的命题 | **3,612（74.5%）** |
| 有 `ref` 边的命题 | **343（7.1%）** |

## 说明

- 明确痕迹的边（`ref`）只覆盖 **7.1%** 的命题；其余大多靠 `position`/`symbol` 兜底。
- `convention`/`context`/`restates` 为 0 是因为这 100 篇没跑模型题；跑完后这三类会补上。
- 这是**加已知十类之前**的基线；十类加完后要在同一批上重算，才有对比。
