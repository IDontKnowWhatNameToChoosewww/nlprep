# nlprep — LaTeX 数学论文 → 解析器输入 + 公式表

预处理层：把一篇数学论文的 `.tex` 变成两份东西，喂给 DepCCG / SPRING 这类解析器。

- **句子流**：一句一行，公式位置换成 `MATHn`、引用换成 `REFn`；
- **公式表**：每个公式的原文、展开式、类型（行内/display/引用）、角色、上下文，以及它在句子里的占位符。

目标不是"读懂数学"，而是给下游**干净、可追溯**的结构。

> **两个仓库的分工**：本仓库（`gted`）是改动的落点；同目录下的 `fornlprep/` 是作者发布的标准仓库，
> **只 `git pull`，不修改、不提交、不推送**。规则与同步步骤见 [WORKFLOW.md](WORKFLOW.md)。

---

## 1. 环境

| 项 | 要求 |
|:--|:--|
| Python | ≥ 3.8，**管线只用标准库** |
| TeX | 可选：`tex_oracle.py --build` 重建 `data/tex_names.json` 时才要 |
| DepCCG | 可选：`~/venvs/depccg/bin/python`（解析器适配器，见 §7） |

所有脚本的默认路径都相对**脚本自身**解析，在哪个目录下跑都一样。

```sh
cd ~/gted
sh nlprep/nlprep.sh paper ../paper.tex out/paper --no-ask   # 只跑管线，不问模型
```

---

## 2. 一条命令

```sh
sh nlprep/nlprep.sh paper  PAPER.tex [OUT] [--no-ask] [--no-names] [--clean]
sh nlprep/nlprep.sh corpus [--limit N] [--step S] [--out DIR]
sh nlprep/nlprep.sh check  [--quick]
sh nlprep/nlprep.sh status
sh nlprep/nlprep.sh verify OUT
sh nlprep/nlprep.sh clean  [OUT ... | all]
sh nlprep/nlprep.sh names  [--report]
```

| 命令 | 做什么 |
|:--|:--|
| `paper` | 一篇的整条链：归一化 → 句子/公式 → 词表 → 角色 → 四类问答题 → 合并答案 → 保真门 → 汇总 |
| `corpus` | 同一套流程跑 `newarticle/`（默认输出 `runs/corpus`） |
| `check` | 各脚本 `--self-test` + `tests/run_all.py`（40 个套件） |
| `status` | 磁盘上 `test-*/` 的运行，各多少句/公式、多少未答 |
| `verify` | 对一次运行跑 `verify_output.py --strict` |
| `clean` | 删运行产物 |
| `names` | 汇总全语料的未知名（`pending_names.py --report`） |

想看每一步在做什么，或者只想先问几道题，用分步版：

```sh
sh nlprep/scripts/run_paper_llm.sh PAPER.tex OUT [--dry-run] [--limit N] [--no-ask]
```

它和 `nlprep.sh paper` 走同一条链（含提问，**不跑 DepCCG**），但逐段打印、可以只问前 N 道
（`--limit`）、可以只看题不发请求（`--dry-run`）、答案文件已在 `OUT` 里就自动续问。


**退出码**（一篇运行结束时）：

| 码 | 含义 | 下游 |
|--:|:--|:--|
| **0** | 干净：没有待答题，也没有硬失败 | 可以进下一步 |
| **3** | 有待答题（构造/槽/句界/角色/名字/条件式/人工表之一） | 不算失败；答完重跑变 0 再进 |
| **1** | 失败：`verify_formulas` 或 `verify_output` 的硬检查不过 | 必须查 |

这是 `DECISIONS.md` D11 定的三级。

---

## 3. 链上四段

| 段 | 脚本 | 输入 → 输出 |
|:--|:--|:--|
| 归一化 | `normalize.py` | `.tex` → `normalized.tex`（宏展开、环境归类、删除排版/注释、`\ensuremath` 保留、`stats`） |
| 句子与公式 | `latex2nl.py` | `normalized.tex` → `sentences.jsonl`、`formulas.json`、`unresolved.log` |
| 词表 | `lexicon.py` | `formulas.json` → `paper_lexicon.json`（并置读法、符号、构造） |
| 角色 | `roles.py` | `formulas.json` + `sentences.jsonl` → `roles.json`（条件/命题/名词/分段…） |

第 2、3、4 段不是模型：判不了的东西写进**待答文件**，由人或模型回答后合并回来。

### 待答与合并（四个队列 + 条件式 + 人工表）

