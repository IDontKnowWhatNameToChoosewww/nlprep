# 句子保留的筛查（选句）：按 11-25 的切分调整后的做法

2026-11-25。本文只回答一件事：**一篇论文切分之后，哪些句子要保留下来，以及按什么步骤把它们挑出来。**

- **输入**：切分产物（`sentences.jsonl`、`formulas.json`、`content_blocks.json`、`split_status.json`）；
- **输出**：每篇一个 `selection.jsonl`（一行一个命题，列出要保留的句子编号和保留理由）；
- **不做**：不判公式角色、不建树、不调模型、不复制句子原文。建树见 [TREE-PLAN.md](TREE-PLAN.md)，它的输入就是本文的输出。

> **2026-11-27 修完**：11-26 夜核查发现的 4 处会改变选句结果的错误、2 处验收脚本漏洞和文档不一致，
> 已全部修掉并重跑 100 篇（见 **§8.5** 的新数字）。§8.1–§8.3 保留为问题清单与修法记录。

所有改动只写在 `gted` 里（见 [WORKFLOW.md](WORKFLOW.md)）。本文依据的切分是 `gted/nlprep/scripts`，
11-25 已与标准仓库 `fornlprep` 的 `0105fea` 逐字节一致（`check_splitter_sync.py`：19 同 0 异）。

---

## 0. 现在的切分给了什么（100 篇实测）

样本：`out/selection-survey/papers.txt` 的 100 篇（`newarticle/` 每 56 篇取 1 篇）。
复现：

```sh
cd nlprep
python3 out/selection-survey/sel_run.py --list papers.txt --out /tmp/sel100 --jobs 12   # 切分 100 篇，约 1 分钟
python3 out/selection-survey/sel_batch.py --runs /tmp/sel100 --twice                  # 选句两次，写 select_100.json
python3 out/selection-survey/gold_certain.py /tmp/sel100                              # 重建结构标准集
python3 out/selection-survey/gold_score.py --runs /tmp/sel100                         # 打分
```

§0.1–§0.3 的数字来自 11-25 的统计脚本（已在清理时删除），结果存档在 `out/selection-survey/sel_measure_2026-11-25.json`。

### 0.1 总量

| 项 | 11-25（当前切分） | 11-22 调研（旧切分 `d0d3a12`） |
|:--|--:|--:|
| 切出句子 | 66,704 | 71,862 |
| **整篇没切出来的论文** | **5**（各只有 1 句） | 0 |
| 陈述类命题（条目已并回） | 3,712（9,880 句） | 3,918 个单元（10,532 句，条目未并回） |
| 公式标签进入 `formulas.json` | **4,121** | 9 |

整篇没切出来的 5 篇：`1512.07573`、`1603.06269`、`1911.01242`、`2205.02495`、`2208.01310`。
原因相同：导言区 `\input{…}` 的文件不在语料里，切分把整篇存成一个 `tex_execution / unread_setup_include` 的待办块。
**这 5 篇没有句子可选**，句子总数下降主要来自它们。

### 0.2 选句要用的字段

| 文件 | 字段 | 现状（100 篇） | 选句用来做什么 |
|:--|:--|:--|:--|
| `sentences.jsonl` | `unit` | 有；带标签的单元 id 就是 `\label`，条目是 `<单元>/itemN` | 规则 1：按命题分组 |
| | `env`、`title` | 有 | 规则 2、3：按用途归类；规则 9 |
| | `section`、**`section_scope`** | `section_scope` 66,199 / 66,704 句非空，是整数列表（如 `[6, 7, 9]`） | 规则 5、6：上下文和约定的生效范围 |
| | **`enclosing_units`** | 651 句非空（proof 471、item 57、claim 52、lemma 49…） | 规则 1：嵌套单元的归属（结论见 §5） |
| | **`content_kind`** | `prose` 66,103 / `formula_only` 363 / `reference_only` 238 | 纯公式句、纯引用句不单独作为前提或结论 |
| | `formulas` | 有 | 规则 7：找到被引公式所在的句子 |
| `formulas.json` | `ref_kind`、`ref_target` | `ref` 18,057 个目标；`cite` 6,939；`content` 1,556（脚注锚点）；`crefrange` 2 | 规则 7、10 |
| | **`label`**、**`resolved_references`** | 公式标签 4,121 个 | 规则 7：引用公式 |
| `content_blocks.json` | `kind`、`status`、`anchor_ref` | 脚注 223 + `footnotetext` 3 + `symbolfootnote` 3，全部 `parsed` | 规则 10 |
| `split_status.json` | `pending` | — | 整篇没切出来的论文直接跳过 |

### 0.3 规则 7（引用闭包）现在能解析多少

`\ref` 类引用共 18,057 个目标：

| 指向 | 个数 | 占比 |
|:--|--:|--:|
| 某个单元（`unit` 就是这个标签） | 6,482 | 35.9% |
| 某个单元的条目（`<标签>/itemN`） | 1,791 | 9.9% |
| 某条公式（`label` / `resolved_references`） | 7,120 | 39.4% |
| **对不上** | **2,664** | **14.8%** |

对不上的标签按前缀粗分（**只用于统计，不能用来判类型**，规则 7 要求按目标看）：
节标题约 1,060（`sec` 611、`subsec` 172、`section` 77、`sss` 73、`s` 66、`subsubsec` 62）、
图表约 240（`fig` 196、`f` 44）、列表条目约 275（`enum` 165、`en` 57、`i` 53）、无前缀 539。

---

## 0.4 数据口径：用切分产物，源 tex 只作核对

| 场景 | 用什么 |
|:--|:--|
| 统计、选句、量比例 | **切分产物**（`sentences.jsonl`、`formulas.json`、`content_blocks.json`） |
| 核实一个判断、解释缺失、引用例子 | **源 tex**，并写明文件与行号 |
| 产物与源 tex 冲突 | **以源 tex 为准**，同时记成切分缺陷（进 `OPEN.md`），不在选句里绕过 |

11-22 的调研与本次实测都是这个口径：`out/selection-survey/survey_keep.py` 在进程内调 `normalize` + `latex2nl`，
`sel_run.py` 调两个脚本再读产物；源 tex 只在数 `\footnote`、查 `\label` 挂在哪、确认 `\input` 文件缺失时读。

---

## 1. 十条规则与具体操作

### 1.0 总原则（2026-11-25 晚定）：只有确定无疑才机械判定，其余一律交 LLM

选句依赖语义。规则只在**写法本身没有第二种读法**时直接给结论；只要存在第二种读法，
规则就**不下结论**，只负责把问题和证据整理好交给 LLM。判据是：

1. **结构事实**（来自切分产物、与措辞无关）可以机械判：单元归属、`/itemN` 编号、`content_kind`、
   精确的标签匹配、脚注锚点、`section_scope` 前缀；
2. **措辞判断**只在触发词出现在句首、且句子里没有能改变读法的成分（`if`、`then`、`unless`、
   `whenever`、否定、疑问）时机械判；
3. **相似度、阈值、启发式**一律不直接下结论，只用来**生成候选**，由 LLM 回答；
4. LLM 的答案只填机械留下的空位，**不覆盖机械结论**；LLM 答 `abstain` 的保持待办；
5. 机械结论的精确率在标准集上必须是 **100%**；出现一条错，就把那条触发收回给 LLM，不加补丁。
6. 判断与检验分开：**判断可以交给模型，检验必须机械**。模型只在固定选项里选、或只指出原句的文字区间，
   答案只填空位、不覆盖规则结论；"确定性来自检验，不来自判断"这条分工见 `TREE-PLAN.md` §6.3。
   实测：命题内句子只有 36% 能机械定角色，正文段落 0% 能机械定，所以语义判断主要落在模型身上。
   现在可检验的是**结构事实**（§4 的 3,720 条，实测 100%）；角色词的**语义**精确率靠 S5 的模型判，
   人工抽检之后才能当准确率。

逐项划分：

| 决定 | 机械判定（全部满足才判） | 否则交 LLM 的问题 | 规模（100 篇） |
|:--|:--|:--|--:|
| 命题分组（规则 1） | `/itemN` 并回父命题（结构） | — | 2,141 个条目 |
| 嵌套单元（规则 1.4） | 只有外层是命题的句子记 `owned_by` | "内层这条是外层命题的一部分，还是独立命题？" | 651 句有嵌套，实际出题 **1** 道（其余是 proof/自己包含自己） |
| 用途（规则 2） | 环境名在精确名单里（见规则 2） | "这个环境是断言/定义/记号/设定/未断言/不保留？" | 命题 3,697 个全部来自精确名单；名单外的单元出 **59 道** purpose 题 |
| 是否断言（规则 3） | 由用途直接得出（`conjecture`、`question` → `false`） | 随用途一起问 | — |
| 句子角色（规则 4） | 见规则 4 的严格表 | "这句在命题里是前提/结论/接续/定义/引导？" | 机械 **3,063** 句（不含条目），待答 **5,514** 句 |
| 上下文（规则 5） | 只生成候选（触发句 + 同节或上级节） | "理解这条命题需要这句吗？" | **7,157 对**（命题 × 句） |
| 约定（规则 6） | 是约定：句首 `Throughout`/`Henceforth`/`From now on`/`Unless otherwise stated`；范围：句中**明说** `this paper`/`the paper`/`this section` 等 | 没明说范围的："这条约定管到哪里？" | **107 句**，明说 **49**、出题 **58** |
| 引用目标（规则 7） | 精确匹配单元 id、条目前缀、公式 `label`/`resolved_references` | 对不上的不问（产物里没有目标，LLM 也找不到），只记录 | — |
| 后置定义（规则 8） | `has_where` 只记表面事实（句含 `, where` 且后有 `MATHn`） | 解释留给建树 | — |
| 引言重述（规则 9） | `in_introduction` 只看节标题含 `Introduction` | 候选对（词重合 ≥ 0.5）："这两条是同一条命题吗？" | 321 个引言命题，**257** 对出题 |
| 脚注（规则 10） | `anchor_ref` 精确匹配、`status == parsed` | — | — |
| 整篇跳过 | `tex_execution` 整篇待办或句子 < 10 | — | 5 篇 |

用途分类用规则 2 的精确名单（11-25 以前用的 `survey_keep.py` 子串正则已弃用）：
`assertion`、`definition`、`setup`、`notation`、`open` 五类**保留**；`remark`、`proof`、`prose`、`caption`、`footnote` 不作为命题，但可以作为上下文或被带上。

### 规则 1：按命题选，条目并回

**操作**：

