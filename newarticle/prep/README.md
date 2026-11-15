# newarticle 语料准备

`newarticle/` 是从 arXiv 批量下载的论文源码，一篇一个子目录（`<arXiv id>/`）。
进格式调研之前要先知道每篇的根 `.tex` 是哪个文件，这一步的产物就是 `manifest.tsv`。

本目录（`prep/`）只负责这件事，不涉及格式调研。格式调研的表以后另放
`newarticle/format_survey/`，两者不要混。

## 当前状态

| 项 | 数量 |
|:--|--:|
| 语料子目录 | 5614 |
| 进入 manifest | 5614 |
| 被排除 | 0 |
| 多候选根文件的论文 | 61 |
| 根文件在子目录里 | 1（2202.12876，正常） |
| 命名可疑的根文件 | 0 |

`manifest.tsv` 六列：`arxiv_id`、`pages`、`definitions`、`files`、`size`、`root_tex`。
后两列是下载时生成的，`pages` 和 `definitions` 目前恒为 0，没有填。

## 文件

| 文件 | 作用 |
|:--|:--|
| `make_manifest.py` | 生成 `../manifest.tsv`、`root_report.tsv`、`legacy_roots.txt` |
| `check_roots.py` | 检查选出来的根文件：总体统计、多候选对比、按篇打印、可疑命名 |
| `triage_excluded.py` | 给被排除的论文分类，判断能不能救回来（现在列表为空） |
| `root_report.tsv` | 每篇一行：候选数、选中项、标记、出度、全部候选、警告 |
| `legacy_roots.txt` | 被排除的论文及原因（当前为空） |
| `triage.tsv` | 已删除的 20 篇的分类记录 |

## 重跑

```bash
cd ~/gted
python3 newarticle/prep/make_manifest.py newarticle      # 重写 manifest 和两张报告
python3 newarticle/prep/check_roots.py                   # 统计 + 多候选对比 + 警告
python3 newarticle/prep/check_roots.py --paper 2103.08394
```

`make_manifest.py` 是确定性的：同样的语料重跑，输出逐字节相同（已验证）。

## 根文件怎么选

1. 候选 = 同时有 `\documentclass` 和 `\begin{document}` 的 `.tex`。
2. 去掉被别的候选 `\input`/`\include`/`\subfile` 进来的文件。
3. 剩下的按顺序挑：**路径最浅** → 拉进子文件最多 → 正文最长。

第 3 步原来把正文长度排在路径前面，于是 2103.08394 选中了
`fig/grids_OLD.tex`（241 KB 的旧版本）而不是 `main.tex`。改成路径优先后全语料
只有这一篇发生变化，已修正。

## 已删除的 20 篇

第一次扫描时 5634 个目录里有 20 篇没有可用根文件，已经整目录删除（约 2.8 MB）。
判断依据留在 `triage.tsv`：

| 类型 | 数量 | 说明 |
|:--|--:|:--|
| `\documentstyle`（LaTeX 2.09）+ `\begin{document}` | 8 | 放开检查就能读 |
| `\documentclass` 和 `\begin{document}` 分在两个文件 | 2 | 同上 |
| AmS-TeX（`\document`） | 5 | 需要另一个前端 |
| LaTeX 2.09 但没有 `\begin{document}` | 1 | 要人工看 |
| 只有章节片段 | 3 | 缺整篇结构 |

`make_manifest.py --relaxed` 还留着，它能把这 10 篇"可救"的收进来，但现在语料里
已经没有它们了，开了没有收益，只剩把 1603.08547 选错成 `tikzexternaltest.tex`
的风险（那篇随包提交了整个 pgf/TikZ 源码树，215 个 `.tex`）。**建议不要开。**
要恢复这批论文只能重新下载。

## 只做调研时不用 manifest

如果目的只是"看看论文里有哪些环境名、命令名"，不需要根文件，也不需要
manifest —— 直接把一个目录下所有 `.tex`/`.sty` 当文本扫一遍就行，因为统计
只数 `\begin{...}` 和 `\command` 的出现，不关心文档结构。

实测两种做法的差别（`survey_scope.py`）：

```bash
python3 nlprep/scripts/survey_formats.py --corpus newarticle --all-files \
        --out /tmp/sf_new_all          # 不需要 manifest
python3 newarticle/prep/survey_scope.py --corpus newarticle --multi --papers 60
```


| 语料 | 篇数 | 环境名完全相同 | 环境名总数 | 数学命令总数 |
|:--|--:|--:|:--|:--|
| `articles/` | 13 | 13/13 | 248 → 248 | 1255 → 1255 |
| `newarticle` 前 200 篇 | 200 | 199/200 | 4033 → 4034 | 19259 → 19250 |
| 多候选根文件的论文 | 60 | 46/60 | 1318 → 1345（+2.0%） | 5891 → 7642（+29.7%） |

结论：普通论文两种读法没有区别；只有目录里放了旧版本、随包提交的宏包树、
或者另一篇独立文档时，"全扫"会把它们的名字也算进来。多出来的都是真实存在的
LaTeX 命令，不是噪声，但对"这篇论文用了什么"来说是假阳性。

所以：**只要总表（有哪些名字），全扫够用，能覆盖包括被删的 20 篇在内的所有目录；
要每篇的准确计数，才需要 manifest。**

## 已知限制

- 根文件只在同目录范围解析 `\input`，`\import`/`\subimport` 和宏拼路径不跟。
- `pages`、`definitions` 两列是占位，没有任何统计。
- 判断"是不是根文件"只看有没有 `\documentclass` 和 `\begin{document}`，
  不检查文档类是否能编译。

## 来源

这份目录由上一轮对话产出，本轮回话做了整理：

- `scan_roots.py` 和 `dbg1911.py` 的功能并进 `check_roots.py`（`--summary` / `--paper`），
  两个脚本删除；`__pycache__` 删除。
- 新增 `triage_excluded.py` 和 `triage.tsv`。
- 修正了根文件的选择顺序（见上），`manifest.tsv` 因此有 1 行变化。
- `root_report.tsv` 增加 `warn` 列。
- 删除了 20 篇没有根文件的论文，`legacy_roots.txt` 清空，`triage.tsv` 保留记录。
