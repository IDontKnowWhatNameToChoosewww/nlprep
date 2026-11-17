# FONT-GROUPS.md 的复核：诊断对，方案要改

2026-11-18。对 `FONT-GROUPS.md` 的复核记录。**只读，仓库文件一个没改**，跑完 `git status --short` 只剩一个此前就存在的未跟踪文件。

方法：20 篇抽样（`run_corpus` 的 `--step 280 --limit 20` 同一批）+ `goldbach.tex`，在 `/tmp` 里给 `Normalizer._font_groups` 与 `Normalizer._drop_bare` 各挂一个只记录输入的探针，跑完整管线，再按公式/正文两种模式给每个开关分类；边界情况用小输入单独跑到底（normalize → latex2nl → lexicon 三段）。文中的"实测"都是这样得到的。**模式划分用的是近似扫描器，量级可信，个位数不精确**；涉及精确计数的结论我标了出处。

---

## 一、结论

原文的**诊断和分层是对的，照它写的规则实现会出新错，而且漏掉了比 `WEH` 更大的几类情况**。

| 原文的判断 | 复核 |
|:--|:--|
| 字体信息丢在 `_font_groups`（`normalize.py:1282`） | **对**。开关先被 `_drop_bare` 换成标记（`normalize.py:771-779`），`_font_groups` 拆括号时把标记连同"是什么字体"一起清掉 |
| `_drop_bare` 只删名字、不动组是有意的 | **对**。`\noindent{\bf Step 1.}` 必须保住标题，标记就是为此留的交接口 |
| 判断该下移，`normalize` 只保证据 | **对**。这是全文最站得住的一条 |
| 方案：字体开关组与字体命令无条件等价（R1） | **方向对，写法不对**。整体包一层会改结构（见 3.1） |
| 方案：`\mathrm{X}` 在正文层透明（R2） | **对，但不能加进 `FORMAT_CMDS`**（见 3.4） |
| 规模 1,317 处 / 11 篇 | **复现不出来**（见第五节，三个口径分别是 174、739、724） |
| `\mathrm{x}` 与 `x` 等价 | **不对**。lexicon 给的是两个不同符号，这正是想要的（见 4.5） |

**最重要的一条原文没提**：这不只是"多字母名字"的问题。`{\rm d}`、`{\cal A}`、`{\rm e}` 这类单字母同样被抹平，和排版变量 `d`、`A`、`e` 混成同一个符号——那是**改数学**，比假并置严重。

---

## 二、被抹平的信息有多普遍

全语料源码里按开关名计数（`grep -rhoE '\{\\<switch>[^A-Za-z@]'`，含二进制文件跳过）：

| 开关 | 用处数 | 篇数 |
|:--|--:|--:|
| `{\rm` | 131,690 | 2,709 |
| `{\bf` | 102,275 | 3,227 |
| `{\it` | 50,207 | 2,204 |
| `{\cal` | 17,306 | 439 |
| `{\sf` | 11,279 | 319 |
| `{\sc` | 9,617 | 500 |
| `{\tt` | 3,860 | 600 |

20 篇里"数学模式中出现开关"的有 11 篇、724 处，按名字分：

| 开关 | 数学里 | 正文里 |
|:--|--:|--:|
| `\rm` | 590 | 141 |
| `\bf` | 40 | 88 |
| `\normalfont` | 35 | 121 |
| `\em` | 21 | 89 |
| `\bfseries` | 20 | 65 |
| `small` / `footnotesize` / `large` / `scriptsize` / `normalsize` / `Large` | 16 | 55 |
| `\it` | 2 | 127 |

两点由此确定：

1. **要转换的只有字号之外、数学里真正选择字形的六个**：`rm`/`bf`/`it`/`sf`/`tt`/`cal`。`\normalfont`、`\bfseries`、`\em`、字号这些在数学里出现多半来自宏体，**今天删掉是对的，不要转**——原文把 `\sc → \textsc`、`\bfseries` 之类一起列进 R1，会把纯排版开关变成字体命令。
2. **`\sc` 不该有数学映射**。它没有对应的数学字体命令，原文写 `{\sc X} → \textsc{X}` 会把数学内容变成正文模式。