1. 逐句读 `sentences.jsonl`，按 `unit` 分组，保持 `sid` 顺序；
2. 若 `purpose(env)` 属于保留的五类，且 `unit` 以 `/itemN` 结尾，取 `base = re.sub(r"/item\d+$", "", unit)`，并入命题 `base`，在命题的 `items` 里记一条 `{unit, sids}`；
3. 不属于保留五类的单元**不合并**（实测正文里没有 `/item` 单元，这一条只是保险）；
4. `enclosing_units` 非空的句子：**机械只记归属，不并入**（按 §1.0，"内层是不是外层的一部分"是语义判断）：
   - 一律在外层命题的 `owned_by` 里记 `{sid, unit}`；
   - 内层单元用途也属于保留五类时，另出一道 `kind: nested` 的 LLM 题：`merge`（并入外层）/ `separate`（独立命题）/ `abstain`；
   - 内层是 `proof`、`remark`、`prose` 等，不出题、不并入（实测 651 句里 471 句是 proof）；
   - 内层 uid 与外层相同（"自己包含自己"）时跳过，记账 `select:self-enclosed`。

**`/itemN` 单元里的句子只有句首带条目编号（`(a)`、`1.`）的才是条目**：切分把列表之前的引导部分也编成了
`/item1`（`Let …`、`Then`），那几句属于命题自己的正文，要经过规则 4。不这样分，前提和引导句会被当成条目吞掉，
`leadin` 永远判不出来，这些命题的上下文候选也会全为空（§8.1 第 1 条）。

实测：3,697 个命题，其中 **1,237** 个条目单元并回；`sentences` 为空、只有条目的命题从 520 降到 **21**。

### 规则 2：按用途归类，归不了的进待办

**操作**：用**精确名单**，不再用子串正则（子串会把 `construction`、`property`、`problem`、`statement`
这类名字静默归进某一类）。环境名先去掉结尾的 `*`、转小写：

| 用途 | 精确名单 |
|:--|:--|
| `assertion` | `theorem`、`lemma`、`proposition`、`corollary`、`claim`、`sublemma`、`fact`、`observation` |
| `definition` | `definition` |
| `notation` | `notation`、`convention`、`terminology` |
| `setup` | `assumption`、`hypothesis`、`setting`、`setup` |
| `open` | `conjecture`、`question` |
| 不保留 | `remark`、`example`、`note`、`proof`、`prose`、`item`、`caption`、`footnote`、`acknowledgments`、`acknowledgements` |

名单外的一律出 `kind: purpose` 的 LLM 题，选项 `assertion`/`definition`/`notation`/`setup`/`open`/`drop`/`abstain`，
证据是环境名、`\newtheorem` 的显示名（若产物里有）和单元前三句；答案回来之前该单元不进 `selection.jsonl`，
记账 `select:no-purpose`。

实测（11-27）：名单外的环境出 **59 道** purpose 题（按 base 合并后，`main`、`problem`、`construction`、`step`、
`rewriting`、`property` 等）；答案回来之前这些单元不进 `selection.jsonl`。

### 规则 3：保留五类，未断言另标

**操作**：命题记录写 `purpose`；`asserted` 由用途直接得出：`open` 为 `false`，其余为 `true`。
`problem` 不在精确名单里（可能是习题，也可能是待解决的问题），随规则 2 交 LLM。

实测：assertion 3,053、definition 554、open 56、notation 38、setup 11。

### 规则 4：命题内给每句标角色（严格：只判没有第二种读法的）

条目编号先去掉（`(a)`、`1.`），再按下表**自上而下**判，第一条满足就停；一条都不满足的
`role: null` + `role_pending: true`，出 `kind: role` 的 LLM 题。

| 角色 | 机械判定的条件（全部满足） | 为什么确定 |
|:--|:--|:--|
| `formula` / `reference` | `content_kind` 是 `formula_only` / `reference_only` | 结构事实 |
| `item` | 句子来自 `/itemN` 单元，且句首有条目编号 | 结构事实 |
| `leadin` | 句子是光秃秃的 `Then` / `Then:`，或以 `Then` 开头、含 `the following`、以 `:` 结尾；**且**下一句属于条目单元 | 句子本身没有断言内容 |
| `definition` | 命题用途是 `definition`，且句中有 `we say`、`is called`、`is said to be` | 定义标记词只有一种读法 |
| `conclusion` | 命题用途**不是** `definition`；句首命中 `data/selection_markers.json` 里 `certainty: certain` 的结论词（`Hence`、`Consequently`、`It follows`、`We conclude` 等）；**下一句不是条目**。`Then`、`Thus`、`Therefore` 经 S5 降为 candidate，**不再机械判**（§4.2.5–4.2.6） | 表里只留无反例、S5 ≥95% 的词 |
| `continuation` | 用途不是 `definition`；**不是命题第一句**；句首是 `Moreover`、`Furthermore`、`In addition`、`In particular`、`Also`、`Further`、`More generally`、`Similarly` | 句首接续词，且前面有可接续的句子 |
| `premise` | 用途不是 `definition`；句首是 `Let`、`Assume`、`Suppose`、`Fix`、`Choose`、`Take`；**且句子其余部分不含** `if`、`then`、`unless`、`whenever` | 声明动词开头、没有夹带条件或结论 |

**相对 11-25 白天版收回的触发**（都交 LLM）：

| 收回 | 原因（标准集里的反例） |
|:--|:--|
| 定义类命题里的 `Let`/`Define` 当 `premise` | `Let MATH1398 be the subfunctor sending …` 是定义本身（1511.02418，2 句）；`Define MATH2229 and …`（2101.12186） |
| 句中 `we assume/fix/suppose/define/choose/take` | `If we assume in addition that …, then there exist …`（2310.05756）是带条件的结论 |
| 句首 `Using`、`Define`（非定义类命题） | `Using X, we get Y` 是结论；`Define` 在断言里既可引入记号也可是定义 |
| `denote` 当 `definition` | 可以是记号约定，也可以是前提里的命名 |
| 以 `Then` 开头、后面跟条目的**整句**当 `leadin` | `Then MATH271 is a lattice in MATH272.` 是结论（2001.07080，2 句；1607.08880，1 句） |
| "末句兜底当结论"、"`Given …` 没有声明动词就当结论" | 是启发式，不是措辞确定 |

**效果（100 篇实测，2026-11-27）**：命题内非条目句共 8,577 句，机械判定 **3,063** 句（premise 2,354、
continuation 305、definition 231、leadin 78、conclusion 20、formula 71、reference 4），其余 **5,514** 句
进 `selection_llm_todo.json`；另有条目句 1,238 句。结构标准集 **3,720 / 3,720 = 100%**。
机械角色的语义精确率只有 S5 的模型判（`by: model`），人工抽检后才能当准确率。

### 规则 5：带上正文里的上下文

**操作**：对每个命题，在它**之前**的正文句（`purpose = prose`，`sid` 更小）里找候选：

- 句子匹配 `^(Let|Denote|Write|Define|Fix|Throughout|Henceforth|From now on|Unless otherwise)\b`，或含 `we say`、`is called`；
- 且候选句的 `section_scope` 是命题 `section_scope` 的**前缀**（同一节或上级节）。

命中的只是**候选**，记进命题的 `context_candidates`：`{sid, why}`，`why` 取触发词
（`notation-introduction`、`definition`、`fix`、`convention`）。**机械不决定带不带**——AI 复核只留了
185 / 329（56%），按符号自动收紧也试过（precision 0.51 / recall 0.22），说明"需不需要"是语义判断。
每个候选出一道 `kind: context` 的 LLM 题："理解这条命题需要这句吗？" 选项 `need` / `not-needed` / `abstain`，
证据是命题全文和候选句。答 `need` 的才移进 `context`。

实测正文里这样的候选句共 2,417 句，按命题展开后是 **7,157 对**。注意：候选网之外的句子不会被问到，
所以这里的召回上限由触发词决定，标准集要单独报"候选网漏掉的必要上下文"。

### 规则 6：约定按作用域生效

**操作**：

- **是不是约定**：句首是 `Throughout`、`Henceforth`、`From now on`、`Unless otherwise stated` 的正文句（**不认 `In this section`**）——机械判定，AI 复核 27 / 27 全保留；
- **管到哪里**：只有句中**明说**范围时机械判：`throughout this/the paper|article|note`、`in this paper` → 整篇（空前缀）；`throughout this/the section|subsection|chapter` → 该句的 `section_scope`；
- 没明说范围的（`Throughout, MATH5 is a field.`、`Henceforth …`、`From now on …`）出 `kind: convention_scope` 的 LLM 题，选项 `paper` / `section` / `from-here` / `abstain`；答案回来之前不挂到任何命题上。

之后凡是 `section_scope` 落在作用域内的命题，都在 `conventions` 里带上这句（`from-here` 还要求命题的 `sid` 在约定句之后）。
实测 100 篇里不同的约定句 **107** 句：明说范围 **49**、**没说明 58**（后者的范围要问）。
`this/the paper|article|note|thesis|monograph` 与 `this/the section|subsection|chapter|paragraph` 都算明说。

### 规则 7：沿引用带上目标

**操作**：对命题内每个 `REFn`，查 `formulas.json` 里这条引用：

| `ref_kind` | 目标怎么找 | 带上什么 | 记为 |
|:--|:--|:--|:--|
| `ref` | `ref_target`（逗号分隔的多个目标逐个处理）等于某个 `unit` | 该单元所属的命题（若是保留五类）或该单元的句子 | `carried: {kind: unit}` |
| `ref` | 某个 `unit` 以 `<ref_target>/` 开头 | 父命题，并注明条目 | `{kind: item}` |
| `ref` | 某条公式的 `label` 等于目标，或在 `resolved_references` 里 | 这条公式，以及 `formulas` 含这条公式的那句话 | `{kind: formula}` |
| `ref` | 以上都不中 | 不带；记 `unresolved_refs` 并记账 `select:ref-unresolved` | — |
| `cite` | 外部文献 | 不带；记 `cites` | — |
| `content` | 脚注锚点 | 见规则 10 | — |

带上一个命题时，**它自己的句子和它所有条目的句子一起带**——只带前者会让"引用了一个条目构成的命题"看起来有内容、
实际丢了全部内容（§8.1 第 4 条）。目标是本篇存在但不是命题的单元（remark、example）时，带该单元的句子，
记 `kind: unit`；只有完全对不上的标签才进 `unresolved_refs`。

只展开**一层**：被带上的命题自己引用的东西不再继续带，只记在它自己的那一行里。
**判类型看目标，不看标签名**：`sec:`、`fig:` 前缀只用于统计，不用于决定带不带。

### 规则 8：后置定义留在句内

**操作**：不额外找上下文。命题内的句子若含 `, where` 且后面有 `MATHn`，在该句上标 `has_where: true`，供建树时把它当变量定义。

### 规则 9：引述与引言重述

**操作**：

- **引述**：统一写 `quoted: null`，**不做判定**。切分把标题里的 `\cite` 删掉了（§5 第 3 条的夹具实测），拿不到出处；改用"单元内有 cite 引用"会误判"命题里顺便引了一篇文章"，不值得为这个提示字段引入假信号。等切分保住标题里的 cite 再回填；
- **引言重述**：命题所在节的 `section` 含 `Introduction`（实测 377 个命题）时，标 `in_introduction: true`（结构事实）。
  词重合度只用来**找候选**：同篇后文命题与它的词集合（去掉公式编号）重合度 ≥ 0.5 的，出一道 `kind: restated` 的
  LLM 题："这两条说的是同一条命题吗？" 选项 `same` / `different` / `abstain`。答 `same` 才写 `restated_by`；
  机械**不再**按 0.8 阈值直接写（白天版这样写出了 38 条）。两条命题都保留，下游决定用哪条。

