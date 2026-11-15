# 分词检查表 — `Norin_Antipodal-2`

由 `review_tokens.py` 从 `out/Norin_Antipodal-2/sentences.jsonl` 生成，请勿手改；改分词器后重新生成。

## 概览

| 项 | 值 |
|:--|:--|
| 句子 | 206 |
| 词元 | 3046 |
| 类型（distinct） | 953 |
| 平均每句词元 | 14.8 |
| 最长句 | s94，43 词元 |
| 往返检查（词元拼回 = 去空白原句） | 206/206 通过 |
| `sentences.tok.txt` 与 jsonl 逐行一致 | 是 |
| 句末标点 | . 204 句、: 2 句 |
| 公式角色复核 | 35 条中已判 35，改变 11 |

### 词元分类

| 类别 | 个数 | 说明 |
|:--|--:|:--|
| `word` | 2356 | 普通词 |
| `punct` | 359 | 单独标点 |
| `number` | 1 | 数字 |
| `placeholder` | 300 | 公式占位符 |
| `affix` | 13 | 占位符+后缀 |
| `possessive` | 4 | 所有格 `'s` |
| `hyphenated` | 12 | 连字符复合词 |
| `abbreviation` | 1 | 缩写 |
| `glued` | 0 | 未归类粘连 |

单独标点分布：`.` 204、`,` 140、`:` 10、`;` 3、`(` 1、`)` 1

## 复核清单

把结论写在最后一列；发现问题就在「结论」里写该词元或句号。

| # | 检查项 | 期望 | 实际 | 结论 |
|--:|:--|:--|:--|:--|
| 1 | 每句都有结尾标点 | 206 句 | . 204；: 2 |  |
| 2 | 占位符+后缀不被拆开 | 13 个整词 | 13 |  |
| 3 | 所有格分成 `词` + `'s` | 4 处 | 4 |  |
| 4 | 连字符复合词整体保留 | — | 12 |  |
| 5 | 没有标点粘在字母上 | 0 | 0 |  |
| 6 | 句中小数点只出现在公式里 | — | 0 句中句中出现 `.` |

两句以 `:` 结尾的是引出下文的句子，属正常（`s53`、`s99`）。

### 建议先看这几句

都是分词器做了判断的地方，看一遍就能确认规则对不对。

| 句子 | 看什么 |
|:--|:--|
| `s30` | `MATH26-complexes` |
| `s78` | `MATH68-dimensional` |
| `s84` | `MATH81-face` |
| `s88` | `MATH91-face` |
| `s1` | `'s` |
| `s6` | `'s` |
| `s104` | `'s` |
| `s169` | `'s` |
| `s5` | `red-blue` |
| `s15` | `red-blue` |
| `s123` | 分段公式所在句 |
| `s129` | 分段公式所在句 |

## 需要注意的句子形态

- `Let MATH10 .` 这类：行间公式紧跟在 `Let` 后面，被并回同一句。原句本来就是这样断的，属预期。
- `Consequently , MATH166 .`：同上，公式自身就是那句话的宾语。
- `Norine 's`：所有格按 CCGbank 的习惯拆成两个词元。

### 带后缀的占位符

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `MATH26-complexes` | s30 |  |
| `MATH68-dimensional` | s78 |  |
| `MATH81-face` | s84 |  |
| `MATH91-face` | s88 |  |
| `MATH95-faces` | s90 |  |
| `MATH143-step` | s115 |  |
| `MATH147-dimensional` | s118 |  |
| `MATH185-face` | s146 |  |
| `MATH222-value` | s170 |  |
| `MATH240-face` | s181 |  |
| `MATH241-face` | s181 |  |
| `MATH242-face` | s182 |  |
| `MATH252-face` | s193 |  |

### 所有格

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `'s` | s1 |  |
| `'s` | s6 |  |
| `'s` | s104 |  |
| `'s` | s169 |  |

### 连字符复合词

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `antipodal-coloring` | s1 |  |
| `red-blue` | s1 |  |
| `red-blue` | s5 |  |
| `red-blue` | s15 |  |
| `red-blue` | s17 |  |
| `Finite-dimensional` | s20 |  |
| `red-blue` | s26 |  |
| `red-blue` | s27 |  |
| `chain-level` | s31 |  |
| `Borsuk-Ulam` | s31 |  |
| `one-dimensional` | s136 |  |
| `one-dimensional` | s176 |  |

### 缩写

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `al.` | s28 |  |

## 公式角色复核

来自 `out/roles.json`（`roles.py`）：35 条公式、17 句，已判 35 条，改变 11 条，待判 0 条。判定依据见最后一列，都写在 `judgements_roles.json` 里。

| 公式 | 句子 | 先验 | 判定 | 引言词 | 内容 | 依据 |  |
|:--|:--|:--|:--|:--|:--|:--|:--|
| `MATH65` | s70 | proposition | constraint | such that | `\det\bigl(\ell_a(u_b)\bigr)_{1\le a,b\le h}\ne0` | the condition the chosen maps must satisfy; introducer is at the start of the sentence, three clauses back | **changed** |
| `MATH77` | s82 | proposition | constraint | and | `0\le i\le d` | range condition on i for the family | **changed** |
| `MATH124` | s108 | constraint | proposition | let | `A=\{a_1,\ldots,a_m\}` | defines A | **changed** |
| `MATH128` | s111 | proposition | constraint | choose | `\lambda_1,\ldots,\lambda_m\ge0` | nonnegativity imposed on the choice | **changed** |
| `MATH129` | s111 | proposition | constraint | such that | `\sum_h\lambda_h=1` | condition on the chosen weights | **changed** |
| `MATH130` | s111 | proposition | constraint | and | `\sum_h\lambda_hu_h=0` | condition on the chosen weights | **changed** |
| `MATH162` | s126 | proposition | constraint | and | `u_0,\ldots,u_i\in\mathcal V` | membership imposed on the chosen u_s | **changed** |
| `MATH173` | s134 | proposition | constraint | and | `\sum_st_s=1` | condition on the weights | **changed** |
| `MATH196` | s153 | constraint | proposition | and let | `u_s=e_{a_s}-e_{b_s}` | defines u_s | **changed** |
| `MATH197` | s153 | proposition | constraint | none | `0\le s\le i+1` | range condition on s, apposed after u_s | **changed** |
| `MATH201` | s154 | proposition | constraint | if | `\operatorname{conv}\{u_0,\ldots,u_{i+1}\}\cap(H_{i+1}\se` | the if-clause of a piecewise definition | **changed** |
| `MATH10` | s8 | constraint | constraint | let | `n\ge2` | range assumption on n, restricts the setup |  |
| `MATH30` | s44 | proposition | proposition | define | `p(y)=a\quad<TXT1>y\in C_a` | defines p by the equation |  |
| `MATH38` | s49 | constraint | constraint | choose | `K\ge\max\{n,r,2\}` | lower bound imposed on the chosen K |  |
| `MATH39` | s49 | proposition | proposition | and put | `[K]=\{1,\ldots,K\}` | defines [K] |  |
| `MATH52` | s60 | proposition | proposition | and set | `W=\left\{z\in\mathbb R^K:\sum_{a=1}^Kz_a=0\right\}` | defines W |  |
| `MATH53` | s60 | proposition | proposition | and | `d=K-1` | defines d |  |
| `MATH64` | s70 | constraint | constraint | with | `1\le h\le d` | range condition on h |  |
| `MATH76` | s82 | proposition | proposition | define | `H_i=\{u\in W:\ell_1(u)=\cdots=\ell_i(u)=0\}` | defines the family H_i |  |
| `MATH78` | s82 | constraint | constraint | with | `H_0=W` | side condition on the family; borderline, could be read as an extra assertion |  |
| `MATH120` | s105 | constraint | constraint | with | `a_h\ne b_h` | condition on the chosen pairs |  |
| `MATH121` | s106 | proposition | proposition | and put | `u_h=e_{a_h}-e_{b_h}` | defines u_h |  |
| `MATH125` | s108 | proposition | proposition | and | `B=\{b_1,\ldots,b_m\}` | defines B |  |
| `MATH161` | s126 | constraint | constraint | let | `0\le i<d` | range assumption on i |  |
| `MATH171` | s134 | proposition | proposition | as | `u=\sum_{s=0}^i t_su_s` | defines u as a convex combination |  |
| `MATH172` | s134 | constraint | constraint | where | `t_s\ge0` | condition on the weights |  |
| `MATH189` | s147 | proposition | proposition | write | `\bar F=\{\bar x:x\in F\}` | defines the reflected face |  |
| `MATH195` | s153 | constraint | constraint | let | `0\le i<d` | range assumption on i |  |
| `MATH198` | s153 | constraint | constraint | where | `a_s\ne b_s` | condition on the pairs |  |
| `MATH200` | s154 | proposition | proposition | put | `\varepsilon=1` | defines epsilon in the first branch |  |
| `MATH202` | s154 | proposition | proposition | and put | `\varepsilon=0` | defines epsilon in the other branch |  |
| `MATH204` | s156 | proposition | proposition | put | `U=\operatorname{span}\{u_0,\ldots,u_{i+1}\}` | defines U |  |
| `MATH207` | s159 | proposition | proposition | define | `M=(\ell_h(u_s))_{\substack{1\le h\le i+1\\0\le s\le i+1}` | defines the matrix M |  |
| `MATH208` | s159 | proposition | proposition | and | `b=(0,\ldots,0,1)^T` | defines b |  |
| `MATH209` | s159 | proposition | proposition | and | `\mathcal J=\{t\in\mathbb R^{i+2}:t\ge0,\ Mt=b\}` | defines the polytope J |  |

