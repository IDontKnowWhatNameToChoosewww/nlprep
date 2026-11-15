# 分词检查表 — `arXiv-2610.02325v1`

由 `review_tokens.py` 从 `out/arXiv-2610.02325v1/sentences.jsonl` 生成，请勿手改；改分词器后重新生成。

## 概览

| 项 | 值 |
|:--|:--|
| 句子 | 653 |
| 词元 | 10011 |
| 类型（distinct） | 2583 |
| 平均每句词元 | 15.3 |
| 最长句 | s16，60 词元 |
| 往返检查（词元拼回 = 去空白原句） | 653/653 通过 |
| `sentences.tok.txt` 与 jsonl 逐行一致 | 是 |
| 句末标点 | . 634 句、: 3 句、MATH135 1 句、MATH247 1 句、MATH405 1 句、MATH416 1 句、MATH501 1 句、MATH577 1 句、MATH646 1 句、MATH664 1 句、MATH808 1 句、MATH988 1 句、MATH1055 1 句、MATH1096 1 句、MATH1152 1 句、MATH1161 1 句、MATH1214 1 句、MATH1228 1 句 |
| 公式角色复核 | 18 条中已判 18，改变 4 |

### 词元分类

| 类别 | 个数 | 说明 |
|:--|--:|:--|
| `word` | 6689 | 普通词 |
| `punct` | 1544 | 单独标点 |
| `number` | 39 | 数字 |
| `placeholder` | 1564 | 公式占位符 |
| `affix` | 24 | 占位符+后缀 |
| `possessive` | 11 | 所有格 `'s` |
| `hyphenated` | 129 | 连字符复合词 |
| `abbreviation` | 0 | 缩写 |
| `glued` | 11 | 未归类粘连 |

单独标点分布：`,` 718、`.` 634、`{` 40、`}` 40、`\` 26、`:` 24、`*` 20、`[` 13、`]` 13、`;` 6、`(` 4、`)` 4、`=` 1、`-` 1

## 复核清单

把结论写在最后一列；发现问题就在「结论」里写该词元或句号。

| # | 检查项 | 期望 | 实际 | 结论 |
|--:|:--|:--|:--|:--|
| 1 | 每句都有结尾标点 | 653 句 | . 634；: 3；MATH135 1；MATH247 1；MATH405 1；MATH416 1；MATH501 1；MATH577 1；MATH646 1；MATH664 1；MATH808 1；MATH988 1；MATH1055 1；MATH1096 1；MATH1152 1；MATH1161 1；MATH1214 1；MATH1228 1 |  |
| 2 | 占位符+后缀不被拆开 | 24 个整词 | 24 |  |
| 3 | 所有格分成 `词` + `'s` | 11 处 | 11 |  |
| 4 | 连字符复合词整体保留 | — | 129 |  |
| 5 | 没有标点粘在字母上 | 0 | 11 |  |
| 6 | 句中小数点只出现在公式里 | — | 0 句中句中出现 `.` |

> 第 1 项有例外：`s93`、`s142`、`s227`、`s232`、`s276`、`s313`、`s348`、`s357`、`s413`、`s485`、`s518`、`s534`、`s561`、`s568`、`s594`、`s598` 结尾不是句读符。

两句以 `:` 结尾的是引出下文的句子，属正常（`s102`、`s335`、`s393`）。

### 建议先看这几句

都是分词器做了判断的地方，看一遍就能确认规则对不对。

| 句子 | 看什么 |
|:--|:--|
| `s2` | `MATH2-noncollapsed` |
| `s13` | `MATH6-dimensional` |
| `s25` | `MATH16-spheres` |
| `s19` | `'s` |
| `s22` | `'s` |
| `s55` | `'s` |
| `s5` | `self-contained` |
| `s8` | `two-spheres` |
| `s17` | `four-dimensional` |
| `s232` | 行间公式后的标点被丢弃（以后文大小写为准） |
| `s329` | 分段公式所在句 |
| `s436` | 分段公式所在句 |
| `s463` | 分段公式所在句 |
| `s531` | 行间公式后的标点被丢弃（以后文大小写为准） |

## 需要注意的句子形态

- `Let MATH10 .` 这类：行间公式紧跟在 `Let` 后面，被并回同一句。原句本来就是这样断的，属预期。
- `Consequently , MATH166 .`：同上，公式自身就是那句话的宾语。
- `Norine 's`：所有格按 CCGbank 的习惯拆成两个词元。

### 带后缀的占位符

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `MATH2-noncollapsed` | s2 |  |
| `MATH6-dimensional` | s13 |  |
| `MATH16-spheres` | s25 |  |
| `MATH17-manifolds` | s25 |  |
| `MATH18-solutions` | s28 |  |
| `MATH20-noncollapsed` | s30 |  |
| `MATH23-solutions` | s34 |  |
| `MATH151-plane` | s100 |  |
| `MATH158-frame` | s102 |  |
| `MATH181-frame` | s111 |  |
| `MATH183-frame` | s111 |  |
| `MATH187-plane` | s114 |  |
| `MATH191-planes` | s115 |  |
| `MATH194-frame` | s116 |  |
| `MATH202-plane` | s119 |  |
| `MATH207-plane` | s120 |  |
| `MATH234-invariant` | s131 |  |
| `MATH481-vectors` | s269 |  |
| `MATH485-vectors` | s271 |  |
| `MATH491-vectors` | s273 |  |
| `MATH1138-vectors` | s554 |  |
| `MATH1141-vectors` | s555 |  |
| `MATH1227-frame` | s597 |  |
| `MATH1255-positive` | s613 |  |

### 所有格

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `'s` | s19 |  |
| `'s` | s19 |  |
| `'s` | s22 |  |
| `'s` | s55 |  |
| `'s` | s57 |  |
| `'s` | s90 |  |
| `'s` | s95 |  |
| `'s` | s157 |  |
| `'s` | s265 |  |
| `'s` | s323 |  |
| `'s` | s572 |  |

### 连字符复合词

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `non-compact` | s2 |  |
| `self-contained` | s5 |  |
| `two-spheres` | s8 |  |
| `four-dimensional` | s17 |  |
| `four-dimensional` | s18 |  |
| `chen-zhu-jdg` | s18 |  |
| `chen-tang-zhu` | s18 |  |
| `perelman-entropy` | s19 |  |
| `perelman-surgery` | s19 |  |
| `higher-dimensional` | s20 |  |
| `high-curvature` | s21 |  |
| `higher-dimensional` | s21 |  |
| `Hamilton-Ivey` | s21 |  |
| `higher-dimensional` | s22 |  |
| `non-compact` | s30 |  |
| `non-flat` | s32 |  |
| `li-ni-wang` | s33 |  |
| `cho-li` | s33 |  |
| `chen-shrinking` | s33 |  |
| `higher-dimensional` | s34 |  |
| `two-frame` | s39 |  |
| `pic-n` | s60 |  |
| `self-contained` | s61 |  |
| `brendle-schoen` | s76 |  |
| `bohm-wilking` | s76 |  |
| `self-adjoint` | s77 |  |
| `four-frame` | s80 |  |
| `four-frame` | s82 |  |
| `four-frame` | s83 |  |
| `four-frame` | s86 |  |
| `Kulkarni-Nomizu` | s87 |  |
| `bohm-wilking` | s88 |  |
| `brendle-duke` | s88 |  |
| `three-positivity` | s98 |  |
| `four-frames` | s101 |  |
| `four-frames` | s106 |  |
| `non-negative` | s109 |  |
| `one-parameter` | s126 |  |
| `non-negative` | s128 |  |
| `right-hand` | s168 |  |
| `right-hand` | s169 |  |
| `right-hand` | s170 |  |
| `right-hand` | s175 |  |
| `non-negative` | s179 |  |
| `Cauchy-Schwarz` | s191 |  |
| `four-frame` | s196 |  |
| `right-hand` | s197 |  |
| `four-frames` | s197 |  |
| `four-frame` | s197 |  |
| `Cauchy-Schwarz` | s199 |  |
| `two-Ricci` | s201 |  |
| `Cauchy-Schwarz` | s202 |  |
| `right-hand` | s202 |  |
| `four-frame` | s214 |  |
| `four-frame` | s215 |  |
| `four-frames` | s221 |  |
| `non-negative` | s227 |  |
| `right-hand` | s228 |  |
| `Cauchy-Schwarz` | s232 |  |
| `Cauchy-Schwarz` | s235 |  |
| `non-negative` | s240 |  |
| `non-negative` | s240 |  |
| `four-frames` | s245 |  |
| `off-diagonal` | s266 |  |
| `right-hand` | s288 |  |
| `important-properties` | s288 |  |
| `important-properties` | s289 |  |
| `important-properties` | s291 |  |
| `right-hand` | s295 |  |
| `non-negative` | s301 |  |
| `important-properties` | s304 |  |
| `non-negative` | s310 |  |
| `right-hand` | s314 |  |
| `non-negative` | s315 |  |
| `important-properties` | s317 |  |
| `right-hand` | s318 |  |
| `important-properties` | s319 |  |
| `right-hand` | s320 |  |
| `important-properties` | s320 |  |
| `one-parameter` | s324 |  |
| `four-frame` | s331 |  |
| `four-frame` | s332 |  |
| `trace-free` | s338 |  |
| `two-positive` | s341 |  |
| `right-hand` | s349 |  |
| `two-positivity` | s362 |  |
| `non-constant` | s369 |  |
| `four-frame` | s397 |  |
| `four-frame` | s400 |  |
| `four-frame` | s411 |  |
| `four-planes` | s419 |  |
| `four-plane` | s419 |  |
| `non-negative` | s429 |  |
| `properties-II` | s433 |  |
| `right-hand` | s437 |  |
| `top-order` | s460 |  |
| `properties-II` | s462 |  |
| `two-positive` | s515 |  |
| `two-positive` | s517 |  |
| `four-frame` | s526 |  |
| `four-frame` | s527 |  |
| `four-frame` | s531 |  |
| `non-negative` | s538 |  |
| `two-positive` | s540 |  |
| `properties-II` | s540 |  |
| `two-positive` | s541 |  |
| `right-hand` | s542 |  |
| `non-negative` | s543 |  |
| `properties-II` | s549 |  |
| `right-hand` | s549 |  |
| `non-negative` | s549 |  |
| `Cauchy-Schwarz` | s550 |  |
| `two-positive` | s552 |  |
| `right-hand` | s562 |  |
| `left-hand` | s565 |  |
| `right-hand` | s571 |  |
| `four-frame` | s575 |  |
| `four-frames` | s589 |  |
| `non-negative` | s590 |  |
| `Cauchy-Schwarz` | s598 |  |
| `non-negative` | s600 |  |
| `non-negative` | s605 |  |
| `non-negative` | s610 |  |
| `four-frame` | s618 |  |
| `non-negative` | s621 |  |
| `right-hand` | s631 |  |
| `non-negativity` | s631 |  |
| `non-negative` | s632 |  |
| `properties-II` | s634 |  |

### 未归类粘连（应为空）

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `A.` | s75 |  |
| `G.` | s75 |  |
| `A.` | s98 |  |
| `A.` | s184 |  |
| `A.` | s514 |  |
| `A.` | s514 |  |
| `A.` | s517 |  |
| `A.` | s518 |  |
| `A.` | s530 |  |
| `A.` | s590 |  |
| `A.` | s618 |  |

## 公式角色复核

来自 `out/roles.json`（`roles.py`）：18 条公式、12 句，已判 18 条，改变 4 条，待判 0 条。判定依据见最后一列，都写在 `judgements_roles.json` 里。

| 公式 | 句子 | 先验 | 判定 | 引言词 | 内容 | 依据 |  |
|:--|:--|:--|:--|:--|:--|:--|:--|
| `MATH92` | s77 | None | constraint | and let | `S^2_B(\mathfrak{s} \mathfrak{o}(n)) \subset S^2( \mathfr` |  | **changed** |
| `MATH122` | s87 | None | proposition | componentwise as | `( A \owedge B)_{ijk\ell} = A_{ik} B_{j \ell} - A_{i \ell` |  | **changed** |
| `MATH248` | s143 | None | constraint | suppose that | `\xi \geq 0` |  | **changed** |
| `MATH327` | s180 | None | constraint | suppose that | `\lambda_1 + \lambda_2 = - \frac{4}{5n} b\, \operatorname` |  | **changed** |
| `MATH377` | s211 | None | proposition | the term | `V = - \tfrac{1}{2} b^2 \, \overset{\circ}{\operatorname{` |  | **changed** |
| `MATH408` | s230 | None | proposition | recall that | `(S^2)_{ijk \ell} = \sum_{p,q=1}^n S_{ijpq} S_{k \ell pq}` |  | **changed** |
| `MATH447` | s249 | None | proposition | we have | `\operatorname{Ric}(S)_{22} - \operatorname{Ric}(S)_{11} ` |  | **changed** |
| `MATH569` | s310 | None | constraint | let | `N \in S^2 ( \mathfrak{s} \mathfrak{o}(n))` |  | **changed** |
| `MATH758` | s395 | None | constraint | let | `n \geq 5` |  | **changed** |
| `MATH759` | s395 | None | constraint | and let | `S \in S^2_B(\mathfrak{s} \mathfrak{o}(n)) \setminus \{ 0` |  | **changed** |
| `MATH760` | s395 | None | constraint | such that | `T := \ell^{-1}_{a_1, b_1} \ell_{a,b}(S) \in \mathcal{E}_` |  | **changed** |
| `MATH808` | s413 | None | proposition | the expression | `D : = S_{1414} + S_{2424} - \sqrt{2b} \, \bigl[ \operato` |  | **changed** |
| `MATH1132` | s551 | None | proposition | so that | `\sum_{i=3}^n \operatorname{Ric}(S)_{ii} =\sigma (1-x)` |  | **changed** |
| `MATH249` | s143 | None | ? | that and | `\tau \geq - \frac{2}{n} \Bigl( 1 + \frac{2}{5} b \Bigr)` |  |  |
| `MATH250` | s143 | None | ? | and and | `s \geq \frac{2(n-2)(n-3) b \xi^2 - (n-1)(n-4) \tau - \fr` |  |  |
| `MATH376` | s211 | None | ? | and use | `a = b + \frac{n-1}{2} b^2` |  |  |
| `MATH409` | s230 | None | ? | that and | `(S^2)_{ijij} = \sum_{\alpha, \beta=1}^n (S_{ij\alpha \be` |  |  |
| `MATH653` | s352 | None | ? | function by | `\zeta(b) &:= \frac{1 + 2(n-1) a}{1 + 2(n-1) a_1} \, \fra` |  |  |

## 逐句清单

每句给出原句和分词结果。⚠ 后面的标记来自这句所含公式的 `flags`，说明那句话在哪一步做了自动判断。

### 1. (front matter)

6 句，95 词元。

**s1** · `abstract#1` · assertion · 15 词元  

> We extend the classification of manifolds with positive isotropic curvature to all dimensions MATH1.

```
We extend the classification of manifolds with positive isotropic curvature to all dimensions MATH1 .
```

**s2** · `abstract#1` · assertion · 23 词元 ⚠ hyphen_affix  

> This result also completes the classification of uniformly positive isotropic curvature on complete non-compact MATH2-noncollapsed ancient solutions and gradient shrinking Ricci solitons.

```
This result also completes the classification of uniformly positive isotropic curvature on complete non-compact MATH2-noncollapsed ancient solutions and gradient shrinking Ricci solitons .
```

**s3** · `abstract#1` · assertion · 25 词元  

> The proof involves a construction of pinching cones in all dimensions, refining and extending to all dimensions the results of the first author.

```
The proof involves a construction of pinching cones in all dimensions , refining and extending to all dimensions the results of the first author .
```

**s4** · `abstract#1` · assertion · 13 词元  

> We have used Mathematica to find viable parameters for the cone families.

```
We have used Mathematica to find viable parameters for the cone families .
```

**s5** · `abstract#1` · assertion · 11 词元  

> The final presentation is self-contained and can be verified manually.

```
The final presentation is self-contained and can be verified manually .
```

**s6** · `abstract#1` · assertion · 8 词元  

> No stage of this work involved LLMs.

```
No stage of this work involved LLMs .
```

### 2. Introduction

29 句，801 词元。

**s7** · `prose#3` · assertion · 17 词元  

> We complete in all dimensions the classification of manifolds with positive isotropic curvature established in REF1.

```
We complete in all dimensions the classification of manifolds with positive isotropic curvature established in REF1 .
```

**s8** · `prose#3` · assertion · 34 词元  

> Positive isotropic curvature is a natural curvature condition for the Riemann curvature tensor in dimensions four and above, introduced by Micallef and Moore in their study of minimal two-spheres in Riemannian manifolds.

```
Positive isotropic curvature is a natural curvature condition for the Riemann curvature tensor in dimensions four and above , introduced by Micallef and Moore in their study of minimal two-spheres in Riemannian manifolds .
```

**s9** · `prose#3` · assertion · 24 词元  

> Their work showed, in particular, that a compact simply connected manifold with positive isotropic curvature is homeomorphic to a sphere REF2.

```
Their work showed , in particular , that a compact simply connected manifold with positive isotropic curvature is homeomorphic to a sphere REF2 .
```

**s10** · `prose#3` · assertion · 17 词元  

> Variants of the PIC condition were instrumental in the proof of the Differentiable Sphere Theorem REF3.

```
Variants of the PIC condition were instrumental in the proof of the Differentiable Sphere Theorem REF3 .
```

**s11** · `prose#4` · assertion · 14 词元  

> Our main result is the following classification, valid in every dimension MATH3.

```
Our main result is the following classification , valid in every dimension MATH3 .
```

**s12** · `thm:brendle-pinching` · definition · 12 词元  

> Let MATH4 be a compact Riemannian manifold with positive isotropic curvature.

```
Let MATH4 be a compact Riemannian manifold with positive isotropic curvature .
```

**s13** · `thm:brendle-pinching` · assertion · 29 词元 ⚠ hyphen_affix  

> If MATH5 contains no nontrivial incompressible MATH6-dimensional space forms, then MATH7 is diffeomorphic to a finite connected sum of quotients of MATH8 and MATH9 by standard isometries.

```
If MATH5 contains no nontrivial incompressible MATH6-dimensional space forms , then MATH7 is diffeomorphic to a finite connected sum of quotients of MATH8 and MATH9 by standard isometries .
```

**s14** · `prose#6` · assertion · 20 词元  

> The topology of manifolds with positive isotropic curvature has also been studied from the viewpoint of their fundamental groups.

```
The topology of manifolds with positive isotropic curvature has also been studied from the viewpoint of their fundamental groups .
```

**s15** · `prose#6` · assertion · 24 词元  

> Fraser proved that the fundamental group of a compact PIC manifold of dimension at least five contains no subgroup isomorphic to MATH10 REF4.

```
Fraser proved that the fundamental group of a compact PIC manifold of dimension at least five contains no subgroup isomorphic to MATH10 REF4 .
```

**s16** · `prose#6` · assertion · 60 词元  

> These results form part of a broader picture suggested by conjectures of Gromov and Schoen: the fundamental group of a closed PIC manifold should be virtually free, and, more strongly, a finite cover should be diffeomorphic to a sphere or to a connected sum of copies of MATH11 and MATH12 \cites{gromov}.

```
These results form part of a broader picture suggested by conjectures of Gromov and Schoen : the fundamental group of a closed PIC manifold should be virtually free , and , more strongly , a finite cover should be diffeomorphic to a sphere or to a connected sum of copies of MATH11 and MATH12 \ cites { gromov } .
```

**s17** · `prose#7` · assertion · 46 词元  

> The Ricci flow approach to this problem originates in the work of Hamilton, who developed a surgery program for four-dimensional manifolds with positive isotropic curvature, exploiting the special structure of the curvature operator to obtain a pinching estimate toward positive curvature operator REF5.

```
The Ricci flow approach to this problem originates in the work of Hamilton , who developed a surgery program for four-dimensional manifolds with positive isotropic curvature , exploiting the special structure of the curvature operator to obtain a pinching estimate toward positive curvature operator REF5 .
```

**s18** · `prose#7` · assertion · 25 词元  

> The four-dimensional problem was subsequently completed to a full classification by Chen, Tang, and Zhu \cites{chen-zhu-jdg, chen-tang-zhu}.

```
The four-dimensional problem was subsequently completed to a full classification by Chen , Tang , and Zhu \ cites { chen-zhu-jdg , chen-tang-zhu } .
```

**s19** · `prose#7` · assertion · 36 词元  

> In dimension three, Hamilton's program was transformed by Perelman's noncollapsing theorem, canonical neighborhood theory, and Ricci flow with surgery \cites{hamilton,ivey,perelman-entropy,perelman-surgery}.

```
In dimension three , Hamilton 's program was transformed by Perelman 's noncollapsing theorem , canonical neighborhood theory , and Ricci flow with surgery \ cites { hamilton , ivey , perelman-entropy , perelman-surgery } .
```

**s20** · `prose#8` · assertion · 25 词元  

> A central problem in Ricci flow for higher-dimensional manifolds with positive isotropic curvature is to establish suitable pinching properties of the Riemann curvature tensor.

```
A central problem in Ricci flow for higher-dimensional manifolds with positive isotropic curvature is to establish suitable pinching properties of the Riemann curvature tensor .
```

**s21** · `prose#8` · assertion · 31 词元  

> The first author established a pinching estimate which forces high-curvature regions toward the PIC2 cone, and may be viewed as a higher-dimensional counterpart of the Hamilton-Ivey phenomenon REF6.

```
The first author established a pinching estimate which forces high-curvature regions toward the PIC 2 cone , and may be viewed as a higher-dimensional counterpart of the Hamilton-Ivey phenomenon REF6 .
```

**s22** · `prose#8` · assertion · 30 词元  

> Once this estimate is available, the analysis of ancient solutions, the Canonical Neighborhood Theorem, and the surgery construction follow the higher-dimensional version of Perelman's program.

```
Once this estimate is available , the analysis of ancient solutions , the Canonical Neighborhood Theorem , and the surgery construction follow the higher-dimensional version of Perelman 's program .
```

**s23** · `prose#8` · assertion · 25 词元  

> The main restriction in the original argument of REF7 was dimensional, due to the construction of suitable cones of operators in dimension MATH13.

```
The main restriction in the original argument of REF7 was dimensional , due to the construction of suitable cones of operators in dimension MATH13 .
```

**s24** · `prose#8` · assertion · 13 词元  

> Later, Chen REF8 showed that this construction extends to dimensions MATH14.

```
Later , Chen REF8 showed that this construction extends to dimensions MATH14 .
```