### 规则 10：脚注作为独立单元保留

**操作**：命题内句子里 `ref_kind == "content"` 的 `REFn`，找 `content_blocks.json` 里 `anchor_ref` 等于它、`kind` 为 `footnote`/`footnotetext`/`symbolfootnote` 且 `status == "parsed"` 的块，记进 `footnotes: [{ref, block}]`。
`float`（215 个）、`conditional_formula`（885 个）等 `pending` 块不带，只在 `selection.meta.json` 里计数。

### 整篇跳过

`split_status.json` 里有 `tex_execution` 类整篇待办、或句子数 < 10 的论文，不做选句，`selection.meta.json` 写 `skipped: "paper-pending"`，记账 `select:paper-pending`。当前样本里是 §0.1 那 5 篇。

---

## 2. 输出格式

**每篇一个 `OUT/selection.jsonl`，一行一个命题**。只记句子编号，不复制原文（原文在 `sentences.jsonl`）：

```json
{"paper": "1208.1590", "id": "thm:G_ad", "env": "theorem", "purpose": "assertion",
 "asserted": true, "title": null, "section": "…", "section_scope": [6, 7, 9],
 "sentences": [{"sid": "s122", "role": "premise"}, {"sid": "s123", "role": "leadin"}],
 "items": [{"unit": "thm:G_ad/item2", "sids": ["s124"]}, {"unit": "thm:G_ad/item3", "sids": ["s125"]}],
 "context": [], "conventions": [],
 "carried": [{"ref": "REF139", "target": "Gad", "kind": "formula", "formula": "MATH…", "sids": ["s…"]}],
 "unresolved_refs": [], "cites": [], "footnotes": [],
 "flags": {"in_introduction": false, "restated_by": null, "quoted": null}}
```

每个由规则或 LLM 填上的值都带来源：句子记录多一个 `role_by`（`rule` / `model` / `person`）；
`context`、`conventions`、`restated_by`、嵌套并入同理带 `by`。没有答案的保持空值并标 `pending: true`。

**交给 LLM 的题统一写进 `OUT/selection_llm_todo.json`**（取代白天版只装角色的 `selection_role_todo.json`）：

```json
{"kind": "role", "paper": "2310.05756", "unit": "minmax", "sid": "s205",
 "question": "What part does this sentence play in the statement?",
 "options": ["premise", "conclusion", "continuation", "definition", "leadin", "abstain"],
 "evidence": {"proposition": ["s204", "s205", "s206"], "purpose": "assertion"},
 "answer": null}
```

| `kind` | 问什么 | 选项 |
|:--|:--|:--|
| `role` | 这句在命题里的角色 | `premise`、`conclusion`、`continuation`、`definition`、`leadin`、`abstain` |
| `purpose` | 名单外环境的用途 | `assertion`、`definition`、`notation`、`setup`、`open`、`drop`、`abstain` |
| `nested` | 内层命题是否并入外层 | `merge`、`separate`、`abstain` |
| `context` | 理解命题是否需要这句上下文 | `need`、`not-needed`、`abstain` |
| `convention_scope` | 约定管到哪里 | `paper`、`section`、`from-here`、`abstain` |
| `restated` | 引言里的命题与后文的是否同一条 | `same`、`different`、`abstain` |

LLM 的约束（与 `TREE-PLAN.md` 的模型约束一致）：

- 答案只能取 `options` 里的值，否则丢弃并保持待办；
- 固定提示词、温度 0，答案按"题目内容的哈希"缓存——第二次运行走缓存，`selection.jsonl` 逐字节相同；
- 答案只填空位，**不覆盖** `role_by: rule` 的结论；`abstain` 保持 `pending`；
- 证据只给句子编号与原句，不给机械的猜测（避免锚定）。

另外三个文件：

| 文件 | 内容 |
|:--|:--|
| `OUT/selection_todo.json` | 用途归不了类的单元（规则 2），`{"items": [{paper, unit, env, sids}]}` |
| `OUT/selection_answers.json` | 模型答案（`ask_select.py --answer` 写、`--merge` 读），按题目 id |
| `OUT/selection.meta.json` | 计数：命题数、各用途数、条目数、各角色数、待判角色数、各类题量、带上的目标数（按 kind）、对不上的引用数、跳过原因 |

账本 kind（登记在 `data/issue_kinds.json`，`gate: none`，不影响切分的退出码）：
`select:no-purpose`、`select:role-pending`、`select:ref-unresolved`、`select:paper-pending`、`select:self-enclosed`，
以及本次新增、需要登记的 `select:llm-pending`（任一 LLM 题未答）。

---

## 3. 实现步骤

| 步 | 操作 | 产物 | 验收 |
|--:|:--|:--|:--|
| 1 | 先做 §5 的三项核实，把结论补进本文 | 本文 | 三项都有实测结论 |
| 2 | 写 `nlprep/scripts/selection.py`：`python3 nlprep/scripts/selection.py --run OUT`，按 §1 的顺序实现规则 1、2、3、4，输出 §2 的三个文件 | `selection.py` | 在 `1208.1590` 上 `thm:G_ad` 的输出与 §2 示例一致 |
| 3 | 加规则 7、10（引用、脚注） | 同上 | 每个 `carried` 的目标都能在本篇产物里找到（100%） |
| 4 | 加规则 5、6、8、9 | 同上 | — |
| 5 | 写 `nlprep/tests/probe_selection.py`，用小夹具覆盖：条目并回、正文列表不并回、`Then` 单独成句是 `leadin`、`\ref` 到单元/条目/公式各一、对不上的引用进 `unresolved_refs`、脚注带上、`acknowledgments` 进待办、整篇 pending 被跳过；并加进 `tests/run_all.py` | 探针 | 全绿；`run_all` 30/30 |
| 6 | 批量：在 100 篇上跑 `selection.py`，汇总 `selection.meta.json` | `out/selection-survey/select_100.json` | 两次运行输出逐字节相同 |
| 7 | 建选句标准集（§4），量 §6 的指标 | `data/selection_gold.jsonl` | — |

`selection.py` 只用标准库，不 import 下游（`lexicon`、`roles`），不调模型。

### 3.1 按 §1.0 改代码的具体操作（**2026-11-25 已实施**）

> 11-26 夜核查发现的问题与修法见 §8，11-27 已按那里的顺序修完，新数字见 §8.5。

| 步 | 文件 | 改什么 | 验收 |
|--:|:--|:--|:--|
| 1 | `scripts/selection.py` | `purpose()` 换成规则 2 的精确名单；名单外出 `purpose` 题 | 100 篇：精确名 3,696，题 53 道（15 + 38） |
| 2 | 同上 | `certain_role()` 换成规则 4 的严格表；删掉末句兜底、`Given` 规则、句中 `we assume` 触发、定义类里的 `Let/Define` | 150 条标准集上机械判定一致率 100% |
| 3 | 同上 | 规则 1.4 只记 `owned_by`，保留五类的内层出 `nested` 题 | `nested: true` 只在答案回来后出现 |
| 4 | 同上 | 规则 5 写 `context_candidates` + `context` 题；`context` 初始为空 | `context` 里每条都带 `by` |
| 5 | 同上 | 规则 6 分"是约定"（机械）和"范围"（明说才机械，否则出题） | 85 句里 45 句出题 |
| 6 | 同上 | 规则 9 不再写 `restated_by`，按 ≥ 0.5 出 `restated` 题 | 机械输出里 `restated_by` 全为 `null` |
| 7 | `scripts/ask_select.py`（原 `ask_select_roles.py`） | 读 `selection_llm_todo.json`，按 `kind` 出题（每类一段固定提示词）、`--answer` 问、`--merge` 写回、哈希缓存 | 同一篇 `--merge` 两次，`selection.jsonl` 逐字节相同 |
| 8 | `tests/probe_selection.py` | 改断言：上面每类各一条"机械不判、出题"的夹具；收回的五种触发各一条反例 | `run_all` 全绿 |
| 9 | `out/selection-survey/gold_score.py` | 分开报：机械精确率（必须 100%）、机械覆盖率、LLM 与标准集一致率、`abstain` 率 | — |
| 10 | `data/issue_kinds.json` | 登记 `select:llm-pending` | — |

---

## 4. 选句标准集：只收确定无疑的事实

标准集不再由"谁来看"决定，而是由**构造**决定：`nlprep/data/selection_gold.jsonl` 的每一行
都是切分产物里的结构事实（`out/selection-survey/gold_certain.py` 生成），没有一条是判断：

| 类别 | 期望 | 数量（100 篇） |
|:--|:--|--:|
| `items` | 每个 `/itemN` 单元：并回哪个命题、哪些 `sid`；命题不存在时是"该出用途题"还是"该丢" | 2,133 并回、28 该问、528 该丢 |
| `kinds` | `formula_only`/`reference_only` 句必须得到 `formula`/`reference` 角色 | 48 选中、548 未选中 |
| `refs` | 每个 `\ref` 的目标与**唯一可能的类型**：单元 / 条目（含"只有条目的命题"）/ 公式 / 对不上 | 684 带目标、81 对不上 |
| `conventions` | 是约定的句子，以及句中**明说**的作用域（没说 = null） | 31 明说、76 该问 |
| `intro` | 节标题含 `Introduction` 的命题 | 321 |
| `has_where` | 句含 `, where MATHn` | 293 |

`out/selection-survey/gold_score.py` 逐条比对；**任何一条不一致都是代码错**。当前结果：

| 类别 | 通过 / 检查 |
|:--|--:|
| 条目并回 / 该问 / 该丢 | 2,133 / 28 / 528，全 100% |
| 公式句角色 | 48 / 48 |
| 引用目标类型 / 对不上 | 684 / 684、81 / 81 |
| 约定明说 / 该问 | 31 / 31、76 / 76 |
| 引言 / `has_where` | 321 / 321、293 / 293 |
| **合计** | **4,771 / 4,771 = 100%** |

**11-25 的 AI 复核件**（150 条）不再是标准：它挪到
`out/selection-survey/selection_review_ai.jsonl`（原始件 `..._raw.jsonl`），只作为"LLM 题目
覆盖了哪些写法"的证据；它的 `keep`/角色只影响题目，不影响任何验收数字。
因此**不需要人工复核**：结构事实的对错由产物本身决定，规则只要和它一致就是对的；
语义部分（角色、上下文、用途、重述、约定范围）本来就交 LLM，不参与"准确率"的说法。

## 4.2 关键词表：全语料调研（2026-11-26）

**表在哪**：`nlprep/data/selection_markers.json`，一条是"词 → 它标记什么"：

```json
{"id": "premise-let", "kind": "premise", "position": "initial",
 "regex": "^let\\b", "meaning": "引入对象/假设", "example": "Let ε>0.",
 "certainty": "certain"}
```

