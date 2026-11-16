# 处理规则总表

这张表回答一个问题：**遇到一种 LaTeX 构造，管线怎么判**。
它不按 TeX 的 atom 类（mathord/mathrel/…）判，按**它在论文里是内容还是排版**判。
每条规则都写了代表名字、代码位置、以及它当初是用多少真实用法量出来的。

> 维护方式：新规则先加代码和自测，再回这张表加一行；数字用 `run_corpus --step 5`
> 抽样实测，不要写"很多"。

---

## 一、六个动作

| # | 动作 | 判据 | 代表 | 代码 |
|:--|:--|:--|:--|:--|
| 1 | **读声明**：名字是寄存器/环境，不是词 | 论文自己声明过 | `\newlength\bshft`、`\newsavebox\myboxA`、`\newtheorem{rmk}{Remark}` | `normalize()` 里扫 `\newlength/\newdimen/\newskip/\newcount/\newtoks/\newsavebox/\newbox/\newif/\chardef/\mathchardef`；`read_theorem_decls()` |
| 2 | **保内容、丢外壳** | 外壳只说明怎么画 | `\abs{x}`→`|x|`、`\accentset{\ast}{W}`→`W`、`\scalerel*{(}{x}`→`(`、`\textup{x}`→`x` | `_unwrap_one`、`_unwrap_last_arg`、`_unwrap_first_arg`、`_wrap_arg`、`UNWRAP_ONE` |
| 3 | **整条丢** | 不印任何内容 | 间距 `\medspace`、`\special{…}`、`\vrule`、`\marginpar{…}`、`\tag{…}`、`\proof[…]`、`\xspace` | `BARE_ONE`（连参数）、`BARE_DROP`（只丢名）、`PLUMBING` |
| 4 | **改写为等价** | 同义，换个写法 | `\nicefrac`/`\mfrac`→`\frac`、`\colonequals`→`:=`、`\dots`→`…`、`\ae`→æ、`\SREF34`→§34、`\theequation`→删 | `_drop_bare` 里的 `re.sub` 段 |
| 5 | **环境标记**：容器按十类处理 | 环境语义 | `display`/`grid`/`list`/`statement`/`diagram`/`drop`… | `_envs()`、`data/env_classes.json` |
| 6 | **判不了 → 队列** | TeX 也没定义、论文也没定义 | `\vb`、`\sm`、`\nbd` | `pending_names.py` → `data/name_answers.json` |

**先判 1，再判 2/3/4，最后才是 5**：声明过的名字在展开时就已经消失，轮不到后面几类。

---

## 二、命令：各表里都有什么（从代码里数出来的）

| 表 | 条数 | 内容 |
|:--|--:|:--|
| `BARE_ONE`（丢名 + 最多 3 组参数） | 45 | `vspace` `footnote` `index` `color` `thispagestyle` `phantom` `Needspace` `special` `medspace` 一族 `originalleft/right` `printbibliography` |
| `BARE_DROP`（只丢名） | 80 | `quad` `qquad` `noindent` `centering` 字号一族（`small`/`Large`/…）`rm`/`bf`/`it` 字体一族 `qed` `nonumber` `strut` `xspace` |
| `UNWRAP_ONE`（留参数） | 7 | `ensuremath` `enquote` `emph` `textnormal` `reflectbox` `ThisStyle` `ooalign` |
| `PLUMBING`（`@` 内部名） | 14 | `m@th` `if@compatibility` `@ifnextchar` `SavedStyle*`（正则） `y@ng` `p@` `ex@` |
| `DEF_CMDS`（读定义后丢） | 38 | `newcommand` `DeclareMathOperator` `DeclareMathSymbol` `DeclareMathAlphabet` `NewDocumentCommand` `newtheorem` `newenvironment` … |
| `TITLE_CMDS`（连参数丢） | 16 | `title` `author` `date` `thanks` `address` `orcid` `keywords` … |

正则类（在 `_drop_bare` 里，不占表）：

| 规则 | 处理 |
|:--|:--|
| `\@…`（不含 `\@startsection`） | 丢 |
| `\SavedStyle*` | 丢（mathstyle 占位符） |
| `\m@th` 连字母（`\m@thV`） | 丢 |
| `\ifnum\mathgroup=\X` | 整个判断丢（字体测试） |
| `\the<计数器>` | 丢（值在引用表里） |
| 声明过的寄存器名 | 丢（见动作 1） |
| `\big`/`\Big`/`\bigg`/`\Bigg`(+l/m/r) | 只留分隔符 |
| `\ae` `\oe` `\aa` `\o` | 转字符 |