## 逐句清单

每句给出原句和分词结果。⚠ 后面的标记来自这句所含公式的 `flags`，说明那句话在哪一步做了自动判断。

### 1. (front matter)

1 句，34 词元。

**s1** · `abstract#1` · assertion · 34 词元  

> We give a short elementary proof of Norine's antipodal-coloring theorem: every red-blue edge coloring of a hypercube in which antipodal edges have opposite colors contains a monochromatic path joining antipodal vertices.

```
We give a short elementary proof of Norine 's antipodal-coloring theorem : every red-blue edge coloring of a hypercube in which antipodal edges have opposite colors contains a monochromatic path joining antipodal vertices .
```

### 2. Introduction

40 句，776 词元。

**s2** · `prose#2` · assertion · 26 词元 ⚠ constraint_from_trigger  

> For an integer MATH1, the cube graph MATH2 has vertex set MATH3; two vertices are adjacent when they differ in exactly one coordinate.

```
For an integer MATH1 , the cube graph MATH2 has vertex set MATH3 ; two vertices are adjacent when they differ in exactly one coordinate .
```

**s3** · `prose#2` · assertion · 6 词元 ⚠ relation_chain  

> For MATH4, write MATH5.

```
For MATH4 , write MATH5 .
```

**s4** · `prose#2` · assertion · 18 词元 ⚠ implicit_product_or_application  

> The vertices MATH6 and MATH7 are called antipodal, and the antipodal edge of MATH8 is MATH9.

```
The vertices MATH6 and MATH7 are called antipodal , and the antipodal edge of MATH8 is MATH9 .
```

**s5** · `prose#2` · assertion · 19 词元  

> A red-blue edge coloring is called antipodal if every edge has the opposite color to its antipodal edge.

```
A red-blue edge coloring is called antipodal if every edge has the opposite color to its antipodal edge .
```

**s6** · `prose#3` · assertion · 32 词元  

> Norine's conjecture, posed in 2008 and discussed by Feder and Subi REF1, asks whether every antipodal edge coloring of a cube contains a monochromatic path joining antipodal vertices.

```
Norine 's conjecture , posed in 2008 and discussed by Feder and Subi REF1 , asks whether every antipodal edge coloring of a cube contains a monochromatic path joining antipodal vertices .
```

**s7** · `prose#3` · assertion · 9 词元  

> Wu and Yang REF2 proved the following statement.

```
Wu and Yang REF2 proved the following statement .
```

**s8** · `thm:main` · definition · 3 词元 ⚠ constraint_from_trigger  

> Let MATH10.

```
Let MATH10 .
```

**s9** · `thm:main` · assumption · 24 词元  

> Suppose that the edges of MATH11 are colored red or blue, and every edge has the opposite color to its antipodal edge.

```
Suppose that the edges of MATH11 are colored red or blue , and every edge has the opposite color to its antipodal edge .
```

**s10** · `thm:main` · assertion · 13 词元  

> Then some vertex MATH12 is joined to MATH13 by a red path.

```
Then some vertex MATH12 is joined to MATH13 by a red path .
```

**s11** · `prose#5` · assertion · 28 词元  

> Taking the antipodal image of a red path gives a blue path between the same two vertices, so either color can be specified in the conclusion.

```
Taking the antipodal image of a red path gives a blue path between the same two vertices , so either color can be specified in the conclusion .
```

**s12** · `prose#5` · assertion · 24 词元  

> A stronger question asks for a monochromatic antipodal geodesic: a path that changes every coordinate exactly once and therefore has length MATH14.

```
A stronger question asks for a monochromatic antipodal geodesic : a path that changes every coordinate exactly once and therefore has length MATH14 .
```

**s13** · `prose#5` · assertion · 13 词元  

> Theorem REF3 concerns the existence of an antipodal path of unrestricted length.

```
Theorem REF3 concerns the existence of an antipodal path of unrestricted length .
```

**s14** · `prose#6` · assertion · 10 词元  

> Several earlier results addressed structural restrictions on the coloring.

```
Several earlier results addressed structural restrictions on the coloring .
```

**s15** · `prose#6` · assertion · 33 词元  

> Feder and Subi REF4 proved that an arbitrary red-blue edge coloring has a monochromatic antipodal path if there is no square whose edge colors alternate red, blue, red, blue.

```
Feder and Subi REF4 proved that an arbitrary red-blue edge coloring has a monochromatic antipodal path if there is no square whose edge colors alternate red , blue , red , blue .
```

**s16** · `prose#6` · assertion · 16 词元  

> Soltész REF5 weakened this restriction and studied related questions for graphs equipped with an automorphism.

```
Soltész REF5 weakened this restriction and studied related questions for graphs equipped with an automorphism .
```

**s17** · `prose#6` · assertion · 26 词元  

