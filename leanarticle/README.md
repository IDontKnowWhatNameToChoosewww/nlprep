# leanarticle：别人已形式化的论文（TeX 源码 + Lean 仓库）

2026-11-29 建立。**只放原料，没有做任何处理**：既没有切分，也没有选句，也没有和 Lean 侧做任何对齐。

## 为什么要有这个目录

我们的语料（`newarticle/`、`articles/`、`byhandarticles/`）里**没有任何一篇有现成的形式化结果**：
拿 [Papers With Lean](https://paperswithlean.com/) 的 2,264 条和语料 5,648 个 arXiv id 比对，交集是 0
（语料以 2014–2024 已发表论文为主，被形式化的几乎全是 2026 年的新论文）。

所以要研究"拿到别人的 Lean 产物，怎样配对、怎样据它选句"，只能把几篇这样的论文单独取进来。本目录就是这些论文。

## 目录结构

```
leanarticle/
  manifest.json          每篇的元数据：arXiv id、标题、仓库、分支、压缩包 sha256、许可证、文件统计
  <arxiv_id>/
    tex/                 arXiv e-print 解出来的 LaTeX 源码（含 .bbl/.sty/.cls/图）
    lean/                论文作者自己那个 Lean 仓库的压缩包快照（不含 .git）
```

## 收进来的四篇

| arXiv | 标题 | 仓库 | 许可证 | 源码 | `.lean` 文件 |
|:--|:--|:--|:--|--:|--:|
| [2611.29848](https://arxiv.org/abs/2611.29848) | Circle-Pattern Linear Systems for the Twenty Trivalent Delaunay Types | [armandorodado/weierstrass-delaunay](https://github.com/armandorodado/weierstrass-delaunay) | MIT | 1 个 .tex | 2 |
| [2611.28952](https://arxiv.org/abs/2611.28952) | Nilpotent tridiagonal matrices with entries in {-1,0,1} | [marcelbtec/nilpotent-tridiagonal](https://github.com/marcelbtec/nilpotent-tridiagonal) | Apache-2.0 | 1 个 .tex | 16 |
| [2611.32796](https://arxiv.org/abs/2611.32796) | Higher Order Unfitted Discontinuous Galerkin Methods in Space and Time | [fabianheimann/st_dgdg_release](https://github.com/fabianheimann/st_dgdg_release) | MIT | 12 个文件 | 24 |
| [2611.33504](https://arxiv.org/abs/2611.33504) | The Whitney sphere and tori as self-shrinkers | [micah541/HSLflow-Whitney](https://github.com/micah541/HSLflow-Whitney) | MIT | 1 个 .tex | 144 |
| [2611.27001](https://arxiv.org/abs/2611.27001) | Moonshine Conjecture Formalized | [jcguu95/moonshine-conjecture](https://github.com/jcguu95/moonshine-conjecture) | 见仓库 | 7 个 .tex | 45 |

选这五篇的条件：论文里有 Lean 形式化、仓库在 GitHub、仓库体积小（45–468 KB；`2611.27001` 的体积没能查到）、
许可证明确。

**`2611.27001` 是补进来的**：它在选材阶段的富化数据（`repo_meta.json`，含体积和许可证）里被 GitHub 的
60 次/小时限额截断了，而下载脚本当时只读那份文件，于是被跳过。现在脚本在缺条目时**回落到 644 篇清单里
原始的 `repo` 地址**，分支名按 `main` 试。所以它的 `size_kb` 和 `license` 在 `manifest.json` 里是 `null`，
`license` 一栏在上表里写"见仓库"。

这一篇的形态和其它四篇不同：它的说明是"连接 VOA 与 CFSG 两个仓库、迁移 Lean/Mathlib 版本、搭 Griess 代数桥"，
**更像把已有形式化拼起来**，不是从零形式化这篇论文；仓库里还有若干 `*Audit.lean`。当样本用时要单独看。

## 怎么取的

| 原料 | 方式 |
|:--|:--|
| LaTeX 源码 | `https://arxiv.org/e-print/<id>`；gzip 解开后按扩展名挑出 `.tex/.bbl/.bib/.sty/.cls/.png/.jpg/.pdf/.eps`；不保留原始压缩包 |
| Lean 仓库 | `https://codeload.github.com/<owner>/<repo>/tar.gz/refs/heads/<branch>`，解到 `lean/` |

**为什么不用 `git clone`**：本机对 github.com 的 git 协议经常被 TLS 断开（`GnuTLS recv error (-110)`）；
GitHub API 又有未认证的 60 次/小时限额，选材阶段已经用完。codeload 的压缩包两条都不碰，稳定。

**可复现性**：`manifest.json` 里的 `repo_archive_sha256` 是下载到的那个 tar.gz 的 sha256，
`repo_ref` 是分支名。GitHub 的压缩包按分支取，分支移动后内容会变，sha256 用于发现这种变化。

## 注意

- **许可证**：四篇都是 MIT / Apache-2.0，允许复制；`manifest.json` 里逐篇记了 `license` 和来源 URL。
  这些文件属于原作者，**不在本仓库的 MIT 许可范围内**。
- **不加工**：本目录不做清洗、不改文件名、不删文件。要处理时另建输出目录，不要就地改。
- 体积 8.9 MB，会随篇数增长；四篇里 `.lean` 最多的一篇是 144 个文件。

## 复现

```sh
cd /home/roger/gted/nlprep/out/public-lean
python3 pick_papers.py        # 从 644 篇的清单里挑仓库（需要 GitHub API 次数）
python3 download_papers.py    # 按 PICKS 下载 tex 与 lean
```

选哪几篇由 `download_papers.py` 顶部的 `PICKS` 决定；`tex` 已存在时会跳过，方便追加。
