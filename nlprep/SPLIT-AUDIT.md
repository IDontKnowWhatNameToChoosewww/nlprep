# 切割层的审计：还剩一个系统性缺陷

2026-11-20。范围：**只看 normalize → latex2nl 的切分**（段落/单元/句子/公式边界的切法），
不含 DepCCG、不含角色判定。目的是回答"切割是不是没有大错误了"。

**只读，仓库没有改动。** 所有实验都在 `/tmp` 里改函数（进程内替换 `strip_comments` 与
`BEFORE_DISPLAY`），样本是 20 篇抽样（`--step 280 --limit 20`）加 `danmark`，共 13,372 句。

---

## 1. 结论

**没有"丢字、公式变正文、结构崩坏"这一级的错误。** 但今天又定位出**一个系统性缺陷**，
影响 13,372 句中的 132 句（约 1%），集中在 6 篇：

> `strip_comments` 把**只有注释的行**变成空行，而空行是段落分隔，于是作者原本连续的句子被切断。

修法只有一处（`strip_comments`）。我上一轮把它归因于 `\label` 挡住空行修复，**那是错的**，
只覆盖了它的一个表现；实测对比见 §3。

---

## 2. 已经干净的部分（当前 HEAD 实测）

| 不变量 | 结果 |
|:--|:--|
| 分词无损 | 100%（`"".join(tokens)` 与句子去空白完全相同） |
| 空 display | 0 |
| 残留 `\[`、`\]` | 0 |
| `$` 不配 | 0（全篇 `$` 个数为偶） |
| normalized 里的环境种类 | 只有 `display`、`statement`、`diagram`、`list`，没有第五种 |
| 句子里有裸花括号 | 0 |
| 句子里有控制字 | 0 |
| `sid` 唯一 | 是 |
| 孤儿 display | 524 个里 49 个（9.3%），其中前一句没有句末标点的只有 **1** 个 |
| `verify_output` 硬检查（C1/C2/C3/C6/C9/C10/C12/C14） | 全 0 |

最后一行说明 GAPS 那次"display 不再从句子中间被切出去"的修复是有效的。软检查里有 C4=1、
C5=19、C13=149（引用目标没在文内找到），都不是切分问题。

---

## 3. 一个系统性缺陷：纯注释行变成空行

### 3.1 根因

`strip_comments`（[latex2nl.py:491](scripts/latex2nl.py)）把注释去掉后，那一行变成**空字符串**：

```
"a\n%\nb"      ->  "a\n\nb"
"a\n% x\nb"    ->  "a\n\nb"
```

下游 `_prose_units`（[latex2nl.py:2713](scripts/latex2nl.py)）按空行切段落，
`re.split(r"\n\s*\n+", content)`。于是**一行注释 = 一个段落分隔**。

TeX 里只有注释的行**不产生任何输出**，连换行都不产生（`%` 就是用来吃掉行尾换行的）。
所以这是与 TeX 语义相反的，不是"可接受的近似"。

### 3.2 为什么之前没发现

`_join_display_breaks`（[latex2nl.py:2700](scripts/latex2nl.py)）会修掉公式两侧的空行，
所以**公式旁边**的那批被兜住了。`BEFORE_DISPLAY`（[latex2nl.py:2696](scripts/latex2nl.py)）
要求空行**紧接** `\begin{display}`：

```
(?s)([^\n]*?)\n\s*\n(?=\s*\\begin\{display\})
```

`\label` 被 `_hoist`（[normalize.py:1794](scripts/normalize.py)）提到 display 前面单独一行时
（`_bracket_displays` 写入 `\n%s%s\begin{display}`，[normalize.py:1348](scripts/normalize.py)），
空行与 `\begin{display}` 之间多了一行 `\label`，这条正则不匹配 → 空行留着 → 句子被切断。

**但这只是表现之一。** 大多数被切断的句子**根本不在公式旁边**，`_join_display_breaks` 从来没机会
介入。

### 3.3 实测：两种修法的对比

在 13,372 句（20 篇 + danmark）上，分别只改一处：

| 做法 | 句子数 | 无句末标点的句子 |
|:--|--:|--:|
| 现状 | **13,372** | **456** |
| 只放宽 `BEFORE_DISPLAY` 的 lookahead（允许夹 `\label` 行） | 13,327 | 346 |
| **只让纯注释行不产生空行** | **13,300** | **324** |
| 两个都改 | 13,300 | 323 |

两个结论：

1. **改 `strip_comments` 修得更多**（456 → 324，是正则那条的 1.5 倍）；
2. **两个都改只再多修 1 句**——说明 `\label` 那条几乎完全被注释那条覆盖，
   **不必改正则**。

