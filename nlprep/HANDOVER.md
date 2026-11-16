# nlprep 交接

把一篇数学论文的 LaTeX 变成"句子流 + 公式表"，再在此基础上判符号读法和公式角色。
目标不是排版，是让下游拿到干净、可追溯的结构。

**一句话现状**：四段能自动跑完、全语料收敛、人工判定可复现；词表外命令从 6.9 万降到
每篇中位 3 个；还有三处已知缺口，见第 6 节。

---

## 1. 三十秒上手

```bash
cd /home/roger/gted

# 一篇
python3 nlprep/scripts/normalize.py newarticle/<id>/<root>.tex \
    -o /tmp/n.tex --stats /tmp/s.json --paper-id <id>
python3 nlprep/scripts/latex2nl.py /tmp/n.tex -o /tmp/out --canonical
python3 nlprep/scripts/lexicon.py /tmp/out/formulas.json -o /tmp/out/paper_lexicon.json
python3 nlprep/scripts/roles.py    /tmp/out/formulas.json /tmp/out/sentences.jsonl -o /tmp/out/roles.json

# 一批（推荐）
python3 nlprep/scripts/run_corpus.py --step 280 --limit 20 --out /tmp/run

# 自测
for f in normalize latex2nl roles tex_oracle lexicon survey_formats; do
  python3 nlprep/scripts/$f.py --self-test | tail -1
done
```

`--step N` 是"每 N 篇取一篇"，`--limit` 是取几篇。`run_corpus.py` 每篇每段都记退出码、
耗时和该段的产出数字，写 `summary.json`。

---

## 2. 四段，各自的输入输出

| 段 | 输入 | 输出 | 干什么 |
|:--|:--|:--|:--|
| `normalize.py` | 原始 `.tex` + 本地 `.sty` | `normalized.tex`、`stats.json` | 展开宏、把环境收成 5 种规范形式、删排版、每篇建表 |
| `latex2nl.py` | **规范文本**（`--canonical`） | `sentences.jsonl`、`formulas.json` | 切单元和句子、抽公式、判 speech act |
| `lexicon.py` | `formulas.json` | `paper_lexicon.json` | 并置读法（`x · y` 是乘法还是作用） |
| `roles.py` | `formulas.json` + `sentences.jsonl` | `roles.json` | 公式角色（constraint / proposition） |

规范形式只有五种：`\begin{statement}{kind}`、`display`、`grid`、`list`、`diagram`。
`diagram` 体是不透明的（画图内容不算词）。

> `--canonical` 必须给，否则 `latex2nl` 不认识 `statement`，一整个 127 词的定理会被
> 切成一堆 14 词的碎片（1140 句 vs 839 句，definition 46 vs 65）。

### 脚本清单

| 脚本 | 干什么 |
|:--|:--|
| `normalize.py` | 主规范化器：宏展开、环境收成 5 种、删排版、每篇建表（宏表 + `NameTable`） |
| `latex2nl.py` | 切单元和句子、抽公式、判 speech act；`--canonical` 吃规范文本 |
| `lexicon.py` | 并置读法（apply / multiply / label / index），带导出与合并接口 |
| `roles.py` | 公式角色（constraint / proposition），每条候选带锚定窗口，导出按块分组 |
| `review_tokens.py` | token 化复核 |
| `run_corpus.py` | 批量驱动：四段串联，逐段记退出码、耗时和产出数字 |
| `tex_oracle.py` | 问 TeX 一个名字是什么，生成 `data/tex_names.json` |
| `pending_names.py` | 名字的导出 / 答题 / 合并；模型客户端（本地与云端同一路径） |
| `ask_roles.py` | 角色的按块提问驱动，以及和人工答案的对照 |
| `measure.py` | 语料规模测量：不动点、词表外、未知环境，写 JSON |
| `verify_text.py` | 输出级检查：裸命令旁的文字是否丢、空 display、残留尺寸值 |
| `fixpoint.py` | 诊断：打印非不动点论文第 2 遍的差异（全语料收敛后暂无用，留作回归工具） |
| `survey_formats.py` | 语料格式多样性统计（**独立交付物**，不在管线上） |
| `plot_format_growth.py` | 把格式统计画成图（**唯一需要 matplotlib 的脚本**） |

---

## 3. 谁定什么

| 判断 | 谁定 | 存在哪 |
|:--|:--|:--|
| 一个命令名是什么 | **TeX 自己**（`\meaning`） | `data/tex_names.json`（953 条） |
| 论文自己的记号 | **人 / 模型**，按篇可覆盖 | `data/name_answers.json`（`names` 全局，`papers.<id>` 按篇） |
| 并置读法 | 人 / 模型 | `data/judgements.json` |
| 公式角色 | 机械规则 + 争议项问模型 | `data/judgements_roles.json` |
| 宏展开、环境、排版删除 | 代码 | 运行时构造，不落盘 |

**优先级：TeX > 按篇答案 > 全局答案**。模型答案永远不会覆盖 TeX 的判定。

模型接口（本地和云端同一套代码）：