> Feder and Subi also formulated the stronger conjecture that every red-blue edge coloring of MATH15 has an antipodal path with at most one color change.

```
Feder and Subi also formulated the stronger conjecture that every red-blue edge coloring of MATH15 has an antipodal path with at most one color change .
```

**s18** · `prose#6` · assertion · 29 词元  

> For an antipodal coloring, such a path can be converted into a monochromatic antipodal walk by taking the antipodal image of one of its two monochromatic parts.

```
For an antipodal coloring , such a path can be converted into a monochromatic antipodal walk by taking the antipodal image of one of its two monochromatic parts .
```

**s19** · `prose#6` · assertion · 9 词元  

> Removing repeated vertices then gives the required path.

```
Removing repeated vertices then gives the required path .
```

**s20** · `prose#7` · assertion · 13 词元  

> Finite-dimensional cases were established by a combination of structural arguments and computation.

```
Finite-dimensional cases were established by a combination of structural arguments and computation .
```

**s21** · `prose#7` · assertion · 12 词元 ⚠ relation_chain  

> West and Wise REF6 proved the stronger geodesic conclusion for MATH16.

```
West and Wise REF6 proved the stronger geodesic conclusion for MATH16 .
```

**s22** · `prose#7` · assertion · 18 词元 ⚠ constraint_from_trigger  

> Frankston and Scheinerman REF7 used Boolean satisfiability (SAT) solvers to verify the conjecture for MATH17.

```
Frankston and Scheinerman REF7 used Boolean satisfiability ( SAT ) solvers to verify the conjecture for MATH17 .
```

**s23** · `prose#7` · assertion · 21 词元  

> Kirchweger, Peitl, Subercaseaux, and Szeider REF8 subsequently extended the verification to MATH18, including the geodesic version.

```
Kirchweger , Peitl , Subercaseaux , and Szeider REF8 subsequently extended the verification to MATH18 , including the geodesic version .
```

**s24** · `prose#8` · assertion · 16 词元  

> Another line of work studies long monochromatic geodesics and antipodal geodesics with few color changes.

```
Another line of work studies long monochromatic geodesics and antipodal geodesics with few color changes .
```

**s25** · `prose#8` · assertion · 23 词元  

> Leader and Long REF9 proved that a subgraph of MATH19 with average degree MATH20 contains a geodesic of length at least MATH21.

```
Leader and Long REF9 proved that a subgraph of MATH19 with average degree MATH20 contains a geodesic of length at least MATH21 .
```

**s26** · `prose#8` · assertion · 17 词元  

> In particular, every red-blue edge coloring contains a monochromatic geodesic of length at least MATH22.

```
In particular , every red-blue edge coloring contains a monochromatic geodesic of length at least MATH22 .
```

**s27** · `prose#8` · assertion · 24 词元  

> For antipodal geodesics in arbitrary red-blue edge colorings, Dvořák REF10 obtained an upper bound of MATH23 on the number of color changes.

```
For antipodal geodesics in arbitrary red-blue edge colorings , Dvořák REF10 obtained an upper bound of MATH23 on the number of color changes .
```

**s28** · `prose#8` · assertion · 19 词元 ⚠ big_delimiter  

> Kirchweger et al. REF11 improved this to MATH24, and Hollom REF12 subsequently proved the sublinear bound MATH25.

```
Kirchweger et al. REF11 improved this to MATH24 , and Hollom REF12 subsequently proved the sublinear bound MATH25 .
```

**s29** · `prose#9` · assertion · 7 词元  

> Topological methods provide a further approach.

```
Topological methods provide a further approach .
```

**s30** · `prose#9` · assertion · 20 词元 ⚠ hyphen_affix  

> Džavoronok REF13 used a criterion for triangulated MATH26-complexes to establish monochromatic antipodal connectivity for certain classes of cube colorings.

```
Džavoronok REF13 used a criterion for triangulated MATH26-complexes to establish monochromatic antipodal connectivity for certain classes of cube colorings .
```

**s31** · `prose#9` · assertion · 31 词元  

> The proof of Wu and Yang REF14 treats all antipodal colorings by deriving an equivariant chain map from an assumed counterexample and ruling it out with a chain-level Borsuk-Ulam obstruction.

```
The proof of Wu and Yang REF14 treats all antipodal colorings by deriving an equivariant chain map from an assumed counterexample and ruling it out with a chain-level Borsuk-Ulam obstruction .
```

**s32** · `prose#10` · assertion · 23 词元  

> This paper is motivated by the search for a short proof in which the parity argument is expressed through explicit finite counts.

```
This paper is motivated by the search for a short proof in which the parity argument is expressed through explicit finite counts .
```

**s33** · `prose#10` · assertion · 29 词元  

> We retain the component labeling and parity framework of Wu and Yang REF15, and formulate the argument using convex hulls of path labels and nested linear subspaces.

```
We retain the component labeling and parity framework of Wu and Yang REF15 , and formulate the argument using convex hulls of path labels and nested linear subspaces .
```

**s34** · `prose#10` · assertion · 17 词元  

> Under an assumed counterexample, the first intersection count is one and the last is zero.

```
Under an assumed counterexample , the first intersection count is one and the last is zero .
```

**s35** · `prose#10` · assertion · 10 词元  

> We show that consecutive counts have the same parity.

```
We show that consecutive counts have the same parity .
```

**s36** · `prose#10` · assertion · 23 词元  

> The local identity reduces to the fact that a nondegenerate closed line segment has two endpoints, whereas a ray has one.

```
The local identity reduces to the fact that a nondegenerate closed line segment has two endpoints , whereas a ray has one .
```

**s37** · `prose#10` · assertion · 16 词元  

> Summing these identities, pairing coordinate orders, and counting face incidences gives the contradiction.

```
Summing these identities , pairing coordinate orders , and counting face incidences gives the contradiction .
```

**s38** · `prose#10` · assertion · 17 词元  

> All of these steps are proved directly using elementary linear algebra, convexity, and counting.

```
All of these steps are proved directly using elementary linear algebra , convexity , and counting .
```

**s39** · `prose#11` · assertion · 7 词元  

> The paper is organised as follows.

```
The paper is organised as follows .
```

**s40** · `prose#11` · assertion · 41 词元  

> Section REF16 introduces the component labels and intersection counts, proves the rank bound needed to handle convex hulls containing the origin, and establishes the local parity identity by counting the endpoints of a line segment or a ray.

```
Section REF16 introduces the component labels and intersection counts , proves the rank bound needed to handle convex hulls containing the origin , and establishes the local parity identity by counting the endpoints of a line segment or a ray .
```

**s41** · `prose#11` · assertion · 34 词元  

> Section REF17 combines this identity with cancellations among monotone paths and a count of face incidences to show that consecutive intersection counts have the same parity, completing the proof of Theorem REF18.

```
Section REF17 combines this identity with cancellations among monotone paths and a count of face incidences to show that consecutive intersection counts have the same parity , completing the proof of Theorem REF18 .
```

### 3. Component labels and the contradiction assumption

26 句，324 词元。

**s42** · `prose#13` · assumption · 19 词元  

> Assume, for a contradiction, that no vertex is joined to its antipode by a red path.

```
Assume , for a contradiction , that no vertex is joined to its antipode by a red path .
```