| 队列 | 生成 | 回答/合并 |
|:--|:--|:--|
| `construction_todo.json`（并置读法） | `lexicon.py` | `ask_lexicon.py` → `--merge-answers`，或 `--export-pending`/`--merge-answers` |
| `slot_todo.json`（`\text{…}` 槽角色） | `latex2nl.py` | `ask_slots.py` → `--merge-slot-answers` |
| `sentence_todo.json`（句界 join/split） | `latex2nl.py` | `ask_boundaries.py` → `--merge-sentence-answers` |
| `role_todo.json`（公式角色） | `roles.py` | `ask_roles.py` → `roles.py --merge-answers` |
| `names_todo.json`（未知名） | `run_paper.sh` | `pending_names.py --merge`，或模型 `--answer-with-model` |
| `conditional_todo.json`（`\if*` 分支） | `latex2nl.py` | 手工答 `branch1`/`branch2`/`both` |
| `human_todo.json`（策略/源码错/拒答） | 各段 | `human.py --from-issues/--from-names/--from-roles` 汇总 |

`run_paper.sh` 在重跑时会自动合并 `OUT/*_answers.json`（存在就带上）；`--no-ask` 只跳过"问模型"，
不跳过合并。

---

## 4. 产物

| 文件 | 内容 |
|:--|:--|
| `normalized.tex` | 归一化后的中间文本（出问题先看它） |
| `normalize-stats.json` | 各类统计：删除量、未知环境、`outside_vocabulary`、`kept_macros` |
| `sentences.jsonl` | 一句一行：`sid`、`text`、`tokens`、`section`、`part`、`unit`、`flags` |
| `sentences.txt` / `sentences.tok.txt` | 纯文本与分词版 |
| `formulas.json` | 公式表：`id`、`kind`、`raw`、`expanded`、`role`、`flags`、`label`、`ref_target` |
| `paper_lexicon.json` | 并置构造、读法、来源、`status`（`settled_*`/`open`） |
| `roles.json` | 公式角色与判据；`--reanchor` 的结果 |
| `issues.json` | **账本**：每个 kind 的计数、`hard` 数、逐条 `entries` |
| `unresolved.log` | latex2nl 判不了的行（逐类） |
| `parses.jsonl` | DepCCG 解析（仅 §7 跑过时有） |

## 5. 固定数据（`data/`）

| 文件 | 内容 |
|:--|:--|
| `latex_lexicon.json` | LaTeX 层词表（符号、运算符、名称类别） |
| `tex_names.json` | 从 TeX 读出的命令含义（`kind`/`class`/`action`） |
| `name_answers.json` | 名字层的答案（全局 `names` + 按篇 `papers`） |
| `name_overrides.json` | **人工更正**：覆盖 `tex_names.json` 的判读（`origin=override`） |
| `env_classes.json` | 环境名 → 类（display/statement/grid/list/float/diagram/text_block…） |
| `slot_roles.json` | `\text{…}` 短语的角色 |
| `judgements.json` / `judgements_roles.json` | 并置读法 / 公式角色的已答判定 |
| `issue_kinds.json` | 账本 kind 注册表：`gate`（hard/soft/none）与 `route`（去哪） |

新增 kind 必须先在 `issue_kinds.json` 注册；未注册的 `record()` 会抛错。

---

## 6. 检查与报告

```sh
python3 nlprep/scripts/verify_output.py OUT          # C1–C16，写 OUT/issues.json
python3 nlprep/scripts/verify_formulas.py OUT        # 数字/命令/控制符号的保真
python3 nlprep/scripts/ledger_baseline.py 'runs/*' --verify -o out/ledger-baseline.md
python3 nlprep/scripts/split_audit.py --run 'test-*/*' -o out/split-audit-baseline.md
python3 nlprep/scripts/audit_displays.py --jobs 16 -o out/corpus-audit
```

- **硬检查**（不过即 rc 1）：C1 句子切断、C2 句中有控制字、C3 裸花括号、C6 公式体里有 `$`、
  C9 公式体像散文、C10 嵌套 `\begin`、C12 引用括号、C14 词表外名字；
- **软检查**（只列不卡）：C4 短句、C5 括号、C7 行内公式、C8 标题、C11、C13、C16。
- 当前基线（2026-11-20）：**22 篇 hard 0**（`out/ledger-baseline.md`）；
  全语料审计 5,614 篇：**0 个空 display、0 个公式体带 `$`**（`out/corpus-audit/report.md`）。