```bash
export NL_PREP_API_KEY=sk-...        # 或写进 ~/.config/nlprep/env（chmod 600）
python3 nlprep/scripts/pending_names.py --check-config     # 看解析结果，key 打码
python3 nlprep/scripts/pending_names.py --calibrate --limit 20
```

| 变量 | 默认值 |
|:--|:--|
| `NL_PREP_BACKEND` | `api-openai`（另有 `api-anthropic`、`local-openai`） |
| `NL_PREP_API_BASE` | `https://maas.qianwenaiapi.com/compatible-mode/v1` |
| `NL_PREP_ANTHROPIC_BASE` | `https://maas.qianwenaiapi.com/apps/anthropic` |
| `NL_PREP_API_MODEL` | `qwen3.7-flash` |
| `NL_PREP_LOCAL_BASE` | `http://127.0.0.1:11434/v1` |

---

## 4. 当前数字（实测，2026-11-16）

**全语料**：5614 篇，**0 篇不收敛**；词表外 433920 对 / 6516 个名字，每篇中位 **1**、p90 109。
词表外名字收集到 7159 个，其中 **953 个由 TeX 判定**。

**20 篇抽样**（`run_corpus.py --step 280 --limit 20`，四段全绿）：

| 指标 | 值 |
|:--|--:|
| 句 / 公式 | 12660 / 33491 |
| 词表外命令（篇×命令） | 180 |
| 词表外名字数 | 26 |
| roles 候选 | 1237 |
| 每段耗时中位数 | 0.2s（normalize 最长 2.7s） |

**401 篇抽样**：词表外 31442 对 / 1150 个名字，每篇中位 3、p90 130。
（会话开始时是 68886 对 / 1564 个名字，中位 43。）

---

## 5. 验证到了什么程度

| 检查 | 结果 | 方法 |
|:--|:--|:--|
| 不动点 | 全语料 **5614/5614**；20 篇抽样 20/20 | `measure.py --step 1`（全语料） / `run_corpus` |
| 结构没被破坏 | 20 篇 **0 篇**变差 | 花括号平衡、`\begin`/`\end` 配对，修前 vs 修后 |
| 正文没丢字 | 20 篇 **0 词**丢失 | 剥掉命令名后比较词集 |
| 单 token 参数正确 | 逐条核对 | `\B r x` → `B_{r}(x)`，`\B` 定义 `B_{#1}\pr{#2}` |
| 自测 | normalize 53、tex_oracle 10、其余 all | `--self-test` |
| 角色判定 | 模型 14/15 vs 机械 8/15 | 人工 31 条，模型与评分集不重叠 |

**没验证的**：展开的语义正确性（宏体解析错了文本照样完整）；`texdraw` 体里若有说明
文字会被一起收进图；只剩单字母变量的句子会被当"无词句"丢掉。

---

## 6. 已知缺口，按收益排序

1. **`\mathbbe`(91 次)、`\Set`(42 次) 没被展开**。这两个占了 20 篇剩余词表外的 74%。
   要么定义没被读到（`\input` 链断、`.sty` 没找到），要么读到了但被自引用/环拒绝。
   **这是下一个该查的**。
2. **人工答案只有 35 条**（可比较 31 条）。模型 93% 的准确率建立在 15 条评分项上，1 条
   错误就是 7 个百分点。扩法见 §6.1。
3. **`\xymatrixrowsep`/`xymatrixcolsep`（4 次）**：`\xymatrix` 的选项参数没跳过，一行正则。
4. **`\section*` 的星号**没识别，`\section*{Intro}` 留在正文里。

### 6.1 怎么扩人工答案

**三个答案库，各管一件事**

| 库 | 管什么 | 现在 | 谁读 |
|:--|:--|:--|:--|
| `data/judgements_roles.json` | 公式角色 constraint / proposition | 35 条，全答 | `roles.py --judgements` |
| `data/judgements.json` | 并置读法 apply / multiply / label / index | 388 条，全答 | `lexicon.py --judgements` |
| `data/name_answers.json` | 命令名 | 18 全局 + 6 按篇 | `normalize.py` 的 `NameTable` |

**扩 roles（当前最该做的）**

```bash
# 1. 导出候选，每条自带锚定窗口（上一句 / 目标句 / 下一句）
python3 nlprep/scripts/roles.py /tmp/run/<id>/formulas.json \
        /tmp/run/<id>/sentences.jsonl -o /tmp/x.json --todo /tmp/t_<id>.json

# 2. 把几篇的 items 合成一个文件，按优先级挑
# 3. 人逐条填 answer / introducer / note
# 4. 追加进 data/judgements_roles.json 的 items（字段与 --todo 输出一致），
#    保留 instructions / allowed_answers / answer_meaning 三个键
# 5. 校验
python3 nlprep/scripts/roles.py --self-test
python3 nlprep/scripts/ask_roles.py --compare /tmp/todo.json
```

**挑哪些条目答**：优先答"模型与机械规则不一致"和"模型说 unsure"的，随机抽的收益低得多。
按 `unit` 分层，避免全落在同一篇。