**s43** · `prose#13` · definition · 26 词元 ⚠ list_syntax  

> Let MATH27 be the vertex sets of the connected components of the spanning subgraph of MATH28 consisting of the red edges, including isolated vertices.

```
Let MATH27 be the vertex sets of the connected components of the spanning subgraph of MATH28 consisting of the red edges , including isolated vertices .
```

**s44** · `prose#13` · definition · 5 词元 ⚠ list_syntax、relation_chain  

> Define MATH29 and MATH30.

```
Define MATH29 and MATH30 .
```

**s45** · `prose#13` · assertion · 17 词元 ⚠ list_syntax  

> This map is well defined because every vertex belongs to exactly one of the sets MATH31.

```
This map is well defined because every vertex belongs to exactly one of the sets MATH31 .
```

**s46** · `prose#13` · assertion · 12 词元  

> Thus MATH32 is the index of the red component containing MATH33.

```
Thus MATH32 is the index of the red component containing MATH33 .
```

**s47** · `prose#13` · assertion · 25 词元  

> In particular, MATH34 if and only if MATH35 are joined by a red path, allowing a path of length zero when MATH36.

```
In particular , MATH34 if and only if MATH35 are joined by a red path , allowing a path of length zero when MATH36 .
```

**s48** · `prose#13` · assertion · 7 词元  

> The assumption says exactly that MATH37.

```
The assumption says exactly that MATH37 .
```

**s49** · `prose#14` · definition · 6 词元 ⚠ constraint_from_trigger  

> Choose MATH38 and put MATH39.

```
Choose MATH38 and put MATH39 .
```

**s50** · `prose#14` · definition · 10 词元 ⚠ list_syntax  

> Let MATH40 be projection onto the first MATH41 coordinates.

```
Let MATH40 be projection onto the first MATH41 coordinates .
```

**s51** · `prose#14` · assertion · 15 词元  

> The additional coordinates allow both coordinate indices and component numbers to belong to MATH42.

```
The additional coordinates allow both coordinate indices and component numbers to belong to MATH42 .
```

**s52** · `prose#14` · assertion · 12 词元  

> Label a vertex MATH43 of MATH44 by the ordered pair MATH45.

```
Label a vertex MATH43 of MATH44 by the ordered pair MATH45 .
```

**s53** · `prose#14` · assertion · 8 词元  

> These labels satisfy the following three facts:

```
These labels satisfy the following three facts :
```

**s54** · `prose#15/item` · assertion · 11 词元  

> The two entries of MATH46 are distinct, by REF19.

```
The two entries of MATH46 are distinct , by REF19 .
```

**s55** · `prose#16/item` · assertion · 6 词元  

> If MATH47, then MATH48.

```
If MATH47 , then MATH48 .
```

**s56** · `prose#17/item` · assertion · 13 词元  

> Adjacent vertices have the same first entry or the same second entry.

```
Adjacent vertices have the same first entry or the same second entry .
```

**s57** · `prose#18` · assertion · 13 词元  

> Indeed, an original red edge preserves the first entry of MATH49.

```
Indeed , an original red edge preserves the first entry of MATH49 .
```

**s58** · `prose#18` · assertion · 16 词元  

> An original blue edge preserves the second entry, because its antipodal edge is red.

```
An original blue edge preserves the second entry , because its antipodal edge is red .
```

**s59** · `prose#18` · assertion · 10 词元  

> An edge in an additional coordinate preserves both entries.

```
An edge in an additional coordinate preserves both entries .
```

**s60** · `prose#19` · definition · 15 词元 ⚠ big_delimiter、binder_operator、list_syntax  

> Let MATH50 be the standard basis of MATH51, and set MATH52 and MATH53.

```
Let MATH50 be the standard basis of MATH51 , and set MATH52 and MATH53 .
```

**s61** · `prose#19` · assertion · 6 词元 ⚠ relation_chain  

> If MATH54, define MATH55.

```
If MATH54 , define MATH55 .
```

**s62** · `prose#19` · assertion · 5 词元  

> Thus MATH56 and MATH57.

```
Thus MATH56 and MATH57 .
```

**s63** · `prose#19` · assertion · 10 词元 ⚠ relation_chain  

> All these vectors belong to the finite set MATH58.

```
All these vectors belong to the finite set MATH58 .
```

**s64** · `prose#19` · assertion · 11 词元 ⚠ relation_chain  

> We now construct counts of intersections with nested subspaces MATH59.

```
We now construct counts of intersections with nested subspaces MATH59 .
```

**s65** · `prose#19` · assertion · 9 词元  

> Only intersections away from MATH60 will be counted.

```
Only intersections away from MATH60 will be counted .
```

**s66** · `prose#19` · assertion · 24 词元  

> This makes the beginning and end of the argument transparent: the initial count is one, whereas the final count is zero.

```
This makes the beginning and end of the argument transparent : the initial count is one , whereas the final count is zero .
```

**s67** · `prose#19` · assertion · 13 词元  

> The proof consists of showing that the parity cannot change between them.

```
The proof consists of showing that the parity cannot change between them .
```

### 4. Component labels and the contradiction assumption > What is counted, and why the endpoint counts differ

35 句，486 词元。

**s68** · `prose#20` · assertion · 24 词元  

> For a finite set of vectors, its convex hull is the set of their linear combinations with nonnegative coefficients summing to one.

```
For a finite set of vectors , its convex hull is the set of their linear combinations with nonnegative coefficients summing to one .
```

**s69** · `prose#20` · assertion · 12 词元  

> Its linear span is the set of all their linear combinations.

```
Its linear span is the set of all their linear combinations .
```

**s70** · `prose#21` · definition · 20 词元 ⚠ constraint_from_trigger、list_syntax、relation_chain  

> Choose linear maps MATH61 such that, for every independent tuple MATH62 from MATH63, with MATH64, MATH65.

```
Choose linear maps MATH61 such that , for every independent tuple MATH62 from MATH63 , with MATH64 , MATH65 .
```

**s71** · `prose#21` · assertion · 9 词元  

> Here and below, independent means linearly independent.

```
Here and below , independent means linearly independent .
```

**s72** · `prose#21` · assertion · 4 词元  

> Such maps exist.

```
Such maps exist .
```

**s73** · `prose#21` · assertion · 16 词元  

> Fix a basis of MATH66 and express the maps by their coefficients in that basis.

```
Fix a basis of MATH66 and express the maps by their coefficients in that basis .
```

**s74** · `prose#21` · assertion · 7 词元  

> There are finitely many determinant conditions.

```
There are finitely many determinant conditions .
```

**s75** · `prose#21` · assertion · 32 词元  

> Each determinant is a polynomial that is not identically zero: for a given independent tuple, one can choose linear maps whose values on that tuple form the identity matrix.

```
Each determinant is a polynomial that is not identically zero : for a given independent tuple , one can choose linear maps whose values on that tuple form the identity matrix .
```

**s76** · `prose#21` · assertion · 23 词元  

> The product of these polynomials is therefore not identically zero, so one can choose coefficients at which every determinant is nonzero.

```
The product of these polynomials is therefore not identically zero , so one can choose coefficients at which every determinant is nonzero .
```

**s77** · `prose#22` · assertion · 10 词元  

> We record the precise property supplied by this choice.

