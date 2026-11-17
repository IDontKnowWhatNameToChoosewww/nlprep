# 六大数学期刊 arXiv 源码语料（近十年）

生成时间：2026-11-15
目标：Acta Mathematica / Annals of Mathematics / Inventiones Mathematicae / Publications Mathématiques de l'IHÉS / Duke Mathematical Journal / Advances in Mathematics 近十年（出版日期 ≥ 2016-11-15）有 arXiv 版本的文章，拉取其 TeX 源码。

## 目录

```
~/gted/
├── newarticle/            # 语料主体：每篇论文一个文件夹，以 arXiv ID 命名
│   └── 1608.08301/
│       ├── *.tex          # 论文 TeX 源码（含 \input 的子文件、章节文件）
│       └── *.sty          # 随稿提交的宏包/样式文件
├── newarticle_index.csv   # 全量索引（5,640 行，含书目信息）
├── meta.jsonl             # 每篇论文的原始元数据（与 csv 同源，JSON Lines）
├── scripts/               # 检索与下载脚本（可复现）
└── README.md
```

> 已按要求清理：每个文件夹现在**只保留 `.tex` / `.ltx` / `.sty`**，图片、PDF、`.bbl`、`.cls`、`.bib` 等其余文件以及 `meta.json` 均已删除；书目信息保存在 `newarticle_index.csv` 与 `meta.jsonl` 中。

## 规模

| 期刊 | 十年文章数 | 其中有 arXiv | 占比 |
|---|---|---|---|
| Advances in Mathematics | 4,196 | 3,891 | 92.7% |
| Inventiones Mathematicae | 703 | 674 | 95.9% |
| Duke Mathematical Journal | 625 | 602 | 96.3% |
| Annals of Mathematics | 333 | 314 | 94.3% |
| Acta Mathematica | 92 | 83 | 90.2% |
| Publications Math. de l'IHÉS | 80 | 76 | 95.0% |
| **合计** | **6,029** | **5,640** | **93.5%** |

- 已下载 **5,614 篇的 TeX 源码**（占 5,640 篇的 99.5%）。清理后剩 **9,374 个 `.tex` 文件 + 568 个 `.sty` 文件**。（2026-11-16 按磁盘实际计数复核；原写 5,634 / 9,406 / 570 是初次下载时的数字，之后有论文被清理。）
- 按年份：2016 年 72（仅含 11-15 之后）、2017 年 541、2018 年 483、2019 年 572、2020 年 566、2021 年 577、2022 年 622、2023 年 526、2024 年 577、2025 年 572、2026 年 532。

## 索引字段（newarticle_index.csv）

`arxiv_id, journal, year, publication_date, title, authors, doi, volume, pages, n_tex, tex_bytes, main_tex, arxiv_url`

## 缺失与例外（6 篇）

| arXiv ID | 期刊 | 情况 |
|---|---|---|
| 2310.06363 | Adv. Math. | arXiv 只提供 PDF，无 TeX |
| 2402.13197 | Adv. Math. | 同上 |
| 2411.17036 | Duke Math. J. | 同上 |
| 1603.01872 | Adv. Math. | arXiv e-print 返回 404（无源码） |
| 1707.00488 | Adv. Math. | 同上 |
| 1903.11866 | Invent. Math. | 同上 |

这 6 篇在 `newarticle/` 下没有文件夹（清理后目录为空已移除），书目信息仍保留在 `newarticle_index.csv` 和 `meta.jsonl` 中。

## 方法

1. **检索**：OpenAlex API，按期刊 ISSN + `from_publication_date:2016-11-15` + `type:article` 分页拉取；从每条记录的 `locations` 中识别 `arxiv.org/abs|pdf/<id>` 或 `10.48550/arxiv.<id>` 得到 arXiv ID。DOI 前缀已逐刊核对（10.4310/acta、10.4007/annals、10.1007/s00222、10.1007/s10240、10.1215/00127094、10.1016/j.aim），期刊归属无误。
2. **下载**：`https://arxiv.org/e-print/<id>`，6 线程、全局限速约 1.7 请求/秒，失败重试并在 403/429 时自动降速；56 分钟完成 5,632 次请求。
3. **解包**：自动识别 gzip 单文件、tar.gz、未压缩 tar、纯 PDF 四种载荷；tar 解包做了路径穿越与符号链接过滤。
4. **索引**：下载时每个目录写入 `meta.json`，再汇总为 CSV 和 `meta.jsonl`；`meta.json` 本身在清理阶段已删除。

复现：`python scripts/harvest.py && python scripts/download.py && python scripts/make_index.py`（`download.py` 可断点续传：目录里已经有 `.tex`/`.ltx` 就跳过；清理阶段删掉了全部 `meta.json`，所以不要再拿它当"已下载"的依据。`--force` 才会重下。`make_index.py` 在没有 `meta.json` 时退出 1、不覆盖已有的 CSV。）

## 注意事项

- 语料是 **arXiv 预印本版本**（多为 submittedVersion），可能与期刊正式版在表述、编号、图上略有差异；正式版请以 DOI 为准。
- OpenAlex 的 arXiv 关联为自动匹配，个别条目可能把同一作者的相关预印本挂到文章下；抽查标题均一致。
- 少数老论文的源文件是 AmSTeX/plain TeX（无 `\documentclass`），属于正常情况而非损坏。
- 下载速率已控制在远低于 arXiv 建议上限的水平；如需再分发，请遵守 arXiv 各论文的许可（元数据中 arXiv 页面上标注的 license）。
