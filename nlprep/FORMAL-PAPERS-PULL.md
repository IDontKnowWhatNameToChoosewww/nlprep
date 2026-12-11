# 拉取清单：用 formal-papers 全量替换/扩展语料

2026-12-11。目标：把语料从"我们的 5,615 篇"换成"Google formal-papers 的约 2.5 万篇"，
用于 Lean 金标准验证。

## 要拉的三样东西

| # | 内容 | 来源 | 估算 |
|--:|:--|:--|:--|
| 1 | **论文 id 清单**（约 2.5 万个 arXiv id） | 42 个 `formal-papers-<period>` 仓库的 `arxiv/` 目录 | 几十 MB（只目录树） |
| 2 | **LaTeX 源码**（每个 id 的 `.tex`） | `https://export.arxiv.org/e-print/<id>` | **~4.3GB**，~4.5 小时 |
| 3 | **Lean 形式化**（`formalization.yaml` + `Papers/*.lean`） | 42 个仓库的 `arxiv/<id>/` | **~7–8GB** |

已有、不用重拉：PaperLib（6.8GB）、Mathlib v4.36 cache（7GB）、Lean v4.36.0 工具链。

## 1. 拉论文 id 清单（42 个仓库）

按年份的 period 仓库：`formal-papers-pre1500`、`formal-papers-1500s` … `formal-papers-2026`。

```bash
mkdir -p ~/fp-ids
cd ~/fp-ids
for repo in $(curl -s 'https://api.github.com/search/repositories?q=formal-papers+org:google-deepmind&per_page=100' \
    | python3 -c 'import json,sys; [print(r["name"]) for r in json.load(sys.stdin)["items"]]'); do
  [ -d "$repo" ] || git clone --depth 1 --filter=blob:none --no-checkout \
      "https://github.com/google-deepmind/$repo.git" "$repo"
  (cd "$repo" && git ls-tree --name-only HEAD:arxiv 2>/dev/null) >> all-ids.txt
done
sort -u all-ids.txt > ~/fp-ids/arxiv-ids.txt
wc -l ~/fp-ids/arxiv-ids.txt      # 预期 ~25,000
```

**注意**：`journals/`、`other/` 目录下的非 arXiv 论文不在本次范围（我们语料都是 arXiv）。

## 2. 拉 LaTeX 源码

arXiv 源码走 `export.arxiv.org` 的 e-print 接口（比 `arxiv.org` 对批量友好）：

```bash
# 并发 6，全局 1.7 请求/秒，403/429 自动退避
mkdir -p ~/fp-tex
python3 scripts/pull_arxiv_text.py \
    --ids ~/fp-ids/arxiv-ids.txt \
    --out ~/fp-tex \
    --workers 6 --rate 1.7
```

每个 id 的产物：`~/fp-tex/<id>/`，里面是解包后的 `.tex`/`.bbl`/图片。

**断点续跑**：脚本按"目录已存在且含 `.tex`"跳过。

## 3. 拉 Lean 形式化

```bash
# 每个 period 仓库只 checkout arxiv/<id>（需要时才拉 blob）
cd ~/fp-ids/formal-papers-2021
git checkout HEAD -- arxiv/2106.08119        # 单篇
# 或整仓库（约 150–200MB/仓库）
git checkout HEAD -- arxiv
```

## 估算

| 项 | 磁盘 | 时间 |
|:--|--:|:--|
| id 清单 | ~50MB | 几分钟 |
| LaTeX（2.5 万篇） | ~4.3GB | **~4.5 小时**（1.7 req/s） |
| Lean 全量 | ~7–8GB | 视网络，数小时 |
| **新增合计** | **~12–13GB** | |

## 拉完之后的处理

```bash
# 1. 全量管线（切分 + 选句 + 图），实测 1.4s/篇
#    25,000 篇 × 1.4s / 8 并发 ≈ 1.2 小时
python3 scripts/run_corpus.py --tex-root ~/fp-tex --workers 8

# 2. Lean 只建子集（每篇 3–8 分钟，不可全建）
#    建议先选 300–500 篇
```

## 需要的脚本（待写）

| 脚本 | 作用 |
|:--|:--|
| `scripts/pull_arxiv_text.py` | 按 id 列表并发下载 arXiv e-print，限速+退避+续跑 |
| `scripts/run_corpus.py` | 对目录下每篇跑 normalize → latex2nl → selection → doc_graph |
