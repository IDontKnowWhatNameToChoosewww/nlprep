# 100 篇调研：本次重跑记录

2026-11-22，HEAD `d0d3a12`。`SELECTION-SURVEY.md` 的四个脚本按顺序重跑一遍，用来核对
文档里的数字；结论与文档一致（71,862 句、100 篇、0 失败），另有两处修正与新数字。

## 复现

```sh
python3 out/selection-survey/survey_keep.py      # 100 篇 -> /tmp/survey_keep_raw.json
python3 out/selection-survey/survey_agg.py       # 分布、单元、句型
python3 out/selection-survey/survey_ex.py        # 例句
python3 out/selection-survey/survey_more.py      # 依赖、脚注、标题、约定
python3 out/selection-survey/pat_mine.py         # 句型目录（文档 §2）
python3 out/selection-survey/pat_seq.py          # 单元结构（文档 §1）
```

样本 = `manifest.tsv` 按 id 排序后每 56 篇取 1 篇（`papers.txt`，100 个）。
本次实跑：`papers 100 | errors 0`。

`pat_mine.py`、`pat_seq.py` 从 `/tmp` 导入 `survey_keep.py` 并读 `/tmp/survey_keep_raw.json`：先跑 `survey_keep.py`，再把它复制到 `/tmp`（`cp out/selection-survey/survey_keep.py out/selection-survey/pat_mine.py /tmp/`）。

## 与文档一致的数字

| 项 | 值 |
|:--|--:|
| 句子 | 71,862 |
| 正文 / 证明 / 断言 / 注记与例子 / 定义 / 其它 | 32,398 / 25,305 / 8,570 / 3,064 / 1,682 / 563 |
| 记号 / 未断言 / 设定 | 137 / 110 / 33 |
| 断言单元 / 定义单元 / 记号单元 / 设定单元 / 未断言单元 | 3,233 / 577 / 38 / 11 / 59 |
| 有脚注的论文 / 脚注 | 49 / 262 |
| `Throughout/…` 约定 vs `In this section` | 119 vs 385 |

## 修正 1：`\th` 的影响面比文档写的大

文档 §7 写"45 个陈述单元的第一句以 `\th` 开头"，重跑后按"单元"数是 **73**：
45 只是**断言四类**（proposition 16、theorem 13、lemma 8、corollary 8）的和；
另外还有 definition 14、remark 10、example 1、notation 1、construction 1、prose 1。
按句子数是 **75 句**（其中 2 个单位的第一句之后还有以 `\th` 开头的句子）。
全部在 **1811.02461** 一篇。

## 修正 2：`taller` 的 491 句确认

`1512.07573` 的 `taller` 环境（`\newtheorem{taller}[lemma]{$\!\!$}`，显示名为空）
**491 句**，与文档一致。

## 新数字：正文里的断言（文档 §9 原来没有统计）

正文（`env=prose`）里带断言线索的句子共 **2,090 句 / 100 篇**，线索分布：

| 线索 | 句数 | 线索 | 句数 |
|:--|--:|:--|--:|
| `thus` | 488 | `it follows` | 264 |
| `hence` | 382 | `we get` | 167 |
| `therefore` | 328 | `we conclude` | 97 |
| `we obtain` | 326 | `consequently` | 25 |
| | | `this shows` | 13 |

这是"正文里不在环境中的结论"的量级：约 **占正文的 6.5%**、每篇平均 21 句。
是否选它们取决于形式化的范围；要选，就得连它们依赖的前文一起沿引用闭包带上。

## 仍不能回答的

- **召回率**：需要人工标注"每条陈述实际用到了哪些前文句子"的标准集；
- 句型统计仍是正则近似（文档 §9 已说明）。