```
We record the precise property supplied by this choice .
```

**s78** · `prose#22` · assertion · 15 词元 ⚠ hyphen_affix  

> If MATH67 is an MATH68-dimensional subspace spanned by vectors from MATH69, then MATH70.

```
If MATH67 is an MATH68-dimensional subspace spanned by vectors from MATH69 , then MATH70 .
```

**s79** · `prose#22` · assertion · 22 词元  

> To check this, choose a basis of MATH71 from MATH72 and apply REF20 to the appropriate number of basis vectors.

```
To check this , choose a basis of MATH71 from MATH72 and apply REF20 to the appropriate number of basis vectors .
```

**s80** · `prose#22` · assertion · 7 词元 ⚠ constraint_from_trigger  

> For MATH73 the map is zero.

```
For MATH73 the map is zero .
```

**s81** · `prose#22` · assertion · 11 词元  

> In particular, it is injective on MATH74 when MATH75.

```
In particular , it is injective on MATH74 when MATH75 .
```

**s82** · `prose#23` · definition · 8 词元 ⚠ constraint_from_trigger、relation_chain  

> Define MATH76 and MATH77, with MATH78.

```
Define MATH76 and MATH77 , with MATH78 .
```

**s83** · `prose#23` · assertion · 9 词元  

> These subspaces have dimensions MATH79, so MATH80.

```
These subspaces have dimensions MATH79 , so MATH80 .
```

**s84** · `prose#24` · assertion · 19 词元 ⚠ hyphen_affix  

> An MATH81-face of MATH82 is obtained by fixing MATH83 coordinates and allowing the remaining MATH84 coordinates to vary.

```
An MATH81-face of MATH82 is obtained by fixing MATH83 coordinates and allowing the remaining MATH84 coordinates to vary .
```

**s85** · `prose#24` · assertion · 25 词元  

> A monotone path in this face starts with all free coordinates equal to MATH85 and changes each free coordinate once from MATH86 to MATH87.

```
A monotone path in this face starts with all free coordinates equal to MATH85 and changes each free coordinate once from MATH86 to MATH87 .
```

**s86** · `prose#24` · definition · 13 词元  

> Let MATH88 be the set of such paths in a face MATH89.

```
Let MATH88 be the set of such paths in a face MATH89 .
```

**s87** · `prose#24` · assertion · 5 词元  

> It has MATH90 elements.

```
It has MATH90 elements .
```

**s88** · `prose#24` · assertion · 14 词元 ⚠ hyphen_affix  

> For a MATH91-face there is one path, consisting of its single vertex.

```
For a MATH91-face there is one path , consisting of its single vertex .
```

**s89** · `prose#25` · assertion · 9 词元 ⚠ relation_chain  

> A path MATH92 determines the convex hull MATH93.

```
A path MATH92 determines the convex hull MATH93 .
```

**s90** · `prose#25` · definition · 20 词元 ⚠ hyphen_affix、list_syntax  

> Let MATH94 be the family of MATH95-faces whose fixed bits, read in increasing coordinate order, are MATH96.

```
Let MATH94 be the family of MATH95-faces whose fixed bits , read in increasing coordinate order , are MATH96 .
```

**s91** · `prose#25` · assertion · 13 词元  

> Choosing the free coordinates determines exactly one such face, so MATH97.

```
Choosing the free coordinates determines exactly one such face , so MATH97 .
```

**s92** · `prose#25` · assertion · 6 词元 ⚠ big_delimiter  

> The central count is MATH98.

```
The central count is MATH98 .
```

**s93** · `prose#25` · assertion · 13 词元  

> The symbol MATH99 denotes the number of elements of a finite set.

```
The symbol MATH99 denotes the number of elements of a finite set .
```

**s94** · `prose#25` · assertion · 43 词元 ⚠ constraint_from_trigger、relation_chain  

> In other words, MATH100 is the number of pairs MATH101 with MATH102 and MATH103 such that the convex hull of the vectors MATH104, as MATH105 ranges over the vertices of MATH106, contains a nonzero point of MATH107 for MATH108.

```
In other words , MATH100 is the number of pairs MATH101 with MATH102 and MATH103 such that the convex hull of the vectors MATH104 , as MATH105 ranges over the vertices of MATH106 , contains a nonzero point of MATH107 for MATH108 .
```

**s95** · `prose#26` · assertion · 10 词元  

> The endpoint values now follow directly from the definition.

```
The endpoint values now follow directly from the definition .
```

**s96** · `prose#26` · assertion · 10 词元  

> The family MATH109 consists of the single vertex MATH110.

```
The family MATH109 consists of the single vertex MATH110 .
```

**s97** · `prose#26` · assertion · 9 词元  

> Since MATH111 and MATH112, we have MATH113.

```
Since MATH111 and MATH112 , we have MATH113 .
```

**s98** · `prose#26` · assertion · 18 词元  

> Since MATH114, there is no nonzero intersection to count at the other end, then MATH115.

```
Since MATH114 , there is no nonzero intersection to count at the other end , then MATH115 .
```

**s99** · `prose#26` · assertion · 9 词元  

> It therefore remains to prove just one assertion:

```
It therefore remains to prove just one assertion :
```

**s100** · `prose#26` · assertion · 2 词元  

> MATH116.

```
MATH116 .
```

**s101** · `prose#26` · assertion · 11 词元 ⚠ relation_chain  

> If we establish REF21, then MATH117, a contradiction.

```
If we establish REF21 , then MATH117 , a contradiction .
```

**s102** · `prose#26` · assertion · 8 词元  

> The remainder of the proof establishes REF22.

```
The remainder of the proof establishes REF22 .
```

### 5. Component labels and the contradiction assumption > What the edge condition implies about the origin

18 句，260 词元。

**s103** · `prose#27` · assertion · 12 词元  

> We first isolate the consequence of the condition on adjacent labels.

```
We first isolate the consequence of the condition on adjacent labels .
```

**s104** · `prose#27` · assertion · 18 词元  

> Its purpose is to control the cases in which a path's convex hull contains the origin.

```
Its purpose is to control the cases in which a path 's convex hull contains the origin .
```

**s105** · `lem:rank` · definition · 10 词元 ⚠ constraint_from_trigger、list_syntax  

> Let MATH118 be pairs in MATH119, with MATH120.

```
Let MATH118 be pairs in MATH119 , with MATH120 .
```

**s106** · `lem:rank` · assumption · 18 词元  

> Suppose consecutive pairs have the same first entry or the same second entry, and put MATH121.

```
Suppose consecutive pairs have the same first entry or the same second entry , and put MATH121 .
```

**s107** · `lem:rank` · assertion · 6 词元  

> If MATH122, then MATH123.

```
If MATH122 , then MATH123 .
```

**s108** · `proof#29` · definition · 5 词元 ⚠ constraint_from_trigger  

> Let MATH124 and MATH125.

```
Let MATH124 and MATH125 .
```

**s109** · `proof#29` · assertion · 36 词元  

> Reading the pairs in order, the first pair contributes two to MATH126, and each subsequent pair contributes at most one, because it shares its first or second entry with the preceding pair.

```
Reading the pairs in order , the first pair contributes two to MATH126 , and each subsequent pair contributes at most one , because it shares its first or second entry with the preceding pair .
```