724 处里 **348 处是 `\mathop{\rm deg}` 这类参数**（如 `1808.01468` 的 `\mathop{\rm deg}\nolimits`），lexicon 已经把它读成算子名 `deg`；这些**不需要改形状**，只要在参数里删掉开关。真正要改形状的约 **376 处**。

---

## 三、照原文实现会出的新错

### 3.1 R1 整体包一层，会改结构

TeX 里字体开关只换字形，不改结构：`{\bf R^2}` 与 `\mathbf{R}^2` 等价，不是 `\mathbf{R^2}`。实测两种写法在 lexicon 里的差别：

| 输入 | 现状 | 若按原文把整个内容包起来 |
|:--|:--|:--|
| `${\bf R^2}$` | expanded `R^2`，符号 `R`（字体丢了，结构对） | `\mathbf{R^2}` → lexicon 把**指数吞进符号**，得到一个符号 `\mathbf{R^2}` |
| `$\rm f(x)=0$`（开关管到公式末） | `f(x)=0`，role `proposition`，`top_relation` `=` | `\mathrm{f(x)=0}` → role 变 `term`，**`top_relation` 丢了** |

第二条是最要命的：一个命题被降级成名词，`roles.py` 的机械判定和下游的建树都跟着错。

**改法**：按**字母串**分配，不是按内容整块包。作用域内每个连续的 `[A-Za-z0-9]+` 各自包一层：

```
{\bf R^2}    →  \mathbf{R}^2
{\rm WEH}    →  \mathrm{WEH}
$\rm f(x)=0$ →  \mathrm{f}(\mathrm{x})=0
```

这仍然是语法变换（TeX 的组语义 + 字体只管字形），不是"按内容猜"——原文第 4 节担心的那件事没有被引进来。

### 3.2 只认"组的开头就是开关"，漏掉两类

原文的规则据 `_font_groups` 现有的 `pattern`（`\{\s*(?:标记|\\开关)\s*`）出发，即要求组以开关开头。实测漏掉：

| 漏掉的写法 | 现状 | 例子 |
|:--|:--|:--|
| **开关前有间距命令** | `$\int f(x){\,\rm d}x$` → expanded `\int f(x){ d}x`，**花括号漏进公式** | `1504.04132` 一篇 61 处 |
| **没有括号的开关**（管到公式末） | `$\rm f(x)=0$` → 字体信息全丢 | 见 3.1 |

TeX 的作用域是"开关到所在组结束"，与前面有没有别的东西无关。所以 `\x01` 之后其实不需要 `{`：只要在数学模式里遇到标记，就从那里取到外层组的结尾（没有外层组就取到公式结尾）。

### 3.3 "是命令参数就不拆"这条守卫会误判

`_font_groups` 用 `argument = re.compile(r"\\[A-Za-z@]+\*?\s*$")`（`normalize.py:1299`）判断组是不是命令参数——**任何**命令名后面跟 `{` 都算。但 `\in`、`\ge`、`\cdot`、`\to`、`\circ`、`=` 后面跟着的 `{` 是内容分组，不是参数。实测：

```
$v\in{\rm Lip}(\Omega)$   →   v\in{ Lip}(\Omega)
                              符号 L · i · p，构造 L · i、i · p
$v\in\mathrm{Lip}(\Omega)$ →   v\in\mathrm{Lip}(\Omega)
                              符号 \mathrm{Lip}，构造 \mathrm{Lip} (…
```

**改法**：守卫只对真带参数的命令成立——分节命令族、`\text`/`\mbox`/`\hbox`/`\textrm` 族、`\mathop`/`\operatorname`。判据取词表的 kind/arity，不要用"任何命令名"。

### 3.4 R2 不能加进 `FORMAT_CMDS`