字段：`kind`（`premise`/`conclusion`/`continuation`/`leadin`/`definition`/`convention`/`context`）、
`position`（`initial`/`any`/`whole`）、`certainty`（`certain` = 产物里没有反例，`candidate` = 有覆盖但两可）。
**135 条：41 certain，94 candidate。**（2026-11-26 全语料普查 + 统一标准 + S5 后定稿，见 §4.2.6）

### 4.2.1 全语料数字（5,614 篇）

切分与统计用 `markers_stream.py`：每 200 篇一个 chunk，产物放 `nlprep/out/run-store`
（工作区内，重启不丢），扫完删目录、进度写 `markers_all_state.json`，可断点续跑。

| 项 | 值 |
|:--|--:|
| 论文 | **5,614**（11 篇单篇超时/被杀，已记在 state 的 `failed`） |
| 陈述句 | **2,257,696** |
| 陈述句被词表覆盖 | **1,096,192 = 48.6%**（含 16 条 candidate） |
| 正文 | **1,787,321**，覆盖 **137,779 = 7.7%** |

分开看：只算 49 条 certain 的覆盖率在 300 篇样本上是 **34.6%**（`markers_report_300.md`），
candidate 再多覆盖约 14 个百分点。全语料的 48.6% 是"任一关键词命中"，不是"角色判对"。

报告：`out/selection-survey/markers_report_all.md`（词频、覆盖率、未覆盖开头）。

### 4.2.3 普查 → 复核（2026-11-26，1,000 篇）

之前的 65 条是"补漏"：只挖现有词表没覆盖的句子、只看句首 1–3 词、只收判断为单读法的条目。
改成先普查后复核：`markers_inventory.py` 在 1,000 篇上收**所有**句首 1/2/3 词 + 90 个连接词
（不按现有词表过滤），产物 `markers_inventory_1000.md`；复核表 `markers_inventory_review.md`
逐条决定加不加、certain 还是 candidate，一个都不删。

| | 之前 | 之后 |
|:--|--:|--:|
| 总条数 | 65 | **91** |
| certain | 49 | **66** |
| candidate | 16 | **25** |

同一批 1,000 篇的覆盖：普查前 **48.7%**，1,000 篇普查后 **50.5%**，全语料普查 + 统一复核后
**53.6%**（只算 certain **34.8%**）——多次加词合计只多 4.9 个百分点，关键词法的上限就在 50% 附近。

### 4.2.4 全语料普查与统一去留（2026-11-26 晚）

`markers_inventory.py` 在**全部 5,614 篇**上重跑普查（所有句首 1/2/3 词 + 90 个连接词）：
2,255,062 陈述句、1,784,522 正文句、13 篇超时跳过。清单 `markers_inventory_all.md`。

按统一标准（S1 形态 / S2 映射 / S3 条件 / S4 审计 / S5 语义）逐条去留，复核表
`markers_unified_review.md`：

| 决定 | 条数 |
|:--|--:|
| 保留 certain（S4 通过，S5 待量） | **66** |
| 保留 candidate | **68** |
| 丢弃 | **383**（虚词组合、以虚词结尾、含公式占位符、无角色映射） |
| 合计在表 | **134**（当时；最终 135，见 §4.2.6） |

丢弃的例子：`then the`（以虚词结尾）、`let math be`（含公式占位符）、`such that`/`so that`
（从句连接，不标记命题角色）、`the`/`we`/`in`/`for`/`this`（虚词/代词）。
新增的 43 条 candidate：`the following`、`for all/any/every/some/each`、`we can/use/prove/show`、
`there is/exists`、`by lemma/theorem/proposition/corollary`、`in this section/paper`、
`as above/before`、`to prove/show` 等。

S4：600 篇、137,194 个适用匹配、**0 反例**。

### 4.2.5 S5：每个词的语义精确率（2026-11-26 晚，模型判）

从 600 篇里给每个角色词抽最多 20 句（1,988 条），模型按 7 类判、与词表标注比：

| 结果 | 词数 |
|:--|--:|
| S5 通过（≥95%，n≥10） | **27** |
| 低于阈值，降为 candidate | **22** |
| 样本不足（<10） | 4 |

于是 certain 从 66 降到 **44**，candidate 升到 **90**（表 134 条；之后补样、提升、删不可量的，最终见 §4.2.6）。降级的 22 条里有几类是
**规则本身的问题**，不只是词的问题：

| 词 | 精确率 | 说明 |
|:--|--:|:--|
| `for all` | 20% | 在陈述句里 `For all x, P` 是**断言**（结论），不是前提；规则把它当前提 |
| `for some` / `for any` / `for each` | 63% / 65% / 40% | 同上，量词句在命题里常是结论 |
| `there is` / `there exists` | 0% / 0% | 存在句被判成 premise/other，说明"存在=结论"不成立 |
| `also` / `more generally` / `similarly` | 25% / 30% / 55% | 模型多判 conclusion，接续标签过窄 |
| `we have` | 65% | 与"引导"混淆 |

**结论**：S5 不是"词表精确率"这么简单——它暴露了**角色类别与命题结构的关系**：量词句、存在句
在陈述里是断言（结论），在证明步骤里才是前提；同一个词的角色取决于它所在单元。这一点要等
`SELECTION-PLAN` 的角色表下一次修订，不是靠删词解决。



**S5 补样（context / convention / leadin，2026-11-26 晚）**：这 20 条不是角色词，
S5 换问题（"这句是否引入后文要用的记号/对象/定义？"、"是否陈述持续有效的约定？"），
从 600 篇里补到 12 句/条：

| 结果 | 条数 | 例子 |
|:--|--:|:--|
| 通过（≥95%） | 9 | `henceforth`、`from now on`、`unless otherwise`、`we denote`、`we define`、`fix`、`we say`、`let us denote`、`for the rest` |
| 降级 | 9 | `throughout` 83%、`context-let` 83%、`we write` 67%、`in this paper` 58%、`in the sequel` 50%、`we put` 75%、`in this section` 67%、`throughout the paper` 75%、`one obtains` 0% |
| 仍无样本 | 2 | `leadin-then`、`leadin-then-following`（600 篇里没有满足"后面紧跟条目"的实例） |

于是 certain **44 → 35**，candidate 99。之后又做了两轮收尾：

1. 用更大的话语标记词典在 73.6 万个开头里再匹配：表 134 → **153** 条（+19 candidate）；
2. 补齐 S4（600 篇、155,382 个适用匹配、0 反例）与剩余 S5 抽样（37 条），
   把"S4 pass + S5 ≥95%"的 candidate 提为 certain。

补样后一度为 **153 条（43 certain / 110 candidate）**；随后删掉 18 条不可量的、并把 S4+S5 都通过的提为 certain，**最终 135 条 = 41 certain + 94 candidate**（见 §4.2.6），五层全过 **41 条**。

**量不出来的直接丢掉**：16 条宣布句（`leadin-*`、`cand-to-prove` 等）和 2 条样本不足的
（`conclusion-we-show` 8 句、`leadin-we-now` 2 句）已从表里删除——标准要求 S5 可量，
凑不够样本的不留在表里。`leadin` 本身是**结构规则**（光秃秃的 `Then` + 后面紧跟条目 + 冒号），
留在 `selection.py` 里，不依赖词表。

### 4.2.6 把表接进代码（2026-11-26 晚）

`selection.py` 的 `certain_role()` 现在读 `data/selection_markers.json`：只取 `certainty: certain`
的角色词，按 `kind` 的优先级（definition → conclusion → continuation → premise）匹配，
条件按类别施加（定义类只在定义命题里、接续不能是首句、前提句内不能有 if/then/unless/whenever）。
结构事实（`formula_only`/`reference_only`、`leadin` 形状）仍在代码里，不依赖词表。

同时按 S5 的实际答案改了三条量词/存在句的类别（不是拍脑袋，是模型多数票）：

| 词 | 原类别 | 改为 | 依据 |
|:--|:--|:--|:--|
| `for all` | premise | **conclusion** | 20 句里 15 句被判 conclusion |
| `there is` | conclusion | **premise** | 14/20 判 premise |
| `there exists` | conclusion | **premise** | 16/20 判 premise |

它们仍标 candidate（一致率 70–80%，不到 95%），只是类别改对；这样以后量够了可以直接升 certain。

**代价**：100 篇上机械判定的结论句从 1,103 降到 **17**（`Then`/`Thus`/`Therefore` 都被 S5 降为
candidate，不再机械判），角色题从 3,243 升到 **4,391**，总题量 9,690 → **10,838**。这是
"只判确定无疑"的直接结果，不是 bug。

**最终状态（2026-11-26 夜）**：表 **135 条 = 41 certain + 94 candidate**；
S4 审计 119 条有适用匹配、0 反例；S5 ≥95% 41 条；**五层全过 41 条**；
量不出来的 18 条（16 条宣布句 + 2 条样本不足）已删除。

### 4.2.8 代码核查（2026-11-26 晚）

对 §4.2.6 新写的表驱动逻辑做了一次逐条核对，查到并修了一处：

| 检查 | 结果 |
|:--|:--|
| `MARKER_PATH` 指向 `nlprep/data/selection_markers.json` | ✅ |
| 只加载 `certainty: certain`、只取四种角色类 | ✅ |
| 优先级 definition → conclusion → continuation → premise | ✅ |
| 条件：定义类只在定义单元、接续非首句、前提无 if/then/unless/whenever | ✅ |
| **结论"后面不紧跟条目"** | ❌ 代码漏了 → 已补：`nxt_item` 时结论不判（交给题） |
| 表文件缺失时降级为空表（全部出题） | ✅ |
| 探针覆盖 | 25 → **33 条**：新增 8 条直接调 `certain_role`，覆盖 `Hence`/`Then`/`Let`/`we say`（定义内外）/`Moreover` 首句/结论在条目前/前提带 `if` |

修复后 100 篇的题量不变（4,391 角色题、10,838 总题）："结论紧跟条目"的实例本来就少，
且其中冒号结尾的已经被 leadin 结构规则先接走。

### 4.2.9 接入 LLM（2026-11-26 夜）

`ask_select.py` 接上了：`selection.py` 留题 → asker 问模型 → `--merge` 回填。

**改了的四处**：

| 问题 | 修法 |
|:--|:--|
| 题的 `evidence` 只有句子编号，模型看不到原句 | asker 读 `sentences.jsonl`，按 kind 把编号换成原句（role 给本句 + 命题上下文；purpose 给 env + 前 3 句；context 给候选句 + 命题句；nested/restated 给两侧开头；convention 给原句） |
| 串行 + 只在最后写盘（S5 的教训） | 8 路并发、每 5 批落盘、按题目 id 续跑；`abstain`/非法选项丢弃、保持 open |
| 每个 `base/itemN` 都问一遍 purpose（env 是 `main` 这类自定义宏时） | 按 **base 分组问一次**（`mthm.1` 一次），所有 item 共用答案 |
| 同一道题被多个 item 重复塞进 todo | 按 id 去重，只留一份 |