**s25** · `prose#8` · assertion · 38 词元 ⚠ hyphen_affix  

> Very recently, Chow and Wang established the sharp lower bound MATH15 for the index of harmonic MATH16-spheres in MATH17-manifolds with PIC, thereby obtaining an alternative proof of Theorem REF9 in dimensions five and six REF11.

```
Very recently , Chow and Wang established the sharp lower bound MATH15 for the index of harmonic MATH16-spheres in MATH17-manifolds with PIC , thereby obtaining an alternative proof of Theorem REF9 in dimensions five and six REF11 .
```

**s26** · `prose#8` · assertion · 22 词元  

> Theorem REF10 completes the classification in every dimension, using the techniques of pinching cones for positive isotropic curvature of REF12.

```
Theorem REF10 completes the classification in every dimension , using the techniques of pinching cones for positive isotropic curvature of REF12 .
```

**s27** · `prose#9` · assertion · 15 词元  

> The pinching estimate used in Theorem REF13 has consequences beyond the compact topological classification.

```
The pinching estimate used in Theorem REF13 has consequences beyond the compact topological classification .
```

**s28** · `prose#9` · assertion · 36 词元 ⚠ hyphen_affix  

> The work of the first author and Naff classifies noncompact ancient MATH18-solutions which are uniformly PIC and weakly PIC2: they are shrinking round cylinders, quotients thereof, or the Bryant soliton REF14.

```
The work of the first author and Naff classifies noncompact ancient MATH18-solutions which are uniformly PIC and weakly PIC 2 : they are shrinking round cylinders , quotients thereof , or the Bryant soliton REF14 .
```

**s29** · `prose#9` · assertion · 18 词元  

> Combining that theorem with the pinching estimate obtained here yields the following consequences in every dimension MATH19.

```
Combining that theorem with the pinching estimate obtained here yields the following consequences in every dimension MATH19 .
```

**s30** · `cor:brendle-naff/item1` · assertion · 23 词元 ⚠ hyphen_affix  

> Every complete non-compact MATH20-noncollapsed ancient solution of Ricci flow with uniformly positive isotropic curvature is weakly PIC2 and has bounded curvature.

```
Every complete non-compact MATH20-noncollapsed ancient solution of Ricci flow with uniformly positive isotropic curvature is weakly PIC 2 and has bounded curvature .
```

**s31** · `cor:brendle-naff/item1` · assertion · 22 词元  

> Consequently, it is a shrinking round cylinder, a quotient of a shrinking round cylinder, or the Bryant soliton.

```
Consequently , it is a shrinking round cylinder , a quotient of a shrinking round cylinder , or the Bryant soliton .
```

**s32** · `cor:brendle-naff/item2` · assertion · 26 词元  

> Every non-flat complete gradient shrinking Ricci soliton with uniformly positive isotropic curvature is a quotient of the round sphere MATH21 or the round cylinder MATH22.

```
Every non-flat complete gradient shrinking Ricci soliton with uniformly positive isotropic curvature is a quotient of the round sphere MATH21 or the round cylinder MATH22 .
```

**s33** · `prose#11` · assertion · 30 词元  

> The second statement extends the works of \cites{li-ni-wang, naff} to all dimensions; see \cites{cho-li,chen-shrinking} for related work.

```
The second statement extends the works of \ cites { li-ni-wang , naff } to all dimensions ; see \ cites { cho-li , chen-shrinking } for related work .
```

**s34** · `prose#11` · assertion · 54 词元 ⚠ hyphen_affix  

> The compact ancient theory around this problem has also been developed substantially by work of the first author with Daskalopoulos, Naff, and Šešum, who classified compact ancient MATH23-solutions on MATH24, showing that they are either shrinking round spheres or the higher-dimensional Type II ancient solution constructed by Perelman REF15.

```
The compact ancient theory around this problem has also been developed substantially by work of the first author with Daskalopoulos , Naff , and Šešum , who classified compact ancient MATH23-solutions on MATH24 , showing that they are either shrinking round spheres or the higher-dimensional Type II ancient solution constructed by Perelman REF15 .
```

**s35** · `prose#12` · assertion · 35 词元  

> We note that Huang has proposed an extension of Ricci flow with surgery for compact PIC orbifolds with isolated singularities, intended to remove the hypothesis of Theorem REF16 regarding incompressible space forms REF17.

```
We note that Huang has proposed an extension of Ricci flow with surgery for compact PIC orbifolds with isolated singularities , intended to remove the hypothesis of Theorem REF16 regarding incompressible space forms REF17 .
```

### 3. Introduction > Strategy of the proof

25 句，597 词元。

**s36** · `prose#13` · assertion · 10 词元  

> We follow the construction of pinching cones in REF18.

```
We follow the construction of pinching cones in REF18 .
```

**s37** · `prose#13` · assertion · 9 词元  

> Our main technical contribution is the following result.

```
Our main technical contribution is the following result .
```

**s38** · `thm:technical-construction/item1` · assertion · 17 词元 ⚠ constraint_from_trigger、relation_chain  

> For every MATH25, there exists a MATH26 such that, for every MATH27, MATH28.

```
For every MATH25 , there exists a MATH26 such that , for every MATH27 , MATH28 .
```

**s39** · `thm:technical-construction/item1` · assertion · 11 词元  

> The second condition is understood for every orthonormal two-frame MATH29.

```
The second condition is understood for every orthonormal two-frame MATH29 .
```

**s40** · `thm:technical-construction/item2` · assertion · 20 词元 ⚠ relation_chain  

> For any sequence MATH30, there exists a sequence of positive real numbers MATH31 such that MATH32 and MATH33.

```
For any sequence MATH30 , there exists a sequence of positive real numbers MATH31 such that MATH32 and MATH33 .
```

**s41** · `prose#15` · assertion · 25 词元  

> Following the approach of REF19, we will build the family of cones MATH34 pinching toward MATH35 by connecting two families MATH36 and MATH37.

```
Following the approach of REF19 , we will build the family of cones MATH34 pinching toward MATH35 by connecting two families MATH36 and MATH37 .
```

**s42** · `prose#15` · assertion · 25 词元 ⚠ relation_chain  

> The family MATH38 is an inward deformation of the cone MATH39, while the family MATH40 is an outward deformation of the cone MATH41.

```
The family MATH38 is an inward deformation of the cone MATH39 , while the family MATH40 is an outward deformation of the cone MATH41 .
```

**s43** · `prose#15` · assertion · 22 词元  

> The arguments follow the architecture of REF20, but several estimates must be sharpened substantially in the construction of both families.

```
The arguments follow the architecture of REF20 , but several estimates must be sharpened substantially in the construction of both families .
```

**s44** · `prose#16` · assertion · 21 词元  

> The first cone family has the greatest potential for refining the estimates, which we carry out in Section REF21.

```
The first cone family has the greatest potential for refining the estimates , which we carry out in Section REF21 .
```

**s45** · `prose#16` · assertion · 37 词元  

> An important observation is that, while various bounds obtained in REF22*{\S 3} are separately sharp, their equality cases force the spectrum of MATH42 to be concentrated in different regions.

```
An important observation is that , while various bounds obtained in REF22 * { \ S 3 } are separately sharp , their equality cases force the spectrum of MATH42 to be concentrated in different regions .
```

**s46** · `prose#16` · assertion · 41 词元 ⚠ list_syntax  

> Thus, we obtain sharper estimates by retaining additional variables and optimizing them jointly only at the last step; this produces quadratic expressions over the domain of PIC curvature components, notably the function MATH43 studied in Lemma REF23.

```
Thus , we obtain sharper estimates by retaining additional variables and optimizing them jointly only at the last step ; this produces quadratic expressions over the domain of PIC curvature components , notably the function MATH43 studied in Lemma REF23 .
```

**s47** · `prose#17` · assertion · 25 词元  

> While the above strategy extends the viable dimension to MATH44, obtaining the final dimensions MATH45 requires a new technique for the second family.

```
While the above strategy extends the viable dimension to MATH44 , obtaining the final dimensions MATH45 requires a new technique for the second family .
```

**s48** · `prose#17` · assertion · 28 词元  

> Compared to REF25*{\S 4}, in Definition REF24 we introduce the auxiliary term MATH46 to the second family, offering additional flexibility.

```
Compared to REF25 * { \ S 4 } , in Definition REF24 we introduce the auxiliary term MATH46 to the second family , offering additional flexibility .
```

**s49** · `prose#17` · assertion · 37 词元  

> Because this family is simpler, defined only through the operator REF26 that controls the pinching toward PIC1, the only available improvement comes from estimating the derivative MATH47 optimally on boundary faces with MATH48.

```
Because this family is simpler , defined only through the operator REF26 that controls the pinching toward PIC 1 , the only available improvement comes from estimating the derivative MATH47 optimally on boundary faces with MATH48 .
```

**s50** · `prose#17` · assertion · 28 词元  

> As MATH49, this term becomes unfavorable, and the conditions derived in REF28*{\S 4} cannot be simultaneously satisfied in low dimensions.

```
As MATH49 , this term becomes unfavorable , and the conditions derived in REF28 * { \ S 4 } cannot be simultaneously satisfied in low dimensions .
```

**s51** · `prose#17` · assertion · 23 词元  

> Instead, in Proposition REF27, we prove that the faces MATH50 are not reached when MATH51 is quantitatively close to MATH52.

```
Instead , in Proposition REF27 , we prove that the faces MATH50 are not reached when MATH51 is quantitatively close to MATH52 .
```

**s52** · `prose#17` · assertion · 29 词元  

> Moreover, we select the parameters of the second family to allocate the PIC inequalities more efficiently between the MATH53 and MATH54 constraints for joining the two cones.

```
Moreover , we select the parameters of the second family to allocate the PIC inequalities more efficiently between the MATH53 and MATH54 constraints for joining the two cones .
```

**s53** · `prose#17` · assertion · 22 词元  

> This choice is explained in Section REF29, and the refinement for joining the two families is established in Section REF30.

```
This choice is explained in Section REF29 , and the refinement for joining the two families is established in Section REF30 .
```

**s54** · `prose#18` · assertion · 7 词元  

> This manuscript is organized as follows.

```
This manuscript is organized as follows .
```

**s55** · `prose#18` · assertion · 15 词元  

> In Section REF31, we recall the key expressions involved in Hamilton's ODE.

```
In Section REF31 , we recall the key expressions involved in Hamilton 's ODE .
```

**s56** · `prose#18` · assertion · 14 词元  

> We then introduce the first and second families in Sections REF32 and REF33.

```
We then introduce the first and second families in Sections REF32 and REF33 .
```

**s57** · `prose#18` · assertion · 32 词元  

> In Lemmas REF34 and REF35, we collect some elementary inequalities satisfied by the parameters of these families, which are crucial for establishing their transversal invariance under Hamilton's ODE.

```
In Lemmas REF34 and REF35 , we collect some elementary inequalities satisfied by the parameters of these families , which are crucial for establishing their transversal invariance under Hamilton 's ODE .
```

**s58** · `prose#18` · assertion · 24 词元  

> Finally, in Section REF36, we join the cones MATH55, enabling the construction of the pinching family MATH56 of Theorem REF37.

```
Finally , in Section REF36 , we join the cones MATH55 , enabling the construction of the pinching family MATH56 of Theorem REF37 .
```

**s59** · `prose#18` · assertion · 25 词元  

> In low dimensions, connecting the cones is a delicate step that requires combining multiple inequalities derived from PIC, weighted with appropriate coefficients.

```
In low dimensions , connecting the cones is a delicate step that requires combining multiple inequalities derived from PIC , weighted with appropriate coefficients .
```

**s60** · `prose#18` · assertion · 50 词元  

> In dimension five, which is the most challenging, the final improvement is obtained by invoking the quadratic pinching condition derived from the first family; this step is carried out as \hyperref[step:pic-n=5]{Case I} of Proposition REF38.

```
In dimension five , which is the most challenging , the final improvement is obtained by invoking the quadratic pinching condition derived from the first family ; this step is carried out as \ hyperref [ step : pic-n = 5 ] { Case I } of Proposition REF38 .
```

### 4. Introduction > Computational tools

12 句，293 词元。

**s61** · `prose#20` · assertion · 11 词元  

> The manuscript is entirely self-contained and does not require Mathematica.

```
The manuscript is entirely self-contained and does not require Mathematica .
```

**s62** · `prose#20` · assertion · 24 词元  

> The construction of the families MATH57 and MATH58 involved significant algebraic manipulations and numerical optimization, which were performed and verified using Mathematica.

```
The construction of the families MATH57 and MATH58 involved significant algebraic manipulations and numerical optimization , which were performed and verified using Mathematica .
```

**s63** · `prose#21` · assertion · 32 词元 ⚠ list_syntax  

> We first designed families MATH59 and MATH60 depending on parameters MATH61, for the first family, and MATH62, for the second one, as in the construction of REF39.

```
We first designed families MATH59 and MATH60 depending on parameters MATH61 , for the first family , and MATH62 , for the second one , as in the construction of REF39 .
```

**s64** · `prose#21` · assertion · 41 词元  

> The requirements of transversal invariance under the modified ODE MATH63 and of the endpoint condition MATH64 can be reduced, through the computations performed in Sections REF40 and REF41, to a finite list of conditions on these auxiliary functions.

```
The requirements of transversal invariance under the modified ODE MATH63 and of the endpoint condition MATH64 can be reduced , through the computations performed in Sections REF40 and REF41 , to a finite list of conditions on these auxiliary functions .
```

**s65** · `prose#21` · assertion · 28 词元  

> After abstractly deriving the various constraints for these parameters, we imposed the ansatz MATH65 and MATH66 and MATH67 and MATH68 and MATH69 and MATH70 and MATH71.

```
After abstractly deriving the various constraints for these parameters , we imposed the ansatz MATH65 and MATH66 and MATH67 and MATH68 and MATH69 and MATH70 and MATH71 .
```

**s66** · `prose#21` · assertion · 35 词元 ⚠ list_syntax  

> As MATH72, the computation of REF42*{\S 3 and \S 4} indicates that the parameters MATH73 can be chosen independently of the dimension, while MATH74, MATH75.

```
As MATH72 , the computation of REF42 * { \ S 3 and \ S 4 } indicates that the parameters MATH73 can be chosen independently of the dimension , while MATH74 , MATH75 .
```

**s67** · `prose#21` · assertion · 25 词元  

> Moreover, there should exist constants MATH76, independent of the dimension, for which the endpoints MATH77 satisfy MATH78 and MATH79 and MATH80.

```
Moreover , there should exist constants MATH76 , independent of the dimension , for which the endpoints MATH77 satisfy MATH78 and MATH79 and MATH80 .
```

**s68** · `prose#21` · assertion · 24 词元 ⚠ constraint_from_trigger  

> A numerical search using Mathematica produces uniform first family parameters satisfying the conditions of Section REF43 for every MATH81, upon taking MATH82.

```
A numerical search using Mathematica produces uniform first family parameters satisfying the conditions of Section REF43 for every MATH81 , upon taking MATH82 .
```

**s69** · `prose#21` · assertion · 14 词元 ⚠ constraint_from_trigger  

> In Section REF44, we obtain viable second family parameters for every MATH83.

```
In Section REF44 , we obtain viable second family parameters for every MATH83 .
```

**s70** · `prose#21` · assertion · 28 词元  

> The search for compatible parameters between the two families is greatly simplified upon further imposing the endpoint requirement MATH84, which enables us to apply Proposition REF45.

```
The search for compatible parameters between the two families is greatly simplified upon further imposing the endpoint requirement MATH84 , which enables us to apply Proposition REF45 .
```

**s71** · `prose#21` · assertion · 16 词元  

> Thus, we arrive at the admissible choices MATH85 and MATH86 and MATH87 and MATH88.

```
Thus , we arrive at the admissible choices MATH85 and MATH86 and MATH87 and MATH88 .
```

**s72** · `prose#21` · assertion · 15 词元  

> The most challenging dimensions MATH89 require a more precise modification, described in REF46.

```
The most challenging dimensions MATH89 require a more precise modification , described in REF46 .
```

### 5. Introduction > Acknowledgments

3 句，52 词元。

**s73** · `prose#22` · assertion · 8 词元  

> We thank Yipeng Wang for helpful conversations.

```
We thank Yipeng Wang for helpful conversations .
```

**s74** · `prose#22` · assertion · 20 词元  

> The first author was supported by the National Science Foundation under grant DMS2403981 and by the Simons Foundation.

```
The first author was supported by the National Science Foundation under grant DMS 2403981 and by the Simons Foundation .
```

**s75** · `prose#22` · assertion · 24 词元  

> The second author was supported by a Simons Dissertation Fellowship, an A.G. Leventis Foundation Scholarship, and an Onassis Foundation Scholarship.

```
The second author was supported by a Simons Dissertation Fellowship , an A. G. Leventis Foundation Scholarship , and an Onassis Foundation Scholarship .
```

### 6. Preliminaries

50 句，821 词元。

**s76** · `prose#24` · assertion · 20 词元  

> First, we recall some preliminary properties of algebraic curvature operators after \cites{brendle-schoen, bohm-wilking}.

```
First , we recall some preliminary properties of algebraic curvature operators after \ cites { brendle-schoen , bohm-wilking } .
```

**s77** · `prose#24` · definition · 26 词元  

> We let MATH90 denote the space of self-adjoint endomorphisms of MATH91, and let MATH92 denote the subspace of tensors satisfying the first Bianchi identity.

```
We let MATH90 denote the space of self-adjoint endomorphisms of MATH91 , and let MATH92 denote the subspace of tensors satisfying the first Bianchi identity .
```

**s78** · `prose#24` · assertion · 11 词元  

> We refer to elements of MATH93 as algebraic curvature operators.

```
We refer to elements of MATH93 as algebraic curvature operators .
```

**s79** · `prose#25` · assertion · 27 词元  

> For an endomorphism MATH94, which need not satisfy the first Bianchi identity, we define the bilinear form MATH95 and the quantity MATH96 by contraction.

```
For an endomorphism MATH94 , which need not satisfy the first Bianchi identity , we define the bilinear form MATH95 and the quantity MATH96 by contraction .
```

**s80** · `prose#25` · assertion · 23 词元  

> We say that a MATH97 is weakly PIC (WPIC), denoted MATH98, if MATH99 for every orthonormal four-frame MATH100.

```
We say that a MATH97 is weakly PIC ( WPIC ) , denoted MATH98 , if MATH99 for every orthonormal four-frame MATH100 .
```

**s81** · `prose#25` · assertion · 23 词元  

> If MATH101, then the first Bianchi identity gives MATH102, so this condition is equivalent to the usual WPIC inequality MATH103.

```
If MATH101 , then the first Bianchi identity gives MATH102 , so this condition is equivalent to the usual WPIC inequality MATH103 .
```

**s82** · `prose#25` · assertion · 30 词元  

> Similarly, we say that MATH104 is weakly PIC1 (WPIC1), denoted MATH105, if MATH106 holds for every orthonormal four-frame MATH107 and every MATH108.

```
Similarly , we say that MATH104 is weakly PIC 1 ( WPIC 1 ) , denoted MATH105 , if MATH106 holds for every orthonormal four-frame MATH107 and every MATH108 .
```

**s83** · `prose#25` · assertion · 23 词元  

> When MATH109, the first Bianchi identity makes the WPIC1 condition equivalent to MATH110 for every orthonormal four-frame and every MATH111.

```
When MATH109 , the first Bianchi identity makes the WPIC 1 condition equivalent to MATH110 for every orthonormal four-frame and every MATH111 .
```

**s84** · `prose#25` · assertion · 17 词元  

> The cones consisting of operators MATH112 satisfying these conditions are respectively denoted by MATH113 and MATH114.

```
The cones consisting of operators MATH112 satisfying these conditions are respectively denoted by MATH113 and MATH114 .
```

**s85** · `prose#25` · assertion · 26 词元  

> If an operator MATH115 satisfies the condition REF47 (respectively, REF48) strictly, it is called PIC (respectively, PIC1).

```
If an operator MATH115 satisfies the condition REF47 ( respectively , REF48 ) strictly , it is called PIC ( respectively , PIC 1 ) .
```

**s86** · `prose#25` · assertion · 30 词元  

> In what follows, whenever the choice of a four-frame is clear, we suppress the dependence of MATH116 and MATH117 on MATH118 and write simply MATH119 and MATH120.

```
In what follows , whenever the choice of a four-frame is clear , we suppress the dependence of MATH116 and MATH117 on MATH118 and write simply MATH119 and MATH120 .
```

**s87** · `prose#26` · definition · 16 词元  

> We denote by MATH121 the Kulkarni-Nomizu product of curvature operators, defined componentwise as MATH122.

```
We denote by MATH121 the Kulkarni-Nomizu product of curvature operators , defined componentwise as MATH122 .
```

**s88** · `prose#26` · assertion · 13 词元 ⚠ relation_chain  

> Following \cites{bohm-wilking, brendle-duke}, we have MATH123.

```
Following \ cites { bohm-wilking , brendle-duke } , we have MATH123 .
```

**s89** · `prose#26` · assertion · 11 词元  

> Given an algebraic curvature operator MATH124, we define MATH125.

```
Given an algebraic curvature operator MATH124 , we define MATH125 .
```

**s90** · `prose#26` · definition · 18 词元  

> We define the operator MATH126 on MATH127, where MATH128 is Hamilton's bilinear operator on MATH129.

```
We define the operator MATH126 on MATH127 , where MATH128 is Hamilton 's bilinear operator on MATH129 .
```

**s91** · `prose#26` · assertion · 8 词元  

> Notably, MATH130 is invariant under MATH131.

```
Notably , MATH130 is invariant under MATH131 .
```

**s92** · `prose#26` · assertion · 13 词元  

> We also denote MATH132, so the computation of REF49 gives MATH133.

```
We also denote MATH132 , so the computation of REF49 gives MATH133 .
```

**s93** · `prose#26` · assertion · 19 词元  

> In what follows, we will denote by MATH134 the last coefficient appearing in this evolution, namely MATH135

```
In what follows , we will denote by MATH134 the last coefficient appearing in this evolution , namely MATH135
```

**s94** · `prose#26` · assertion · 18 词元 ⚠ relation_chain  

> Taking traces in this expression, we obtain the Ricci tensor and the scalar curvature as MATH136.

```
Taking traces in this expression , we obtain the Ricci tensor and the scalar curvature as MATH136 .
```

**s95** · `prose#26` · assertion · 30 词元 ⚠ binder_operator、relation_chain  