**s110** · `proof#29` · assertion · 3 词元  

> Thus MATH127.

```
Thus MATH127 .
```

**s111** · `proof#29` · definition · 8 词元 ⚠ binder_operator  

> Choose MATH128 such that MATH129 and MATH130.

```
Choose MATH128 such that MATH129 and MATH130 .
```

**s112** · `proof#29` · assertion · 17 词元  

> For any MATH131 with MATH132, comparing the MATH133 and MATH134 coordinates gives MATH135 and MATH136.

```
For any MATH131 with MATH132 , comparing the MATH133 and MATH134 coordinates gives MATH135 and MATH136 .
```

**s113** · `proof#29` · assertion · 11 词元 ⚠ relation_chain  

> Since MATH137, we obtain MATH138, and therefore MATH139.

```
Since MATH137 , we obtain MATH138 , and therefore MATH139 .
```

**s114** · `proof#29` · assertion · 16 词元 ⚠ relation_chain  

> All MATH140 have zero coordinates outside MATH141 and have coordinate sum zero, so MATH142.

```
All MATH140 have zero coordinates outside MATH141 and have coordinate sum zero , so MATH142 .
```

**s115** · `prose#30` · assertion · 10 词元 ⚠ hyphen_affix、relation_chain  

> For a MATH143-step monotone path, this says MATH144.

```
For a MATH143-step monotone path , this says MATH144 .
```

**s116** · `prose#30` · assertion · 20 词元  

> Indeed, if a convex hull contains MATH145, its affine span is the linear span of its vertices.

```
Indeed , if a convex hull contains MATH145 , its affine span is the linear span of its vertices .
```

**s117** · `prose#30` · assertion · 10 词元  

> Here MATH146 means the dimension of that affine span.

```
Here MATH146 means the dimension of that affine span .
```

**s118** · `prose#30` · assertion · 18 词元 ⚠ hyphen_affix  

> Thus a path convex hull containing the origin must have smaller dimension than its MATH147-dimensional parameter simplex.

```
Thus a path convex hull containing the origin must have smaller dimension than its MATH147-dimensional parameter simplex .
```

**s119** · `prose#30` · assertion · 27 词元  

> We will use the following particular consequence: for MATH148 consecutive path vectors of rank at least MATH149, the convex hull does not contain MATH150.

```
We will use the following particular consequence : for MATH148 consecutive path vectors of rank at least MATH149 , the convex hull does not contain MATH150 .
```

**s120** · `prose#30` · assertion · 15 词元  

> This is what prevents an exception at the origin in the next counting identity.

```
This is what prevents an exception at the origin in the next counting identity .
```

### 6. Component labels and the contradiction assumption > Using one side of a subspace to count intersections

30 句，351 词元。

**s121** · `prose#31` · assertion · 6 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH151, define MATH152.

```
For MATH151 , define MATH152 .
```

**s122** · `prose#31` · assertion · 11 词元  

> This is the positive halfspace within MATH153 specified by MATH154.

```
This is the positive halfspace within MATH153 specified by MATH154 .
```

**s123** · `prose#31` · assertion · 10 词元 ⚠ list_syntax、piecewise、relation_chain  

> For a tuple MATH155 in MATH156, define MATH157.

```
For a tuple MATH155 in MATH156 , define MATH157 .
```

**s124** · `prose#31` · assertion · 19 词元  

> This is the only meaning of MATH158: it records an intersection on one specified side of MATH159.

```
This is the only meaning of MATH158 : it records an intersection on one specified side of MATH159 .
```

**s125** · `prose#31` · assertion · 6 词元  

> No function MATH160 is needed.

```
No function MATH160 is needed .
```

**s126** · `lem:intersection` · definition · 5 词元 ⚠ constraint_from_trigger、relation_chain  

> Let MATH161 and MATH162.

```
Let MATH161 and MATH162 .
```

**s127** · `lem:intersection` · assertion · 16 词元  

> If these vectors are dependent, their convex hull has no nonzero intersection with MATH163.

```
If these vectors are dependent , their convex hull has no nonzero intersection with MATH163 .
```

**s128** · `lem:intersection` · assertion · 28 词元  

> If they are independent, any intersection with MATH164 is a single nonzero point, has strictly positive coefficients in the convex combination, and satisfies MATH165.

```
If they are independent , any intersection with MATH164 is a single nonzero point , has strictly positive coefficients in the convex combination , and satisfies MATH165 .
```

**s129** · `lem:intersection` · assertion · 4 词元 ⚠ piecewise、relation_chain  

> Consequently, MATH166.

```
Consequently , MATH166 .
```

**s130** · `proof#33` · assertion · 14 词元  

> If the vectors are dependent, their span has dimension at most MATH167.

```
If the vectors are dependent , their span has dimension at most MATH167 .
```

**s131** · `proof#33` · assertion · 15 词元 ⚠ list_syntax  

> By REF23, a vector in that span annihilated by MATH168 must be zero.

```
By REF23 , a vector in that span annihilated by MATH168 must be zero .
```

**s132** · `proof#33` · assertion · 9 词元  

> Thus the span meets MATH169 only at MATH170.

```
Thus the span meets MATH169 only at MATH170 .
```

**s133** · `proof#33` · assumption · 5 词元  

> Suppose they are independent.

```
Suppose they are independent .
```

**s134** · `proof#33` · definition · 15 词元 ⚠ binder_operator、constraint_from_trigger  

> Write a point of the convex hull as MATH171, where MATH172 and MATH173.

```
Write a point of the convex hull as MATH171 , where MATH172 and MATH173 .
```

**s135** · `proof#33` · assertion · 16 词元 ⚠ binder_operator  

> For this point to lie in MATH174, its coefficients must satisfy MATH175 and MATH176.

```
For this point to lie in MATH174 , its coefficients must satisfy MATH175 and MATH176 .
```

**s136** · `proof#33` · assertion · 10 词元  

> The homogeneous equations have a one-dimensional kernel by REF24.

```
The homogeneous equations have a one-dimensional kernel by REF24 .
```

**s137** · `proof#33` · assertion · 14 词元  

> If a nonnegative solution exists, normalizing its coordinate sum determines it uniquely.

```
If a nonnegative solution exists , normalizing its coordinate sum determines it uniquely .
```

**s138** · `proof#33` · assertion · 7 词元  

> None of its coefficients can vanish.

```
None of its coefficients can vanish .
```

**s139** · `proof#33` · assertion · 13 词元  

> Otherwise MATH177 would lie in the span of at most MATH178 vectors.

```
Otherwise MATH177 would lie in the span of at most MATH178 vectors .
```

**s140** · `proof#33` · assertion · 9 词元  

> Since MATH179, REF25 would then force MATH180.

```
Since MATH179 , REF25 would then force MATH180 .
```

**s141** · `proof#33` · assertion · 11 词元  

> This is impossible for a normalized combination of independent vectors.

```
This is impossible for a normalized combination of independent vectors .
```

**s142** · `proof#33` · assertion · 15 词元  

> Finally, if MATH181, then MATH182, and REF26 would again force MATH183.

```
Finally , if MATH181 , then MATH182 , and REF26 would again force MATH183 .
```

**s143** · `proof#33` · assertion · 17 词元  

