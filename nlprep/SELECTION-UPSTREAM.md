# 不依赖 Lean 的选句：推到上游仓库的适配方案

2026-11-29。**本文只是方案，没有改任何代码，也没有动 `fornlprep/`。**

"推上去"在本文指：把 gted 里做好的选句（论文 → `selection.jsonl`，不依赖任何 Lean 仓库）整理成
作者仓库 [yuejingrui/Latex-Natural-Language-Preprocessor](https://github.com/yuejingrui/Latex-Natural-Language-Preprocessor)
能直接收的形式。按 `WORKFLOW.md`，`fornlprep/` 只拉不推，本地克隆里**不提交**；交付形式见 §6，需要你定。

## 0. 现状（只读核对，2026-11-29）

| 项 | 值 |
|:--|:--|
| 选句代码 | `nlprep/scripts/selection.py` 743 行，**只用标准库**；`nlprep/scripts/ask_select.py` 292 行，依赖 `pending_names` |
| 代码里与 Lean 的关系 | 无。`selection.py` 里唯一的 "pair" 指"两条命题互为重述" |
| 门禁 | `probe_select` 40 条全绿、`run_all` 30/30；danmark 端到端跑通（57 命题、576 题） |
| 切分层同步 | `check_splitter_sync.py`：18 个相同、1 个不同（`data/issue_kinds.json`），0 个缺失 |
| 作者仓库 | 分支 `merge/nlprep-2026-11`，远端最新 `8f1cc47` |
| 本地 `fornlprep/` | **领先 4、落后 1**：4 个提交不是作者的（另一个会话在 11-25 写的 `select:*` 种类登记），作者那 1 个文档提交没拉 |

## 1. 要推的东西与不推的东西

| 推 | gted 里的位置 | 放到作者仓库的位置 | 说明 |
|:--|:--|:--|:--|
| 选句 | `nlprep/scripts/selection.py` | `scripts/selection.py` | 确定性、只读切分产物，和 `latex2nl.py` 同层 |
| 关键词表 | `nlprep/data/selection_markers.json`（48 KB） | `data/selection_markers.json` | `selection.py` 按 `../data/` 相对路径读，位置不用改 |
| 账本种类 | `nlprep/data/issue_kinds.json` 里的 7 个 `select:*` | `data/issue_kinds.json` | 作者远端**一个都没有**；本地那 6 个来自未推的旁路提交，不能当作已在上游 |
| 提问与回填 | `nlprep/scripts/ask_select.py` | `pipeline/scripts/ask_select.py` | 调模型的脚本在作者仓库都放 `pipeline/scripts/`（与 `ask_roles.py` 同层） |
| 探针 | `nlprep/tests/probe_select.py` | `tests/` | 要去掉写死的路径（§3），并登记进 `tests/run_all.py`。`probe_tail_roles.py` **不属于选句**（它测的是 `roles.py` 的公式角色），本次不带 |
| 说明 | `nlprep/upstream/SELECTION.md`（已写，2026-11-29） | `SELECTION.md` | 见 §4；按作者仓库的路径写命令，作者文档的风格（中文、表格为主） |

| 不推 | 原因 |
|:--|:--|
| `data/selection_gold.jsonl`（1.6 MB） | 从我们 100 篇语料生成，作者仓库没有这批论文，打分跑不起来 |
| `out/selection-survey/` 全部 | 调研脚本，12 个写死 `/home/roger`，依赖我们的语料 |
| `SELECTION-PLAN.md`、`PROSE-SURVEY.md` | 981 行、带大量过程史和我们语料的数字；作者需要的是用法和规则 |
| `leanarticle/`、`AUTOFORMALIZE-TEST.md`、`PAIRING-TEST.md`、`LEAN-PAIRING-PLAN.md` | 依赖 Lean，不在本次范围 |
| 任何 `selection_answers.json`、模型缓存、`model_config.json` | 答案属于具体论文；配置里有密钥 |

## 2. 代码要改的地方

| # | 文件 | 改什么 | 为什么 |
|--:|:--|:--|:--|
| 1 | `ask_select.py` | 调 `selection.py` 的路径从 `os.path.join(HERE, "selection.py")` 改成仓库根下的 `scripts/selection.py`（按 `HERE/../../scripts/` 算） | 两个文件在作者仓库不再同目录 |
| 2 | `ask_select.py` | `import pending_names` 改为用作者仓库 `pipeline/scripts/pending_names.py`，**不带我们那份过去** | 作者那份更新（1,015 行 vs 965 行，多一个 `positive_count`）；`ask_select` 只用 `backend_config`、`call_model`、`_json_from`，两边都有 |
| 3 | `selection.py` | 不用改；核对它读的切分字段（`section_scope`、`enclosing_units`、`content_kind`、公式 `role`、`split_status.json`）在作者的切分产物里都有 | 切分层 18/18 同步，预期都在；要在干净克隆里实测一次 |
| 4 | `probe_select.py` | `GTED = "/home/roger/gted"` 换成按 `__file__` 推出的仓库根；`/tmp/probe_select` 换成 `tempfile.mkdtemp()` | 写死的绝对路径在别人机器上必坏，也不该出现在公开仓库 |
| 5 | `ask_select.py` 文件头 | **已修（11-29）**："Answers are checkpointed after every batch" 改成"every fifth batch"，与代码一致 | 说明与实现不一致 |
| 6 | 作者的 `tests/run_all.py` | 加上两个探针 | 否则作者跑全套时不会测到选句 |
| 7 | `data/issue_kinds.json` | 加 7 个 `select:*`（含 `select:paragraph-pending`），`gate` 与说明照 gted。**gted 这边（11-29 已修）**：`select:role-pending` 的说明原来还写着已不存在的 `selection_role_todo.json`，已改成 `selection_llm_todo.json` | 选句写的账本种类不登记会被作者的校验当成未知种类 |
| 8 | `selection.py` 规则 6 | **已修（11-29）**。`from_here` 原来用 `qid("convention_scope", …, "How far does this convention apply?")` 去查答案，但出题时的问题原文更长、还带了 `extra=low`，两个 id 永远不相等（实测 `ab9612c2…` vs `177fe60a…`），所以 `from-here` 一律被当成 `section`，约定被挂到它**之前**的命题上。现在直接用 `_question` 返回的答案 | 选句结果错误（约定作用域被放大） |
| 9 | `selection.py` `certain_role` | **已修（11-29）**：结论词"紧接条目前不判"的检查写了两遍，删掉一份 | 重复代码 |

可选、不建议这次做：在作者的 `run.sh` 里加一步选句。`run.sh` 现在只做切分，选句要不要进默认流程应由作者决定，
先作为独立命令提供。

### 2.1 第 8 条的验证（先红后绿）

探针里加了两条夹具与两条检查：

| 检查 | 内容 |
|:--|:--|
| 26 | 约定句 `s26` 夹在 `thm:before` 与 `thm:after` 之间、答 `from-here` 时，只挂到 `thm:after` |
| 27 | 同一个问题答 `section` 时，两条命题都挂上——用来说明第 26 条不是恒真 |

实测：把 `from_here` 退回旧写法，第 26 条 **RED**（`before` 和 `after` 都挂上了 `s26`）；
恢复修复后 42 条全绿。`run_all` 30/30，切分层同步仍是"18 相同、1 不同（`issue_kinds.json`）"。

## 3. 探针要满足的条件

- 不依赖我们的语料：夹具全部内嵌在探针里（`probe_select.py` 现在就是内嵌夹具，只是路径写死）；
- 不调模型：问答部分只测"出题、合并、缓存按题目 id 失效"，答案用夹具里写好的；
- 在作者仓库根目录 `python3 tests/run_all.py` 能直接跑，不需要环境变量。

## 4. 给作者的说明 `SELECTION.md`（已写：`nlprep/upstream/SELECTION.md`，99 行）

| 节 | 内容 |
|:--|:--|
| 做什么 | 从切分产物里挑出命题，产出 `selection.jsonl`；能机械定的才定，其余出题给模型 |
| 怎么跑 | `python3 scripts/selection.py --run OUT --paper ID`；`python3 pipeline/scripts/ask_select.py --run OUT --answer` / `--merge` |
| 产物 | `selection.jsonl`、`selection_llm_todo.json`、`selection_prose.jsonl`、`selection_todo.json`、`selection.meta.json` 各一行说明 |
| 规则 | 规则 1–10 各一两句；"确定才机械、其余交模型"的原则；关键词表只收 `certain` |
| 题的种类 | `role`、`purpose`、`nested`、`context`、`convention_scope`、`restated`、`paragraph`，各给选项集 |
| 账本 | 7 个 `select:*` 的含义 |
| 已知限制 | 机械角色的语义精确率只有模型判，没有人工抽检；`paragraph` 题模型保留率低于人工 |

数字只写规则本身的，**不写我们 100 篇语料上的统计**——作者没有那批论文，没法复核。
已写好的版本按"推上去之后"的路径写（`scripts/selection.py`、`pipeline/scripts/ask_select.py`），
§2 的改动做完之前，这些命令在 gted 里还不能照抄。§2 第 8 条修好之前，说明里约定范围那一行描述的是**应有**行为。

## 5. 推之前的验收

在**作者远端 `8f1cc47` 的干净克隆**里（不是本地 `fornlprep/`，它有旁路提交）打上补丁后：

| 项 | 要求 |
|:--|:--|
| `python3 tests/run_all.py` | 作者原有的全部通过 + 新加的两个探针通过 |
| 端到端 | 作者 README 里的示例论文跑 `run.sh` → `selection.py`，不报错 |
| 与 gted 一致 | 同一篇论文（danmark）在两边的 `selection.jsonl` **逐字节相同** |
| 路径 | 补丁里没有 `/home/roger`、`/tmp/`、`gted` |
| 密钥与答案 | 补丁里没有 `model_config.json`、`*_answers.json`、缓存 |
| 账本 | 作者的种类校验认得全部 7 个 `select:*` |

## 6. 要你定的三件事

1. **交付形式**：
   - (a) 从作者仓库 fork 一份，在 fork 上开分支提 PR（推荐：作者能逐行审，不碰本地 `fornlprep/`）；
   - (b) `git format-patch` 生成补丁交给作者；
   - (c) 只推到 gted 自己的远端，作者自己来取。
2. **本地 `fornlprep/` 那 4 个旁路提交怎么处理**：它们和这次要推的 `select:*` 登记内容重叠。
   建议先把本地 `fornlprep/` 重置回作者远端（会丢掉那 4 个提交，内容在 gted 里都有），
   以后只从作者远端拉。这一步需要你同意。
3. **这次推不推 `ask_select.py`**：只推 `selection.py` 也能用（产出待答题目），模型问答部分可以下一轮再推；
   好处是第一个 PR 只有确定性代码，作者审起来简单。

## 7. 顺序

1. 你定 §6 的三件事；
2. 处理本地 `fornlprep/` 的分叉（若同意重置）；
3. 在 gted 里按 §2 改好代码与探针，gted 自己的门禁先过；
4. 写 `SELECTION.md`；
5. 在作者远端的干净克隆里按 §5 验收；
6. 按 §6 的交付形式提交。