> Moreover, if the algebraic curvature operator MATH137 evolves by Hamilton's ODE MATH138, then the operators MATH139 and MATH140 evolve by MATH141, where we denoted MATH142.

```
Moreover , if the algebraic curvature operator MATH137 evolves by Hamilton 's ODE MATH138 , then the operators MATH139 and MATH140 evolve by MATH141 , where we denoted MATH142 .
```

**s96** · `prose#26` · assertion · 13 词元  

> Along a path MATH143, we define the functions MATH144 and MATH145.

```
Along a path MATH143 , we define the functions MATH144 and MATH145 .
```

**s97** · `prose#26` · assertion · 16 词元  

> By REF50, an algebraic curvature operator MATH146 evolving by the ODE MATH147 satisfies MATH148.

```
By REF50 , an algebraic curvature operator MATH146 evolving by the ODE MATH147 satisfies MATH148 .
```

**s98** · `prose#27` · assertion · 33 词元  

> We record that weakly positive isotropic curvature implies the weak three-positivity of the Ricci tensor; see also REF51*{Proposition 2.2} and REF52*{Lemma A.4}.

```
We record that weakly positive isotropic curvature implies the weak three-positivity of the Ricci tensor ; see also REF51 * { Proposition 2.2 } and REF52 * { Lemma A. 4 } .
```

**s99** · `lemma:consequences-of-PIC` · assertion · 13 词元 ⚠ constraint_from_trigger  

> For MATH149, let MATH150 be a weakly PIC algebraic curvature operator.

```
For MATH149 , let MATH150 be a weakly PIC algebraic curvature operator .
```

**s100** · `lemma:consequences-of-PIC` · assertion · 13 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> Then, for every MATH151-plane MATH152 with MATH153, we have MATH154.

```
Then , for every MATH151-plane MATH152 with MATH153 , we have MATH154 .
```

**s101** · `proof#29` · assertion · 25 词元 ⚠ list_syntax  

> Throughout, we will apply the WPIC inequality on four-frames MATH155 for pairwise distinct MATH156 and average over the two signs, whereby MATH157.

```
Throughout , we will apply the WPIC inequality on four-frames MATH155 for pairwise distinct MATH156 and average over the two signs , whereby MATH157 .
```

**s102** · `proof#29` · assertion · 19 词元 ⚠ hyphen_affix、list_syntax  

> Fix a MATH158-frame MATH159 and apply this inequality to the three partitions of MATH160, for each MATH161:

```
Fix a MATH158-frame MATH159 and apply this inequality to the three partitions of MATH160 , for each MATH161 :
```

**s103** · `proof#29` · assertion · 2 词元 ⚠ relation_chain  

> MATH162.

```
MATH162 .
```

**s104** · `proof#29` · assertion · 12 词元  

> Adding these inequalities and dividing by MATH163, we obtain MATH164.

```
Adding these inequalities and dividing by MATH163 , we obtain MATH164 .
```

**s105** · `proof#29` · assertion · 9 词元 ⚠ binder_operator  

> Summing this inequality over MATH165 shows that MATH166.

```
Summing this inequality over MATH165 shows that MATH166 .
```

**s106** · `proof#29` · assertion · 18 词元 ⚠ list_syntax  

> Next, for distinct MATH167, we apply REF53 to the four-frames MATH168 and MATH169 and MATH170.

```
Next , for distinct MATH167 , we apply REF53 to the four-frames MATH168 and MATH169 and MATH170 .
```

**s107** · `proof#29` · assertion · 12 词元  

> Adding the resulting three inequalities and dividing by MATH171 gives MATH172.

```
Adding the resulting three inequalities and dividing by MATH171 gives MATH172 .
```

**s108** · `proof#29` · assertion · 13 词元 ⚠ binder_operator、relation_chain  

> Summing this inequality over all pairs MATH173, we deduce that MATH174.

```
Summing this inequality over all pairs MATH173 , we deduce that MATH174 .
```

**s109** · `proof#29` · assertion · 24 词元 ⚠ binder_operator、constraint_from_trigger、relation_chain  

> Combining this inequality with REF54, multiplied by MATH175, we obtain MATH176 because the second term is non-negative and MATH177 for MATH178.

```
Combining this inequality with REF54 , multiplied by MATH175 , we obtain MATH176 because the second term is non-negative and MATH177 for MATH178 .
```

**s110** · `proof#29` · assertion · 11 词元 ⚠ binder_operator、relation_chain  

> Finally, we compute that MATH179 by the above expressions.

```
Finally , we compute that MATH179 by the above expressions .
```

**s111** · `proof#29` · assertion · 20 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> Therefore, MATH180 for every MATH181-frame MATH182, and the result extends to every MATH183-frame with MATH184 by averaging.

```
Therefore , MATH180 for every MATH181-frame MATH182 , and the result extends to every MATH183-frame with MATH184 by averaging .
```

**s112** · `proof#29` · assertion · 5 词元  

> This completes the proof.

```
This completes the proof .
```

**s113** · `lemma:pinching-from-PIC/item1` · assertion · 7 词元 ⚠ relation_chain  

> Every unit vector MATH185 satisfies MATH186.

```
Every unit vector MATH185 satisfies MATH186 .
```

**s114** · `lemma:pinching-from-PIC/item2` · assertion · 10 词元 ⚠ hyphen_affix、relation_chain  

> Every MATH187-plane MATH188, with MATH189, satisfies MATH190.

```
Every MATH187-plane MATH188 , with MATH189 , satisfies MATH190 .
```

**s115** · `proof#31` · assertion · 11 词元 ⚠ hyphen_affix  

> We first obtain a lower bound for all MATH191-planes MATH192.

```
We first obtain a lower bound for all MATH191-planes MATH192 .
```

**s116** · `proof#31` · assertion · 22 词元 ⚠ hyphen_affix、list_syntax  

> We extend the vectors MATH193 to an MATH194-frame MATH195 and use MATH196 for each MATH197, coming from the property MATH198.

```
We extend the vectors MATH193 to an MATH194-frame MATH195 and use MATH196 for each MATH197 , coming from the property MATH198 .
```

**s117** · `proof#31` · assertion · 4 词元 ⚠ binder_operator、relation_chain  

> Therefore, MATH199.

```
Therefore , MATH199 .
```

**s118** · `proof#31` · assertion · 16 词元 ⚠ relation_chain  

> On the other hand, applying the bound REF55 to the plane MATH200 produces MATH201.

```
On the other hand , applying the bound REF55 to the plane MATH200 produces MATH201 .
```

**s119** · `proof#31` · assertion · 13 词元 ⚠ hyphen_affix、relation_chain  

> Combining these bounds shows that, for every MATH202-plane MATH203, MATH204.

```
Combining these bounds shows that , for every MATH202-plane MATH203 , MATH204 .
```

**s120** · `proof#31` · assertion · 24 词元 ⚠ constraint_from_trigger、hyphen_affix  

> Next, for MATH205, we apply the bound MATH206 for each MATH207-plane MATH208 with MATH209 and sum over the MATH210 such pairs.

```
Next , for MATH205 , we apply the bound MATH206 for each MATH207-plane MATH208 with MATH209 and sum over the MATH210 such pairs .
```

**s121** · `proof#31` · assertion · 6 词元 ⚠ binder_operator、relation_chain  

> Thus, we obtain MATH211.

```
Thus , we obtain MATH211 .
```

**s122** · `proof#31` · assertion · 8 词元  

> This implies the bound MATH212 and MATH213.

```
This implies the bound MATH212 and MATH213 .
```

**s123** · `proof#31` · assertion · 17 词元 ⚠ relation_chain  

> Moreover, if MATH214, we can apply the bound REF56 to MATH215 to obtain MATH216.

```
Moreover , if MATH214 , we can apply the bound REF56 to MATH215 to obtain MATH216 .
```

**s124** · `proof#31` · assertion · 11 词元 ⚠ binder_operator、constraint_from_trigger、relation_chain  

> Finally, for MATH217, the above extension yields MATH218.

```
Finally , for MATH217 , the above extension yields MATH218 .
```

**s125** · `proof#31` · assertion · 12 词元  

> The claimed inequalities REF57 and REF58 follow from combining these properties.

```
The claimed inequalities REF57 and REF58 follow from combining these properties .
```

### 7. A one-parameter family of invariant cones \texorpdfstring{$C_1(b)$}{C1(b)}

198 句，2754 词元。

**s126** · `prose#33` · assertion · 20 词元  

> In this section we construct a one-parameter family of cones MATH219 that are invariant under the Hamilton ODE MATH220.

```
In this section we construct a one-parameter family of cones MATH219 that are invariant under the Hamilton ODE MATH220 .
```

**s127** · `def:first-cone-family/item1` · assertion · 12 词元  

> For every orthonormal pair MATH221, we have the inequality MATH222.

```
For every orthonormal pair MATH221 , we have the inequality MATH222 .
```

**s128** · `def:first-cone-family/item2` · assertion · 27 词元 ⚠ big_delimiter、binder_operator、list_syntax  

> There exists a non-negative operator MATH223, denoted MATH224 and a tensor MATH225 such that MATH226 and for every orthonormal frame MATH227, we have MATH228.

```
There exists a non-negative operator MATH223 , denoted MATH224 and a tensor MATH225 such that MATH226 and for every orthonormal frame MATH227 , we have MATH228 .
```

**s129** · `def:first-cone-family/item2` · assertion · 16 词元  

> We note that the tensors MATH229 are not required to satisfy the first Bianchi identity.

```
We note that the tensors MATH229 are not required to satisfy the first Bianchi identity .
```

**s130** · `def:first-cone-family/item3` · assertion · 18 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH230, we define the cone of operators MATH231, where MATH232 is given in REF59.

```
For MATH230 , we define the cone of operators MATH231 , where MATH232 is given in REF59 .
```

**s131** · `prose#35` · assertion · 30 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> As in the construction of REF60*{\S 3}, we see that the family MATH233 is closed, convex, and MATH234-invariant for each MATH235.

```
As in the construction of REF60 * { \ S 3 } , we see that the family MATH233 is closed , convex , and MATH234-invariant for each MATH235 .
```

**s132** · `prose#35` · assertion · 7 词元 ⚠ constraint_from_trigger  

> Moreover, every MATH236 has MATH237.

```
Moreover , every MATH236 has MATH237 .
```

**s133** · `prose#36` · assertion · 21 词元 ⚠ list_syntax  

> We first collect some properties resulting from these definitions, in terms of the functions MATH238 introduced in Section REF61.

```
We first collect some properties resulting from these definitions , in terms of the functions MATH238 introduced in Section REF61 .
```

**s134** · `prose#36` · assertion · 6 词元  

> We observe the following identities.

```
We observe the following identities .
```

**s135** · `prose#36` · assertion · 2 词元 ⚠ relation_chain  

> MATH239.

```
MATH239 .
```

**s136** · `prose#37` · assertion · 28 词元  

> To show that the family MATH240 is invariant under the Hamilton ODE, we will need some elementary properties of the parameters, which we collect below.

```
To show that the family MATH240 is invariant under the Hamilton ODE , we will need some elementary properties of the parameters , which we collect below .
```

**s137** · `lemma:important-properties/item1` · assertion · 7 词元 ⚠ list_syntax  

> The quantities MATH241 are strictly positive.

```
The quantities MATH241 are strictly positive .
```

**s138** · `lemma:important-properties/item1` · assertion · 4 词元 ⚠ relation_chain  

> Moreover, MATH242.

```
Moreover , MATH242 .
```

**s139** · `lemma:important-properties/item2` · assertion · 6 词元  

> We consider the quantity MATH243.

```
We consider the quantity MATH243 .
```

**s140** · `lemma:important-properties/item2` · assertion · 4 词元  

> This satisfies MATH244.

```
This satisfies MATH244 .
```

**s141** · `lemma:important-properties/item2` · assertion · 12 词元 ⚠ constraint_from_trigger  

> Moreover, the cubic function MATH245 is strictly positive for MATH246.

```
Moreover , the cubic function MATH245 is strictly positive for MATH246 .
```

**s142** · `lemma:important-properties/item3` · definition · 5 词元 ⚠ list_syntax  

> We define the function MATH247

```
We define the function MATH247
```

**s143** · `lemma:important-properties/item3` · assumption · 9 词元  

> We suppose that MATH248 and MATH249 and MATH250.

```
We suppose that MATH248 and MATH249 and MATH250 .
```

**s144** · `lemma:important-properties/item3` · assertion · 7 词元  

> Then, it holds that MATH251.

```
Then , it holds that MATH251 .
```

**s145** · `proof#39` · assertion · 11 词元  

> We separate the proof of the lemma into each item.

```
We separate the proof of the lemma into each item .
```

**s146** · `proof#39` · assertion · 3 词元  

> Property MATH252.

```
Property MATH252 .
```

**s147** · `proof#39` · assertion · 7 词元  

> The positivity of MATH253 is clear.

```
The positivity of MATH253 is clear .
```

**s148** · `proof#39` · assertion · 8 词元 ⚠ relation_chain  

> For MATH254, we observe that MATH255.

```
For MATH254 , we observe that MATH255 .
```

**s149** · `proof#39` · assertion · 4 词元  

> Thus, MATH256.

```
Thus , MATH256 .
```

**s150** · `proof#39` · assertion · 6 词元  

> Next, we prove MATH257.

```
Next , we prove MATH257 .
```

**s151** · `proof#39` · assertion · 9 词元 ⚠ constraint_from_trigger、relation_chain  

> Because MATH258 for MATH259, we have MATH260.

```
Because MATH258 for MATH259 , we have MATH260 .
```

**s152** · `proof#39` · assertion · 4 词元 ⚠ relation_chain  

> Therefore, MATH261.

```
Therefore , MATH261 .
```

**s153** · `proof#39` · assertion · 7 词元  

> The reverse bound MATH262 is clear.

```
The reverse bound MATH262 is clear .
```

**s154** · `proof#39` · assertion · 3 词元  

> Property MATH263.

```
Property MATH263 .
```

**s155** · `proof#39` · assertion · 16 词元 ⚠ constraint_from_trigger、relation_chain  

> The bound MATH264 follows from the identity MATH265 where all terms are positive for MATH266.

```
The bound MATH264 follows from the identity MATH265 where all terms are positive for MATH266 .
```

**s156** · `proof#39` · assertion · 22 词元 ⚠ big_delimiter  

> To study the asserted cubic function, we first collect the powers of MATH267 to see that this expression equals MATH268.

```
To study the asserted cubic function , we first collect the powers of MATH267 to see that this expression equals MATH268 .
```

**s157** · `proof#39` · assertion · 18 词元 ⚠ constraint_from_trigger  

> To estimate the first term, we use Young's inequality in the form MATH269 for MATH270.

```
To estimate the first term , we use Young 's inequality in the form MATH269 for MATH270 .
```

**s158** · `proof#39` · assertion · 16 词元 ⚠ relation_chain  

> Moreover, the function multiplying MATH271 in the above expression can be estimated by MATH272.

```
Moreover , the function multiplying MATH271 in the above expression can be estimated by MATH272 .
```

**s159** · `proof#39` · assertion · 16 词元  

> Finally, the constant term of the cubic function satisfies the bound MATH273 and MATH274.

```
Finally , the constant term of the cubic function satisfies the bound MATH273 and MATH274 .
```

**s160** · `proof#39` · assertion · 11 词元 ⚠ constraint_from_trigger、relation_chain  

> Combining these bounds with MATH275, we deduce that MATH276.

```
Combining these bounds with MATH275 , we deduce that MATH276 .
```

**s161** · `proof#39` · assertion · 18 词元 ⚠ constraint_from_trigger  

> Indeed, the numerator of the last expression is increasing for MATH277 and equals MATH278 at MATH279.

```
Indeed , the numerator of the last expression is increasing for MATH277 and equals MATH278 at MATH279 .
```

**s162** · `proof#39` · assertion · 3 词元  

> Property MATH280.

```
Property MATH280 .
```

**s163** · `proof#39` · assertion · 18 词元 ⚠ list_syntax  

> For the function MATH281, we use the identities REF62 for MATH282 and MATH283 to write MATH284.

```
For the function MATH281 , we use the identities REF62 for MATH282 and MATH283 to write MATH284 .
```

**s164** · `proof#39` · assertion · 12 词元  

> Next, we treat MATH285 as a quadratic function of MATH286.

```
Next , we treat MATH285 as a quadratic function of MATH286 .
```

**s165** · `proof#39` · assertion · 10 词元 ⚠ relation_chain  

> Completing the square, we obtain the inequality MATH287.

```
Completing the square , we obtain the inequality MATH287 .
```

**s166** · `proof#39` · assertion · 13 词元  

> We now apply the assumed lower bound for MATH288 to obtain MATH289.

```
We now apply the assumed lower bound for MATH288 to obtain MATH289 .
```

**s167** · `proof#39` · assertion · 13 词元 ⚠ list_syntax  

> We substitute these expressions into the definition of MATH290 to obtain MATH291.

```
We substitute these expressions into the definition of MATH290 to obtain MATH291 .
```

**s168** · `proof#39` · assertion · 20 词元 ⚠ relation_chain  

> The coefficient of MATH292 on the right-hand side is positive, due to MATH293, MATH294, and MATH295.

```
The coefficient of MATH292 on the right-hand side is positive , due to MATH293 , MATH294 , and MATH295 .
```

**s169** · `proof#39` · assertion · 17 词元  

> Thus, to show that MATH296, it suffices to evaluate the right-hand side at MATH297.

```
Thus , to show that MATH296 , it suffices to evaluate the right-hand side at MATH297 .
```

**s170** · `proof#39` · assertion · 20 词元  

> The remaining expression on the right-hand side is a quadratic polynomial in the variable MATH298, given by MATH299.

```
The remaining expression on the right-hand side is a quadratic polynomial in the variable MATH298 , given by MATH299 .
```

**s171** · `proof#39` · assertion · 9 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH300, we observe the bound MATH301.

```
For MATH300 , we observe the bound MATH301 .
```

**s172** · `proof#39` · assertion · 19 词元 ⚠ relation_chain  

> Thus, using the bound MATH302, we see that for MATH303, the derivative MATH304 satisfies MATH305.

```
Thus , using the bound MATH302 , we see that for MATH303 , the derivative MATH304 satisfies MATH305 .
```

**s173** · `proof#39` · assertion · 18 词元 ⚠ relation_chain  

> Hence, MATH306 for MATH307, so to prove MATH308, it suffices to compute that MATH309.

```
Hence , MATH306 for MATH307 , so to prove MATH308 , it suffices to compute that MATH309 .
```

**s174** · `proof#39` · assertion · 14 词元  

> Using MATH310 and MATH311, we can bound MATH312 from below by MATH313.

```
Using MATH310 and MATH311 , we can bound MATH312 from below by MATH313 .
```

**s175** · `proof#39` · assertion · 25 词元  

> Finally, the right-hand side of this inequality is strictly decreasing in MATH314, so it suffices to evaluate the final expression at MATH315.

```
Finally , the right-hand side of this inequality is strictly decreasing in MATH314 , so it suffices to evaluate the final expression at MATH315 .
```

**s176** · `proof#39` · assertion · 23 词元 ⚠ constraint_from_trigger  

> Collecting the resulting expressions for MATH316 over a common denominator, we obtain the expression MATH317 which is clearly positive for MATH318.

```
Collecting the resulting expressions for MATH316 over a common denominator , we obtain the expression MATH317 which is clearly positive for MATH318 .
```

**s177** · `proof#39` · assertion · 12 词元  

> To summarize, we have proved that MATH319, as claimed.

```
To summarize , we have proved that MATH319 , as claimed .
```

**s178** · `lemma:S-curvature-optimal-bound` · assertion · 17 词元 ⚠ relation_chain  

> Consider an algebraic curvature operator MATH320 and let MATH321 be the three smallest eigenvalues of MATH322.

```
Consider an algebraic curvature operator MATH320 and let MATH321 be the three smallest eigenvalues of MATH322 .
```

**s179** · `lemma:S-curvature-optimal-bound` · assertion · 18 词元 ⚠ constraint_from_trigger  

> We decompose MATH323 in MATH324 according to Definition REF63, with MATH325 and MATH326 a non-negative operator.

```
We decompose MATH323 in MATH324 according to Definition REF63 , with MATH325 and MATH326 a non-negative operator .
```

**s180** · `lemma:S-curvature-optimal-bound` · assumption · 4 词元  

> Suppose that MATH327.

```
Suppose that MATH327 .
```

**s181** · `lemma:S-curvature-optimal-bound` · assertion · 6 词元 ⚠ binder_operator  

> Then, we have MATH328.

```
Then , we have MATH328 .
```

**s182** · `lemma:S-curvature-optimal-bound` · assertion · 12 词元  

> Moreover, we have the bounds MATH329 and MATH330 and MATH331.

```
Moreover , we have the bounds MATH329 and MATH330 and MATH331 .
```

**s183** · `lemma:S-curvature-optimal-bound` · assertion · 7 词元  

> Finally, it holds that MATH332.

```
Finally , it holds that MATH332 .
```

**s184** · `proof#41` · assertion · 25 词元  

> The first inequality is a consequence of REF64*{Lemma A.3}, applied as in REF65*{Lemma 3.9}.

```
The first inequality is a consequence of REF64 * { Lemma A. 3 } , applied as in REF65 * { Lemma 3.9 } .
```

**s185** · `proof#41` · assertion · 8 词元  

> For the second bound, let MATH333.

```
For the second bound , let MATH333 .
```

**s186** · `proof#41` · assertion · 8 词元 ⚠ binder_operator、relation_chain  

> The hypothesis gives MATH334, hence MATH335.

```
The hypothesis gives MATH334 , hence MATH335 .
```

**s187** · `proof#41` · assertion · 9 词元 ⚠ relation_chain  

> We also observe that MATH336, while MATH337.

```
We also observe that MATH336 , while MATH337 .
```

**s188** · `proof#41` · assertion · 10 词元 ⚠ relation_chain  

> Therefore, MATH338 and MATH339 and MATH340 as claimed.

```
Therefore , MATH338 and MATH339 and MATH340 as claimed .
```

**s189** · `proof#41` · assertion · 9 词元  

> This proves the first part of our assertion.

```
This proves the first part of our assertion .
```

**s190** · `proof#41` · assertion · 13 词元  

> To prove the bound REF66, we use MATH341 to compute MATH342.

```
To prove the bound REF66 , we use MATH341 to compute MATH342 .
```

**s191** · `proof#41` · assertion · 16 词元 ⚠ binder_operator、list_syntax  

> In addition, for the MATH343 terms involving MATH344, the Cauchy-Schwarz inequality implies MATH345.