> Thus an intersection, when present, has exactly one of the two signs for MATH184.

```
Thus an intersection , when present , has exactly one of the two signs for MATH184 .
```

**s144** · `proof#33` · assertion · 7 词元  

> Negating all vectors reverses that sign.

```
Negating all vectors reverses that sign .
```

**s145** · `proof#33` · assertion · 4 词元  

> This proves REF27.

```
This proves REF27 .
```

**s146** · `prose#34` · assertion · 10 词元 ⚠ binder_operator、hyphen_affix、relation_chain  

> For an MATH185-face MATH186, MATH187, let MATH188.

```
For an MATH185-face MATH186 , MATH187 , let MATH188 .
```

**s147** · `prose#34` · definition · 3 词元 ⚠ relation_chain  

> Write MATH189.

```
Write MATH189 .
```

**s148** · `prose#34` · assertion · 13 词元  

> Taking antipodes and reversing the vertex order sends MATH190 bijectively to MATH191.

```
Taking antipodes and reversing the vertex order sends MATH190 bijectively to MATH191 .
```

**s149** · `prose#34` · assertion · 17 词元 ⚠ binder_operator  

> Since MATH192 and the convex hull does not depend on vertex order, REF28 gives MATH193.

```
Since MATH192 and the convex hull does not depend on vertex order , REF28 gives MATH193 .
```

**s150** · `prose#34` · assertion · 22 词元  

> This identity explains why antipodal symmetry is useful: counting both positive sides is exactly counting every nonzero intersection with MATH194.

```
This identity explains why antipodal symmetry is useful : counting both positive sides is exactly counting every nonzero intersection with MATH194 .
```

### 7. Component labels and the contradiction assumption > The local identity: counting the endpoints of an interval

30 句，442 词元。

**s151** · `prose#35` · assertion · 15 词元  

> The following lemma is the local reason why the parity in REF29 is preserved.

```
The following lemma is the local reason why the parity in REF29 is preserved .
```

**s152** · `prose#35` · assertion · 18 词元  

> A hat denotes deletion of a position; equal vectors at different positions are still treated separately.

```
A hat denotes deletion of a position ; equal vectors at different positions are still treated separately .
```

**s153** · `lem:deletion` · definition · 23 词元 ⚠ constraint_from_trigger、relation_chain  

> Let MATH195, and let MATH196, MATH197, where MATH198 and consecutive pairs MATH199 have the same first or second entry.

```
Let MATH195 , and let MATH196 , MATH197 , where MATH198 and consecutive pairs MATH199 have the same first or second entry .
```

**s154** · `lem:deletion` · definition · 10 词元  

> Put MATH200 if MATH201, and put MATH202 otherwise.

```
Put MATH200 if MATH201 , and put MATH202 otherwise .
```

**s155** · `lem:deletion` · assertion · 3 词元 ⚠ binder_operator  

> Then MATH203.

```
Then MATH203 .
```

**s156** · `proof#37` · definition · 3 词元  

> Put MATH204.

```
Put MATH204 .
```

**s157** · `proof#37` · assertion · 9 词元  

> If MATH205, both sides vanish by REF30.

```
If MATH205 , both sides vanish by REF30 .
```

**s158** · `proof#37` · assertion · 6 词元  

> Otherwise Lemma REF31 gives MATH206.

```
Otherwise Lemma REF31 gives MATH206 .
```

**s159** · `proof#37` · definition · 7 词元 ⚠ relation_chain  

> Define MATH207 and MATH208 and MATH209.

```
Define MATH207 and MATH208 and MATH209 .
```

**s160** · `proof#37` · assertion · 8 词元  

> By REF32, MATH210 has rank MATH211.

```
By REF32 , MATH210 has rank MATH211 .
```

**s161** · `proof#37` · assertion · 7 词元  

> Thus MATH212 defines an affine line.

```
Thus MATH212 defines an affine line .
```

**s162** · `proof#37` · assertion · 10 词元  

> Every feasible point has at least MATH213 positive coordinates.

```
Every feasible point has at least MATH213 positive coordinates .
```

**s163** · `proof#37` · assertion · 11 词元 ⚠ binder_operator  

> Indeed, otherwise REF33 would force MATH214, contradicting MATH215.

```
Indeed , otherwise REF33 would force MATH214 , contradicting MATH215 .
```

**s164** · `proof#37` · assertion · 19 词元  

> The same argument shows that, if exactly MATH216 coordinates are positive, the corresponding vectors are independent.

```
The same argument shows that , if exactly MATH216 coordinates are positive , the corresponding vectors are independent .
```

**s165** · `proof#37` · assertion · 13 词元  

> Consequently, every finite endpoint of MATH217 has exactly one zero coordinate.

```
Consequently , every finite endpoint of MATH217 has exactly one zero coordinate .
```

**s166** · `proof#37` · assertion · 22 词元  

> Conversely, at a feasible point with one zero coordinate, the corresponding square submatrix of MATH218 is invertible by REF34.

```
Conversely , at a feasible point with one zero coordinate , the corresponding square submatrix of MATH218 is invertible by REF34 .
```

**s167** · `proof#37` · assertion · 18 词元  

> The affine line therefore meets that coordinate hyperplane at exactly one point, which is an endpoint.

```
The affine line therefore meets that coordinate hyperplane at exactly one point , which is an endpoint .
```

**s168** · `proof#37` · assertion · 29 词元  

> Moreover, MATH219 cannot be a singleton: with at most one zero coordinate, a small move along the line is possible in at least one direction.

```
Moreover , MATH219 cannot be a singleton : with at most one zero coordinate , a small move along the line is possible in at least one direction .
```

**s169** · `proof#37` · assertion · 17 词元  

> Normalizing an endpoint's coefficients to sum to one gives a deletion tuple counted by MATH220.

```
Normalizing an endpoint 's coefficients to sum to one gives a deletion tuple counted by MATH220 .
```

**s170** · `proof#37` · assertion · 25 词元 ⚠ hyphen_affix  

> Conversely, dividing the coefficients of a convex combination counted by MATH221 by its positive MATH222-value gives a feasible point with one zero coordinate.

```
Conversely , dividing the coefficients of a convex combination counted by MATH221 by its positive MATH222-value gives a feasible point with one zero coordinate .
```

**s171** · `proof#37` · assertion · 14 词元  

> Hence the left side of REF35 counts precisely the finite endpoints of MATH223.

```
Hence the left side of REF35 counts precisely the finite endpoints of MATH223 .
```

**s172** · `proof#37` · assertion · 23 词元  

> Since the full convex hull excludes zero, we have MATH224 if and only if MATH225 contains a nonzero nonnegative vector MATH226.

```
Since the full convex hull excludes zero , we have MATH224 if and only if MATH225 contains a nonzero nonnegative vector MATH226 .
```

**s173** · `proof#37` · assertion · 7 词元  

> Every such MATH227 is strictly positive.

```
Every such MATH227 is strictly positive .
```

**s174** · `proof#37` · assertion · 25 词元 ⚠ binder_operator  

> Otherwise it uses at most MATH228 vectors, so REF36 and MATH229 imply MATH230, contradicting the exclusion of zero from the convex hull.

```
Otherwise it uses at most MATH228 vectors , so REF36 and MATH229 imply MATH230 , contradicting the exclusion of zero from the convex hull .
```