**5 篇端到端**（`0708.2512`、`1309.3267`、`1406.6416`、`1410.4511`、`1502.01141`）：

| 项 | 值 |
|:--|--:|
| 出题 | **480** |
| 模型作答（非 abstain） | **466（97%）** |
| 合并后角色题 | 227 → **19** |
| 命题数 | 合并 purpose 答案后有增（如 48→53、21→53 等） |

**100 篇的题量**（2026-11-27 复测，含条目单元修正后）：total **12,269**（role 4,824、context 7,088、purpose 36、restated 262、convention_scope 58、nested 1）。题量比之前的 10,721 高，主要是两处修正的结果：结论紧跟条目改为出题（不再机械判），以及 /item2 及以后的无标签条目不再当普通句判角色。

### 4.2.10 脚本改名：`select.py` → `selection.py`（2026-11-27）

**现象**：`ask_select.py --merge` 在 conda `python3.13` 下崩：

```
TypeError: select() takes from 2 to 3 positional arguments but 5 were given
  File ".../selectors.py", line 314, in select
    r, w, _ = self._select(self._readers, self._writers, [], timeout)
```

**原因**：conda 的 `python3.13` 里 `select` **不是内置模块**，而是 `lib-dynload` 里的文件模块；
跑 `nlprep/scripts/ask_select.py` 时 `sys.path[0]` 就是 `nlprep/scripts`，于是 `import select`
导到仓库的 `scripts/select.py`。stdlib `selectors` 里 `_select = select.select` 被当成**类属性**，
`self._select(...)` 触发方法绑定（self + 4 个参数 = 5），而仓库函数签名是
`select(out, paper, answers=None)`，所以报 "2 to 3"。

系统 `python3.12` 的 `select` 是**内置模块**（builtin 优先于 sys.path），所以之前一直没炸；
换成 conda 解释器才暴露。

**修法**：文件改名 `nlprep/scripts/selection.py`，同步更新调用点（`ask_select.py`、探针、
`sel_batch.py`、`gold_score.py`、`gold_certain.py`、`markers_audit_stream.py`）和文档。

**复测**：conda `python3.13` 下 `ask_select --merge`、`probe_select` **38/38** 通过；
系统 `python3.12` 下 `run_all` **30/30**。

### 4.2.11 条目单元没有标签时（danmark，2026-11-27）

danmark 的列表条目经过 latex2nl 后**标签被剥掉**（"For MATH114, the induced action …"），
原来的规则只把带 `(a)`/`(i)` 的句子算条目，于是 16 个 `/itemN` 单元里 0 个成为条目：

```
{"paper": "danmark", "propositions": 57, "items": 0, ...}
```

修法：把 `/itemN` 的单元名当作结构证据——

| 单元 | 处理 |
|:--|:--|
| `/item1` | 带标签的句子是条目；不带标签的是**引导部分**，按命题正文判角色 |
| `/item2` 及以后 | 整单元都是条目，即使标签被剥掉 |

复测 danmark：`items 0 → 5`，角色题 74 → 70，总题量 109 → 105。探针 **38/38**、`run_all` **30/30**。

### 4.2.7 复现与工作区（2026-11-26 清理后）

| 目的 | 脚本 |
|:--|:--|
| 抽样 | `markers_sample_all.py`（全语料 id）、`markers_sample3.py`（300 篇） |
| 候选普查 | `markers_inventory.py`（全语料）、`inventory_report.py`（出清单） |
| 关键词统计 | `markers_stream.py`（全语料）、`markers_report_state.py`（出报告） |
| 结构审计 | `markers_audit_stream.py`、`markers_audit_report.py` |
| 去留/复核 | `unified_clean.py`、`markers_unified.py`、`unified_md.py`、`markers_expand.py` |
| S5 | `s5_sample.py`、`s5_ask2.py`/`s5_ask3.py`、`s5_score.py`/`s5_score2.py`、`s5_report_final.py` |
| 选句 | `sel_run.py`、`sel_batch.py`、`selection.py` |
| 结构标准集 | `gold_certain.py`、`gold_score.py` |

工作区约定：运行目录 `nlprep/out/run-store`、进度 `*_state.json` 都**不进仓库**（已 gitignore），
每次跑完清理；本轮清理删掉了 250 MB 中间状态、12 个被取代的脚本和所有 `__pycache__`。S5 的数字是**模型判的**（`by: model`），不是人工；人工抽检后才能当准确率。

### 4.2.2 统一检查：certain 词的结构反例（600 篇）

`markers_audit_stream.py` 对每个匹配先判"适不适用"（定义单元里的前提/结论词、首句的接续词、
非定义单元里的定义词、后面没有条目的 leadin 都不算），再看适用范围内有没有矛盾：

- 结论词出现在**以冒号结尾、后面紧跟条目**的句子上 → 其实是 leadin；
- leadin 后面没有条目；
- 约定/上下文词出现在非正文单元。

600 篇（`papers600.txt`）的结果在 `markers_audit_600.md`：

| 项 | 值 |
|:--|--:|
| 匹配 | 251,304 |
| 适用 | **125,652** |
| 违反 | **0** |

也就是说：**当时 49 条 certain 词在 600 篇里没有一条结构反例**（S5 之后降到 41 条，见 §4.2.5–4.2.6）。这是"结构上自洽"，
不是"语义上永远正确"——`We have the following theorem`（`we have` 其实是引导）、
`There is a unique solution`（证明里可能是前提）这类问题，结构审计看不出来；要量语义精确率，
只能按词抽样逐句判角色（模型或人）。

## 5. 三项核实的结果（2026-11-25 已完成）

| # | 问题 | 结论 | 依据 |
|--:|:--|:--|:--|
| 1 | `section_scope` 里的整数是什么 | **祖先标题的全局序号**，按层级顺序排列。所以"前缀"比较就是"同节或上级节"，规则 5、6 的判法成立 | `latex2nl.py:3086` 用 `enumerate(heading_re.finditer(...), 1)` 编号；`:3111-3117` 遇到更浅的标题就清掉更深的层级，元组始终是祖先路径 |
| 2 | `enclosing_units` 是什么 | **嵌套单元的归属链**：外层单元里出现 `\begin{...}` 时，内层单元的 `enclosing_units` 前缀加上外层 uid | `latex2nl.py:3198`。实测 651 句：proof 471、item 57、claim 52、lemma 49、remark 9、step 6、proposition 4、definition 3；另有"自己包含自己"的现象（外层 `\label` 被内层重复识别成同一 uid） |
| 3 | 单元标题里的 `\cite` 会不会留下 | **不会，完全丢失**：夹具 `\begin{theorem}[{\cite{ABC}} Main result]` 得到 `title='{ } Main result'`，而且没有 cite 记录 | 标题清理只在 `_clean_heading`（`:3131`）删 `cite`/`label`，`theorem` 的可选标题走的是另一条路径，`\cite` 被整体替换成空花括号 |

三项对计划的影响都已落在规则里：规则 1 第 4 步按第 2 条收紧，规则 9 按第 3 条改为不判定 `quoted`，规则 5、6 按第 1 条照原样用前缀。

另外两个已知的、选句自己解决不了的问题，只记录：

- **5 篇整篇没切出来**（导言区 `\input` 缺文件）：选句只能跳过；
- **节标题、图表、列表条目的标签不在产物里**：对不上的 2,664 个引用里大约 1,575 个属于这三类，选句只记 `unresolved_refs`，不猜。

---

---

## 6. 验收指标

| 指标 | 怎么算 |
|:--|:--|
| 命题分组正确率 | 与标准集比：条目是否并回、是否误合并 |
| 句子召回 / 精确率 | 标准集里该保留的句子被选中的比例 / 选中的句子里该保留的比例；命题内、上下文、带上的目标分开报 |
| 角色正确率 | 每句角色与标准集一致的比例；`other` 的占比单独报 |
| 引用闭包完整性 | `carried` 的目标都能在产物里找到：**必须 100%**，否则是程序错 |
| 确定性 | 同一篇跑两次，`selection.jsonl` 逐字节相同 |
| 覆盖 | 100 篇上：跳过的论文数、`select:no-purpose` 数、`select:no-role` 句数、`select:ref-unresolved` 数 |
| 正文段落已判比例 | 没被选句碰到的正文段落里，已出 `paragraph` 题并答过的比例；实现后进验收 |

---

## 6.5 执行状态（2026-11-25 夜，**已过时**）

> 本节与 §6.6 是 11-25 的历史记录：文件名（`selection_role_todo.json`、`ask_select_roles.py`）与数字都已被
> 取代。现状以 §8.5 为准：输出 `selection_llm_todo.json`，提问脚本是 `ask_select.py`。

> **11-25 深夜按 §1.0 改了规则（文档）**：本节下面的数字是改规则**之前**的代码跑出来的；代码按 §3.1 改完后要重跑
> `sel_batch.py --twice` 和 `gold_score.py`，再更新这里。

**已经能跑的东西**：

| 产物 | 内容 |
|:--|:--|
| `nlprep/scripts/selection.py` | 规则 1–10；输出 `selection.jsonl`、`selection_todo.json`、`selection_role_todo.json`、`selection.meta.json` |
| `nlprep/scripts/ask_select_roles.py` | 角色待办的模型问答：`--answer` 提问、`--merge` 写回（`role_by: model`） |
| `nlprep/tests/probe_selection.py` | 26 条，进 `run_all`，**30/30** |
| `out/selection-survey/sel_batch.py` | 100 篇批量，`--twice` 比两次运行的字节 |
| `nlprep/data/selection_gold.jsonl` | 150 条标准集，`by: AI` 复核过（**不是人**） |
| `out/selection-survey/gold_score.py` | 预填/当前规则与标准集的比对 |
| `out/selection-survey/gold_review.md` | 150 条带原文的可读版（§4 的标注界面） |

**100 篇的数字**（`out/selection-survey/select_100.json`）：3,711 命题、2,141 条目并回、
5 篇整篇跳过；角色机械判定 **6,164 / 9,880 句（62.4%）**，**3,716 句**待模型；两次运行
**100/100 逐字节相同**。

**对 150 条标准集**：机械判定 **204 / 213 = 95.8%** 精确率，覆盖 61.2%；上下文 185 / 329
（56%）被保留，规则 5 的 144 句差是**故意的召回宽度**，不是错。

**下一步（按顺序）**：

1. 用 `ask_select_roles.py --answer` 把 3,716 句待办问掉，`--merge` 写回；量模型与 150 条
   标准集的一致率（现在只有机械部分的精确率，模型的还没量）；
2. 人工抽检 40–50 条标准集（每类 10 条），把 `by: AI` 的结论变成可报的准确率；
3. 规则 5：要么接受 56%，要么改成“命题里用到的符号在上下文里定义过”的精确匹配（需要按
   公式 `raw` 对齐；已试过编号和字符串两种，都不行，要另想办法）；
4. 之后才是 `TREE-PLAN.md`（建树），它的输入就是 `selection.jsonl`。

## 6.6 历史执行状态（2026-11-25 白天）

§3 的第 2–6 步已做，第 7 步（选句标准集）还没做——它需要人标注，脚本只能预填。

