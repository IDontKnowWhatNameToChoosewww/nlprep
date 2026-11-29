# leanarticle：别人已形式化的论文（TeX 源码 + Lean 仓库）

2026-11-29 建立。**只放原料，没有做任何处理**：既没有切分，也没有选句，也没有和 Lean 侧做任何对齐。

## 为什么要有这个目录

我们的语料（`newarticle/`、`articles/`、`byhandarticles/`）里**没有任何一篇有现成的形式化结果**：
拿 [Papers With Lean](https://paperswithlean.com/) 的 2,264 条和语料 5,648 个 arXiv id 比对，交集是 0
（语料以 2014–2024 已发表论文为主，被形式化的几乎全是 2026 年的新论文）。

所以要研究"拿到别人的 Lean 产物，怎样配对、怎样据它选句"，只能把几篇这样的论文单独取进来。本目录就是这些论文。

## 目录结构（2026-11-29 起按用途分开）

```
leanarticle/
  README.md              本文件
  MATCHING-INDEX.md      配对产物的索引与删除判断
  manifest.json          每篇的元数据；`split` 字段标明它属于 test 还是 dev
  dev/<arxiv_id>/        **没有**命题对照表的论文：开发、试方法、量线索覆盖用
    tex/                 arXiv e-print 解出来的 LaTeX 源码（含 .bbl/.sty/.cls/图）
    lean/                论文作者的 Lean 仓库快照（不含 .git）
    out/                 我们的切分与选句产物
    clues.jsonl          该篇每条声明的线索盘点
  test/<arxiv_id>/        **有**命题对照表的论文：只做测试，答案就来自那张表
    （同上四个子项）
  results/               配对结果：pairs.jsonl、人工核对 csv/md、指标 json、review_pairs.py
```

## 分开的规矩（2026-11-29 定）

| 桶 | 收哪些 | 允许怎么用 |
|:--|:--|:--|
| `test/` | 有"论文编号 ↔ 声明名"对照表，**且从没用来调过规则** | **只做测试**。设计方法、调规则、看案例时**不许读** |
| `dev/` | 没有对照表的，以及**用过后被污染的** | 开发用：试方法、量线索覆盖、造人工答案 |

原因：有对照表的论文自带答案，用它调规则就等于提前看答案，最后在它身上量出来的数字没有意义。

**`2611.28952` 已从 test 移到 dev**（2026-11-29）：它的 `lean/README.md` 有对照表，但 11-29 那次 14 对配对
就是用它做的，并据此定下了"只有 theorem/lemma/proposition/corollary/claim 参与编号配对"。也就是说它的答案
已经被读过、规则已经按它调过，再拿它当测试样本，量出来的分数是开发分数。

现在的 `test/` 只有 **`2611.33504`**。它的 `labels.json` 已经做出来了（见下面的"编译与标签表"），
**32 个标签、其中 8 个是定理类**，所以它现在是可用的测试样本；只是样本量太小，说明不了统计意义，
要补得从 `nlprep/out/public-lean/table_repos.json`（14 个对照行 ≥10 的仓库）里再取几篇进来，
**在方法冻结之前不要读它们的对照表**。

## 收进来的五篇

| 桶 | arXiv | 标题 | 仓库 | 许可证 | 源码 | `.lean` 文件 |
|:--|:--|:--|:--|:--|--:|--:|
| `dev` | [2611.29848](https://arxiv.org/abs/2611.29848) | Circle-Pattern Linear Systems for the Twenty Trivalent Delaunay Types | [armandorodado/weierstrass-delaunay](https://github.com/armandorodado/weierstrass-delaunay) | MIT | 1 个 .tex | 2 |
| `dev`（污染） | [2611.28952](https://arxiv.org/abs/2611.28952) | Nilpotent tridiagonal matrices with entries in {-1,0,1} | [marcelbtec/nilpotent-tridiagonal](https://github.com/marcelbtec/nilpotent-tridiagonal) | Apache-2.0 | 1 个 .tex | 16 |
| `dev` | [2611.32796](https://arxiv.org/abs/2611.32796) | Higher Order Unfitted Discontinuous Galerkin Methods in Space and Time | [fabianheimann/st_dgdg_release](https://github.com/fabianheimann/st_dgdg_release) | MIT | 12 个文件 | 24 |
| `test` | [2611.33504](https://arxiv.org/abs/2611.33504) | The Whitney sphere and tori as self-shrinkers | [micah541/HSLflow-Whitney](https://github.com/micah541/HSLflow-Whitney) | MIT | 1 个 .tex | 144 |
| `dev` | [2611.27001](https://arxiv.org/abs/2611.27001) | Moonshine Conjecture Formalized | [jcguu95/moonshine-conjecture](https://github.com/jcguu95/moonshine-conjecture) | 见仓库 | 7 个 .tex | 45 |

选这五篇的条件：论文里有 Lean 形式化、仓库在 GitHub、仓库体积小（45–468 KB；`2611.27001` 的体积没能查到）、
许可证明确。下表按 `split` 分桶：`test` 有对照表且未用于调规则、只做测试；`dev` 无对照表或已被污染、开发用。

**`2611.27001` 是补进来的**：它在选材阶段的富化数据（`repo_meta.json`，含体积和许可证）里被 GitHub 的
60 次/小时限额截断了，而下载脚本当时只读那份文件，于是被跳过。现在脚本在缺条目时**回落到 644 篇清单里
原始的 `repo` 地址**，分支名按 `main` 试。所以它的 `size_kb` 和 `license` 在 `manifest.json` 里是 `null`，
`license` 一栏在上表里写"见仓库"。

这一篇的形态和其它四篇不同：它的说明是"连接 VOA 与 CFSG 两个仓库、迁移 Lean/Mathlib 版本、搭 Griess 代数桥"，
**更像把已有形式化拼起来**，不是从零形式化这篇论文；仓库里还有若干 `*Audit.lean`。当样本用时要单独看。

## 编译与标签表

配对要用到"印出来的编号 → 标签"，它来自 LaTeX 编译产物 `.aux` 里的 `\newlabel`：

```
\newlabel{thm:main}{{1}{3}{}{}{}}      % 标签 thm:main 印出来是 1
```

`nlprep/out/public-lean/aux_labels.py` 为每篇生成 `out/labels.json`（`labels`：标签→编号；
`by_number`：编号→标签，一个编号常同时属于命题和公式，要按环境种类消歧）。它的做法是复制整棵 `tex/` 到临时目录、
编译两遍、读 `.aux`；**不改 `tex/` 原件**。

| 论文 | 标签 | 定理类 | 说明 |
|:--|--:|--:|:--|
| `dev/2611.27001` | 7 | 0 | 只有节标签；`main.tex` 用 `\input{tex/sections/...}`，解包时必须保留目录 |
| `dev/2611.28952` | 48 | 12 | 直接编译通过 |
| `dev/2611.29848` | 45 | 19 | 缺 `elsarticle.cls`；从 CTAN 取源码包后用 `latex elsarticle.ins` 生成 |
| `dev/2611.32796` | 216 | 0 | 缺 `ulem.sty`；从 CTAN 直接取该文件（216 个多是公式与节标签） |
| `test/2611.33504` | 32 | 8 | 缺 `newtx.sty`；**去掉 `\usepackage{newtx}` 后编译成功**，字体不影响编号 |

装宏包的做法：本机是 Debian 的 TeX Live 2023、没有 sudo，`tlmgr` 因跨版本被拒，所以把包放进用户树
`~/texmf/tex/latex/<包名>/` 再 `mktexlsr ~/texmf`。`newtx` 是个例外：它 `\input{binhex}`，而 CTAN 的新版和
TeX Live 2023 版**都不带这个文件**，装不完整；但这一篇同时装了 `lmodern`，去掉 `newtx` 只改字体、不改编号，
所以直接去掉更省事——`aux_labels.py` 就是这么做的（把去掉的宏包记在 `note` 里）。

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