**s175** · `proof#37` · assertion · 19 词元  

> If MATH231, adding sufficiently large multiples of MATH232 to any solution of MATH233 makes all coordinates positive.

```
If MATH231 , adding sufficiently large multiples of MATH232 to any solution of MATH233 makes all coordinates positive .
```

**s176** · `proof#37` · assertion · 16 词元  

> Since MATH234 is one-dimensional, MATH235 is therefore a ray and has one finite endpoint.

```
Since MATH234 is one-dimensional , MATH235 is therefore a ray and has one finite endpoint .
```

**s177** · `proof#37` · assertion · 15 词元  

> If MATH236, every nonzero vector in MATH237 has both positive and negative coordinates.

```
If MATH236 , every nonzero vector in MATH237 has both positive and negative coordinates .
```

**s178** · `proof#37` · assertion · 7 词元  

> Thus MATH238 is empty or bounded.

```
Thus MATH238 is empty or bounded .
```

**s179** · `proof#37` · assertion · 28 词元  

> Being a closed convex subset of a line and never a singleton, it is empty or a nondegenerate closed segment, with zero or two endpoints.

```
Being a closed convex subset of a line and never a singleton , it is empty or a nondegenerate closed segment , with zero or two endpoints .
```

**s180** · `proof#37` · assertion · 15 词元  

> The number of finite endpoints is therefore odd exactly when MATH239, proving REF37.

```
The number of finite endpoints is therefore odd exactly when MATH239 , proving REF37 .
```

### 8. The contradiction

26 句，373 词元。

**s181** · `prose#39` · assertion · 10 词元 ⚠ hyphen_affix  

> A facet of a MATH240-face is a contained MATH241-face.

```
A facet of a MATH240-face is a contained MATH241-face .
```

**s182** · `prop:face` · assertion · 10 词元 ⚠ binder_operator、constraint_from_trigger、hyphen_affix、relation_chain  

> For every MATH242-face MATH243, where MATH244, MATH245.

```
For every MATH242-face MATH243 , where MATH244 , MATH245 .
```

**s183** · `proof#41` · assertion · 16 词元 ⚠ constraint_from_trigger  

> Apply Lemma REF38, with MATH246, to each monotone path in MATH247 and sum.

```
Apply Lemma REF38 , with MATH246 , to each monotone path in MATH247 and sum .
```

**s184** · `proof#41` · assertion · 13 词元  

> Consecutive labels have a common entry, as required by the lemma.

```
Consecutive labels have a common entry , as required by the lemma .
```

**s185** · `proof#41` · assertion · 23 词元  

> On the left, deleting an internal vertex is paired with exchanging the two coordinate changes immediately before and after that vertex.

```
On the left , deleting an internal vertex is paired with exchanging the two coordinate changes immediately before and after that vertex .
```

**s186** · `proof#41` · assertion · 19 词元  

> The paired paths have exactly the same vertex sequence after deletion, so their contributions cancel modulo two.

```
The paired paths have exactly the same vertex sequence after deletion , so their contributions cancel modulo two .
```

**s187** · `proof#41` · assertion · 18 词元  

> Deleting the first vertex leaves a monotone path in a facet whose new fixed coordinate is MATH248.

```
Deleting the first vertex leaves a monotone path in a facet whose new fixed coordinate is MATH248 .
```

**s188** · `proof#41` · assertion · 15 词元  

> Deleting the last leaves one in a facet whose new fixed coordinate is MATH249.

```
Deleting the last leaves one in a facet whose new fixed coordinate is MATH249 .
```

**s189** · `proof#41` · assertion · 13 词元  

> Every monotone path in a facet extends uniquely in the corresponding way.

```
Every monotone path in a facet extends uniquely in the corresponding way .
```

**s190** · `proof#41` · assertion · 9 词元  

> Thus precisely the left side of REF39 remains.

```
Thus precisely the left side of REF39 remains .
```

**s191** · `proof#41` · assertion · 14 词元  

> The right side is the number of nonzero intersections specified in the proposition.

```
The right side is the number of nonzero intersections specified in the proposition .
```

**s192** · `prose#42` · assertion · 15 词元  

> It remains to check that the selected families MATH250 have the required boundary counts.

```
It remains to check that the selected families MATH250 have the required boundary counts .
```

**s193** · `lem:faces` · assertion · 25 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> For MATH251, a MATH252-face MATH253 is a facet of an odd number of faces from MATH254 if and only if MATH255 or MATH256.

```
For MATH251 , a MATH252-face MATH253 is a facet of an odd number of faces from MATH254 if and only if MATH255 or MATH256 .
```

**s194** · `proof#44` · assertion · 14 词元  

> Read the fixed bits of MATH257 as a binary string of length MATH258.

```
Read the fixed bits of MATH257 as a binary string of length MATH258 .
```

**s195** · `proof#44` · assertion · 14 词元  

> A containing face in MATH259 is obtained by freeing one of these coordinates.

```
A containing face in MATH259 is obtained by freeing one of these coordinates .
```

**s196** · `proof#44` · assertion · 14 词元  

> We therefore count the deletions that leave an alternating string starting with MATH260.

```
We therefore count the deletions that leave an alternating string starting with MATH260 .
```

**s197** · `proof#44` · assertion · 16 词元  

> If the original string alternates starting with MATH261, only deleting the last bit works.

```
If the original string alternates starting with MATH261 , only deleting the last bit works .
```

**s198** · `proof#44` · assertion · 13 词元  

> If it alternates starting with MATH262, only deleting the first works.

```
If it alternates starting with MATH262 , only deleting the first works .
```

**s199** · `proof#44` · assertion · 24 词元  

> Otherwise, a successful deletion must remove a member of the unique equal adjacent pair; deleting either member leaves the same string.

```
Otherwise , a successful deletion must remove a member of the unique equal adjacent pair ; deleting either member leaves the same string .
```

**s200** · `proof#44` · assertion · 13 词元  

> Thus in this case there are either zero or two successful deletions.

```
Thus in this case there are either zero or two successful deletions .
```

**s201** · `proof#44` · assertion · 17 词元  

> The count is odd exactly for the two alternating strings, which describe MATH263 and MATH264.

```
The count is odd exactly for the two alternating strings , which describe MATH263 and MATH264 .
```

**s202** · `proof#45` · assertion · 9 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH265, sum Proposition REF40 over MATH266.

```
For MATH265 , sum Proposition REF40 over MATH266 .
```

**s203** · `proof#45` · assertion · 8 词元 ⚠ binder_operator  

> By the definition of MATH267, MATH268.

```
By the definition of MATH267 , MATH268 .
```

**s204** · `proof#45` · assertion · 10 词元  

> Lemma REF41 identifies exactly the terms with odd multiplicity.

```
Lemma REF41 identifies exactly the terms with odd multiplicity .
```

**s205** · `proof#45` · assertion · 10 词元 ⚠ binder_operator、relation_chain  

> Hence MATH269, where the final equality is REF42.

```
Hence MATH269 , where the final equality is REF42 .
```

**s206** · `proof#45` · assertion · 11 词元  

> This proves REF43 and completes the proof of Theorem REF44.

```
This proves REF43 and completes the proof of Theorem REF44 .
```