| 步 | 结果 |
|--:|:--|
| 2 | `nlprep/scripts/selection.py`：规则 1–10，输出 `selection.jsonl`、`selection_todo.json`、`selection.meta.json`；`1208.1590` 的 `thm:G_ad` 与 §2 示例一致（s122 `premise`、s123 `leadin`、条目从 `item2` 起） |
| 3 | 引用四种目标都能带：`unit` 390、`formula` 438（100 篇合计），对不上的进 `unresolved_refs`；`carried` 的目标 100% 在本篇产物里找得到（找不到就不写） |
| 4 | 规则 5、6、8、9 已实现；约定按 `section_scope` 前缀生效，`Through out this paper` 视为整篇 |
| 5 | `nlprep/tests/probe_selection.py` **16 条**，覆盖条目并回、正文列表不并回、`Then` 单独成句是 `leadin`、四种引用、脚注、`acknowledgments` 与 `main` 的分流、整篇跳过；已进 `run_all`，**30/30** |
| 6 | `out/selection-survey/sel_batch.py` 在 100 篇上跑两遍：**100/100 逐字节相同**；汇总在 `out/selection-survey/select_100.json` |

100 篇的汇总（与 §0 的 11-25 切分一致）：

| 项 | 值 |
|:--|--:|
| 论文 / 跳过 | 100 / **5**（整篇 pending） |
| 命题 | **3,711** |
| 条目并回 | **2,141** |
| 用途 | assertion 3,052、definition 554、open 56、notation 38、setup 11 |
| 角色 | premise 3,113、conclusion 2,215、item 1,244、leadin 497、continuation 493、definition 116、formula 71、reference 4、**other 2,127** |
| 带上的目标 | formula 438、unit 390 |
| 对不上的引用 | 114 |
| 脚注 | 35（只算命题里锚定的；未解析的块在 meta 里另计） |
| 账本 | `no-purpose` 38、`no-role` 2,127、`ref-unresolved` 114、`paper-pending` 5、`self-enclosed` 53 |

**规则 4 在 11-25 晚改为"只判明确情形"之后**（见 §1 规则 4 与 §4.1 ⑥）：100 篇上机械判定
**6,164 / 9,880 句（62.4%）**，其余 **3,716 句** 进 `selection_role_todo.json` 交模型；上表的角色
分布只统计机械判定的部分。机械判定对复核标准集的精确率 **95.8%**。

#**`other` 占 2,127 句（约 21%）**，是目前最大的一块；§4 的标准集应优先标这一批。
`no-purpose` 的 38 个单元里 `main` 23、`step` 6、`rewriting` 5，其余 4 个——`caption`
不再进待办（浮动体的说明文字由内容块带，不作为命题）。

## 6.7 正文段落入口：调研结论（2026-11-27，按 `PROSE-SURVEY.md`）

**调研已跑完**（模型标注，人工 40 段待做；详见 `PROSE-SURVEY.md` §8）：

| 项 | 值 |
|:--|--:|
| 样本 | 20 篇，2,589 个正文/条目段落 |
| 选句没碰到 | **2,094 段（80.9%）**，5,441 句 |
| 模型判 `keep: yes` | **1,097 段（52.4%）**，**2,680 / 5,441 句 = 49.3%** |
| 构成 | definition 497、assertion 369、setup 202、argument 29 |

按 `PROSE-SURVEY.md` §6 事先定的规则，**49.3% > 20%**，所以**倾向**给每个没被选句碰到的正文段落
出一道 `paragraph` 题，并把"正文段落已判过的比例"列为验收指标。

**人工 100 段核验结果（2026-11-27 定稿）**：`keep` 一致率 **69.4%**、`kind` 一致率 **54.1%**，
低于 80% 的线 → **以人工 100 段为准**。人工的 `keep: yes` 句数是 **232/278 = 83.5%**
（模型在同一批上只有 59.0%，系统性地少保留）。

**决定（不再是暂定）**：83.5% > 20% → 给每个没被选句碰到的正文段落出一道 `paragraph` 题，
"正文段落已判过的比例"进验收。**2026-11-27 夜已按下面的设计实现。**

**设计（已实现，2026-11-27）**：

| 项 | 取值 |
|:--|:--|
| 出题对象 | `env` 是 `prose`/`item`，且**仍未被判过**的单元：既没有 `paragraph` 答案，也不是已答过的 `context_candidates`，也不在 `context`/`conventions`/`carried` 里。整段全是 `formula_only`/`reference_only` 的不出 |
| 题 | `kind: paragraph`，一段一题，证据给段落原文（`MATHn` 占位）和所在节标题，**不给机械特征**（避免锚定） |
| 问法 | **两个字段，与调研一致**：`kind` ∈ `definition`/`assertion`/`setup`/`argument`/`navigation`/`other`，`keep` ∈ `yes`/`no`/`abstain`。**不合成一个选项**——合成后"论证但不保留"只剩一个取值，`kind` 就丢了，调研的 49.3% 也不能直接当这道题的证据 |
| 答案落点 | `keep: yes` 的段落写进**单独的文件** `OUT/selection_prose.jsonl`（一行一段：`paper`、`unit`、`sids`、`kind`、`keep`、`by`、`section`），**不进 `selection.jsonl` 的命题流**；只有 `kind` 是 `definition`/`setup` 的，按作用域成为同节命题的 `context_candidates`（走现有 `context` 题决定要不要带）。`keep: no` 只记一笔账，`abstain` 保持 open |
| 为什么不进命题流 | 正文里的结论要不要升格为命题，改变建树输入，是另一个决定（`keep: yes` 里 `assertion` 占 33.6%）。升格之前必须在产物里能区分"正式定理"与"正文陈述"，所以先分文件 |
| 记账 | `select:paragraph-pending`（实现时在 `data/issue_kinds.json` 登记，`gate: none`；现在还没有） |
| 题目 id | `qid` 的 `extra` 带段落原文，重新切分后旧答案自动作废（与其它题一致） |
| 题量估计 | 20 篇 2,094 段；按比例外推 100 篇约 9,800 通题，会叠在现有 13,046 题之上 |
| 验收 | "正文段落已判比例"（没被判过的正文段落 / 全部正文段落）；正文段落全部答过之前，语料导出要能区分"没问"与"问了说不要" |

**实现状态（2026-11-27 夜）**：

| 项 | 实际 |
|:--|:--|
| 出题 | `selection.py` 规则 11：`prose`/`item` 单元、全部句子不在命题/上下文/约定/带上目标里、不全是公式/引用 → 一段一题 |
| 题 | `kind: paragraph`，**两字段**：`kind` ∈ 6 类、`keep` ∈ `yes`/`no`/`abstain`（与调研一致，不合成单选项） |
| 回填 | `keep: yes` → `OUT/selection_prose.jsonl`（`paper`、`unit`、`sids`、`kind`、`keep`、`section`、`by`）；`keep: no` 只丢；`abstain` 保持 open |
| 定义/假设的段落 | `kind` 是 `definition`/`setup` 的，按 `section_scope` 前缀成为同节命题的 `context_candidates`，再走现有 `context` 题决定要不要带 |
| 账本 | `select:paragraph-pending`（gate none，已登记） |
| 计数 | `selection.meta.json`：`prose_candidates` / `prose_pending` / `prose_kept` |
| 题量 | danmark 471 道；100 篇 **9,507 道**，总题量 12,269 → **21,776** |
| 验收 | "正文段落已判比例" = (`answered` + `kept`) / `prose_candidates`；100 篇现在是 0（还没答） |

**实测（100 篇，2026-11-28 凌晨，四轮答题 + 合并后收敛）**：

| 项 | 值 |
|:--|--:|
| 正文段落候选 | **9,498** |
| 判完（keep yes/no） | **9,498（100%）** |
| `keep: yes` | **6,252（65.8%）** |
| `keep: yes` 按 kind | argument 2,111、definition 1,631、assertion 1,284、setup 1,207、navigation 15、other 4 |
| definition/setup 段落带出的 context | 2,254 句被判 `need`，并入命题上下文 |
| 仍 open | context 49、restated 42、role 15（共 106，abstain/无效答案，非未跑） |

模型在 100 篇上的段落保留率 **65.8%**，仍低于人工 100 段的 **78%**——和 40 段时一样，模型偏保守。
`argument` 被保留 2,111 段（最大一类），与人工"论证段 10/13 才留"的口径有出入，升格讨论时要看这一点。

**下一步**：答第二波 context/role 题（9,308 + 237 + 69），再谈"正文结论是否升格为命题"。

**升格的判据（2026-11-28 定原则，见 `TREE-PLAN.md` §0.5）**：

| 情况 | 升格吗 |
|:--|:--|
| 这条正文结论**有配对**（被形式化了） | **必须**进入可比较的范围；不在 `selection.jsonl` 里就是选句漏选，回来修选句 |
| **没有配对** | 由 NL 侧自己判（`paragraph` 题的 `kind`/`keep`），**不能因为没被形式化就排除**——没形式化 ≠ 不该保留 |

配对只是**充分条件**，不是必要条件；升格判据也**不按形式化器的取舍**来定，否则选句就依赖参考形式化。
gted 目前没有形式化数据，所以现在只有第二行适用。

**粒度决定（2026-11-30）：正文选句停在段落，不做句子级拆分。**

依据是实测的混杂率——608 个未保留的论证段里只有 4% 含定义词，被保留的论证段只有 29 个
（占全部保留段的 0.5%），其中 3% 含定义词。也就是说"一段论证里夹着该保留的一句"这种情况总共几十段，
为它引入句子级切分不划算。同一批 100 段人工标签上，逐句判再汇总（59%）确实比整段判（54%）更接近人工，
但要多问 5,354 道题、多认出来的东西很少，所以**暂不采用**；要提准确率，优先走"给原文真实的上下文"。

正文段落仍然一段一题（`paragraph`，`kind` + `keep`），答案进 `selection_prose.jsonl`；
全部语义判断由模型做，机械部分只负责表面结构与结果检验（`TREE-PLAN.md` §6.3）。
选句**不用主谓宾**：题面只给原句与上下文，不附 DepCCG 的字段（11-30 中午曾附上，已撤回）。

**下一步的方向（2026-11-30 定，~~未实现~~，**2026-12-02 推翻**；见 `TREE-PLAN.md` §6.6 与 §6 顶部横幅）**：
~~一句一次判断~~。理由：13 轮实测人工判整树正确率在 25%–54% 之间无趋势，换模型也不改变错误类型
（`TREE-PLAN.md` §6.5.2.1、§6.5.2.2）。改为只为比较的五个分项各产出一个可检验的片段，见 `TREE-PLAN.md` §6.6。
以下原文保留作记录：把"段落题 + 角色题 + 建树拆分"
合成**一句话一次判断**——模型对每句答"结构"（按树的节点输出，谓语与论元是原句片段）或"不能"
（不陈述数学内容，给理由）。去留由这个答案决定：有结构就留，答不能就丢；判据是**有没有数学内容，
不是有没有公式**（`We say a group is amenable if…` 没有公式但是定义；`Now we prove MATH5 using REF2`
有公式只是叙述）。前提与结论从结构的 `implies` 两边读出，不再单独问角色。