```
In addition , for the MATH343 terms involving MATH344 , the Cauchy-Schwarz inequality implies MATH345 .
```

**s192** · `proof#41` · assertion · 10 词元 ⚠ binder_operator、relation_chain  

> On the other hand, we can write MATH346.

```
On the other hand , we can write MATH346 .
```

**s193** · `proof#41` · assertion · 9 词元 ⚠ binder_operator、relation_chain  

> Adding these terms, we therefore obtain MATH347.

```
Adding these terms , we therefore obtain MATH347 .
```

**s194** · `proof#41` · assertion · 19 词元 ⚠ binder_operator  

> Simplifying the last expression, adding MATH348, and combining the above computations establishes the desired inequality REF67.

```
Simplifying the last expression , adding MATH348 , and combining the above computations establishes the desired inequality REF67 .
```

**s195** · `proof#41` · assertion · 5 词元  

> This completes the proof.

```
This completes the proof .
```

**s196** · `lemma:DS(a,b)-lower bound` · assertion · 13 词元 ⚠ binder_operator、constraint_from_trigger、list_syntax  

> For any MATH349 and any orthonormal four-frame MATH350, we have MATH351.

```
For any MATH349 and any orthonormal four-frame MATH350 , we have MATH351 .
```

**s197** · `proof#43` · assertion · 31 词元 ⚠ list_syntax  

> We fix MATH352, denote by MATH353 the infimum of the expression appearing on the right-hand side over orthonormal four-frames, and compute at a particular four-frame MATH354 attaining MATH355.

```
We fix MATH352 , denote by MATH353 the infimum of the expression appearing on the right-hand side over orthonormal four-frames , and compute at a particular four-frame MATH354 attaining MATH355 .
```

**s198** · `proof#43` · assertion · 6 词元  

> For abbreviation, let MATH356.

```
For abbreviation , let MATH356 .
```

**s199** · `proof#43` · assertion · 6 词元 ⚠ binder_operator、relation_chain  

> The Cauchy-Schwarz inequality implies MATH357.

```
The Cauchy-Schwarz inequality implies MATH357 .
```

**s200** · `proof#43` · assertion · 9 词元  

> We now introduce the variables MATH358 and MATH359.

```
We now introduce the variables MATH358 and MATH359 .
```

**s201** · `proof#43` · assertion · 12 词元 ⚠ constraint_from_trigger  

> The two-Ricci assumption of Definition REF68 for MATH360 implies that MATH361.

```
The two-Ricci assumption of Definition REF68 for MATH360 implies that MATH361 .
```

**s202** · `proof#43` · assertion · 17 词元  

> Thus, the Cauchy-Schwarz inequality shows that the right-hand side is bounded from below by MATH362.

```
Thus , the Cauchy-Schwarz inequality shows that the right-hand side is bounded from below by MATH362 .
```

**s203** · `proof#43` · assertion · 8 词元 ⚠ relation_chain  

> Next, we observe the identity MATH363.

```
Next , we observe the identity MATH363 .
```

**s204** · `proof#43` · assertion · 14 词元  

> Combining this inequality with REF69 and using MATH364, we deduce that MATH365.

```
Combining this inequality with REF69 and using MATH364 , we deduce that MATH365 .
```

**s205** · `proof#43` · assertion · 10 词元 ⚠ relation_chain  

> Finally, for MATH366, we notice that MATH367.

```
Finally , for MATH366 , we notice that MATH367 .
```

**s206** · `proof#43` · assertion · 4 词元 ⚠ relation_chain  

> Consequently, MATH368.

```
Consequently , MATH368 .
```

**s207** · `proof#43` · assertion · 8 词元  

> This completes the proof of our assertion.

```
This completes the proof of our assertion .
```

**s208** · `cor:interior-of-pic-cone` · assertion · 9 词元  

> For every tensor MATH369, we have MATH370.

```
For every tensor MATH369 , we have MATH370 .
```

**s209** · `cor:interior-of-pic-cone` · assertion · 17 词元  

> Moreover, we recall the term MATH371 from REF70 and define the function MATH372 by MATH373.

```
Moreover , we recall the term MATH371 from REF70 and define the function MATH372 by MATH373 .
```

**s210** · `cor:interior-of-pic-cone` · assertion · 7 词元  

> Then, it holds that MATH374.

```
Then , it holds that MATH374 .
```

**s211** · `proof#45` · definition · 12 词元  

> We let MATH375 and use MATH376 to define the term MATH377.

```
We let MATH375 and use MATH376 to define the term MATH377 .
```

**s212** · `proof#45` · assertion · 8 词元  

> Then, the expression REF71 gives MATH378.

```
Then , the expression REF71 gives MATH378 .
```

**s213** · `proof#45` · assertion · 13 词元  

> We recall the notation MATH379 from REF72 for the isotropic curvature functional.

```
We recall the notation MATH379 from REF72 for the isotropic curvature functional .
```

**s214** · `proof#45` · assertion · 14 词元 ⚠ list_syntax  

> Then, our claim will follow from MATH380 for every orthonormal four-frame MATH381.

```
Then , our claim will follow from MATH380 for every orthonormal four-frame MATH381 .
```

**s215** · `proof#45` · assertion · 19 词元 ⚠ relation_chain  

> Since MATH382, we have MATH383, so it suffices to prove that MATH384 for every orthonormal four-frame.

```
Since MATH382 , we have MATH383 , so it suffices to prove that MATH384 for every orthonormal four-frame .
```

**s216** · `proof#45` · assertion · 26 词元  

> Following REF73*{Lemma 3.5}, we fix a frame MATH385 and assume, without loss of generality, that MATH386 and MATH387.

```
Following REF73 * { Lemma 3.5 } , we fix a frame MATH385 and assume , without loss of generality , that MATH386 and MATH387 .
```

**s217** · `proof#45` · assertion · 8 词元 ⚠ binder_operator  

> In this frame, we compute MATH388.

```
In this frame , we compute MATH388 .
```

**s218** · `proof#45` · assertion · 12 词元  

> Thus, MATH389 is precisely the quantity considered in Lemma REF74.

```
Thus , MATH389 is precisely the quantity considered in Lemma REF74 .
```

**s219** · `proof#45` · assertion · 4 词元  

> Therefore, MATH390.

```
Therefore , MATH390 .
```

**s220** · `proof#45` · assertion · 4 词元  

> Moreover, MATH391.

```
Moreover , MATH391 .
```

**s221** · `proof#45` · assertion · 15 词元 ⚠ list_syntax、relation_chain  

> Combining these terms and taking the infimum over four-frames MATH392, we find MATH393.

```
Combining these terms and taking the infimum over four-frames MATH392 , we find MATH393 .
```

**s222** · `proof#45` · assertion · 12 词元  

> This proves the claimed inequality REF75, and hence our assertion.

```
This proves the claimed inequality REF75 , and hence our assertion .
```

**s223** · `prose#46` · assertion · 33 词元 ⚠ relation_chain  

> Given a decomposition MATH394 as in Definition REF76, where the tensors MATH395 are not required to satisfy the first Bianchi identity, we define the auxiliary evolution of MATH396 by MATH397.

```
Given a decomposition MATH394 as in Definition REF76 , where the tensors MATH395 are not required to satisfy the first Bianchi identity , we define the auxiliary evolution of MATH396 by MATH397 .
```

**s224** · `prose#46` · assertion · 19 词元  

> In view of Corollary REF77, this evolution of MATH398 preserves the PIC cone, due to MATH399.

```
In view of Corollary REF77 , this evolution of MATH398 preserves the PIC cone , due to MATH399 .
```

**s225** · `prose#46` · assertion · 15 词元  

> Furthermore, this evolution preserves the tensor decomposition MATH400, so it is admissible.

```
Furthermore , this evolution preserves the tensor decomposition MATH400 , so it is admissible .
```

**s226** · `prose#46` · assertion · 14 词元  

> The tensors MATH401 here are not required to satisfy the first Bianchi identity.

```
The tensors MATH401 here are not required to satisfy the first Bianchi identity .
```

**s227** · `prose#47` · assertion · 25 词元 ⚠ binder_operator、relation_chain  

> Using MATH402 and the expression for MATH403 from REF78, we see that the evolution of the non-negative operator MATH404 according to REF79 satisfies MATH405

```
Using MATH402 and the expression for MATH403 from REF78 , we see that the evolution of the non-negative operator MATH404 according to REF79 satisfies MATH405
```

**s228** · `prose#47` · assertion · 13 词元  

> We now obtain a lower bound for the right-hand side of REF80.

```
We now obtain a lower bound for the right-hand side of REF80 .
```

**s229** · `lemma:very-simple` · assertion · 11 词元 ⚠ binder_operator  

> For every tensor MATH406, we have the inequality MATH407.

```
For every tensor MATH406 , we have the inequality MATH407 .
```

**s230** · `proof#49` · definition · 8 词元 ⚠ binder_operator、relation_chain  

> Let us recall that MATH408 and MATH409.

```
Let us recall that MATH408 and MATH409 .
```

**s231** · `proof#49` · assertion · 15 词元 ⚠ binder_operator、constraint_from_trigger、relation_chain  

> We therefore obtain, for every MATH410, MATH411, and likewise for MATH412.

```
We therefore obtain , for every MATH410 , MATH411 , and likewise for MATH412 .
```

**s232** · `proof#49` · assertion · 20 词元 ⚠ binder_operator、constraint_from_trigger、mark_dropped  

> For MATH413, we can express MATH414, and using the Cauchy-Schwarz inequality, we can bound MATH415 and MATH416

```
For MATH413 , we can express MATH414 , and using the Cauchy-Schwarz inequality , we can bound MATH415 and MATH416
```

**s233** · `proof#49` · assertion · 10 词元 ⚠ binder_operator、constraint_from_trigger  

> Summing over MATH417 for MATH418, we obtain MATH419.

```
Summing over MATH417 for MATH418 , we obtain MATH419 .
```

**s234** · `proof#49` · assertion · 11 词元 ⚠ constraint_from_trigger  

> Moreover, for each MATH420, we can write MATH421.

```
Moreover , for each MATH420 , we can write MATH421 .
```

**s235** · `proof#49` · assertion · 20 词元 ⚠ binder_operator、relation_chain  

> Using the fact that MATH422 and the Cauchy-Schwarz inequality, we can sum over all MATH423 to write MATH424.

```
Using the fact that MATH422 and the Cauchy-Schwarz inequality , we can sum over all MATH423 to write MATH424 .
```

**s236** · `proof#49` · assertion · 12 词元 ⚠ binder_operator  

> In the last step, we used the fact that MATH425.

```
In the last step , we used the fact that MATH425 .
```

**s237** · `proof#49` · assertion · 11 词元  

> The claimed inequality REF81 now follows from summing these terms.

```
The claimed inequality REF81 now follows from summing these terms .
```

**s238** · `lemma:bound-for-t-and-s` · assertion · 13 词元 ⚠ binder_operator、constraint_from_trigger、relation_chain  

> For a tensor MATH426 with MATH427, we form the quantity MATH428.

```
For a tensor MATH426 with MATH427 , we form the quantity MATH428 .
```

**s239** · `lemma:bound-for-t-and-s` · assertion · 12 词元 ⚠ relation_chain  

> Then, the variables MATH429 and MATH430 satisfy the inequality MATH431.

```
Then , the variables MATH429 and MATH430 satisfy the inequality MATH431 .
```

**s240** · `proof#51` · assertion · 20 词元  

> Since MATH432 is non-negative as an operator on MATH433, each diagonal entry of the form MATH434 is non-negative.

```
Since MATH432 is non-negative as an operator on MATH433 , each diagonal entry of the form MATH434 is non-negative .
```

**s241** · `proof#51` · assertion · 5 词元 ⚠ binder_operator、relation_chain  

> This implies that MATH435.

```
This implies that MATH435 .
```

**s242** · `proof#51` · assertion · 11 词元 ⚠ binder_operator、relation_chain  

> Moreover, because MATH436, we can also bound MATH437.

```
Moreover , because MATH436 , we can also bound MATH437 .
```

**s243** · `proof#51` · assertion · 15 词元 ⚠ binder_operator  

> In terms of our notation, with MATH438, this implies the inequality MATH439.

```
In terms of our notation , with MATH438 , this implies the inequality MATH439 .
```

**s244** · `proof#51` · assertion · 10 词元  

> Hence, rearranging terms proves the first bound above.

```
Hence , rearranging terms proves the first bound above .
```

**s245** · `proof#51` · assertion · 23 词元 ⚠ list_syntax  

> For the second bound, we use MATH440 and average the PIC inequalities over four-frames of type MATH441, as in REF82.

```
For the second bound , we use MATH440 and average the PIC inequalities over four-frames of type MATH441 , as in REF82 .
```

**s246** · `proof#51` · assertion · 12 词元 ⚠ binder_operator、relation_chain  

> We then sum over MATH442 to obtain MATH443, hence MATH444.

```
We then sum over MATH442 to obtain MATH443 , hence MATH444 .
```

**s247** · `proof#51` · assertion · 5 词元  

> This proves our assertion.

```
This proves our assertion .
```

**s248** · `prop:evolution-second-barrier` · assertion · 7 词元 ⚠ relation_chain  

> Consider a tensor MATH445 with MATH446.

```
Consider a tensor MATH445 with MATH446 .
```

**s249** · `prop:evolution-second-barrier` · assumption · 12 词元 ⚠ big_delimiter、binder_operator  

> Suppose that, for some orthonormal frame, we have MATH447.

```
Suppose that , for some orthonormal frame , we have MATH447 .
```

**s250** · `prop:evolution-second-barrier` · assertion · 8 词元 ⚠ big_delimiter、binder_operator  

> Then, the evolution REF83 satisfies MATH448.

```
Then , the evolution REF83 satisfies MATH448 .
```

**s251** · `prop:evolution-second-barrier` · assertion · 12 词元  

> Consequently, the barrier REF84 moves inward under the Hamilton ODE.

```
Consequently , the barrier REF84 moves inward under the Hamilton ODE .
```

**s252** · `proof#53` · assertion · 22 词元  

> If MATH449, then the claim is automatic, by the strict positivity of the evolution of MATH450 obtained in REF85.

```
If MATH449 , then the claim is automatic , by the strict positivity of the evolution of MATH450 obtained in REF85 .
```

**s253** · `proof#53` · assertion · 5 词元  

> We henceforth assume MATH451.

```
We henceforth assume MATH451 .
```

**s254** · `proof#53` · assertion · 9 词元  

> After rotating in MATH452, assume that MATH453.

```
After rotating in MATH452 , assume that MATH453 .
```

**s255** · `proof#53` · assertion · 14 词元 ⚠ constraint_from_trigger、list_syntax、relation_chain  

> Next, we rotate the frame in MATH454 so that MATH455 for MATH456.

```
Next , we rotate the frame in MATH454 so that MATH455 for MATH456 .
```

**s256** · `proof#53` · assertion · 8 词元  

> For brevity, let us write MATH457.

```
For brevity , let us write MATH457 .
```

**s257** · `proof#53` · assertion · 6 词元 ⚠ big_delimiter、binder_operator  

> We introduce the variables MATH458.

```
We introduce the variables MATH458 .
```

**s258** · `proof#53` · assertion · 10 词元  

> The second equality for MATH459 follows from our assumption.

```
The second equality for MATH459 follows from our assumption .
```

**s259** · `proof#53` · assertion · 6 词元 ⚠ binder_operator、relation_chain  

> Notice that MATH460 and MATH461.

```
Notice that MATH460 and MATH461 .
```

**s260** · `proof#53` · assertion · 3 词元  

> Clearly MATH462.

```
Clearly MATH462 .
```

**s261** · `proof#53` · assertion · 13 词元  

> We observe that the variables MATH463 satisfy the bounds MATH464 and MATH465.

```
We observe that the variables MATH463 satisfy the bounds MATH464 and MATH465 .
```

**s262** · `proof#53` · assertion · 9 词元 ⚠ relation_chain  

> Indeed, the condition REF86 implies that MATH466.

```
Indeed , the condition REF86 implies that MATH466 .
```

**s263** · `proof#53` · assertion · 32 词元 ⚠ binder_operator  

> The bound for MATH467 follows from the leftmost bound obtained in Lemma REF87, here the term MATH468 in the notation of that lemma satisfies MATH469 due to the relation REF88.

```
The bound for MATH467 follows from the leftmost bound obtained in Lemma REF87 , here the term MATH468 in the notation of that lemma satisfies MATH469 due to the relation REF88 .
```

**s264** · `proof#53` · assertion · 32 词元 ⚠ binder_operator、list_syntax  

> Following the computation of REF89*{Proposition 3.12}, we can write MATH470 where the terms MATH471 are produced by the evolution equation REF90, and given by MATH472.

```
Following the computation of REF89 * { Proposition 3.12 } , we can write MATH470 where the terms MATH471 are produced by the evolution equation REF90 , and given by MATH472 .
```

**s265** · `proof#53` · assertion · 13 词元 ⚠ binder_operator、relation_chain  

> We combine the expression REF91 with Young's inequality to obtain MATH473.

```
We combine the expression REF91 with Young 's inequality to obtain MATH473 .
```

**s266** · `proof#53` · assertion · 13 词元  

> Next, we split the term MATH474 into diagonal and off-diagonal components.

```
Next , we split the term MATH474 into diagonal and off-diagonal components .
```

**s267** · `proof#53` · assertion · 12 词元 ⚠ binder_operator、relation_chain  

> Since MATH475 and MATH476, while MATH477, we obtain MATH478.

```
Since MATH475 and MATH476 , while MATH477 , we obtain MATH478 .
```

**s268** · `proof#53` · assertion · 6 词元 ⚠ binder_operator  

> This implies the bound MATH479.

```
This implies the bound MATH479 .
```

**s269** · `proof#53` · assertion · 14 词元 ⚠ hyphen_affix、relation_chain  

> Next, for MATH480 and MATH481-vectors MATH482, we observe the identity MATH483.

```
Next , for MATH480 and MATH481-vectors MATH482 , we observe the identity MATH483 .
```

**s270** · `proof#53` · assertion · 11 词元  

> We can use this inequality to bound the terms MATH484.

```
We can use this inequality to bound the terms MATH484 .
```

**s271** · `proof#53` · assertion · 17 词元 ⚠ hyphen_affix、list_syntax  

> We first apply it to the MATH485-vectors MATH486 and MATH487 and MATH488, for which MATH489.

```
We first apply it to the MATH485-vectors MATH486 and MATH487 and MATH488 , for which MATH489 .
```

**s272** · `proof#53` · assertion · 7 词元 ⚠ big_delimiter、binder_operator  

> Our inequality implies the estimate MATH490.

```
Our inequality implies the estimate MATH490 .
```

**s273** · `proof#53` · assertion · 19 词元 ⚠ hyphen_affix、list_syntax  

> Next, we apply this inequality to the MATH491-vectors MATH492 and MATH493 and MATH494, for which MATH495.

```
Next , we apply this inequality to the MATH491-vectors MATH492 and MATH493 and MATH494 , for which MATH495 .
```

**s274** · `proof#53` · assertion · 7 词元 ⚠ big_delimiter、binder_operator  

> Our inequality implies the estimate MATH496.

```
Our inequality implies the estimate MATH496 .
```

**s275** · `proof#53` · assertion · 7 词元 ⚠ binder_operator  

> We recall that MATH497 and MATH498.

```
We recall that MATH497 and MATH498 .
```

**s276** · `proof#53` · assertion · 22 词元 ⚠ big_delimiter、binder_operator、list_syntax  

> Thus, we can combine the bounds REF92, REF93, REF94, and REF95 for MATH499 and MATH500 to obtain MATH501

```
Thus , we can combine the bounds REF92 , REF93 , REF94 , and REF95 for MATH499 and MATH500 to obtain MATH501
```

**s277** · `proof#53` · assertion · 27 词元  

> We will absorb the first terms of the first, third, and fourth lines using the estimate REF96 from Lemma REF97, multiplied by MATH502.

```
We will absorb the first terms of the first , third , and fourth lines using the estimate REF96 from Lemma REF97 , multiplied by MATH502 .
```

**s278** · `proof#53` · assertion · 15 词元  

> In our present notation, the last term in the bound REF98 equals MATH503.

```
In our present notation , the last term in the bound REF98 equals MATH503 .
```

**s279** · `proof#53` · assertion · 8 词元  

> The inequality also involves a term MATH504.

```
The inequality also involves a term MATH504 .
```

**s280** · `proof#53` · assertion · 8 词元 ⚠ big_delimiter、binder_operator  

> Thus, the bound REF99 becomes MATH505.

```
Thus , the bound REF99 becomes MATH505 .
```

**s281** · `proof#53` · assertion · 14 词元  

> The remaining terms in the evolution of the barrier are MATH506 and MATH507.

```
The remaining terms in the evolution of the barrier are MATH506 and MATH507 .
```

**s282** · `proof#53` · assertion · 9 词元 ⚠ big_delimiter、binder_operator、relation_chain  

> Combining these estimates, we therefore obtain MATH508.

```
Combining these estimates , we therefore obtain MATH508 .
```

**s283** · `proof#53` · assertion · 24 词元 ⚠ binder_operator、constraint_from_trigger、relation_chain  

> On the other hand, since MATH509 for MATH510 and MATH511 by our choice of frame, the traceless Ricci tensor satisfies MATH512.

```
On the other hand , since MATH509 for MATH510 and MATH511 by our choice of frame , the traceless Ricci tensor satisfies MATH512 .
```

**s284** · `proof#53` · assertion · 13 词元 ⚠ binder_operator、relation_chain  

> Next, we use MATH513 and the expression REF100 to compute MATH514.

```
Next , we use MATH513 and the expression REF100 to compute MATH514 .
```

**s285** · `proof#53` · assertion · 20 词元  

> In the last step, we used the expressions REF101 and REF102, where MATH515 is defined in REF103.

```
In the last step , we used the expressions REF101 and REF102 , where MATH515 is defined in REF103 .
```

**s286** · `proof#53` · assertion · 26 词元  

> We divide the preceding inequality by MATH516, subtract the bound REF104 multiplied by MATH517 from the resulting expression, and substitute MATH518 from REF105.

```
We divide the preceding inequality by MATH516 , subtract the bound REF104 multiplied by MATH517 from the resulting expression , and substitute MATH518 from REF105 .
```

**s287** · `proof#53` · assertion · 11 词元 ⚠ big_delimiter、binder_operator  

> Combining these expressions with REF106, we arrive at MATH519.

```
Combining these expressions with REF106 , we arrive at MATH519 .
```