## 7. DepCCG 适配器（可选，已决定不修）

```sh
~/venvs/depccg/bin/python nlprep/scripts/parse_depccg.py --run OUT --processes 12
```

在进程内跑 DepCCG（`tag_batchsize=1`，结果与 CLI 一致），写 `parses.jsonl` + `parses.meta.json`。
`verify_output` 会把解析结果并进账本（`parse:failed`/`parse:leaf_mismatch`/`parse:coverage`）。
规格与已知问题见 `DEPCCG.md`、`DEPCCG-ISSUES.md`；**按 2026-11-20 的决定，解析层的待办不修**。

## 8. 测试

```sh
python3 nlprep/tests/run_all.py        # 40 个套件：探针 + 单元 + 端到端
```

单个套件直接跑，例如 `python3 nlprep/tests/probe_audit.py`（39 条）。改代码前先跑一遍基线，
改完再跑一遍，两次都绿才提交。

---

## 9. 目录与文档

```
nlprep/
├── README.md            本文：用法
├── WORKFLOW.md          两个仓库的分工与同步步骤
├── TREE-PLAN.md         总计划（§6.8 是命题间依赖）
├── EDGE-PIPELINE.md     命题间依赖管线：三条路径、分支、数字
├── JEV.md               Jev 变体（类型化决策模型）
├── EDGE-SURVEY.md       依赖边调研：召回优先的方法与停表
├── SURVEY-METHOD.md     "确定边"的零反例方法
├── SELECTION-PLAN.md    选句层计划
├── SELECTION-SURVEY.md  选句调研
├── SELECTION-UPSTREAM.md 给作者仓库的交付清单（推/不推）
├── PROSE-SURVEY.md      散文句调研
├── SPLITTING.md         切分层：句子/环境/边界
├── SPLITTING-README.md  切分层的独立说明（给外部包）
├── DESIGN.md            为什么这么设计（§七 是文档索引）
├── RULES.md             一种构造怎么判
├── DECISIONS.md         已定的决定与实测
├── LLM-SCOPE.md         模型参与什么
├── QUESTION-ROUTING.md  问题怎么路由
├── FONT-GROUPS.md       直立字体组与字体命令
├── AUDIT.md             核心缺陷台账
├── REVIEW.md            lexicon/verify_formulas/roles 的审查
├── OPEN-PROBLEMS.md     问题清单（多数已修，留证据）
├── GAPS.md              放过点与检查 C1–C16
├── OPEN.md              还没修的清单
├── HANDOVER.md          交接：状态、决策理由、踩坑
├── MERGE-PLAN.md        与作者仓库的合并计划
├── LEAN-PAIRING-PLAN.md / PAIRING-TEST.md / AUTOFORMALIZE-TEST.md   Lean 配对（不在本轮）
├── DEPCCG.md / DEPCCG-PLAN.md / DEPCCG-ISSUES.md / DEPCCG-STATUS.md  解析器三件（已决定不修）
├── scripts/             可执行脚本（只依赖标准库）
├── data/                跨论文复用的固定数据
├── tests/               run_all 与各探针（40 个套件）
└── out/                 示例产物 + 当前报告
    ├── README.md                      四篇示例
    ├── edge-survey/                   依赖边的真值、标注与结果
    ├── ledger-baseline.md             22 篇账本汇总
    ├── split-audit-baseline.md        无句末标点句子分类
    └── corpus-audit/report.md         全语料 display 审计
```

## 10. 该看哪份文档

| 想知道 | 看 |
|:--|:--|
| 怎么用 | 本文 |
| 命题间依赖怎么抽、量出多少 | `EDGE-PIPELINE.md` |
| 依赖边怎么调研、真值在哪 | `EDGE-SURVEY.md` + `out/edge-survey/` |
| Jev / 两阶段变体 | `JEV.md`、`EDGE-PIPELINE.md` §7 |
| 两个仓库怎么分工 | `WORKFLOW.md` |
| 现在到哪了、还剩什么 | `HANDOVER.md`、`OPEN.md` |
| 为什么这么设计 | `DESIGN.md` |
| 一种构造怎么判 | `RULES.md`、`SPLITTING.md` |
| 哪些地方会丢内容、怎么查 | `GAPS.md` |
| 某个决定的依据与数字 | `DECISIONS.md` |

**已知边界**：本层不判断"这个公式在数学上是什么意思"，只给句子、公式、角色和可追溯的上下文；
未修项与建议顺序见 `OPEN.md`。