为什么这样改：一句话现在要过好几次独立判断（段落类型、句子角色、原子切分），互相可能矛盾，
换个模型或换个措辞答案就变；合成一次就少了一层不一致。实测同一提示词跑三次，atom 划分全一致只有
**0.731**、换问法 **0.394**（`TREE-PLAN.md` §6.2），所以**一致度不能当门槛**，只能用来排人工抽检的顺序。

代价：命题句与正文候选句约 6.7 万句全要问一次；已有的 9,498 段段落答案与角色答案作废；
要人工标一批才能报准确率。**实现之前，`selection.py` 仍按现在的段落题与角色题工作。**

## 6.8 正文段落改为"确定才丢，不确定就留"（2026-12-02 定，**已实现**）

**目的变了**：正文段落不再是"选出要保留的"，而是**为依赖图提供节点**——后面要从这些节点里找出
和命题、和别的段落有逻辑关系的那些（`TREE-PLAN.md` §6.7 的上下文）。所以衡量的是**段落召回率**：

> 召回率 = 保留下来的段落中，属于"正确的图所需要的段落"的个数 ÷ 正确的图所需要的段落总数

精确率放宽：多留一段只是多一点噪声，漏掉一段就可能漏掉一个继承前提。但**不能全部保留**——
那样召回率平凡地是 100%，引言、致谢这类和任何命题都没有关系的段落也会进图，等于没有筛选。

**规则：默认保留，只丢确定没有关系的段落。**丢的一步要求接近 100% 准确，因为丢错一段召回率直接损失；
留错一段只是噪声。这是选句"确定才机械判"原则的反面：**确定才丢**。

| 段落 | 怎么判 | 判定者 | 结果 |
|:--|:--|:--|:--|
| 致谢、基金说明、作者信息 | 所在节标题（`Acknowledg*`、`Funding` 等）或 `\thanks` | **机械** | 丢 |
| 文章结构介绍 | 句首是 `The paper is organized as follows`、`In Section REF … we`、`The rest of this paper` 之类，且段内没有公式、没有定义标记 | **机械** | 丢 |
| 纯文献罗列 | 段内只有引用（`\cite`）和普通文字，**没有公式、没有定义标记、没有 `\ref` 到本文命题** | **机械** | 丢 |
| 动机、历史、综述 | 只有模型判为 `navigation` **且有很高把握**时才丢 | 模型 | 把握不高就**留** |
| 证明过程中的叙述 | 只有模型判为 `argument` **且段内不引入任何记号或定义**时才丢 | 模型 | 不确定就**留** |
| 其余 | — | — | **留** |

几条细节：

1. **机械丢弃的三类，每一条都必须"同时没有公式、没有定义标记"**——引言里的结构介绍有时顺手定义记号，
   一旦出现定义标记（`we denote`、`we say`、`is called`、`let … be` 等）就不丢；
2. **模型那两类改成"只在高把握时丢"**：题面增加 `confident: yes/no`，只有 `kind ∈ {navigation, argument}` 且
   `keep: no` 且 `confident: yes` 三者同时成立才丢；任一不满足就留。现有段落题是对称地问"要不要"，
   不符合这个要求，答案不能直接沿用；
3. **保留下来的段落全部编号**，作为依赖图的节点（`origin: prose`），`kind`、`keep` 只作节点属性，
   不再决定去留；
4. 丢掉的段落也要记下丢的理由（`dropped_by: heading|outline|citations|model-navigation|model-argument`），
   以便日后量每一类丢错了多少。

**和原来的段落题的关系**：原来 `keep: yes` 才写进 `selection_prose.jsonl`；改后是"不在丢弃名单里就保留"。
原来的 9,498 段答案里，`kind`、`keep` 仍可用作节点属性，但因为没有 `confident` 字段，
**模型那两类的丢弃要按新题面重问**。

**实现（2026-12-02）**：

| 项 | 落在哪 |
|:--|:--|
| 机械丢弃 | `selection.py` 的 `mechanical_drop()`：`heading`（节标题含 Acknowledgments/Funding/Author/Thanks）、`outline`（`The paper is organized…`/`In Section REFn we…`/`The rest of this paper`，且无公式、无定义标记）、`citations`（有 `REFn`、无 `MATHn`、无定义标记、无 theorem/lemma/proposition/corollary/definition 字样） |
| 模型丢弃 | 必须 `kind ∈ {navigation, argument}` **且** `keep: no` **且** `confident: yes`；`ask_select.py` 的段落题改为三字段，旧的两字段答案缺 `confident`，一律按"不确定"保留 |
| 保留的段落 | 写 `selection_prose.jsonl`，每条带 `origin: prose`、`node: prose:<unit>`、`kind/keep/confident`（可为 null）、`sids`、`section` |
| 丢掉的段落 | 写 `selection_prose_dropped.jsonl`，带 `dropped_by`（`heading/outline/citations/model-navigation/model-argument`） |
| 验证 | quasimap 的 120 个未被碰过的段落：**111 保留、9 丢**（全部 `citations`）；`probe_select` **42/42**、`run_all` **30/30** |

**真实文章测试（2103.00377，2026-12-02）**：77 句、35 命题、45 条目，71 个未碰段落；
段落题 68 道全部答完。第一版规则丢 16 段（`model-navigation` 12、`citations` 4）。
人工核对（16 段全查 + 8 段保留抽样）：

| 项 | 结果 |
|:--|:--|
| 丢对的 | **10 / 16（62.5%）** |
| 丢错的 | **6**：`citations` 4 段里错 3，`model-navigation` 12 段里错 3 |
| 保留抽样 8 段 | 3 段该留、5 段其实可以丢（保留放噪声，符合"确定才丢"） |

**收紧规则（2026-12-02）**：`citations` 与 `model-navigation` 都加 `CLAIM` 词表排除——段落里出现
`reduce/prove/show/establish/obtain/derive/hope/question/conjecture/problem/checked/verified/
satisfies/classified` 等**断言性动词**时不丢；`model-navigation` 另要求段内**没有 `MATHn`**。
再跑同一篇：**71 段里只丢 4 段**（`model-navigation` 3、`citations` 1），**4 段全部是人工判定该丢的**，
丢错 0；其余 67 段保留（含 3 段待答）。

**10 篇真实文章（2026-12-02）**：同一批参数，段落题全部由模型答完后再合并。

| 项 | 数值 |
|:--|--:|
| 论文 | 9 篇有段落（`1512.07573` 切分为 0 句，见 `TREE-PLAN.md` §10(a)） |
| 未碰段落 | **936** |
| 保留 | **859（91.8%）** |
| 丢弃 | **77（8.2%）** |
| 待答（按"不确定就留"保留） | 14 |
| 丢弃理由 | `model-navigation` **53**、`citations` **19**、`heading` **2**、`model-argument` **3** |

单篇丢弃率从 0%（1504.04132）到 16%（1506.07375）不等；`citations` 在 10 篇里占 19 段，说明
收紧后的机械规则仍然会丢一部分含引用的段落，**这 77 段还没有人工核对**，丢对率不能沿用单篇
（2103.00377）的 4/4。

**77 段人工核对（2026-12-02）**：

| 项 | 结果 |
|:--|:--|
| 丢对 | **49 / 77（63.6%）** |
| 丢错 | **28** |
| `citations` | **6 / 19（31.6%）** —— 规则最差，13 段其实该留 |
| `model-navigation` | **40 / 53（75.5%）** |
| `model-argument` | 2 / 3 |
| `heading` | 1 / 2（另一条致谢里含一处更正，应留） |

**结论**：收紧后的规则**仍远达不到"确定才丢"**。`citations` 这一机械规则应当**撤掉**
（19 段里 13 段错，保留它们只是噪声）；`model-navigation` 需要更窄的判据（只允许纯过渡句，
如 `We now prove/recall the following`、`This completes the proof`、`Remark N`、节标题式短语），
不能只看 kind + confident。

**决定（2026-12-02，未实现）**：

| 项 | 决定 |
|:--|:--|
| `citations` 机械规则 | **删除**。含 `REFn` 的段落一律保留；引用只作为节点属性（`cites`），不再触发丢弃 |
| `model-navigation` / `model-argument` | 在现有三条件（`kind`、`keep:no`、`confident:yes`）之外，**再加"纯过渡句"白名单**：整段必须匹配 `TRANSITION`——`We (now )?(prove|show|recall|state|give|present|mention|conclude)`、`The following`、`This (section|paper|completes|finishes)`、`Here is`、`Now we`、`First we`、`Next we`、`It remains`、`It suffices`、`Remark/Theorem/Lemma/Corollary/Proposition N`、`Section N`、`Proof.`；并且仍然要求无 `MATHn`、无 `CLAIM` 词 |
| `heading` | 保留机械规则（致谢/基金/作者信息）；节标题里出现 `Remark`/`Proof` 等不丢 |
| 默认 | 其余全部保留 |

预期：`citations` 的 19 段全部回到保留（少丢 13 段错），`model-navigation` 由 53 段收到约 20–25 段
（40 段对、13 段错里的大部分会被白名单挡在外面）。改完需在**同一批 10 篇**上重跑并再人工核对一次。

**待量**：按这个规则丢掉的段落里，有多少其实是正确的图需要的（即每一类的召回损失）。
人工 100 段（`PROSE-SURVEY.md`）能给出第一个数字；这 77 段可作为第二个人工样本。

## 7. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| `SELECTION-SURVEY.md` | 11-22 的调研（旧切分）：66 个句型、单元结构、10 条规则的出处（`2c0fdb5` 版 §8） |
| `TREE-PLAN.md` | 建树；输入是本文的 `selection.jsonl` |
| `WORKFLOW.md` | 改动只写在 `gted`；切分与 `fornlprep` 同步 |
| `OPEN.md` §1.9 | "标签没进产物"：公式标签已解决（4,121 个），节/图/条目标签仍缺（§5） |
| `DEPCCG-STATUS.md` | 与选句无关；DepCCG 吃的是全部句子，不是选出来的句子 |

---

## 8. 代码核查（2026-11-26 夜）：发现的问题，**2026-11-27 已修**

> **状态：全部已修（2026-11-27 凌晨）。** 每一条的修法与验证见 §8.5；下面的 8.1–8.3 保留原样，
> 作为问题清单与修法依据。

### 8.0 怎么核查的

按本文流程在 100 篇样本上从头跑（`/tmp` 已被清空，所以先切分）：

```sh
cd /home/roger/gted/nlprep
python3 out/selection-survey/sel_run.py --list papers.txt --out /tmp/sel100 --jobs 12   # 100 篇、0 失败、65 s
python3 out/selection-survey/sel_batch.py --runs /tmp/sel100 --twice
python3 out/selection-survey/gold_score.py --runs /tmp/sel100
python3 -X utf8 tests/probe_selection.py
```