`FORMAT_CMDS`（`latex2nl.py:1138`）有两个用途，只该改一个：

1. **找公式时跳过命令名**（`latex2nl.py:1444-1448`）——`\textbf{Property $(i)$}` 里的公式要抽出来；
2. **正文里去掉命令**（`unwrap_formatting`，`latex2nl.py:1142`，调用点 `2475`、`2891`）。

但 `verify_formulas.py:71` 拿 `FORMAT_CMDS` 当**白名单**：名单里的命令丢了不算"内容丢失"。把 `mathbf` 等加进去，等于让"`\mathbf` 消失"从检查里豁免。

**改法**：新建 `MATH_FONT_CMDS = ("mathrm", "mathbf", "mathit", "mathsf", "mathtt", "mathcal")`，只在这两处用（`unwrap_formatting` 加一个可选参数，默认包含它）；`FORMAT_CMDS` 本身不动，`verify_formulas` 的白名单因此不变。

### 3.5 R1 与 R2 必须同一次提交

只做 R1 会**破坏正文**：`{\bf Step 1.}` 变成 `\mathbf{Step 1.}` 之后，`\mathbf` 不在 `FORMAT_CMDS` 里，正文就会带着它进句子，还会吃掉句界。实测：

| 输入 | 现在 | 只有 R1 | R1 + R2 |
|:--|:--|:--|:--|
| `\noindent{\bf Step 1.} We show it.` | `Step 1.` / `We show it.` 两句 | — | 两句（不变） |
| `\noindent\mathbf{Step 1.} We show it.` | **一句**：`\mathbf{Step 1.} We show it.` | 同左 | `Step 1.` / `We show it.` 两句 |
| `{\bf Proposition $(1+a)$.} Fix $n$ first.` | 两句，公式 `(1+a)`、`n` 都抽出 | — | 不变 |

最后一行证明了"R1 + R2 之后正文回得去"：在进程里把六个数学字体命令加进 `FORMAT_CMDS`（模拟 R2），`\noindent\mathbf{Step 1.}` 与 `\mathbf{Proposition $(1+a)$.}` 都恢复成两句、公式照常抽出。

---

## 四、修正后的规则

### R1′（语法，`normalize`）

作用域：数学模式里，从 `\rm`/`\bf`/`\it`/`\sf`/`\tt`/`\cal` 起到它所在组结束；没有外层组就到公式结束。作用域内**逐个字母串**包成对应的字体命令。

| 项 | 规定 |
|:--|:--|
| 字母串 | 连续的 `[A-Za-z0-9]+`；碰到控制词、`{`、`}`、`$`、关系符就断 |
| 跳过 | `\text{}`/`\mbox{}`/`\hbox{}` 的参数、组内的 `$…$`、控制词本身 |
| 开关前的间距 | `\,`、`\;`、`\ ` 属于作用域内容，不阻止转换，也不再把自己的括号留下 |
| `\mathop`/`\operatorname` 参数里 | 开关**直接删**，不转（里面本来就是直立，转了会把算子键变成 `\mathrm{deg}`） |
| 数学之外 | 不转，交给 R2 |
| 非字形开关 | `\bfseries`、`\normalfont`、`\em`、字号——保持今天的行为：删掉 |
| 未闭合组 | `find_group_end` 返回 `None` 时**不动**（宁可留一个开关，不吞正文） |
| 命令参数 | 只对真带参数的命令保留括号（分节族、`\text` 族、`\mathop` 族） |

对照表只有六条，且只在数学模式里用：

```
\rm → \mathrm    \bf → \mathbf    \it → \mathit
\sf → \mathsf    \tt → \mathtt    \cal → \mathcal
```

### R2′（下移，`latex2nl`）

`MATH_FONT_CMDS` 六个名字，用在两处：找公式时只跳命令名（保住参数里的 `$…$`）；正文侧 `unwrap_formatting` 把它们当纯排版命令去掉。`FORMAT_CMDS` 不变。