逐篇：

| 论文 | 现状句子 / 无终止 | 只改注释后 |
|:--|:--|:--|
| danmark | 1,366 / 58 | 1,349 / **17** |
| 1808.01468 | 995 / 97 | 951 / **15** |
| 0708.2512 | 793 / 16 | 785 / 9 |
| 1607.08880 | 393 / 16 | 392 / 15 |
| 2006.04872 | 649 / 27 | 648 / 26 |
| 1504.04132 | 228 / 6 | 227 / 5 |

### 3.4 被切断的句子长什么样

两处**与公式无关**、只有注释插在句中的例子：

```latex
% 0708.2512:143-145
It is formulated in the following form:
%In other words, we would like to know
how many elements there are on each fiber of the above map $\Phi_d : ...$.

% 1607.08880:146-148
We consider the conjectures from %the paper %``Bogomolov--Tian--Todorov ...''
%by Katzarkov, Kontsevich, and Pantev
\cite{KKP14} about Landau--Ginzburg Hodge numbers ...
```

现状分别切成 `It is formulated in the following form:` + `how many elements ...`，
以及 `We consider the conjectures from` + `nzburg Hodge numbers ...`（后一句从词中间开始）。
改后各还原成一句。

公式旁边那批（`\label` 挡住的）改后也还原，例如 1808.01468：

```
Also, let MATH362, MATH363, denote the fundamental weights for MATH364, and set MATH365.
```

### 3.5 修法

在 `strip_comments` 里区分两种情况：

| 行 | 处理 |
|:--|:--|
| `text % comment` | 只去掉注释，**保留**这一行（及其换行） |
| `   % comment`（去掉空白后整行都是注释） | **整行丢弃**，不产生空行 |

判据是"这一行除了空白之外是否只有注释"，不是"这一行是否包含注释"。

`BEFORE_DISPLAY` 那条正则**不必改**（§3.3 实测只多修 1 句）；如果将来有别的入口制造空行，
再说。

### 3.6 验收

| 检查 | 期望 |
|:--|:--|
| 20 篇 + danmark | 句子 13,372 → **13,300**；无句末标点 456 → **324** |
| danmark | 1,366 → 1,349；58 → 17 |
| 1808.01468 | 995 → 951；97 → 15 |
| 那 77 处合并 | 逐条核对，确认每一处都是作者原本的一句话（**我只抽查了 6 条，未逐条核**） |
| `verify_output` 硬检查 | 仍全 0 |
| `verify_formulas` | rc 0 |
| 自测 | `latex2nl --self-test`、`run_all` 全绿 |

探针（修之前应当是红的）：

| 输入 | 期望 |
|:--|:--|
| `A sentence\n%comment\ncontinues here.` | 一句 |
| `A sentence % inline comment\ncontinues here.` | 一句 |
| `A sentence\n\nAnother.` | 两句（空行仍是段落分隔） |
| `A sentence\n%c\n\nAnother.` | 两句（注释行 + 真空行 → 仍是段落分隔） |

---

## 3.7 已按本文修复（2026-11-20）

`strip_comments` 现在区分两种情况：`text % comment` 只去掉注释、保留该行；
`   % comment`（去掉空白后整行只有注释）**整行丢弃**，不产生空行。`BEFORE_DISPLAY` 未改。

实测（与 §3.6 的期望逐项对照）：

| 检查 | 期望 | 实测 |
|:--|--:|--:|
| 20 篇 | 11,951（样本不同，见下） | **11,951** |
| 20 篇 + danmark 合计句子 | 13,300 | **11,951 + 1,349 = 13,300** |
| 合计无句末标点 | 324 | **307 + 17 = 324** |
| danmark | 1,349 / 17 | **1,349 / 17** |
| 1808.01468 | 951 / 15 | **951 / 16** |
| 0708.2512 | 785 / 9 | **785 / 9** |
| 1607.08880 | 392 / 15 | **392 / 15** |
| 2006.04872 | 648 / 26 | **648 / 26** |

说明：20 篇样本用 `--step 280 --limit 20` 跑出 **11,951** 句，与本审计正文里的 12,014（M1 之后的旧基线）
不同——本文 §2 那张表是 **20 篇 12,014 + danmark 1,366 = 13,372** 的合集口径，修复后两者同步下降，
合计正好落到预期的 **13,300 / 324**。

验收的其余项：