**回答的约定**（这是上一轮踩过的坑）：限制已有变量范围的 → `constraint`；
给对象命名/定义、或断言某事的 → `proposition`；句子不表态 → `unsure`。
判定依据写进 `note`，`introducer` 填决定性的那两三个词。

**规矩**

- 标注时**不能先看模型答案**，否则不构成对照；
- 示例集与评分集**不可重叠**（`ask_roles --compare` 按 `fid` 奇偶切分，一半进示例、一半评分）；
- 不要覆盖 `nlprep/out/<论文>/` 里的 `judgements*.json`、`sentence_answers.json`——那是既有
  答案，重跑会让公式 id 位移、判定挂到别的公式上；
- 改 `data/*.json` 之后跑一次对应的 `--self-test`，确认没破坏读取。

**工作量**（估算，未实测）：一条要读三句话，20–40 秒；35 → 100 条约半小时到 45 分钟，
到 200 条约 1.5 小时。

**另一条路（要标注清楚）**：先让模型预填、人只做纠正，快 3–5 倍。但这样得到的就不再是
独立对照，只能用于"扩覆盖面"，不能用来证明模型准确率——两者要分开存、分开报。

---

## 7. 踩过的坑（每一条都是实际发生的）

| 坑 | 教训 |
|:--|:--|
| 一次 `\usepackage` 失败（`pstricks` 没装）→ `Emergency stop` → 1344 个探针全丢 | 外部工具调用要隔离每个危险步骤，并检查"报告出来的比送进去的少" |
| 重建名字表时把已判定的名字忘了（它们已从输出消失，收集不到） | **重建必须与旧表合并**，不能覆盖 |
| 加了 `--paper-id` 参数却忘了接线 | 端到端跑一遍才能发现；单测发现不了"参数没接上" |
| 提示词把"定义"写成 `unsure`，模型照着执行 | 提示词里的约定必须是论文读者真正的约定 |
| `\typeout` 长行被折行切开 | 定界符要独占一行，不能靠位置 |
| 一次 `cp` 把改好的文件覆盖回去 | 暂存目录与仓库要 `cmp` 确认，再提交 |
| 减法式修复（删名字）可能连内容一起删 | 每次减少都要配一个"内容没少"的检查 |

---

## 8. 设计决定

- **封闭的归代码，开放的归模型**。TeX 能回答的不问模型；模型只答"论文自己的约定"。
- **模型输出永远是数据文件，不是运行时依赖**。仓库不装任何第三方包就能跑。
- **默认值不算结论**。`lexicon` 的 `default_if_unanswered` 只是回退，`open` 计数才是事实。
- **`--canonical` 是开关**，默认关闭，原始输入的行为一字不变（4 篇样例和 19 条角色判定
  依赖它）。
- **一个不动的验收**：不动点 + 词表封闭。但它们看不见"内容错位"，所以另有
  `verify_text.py`（裸命令旁的文字是否丢）和每次减少时的内容对比。

---

## 9. 历史

按时间的详细记录在 `HANDOVER-log.md`（17 节）。要点与对应提交：

| 日期 | 事 | commit |
|:--|:--|:--|
| 11-16 | 初版：管线、语料台账、13 篇基线 | `5df57aa` |
| 11-16 | 修第一轮的错：display 内容在环境外、环境展开从未触发、`\ifthenelse` 取错分支 | `5b76d9a` |
| 11-16 | 全部不动点：`@` 边界、宏引用环、别名覆盖论文定义 | `908474c` |
| 11-16 | 嵌套定义不读、`\ifthenelse` 去上限 | `b6ada35` |
| 11-16 | 问 TeX 名字：`tex_oracle.py`、`NameTable`、答案回灌 | `8385557` |
| 11-16 | 全语料覆盖、三个静默丢名字的坑 | `ff882e9` |
| 11-16 | 每篇可以有自己的答案 | `a2d79de` |
| 11-16 | 模型驱动（本地 + 云端 + 两种协议） | `78716be` |
| 11-16 | 环境文件读 key | `3769f91` |
| 11-16 | 20 篇端到端，抓出 `--paper-id` 没接线、占位符宏体 | `6b89198` |
| 11-16 | 规范文本接进 `latex2nl`、锚定窗口 | `38ca7f0` |
| 11-16 | 定义不当问题问、去掉只有公式的句子、驱动入库 | `e6d7dca` |
| 11-16 | 提示词写对约定、三类残留清理 | `8282a16` |
| 11-16 | 单 token 参数 | `32763fc` |

---

## 10. 仓库约定

- 不改 `articles/` 与 `articles/format_survey/`（基线）。
- 不改 `data/*.json` 里的人工判定；新判定走 `--export` / `--merge` 接口。
- `out/<论文>/` 里的 `judgements*.json`、`sentence_answers.json` 是人工答案，重跑会
  让公式 id 位移、判定挂错，**不要覆盖**。
- 兄弟仓库 `GTED/`、`dsr/`、`DepCCG/`、`SPRING/` 是独立仓库，不要动。
- Windows 侧编辑要用暂存目录 `/mnt/c/Users/asus/AppData/Local/Temp/nlprep_stage/`，
  `write` 工具写不了 `\\wsl.localhost` 路径。