### 与 S4 的区分（同意原文第 8 节）

`\text{pr}` 要提升成 `\operatorname{pr}`，需要证据（算子答案/论文声明）；`{\rm WEH}` 不需要证据，字体已经说明了意图，只要别把它扔掉。两条不能合并。

---

## 五、原文要改的数字与说法

| 位置 | 原文 | 复核结果 |
|:--|:--|:--|
| 第 1 节规模表 | 旧式直立组 1,317 处 / 11 篇 | 三个口径都对不上：① 源码里 `{\rm`/`{\bf` 后跟 ≥2 字母 **174 处 / 13 篇**；② 宏展开后、`_font_groups` 输入处以 ≥2 字母开头的字体组 **739 处 / 13 篇**；③ 数学模式里的字体开关 **724 处 / 11 篇**（含 348 处 `\mathop` 参数，不改形状），**真正要改形状的约 376 处**。建议按 ③ 写，并注明"数学/正文的划分来自近似扫描" |
| 第 1 节现象表 | 只列了"三个变量的乘积" | 漏了单字母合并：`{\rm d}`、`{\cal A}` 与排版变量 `d`、`A` 混成同一个符号（`${\rm d}x$` 实测符号是 `d`、`x`）。这条比假并置严重，应写进去 |
| 第 5 节对照表 | `{\rm x}`（单字母）→ "一个标识符，与 `x` 等价" | **不等价，也不该等价**。实测 `\mathrm{x}` 与 `x` 是 lexicon 里两个不同符号。原文这句会让人以为合并是对的 |
| 第 5 节对照表 | `{\sc X} → \textsc{X}` | 删掉。`\sc` 没有数学字体对应，转成 `\textsc` 会把数学内容变成正文 |
| 第 5 节 | `\bfseries`、字号等也列进 R1 | 改为"保持删掉"，否则纯排版开关会被转成字体命令 |
| 第 5 节 | `{\bf WEH}MATH265` "不新增问题" | 实测：`\mathbf{WEH}MATH265` 后占位符仍可识别，**这条判断对** |
| 第 3 节 | `_drop_bare` 在 `normalize.py:667` | 那是 `BARE_DROP` 元组的起始行；把开关换成标记的是 `771-779` |
| 第 7 节验收 | "直立组 1,317 → 0（全部变成 `\mathrm{…}`）" | 不对。数学里的才转，正文里的由 R2 拆成文字；目标应是"数学里的 724 处不再残留开关标记，其中 348 处 `\mathop` 参数直接删" |

---

## 六、先红后绿的探针

每条都要先跑红。第 5–7、11–12 条是**回归探针**：它们现在是绿的，改完必须仍然绿。

| # | 输入 | 现状（红/绿） | 修好之后 |
|--:|:--|:--|:--|
| 1 | `Here ${\rm WEH}(\theta)$ holds.` | 红：符号 `E`、`H`、`W`，构造 `E · H`、`H (…`、`W · E` | expanded `\mathrm{WEH}(\theta)`，符号 `\mathrm{WEH}` 与 `\theta`，构造 `\mathrm{WEH} (…` |
| 2 | `Take ${\bf R^2}$ here.` | 红：expanded `R^2`，字体丢了 | expanded `\mathbf{R}^2`，符号 `\mathbf R`（指数不进符号） |
| 3 | `So $\int f(x)\,{\rm d}x$ is finite.` | 红：expanded `\int f(x)dx`，`d` 与变量混同 | expanded `\int f(x)\mathrm{d}x`，符号含 `\mathrm{d}` |
| 4 | `So $\int f(x){\,\rm d}x$ is finite.` | 红：expanded `\int f(x){ d}x`，**括号泄漏** | expanded `\int f(x)\mathrm{d}x`，无残留 `{` |
| 5 | `Then $\rm f(x)=0$ holds.` | 绿：`proposition`，`top_relation` `=` | 仍 `proposition`、`top_relation` `=` |
| 6 | `Let $v\in{\rm Lip}(\Omega)$ be given.` | 红：expanded `v\in{ Lip}(\Omega)`，符号 `L`、`i`、`p` | expanded `v\in\mathrm{Lip}(\Omega)`，符号 `\mathrm{Lip}` |
| 7 | `Both ${\cal A}$ and $A$ appear.` | 红：两者同一个符号 `A` | `\mathcal A` 与 `A` 两个不同符号 |
| 8 | `\noindent{\bf Step 1.} We show it.` | 绿：两句 `Step 1.` / `We show it.` | 不变 |
| 9 | `\noindent\mathbf{Step 1.} We show it.` | 红：一句，正文带 `\mathbf{Step 1.}` | 两句，同 8 |
| 10 | `{\bf Proposition $(1+a)$.} Fix $n$ first.` | 绿：两句，公式 `(1+a)`、`n` 抽出 | 不变 |
| 11 | `\subsubsection*{\bf Proof}` | 绿：整段随分节机制删掉 | 不变 |
| 12 | `We write $\mathop{\rm deg}\nolimits(f)$ here.` | 绿：expanded `\mathop{ deg}\nolimits(f)`，算子键 `deg` | 不变（开关在参数里直接删，键仍是 `deg`） |