---

## 三、环境：十类 + 判定顺序

| 类 | 处理 | 代表 |
|:--|:--|:--|
| `display` | 一条公式 | `equation` `align` `gather` `multline` `eqnarray` `alignat` `equ` `equs` |
| `inner_display` | 展开进外层 | `split` `aligned` `gathered` `subarray` |
| `grid` | 表格型公式 | `array` `matrix` 一族 `cases` `ytableau` `psmallmatrix` |
| `list` | 每项一句 | `enumerate` `itemize` `description` `trivlist` |
| `statement` | 一条命题，带 kind | `theorem` `lemma` `definition` `remark` `proof` …（25 个 kind，见 `statement_kinds`） |
| `text_block` | 展开为正文 | `abstract` `center` `quote` 字号 env `NoHyper` |
| `float` | 整块丢 | `figure` `table` `tabular` |
| `bibliography` | 整块丢 | `thebibliography` `biblist` |
| `diagram` | 一条 diagram 记录（不解析） | `tikzpicture` `xymatrix` `CD` `picture` |
| `drop` | 整块丢 | `comment` `verbatim` `tikzmath` |

判定顺序（`_envs`）：

1. 精确名查 `name_to`（来自 `env_classes.json`）；
2. 查不到且不是全小写 → 用小写再查（`\begin{Lemma}`）；
3. 还是查不到 → 看论文的 `\newenvironment` 声明体，若里面是 `\begin{equation}` 之类就按那个分类（`equ`、`defi`）；
4. 还是查不到 → 看 `\newtheorem` 声明（含 `{remark*}` 星号名）→ `statement{kind}`；
5. 全落空 → 记 `unknown_envs`，原样保留。

---

## 四、公式里的两类结构性坑（已修，容易复发）

| 坑 | 现象 | 规则 |
|:--|:--|:--|
| 只含数字的花括号组 | `x^{2}`→`x^`、`\Phi_d^{-1}`→`\Phi_d^` | **带单位**的组（`{2.5ex}`）才是长度；纯数字是内容 |
| display 内的空行 | texdraw 图被切成两半，整块图变正文 | display/diagram 内部空行不当段落分隔（`_tighten_math_blocks`） |
| 未闭合的 `$`/`\(`/`\[` | 后面整块当正文，字体命令进句子 | 一直延伸到块尾，作为公式 |

---

## 五、队列（判不了的东西去哪）

| 队列 | 单位 | 接口 | 现状（1,123 篇抽样） |
|:--|:--|:--|--:|
| 无定义的名字 | 名字 | `pending_names.py --export/--answer-with-model/--merge` | 292 名待答 |
| 并置读法 | 形状签名 | `lexicon.py` + `data/judgements.json` | 82 万次未判，**暂无消费方** |
| `\text{}` 槽角色 | 短语 | `data/slot_roles.json` | 264 条 |
| 公式角色 | 公式 | `data/judgements_roles.json` | 145 条已答 |

---

## 六、流程顺序（改代码时按这个顺序找位置）

```
read_source        内联 \input/\include
macros.parse       读宏定义（含 \def/\let/声明别名）
丢弃定义            DEF_CMDS，保留宏表
展开                macros.expand
_META_ / TITLE_     连参数丢
_drop_bare          动作 2/3/4 全在这里
环境                _envs → 十类
清理                section 机械、行内 tikz、bibliography、thin space
```

`latex2nl` 侧再接：`find_math_spans`（含未闭合）→ `_clean_segment`（容器标记、间距）→
句子切分 → tokenize（**无损**，`_` 也是 token）→ 公式记录。

---

## 七、当前数字（1,123 篇抽样，起点 → 现在）

| 指标 | 起点 | 现在 |
|:--|--:|--:|
| 词表外命令 | 51,694 次 | **34,481** |
| 未知环境 | 12,066 次 | **623** |
| 句内残留 LaTeX | 44,847 次 | **32,607** |
| 待答名字 | 627 名 | 292 名 |

起点是 2026-11-16 晚，修完 `{2}`、下划线、容器标记、mathstyle、寄存器、环境分类、
包命令、四类散文命令之后。