**s288** · `proof#53` · assertion · 44 词元 ⚠ list_syntax  

> We observe that the first line on the right-hand side of this expression is precisely the function MATH520 from Lemma \hyperref[lemma:important-properties]{REF107 MATH521}, which satisfies MATH522 for the variables MATH523 in the range REF108.

```
We observe that the first line on the right-hand side of this expression is precisely the function MATH520 from Lemma \ hyperref [ lemma : important-properties ] { REF107 MATH521 } , which satisfies MATH522 for the variables MATH523 in the range REF108 .
```

**s289** · `proof#53` · assertion · 24 词元  

> Moreover, Lemma \hyperref[lemma:important-properties]{REF109 MATH524} shows that MATH525, and MATH526 by our assumption.

```
Moreover , Lemma \ hyperref [ lemma : important-properties ] { REF109 MATH524 } shows that MATH525 , and MATH526 by our assumption .
```

**s290** · `proof#53` · assertion · 10 词元  

> Thus, we obtain the strictly positive combination MATH527.

```
Thus , we obtain the strictly positive combination MATH527 .
```

**s291** · `proof#53` · assertion · 24 词元 ⚠ relation_chain  

> Moreover, for MATH528, the bound MATH529 from Lemma \hyperref[lemma:important-properties]{REF110 MATH530} implies MATH531.

```
Moreover , for MATH528 , the bound MATH529 from Lemma \ hyperref [ lemma : important-properties ] { REF110 MATH530 } implies MATH531 .
```

**s292** · `proof#53` · assertion · 11 词元  

> Thus, the coefficient of the third line is positive.

```
Thus , the coefficient of the third line is positive .
```

**s293** · `proof#53` · assertion · 21 词元 ⚠ relation_chain  

> Next, the factor appearing in the fourth line is a quadratic function of MATH532, with leading coefficient MATH533.

```
Next , the factor appearing in the fourth line is a quadratic function of MATH532 , with leading coefficient MATH533 .
```

**s294** · `proof#53` · assertion · 26 词元 ⚠ constraint_from_trigger、relation_chain  

> Therefore, for MATH534 and MATH535, we can discard the term MATH536 and observe that the full factor is bounded from below by MATH537.

```
Therefore , for MATH534 and MATH535 , we can discard the term MATH536 and observe that the full factor is bounded from below by MATH537 .
```

**s295** · `proof#53` · assertion · 17 词元  

> To summarize, we have proved that the right-hand side of this expression is strictly positive.

```
To summarize , we have proved that the right-hand side of this expression is strictly positive .
```

**s296** · `proof#53` · assertion · 12 词元  

> Consequently, the barrier REF111 moves inward under the Hamilton ODE.

```
Consequently , the barrier REF111 moves inward under the Hamilton ODE .
```

**s297** · `prop:transversally-invariant-family-1` · assertion · 19 词元 ⚠ constraint_from_trigger、relation_chain  

> For every MATH538 and MATH539, the family of cones MATH540 is transversally invariant under the Hamilton ODE.

```
For every MATH538 and MATH539 , the family of cones MATH540 is transversally invariant under the Hamilton ODE .
```

**s298** · `proof#55` · assertion · 17 词元  

> It suffices to prove that the cone MATH541 is transversally invariant under the modified ODE MATH542.

```
It suffices to prove that the cone MATH541 is transversally invariant under the modified ODE MATH542 .
```

**s299** · `proof#55` · assertion · 24 词元  

> By Lemma REF112, we have MATH543, so the scalar coefficient in the numerator of the second line of REF113 is positive.

```
By Lemma REF112 , we have MATH543 , so the scalar coefficient in the numerator of the second line of REF113 is positive .
```

**s300** · `proof#55` · assertion · 8 词元  

> Moreover, Corollary REF114 shows that MATH544.

```
Moreover , Corollary REF114 shows that MATH544 .
```

**s301** · `proof#55` · assertion · 22 词元 ⚠ constraint_from_trigger  

> We decompose MATH545 in MATH546, for MATH547 and MATH548 a non-negative operator, which evolve according to the system REF115.

```
We decompose MATH545 in MATH546 , for MATH547 and MATH548 a non-negative operator , which evolve according to the system REF115 .
```

**s302** · `proof#55` · assertion · 41 词元 ⚠ constraint_from_trigger、relation_chain  

> Hence, the results of REF116*{Lemmas 3.6 - 3.8} show that for any MATH549 and MATH550 with MATH551, we have MATH552 and MATH553 lies in the interior of the tangent cone of MATH554 at MATH555.

```
Hence , the results of REF116 * { Lemmas 3.6 - 3.8 } show that for any MATH549 and MATH550 with MATH551 , we have MATH552 and MATH553 lies in the interior of the tangent cone of MATH554 at MATH555 .
```

**s303** · `proof#55` · assertion · 13 词元  

> Notably, the conditions MATH556 are MATH557 are preserved under this evolution.

```
Notably , the conditions MATH556 are MATH557 are preserved under this evolution .
```

**s304** · `proof#55` · assertion · 19 词元  

> The properties MATH558 are obtained in Lemma \hyperref[lemma:important-properties]{REF117 MATH559}.

```
The properties MATH558 are obtained in Lemma \ hyperref [ lemma : important-properties ] { REF117 MATH559 } .
```

**s305** · `proof#55` · assertion · 17 词元  

> Moreover, Proposition REF118 shows that the second barrier REF119 moves inward under the Hamilton ODE.

```
Moreover , Proposition REF118 shows that the second barrier REF119 moves inward under the Hamilton ODE .
```

**s306** · `proof#55` · assertion · 16 词元  

> Thus, it remains to show that the same property holds for the barrier REF120.

```
Thus , it remains to show that the same property holds for the barrier REF120 .
```

**s307** · `proof#55` · assertion · 13 词元  

> Indeed, let us suppose that MATH560 for an orthonormal pair MATH561.

```
Indeed , let us suppose that MATH560 for an orthonormal pair MATH561 .
```

**s308** · `proof#55` · assertion · 30 词元 ⚠ list_syntax  

> By a standard reduction, we may assume that MATH562 are eigenvectors of MATH563 corresponding to the two smallest eigenvalues, which extend to an eigenbasis MATH564 with MATH565.

```
By a standard reduction , we may assume that MATH562 are eigenvectors of MATH563 corresponding to the two smallest eigenvalues , which extend to an eigenbasis MATH564 with MATH565 .
```

**s309** · `proof#55` · assertion · 10 词元  

> We introduce the variables MATH566 and MATH567 and MATH568.

```
We introduce the variables MATH566 and MATH567 and MATH568 .
```

**s310** · `proof#55` · definition · 14 词元 ⚠ binder_operator、constraint_from_trigger  

> Let MATH569 be the non-negative operator from Definition REF121, and denote MATH570.

```
Let MATH569 be the non-negative operator from Definition REF121 , and denote MATH570 .
```

**s311** · `proof#55` · assertion · 20 词元 ⚠ relation_chain  

> Using the condition REF122 and the upper bound for MATH571 from Lemma REF123, we obtain MATH572 and MATH573.

```
Using the condition REF122 and the upper bound for MATH571 from Lemma REF123 , we obtain MATH572 and MATH573 .
```

**s312** · `proof#55` · assertion · 11 词元 ⚠ binder_operator、relation_chain  

> Moreover, we can use Lemma REF124 to obtain MATH574.

```
Moreover , we can use Lemma REF124 to obtain MATH574 .
```

**s313** · `proof#55` · assertion · 18 词元 ⚠ big_delimiter、binder_operator、constraint_from_trigger  

> Using the computation of REF125*{Lemma 3.9} with MATH575 and MATH576, we obtain MATH577

```
Using the computation of REF125 * { Lemma 3.9 } with MATH575 and MATH576 , we obtain MATH577
```

**s314** · `proof#55` · assertion · 17 词元  

> In the next step, we apply the inequalities REF126 and REF127 on the right-hand side.

```
In the next step , we apply the inequalities REF126 and REF127 on the right-hand side .
```

**s315** · `proof#55` · assertion · 12 词元  

> This preserves the direction of inequalities as all coefficients are non-negative.

```
This preserves the direction of inequalities as all coefficients are non-negative .
```

**s316** · `proof#55` · assertion · 8 词元  

> The resulting expression is computed as MATH578.

```
The resulting expression is computed as MATH578 .
```

**s317** · `proof#55` · assertion · 21 词元  

> Here, MATH579 is the term introduced in Lemma \hyperref[lemma:important-properties]{REF128 MATH580}.

```
Here , MATH579 is the term introduced in Lemma \ hyperref [ lemma : important-properties ] { REF128 MATH580 } .
```

**s318** · `proof#55` · assertion · 16 词元  

> For fixed MATH581, the right-hand side of the above expression is affine in MATH582.

```
For fixed MATH581 , the right-hand side of the above expression is affine in MATH582 .
```

**s319** · `proof#55` · assertion · 36 词元 ⚠ relation_chain  

> Since MATH583, it suffices to check MATH584 and MATH585; at MATH586, Lemma \hyperref[lemma:important-properties]{REF129 MATH587} gives MATH588, so the expression is strictly positive.

```
Since MATH583 , it suffices to check MATH584 and MATH585 ; at MATH586 , Lemma \ hyperref [ lemma : important-properties ] { REF129 MATH587 } gives MATH588 , so the expression is strictly positive .
```

**s320** · `proof#55` · assertion · 33 词元  

> At MATH589, the right-hand side is precisely the cubic function considered in Lemma \hyperref[lemma:important-properties]{REF130 MATH590}, so it is again strictly positive.

```
At MATH589 , the right-hand side is precisely the cubic function considered in Lemma \ hyperref [ lemma : important-properties ] { REF130 MATH590 } , so it is again strictly positive .
```

**s321** · `proof#55` · assertion · 4 词元  

> Therefore, MATH591.

```
Therefore , MATH591 .
```

**s322** · `proof#55` · assertion · 11 词元  

> Hence, the first defining barrier REF131 also moves inward.

```
Hence , the first defining barrier REF131 also moves inward .
```

**s323** · `proof#55` · assertion · 12 词元  

> We conclude that MATH592 is transversally invariant under Hamilton's ODE.

```
We conclude that MATH592 is transversally invariant under Hamilton 's ODE .
```

### 8. A one-parameter family of invariant cones \texorpdfstring{$C_2(b)$}{C2(b)} that pinch toward PIC1

249 句，3418 词元。

**s324** · `prose#57` · assertion · 20 词元  

> In this section, we construct another one-parameter family of cones MATH593 that are invariant under the Hamilton ODE.

```
In this section , we construct another one-parameter family of cones MATH593 that are invariant under the Hamilton ODE .
```

**s325** · `prose#57` · assertion · 22 词元  

> These cones pinch toward the PIC1 cone and can be joined continuously to the family MATH594 constructed in Section REF132.

```
These cones pinch toward the PIC 1 cone and can be joined continuously to the family MATH594 constructed in Section REF132 .
```

**s326** · `prose#57` · assertion · 28 词元  

> More precisely, we start from the cone MATH595 and deform it outward in such a way that the deformed cones are all preserved under the ODE.

```
More precisely , we start from the cone MATH595 and deform it outward in such a way that the deformed cones are all preserved under the ODE .
```

**s327** · `prose#57` · assertion · 18 词元  

> To that end, we consider curvature conditions that interpolate between the conditions PIC and PIC1.

```
To that end , we consider curvature conditions that interpolate between the conditions PIC and PIC 1 .
```

**s328** · `prose#58` · assertion · 6 词元  

> We introduce the following definition.

```
We introduce the following definition .
```

**s329** · `def:a=b` · assertion · 15 词元 ⚠ constraint_from_trigger、list_syntax、piecewise、relation_chain  

> For MATH596, we define the parameters MATH597 by MATH598 and MATH599 and MATH600.

```
For MATH596 , we define the parameters MATH597 by MATH598 and MATH599 and MATH600 .
```

**s330** · `def:a=b` · assertion · 5 词元  

> Moreover, let MATH601.

```
Moreover , let MATH601 .
```

**s331** · `def:a=b` · assertion · 26 词元  

> Given an algebraic curvature operator MATH602, an orthonormal four-frame MATH603, and a MATH604, we define the operators MATH605 and MATH606 by MATH607.

```
Given an algebraic curvature operator MATH602 , an orthonormal four-frame MATH603 , and a MATH604 , we define the operators MATH605 and MATH606 by MATH607 .
```

**s332** · `def:a=b` · assertion · 28 词元 ⚠ constraint_from_trigger  

> For MATH608, we denote by MATH609 the set of algebraic curvature operators MATH610 such that MATH611 and MATH612 for every orthonormal four-frame MATH613 and every MATH614.

```
For MATH608 , we denote by MATH609 the set of algebraic curvature operators MATH610 such that MATH611 and MATH612 for every orthonormal four-frame MATH613 and every MATH614 .
```

**s333** · `def:a=b` · assertion · 6 词元  

> Finally, we define MATH615.

```
Finally , we define MATH615 .
```

**s334** · `prose#60` · assertion · 8 词元 ⚠ constraint_from_trigger  

> We notice that every MATH616 satisfies MATH617.

```
We notice that every MATH616 satisfies MATH617 .
```

**s335** · `prose#60` · assertion · 13 词元  

> We retain the parameters MATH618 coming from the first family as follows:

```
We retain the parameters MATH618 coming from the first family as follows :
```

**s336** · `prose#60` · assertion · 4 词元  

> MATH619 and MATH620.

```
MATH619 and MATH620 .
```

**s337** · `prose#60` · assertion · 18 词元 ⚠ relation_chain  

> The operator MATH621 is related to the operator MATH622 by MATH623, and has MATH624 and MATH625.

```
The operator MATH621 is related to the operator MATH622 by MATH623 , and has MATH624 and MATH625 .
```

**s338** · `prose#60` · assertion · 12 词元 ⚠ relation_chain  

> Therefore, taking trace-free Ricci parts and scalar parts gives MATH626.

```
Therefore , taking trace-free Ricci parts and scalar parts gives MATH626 .
```

**s339** · `prose#60` · assertion · 10 词元  

> We now collect some properties resulting from these definitions.

```
We now collect some properties resulting from these definitions .
```

**s340** · `lemma:properties-II/item1` · assertion · 16 词元  

> The function MATH627, defined in terms of MATH628 in REF133, is strictly positive.

```
The function MATH627 , defined in terms of MATH628 in REF133 , is strictly positive .
```

**s341** · `lemma:properties-II/item2` · assertion · 9 词元 ⚠ constraint_from_trigger  

> For every MATH629, MATH630 is weakly two-positive.

```
For every MATH629 , MATH630 is weakly two-positive .
```

**s342** · `lemma:properties-II/item3` · assertion · 7 词元 ⚠ constraint_from_trigger  

> For MATH631, we have MATH632.

```
For MATH631 , we have MATH632 .
```

**s343** · `lemma:properties-II/item3` · assertion · 7 词元 ⚠ constraint_from_trigger  

> For MATH633, we have MATH634.

```
For MATH633 , we have MATH634 .
```

**s344** · `lemma:properties-II/item3` · assertion · 4 词元  

> Also, MATH635.

```
Also , MATH635 .
```

**s345** · `lemma:properties-II/item4` · assertion · 11 词元 ⚠ constraint_from_trigger  

> The function MATH636 defined in REF134 satisfies MATH637 for MATH638.

```
The function MATH636 defined in REF134 satisfies MATH637 for MATH638 .
```

**s346** · `lemma:properties-II/item5` · assertion · 14 词元 ⚠ relation_chain  

> The function MATH639 defined in REF135 satisfies the lower bound MATH640 and MATH641.

```
The function MATH639 defined in REF135 satisfies the lower bound MATH640 and MATH641 .
```

**s347** · `proof#62` · assertion · 14 词元 ⚠ constraint_from_trigger、relation_chain  

> Using the definition REF136, for MATH642 we find MATH643 due to MATH644.

```
Using the definition REF136 , for MATH642 we find MATH643 due to MATH644 .
```

**s348** · `proof#62` · assertion · 8 词元 ⚠ constraint_from_trigger、relation_chain  

> Moreover, for MATH645, we compute MATH646

```
Moreover , for MATH645 , we compute MATH646
```

**s349** · `proof#62` · assertion · 21 词元 ⚠ constraint_from_trigger  

> For MATH647, the right-hand side of this expression is at least MATH648, whose denominator is positive for MATH649.

```
For MATH647 , the right-hand side of this expression is at least MATH648 , whose denominator is positive for MATH649 .
```

**s350** · `proof#62` · assertion · 4 词元  

> This proves MATH650.

```
This proves MATH650 .
```

**s351** · `proof#62` · assertion · 9 词元  

> Next, we turn to the claim MATH651.

```
Next , we turn to the claim MATH651 .
```

**s352** · `proof#62` · definition · 8 词元  

> We define the function MATH652 by MATH653.

```
We define the function MATH652 by MATH653 .
```

**s353** · `proof#62` · assertion · 7 词元 ⚠ constraint_from_trigger  

> We claim that MATH654 for MATH655.

```
We claim that MATH654 for MATH655 .
```

**s354** · `proof#62` · assertion · 10 词元  

> We will first prove that MATH656 is strictly increasing.

```
We will first prove that MATH656 is strictly increasing .
```

**s355** · `proof#62` · assertion · 11 词元 ⚠ relation_chain  

> Using REF137 and the expression MATH657, we compute MATH658.

```
Using REF137 and the expression MATH657 , we compute MATH658 .
```

**s356** · `proof#62` · assertion · 21 词元 ⚠ constraint_from_trigger、relation_chain  

> Hence, the fact that MATH659 is strictly increasing and satisfies MATH660 is clear from the bounds MATH661 for MATH662.

```
Hence , the fact that MATH659 is strictly increasing and satisfies MATH660 is clear from the bounds MATH661 for MATH662 .
```

**s357** · `proof#62` · assertion · 7 词元 ⚠ constraint_from_trigger  

> For MATH663, we first obtain MATH664

```
For MATH663 , we first obtain MATH664
```

**s358** · `proof#62` · assertion · 6 词元 ⚠ relation_chain  

> We observe the simplification MATH665.

```
We observe the simplification MATH665 .
```

**s359** · `proof#62` · assertion · 17 词元  

> Therefore, MATH666 is strictly increasing in MATH667, and it suffices to show that MATH668.

```
Therefore , MATH666 is strictly increasing in MATH667 , and it suffices to show that MATH668 .
```

**s360** · `proof#62` · assertion · 15 词元 ⚠ constraint_from_trigger  

> We compute MATH669 where the numerator satisfies, for MATH670, MATH671 and MATH672.

```
We compute MATH669 where the numerator satisfies , for MATH670 , MATH671 and MATH672 .
```

**s361** · `proof#62` · assertion · 8 词元 ⚠ constraint_from_trigger  

> Thus, MATH673 for MATH674 and MATH675.

```
Thus , MATH673 for MATH674 and MATH675 .
```

**s362** · `proof#62` · assertion · 20 词元  

> Finally, the claimed weak two-positivity follows from the expression REF138 as in REF139*{Lemma 4.5}.

```
Finally , the claimed weak two-positivity follows from the expression REF138 as in REF139 * { Lemma 4.5 } .
```

**s363** · `proof#62` · assertion · 18 词元 ⚠ constraint_from_trigger、relation_chain  

> Applying the lower bound therein, we obtain MATH676 using the bound MATH677 and MATH678 for MATH679.

```
Applying the lower bound therein , we obtain MATH676 using the bound MATH677 and MATH678 for MATH679 .
```

**s364** · `proof#62` · assertion · 6 词元  

> This proves the property MATH680.

```
This proves the property MATH680 .
```

**s365** · `proof#62` · assertion · 5 词元  

> We now study MATH681.

```
We now study MATH681 .
```

**s366** · `proof#62` · assertion · 11 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH682, the computations REF140 imply MATH683 and MATH684.

```
For MATH682 , the computations REF140 imply MATH683 and MATH684 .
```

**s367** · `proof#62` · assertion · 13 词元 ⚠ constraint_from_trigger  

> For MATH685, we find MATH686 where the quadratic has negative discriminant.

```
For MATH685 , we find MATH686 where the quadratic has negative discriminant .
```

**s368** · `proof#62` · assertion · 4 词元  

> Thus, MATH687.

```
Thus , MATH687 .
```

**s369** · `proof#62` · assertion · 14 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH688, we compute MATH689 by discarding all the non-constant positive terms.

```
For MATH688 , we compute MATH689 by discarding all the non-constant positive terms .
```

**s370** · `proof#62` · assertion · 17 词元 ⚠ constraint_from_trigger  

> Finally, since MATH690, the last expression is bounded from below by MATH691 for MATH692.

```
Finally , since MATH690 , the last expression is bounded from below by MATH691 for MATH692 .
```

**s371** · `proof#62` · assertion · 7 词元  

> Therefore, MATH693 in all cases.

```
Therefore , MATH693 in all cases .
```

**s372** · `proof#62` · assertion · 7 词元  

> We next prove the property MATH694.

```
We next prove the property MATH694 .
```

**s373** · `proof#62` · assertion · 13 词元 ⚠ constraint_from_trigger  

> Using the expression REF141, for MATH695 we find MATH696 and MATH697.

```
Using the expression REF141 , for MATH695 we find MATH696 and MATH697 .
```

**s374** · `proof#62` · assertion · 21 词元 ⚠ relation_chain  

> Because MATH698, we have MATH699, so MATH700 is strictly decreasing in MATH701 and attains its minimum at MATH702.

```
Because MATH698 , we have MATH699 , so MATH700 is strictly decreasing in MATH701 and attains its minimum at MATH702 .
```

**s375** · `proof#62` · assertion · 11 词元 ⚠ constraint_from_trigger、relation_chain  

> We thus compute MATH703 and MATH704 so MATH705 for MATH706.

```
We thus compute MATH703 and MATH704 so MATH705 for MATH706 .
```

**s376** · `proof#62` · assertion · 11 词元 ⚠ constraint_from_trigger  

> Moreover, MATH707 for MATH708, so MATH709 for MATH710.

```
Moreover , MATH707 for MATH708 , so MATH709 for MATH710 .
```

**s377** · `proof#62` · assertion · 12 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH711, we use MATH712 to obtain MATH713 and MATH714.

```
For MATH711 , we use MATH712 to obtain MATH713 and MATH714 .
```

**s378** · `proof#62` · assertion · 8 词元  

> Thus, MATH715 is again strictly decreasing.

```
Thus , MATH715 is again strictly decreasing .
```

**s379** · `proof#62` · assertion · 17 词元 ⚠ relation_chain  