第 5、12 条是这次最关键的两条：**它们挡住"整体包一层"和"参数里也转"两种写法。**

---

## 七、20 篇验收与影响面

| 判据 | 要求 |
|:--|:--|
| 句数 / 公式数 | 相对 S0 基线 12,160 / 33,938 不变；变了的逐条解释 |
| goldbach | 词表里的 `W · E`、`E · H` 消失 |
| `verify_formulas` | rc 0 保持（白名单不能因为 R2 放宽，见 3.4） |
| `verify_text` | 站点数与丢失数不比今天差 |
| 不动点 | 全绿。R1′ 是 `normalize` 里第一处**改变数学文本形状**的改动（以前只删不改），不动点性质要重新验 |
| `roles.py --check-answers` | 125 条答案里 **45 条**落在这 11 篇；公式文本含开关且形状变了的会被判 stale。**逐条列出来**，确认是"公式真的变了"而不是"套错了位置"；需要时按 SB 的流程重锚 |
| `lexicon` 构造签名 | 会变（`d · x` → `\mathrm{d} · x` 这类）。`data/judgements.json` 里 388 个问题按旧签名存，**要重对**，否则那批问题永远对不上 |
| 自测 | `normalize --self-test`、`latex2nl --self-test`、`lexicon --self-test` 全绿；`tests/probe_split.py` 现有 4 条字体组探针不变，新增 7 条 |

**规模与风险**：20 篇里 11 篇受影响、约 376 处改形状；全语料是 2,709 篇（`{\rm`）+ 3,227 篇（`{\bf`），所以这不是抽样问题。改动集中在两个函数（`_font_groups`、`unwrap_formatting`）和一个新列表；回退 = 恢复 `_font_groups`，R2 的列表去掉即可，两者都不碰数据文件。真正的成本在第七节最后两行：**45 条答案与 388 个并置问题要重新对锚**。

---

## 八、原文里我同意的部分

- 第 2 节（TeX 里两种写法为什么等价）、第 3 节（信息丢在哪一步）、第 6 节边界情况里的"未闭合组不动"、"分节命令的组不拆"、"`{\bf WEH}MATH265` 不新增问题"，以及第 8 节与 S4 的区分——都对，不用改。
- 第 9 节（`grid` 容器外泄，20 篇 180 条，`a · s` 这类假并置）判断正确，且确实与字体无关：修法是把 `grid` 标成不透明容器（照 `diagram` 的模式），另文处理。**它与本文有一处耦合**：如果把 `grid` 里的内容也按 R1′ 分配字体，那批假并置会变形状而不是消失，所以两件事的先后要看 `grid` 那条什么时候做——建议先做 `grid` 不透明，再做字体；否则第七节的构造签名要重对两次。
