# 两个仓库的分工

2026-11-24 定，2026-12-08 修订。**改动只写在 `gted` 里；`fornlprep/` 是对照用的标准仓库，平时只拉取。例外：可以把**纯代码分支**推到作者仓库（见 §推代码到作者仓库）。**

## 两个仓库是什么关系

| | `gted`（本仓库） | `fornlprep/`（标准仓库） |
|:--|:--|:--|
| 位置 | `/home/roger/gted`，自己的 git 仓库（远程 `IDontKnowWhatNameToChoosewww/nlprep`） | `/home/roger/gted/fornlprep`，`gted/.gitignore` 里已忽略，是另一个仓库的检出 |
| 远程 | `IDontKnowWhatNameToChoosewww/nlprep` | `yuejingrui/Latex-Natural-Language-Preprocessor`（作者） |
| 角色 | **我们所有改动的落点**：切分层的本地副本、下游脚本、语料工具、文档、实验 | **参照物**：作者发布的那一版，用作对比与同步来源 |
| 允许的操作 | 读、写、提交 | **只 `git pull`**，不写、不提交、不推送 |

## 为什么这样分

1. **作者在同一个分支上持续推送。** 11-24 一天就推了 3 个提交（合计 +3,137 行）。我们在 `fornlprep` 里改东西，每次拉取都要处理冲突，而且我们推上去的分支会被作者的提交覆盖掉上下文。
2. **我们需要语料和实验，作者不需要。** `gted` 跟踪 `articles/` 144 篇、`newarticle/` 21 篇、`byhandarticles/` 7 篇；`fornlprep` 是纯代码包，不该有这些。
3. **两边的测试集合不同。** `gted/nlprep/tests` 有 29 个套件（含依赖语料的探针），`fornlprep/tests` 只有 12 个（能脱离语料跑的）。混在一起会让两边的"全绿"含义不一致。

## 日常怎么做

```sh
# 1. 同步标准仓库（只拉取）
cd /home/roger/gted/fornlprep && git pull --ff-only

# 2. 把标准仓库的切分层复制到 gted（这是唯一允许的同步方向）
cd /home/roger/gted
python3 nlprep/scripts/check_splitter_sync.py          # 先看差在哪
for f in scripts/normalize.py scripts/latex2nl.py …; do cp fornlprep/$f nlprep/$f; done

# 3. 改动写在 gted
#    … 编辑 nlprep/scripts/*、nlprep/*.md、nlprep/tests/*
cd /home/roger/gted && git add -A && git commit

# 4. 在 gted 里验证
python3 nlprep/tests/run_all.py                        # 29 个套件
```

**不要**做的事：

- 不在 `fornlprep/` 里 `git add` / `commit` / `push`；
- 不在 `fornlprep/` 里改代码或文档；
- 不把 `gted` 的语料、实验产物拷进 `fornlprep`。

## 推代码到作者仓库（2026-12-08 起）

作者仓库 `yuejingrui/Latex-Natural-Language-Preprocessor` 接受**纯代码分支**，规则见
`SELECTION-UPSTREAM.md` §1。推之前必须满足：

| 要求 | 说明 |
|:--|:--|
| **base 是作者当前 main** | 先 `git fetch origin`，从 `origin/main` 建分支；base 不是它的祖先会把作者的提交显示成删除 |
| **只带代码** | `nlprep/scripts/*.py`、`nlprep/tests/*.py`、`nlprep/data/*.json`（词表/配置） |
| **不带过程文档** | `TREE-PLAN.md`、`AUDIT.md`、`REVIEW.md`、`HANDOVER.md` 等 30+ 个根目录文档 |
| **不带我们语料的数字** | 调研产物、标注、真值（`out/`） |
| **不带答案与配置** | `judgements*.json`、`name_answers.json`、`selection_gold.jsonl`、`model_config.json` |
| **不带语料** | `articles/`、`newarticle/`、`byhandarticles/` |
| **路径可移植** | 脚本里不能有 `/home/roger`；用 `__file__` 推导仓库根、`expanduser("~/...")` |

推法：

```sh
cd /home/roger/gted/fornlprep
git fetch origin
git checkout -B <branch> origin/main
# 只拷 scripts/tests/data，然后 commit
git push --force-with-lease origin <branch>
```

当前已推：`edge-pipeline-2026-12`（命题间依赖管线，110 文件，+0 删除）。

## 同步清单

`nlprep/scripts/check_splitter_sync.py` 按 sha256 比对两边都有的 17 个文件（8 个脚本 + 9 个数据表），
不一致就报 `DIFF`。它只在 `fornlprep/` 存在时运行。

**它现在报 5 个不同**（2026-11-24 拉取后）：

| 文件 | 差异原因 |
|:--|:--|
| `scripts/normalize.py` | 作者的 `8c5e376`（记号与内容边界）、`5a7ab47` 改过 |
| `scripts/latex2nl.py` | 同上 + `51a4a7d` |
| `scripts/verify_output.py` | 同上 |
| `data/name_answers.json` | `8c5e376` 改过 |
| `data/slot_roles.json` | `5a7ab47` 改过 |

另外 `fornlprep/scripts/` 新增了三个文件、`fornlprep/tests/` 新增了四个文件，`gted/nlprep` 里还没有：
`manual_review.py`、`review_labels.py`、`rule_reviews.py`，以及 `test_conditional_acceptance.py`、
`test_preservation.py`、`test_source_order.py`、`test_split_contract.py`、`test_tex_execution.py`。

同步时要注意：这三个新脚本是**切分层的**（在 `fornlprep/scripts/` 下），但只有 `pipeline/` 的下游脚本会用到它们；
`gted/nlprep` 要不要跟着带，取决于我们是否也在本地跑那套复核流程。

## 同步时容易踩的坑

| 坑 | 说明 |
|:--|:--|
| `gted/nlprep/tests` 的探针按路径找 `scripts/` | 复制脚本后要跑 `tests/run_all.py`（29 套件），不能只跑 fornlprep 的那 12 个 |
| 两边的 `run.sh` / `run_pipeline.sh` 不是一回事 | `fornlprep/run.sh` 是包内入口；`gted/nlprep/scripts/run_paper.sh`、`pipeline/scripts/run_pipeline*.sh` 是另一套。同步脚本不要顺带覆盖 shell 入口 |
| `data/` 里的答案表两边都会变 | `name_answers.json`、`slot_roles.json` 作者在改，我们也在改；同步前先看 `check_splitter_sync.py` 的输出，别盲目 `cp` 覆盖掉我们的答案 |