> At MATH716, we compute the expressions MATH717, so MATH718 is strictly increasing in MATH719.

```
At MATH716 , we compute the expressions MATH717 , so MATH718 is strictly increasing in MATH719 .
```

**s380** · `proof#62` · assertion · 7 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH720, we compute MATH721.

```
For MATH720 , we compute MATH721 .
```

**s381** · `proof#62` · assertion · 15 词元  

> To summarize, we have proved that MATH722 for all MATH723 and all MATH724.

```
To summarize , we have proved that MATH722 for all MATH723 and all MATH724 .
```

**s382** · `proof#62` · assertion · 10 词元  

> Finally, the bound MATH725 again implies that MATH726.

```
Finally , the bound MATH725 again implies that MATH726 .
```

**s383** · `proof#62` · assertion · 9 词元  

> This proves the property MATH727 for all MATH728.

```
This proves the property MATH727 for all MATH728 .
```

**s384** · `proof#62` · assertion · 9 词元  

> We finally prove the lower bound for MATH729.

```
We finally prove the lower bound for MATH729 .
```

**s385** · `proof#62` · assertion · 10 词元 ⚠ constraint_from_trigger  

> For MATH730, since MATH731, we compute MATH732.

```
For MATH730 , since MATH731 , we compute MATH732 .
```

**s386** · `proof#62` · assertion · 20 词元 ⚠ relation_chain  

> Thus, MATH733 is strictly decreasing in MATH734, and computing at the endpoints MATH735 and MATH736 yields MATH737.

```
Thus , MATH733 is strictly decreasing in MATH734 , and computing at the endpoints MATH735 and MATH736 yields MATH737 .
```

**s387** · `proof#62` · assertion · 8 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH738, using MATH739 gives MATH740.

```
For MATH738 , using MATH739 gives MATH740 .
```

**s388** · `proof#62` · assertion · 10 词元  

> Thus, MATH741 completes the proof of our assertion.

```
Thus , MATH741 completes the proof of our assertion .
```

**s389** · `prose#63` · assertion · 16 词元  

> We now introduce a crucial novelty compared to the construction of REF142 and later modifications.

```
We now introduce a crucial novelty compared to the construction of REF142 and later modifications .
```

**s390** · `prose#63` · assertion · 19 词元  

> Those constructions prove the transversality of the cone MATH742 by showing that MATH743 at every face where MATH744.

```
Those constructions prove the transversality of the cone MATH742 by showing that MATH743 at every face where MATH744 .
```

**s391** · `prose#63` · assertion · 33 词元  

> In lower dimensions, this approach encounters a key difficulty: the quantity MATH745 has a large negative contribution as MATH746, and arranging parameters to make it uniformly positive becomes challenging.

```
In lower dimensions , this approach encounters a key difficulty : the quantity MATH745 has a large negative contribution as MATH746 , and arranging parameters to make it uniformly positive becomes challenging .
```

**s392** · `prose#63` · assertion · 36 词元 ⚠ constraint_from_trigger  

> To overcome this issue, we leverage the PIC inequalities for MATH747 and the corresponding tensor MATH748 to first rule out the vanishing MATH749 for any MATH750, whenever MATH751 is quantitatively close to MATH752.

```
To overcome this issue , we leverage the PIC inequalities for MATH747 and the corresponding tensor MATH748 to first rule out the vanishing MATH749 for any MATH750 , whenever MATH751 is quantitatively close to MATH752 .
```

**s393** · `prose#64` · assertion · 16 词元 ⚠ constraint_from_trigger  

> To quantify this property, we define functions MATH753, for MATH754, as follows:

```
To quantify this property , we define functions MATH753 , for MATH754 , as follows :
```

**s394** · `prose#64` · assertion · 6 词元  

> MATH755 and MATH756 and MATH757.

```
MATH755 and MATH756 and MATH757 .
```

**s395** · `prop:why-the-long-face` · definition · 14 词元 ⚠ constraint_from_trigger  

> Let MATH758 and let MATH759 be an algebraic curvature operator such that MATH760.

```
Let MATH758 and let MATH759 be an algebraic curvature operator such that MATH760 .
```

**s396** · `prop:why-the-long-face` · assertion · 6 词元  

> Then MATH761 is strictly PIC.

```
Then MATH761 is strictly PIC .
```

**s397** · `prop:why-the-long-face` · assertion · 28 词元  

> Moreover, suppose that, for some orthonormal four-frame and some MATH762, the function MATH763 attains a minimum on MATH764 at MATH765, and that MATH766.

```
Moreover , suppose that , for some orthonormal four-frame and some MATH762 , the function MATH763 attains a minimum on MATH764 at MATH765 , and that MATH766 .
```

**s398** · `prop:why-the-long-face` · assertion · 4 词元  

> Then, MATH767.

```
Then , MATH767 .
```

**s399** · `prop:why-the-long-face` · assertion · 8 词元  

> If MATH768, the inequality is strict.

```
If MATH768 , the inequality is strict .
```

**s400** · `proof#66` · assertion · 12 词元  

> For brevity, let MATH769 and MATH770 for a four-frame MATH771.

```
For brevity , let MATH769 and MATH770 for a four-frame MATH771 .
```

**s401** · `proof#66` · assertion · 11 词元 ⚠ constraint_from_trigger、relation_chain  

> Note that MATH772 and MATH773, and MATH774 for MATH775.

```
Note that MATH772 and MATH773 , and MATH774 for MATH775 .
```

**s402** · `proof#66` · assertion · 25 词元 ⚠ constraint_from_trigger  

> The bounds MATH776 for MATH777, as well as MATH778 for MATH779 and MATH780 for MATH781, follow directly from Lemmas REF143 and REF144.

```
The bounds MATH776 for MATH777 , as well as MATH778 for MATH779 and MATH780 for MATH781 , follow directly from Lemmas REF143 and REF144 .
```

**s403** · `proof#66` · assertion · 15 词元 ⚠ constraint_from_trigger  

> To see the last bound MATH782 for MATH783, notice that MATH784 for MATH785.

```
To see the last bound MATH782 for MATH783 , notice that MATH784 for MATH785 .
```

**s404** · `proof#66` · assertion · 11 词元 ⚠ relation_chain  

> Therefore, Lemma REF145 implies that MATH786 due to MATH787.

```
Therefore , Lemma REF145 implies that MATH786 due to MATH787 .
```

**s405** · `proof#66` · assertion · 11 词元  

> Now, we observe that MATH788 for every frame MATH789.

```
Now , we observe that MATH788 for every frame MATH789 .
```

**s406** · `proof#66` · assertion · 14 词元 ⚠ constraint_from_trigger  

> Indeed, Lemma REF146 shows that MATH790 for MATH791 and MATH792 for MATH793.

```
Indeed , Lemma REF146 shows that MATH790 for MATH791 and MATH792 for MATH793 .
```

**s407** · `proof#66` · assertion · 7 词元  

> The expression REF147 implies that MATH794.

```
The expression REF147 implies that MATH794 .
```

**s408** · `proof#66` · assertion · 11 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH795, the bracketed term is at least MATH796.

```
For MATH795 , the bracketed term is at least MATH796 .
```

**s409** · `proof#66` · assertion · 9 词元 ⚠ constraint_from_trigger  

> For MATH797, it is at least MATH798.

```
For MATH797 , it is at least MATH798 .
```

**s410** · `proof#66` · assertion · 16 词元 ⚠ relation_chain  

> Thus, MATH799 in all cases, by MATH800, so MATH801 is strictly PIC.

```
Thus , MATH799 in all cases , by MATH800 , so MATH801 is strictly PIC .
```

**s411** · `proof#66` · assertion · 16 词元  

> Next, we consider a four-frame MATH802 and a MATH803 where MATH804 attains its minimum.

```
Next , we consider a four-frame MATH802 and a MATH803 where MATH804 attains its minimum .
```

**s412** · `proof#66` · assertion · 23 词元  

> If MATH805, the conclusion is immediate, so we can assume that MATH806 is an interior minimum of the quadratic MATH807.

```
If MATH805 , the conclusion is immediate , so we can assume that MATH806 is an interior minimum of the quadratic MATH807 .
```

**s413** · `proof#66` · definition · 5 词元  

> We define the expression MATH808

```
We define the expression MATH808
```

**s414** · `proof#66` · assertion · 20 词元  

> Because MATH809 is an interior minimum of the map MATH810, evaluating the first and second derivative produces MATH811.

```
Because MATH809 is an interior minimum of the map MATH810 , evaluating the first and second derivative produces MATH811 .
```

**s415** · `proof#66` · assertion · 8 词元  

> This property allows us to write MATH812.

```
This property allows us to write MATH812 .
```

**s416** · `proof#66` · assertion · 11 词元  

> Recall that MATH813, so MATH814 and MATH815 yield MATH816.

```
Recall that MATH813 , so MATH814 and MATH815 yield MATH816 .
```

**s417** · `proof#66` · assertion · 8 词元  

> Combining this relation with REF148 gives MATH817.

```
Combining this relation with REF148 gives MATH817 .
```

**s418** · `proof#66` · assertion · 10 词元  

> Next, we obtain an upper bound for MATH818.

```
Next , we obtain an upper bound for MATH818 .
```

**s419** · `proof#66` · assertion · 34 词元 ⚠ list_syntax  

> We apply the identity REF149 to the two other ordered four-planes MATH819 and MATH820 obtained from the vectors MATH821, which span the same four-plane and hence have the same value of MATH822.

```
We apply the identity REF149 to the two other ordered four-planes MATH819 and MATH820 obtained from the vectors MATH821 , which span the same four-plane and hence have the same value of MATH822 .
```

**s420** · `proof#66` · assertion · 7 词元 ⚠ relation_chain  

> Using MATH823, we obtain MATH824.

```
Using MATH823 , we obtain MATH824 .
```

**s421** · `proof#66` · assertion · 19 词元 ⚠ relation_chain  

> We add these relations, and then use the first Bianchi identity MATH825 together with the property REF150.

```
We add these relations , and then use the first Bianchi identity MATH825 together with the property REF150 .
```

**s422** · `proof#66` · assertion · 6 词元 ⚠ binder_operator  

> Combining these properties produces MATH826.

```
Combining these properties produces MATH826 .
```

**s423** · `proof#66` · assertion · 16 词元 ⚠ binder_operator  

> On the other hand, the transformation REF151 from MATH827 to MATH828 implies that MATH829.

```
On the other hand , the transformation REF151 from MATH827 to MATH828 implies that MATH829 .
```

**s424** · `proof#66` · assertion · 9 词元 ⚠ binder_operator  

> Combining these computations, we deduce that MATH830.

```
Combining these computations , we deduce that MATH830 .
```

**s425** · `proof#66` · assertion · 12 词元 ⚠ binder_operator  

> Finally, we obtain an upper bound for the expression MATH831.

```
Finally , we obtain an upper bound for the expression MATH831 .
```

**s426** · `proof#66` · assertion · 19 词元 ⚠ binder_operator  

> First, if MATH832, then MATH833 and MATH834 by the identities for the Ricci and scalar curvatures.

```
First , if MATH832 , then MATH833 and MATH834 by the identities for the Ricci and scalar curvatures .
```

**s427** · `proof#66` · assertion · 7 词元 ⚠ binder_operator  

> Subtracting terms, we obtain MATH835.

```
Subtracting terms , we obtain MATH835 .
```

**s428** · `proof#66` · assertion · 28 词元 ⚠ binder_operator、constraint_from_trigger、list_syntax  

> On the other hand, for MATH836, Lemma REF152 implies MATH837: indeed, we apply the inequality REF153 on a frame MATH838 to obtain MATH839.

```
On the other hand , for MATH836 , Lemma REF152 implies MATH837 : indeed , we apply the inequality REF153 on a frame MATH838 to obtain MATH839 .
```

**s429** · `proof#66` · assertion · 19 词元 ⚠ binder_operator  

> Summing over MATH840 and MATH841 gives a positive multiple of MATH842, hence this sum is also non-negative.

```
Summing over MATH840 and MATH841 gives a positive multiple of MATH842 , hence this sum is also non-negative .
```

**s430** · `proof#66` · assertion · 9 词元 ⚠ binder_operator、relation_chain  

> As a result, we arrive at MATH843.

```
As a result , we arrive at MATH843 .
```

**s431** · `proof#66` · assertion · 14 词元 ⚠ binder_operator、relation_chain  

> Therefore, MATH844, and using this bound in REF154 shows that MATH845.

```
Therefore , MATH844 , and using this bound in REF154 shows that MATH845 .
```

**s432** · `proof#66` · assertion · 18 词元 ⚠ constraint_from_trigger、relation_chain  

> We introduce the rational functions MATH846, for MATH847, given by MATH848 and MATH849 and MATH850.

```
We introduce the rational functions MATH846 , for MATH847 , given by MATH848 and MATH849 and MATH850 .
```

**s433** · `proof#66` · assertion · 23 词元 ⚠ constraint_from_trigger  

> Recall from Lemma \hyperref[lemma:properties-II]{REF155 MATH851} that MATH852 for MATH853 and MATH854 for MATH855.

```
Recall from Lemma \ hyperref [ lemma : properties-II ] { REF155 MATH851 } that MATH852 for MATH853 and MATH854 for MATH855 .
```

**s434** · `proof#66` · assertion · 14 词元  

> Hence, this computation shows that MATH856 is strictly increasing for all MATH857.

```
Hence , this computation shows that MATH856 is strictly increasing for all MATH857 .
```

**s435** · `proof#66` · assertion · 24 词元 ⚠ relation_chain  

> Moreover, MATH858 by our assumption, so we can combine the inequalities REF156 and REF157 to obtain MATH859 and MATH860 and MATH861.

```
Moreover , MATH858 by our assumption , so we can combine the inequalities REF156 and REF157 to obtain MATH859 and MATH860 and MATH861 .
```

**s436** · `proof#66` · assertion · 15 词元 ⚠ piecewise、relation_chain  

> Thus, we can evaluate MATH862 at its right endpoint MATH863 to obtain MATH864.

```
Thus , we can evaluate MATH862 at its right endpoint MATH863 to obtain MATH864 .
```

**s437** · `proof#66` · assertion · 27 词元 ⚠ constraint_from_trigger  

> We evaluate each of the expressions on the right-hand side to see that they equal MATH865 for every MATH866, where MATH867 is defined in REF158.

```
We evaluate each of the expressions on the right-hand side to see that they equal MATH865 for every MATH866 , where MATH867 is defined in REF158 .
```

**s438** · `proof#66` · assertion · 8 词元 ⚠ relation_chain  

> Therefore, MATH868 and MATH869 and MATH870.

```
Therefore , MATH868 and MATH869 and MATH870 .
```

**s439** · `proof#66` · assertion · 6 词元  

> This establishes the inequality REF159.

```
This establishes the inequality REF159 .
```

**s440** · `proof#66` · assertion · 20 词元 ⚠ constraint_from_trigger  

> Moreover, the above inequalities are strict for MATH871, unless MATH872 for MATH873, or MATH874 for MATH875.

```
Moreover , the above inequalities are strict for MATH871 , unless MATH872 for MATH873 , or MATH874 for MATH875 .
```

**s441** · `proof#66` · assertion · 15 词元  

> In either exceptional case, the first inequality would imply MATH876, contradicting MATH877.

```
In either exceptional case , the first inequality would imply MATH876 , contradicting MATH877 .
```

**s442** · `proof#66` · assertion · 12 词元  

> Hence, the final bound for MATH878 is strict whenever MATH879.

```
Hence , the final bound for MATH878 is strict whenever MATH879 .
```

**s443** · `proof#66` · assertion · 8 词元  

> This completes the proof of our assertion.

```
This completes the proof of our assertion .
```

**s444** · `prose#67` · assertion · 36 词元  

> We now obtain two further arithmetic properties of our constructed families and the functions MATH880 considered above, which will be important for establishing the transversal invariance of the family MATH881 under the Hamilton ODE.

```
We now obtain two further arithmetic properties of our constructed families and the functions MATH880 considered above , which will be important for establishing the transversal invariance of the family MATH881 under the Hamilton ODE .
```

**s445** · `lemma:the-eta-values` · assertion · 16 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH882 and MATH883, the functions MATH884 defined in REF160 satisfy MATH885 and MATH886.

```
For MATH882 and MATH883 , the functions MATH884 defined in REF160 satisfy MATH885 and MATH886 .
```

**s446** · `proof#69` · assertion · 15 词元  

> Using the definition REF161, we observe that MATH887 is strictly decreasing in MATH888.

```
Using the definition REF161 , we observe that MATH887 is strictly decreasing in MATH888 .
```

**s447** · `proof#69` · assertion · 16 词元  

> Moreover, MATH889 is strictly decreasing in MATH890, hence also strictly decreasing in MATH891.

```
Moreover , MATH889 is strictly decreasing in MATH890 , hence also strictly decreasing in MATH891 .
```

**s448** · `proof#69` · assertion · 24 词元  

> Finally, the definition REF162 expresses MATH892 as a positive linear combination of MATH893, hence MATH894 is also strictly decreasing in MATH895.

```
Finally , the definition REF162 expresses MATH892 as a positive linear combination of MATH893 , hence MATH894 is also strictly decreasing in MATH895 .
```

**s449** · `proof#69` · assertion · 17 词元 ⚠ relation_chain  

> Moreover, MATH896 and MATH897, so substitution into REF163 produces MATH898 and MATH899 and MATH900.

```
Moreover , MATH896 and MATH897 , so substitution into REF163 produces MATH898 and MATH899 and MATH900 .
```

**s450** · `proof#69` · assertion · 7 词元  

> Therefore, MATH901 in all cases.

```
Therefore , MATH901 in all cases .
```

**s451** · `proof#69` · assertion · 9 词元  

> Also, MATH902 and MATH903, while MATH904.

```
Also , MATH902 and MATH903 , while MATH904 .
```

**s452** · `proof#69` · assertion · 23 词元 ⚠ constraint_from_trigger  

> The denominator is manifestly positive for MATH905, while the numerator satisfies MATH906 and MATH907 for MATH908, so it is positive.

```
The denominator is manifestly positive for MATH905 , while the numerator satisfies MATH906 and MATH907 for MATH908 , so it is positive .
```

**s453** · `proof#69` · assertion · 8 词元  

> This proves that MATH909 for all MATH910.

```
This proves that MATH909 for all MATH910 .
```

**s454** · `proof#69` · assertion · 16 词元  

> Finally, we observe that the function MATH911 is strictly decreasing, with derivative MATH912.

```
Finally , we observe that the function MATH911 is strictly decreasing , with derivative MATH912 .
```

**s455** · `proof#69` · assertion · 14 词元  

> Therefore, the upper bound for MATH913 follows from evaluating this at MATH914.

```
Therefore , the upper bound for MATH913 follows from evaluating this at MATH914 .
```

**s456** · `proof#69` · assertion · 8 词元  

> This completes the proof of our assertion.

```
This completes the proof of our assertion .
```

**s457** · `lemma:the-quadratic-family-2` · assertion · 12 词元 ⚠ constraint_from_trigger、list_syntax  

> For MATH915, we consider the parameters MATH916 introduced in REF164.

```
For MATH915 , we consider the parameters MATH916 introduced in REF164 .
```

**s458** · `lemma:the-quadratic-family-2` · assertion · 16 词元 ⚠ constraint_from_trigger  

> Then, for every MATH917 and every MATH918, the expression MATH919 is strictly positive.

```
Then , for every MATH917 and every MATH918 , the expression MATH919 is strictly positive .
```

**s459** · `proof#71` · definition · 8 词元 ⚠ list_syntax  

> We denote the given function by MATH920.

```
We denote the given function by MATH920 .
```

**s460** · `proof#71` · assertion · 28 词元 ⚠ list_syntax  

> For fixed MATH921, the expression MATH922 defines a concave quadratic with top-order coefficient MATH923, so it is minimized at one of the boundary values MATH924.

```
For fixed MATH921 , the expression MATH922 defines a concave quadratic with top-order coefficient MATH923 , so it is minimized at one of the boundary values MATH924 .
```

**s461** · `proof#71` · assertion · 21 词元 ⚠ list_syntax、relation_chain  

> Moreover, every term of MATH925 that depends on MATH926 is strictly increasing in MATH927, so MATH928 and MATH929.

```
Moreover , every term of MATH925 that depends on MATH926 is strictly increasing in MATH927 , so MATH928 and MATH929 .
```

**s462** · `proof#71` · assertion · 36 词元 ⚠ constraint_from_trigger  

> We recall the bounds MATH930 and MATH931 for MATH932, as well as MATH933 for MATH934, due to items \hyperref[lemma:properties-II]{MATH935, MATH936} of Lemma REF165.

```
We recall the bounds MATH930 and MATH931 for MATH932 , as well as MATH933 for MATH934 , due to items \ hyperref [ lemma : properties-II ] { MATH935 , MATH936 } of Lemma REF165 .
```

**s463** · `proof#71` · assertion · 13 词元 ⚠ piecewise、relation_chain  

> Therefore, it suffices to prove the positivity of the functions MATH937.

```
Therefore , it suffices to prove the positivity of the functions MATH937 .
```

**s464** · `proof#71` · assertion · 13 词元  

> We now consider two cases, depending on whether MATH938 or MATH939.

```
We now consider two cases , depending on whether MATH938 or MATH939 .
```

**s465** · `proof#71` · assertion · 13 词元  

> For this, it is simpler to work with the variable MATH940.

```
For this , it is simpler to work with the variable MATH940 .
```

**s466** · `proof#71` · assertion · 13 词元 ⚠ constraint_from_trigger  

> Notice that MATH941, hence MATH942 for MATH943 and MATH944 for MATH945.

```
Notice that MATH941 , hence MATH942 for MATH943 and MATH944 for MATH945 .
```

**s467** · `proof#71` · assertion · 22 词元  

> In each situation, we will express MATH946 as a quadratic function of MATH947, writing MATH948 and MATH949 and MATH950.

```
In each situation , we will express MATH946 as a quadratic function of MATH947 , writing MATH948 and MATH949 and MATH950 .
```

**s468** · `proof#71` · assertion · 17 词元 ⚠ constraint_from_trigger  

> We will prove that the expression REF166 remains positive for MATH951, for each fixed MATH952.

```
We will prove that the expression REF166 remains positive for MATH951 , for each fixed MATH952 .
```

**s469** · `proof#71` · assertion · 13 词元 ⚠ relation_chain  

> In each case, we will use the quadratic lower bound MATH953.

```
In each case , we will use the quadratic lower bound MATH953 .
```