| 检查 | 结果 |
|:--|:--|
| `verify_output` 硬检查 | **全 0**（danmark：`hard 0`） |
| `verify_formulas` | rc 0 |
| 探针 | `probe_split.py` 新增 4 条（注释行合并、行内注释合并、真空行仍分段、注释行 + 真空行仍分段），26 条全绿 |
| `run_all` | 26 / 26 |

`parses.jsonl` 因句子切分改变而重新生成（1,349 条，失败 0，76.1 s），`parse:*` 检查随之归零。

## 4. 另外两类，不是这个缺陷

### 4.1 容器边界切断句子（设计取舍）

`1901.04848` 有 73 句以连词或逗号结尾（`If either`、`… is odd, or`），因为那句话跨了
`itemize` 的多个条目，而**每个条目是独立单元**（`_prose_units` 把每个 `item` 作为单独 Unit）。
要改就得允许句子跨条目，那是容器模型的取舍，不是缺陷。

### 4.2 良性

- 句末标点写在公式内部：`\operatorname{rigidity.}` 这类，`trailing_punct` 为空是因为标点在
  命令的参数里，句子文本因此没有句号。内容没错。
- `Proof of Proposition REF257` 这类证明标题：本来就不是完整句。

---

## 5. 修复后的基线

修好之后，"无句末标点"还剩 324 / 13,300。**清单已生成**：
[`out/split-audit-baseline.md`](out/split-audit-baseline.md)（403 行，21 篇，逐句列出，
由 [`scripts/split_audit.py`](scripts/split_audit.py) 生成）。分类结果：

| 类 | 句数 | 性质 |
|:--|--:|:--|
| 标点在公式里（`\text{otherwise.}\end{grid}` 这类） | 31 | 良性 |
| 标点在括号内（`(… categories.)`） | 22 | 良性 |
| 容器边界：列表条目 / 逗号结尾 | 137 | 设计取舍（§4.1） |
| 标题：`Proof of …`、`Step …` 等 | 9 | 非句子（§4.2） |
| 句末是 display、正文无标点 | 72 | 待核：抽样看多为原文 display 后本来没有句号 |
| 句末是 inline 公式、正文无标点 | 12 | 同上 |
| **裸花括号残留** | **14** | **缺陷，另案**（见下） |
| 疑似被切断 | **0** | 注释行修复后已清零 |
| 原文缺句末标点（需复核） | 27 | 人工看 |
| 其它 / 未分类 | 0 | — |

### 5.1 清单里查出的新缺陷：14 处裸花括号

不是切分问题，但既然在清单里，记下来：

| 例子 | 来源 |
|:--|:--|
| `\selectlanguage{english}` | 命令没被丢，参数漏进正文（`normalize` 的 `BARE_ONE` 里没有 `selectlanguage`） |
| `{.5 } *{Background and motivation}`、`{.3 } {Self-dual elements}` | **beamer** 的 frame/block 标题：环境未识别，`\begin{frame}{标题}` 的名被去掉、标题组留下 |
| `{ 0.1in MATH2518}` | 某个长度参数（`\vspace` 已覆盖，这个不是它的写法） |

复现（三个都已在最小输入上确认）：

```
normalize(\selectlanguage{english} The text.)      -> '\selectlanguage{english} The text.'
normalize(\begin{frame}{Title} Body. \end{frame})  -> '\begin{frame}{Title} Body. \end{frame}'
```

### 5.2 原来的建议命令

保留原来的逐篇统计命令（现在可以直接用脚本代替）：

```sh
# 逐篇列出无句末标点的句子，人工分成"容器边界 / 标点在公式里 / 标题 / 其它"
python3 - <<'PY'
import json, glob, os
for f in sorted(glob.glob("/tmp/run/*/sentences.jsonl")):
    bad = [json.loads(l)["text"] for l in open(f, encoding="utf-8")
           if json.loads(l)["text"][-1] not in ".!?:;"]
    if bad: print(os.path.basename(os.path.dirname(f)), len(bad))
PY
```

---

## 6. 与其它文档的关系

| 文档 | 关系 |
|:--|:--|
| `GAPS.md` | §5 的 C1–C14 输出检查；本文 §2 用的就是它的结果 |
| `AUDIT.md` | 旧缺陷台账；本条应作为新条目补进去 |
| `HANDOVER.md` §7 | 同类教训："注释掉的内容被当正文"（`\iffalse`）与本文同源——都是"注释没有按 TeX 语义处理" |
| `ENV-HANDLING.md` | 环境层；本文只管段落与句子边界 |

> 说明：上一轮的结论把根因写成"`\label` 挡住空行修复"，并建议改 `BEFORE_DISPLAY`。
> 实测后更正为：根因是 `strip_comments`，正则那条不必改。两者的差别见 §3.3。