| 项 | 结果 |
|:--|:--|
| 与仓库存档比 | 命题 3,697、角色待判 4,391、LLM 题 10,838、各类题数，**全部一致** |
| 确定性 | 两次运行 **100 / 100 逐字节相同** |
| 结构标准集 | **4,771 / 4,771** |
| 探针 | `probe_selection.py` **25 / 25** |

能复现，但下面的错误这三道关都看不出来：标准集只查结构事实，探针没有覆盖这些写法。

### 8.1 代码错误（会改变选句结果）

| # | 位置 | 错误 | 实测（100 篇） | 修法 |
|--:|:--|:--|:--|:--|
| 1 | `selection.py:231-240`、`:293`、`:321-325` | 切分把**列表前的引导部分**也编成 `/item1`（如 `Let MATH256 be …` + `Then`）。代码把所有 `/itemN` 单元一律标 `item` 并移出 `sentences`，于是前提和 `Then` 都被当成条目 | 只有条目、`sentences` 为空的命题 **520** 个，其中 **471** 个的"首条目"其实是引导部分；**`leadin` 一次都没判出**；这 520 个命题的**上下文候选全为 0**（`:330` 在 `sentences` 为空时取 `first = 0`） | `/item1` 若句首没有条目编号，就作为命题正文（参与规则 4），不计条目；`first` 改用命题所有句子（含条目）里最早的一句 |
| 2 | `selection.py:491` | 引言重述题的 id：`sid = None` 且问题文字固定，**同一条引言命题对多个后文候选得到同一个 id** | 199 道 `restated` 题里 **129 道 id 重复**；答一次 `same` 会套到所有候选，`restated_by` 落到最后一个 | 把后文命题 id 放进 `qid` |
| 3 | `selection.py:365`、`:367` | 约定范围正则写成 `this (the )?(paper…)`，本意是 `(this\|the)` | `Throughout the paper/article` 识别不出，**18 句**明说了范围仍被出题 | 改为 `(?:this\|the)` |
| 4 | `selection.py:_carry` | 规则 7 写"带上该单元所属的命题**或该单元的句子**"，代码只在目标是保留五类命题时才带 | **10 个**引用的目标是本篇里存在的单元（remark、example 等），被记成 `unresolved` | 目标是本篇单元但不是命题时，带上该单元的句子，记 `kind: unit` |

其它小错：

| # | 位置 | 错误 |
|--:|:--|:--|
| 5 | `selection.py:24` `DROP` | 缺 `footnotetext`、`symbolfootnote`，多出 **6** 道 purpose 题 |
| 6 | `selection.py:278-281` | 嵌套单元答 `merge` 后句子并入外层，但内层命题里还留一份（重复） |
| 7 | `selection.py:463-464` | 用 `,\s*where` 判、按 `", where"` 切，`,where` 这种写法会抛 `IndexError` |
| 8 | `selection.py:189` | 整篇跳过只看"句子 < 10"，没查规则里写的 `tex_execution` 整篇待办 |
| 9 | `selection.py:74` `qid` | 本文说"按题目内容的哈希缓存"，`qid` 只哈希 kind/paper/unit/sid/问题文字，**不含句子内容**：重新切分后编号不变、内容变了，旧答案会被误用 |

### 8.2 验收脚本的漏洞

核查时第一次 `--list` 路径写错、`/tmp/sel100` 为空，暴露了两处：

| # | 脚本 | 漏洞 | 修法 |
|--:|:--|:--|:--|
| 10 | `gold_score.py` | 没有任何输出时，否定类检查**空真通过**：`item-dropped 528/528`、`kind-not-selected 596/596` | 运行目录为空或缺 `selection.jsonl` 时报错退出 |
| 11 | `sel_batch.py`、`gold_score.py` | 输入为空时**用全零覆盖仓库存档**（`select_100.json`、`gold_score.json`、`gold_score.md`）。这次已用 `git checkout` 恢复 | 同上；写存档前校验论文数 |

另外：结构标准集**只查结构事实**，上面 1–4 都查不出；`probe_selection.py` 没有"引导部分 + 条目"、`Throughout the paper`、一条引言命题对多个候选这三种夹具。

### 8.3 本文与代码或现状不一致（11-27 已逐条改正，第 21 条在 11-26 已改）

| # | 位置 | 不一致 |
|--:|:--|:--|
| 12 | §0 复现命令 | `sel_run100.py`、`sel_measure.py` 已在清理时删除；现在用 §8.0 的 `sel_run.py --list papers.txt --out /tmp/sel100` |
| 13 | 规则 4 角色表 | 仍写 `Then`/`Thus`/`Therefore` 机械判结论；代码读词表，这些是 candidate，100 篇机械结论只有 **17** 句（§4.2.6 是对的） |
| 14 | 规则 4 的 `item` | 写"且句首有条目编号"，代码不查编号（即 8.1 第 1 条） |
| 15 | 规则 5 | 写 **7,171** 对；§1.0 表与实测是 **6,106**。代码的触发词另有 `We denote`/`We write`/`We define`/`We say`，本文没写 |
| 16 | 规则 6 | 写 85 句、45 句出题；§1.0 表与实测是 **107** 句、**76** 句出题 |
| 17 | 规则 2、§3.1 第 1 步 | 写 purpose 题 **53** 道；实测 **65** 道（`main` 23、`problem` 10、`construction` 6、`step` 6、`rewriting` 5、`property` 4、`footnotetext` 3、`symbolfootnote` 3 等） |
| 18 | §2 文件表、§3.1 第 7 步、§6.5 | 仍写 `selection_role_todo.json`、`ask_select_roles.py`；代码已不写前者，后者已改名 `ask_select.py` |
| 19 | §4.2.2 | 写"49 条 certain"；现在 **41** 条 |
| 20 | §1.0 第 5 条 | 要求"机械结论在标准集上 100%"，但现在的标准集没有角色标注，这一条**无法检验**；机械角色的精确率目前只有 S5 的模型判（`by: model`） |
| 21 | §5 标题 | 重复三次——**已在本次顺手改掉**（纯排版） |

### 8.4 修复顺序

1. 8.1 第 1 条（引导部分误作条目）：修完后 `leadin`、上下文候选会恢复，角色题与上下文题数都会变；
2. 8.1 第 2、3、4 条；
3. 8.2：两个脚本在输入为空时报错、不写存档；
4. `probe_selection.py` 补三类夹具（8.2 末尾）；
5. 重跑 §8.0 的四条命令，按新数字统一改 §0、§1.0、规则 2/4/5/6、§2、§3.1、§4.2.2、§6.5（第 12–20 条）。

### 8.5 修复与复验（2026-11-27 凌晨）

**改了什么**

| # | 修法（`selection.py` 除注明外） | 复验 |
|--:|:--|:--|
| 1 | `/itemN` 单元里只有句首带条目编号的句子算条目；其余（`Let …`、`Then`）回到命题正文，走规则 4 | `sentences` 为空、只有条目的命题 **520 → 21**，其中首条目无编号的 **471 → 0**；`leadin` **0 → 78**；有 `leadin` 的命题 78 个 |
| 2 | `qid` 增加 `extra`，重述题把后文命题 id 放进去；`restated_by` 只写第一个 `same` | 重述题 **105 → 257**（不再互相覆盖）；探针第 20 条 |
| 3 | 约定范围正则改为 `(?:in\|throughout\|for)\s+(?:this\|the)\s+(paper\|article\|note\|thesis\|monograph)` 与 `(section\|subsection\|chapter\|paragraph)` | 明说 **49**、出题 **58**（原来 18 句明说仍被出题）；探针第 19 条 |
| 4 | `_carry`：目标是命题时带"自己的句子 + 全部条目句子"；目标是本篇存在但不是命题的单元时带它的句子（`kind: unit`） | `ref` **797 / 797**、`ref-unresolved` **98 / 98**；对不上的引用 114 → 104 |
| 5 | `DROP` 补 `footnotetext`、`symbolfootnote` | purpose 题里不再出现这两类 |
| 6 | 嵌套 `merge` 后把句子从内层命题删掉 | 不会重复 |
| 7 | `,where` 统一用 `re.split(r",\s*where\b", …)` | `has_where` 337/337；探针第 21 条 |
| 8 | 整篇跳过增加 `tex_execution` pending 块 | 5 篇仍跳过，其它篇不受影响（100 篇里只有这 5 篇有该块） |
| 9 | `qid` 的 `extra` 带上句子原文（role/context/convention/purpose），重新切分后旧答案自动作废 | 两次运行仍逐字节相同 |
| 10 | `gold_score.py`：运行目录缺失或多数论文没有 `sentences.jsonl` 时报错退出 | 空目录 rc=2、只放一篇 rc=2 |
| 11 | `sel_batch.py`：选中论文数少于一半时不写存档 | 空目录 rc=2，`select_100.json` 未被覆盖 |
| 12 | `gold_certain.py`：条目、引用期望、约定范围、`has_where` 与修正后的规则对齐 | 结构标准集 **3,720 / 3,720 = 100%** |
| 13 | `ask_select.py`：角色提示词去掉被收回的触发词、证据按顺序给整条命题并标出目标句与条目、`from-here` 的含义与代码一致、嵌套与重述两侧各给 3–4 句、`--merge` 后提示还有新题 | 不联网 `--run` 正常列出题目 |

**100 篇的新数字**（`out/selection-survey/select_100.json`，两次运行 **100/100 逐字节相同**）

| 项 | 修复前 | 修复后 |
|:--|--:|--:|
| 命题 / 跳过 | 3,697 / 5 | 3,697 / 5 |
| 条目并回 | 2,133 | **1,237**（引导部分不再算条目） |
| 只有条目的命题 | 520（其中 471 错） | **21**（0 错） |
| 机械角色（不含条目） | 2,487 | **3,063**（premise 2,354、continuation 305、definition 231、leadin 78、conclusion 20、formula 71、reference 4） |
| 条目句 | 2,937 | **1,238** |
| 角色题 | 4,391 | **5,514** |
| 上下文题 | 6,106 | **7,157** |
| purpose 题 | 42 | **59** |
| 约定范围题 | 76 | **58** |
| 重述题 | 105（129 个 id 冲突） | **257**（无冲突） |
| 引用对不上 | 114 | **104** |
| 总题量 | 10,838 | **13,046** |
| 结构标准集 | 4,771 / 4,771（口径已变） | **3,720 / 3,720** |
| 测试 | `probe_select` 25 + 8 = 33 | **38 条**，`run_all` **30/30** |

题量上升是预期的：引导句、前提句回到命题正文后不再被条目吞掉，才需要判它们的角色；上下文候选也随之恢复。

**探针新增的四条夹具**（`probe_selection.py` 第 17–21 条）：引导部分落在 `/item1` 里、`Throughout the paper`
不出题、一条引言命题对两个后文候选出两道题、`,where` 无空格不抛异常。

**仍然没做的**：机械角色的**语义**精确率依旧只有 S5 的模型判（`by: model`），人工抽检 40–50 条才能报准确率；
`ask_select.py` 的答案质量还没量过。