**s470** · `proof#71` · assertion · 21 词元  

> In particular, this implies that MATH954 whenever we can produce some MATH955 such that MATH956 and MATH957 and MATH958.

```
In particular , this implies that MATH954 whenever we can produce some MATH955 such that MATH956 and MATH957 and MATH958 .
```

**s471** · `proof#71` · assertion · 5 词元  

> Case 1: MATH959.

```
Case 1 : MATH959 .
```

**s472** · `proof#71` · assertion · 8 词元  

> In this case, MATH960 and MATH961.

```
In this case , MATH960 and MATH961 .
```

**s473** · `proof#71` · assertion · 4 词元  

> Moreover, MATH962.

```
Moreover , MATH962 .
```

**s474** · `proof#71` · assertion · 12 词元 ⚠ relation_chain  

> We obtain the coefficients MATH963 and MATH964 and MATH965 and MATH966.

```
We obtain the coefficients MATH963 and MATH964 and MATH965 and MATH966 .
```

**s475** · `proof#71` · assertion · 11 词元 ⚠ constraint_from_trigger  

> For MATH967, we establish the bound REF167 with MATH968.

```
For MATH967 , we establish the bound REF167 with MATH968 .
```

**s476** · `proof#71` · assertion · 9 词元 ⚠ constraint_from_trigger、relation_chain  

> To see this, for MATH969, MATH970.

```
To see this , for MATH969 , MATH970 .
```

**s477** · `proof#71` · assertion · 16 词元 ⚠ relation_chain  

> Indeed, the first quadratic has discriminant MATH971, while the second one has MATH972.

```
Indeed , the first quadratic has discriminant MATH971 , while the second one has MATH972 .
```

**s478** · `proof#71` · assertion · 11 词元 ⚠ constraint_from_trigger  

> For MATH973, we establish the bound REF168 with MATH974.

```
For MATH973 , we establish the bound REF168 with MATH974 .
```

**s479** · `proof#71` · assertion · 9 词元 ⚠ constraint_from_trigger、relation_chain  

> To see this, for MATH975, MATH976.

```
To see this , for MATH975 , MATH976 .
```

**s480** · `proof#71` · assertion · 10 词元  

> Indeed, the quadratics have discriminants MATH977 and MATH978.

```
Indeed , the quadratics have discriminants MATH977 and MATH978 .
```

**s481** · `proof#71` · assertion · 8 词元  

> Thus, MATH979 and MATH980 as claimed.

```
Thus , MATH979 and MATH980 as claimed .
```

**s482** · `proof#71` · assertion · 5 词元  

> Case 2: MATH981.

```
Case 2 : MATH981 .
```

**s483** · `proof#71` · assertion · 8 词元  

> In this case, MATH982 and MATH983.

```
In this case , MATH982 and MATH983 .
```

**s484** · `proof#71` · assertion · 4 词元  

> Moreover, MATH984.

```
Moreover , MATH984 .
```

**s485** · `proof#71` · assertion · 11 词元 ⚠ relation_chain  

> We obtain the coefficients MATH985 and MATH986 and MATH987 and MATH988

```
We obtain the coefficients MATH985 and MATH986 and MATH987 and MATH988
```

**s486** · `proof#71` · assertion · 14 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH989, we obtain the bound REF169 with MATH990, using MATH991.

```
For MATH989 , we obtain the bound REF169 with MATH990 , using MATH991 .
```

**s487** · `proof#71` · assertion · 10 词元 ⚠ relation_chain  

> Indeed, the quadratics have discriminants MATH992 and MATH993.

```
Indeed , the quadratics have discriminants MATH992 and MATH993 .
```

**s488** · `proof#71` · assertion · 13 词元 ⚠ constraint_from_trigger  

> Finally, for MATH994, we establish the bound REF170 with MATH995.

```
Finally , for MATH994 , we establish the bound REF170 with MATH995 .
```

**s489** · `proof#71` · assertion · 8 词元 ⚠ relation_chain  

> To see this, we compute MATH996.

```
To see this , we compute MATH996 .
```

**s490** · `proof#71` · assertion · 10 词元  

> The quadratics have negative discriminants, MATH997 and MATH998.

```
The quadratics have negative discriminants , MATH997 and MATH998 .
```

**s491** · `proof#71` · assertion · 6 词元  

> Therefore, MATH999 and MATH1000.

```
Therefore , MATH999 and MATH1000 .
```

**s492** · `proof#71` · assertion · 7 词元 ⚠ constraint_from_trigger  

> This completes the proof for MATH1001.

```
This completes the proof for MATH1001 .
```

**s493** · `proof#71` · assertion · 5 词元  

> Case 3: MATH1002.

```
Case 3 : MATH1002 .
```

**s494** · `proof#71` · assertion · 10 词元  

> Finally, in this case, MATH1003 and MATH1004.

```
Finally , in this case , MATH1003 and MATH1004 .
```

**s495** · `proof#71` · assertion · 6 词元 ⚠ relation_chain  

> We obtain the coefficients MATH1005.

```
We obtain the coefficients MATH1005 .
```

**s496** · `proof#71` · assertion · 6 词元 ⚠ relation_chain  

> Here, MATH1006 and MATH1007.

```
Here , MATH1006 and MATH1007 .
```

**s497** · `proof#71` · assertion · 15 词元  

> Moreover, the coefficient of MATH1008 in MATH1009 is positive, due to MATH1010.

```
Moreover , the coefficient of MATH1008 in MATH1009 is positive , due to MATH1010 .
```

**s498** · `proof#71` · assertion · 17 词元 ⚠ relation_chain  

> Thus, we can discard terms with clear signs to find MATH1011 and MATH1012 and MATH1013.

```
Thus , we can discard terms with clear signs to find MATH1011 and MATH1012 and MATH1013 .
```

**s499** · `proof#71` · assertion · 19 词元 ⚠ constraint_from_trigger、relation_chain  

> Consequently, for MATH1014, we use the lower bound REF171 and REF172 to obtain the estimate MATH1015.

```
Consequently , for MATH1014 , we use the lower bound REF171 and REF172 to obtain the estimate MATH1015 .
```

**s500** · `proof#71` · assertion · 8 词元 ⚠ constraint_from_trigger  

> The final expression is positive for MATH1016.

```
The final expression is positive for MATH1016 .
```

**s501** · `proof#71` · assertion · 15 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH1017, we use the slightly sharper estimates MATH1018 and MATH1019 and MATH1020.

```
For MATH1017 , we use the slightly sharper estimates MATH1018 and MATH1019 and MATH1020 .
```

**s502** · `proof#71` · assertion · 10 词元 ⚠ constraint_from_trigger、relation_chain  

> Thus, for MATH1021, we arrive at MATH1022.

```
Thus , for MATH1021 , we arrive at MATH1022 .
```

**s503** · `proof#71` · assertion · 7 词元  

> The analysis of MATH1023 is similar.

```
The analysis of MATH1023 is similar .
```

**s504** · `proof#71` · assertion · 12 词元 ⚠ relation_chain  

> We first treat the case MATH1024, using the bound MATH1025.

```
We first treat the case MATH1024 , using the bound MATH1025 .
```

**s505** · `proof#71` · assertion · 18 词元 ⚠ relation_chain  

> The coefficient of MATH1026 in MATH1027 is positive, while MATH1028 is negative, due to MATH1029.

```
The coefficient of MATH1026 in MATH1027 is positive , while MATH1028 is negative , due to MATH1029 .
```

**s506** · `proof#71` · assertion · 10 词元 ⚠ relation_chain  

> Thus, we again obtain MATH1030, while MATH1031.

```
Thus , we again obtain MATH1030 , while MATH1031 .
```

**s507** · `proof#71` · assertion · 23 词元 ⚠ relation_chain  

> Moreover, we use the bounds MATH1032 and MATH1033 to control the negative terms of MATH1034 as MATH1035 and MATH1036 and MATH1037.

```
Moreover , we use the bounds MATH1032 and MATH1033 to control the negative terms of MATH1034 as MATH1035 and MATH1036 and MATH1037 .
```

**s508** · `proof#71` · assertion · 18 词元 ⚠ relation_chain  

> Finally, we can discard the positive term MATH1038 from the expression for MATH1039 to obtain MATH1040.

```
Finally , we can discard the positive term MATH1038 from the expression for MATH1039 to obtain MATH1040 .
```

**s509** · `proof#71` · assertion · 9 词元 ⚠ relation_chain  

> Combining these bounds, we arrive at MATH1041.

```
Combining these bounds , we arrive at MATH1041 .
```

**s510** · `proof#71` · assertion · 23 词元 ⚠ relation_chain  

> In the remaining case MATH1042, we use the above computations and the bound MATH1043 to compute MATH1044 and MATH1045 and MATH1046.

```
In the remaining case MATH1042 , we use the above computations and the bound MATH1043 to compute MATH1044 and MATH1045 and MATH1046 .
```

**s511** · `proof#71` · assertion · 4 词元 ⚠ relation_chain  

> Hence, MATH1047.

```
Hence , MATH1047 .
```

**s512** · `proof#71` · assertion · 12 词元 ⚠ constraint_from_trigger  

> To summarize, we have proved that MATH1048 for every MATH1049.

```
To summarize , we have proved that MATH1048 for every MATH1049 .
```

**s513** · `proof#71` · assertion · 8 词元  

> This completes the proof of our assertion.

```
This completes the proof of our assertion .
```

**s514** · `prose#72` · assertion · 25 词元  

> To establish the transversal invariance of the family MATH1050, we first record a consequence of Lemmas A.2 and A.6 of REF173.

```
To establish the transversal invariance of the family MATH1050 , we first record a consequence of Lemmas A. 2 and A. 6 of REF173 .
```

**s515** · `lemma:weakly-two-positive` · definition · 10 词元  

> Let MATH1051 be a weakly two-positive symmetric bilinear form.

```
Let MATH1051 be a weakly two-positive symmetric bilinear form .
```

**s516** · `lemma:weakly-two-positive` · assertion · 4 词元  

> Then, MATH1052.

```
Then , MATH1052 .
```

**s517** · `proof#74` · assertion · 17 词元  

> Because MATH1053 is weakly two-positive, REF174*{Lemma A.2} shows that MATH1054.

```
Because MATH1053 is weakly two-positive , REF174 * { Lemma A. 2 } shows that MATH1054 .
```

**s518** · `proof#74` · assertion · 12 词元  

> Therefore, REF175*{Lemma A.6} implies that MATH1055

```
Therefore , REF175 * { Lemma A. 6 } implies that MATH1055
```

**s519** · `proof#74` · assertion · 13 词元  

> For the operator MATH1056, the notation of Section REF176 produces MATH1057.

```
For the operator MATH1056 , the notation of Section REF176 produces MATH1057 .
```

**s520** · `proof#74` · assertion · 9 词元 ⚠ binder_operator、relation_chain  

> Combining these terms, we arrive at MATH1058.

```
Combining these terms , we arrive at MATH1058 .
```

**s521** · `proof#74` · assertion · 9 词元  

> The asserted inequality follows from combining these bounds.

```
The asserted inequality follows from combining these bounds .
```

**s522** · `prop:trans-inv-fam-2` · assertion · 17 词元 ⚠ constraint_from_trigger、relation_chain  

> For every MATH1059 and MATH1060, the family MATH1061 is transversally invariant under the Hamilton ODE.

```
For every MATH1059 and MATH1060 , the family MATH1061 is transversally invariant under the Hamilton ODE .
```

**s523** · `proof#76` · assertion · 20 词元  

> Since MATH1062, it suffices to prove the the cone MATH1063 is transversally invariant under the modified ODE MATH1064.

```
Since MATH1062 , it suffices to prove the the cone MATH1063 is transversally invariant under the modified ODE MATH1064 .
```

**s524** · `proof#76` · assertion · 21 词元 ⚠ constraint_from_trigger  

> Namely, we show that for MATH1065, the vector MATH1066 lies in the interior of the tangent cone MATH1067.

```
Namely , we show that for MATH1065 , the vector MATH1066 lies in the interior of the tangent cone MATH1067 .
```

**s525** · `proof#76` · assertion · 28 词元  

> By Proposition REF177, the family MATH1068 is transversally invariant under the Hamilton ODE, so it remains to examine the face MATH1069 of the cone MATH1070.

```
By Proposition REF177 , the family MATH1068 is transversally invariant under the Hamilton ODE , so it remains to examine the face MATH1069 of the cone MATH1070 .
```

**s526** · `proof#76` · assertion · 19 词元 ⚠ list_syntax  

> We claim that whenever MATH1071 satisfies MATH1072 for an orthonormal four-frame MATH1073 and some MATH1074, then MATH1075.

```
We claim that whenever MATH1071 satisfies MATH1072 for an orthonormal four-frame MATH1073 and some MATH1074 , then MATH1075 .
```

**s527** · `proof#76` · assertion · 28 词元  

> In what follows, we set MATH1076 By Proposition REF178, we have MATH1077 for every four-frame MATH1078 and every MATH1079, with MATH1080 defined in REF179.

```
In what follows , we set MATH1076 By Proposition REF178 , we have MATH1077 for every four-frame MATH1078 and every MATH1079 , with MATH1080 defined in REF179 .
```

**s528** · `proof#76` · assertion · 7 词元 ⚠ relation_chain  

> Hence, our MATH1081 has MATH1082.

```
Hence , our MATH1081 has MATH1082 .
```

**s529** · `proof#76` · assertion · 13 词元  

> In particular, MATH1083 is an interior minimum of the map MATH1084.

```
In particular , MATH1083 is an interior minimum of the map MATH1084 .
```

**s530** · `proof#76` · assertion · 24 词元  

> This allows us apply REF180*{Proposition A.8}, where we take MATH1085 to be the symmetric bilinear form MATH1086.

```
This allows us apply REF180 * { Proposition A. 8 } , where we take MATH1085 to be the symmetric bilinear form MATH1086 .
```

**s531** · `proof#76` · assertion · 21 词元 ⚠ mark_dropped  

> In our notation, this result implies that MATH1087 and MATH1088 for this particular orthonormal four-frame and this particular MATH1089.

```
In our notation , this result implies that MATH1087 and MATH1088 for this particular orthonormal four-frame and this particular MATH1089 .
```

**s532** · `proof#76` · assertion · 24 词元  

> The operator MATH1090 evolves by the ODE MATH1091, so we compute the derivative as MATH1092 following REF181*{Theorem 4.6}.

```
The operator MATH1090 evolves by the ODE MATH1091 , so we compute the derivative as MATH1092 following REF181 * { Theorem 4.6 } .
```

**s533** · `proof#76` · assertion · 9 词元 ⚠ relation_chain  

> We now use the expressions MATH1093 and MATH1094.

```
We now use the expressions MATH1093 and MATH1094 .
```

**s534** · `proof#76` · assertion · 12 词元  

> Substituting these terms into the computation of MATH1095, we obtain MATH1096

```
Substituting these terms into the computation of MATH1095 , we obtain MATH1096
```

**s535** · `proof#76` · assertion · 11 词元  

> Here, we collected the terms MATH1097 according to REF182.

```
Here , we collected the terms MATH1097 according to REF182 .
```

**s536** · `proof#76` · assertion · 36 词元  

> In the next step, we expand the second line of the above expression in terms of MATH1098, recalling from REF183 the coefficient MATH1099 that appears in the expansion of MATH1100 given in REF184.

```
In the next step , we expand the second line of the above expression in terms of MATH1098 , recalling from REF183 the coefficient MATH1099 that appears in the expansion of MATH1100 given in REF184 .
```

**s537** · `proof#76` · assertion · 19 词元 ⚠ relation_chain  

> Using the expression REF185 and MATH1101, we can bound the two relevant components of MATH1102 by MATH1103.

```
Using the expression REF185 and MATH1101 , we can bound the two relevant components of MATH1102 by MATH1103 .
```

**s538** · `proof#76` · assertion · 15 词元  

> In the last step, we wrote MATH1104 and discarded the non-negative terms MATH1105.

```
In the last step , we wrote MATH1104 and discarded the non-negative terms MATH1105 .
```

**s539** · `proof#76` · assertion · 16 词元  

> Likewise, using the expression REF186 for MATH1106 and writing MATH1107, we obtain MATH1108.

```
Likewise , using the expression REF186 for MATH1106 and writing MATH1107 , we obtain MATH1108 .
```

**s540** · `proof#76` · assertion · 29 词元 ⚠ relation_chain  

> On the other hand, because MATH1109 is weakly two-positive, by Lemma \hyperref[lemma:properties-II]{REF187 MATH1110}, we find MATH1111.

```
On the other hand , because MATH1109 is weakly two-positive , by Lemma \ hyperref [ lemma : properties-II ] { REF187 MATH1110 } , we find MATH1111 .
```

**s541** · `proof#76` · assertion · 17 词元  

> Moreover, we can apply Lemma REF188 for the weakly two-positive form MATH1112 to bound MATH1113.

```
Moreover , we can apply Lemma REF188 for the weakly two-positive form MATH1112 to bound MATH1113 .
```

**s542** · `proof#76` · assertion · 28 词元  

> We now estimate MATH1114 by applying MATH1115 to the both sides of REF189 and using the expressions REF190, REF191 and REF192 to estimate the right-hand side.

```
We now estimate MATH1114 by applying MATH1115 to the both sides of REF189 and using the expressions REF190 , REF191 and REF192 to estimate the right-hand side .
```

**s543** · `proof#76` · assertion · 11 词元  

> Furthermore, we discard the non-negative terms MATH1116 and MATH1117.

```
Furthermore , we discard the non-negative terms MATH1116 and MATH1117 .
```

**s544** · `proof#76` · assertion · 6 词元  

> Thus, we obtain MATH1118.

```
Thus , we obtain MATH1118 .
```

**s545** · `proof#76` · assertion · 13 词元  

> Here, we expanded the expression of REF193 in the form MATH1119.

```
Here , we expanded the expression of REF193 in the form MATH1119 .
```

**s546** · `proof#76` · assertion · 19 词元  

> In particular, the positive contribution MATH1120 from the expression REF194 precisely cancels the negative contribution from MATH1121.

```
In particular , the positive contribution MATH1120 from the expression REF194 precisely cancels the negative contribution from MATH1121 .
```

**s547** · `proof#76` · assertion · 11 词元  

> In the next step, we use the expansion MATH1122.

```
In the next step , we use the expansion MATH1122 .
```

**s548** · `proof#76` · assertion · 10 词元 ⚠ binder_operator  

> Adding MATH1123 and discarding MATH1124, we obtain MATH1125.

```
Adding MATH1123 and discarding MATH1124 , we obtain MATH1125 .
```

**s549** · `proof#76` · assertion · 33 词元  

> Recall from REF195 and Lemma \hyperref[lemma:properties-II]{REF196 MATH1126} that MATH1127 and MATH1128, so MATH1129 and the coefficient of the right-hand side is non-negative.

```
Recall from REF195 and Lemma \ hyperref [ lemma : properties-II ] { REF196 MATH1126 } that MATH1127 and MATH1128 , so MATH1129 and the coefficient of the right-hand side is non-negative .
```

**s550** · `proof#76` · assertion · 9 词元 ⚠ relation_chain  

> Hence, by the Cauchy-Schwarz inequality, MATH1130.

```
Hence , by the Cauchy-Schwarz inequality , MATH1130 .
```

**s551** · `proof#76` · definition · 9 词元 ⚠ binder_operator  

> Let us write MATH1131, so that MATH1132.

```
Let us write MATH1131 , so that MATH1132 .
```

**s552** · `proof#76` · assertion · 20 词元 ⚠ binder_operator、relation_chain  

> Because MATH1133 is weakly two-positive, we have MATH1134; by the same token, MATH1135 implies that MATH1136.

```
Because MATH1133 is weakly two-positive , we have MATH1134 ; by the same token , MATH1135 implies that MATH1136 .
```

**s553** · `proof#76` · assertion · 10 词元 ⚠ binder_operator  

> Using this bound in REF197, we obtain MATH1137.

```
Using this bound in REF197 , we obtain MATH1137 .
```

**s554** · `proof#76` · assertion · 18 词元 ⚠ big_delimiter、binder_operator、hyphen_affix  

> Next, we recall an elementary covariance inequality: for MATH1138-vectors MATH1139, it holds that MATH1140.

```
Next , we recall an elementary covariance inequality : for MATH1138-vectors MATH1139 , it holds that MATH1140 .
```

**s555** · `proof#76` · assertion · 11 词元 ⚠ hyphen_affix  

> We apply this inequality to the MATH1141-vectors MATH1142 and MATH1143.

```
We apply this inequality to the MATH1141-vectors MATH1142 and MATH1143 .
```

**s556** · `proof#76` · assertion · 6 词元 ⚠ binder_operator  

> This produces the bound MATH1144.

```
This produces the bound MATH1144 .
```

**s557** · `proof#76` · assertion · 8 词元 ⚠ binder_operator  

> Setting MATH1145, we therefore obtain MATH1146.

```
Setting MATH1145 , we therefore obtain MATH1146 .
```

**s558** · `proof#76` · assertion · 5 词元 ⚠ binder_operator  

> This implies that MATH1147.

```
This implies that MATH1147 .
```

**s559** · `proof#76` · assertion · 12 词元  

> Next, we complete the square in MATH1148 to obtain MATH1149.

```
Next , we complete the square in MATH1148 to obtain MATH1149 .
```

**s560** · `proof#76` · assertion · 18 词元 ⚠ relation_chain  

> To abbreviate the ensuing computations, it is convenient to define MATH1150 and collect terms using MATH1151.

```
To abbreviate the ensuing computations , it is convenient to define MATH1150 and collect terms using MATH1151 .
```

**s561** · `proof#76` · assertion · 10 词元 ⚠ big_delimiter、binder_operator  

> Consequently, the previous bounds can be summarized as MATH1152

```
Consequently , the previous bounds can be summarized as MATH1152
```

**s562** · `proof#76` · assertion · 22 词元  

> In the next step, we will combine these terms to estimate the right-hand side of the evolution MATH1153 from REF198.

```
In the next step , we will combine these terms to estimate the right-hand side of the evolution MATH1153 from REF198 .
```

**s563** · `proof#76` · assertion · 6 词元  

> We sum the inequalities MATH1154.

```
We sum the inequalities MATH1154 .
```

**s564** · `proof#76` · assertion · 7 词元  

> Here, we recall that MATH1155.

```
Here , we recall that MATH1155 .
```

**s565** · `proof#76` · assertion · 25 词元  

> We observe the cancellations between terms on the left-hand side of this inequality, using MATH1156, which produce the expression REF199 for MATH1157.

```
We observe the cancellations between terms on the left-hand side of this inequality , using MATH1156 , which produce the expression REF199 for MATH1157 .
```

**s566** · `proof#76` · assertion · 17 词元  

> Thus, after assembling these estimates in REF200 and dividing by MATH1158, we obtain MATH1159.

```
Thus , after assembling these estimates in REF200 and dividing by MATH1158 , we obtain MATH1159 .
```

**s567** · `proof#76` · assertion · 10 词元  

> In Proposition REF201, we proved the bound MATH1160.

```
In Proposition REF201 , we proved the bound MATH1160 .
```

**s568** · `proof#76` · assertion · 3 词元 ⚠ big_delimiter、relation_chain  

> Consequently, MATH1161

```
Consequently , MATH1161
```

**s569** · `proof#76` · assertion · 15 词元 ⚠ relation_chain  

> Here, we used the fact that the function MATH1162 is increasing in MATH1163.

```
Here , we used the fact that the function MATH1162 is increasing in MATH1163 .
```

**s570** · `proof#76` · assertion · 10 词元 ⚠ relation_chain  

> Thus, MATH1164 and MATH1165 upon applying Lemma REF202.

```
Thus , MATH1164 and MATH1165 upon applying Lemma REF202 .
```

**s571** · `proof#76` · assertion · 23 词元  

> Finally, since MATH1166, Lemma REF203 shows that the right-hand side of the final lower bound for MATH1167 is strictly positive.

```
Finally , since MATH1166 , Lemma REF203 shows that the right-hand side of the final lower bound for MATH1167 is strictly positive .
```

**s572** · `proof#76` · assertion · 15 词元  

> Therefore, the family MATH1168 is transversally invariant under Hamilton's ODE as claimed.

```
Therefore , the family MATH1168 is transversally invariant under Hamilton 's ODE as claimed .
```

### 9. Connecting the two families of cones

81 句，1180 词元。

**s573** · `prose#78` · assertion · 17 词元  

> We finally prove that the two families MATH1169 and MATH1170 can be joined at their endpoints.

```
We finally prove that the two families MATH1169 and MATH1170 can be joined at their endpoints .
```

**s574** · `prose#78` · assertion · 12 词元  

> Since MATH1171 by definition, it suffices to prove that MATH1172.

```
Since MATH1171 by definition , it suffices to prove that MATH1172 .
```

**s575** · `prose#78` · assertion · 23 词元  

> This property amounts to MATH1173 for every algebraic curvature operator MATH1174 with MATH1175, every orthonormal four-frame MATH1176, and every MATH1177.

```
This property amounts to MATH1173 for every algebraic curvature operator MATH1174 with MATH1175 , every orthonormal four-frame MATH1176 , and every MATH1177 .
```

**s576** · `prose#79` · assertion · 15 词元 ⚠ relation_chain  

> We consider the operator MATH1178, which satisfies REF204 and has MATH1179 and MATH1180.

```
We consider the operator MATH1178 , which satisfies REF204 and has MATH1179 and MATH1180 .
```

**s577** · `prose#79` · assertion · 24 词元  

> Also, MATH1181 and MATH1182 have the same Weyl tensor, while their traceless Ricci tensors and scalar curvatures are related by REF205.

```
Also , MATH1181 and MATH1182 have the same Weyl tensor , while their traceless Ricci tensors and scalar curvatures are related by REF205 .
```

**s578** · `prose#79` · assertion · 4 词元 ⚠ relation_chain  

> Hence, MATH1183.

```
Hence , MATH1183 .
```

**s579** · `prose#79` · assertion · 26 词元  

> The verification of the condition MATH1184 for connecting the two cones relies on a precise weighting of the various PIC inequalities for the tensor MATH1185.

```
The verification of the condition MATH1184 for connecting the two cones relies on a precise weighting of the various PIC inequalities for the tensor MATH1185 .
```

**s580** · `prose#79` · assertion · 26 词元  

> To describe these, we use the parameters of the second family, introduced in REF206, and consider the auxiliary constants MATH1186 and MATH1187.

```
To describe these , we use the parameters of the second family , introduced in REF206 , and consider the auxiliary constants MATH1186 and MATH1187 .
```

**s581** · `prose#79` · assertion · 9 词元 ⚠ relation_chain  

> Substituting our definitions, we directly obtain MATH1188.

```
Substituting our definitions , we directly obtain MATH1188 .
```

**s582** · `prose#79` · assertion · 9 词元 ⚠ constraint_from_trigger、relation_chain  

> Moreover, for MATH1189, we obtain MATH1190.

```
Moreover , for MATH1189 , we obtain MATH1190 .
```

**s583** · `prose#79` · assertion · 13 词元  

> The constants REF207 family MATH1191 are designed to satisfy MATH1192 and MATH1193.

```
The constants REF207 family MATH1191 are designed to satisfy MATH1192 and MATH1193 .
```

**s584** · `prose#79` · assertion · 17 词元  

> We will prove a lower bound for a tensor combination obtained when joining the two cones.

```
We will prove a lower bound for a tensor combination obtained when joining the two cones .
```

**s585** · `prop:joining-lower-bound` · assertion · 9 词元 ⚠ constraint_from_trigger  

> For MATH1194, we define the expression MATH1195.

```
For MATH1194 , we define the expression MATH1195 .
```

**s586** · `prop:joining-lower-bound` · assertion · 14 词元  

> Moreover, we define dimensional constants MATH1196 by MATH1197 and MATH1198 and MATH1199.

```
Moreover , we define dimensional constants MATH1196 by MATH1197 and MATH1198 and MATH1199 .
```

**s587** · `prop:joining-lower-bound` · assertion · 9 词元  

> Then, every algebraic operator MATH1200 satisfies MATH1201.

```
Then , every algebraic operator MATH1200 satisfies MATH1201 .
```

**s588** · `step:pic-n=5` · assertion · 15 词元  

> We prove the bound separately in the cases MATH1202, MATH1203, and MATH1204.

```
We prove the bound separately in the cases MATH1202 , MATH1203 , and MATH1204 .
```

**s589** · `step:pic-n=5` · assertion · 33 词元 ⚠ binder_operator、relation_chain、unknown_cmd  

> For this, we take the average of the PIC inequalities under sign reversal over four-frames as in REF208, and then average over the indices indicated below, to obtain MATH1205.

```
For this , we take the average of the PIC inequalities under sign reversal over four-frames as in REF208 , and then average over the indices indicated below , to obtain MATH1205 .
```

**s590** · `step:pic-n=5` · assertion · 32 词元 ⚠ constraint_from_trigger、list_syntax  

> Finally, for MATH1206, we can also restrict the PIC inequalities to MATH1207 with non-negative scalar curvature, as in Lemma REF209 and REF210*{Lemma A.4}.

```
Finally , for MATH1206 , we can also restrict the PIC inequalities to MATH1207 with non-negative scalar curvature , as in Lemma REF209 and REF210 * { Lemma A. 4 } .
```

**s591** · `step:pic-n=5` · assertion · 13 词元 ⚠ binder_operator、constraint_from_trigger  

> Thus, for MATH1208, we in fact have MATH1209 and MATH1210.

```
Thus , for MATH1208 , we in fact have MATH1209 and MATH1210 .
```

**s592** · `step:pic-n=5` · assertion · 10 词元  

> For brevity, we denote MATH1211 in what follows.

```
For brevity , we denote MATH1211 in what follows .
```

**s593** · `step:pic-n=5` · assertion · 4 词元  

> The case MATH1212.

```
The case MATH1212 .
```

**s594** · `step:pic-n=5` · assertion · 10 词元 ⚠ binder_operator  

> For a tensor MATH1213, we define the expression MATH1214

```
For a tensor MATH1213 , we define the expression MATH1214
```

**s595** · `step:pic-n=5` · assertion · 16 词元  

> We notice from REF211 that the constants MATH1215 satisfy MATH1216, so MATH1217 produces MATH1218.

```
We notice from REF211 that the constants MATH1215 satisfy MATH1216 , so MATH1217 produces MATH1218 .
```

**s596** · `step:pic-n=5` · assertion · 28 词元 ⚠ constraint_from_trigger  

> Because MATH1219, we can decompose MATH1220 inside MATH1221, where MATH1222 and MATH1223 are as in Definition REF212 and need not satisfy the first Bianchi identity.

```
Because MATH1219 , we can decompose MATH1220 inside MATH1221 , where MATH1222 and MATH1223 are as in Definition REF212 and need not satisfy the first Bianchi identity .
```

**s597** · `step:pic-n=5` · assertion · 20 词元 ⚠ binder_operator、hyphen_affix  

> Moreover, at MATH1224, the condition REF213 assumes the form MATH1225 for all MATH1226 in an orthonormal MATH1227-frame.

```
Moreover , at MATH1224 , the condition REF213 assumes the form MATH1225 for all MATH1226 in an orthonormal MATH1227-frame .
```

**s598** · `step:pic-n=5` · assertion · 10 词元 ⚠ binder_operator、relation_chain  

> Using the Cauchy-Schwarz inequality and REF214, we obtain MATH1228

```
Using the Cauchy-Schwarz inequality and REF214 , we obtain MATH1228
```

**s599** · `step:pic-n=5` · assertion · 15 词元 ⚠ binder_operator、relation_chain  

> Consequently, we can apply the decomposition REF215 and use MATH1229 to obtain MATH1230.

```
Consequently , we can apply the decomposition REF215 and use MATH1229 to obtain MATH1230 .
```

**s600** · `step:pic-n=5` · assertion · 26 词元  

> In the last step, we used the inequality REF216 to estimate the first term, and discarded the remaining non-negative terms due to MATH1231.

```
In the last step , we used the inequality REF216 to estimate the first term , and discarded the remaining non-negative terms due to MATH1231 .
```

**s601** · `step:pic-n=5` · assertion · 5 词元 ⚠ relation_chain  

> We therefore obtain MATH1232.

```
We therefore obtain MATH1232 .
```

**s602** · `step:pic-n=5` · assertion · 8 词元  

> This inequality shows that MATH1233 as claimed.

```
This inequality shows that MATH1233 as claimed .
```

**s603** · `step:pic-n=5` · assertion · 4 词元  

> The case MATH1234.

```
The case MATH1234 .
```

**s604** · `step:pic-n=5` · assertion · 14 词元  

> The constants MATH1235 given in REF217 satisfy MATH1236 and MATH1237, so MATH1238.

```
The constants MATH1235 given in REF217 satisfy MATH1236 and MATH1237 , so MATH1238 .
```

**s605** · `step:pic-n=5` · assertion · 10 词元 ⚠ relation_chain  

> We observe the non-negative combination of PIC inequalities MATH1239.

```
We observe the non-negative combination of PIC inequalities MATH1239 .
```

**s606** · `step:pic-n=5` · assertion · 6 词元 ⚠ relation_chain  

> Therefore, MATH1240 as claimed.

```
Therefore , MATH1240 as claimed .
```

**s607** · `step:pic-n=5` · assertion · 4 词元  

> The case MATH1241.

```
The case MATH1241 .
```

**s608** · `step:pic-n=5` · assertion · 12 词元 ⚠ constraint_from_trigger  

> Finally, for MATH1242, we have MATH1243, hence MATH1244.

```
Finally , for MATH1242 , we have MATH1243 , hence MATH1244 .
```

**s609** · `step:pic-n=5` · assertion · 9 词元 ⚠ constraint_from_trigger  

> Since MATH1245 for MATH1246, we have MATH1247.

```
Since MATH1245 for MATH1246 , we have MATH1247 .
```

**s610** · `step:pic-n=5` · assertion · 16 词元 ⚠ relation_chain  

> Thus, for MATH1248, we can use the non-negative combination of PIC inequalities MATH1249.

```
Thus , for MATH1248 , we can use the non-negative combination of PIC inequalities MATH1249 .
```

**s611** · `step:pic-n=5` · assertion · 13 词元 ⚠ constraint_from_trigger  

> For MATH1250, it holds that MATH1251, so we have MATH1252.

```
For MATH1250 , it holds that MATH1251 , so we have MATH1252 .
```

**s612** · `step:pic-n=5` · assertion · 8 词元 ⚠ relation_chain  

> In this case, we use MATH1253.

```
In this case , we use MATH1253 .
```

**s613** · `step:pic-n=5` · assertion · 17 词元 ⚠ hyphen_affix  

> On the other hand, Lemma REF218 shows that MATH1254 is weakly MATH1255-positive, because MATH1256.

```
On the other hand , Lemma REF218 shows that MATH1254 is weakly MATH1255-positive , because MATH1256 .
```

**s614** · `step:pic-n=5` · assertion · 4 词元 ⚠ relation_chain  

> Therefore, MATH1257.

```
Therefore , MATH1257 .
```

**s615** · `step:pic-n=5` · assertion · 8 词元  

> Thus, MATH1258, corresponding to MATH1259.

```
Thus , MATH1258 , corresponding to MATH1259 .
```

**s616** · `step:pic-n=5` · assertion · 8 词元  

> This completes the proof of our assertion.

```
This completes the proof of our assertion .
```

**s617** · `lemma:A-lambda-lower-bound` · assertion · 11 词元  

> For every algebraic operator MATH1260, it holds that MATH1261.

```
For every algebraic operator MATH1260 , it holds that MATH1261 .
```

**s618** · `proof#83` · assertion · 29 词元 ⚠ binder_operator、list_syntax  

> First, using the argument of REF219*{Lemma A.6}, the property MATH1262 implies that MATH1263 for every orthonormal four-frame MATH1264 and every MATH1265.

```
First , using the argument of REF219 * { Lemma A. 6 } , the property MATH1262 implies that MATH1263 for every orthonormal four-frame MATH1264 and every MATH1265 .
```

**s619** · `proof#83` · assertion · 20 词元  

> On the other hand, using the property MATH1266 with both orientations of the frame, we find MATH1267.

```
On the other hand , using the property MATH1266 with both orientations of the frame , we find MATH1267 .
```

**s620** · `proof#83` · assertion · 13 词元 ⚠ relation_chain  

> We use this inequality and rearrange terms inside MATH1268 to obtain MATH1269.

```
We use this inequality and rearrange terms inside MATH1268 to obtain MATH1269 .
```

**s621** · `proof#83` · assertion · 15 词元  

> In particular, this term is at least MATH1270, so it is non-negative.

```
In particular , this term is at least MATH1270 , so it is non-negative .
```

**s622** · `proof#83` · assertion · 4 词元  

> Therefore, MATH1271.

```
Therefore , MATH1271 .
```

**s623** · `proof#83` · assertion · 17 词元 ⚠ binder_operator  

> We now combine the inequalities REF220 and REF221 with weights MATH1272 and MATH1273 to obtain MATH1274.

```
We now combine the inequalities REF220 and REF221 with weights MATH1272 and MATH1273 to obtain MATH1274 .
```

**s624** · `proof#83` · assertion · 15 词元 ⚠ binder_operator  

> Finally, using the definition of MATH1275, we arrive at the identity MATH1276.

```
Finally , using the definition of MATH1275 , we arrive at the identity MATH1276 .
```

**s625** · `proof#83` · assertion · 14 词元  

> The desired lower bound for MATH1277 follows from substituting this expression into REF222.

```
The desired lower bound for MATH1277 follows from substituting this expression into REF222 .
```

**s626** · `prose#84` · assertion · 13 词元  

> We combine these observations to connect the two cones at their endpoints.

```
We combine these observations to connect the two cones at their endpoints .
```

**s627** · `prop:joining-conditions` · assertion · 12 词元 ⚠ constraint_from_trigger  

> For every MATH1278, the cones MATH1279 and MATH1280 satisfy MATH1281.

```
For every MATH1278 , the cones MATH1279 and MATH1280 satisfy MATH1281 .
```

**s628** · `proof#86` · assertion · 17 词元 ⚠ relation_chain  

> Applying the arguments within this section, we are reduced to showing that MATH1282 whenever MATH1283.

```
Applying the arguments within this section , we are reduced to showing that MATH1282 whenever MATH1283 .
```

**s629** · `proof#86` · assertion · 13 词元 ⚠ binder_operator、relation_chain  

> Using the relations REF223 and REF224, we compute MATH1284 as MATH1285.

```
Using the relations REF223 and REF224 , we compute MATH1284 as MATH1285 .
```

**s630** · `proof#86` · assertion · 13 词元  

> In the second step, we substituted MATH1286 and MATH1287 from REF225.

```
In the second step , we substituted MATH1286 and MATH1287 from REF225 .
```

**s631** · `proof#86` · assertion · 34 词元  

> For a fixed algebraic curvature operator MATH1288, the right-hand side is an affine function of MATH1289, so we need only prove the non-negativity of the resulting expression for MATH1290 and MATH1291.

```
For a fixed algebraic curvature operator MATH1288 , the right-hand side is an affine function of MATH1289 , so we need only prove the non-negativity of the resulting expression for MATH1290 and MATH1291 .
```

**s632** · `proof#86` · assertion · 11 词元  

> We first show that this expression is non-negative for MATH1292.

```
We first show that this expression is non-negative for MATH1292 .
```

**s633** · `proof#86` · assertion · 15 词元 ⚠ binder_operator、relation_chain  

> Indeed, notice that the bound REF226 for MATH1293 implies that MATH1294 and MATH1295.

```
Indeed , notice that the bound REF226 for MATH1293 implies that MATH1294 and MATH1295 .
```

**s634** · `proof#86` · assertion · 38 词元 ⚠ constraint_from_trigger、relation_chain  

> Using the above expression and the bound from Lemma \hyperref[lemma:properties-II]{REF227 MATH1296}, we obtain MATH1297 and MATH1298 and MATH1299, since MATH1300 for MATH1301 and MATH1302 for MATH1303.

```
Using the above expression and the bound from Lemma \ hyperref [ lemma : properties-II ] { REF227 MATH1296 } , we obtain MATH1297 and MATH1298 and MATH1299 , since MATH1300 for MATH1301 and MATH1302 for MATH1303 .
```

**s635** · `proof#86` · assertion · 6 词元 ⚠ constraint_from_trigger  

> Thus, MATH1304 for MATH1305.

```
Thus , MATH1304 for MATH1305 .
```

**s636** · `proof#86` · assertion · 9 词元  

> Next, we turn to the case MATH1306.

```
Next , we turn to the case MATH1306 .
```

**s637** · `proof#86` · assertion · 9 词元  

> Our previous lower bound for MATH1307 becomes MATH1308.

```
Our previous lower bound for MATH1307 becomes MATH1308 .
```

**s638** · `proof#86` · assertion · 22 词元  

> By Proposition REF228, the first line is at least MATH1309, where the dimensional constant MATH1310 is defined in REF229.

```
By Proposition REF228 , the first line is at least MATH1309 , where the dimensional constant MATH1310 is defined in REF229 .
```

**s639** · `proof#86` · assertion · 17 词元  

> Then, the above inequality implies that MATH1311, where MATH1312 is the dimensional constant MATH1313.

```
Then , the above inequality implies that MATH1311 , where MATH1312 is the dimensional constant MATH1313 .
```

**s640** · `proof#86` · assertion · 12 词元  

> We compute this quantity using REF230, REF231, and REF232.

```
We compute this quantity using REF230 , REF231 , and REF232 .
```

**s641** · `proof#86` · assertion · 19 词元 ⚠ relation_chain  

> First, for MATH1314, we find MATH1315 and MATH1316 and MATH1317 and MATH1318 and MATH1319 and MATH1320.

```
First , for MATH1314 , we find MATH1315 and MATH1316 and MATH1317 and MATH1318 and MATH1319 and MATH1320 .
```

**s642** · `proof#86` · assertion · 11 词元 ⚠ constraint_from_trigger  

> Then, for MATH1321, the expression REF233 gives MATH1322.

```
Then , for MATH1321 , the expression REF233 gives MATH1322 .
```

**s643** · `proof#86` · assertion · 17 词元  

> Since MATH1323, we also have MATH1324, so all the summands of MATH1325 are positive.

```
Since MATH1323 , we also have MATH1324 , so all the summands of MATH1325 are positive .
```

**s644** · `proof#86` · assertion · 8 词元 ⚠ constraint_from_trigger、relation_chain  

> We conclude that MATH1326 for every MATH1327.

```
We conclude that MATH1326 for every MATH1327 .
```

**s645** · `proof#86` · assertion · 18 词元  

> To summarize, we have proved that MATH1328 for all MATH1329, and hence MATH1330 and MATH1331.

```
To summarize , we have proved that MATH1328 for all MATH1329 , and hence MATH1330 and MATH1331 .
```

**s646** · `proof#86` · assertion · 12 词元  

> This shows that MATH1332 and completes the proof of our assertion.

```
This shows that MATH1332 and completes the proof of our assertion .
```

**s647** · `prose#87` · assertion · 19 词元  

> We now verify that the constructions of Sections REF234 and REF235 produce the pinching cones of Theorem REF236.

```
We now verify that the constructions of Sections REF234 and REF235 produce the pinching cones of Theorem REF236 .
```

**s648** · `proof#88` · assertion · 12 词元 ⚠ constraint_from_trigger  

> Since MATH1333, we let MATH1334 and define MATH1335 and MATH1336.

```
Since MATH1333 , we let MATH1334 and define MATH1335 and MATH1336 .
```

**s649** · `proof#88` · assertion · 22 词元  

> By Proposition REF237, we have MATH1337, so this joining produces an admissible family MATH1338 that depends continuously on MATH1339.

```
By Proposition REF237 , we have MATH1337 , so this joining produces an admissible family MATH1338 that depends continuously on MATH1339 .
```

**s650** · `proof#88` · assertion · 20 词元 ⚠ constraint_from_trigger  

> By Propositions REF238 and REF239, the cone MATH1340 is transversally invariant under the Hamilton ODE for every MATH1341.

```
By Propositions REF238 and REF239 , the cone MATH1340 is transversally invariant under the Hamilton ODE for every MATH1341 .
```

**s651** · `proof#88` · assertion · 13 词元  

> Definition REF240 implies property MATH1342, and Definition REF241 supplies property MATH1343.

```
Definition REF240 implies property MATH1342 , and Definition REF241 supplies property MATH1343 .
```

**s652** · `proof#88` · assertion · 8 词元  

> This completes the proof of Theorem REF242.

```
This completes the proof of Theorem REF242 .
```

**s653** · `prose#89` · assertion · 17 词元  

> Finally, Theorem REF243 can be combined with the results in REF245 to deduce Theorem REF244.

```
Finally , Theorem REF243 can be combined with the results in REF245 to deduce Theorem REF244 .
```
