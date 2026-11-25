# 选句标准集：预填稿（150 个命题）

这份文件是 `nlprep/data/selection_gold.jsonl` 的可读版：同样的 150 个命题，每个句子都带原文。**要改的是 JSONL**；这里只用来读和判断。

## 规则（先读这十条）

选句只回答一件事：**这个命题要成立、要读懂，必须留下哪些句子**。规则来自 `SELECTION-PLAN.md` §1，这里按“留什么、丢什么”重写一遍。

| # | 规则 | 留 | 丢 |
|--:|:--|:--|:--|
| 1 | 按命题选，条目并回 | 命题自己的句子；`\begin{enumerate}` 里的条目并回命题 | 不并回正文里的列表（`prose` 的条目） |
| 2 | 按用途归类 | `assertion`、`definition`、`setup`、`notation`、`open` 五类 | `remark`、`proof`、`prose`、`caption`、`acknowledgments` 不作为命题；`main` 这类认不出的进待办 |
| 3 | 未断言另标 | `open`（猜想/问题）保留，但写 `asserted: false` | — |
| 4 | 命题内给每句标角色 | 前提、引导、结论、接续、条目、定义 | 都判不了就写 `other`，**不猜** |
| 5 | 带上正文里的上下文 | 命题之前、同一节或上级节里，`Let/Denote/We denote/Fix/Throughout…` 的句子 | 别节、别处、只是顺带提到的句子 |
| 6 | 约定按作用域生效 | `Throughout/From now on/Unless otherwise` 的句子，作用域是它的节及下级节 | `In this section` 不算全局约定 |
| 7 | 沿引用带上目标 | `\ref` 指向的命题/条目/公式所在句子 | 只是 `\cite` 的外部文献；对不上的标签只记 `unresolved_refs`，**不猜** |
| 8 | 后置定义留在句内 | 句子里有 `, where MATHn` 就标 `has_where`，不另找上下文 | — |
| 9 | 引述与引言重述 | 引言里的命题标 `in_introduction`；后文重合度 ≥0.8 标 `restated_by`，**两条都留** | 标题里的 `\cite` 已丢，`quoted` 一律 `null`，不判定 |
| 10 | 脚注独立保留 | 命题里锚定的、切分已解析的脚注块 | `pending` 的块（浮动体、条件公式）只计数，不带 |

**每一句怎么判 `keep`**：

| 句子 | keep | 理由 |
|:--|:--|:--|
| 命题里的前提、结论、条目 | ✅ | 缺了命题就不完整 |
| 纯公式句、纯引用句 | ✅（跟着前一句） | 公式本身是内容；`role` 记为 `formula`/`reference` |
| 记号、约定、`Fix`、`Let …` 的正文句 | ✅ | 命题里用的符号在这里定义 |
| 与被引目标相关的句子 | ✅ | 规则 7 带上的目标 |
| 致谢、章节导览、图表说明、重复的引言重述 | ❌ | 对形式化没有信息 |
| 与命题无关的旧记号、别节上下文 | ❌ | 带进来只会增加噪声 |

**怎么改**（数据在 `nlprep/data/selection_gold.jsonl`，本文件只读）：

- 每句/每个条目/每条目标都有 `keep`：留 `true`，不留 `false`；
- `role` 不对就改：`premise` 前提、`leadin` 引导（`Then` 单独成句）、`conclusion` 结论、`continuation` 接续（`Moreover` 等）、`item` 条目、`definition` 定义、`formula` 公式句、`reference` 引用句、`other` 判不了；
- 这一条标完：`reviewed` → `true`，`by` → `"person"`。

**怎么定位**：目录编号就是 JSONL 的行号（从 0 起）；`gold_build.py --todo` 列未标行号，`--show 7 --text` 看第 7 条。

图例：✅ = 预填为保留，❌ = 预填为不保留。下面每条前面都是同一套字段。

## 分布

| 用途 | 条数 |
|:--|--:|
| assertion | 110 |
| definition | 25 |
| open | 5 |
| notation | 5 |
| setup | 5 |

## 目录

  0. [2101.12186 · def:slc-type · definition](#1)  reviewed
  1. [2311.17537 · thm.ac.2 · assertion](#2)  reviewed
  2. [1910.00644 · p:case4 · assertion](#3)  reviewed
  3. [1805.08538 · stdmodelprop · assertion](#4)  reviewed
  4. [1905.12404 · theorem#354 · assertion](#5)  reviewed
  5. [2402.19174 · noncombth · assertion](#6)  reviewed
  6. [2209.02607 · p:SG-comeager · assertion](#7)  reviewed
  7. [1506.07375 · lemm:transfer-$t$-structure · assertion](#8)  reviewed
  8. [2001.07080 · lem:lattice-constructions · assertion](#9)  reviewed
  9. [2103.00377 · prop:iBAW-levi · assertion](#10)  reviewed
 10. [2007.04924 · cor:Hdual · assertion](#11)  reviewed
 11. [0708.2512 · pr.mt7 · assertion](#12)  reviewed
 12. [2007.04924 · kite:intro · assertion](#13)  reviewed
 13. [2111.12660 · prop:Kade · assertion](#14)  reviewed
 14. [1309.3267 · c.outtouch · assertion](#15)  reviewed
 15. [2101.12186 · def:kul-period · definition](#16)  reviewed
 16. [1904.09434 · coro:24xa,1 · assertion](#17)  reviewed
 17. [2305.02246 · le-homoclinic · assertion](#18)  reviewed
 18. [2001.07080 · theorem#14 · assertion](#19)  reviewed
 19. [2211.08409 · prop:foamRelations · assertion](#20)  reviewed
 20. [2001.07080 · intro:thm1 · assertion](#21)  reviewed
 21. [1802.02089 · def: order V · definition](#22)  reviewed
 22. [1902.05321 · definition#4 · definition](#23)  reviewed
 23. [2211.08409 · prop:bigradedHopfLink · assertion](#24)  reviewed
 24. [1511.02418 · theorem#27 · assertion](#25)  reviewed
 25. [2209.02607 · th:intro:UMF-kal · assertion](#26)  reviewed
 26. [2405.18713 · thm:skoda-l2-division · assertion](#27)  reviewed
 27. [2108.12785 · CONJ4 · open](#28)  reviewed
 28. [1707.02643 · definition#33 · definition](#29)  reviewed
 29. [2509.03217 · theorem#11 · assertion](#30)  reviewed
 30. [2310.05756 · k=1case · assertion](#31)  reviewed
 31. [1905.12404 · lemma:recoverParEndalgebra · assertion](#32)  reviewed
 32. [2010.02884 · BdM · assertion](#33)  reviewed
 33. [2005.02821 · factorisation · assertion](#34)  reviewed
 34. [1506.07375 · proposition#247 · assertion](#35)  reviewed
 35. [2001.07080 · lem:compact_times_discrete · assertion](#36)  reviewed
 36. [1905.12404 · proposition#199 · assertion](#37)  reviewed
 37. [1907.09403 · lem_abstract · assertion](#38)  reviewed
 38. [2010.02884 · corollary#261 · assertion](#39)  reviewed
 39. [2502.03028 · lem:transitivity_coherence_modulo · assertion](#40)  reviewed
 40. [1707.02643 · prop: unbalanced matching lemma · assertion](#41)  reviewed
 41. [2007.04924 · lem:inC2 · assertion](#42)  reviewed
 42. [1703.07443 · comparison_of_volume · assertion](#43)  reviewed
 43. [1602.03438 · +On_dim_geq_32 · assertion](#44)  reviewed
 44. [2404.14628 · lem:Tenenbaum · assertion](#45)  reviewed
 45. [2004.00523 · prop:monodromy_free · assertion](#46)  reviewed
 46. [2310.05756 · minmax · assertion](#47)  reviewed
 47. [2202.05496 · thm:diff_eqn_thm_1 · assertion](#48)  reviewed
 48. [2202.05496 · prop:Verma_structure · assertion](#49)  reviewed
 49. [2006.04872 · prop:whocares · assertion](#50)  reviewed
 50. [2005.02821 · spectrum · assertion](#51)  reviewed
 51. [2409.01182 · thm · assertion](#52)  reviewed
 52. [2110.07080 · lem5.2 · assertion](#53)  reviewed
 53. [2108.12785 · HN17 · assertion](#54)  reviewed
 54. [2103.00377 · lem:cover-weight · assertion](#55)  reviewed
 55. [1708.05648 · ReifenbergII · assertion](#56)  reviewed
 56. [1907.09403 · thm:L1-CalphaW12 · assertion](#57)  reviewed
 57. [2009.03492 · pro:actionRB · assertion](#58)  reviewed
 58. [2404.14628 · lem:SmallSetEdges · assertion](#59)  reviewed
 59. [2106.09220 · cor:lin2 · assertion](#60)  reviewed
 60. [2101.12186 · theorem#55 · assertion](#61)  reviewed
 61. [2404.14628 · thm:variance · assertion](#62)  reviewed
 62. [1801.01389 · lm:commT0A · assertion](#63)  reviewed
 63. [1809.03803 · thm:4 · assertion](#64)  reviewed
 64. [1612.09194 · letshopeitiscorrect · assertion](#65)  reviewed
 65. [1709.09637 · prop_counting_Dp_fields · assertion](#66)  reviewed
 66. [1904.09434 · theo:30xa,1 · assertion](#67)  reviewed
 67. [1902.05321 · lem:BG · assertion](#68)  reviewed
 68. [2310.05756 · hatcher · assertion](#69)  reviewed
 69. [1502.01141 · ori on even CY · assertion](#70)  reviewed
 70. [1803.02716 · lemm:holder.space.interpolation · assertion](#71)  reviewed
 71. [1809.03803 · prop:major-arc-singular · assertion](#72)  reviewed
 72. [1709.09637 · thm_HIT · assertion](#73)  reviewed
 73. [1912.05938 · prop:asymptoticinfinityY · assertion](#74)  reviewed
 74. [2203.13885 · i0boundedness · assertion](#75)  reviewed
 75. [2012.12019 · t2 · assertion](#76)  reviewed
 76. [1707.02643 · prop:average measure · assertion](#77)  reviewed
 77. [2007.04924 · eq:groth · assertion](#78)  reviewed
 78. [1811.02461 · proposition#245 · assertion](#79)  reviewed
 79. [2007.04924 · lem:point · assertion](#80)  reviewed
 80. [1607.08880 · prop-sum · assertion](#81)  reviewed
 81. [1901.04848 · Prop:NonisotropicDivisorialContraction · assertion](#82)  reviewed
 82. [1508.02032 · est · assertion](#83)  reviewed
 83. [2412.01216 · corpolarweil · assertion](#84)  reviewed
 84. [2310.05756 · classification · assertion](#85)  reviewed
 85. [1309.3267 · l.osym · assertion](#86)  reviewed
 86. [1504.04132 · prop:1 · assertion](#87)  reviewed
 87. [1309.3267 · p.diamond · assertion](#88)  reviewed
 88. [1808.01468 · cor:main · assertion](#89)  reviewed
 89. [1612.09194 · lm:convolve-bound · assertion](#90)  reviewed
 90. [1901.04848 · prop: fake or non-walls · assertion](#91)  reviewed
 91. [1506.07375 · corr:preliminary-hurewicz · assertion](#92)  reviewed
 92. [2409.01182 · lemmaH1 · assertion](#93)  reviewed
 93. [2008.02221 · pre.t2 · assertion](#94)  reviewed
 94. [2012.12019 · t2.3 · assertion](#95)  reviewed
 95. [1904.09434 · prop:29xp,1 · assertion](#96)  reviewed
 96. [2306.04007 · prop:ha · assertion](#97)  reviewed
 97. [2108.12785 · baco5 · assertion](#98)  reviewed
 98. [2107.09942 · lemma:caminsBranca1c · assertion](#99)  reviewed
 99. [1905.12404 · lemma:recoverDx · assertion](#100)  reviewed
100. [1901.04848 · Thm:application1 · assertion](#101)  reviewed
101. [1905.12404 · lemma:preserveR1 · assertion](#102)  reviewed
102. [1808.01468 · lem:io-kap · assertion](#103)  reviewed
103. [1707.02643 · P:2 · assertion](#104)  reviewed
104. [2203.13885 · quotientcriterion · assertion](#105)  reviewed
105. [2005.02821 · weight_comp · assertion](#106)  reviewed
106. [1702.02560 · thm1 · assertion](#107)  reviewed
107. [2004.00523 · theorem#74 · assertion](#108)  reviewed
108. [1803.02716 · theo:curvature.estimate · assertion](#109)  reviewed
109. [2006.04872 · observation#250 · assertion](#110)  reviewed
110. [2401.04000 · cor:compare · assertion](#111)  reviewed
111. [2404.14628 · lem:SmallPrime · assertion](#112)  reviewed
112. [2402.19174 · theorem#144 · assertion](#113)  reviewed
113. [1706.03645 · prop:infty_injective_obj · assertion](#114)  reviewed
114. [1805.08538 · locmodelprop · assertion](#115)  reviewed
115. [1905.12404 · prop:basicTransPresentation · assertion](#116)  reviewed
116. [1707.02643 · definition#201 · definition](#117)  reviewed
117. [1709.09637 · definition#34 · definition](#118)  reviewed
118. [2108.12785 · definition#284 · definition](#119)  reviewed
119. [1511.02418 · definition#218 · definition](#120)  reviewed
120. [2009.03492 · definition#148 · definition](#121)  reviewed
121. [1511.02418 · definition#419 · definition](#122)  reviewed
122. [2505.00943 · definition#46 · definition](#123)  reviewed
123. [1612.09194 · defrationalint · definition](#124)  reviewed
124. [2006.04872 · definition#61 · definition](#125)  reviewed
125. [2211.08409 · definition#191 · definition](#126)  reviewed
126. [2004.00523 · definition#133 · definition](#127)  reviewed
127. [2101.12186 · moduli-conditions · definition](#128)  reviewed
128. [1509.07711 · def_negligible · definition](#129)  reviewed
129. [1901.04848 · definition#41 · definition](#130)  reviewed
130. [2502.03028 · defn:linear-rewriting-system-modulo · definition](#131)  reviewed
131. [2101.12186 · exact-sequence · definition](#132)  reviewed
132. [2101.12186 · definition#333 · definition](#133)  reviewed
133. [2101.12186 · gm-mod · definition](#134)  reviewed
134. [2008.02221 · def.d1 · definition](#135)  reviewed
135. [2106.09220 · defn:norm0 · definition](#136)  reviewed
136. [2108.12785 · CONJ2 · open](#137)  reviewed
137. [1903.09490 · c.Hirs · open](#138)  reviewed
138. [2108.12785 · cst1 · open](#139)  reviewed
139. [1610.04424 · schrconj1 · open](#140)  reviewed
140. [2008.02221 · main.n1 · notation](#141)  reviewed
141. [2502.03028 · term:i_strand · notation](#142)  reviewed
142. [2502.03028 · notation#172 · notation](#143)  reviewed
143. [2007.04924 · convention#265 · notation](#144)  reviewed
144. [1811.02461 · notation#157 · notation](#145)  reviewed
145. [1805.08538 · openetale · setup](#146)  reviewed
146. [2008.02221 · nor.s1 · setup](#147)  reviewed
147. [2004.00523 · assumption#57 · setup](#148)  reviewed
148. [2103.00377 · assumption:stabilizer-extend · setup](#149)  reviewed
149. [1709.09637 · KM_condition_composed · setup](#150)  reviewed

---

<a id="1"></a>
### 1. 2101.12186 · `def:slc-type` · definition · 已标

**位置**：Recognizable divisors　**节路径**：[29]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s886` |  | The conditions in Theorem REF218 are roughly in increasing order of strength. |
| 之前第 1 句 | `s887` |  | As such, we use condition (5) in the proof of Theorem REF219, but use condition (1) in the proof of Theorem REF220. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s888` | premise (前提) | ✅ | Let MATH2074 be a stable degeneration of K3 pairs. |
| `s889` | definition (定义) | ✅ | The slc combinatorial type is the data of: |

**条目**（并回本命题）：

- `def:slc-type/item2` ✅
  - `s890` 1. The deformation types of the quasipolarized minimal resolutions MATH2075 of each component, where MATH2076, and
- `def:slc-type/item3` ✅
  - `s891` 2. the combinatorics MATH2077 of the singular strata.

---

<a id="2"></a>
### 2. 2311.17537 · `thm.ac.2` · assertion · 已标

**位置**：Introduction > Accelerations　**节路径**：[1, 2]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s50` |  | Hence the monotonicity on singular values therefore Lyapunov exponents provides that MATH112. |
| 之前第 4 句 | `s51` |  | In particular, for any MATH113-cocycle, as determinant is identically MATH114, we have MATH115. |
| 之前第 3 句 | `s52` |  | As singular values MATH116 come in pairs, we deduce that nonzero accelerations are in pairs MATH117. |
| 之前第 2 句 | `s53` |  | Hence the acceleration vector must be in the form MATH118, i.e., essentially has one variable. |
| 之前第 1 句 | `s54` |  | We find that, contrary to the MATH119 case, the acceleration determines the dynamics of analytic one-frequency MATH120 cocycles. |
| 之后第 1 句 | `s58` |  | We say MATH133 satisfies a Diophantine condition DC(MATH134) if MATH135 and MATH136, where MATH137, where MATH138 represents the distance to the nearest integer for a real number. |
| 之后第 2 句 | `s59` |  | Furthermore, we say that MATH139 is recurrent Diophantine if there exist some MATH140 such that MATH141 for infinitely many MATH142, where MATH143 is the Gauss map defined by MATH144 and MATH145 denotes the fractional part of MATH146. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s55` | premise (前提) | ✅ | Let MATH121 and MATH122, then we have the following: |

**条目**（并回本命题）：

- `thm.ac.2/item2` ✅
  - `s56` 1. MATH123 if and only if MATH124 is MATH125-almost reducible, i.e., the closure of the analytic conjugate class of MATH126 contains a constant cocycle.
- `thm.ac.2/item3` ✅
  - `s57` 2. Assuming additionally that MATH127, if MATH128, then MATH129 is MATH130-conjugate to MATH131, for some MATH132.

**上下文**：

- `s5` 记号引入（❌）
  > Let MATH2 and MATH3 be an orientation-preserving MATH4 homeomorphism, where MATH5.
- `s18` 记号引入（❌）
  > Let MATH30 be a Lie-subgroup of MATH31.
- `s34` 记号引入（✅）
  > Let MATH74 for MATH75.

---

<a id="3"></a>
### 3. 1910.00644 · `p:case4` · assertion · 已标

**位置**：Proof of Theorem t:main > Symplectic groups　**节路径**：[2, 4]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s250` | premise (前提) | ✅ | Let MATH608 be an almost simple group with socle MATH609, where MATH610 is even, and let MATH611 be subgroups satisfying the conditions in Case MATH612 of Table MATH613. |

**条目**（并回本命题）：

- `p:case4/item2` ✅
  - `s251` (i) If MATH614, then MATH615 is divisible by MATH616.
- `p:case4/item3` ✅
  - `s252` (ii) If MATH617 and MATH618, then MATH619 with MATH620.

**上下文**：

- `s1` 记号引入（❌）
  > Let MATH1 be a finite almost simple group with socle MATH2.
- `s175` 记号引入（✅）
  > Let MATH346 be a prime power and let MATH347 be an integer.

---

<a id="4"></a>
### 4. 1805.08538 · `stdmodelprop` · assertion · 已标

**位置**：Generalisations of derived rings > EFC-Differential graded algebras　**节路径**：[6, 9]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s178` | conclusion (结论) | ✅ | There is a cofibrantly generated model structure (which we call the standard model structure) on the category of non-negatively graded MATH497-DGAs in which a morphism MATH498 is |
| `s181` | continuation (接续) | ✅ | There is also a model structure for simplicial EFC MATH499-algebras in which weak equivalences are MATH500-isomorphisms and fibrations are Kan fibrations, and Dold-Kan normalisation combines with the Eilenberg-Zilber shuffle product REF64 to give a right Quillen equivalence MATH501 from simplicial EFC MATH502-algebras to our standard model structure. |

**条目**（并回本命题）：

- `stdmodelprop/item2` ✅
  - `s179` 1. a weak equivalence if it is a quasi-isomorphism;
- `stdmodelprop/item3` ✅
  - `s180` 2. a fibration if it is surjective in strictly positive chain degrees.

**上下文**：

- `s167` 约定（✅）
  > From now on, we fix a rational Fermat theory MATH459.

**约定**：

- `s167` 作用域 [6, 9] ✅
  > From now on, we fix a rational Fermat theory MATH459.

---

<a id="5"></a>
### 5. 1905.12404 · `theorem#354` · assertion · 已标

**位置**：Isomorphisms between moduli spaces of parabolic vector bundles　**节路径**：[7]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s1381` |  | Therefore, it is an isomorphism of MATH3712 torsors that preserves the nilpotent cone. |
| 之前第 4 句 | `s1382` | 是 | Let MATH3713 denote the subset of nilpotent matrices. |
| 之前第 3 句 | `s1383` |  | Then, let us denote by MATH3714 the subgroup of invertible linear transformations of MATH3715 which preserve the nilpotent matrices. |
| 之前第 2 句 | `s1384` |  | As MATH3716 preserves the nilpotent cone, it is an isomorphism of MATH3717-torsors. |
| 之前第 1 句 | `s1385` |  | Now, we can use the following theorem from Botta, Pierce and Watkins REF173, |
| 之后第 1 句 | `s1390` |  | Using the computation in REF174, we know that MATH3724 is generated by inner automorphisms and the map MATH3725. |
| 之后第 2 句 | `s1391` |  | Therefore, we conclude that MATH3726. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1386` | conclusion (结论) | ✅ | The group MATH3718 is generated by |

**条目**（并回本命题）：

- `theorem#354/item2` ✅
  - `s1387` 1. Inner automorphisms MATH3719
- `theorem#354/item3` ✅
  - `s1388` 2. The maps MATH3720 for some MATH3721
- `theorem#354/item4` ✅
  - `s1389` 3. The map MATH3722 that sends a matrix MATH3723 to its transpose

**上下文**：

- `s1046` 记号引入（❌）
  > Let MATH2788 be an isomorphism between the moduli space of parabolic vector bundles of rank MATH2789, determinant MATH2790 and weight system MATH2791 over MATH2792 and the moduli space of parabolic vector bundles of rank MATH2793, determinant MATH2794 and weight system MATH2795 over MATH2796.
- `s1077` 记号引入（❌）
  > Let MATH2876 For each MATH2877, let MATH2878 be closure of the subset of singular curves which are singular over the point MATH2879.
- `s1118` 记号引入（❌）
  > Let MATH2977 be the subset of spectral curves which are singular over each MATH2978.
- `s1132` 记号引入（❌）
  > Let us consider the following intersection variety constructed as a disjoint union of the slices MATH3013 MATH3014
- `s1145` 记号引入（❌）
  > Let MATH3047 and MATH3048 be the canonical projections.
- `s1382` 记号引入（✅）
  > Let MATH3713 denote the subset of nilpotent matrices.

---

<a id="6"></a>
### 6. 2402.19174 · `noncombth` · assertion · 已标

**位置**：Decomposition results > Another decomposition result　**节路径**：[5, 8]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 4 句 | `s263` |  | These are the bracketed permutations that can't be obtained from an MATH682-comb (REF99) by just using the antisymmetry relations and not the generalized Jacobi relations. |
| 之前第 3 句 | `s264` |  | For MATH683, let MATH684 be the submodule of MATH685 spanned by the non-combs in MATH686. |
| 之前第 2 句 | `s265` |  | The next result shows that in order to obtain the decomposition of MATH687 into irreducibles, we need only focus on the submodule spanned by non-combs. |
| 之前第 1 句 | `s266` |  | This will play a crucial role in the proof of Theorem REF100 given in Section REF101. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s267` | premise (前提) | ✅ | For all MATH688, let MATH689 be the submodule of MATH690 spanned by the non-combs in MATH691. |
| `s268` | leadin (引导) | ✅ | Then |

**条目**（并回本命题）：

- `noncombth/item2` ✅
  - `s269` 1. the multiplicity of MATH692 in MATH693 is 1
- `noncombth/item3` ✅
  - `s270` 2. MATH694
- `noncombth/item4` ✅
  - `s271` 3. MATH695 if and only if MATH696.

**上下文**：

- `s260` 记号引入（✅）
  > We say that a bracketed permutation MATH676 is a non-comb if either

**约定**：

- `s16` 作用域 [] ✅
  > Throughout this paper, all vector spaces are taken over a field of characteristic MATH17, say MATH18.

---

<a id="7"></a>
### 7. 2209.02607 · `p:SG-comeager` · assertion · 已标

**位置**：Preliminaries on topological dynamics　**节路径**：[3]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 4 句 | `s195` | 是 | A flow MATH348 such that MATH349 is called maximally highly proximal, or MHP. |
| 之前第 3 句 | `s196` |  | Maximally highly proximal flows were extensively studied by Zucker REF83. |
| 之前第 2 句 | `s197` |  | If MATH350 is a closed subgroup of MATH351, then the flow MATH352 is always MHP (see REF84*Subsection 3.2.1). |
| 之前第 1 句 | `s198` |  | There is an important connection between Samuel compactifications of homogeneous spaces and universal highly proximal extensions of flows with a comeager orbit. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s199` | premise (前提) | ✅ | Let MATH353 be a Polish group and let MATH354 be a MATH355-flow with a comeager orbit MATH356. |
| `s200` | leadin (引导) | ✅ | Then: |
| `s204` | continuation (接续) | ✅ | In particular, any factor map MATH364 is almost 1-to-1. |

**条目**（并回本命题）：

- `p:SG-comeager/item2` ✅
  - `s201` 1. MATH357;
- `p:SG-comeager/item3` ✅
  - `s202` 2. Any highly proximal extension of MATH358 is almost 1-to-1;
- `p:SG-comeager/item4` ✅
  - `s203` 3. If MATH359 is moreover minimal, then for any two factor maps MATH360, there is an automorphism MATH361 of MATH362 such that MATH363.

**上下文**：

- `s108` 记号引入（❌）
  > Let MATH170 be a topological group.
- `s110` 记号引入（✅）
  > A MATH174-flow is called minimal if every orbit is dense.
- `s113` 记号引入（❌）
  > It is called the universal minimal flow (UMF for short) of MATH178 and we will denote it by MATH179.
- `s115` 记号引入（❌）
  > Following REF67, we say that a Polish group MATH182 is CAP if MATH183 is metrizable.
- `s121` 记号引入（❌）
  > Let MATH199 be a closed subgroup of MATH200.
- `s126` 记号引入（❌）
  > We say that MATH221 is presyndetic if for every open MATH222, there exists a finite set MATH223 such that MATH224.
- `s186` 记号引入（✅）
  > We say that MATH330 is almost 1-to-1 whenever the set MATH331 is comeager.
- `s195` 记号引入（✅）
  > A flow MATH348 such that MATH349 is called maximally highly proximal, or MHP.

---

<a id="8"></a>
### 8. 1506.07375 · `lemm:transfer-$t$-structure` · assertion · 已标

**位置**：The Abstract Hurewicz Theorem　**节路径**：[3]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s187` |  | Thus MATH207 is MATH208-exact (it is in fact the Eilenberg-MacLane spectrum functor). |
| 之前第 4 句 | `s188` |  | From Lemma REF660 and Theorem REF661 we conclude now that for REF110 we have MATH209 (recall that REF111 is an isomorphism). |
| 之前第 3 句 | `s189` |  | Constructing t -structures. |
| 之前第 2 句 | `s190` |  | In Section REF662 we will have the need of transferring MATH210-structures to localisations. |
| 之前第 1 句 | `s191` |  | The following Lemma applies in many situations where the homotopy objects are computed as homotopy sheaves, as will always be the case for us. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s192` | premise (前提) | ✅ | Let MATH211 be a compactly generated triangulated MATH212-category with coproducts, MATH213 a set of compact generators. |
| `s193` | premise (前提) | ✅ | Let MATH214 be a colocalising subcategory with left adjoint MATH215. |
| `s194` | premise (前提) | ✅ | Assume the following: |
| `s201` | conclusion (结论) | ✅ | Then MATH225 has a unique MATH226-structure such that MATH227 is MATH228-exact. |

**条目**（并回本命题）：

- `lemm:transfer-$t$-structure/item2` ✅
  - `s195` (a) MATH216,
- `lemm:transfer-$t$-structure/item3` ✅
  - `s196` (b) if MATH217 is a morphism in MATH218 such that for all MATH219 the induced map MATH220 is surjective, then MATH221 is also surjective,
- `lemm:transfer-$t$-structure/item4` ✅
  - `s197` (c) the MATH222-structure is non-degenerate,
- `lemm:transfer-$t$-structure/item5` ✅
  - `s198` (d) homotopy objects commute with directed homotopy colimits,
- `lemm:transfer-$t$-structure/item6` ✅
  - `s199` (e) MATH223 preserves compact objects,
- `lemm:transfer-$t$-structure/item7` ✅
  - `s200` (f) MATH224.

**上下文**：

- `s142` 记号引入（✅）
  > It is called the heart of the MATH115-category MATH116.
- `s146` 记号引入（✅）
  > Recall that a triangulated functor MATH122 between MATH123-categories is called right-t-exact (respectively left-t-exact) if MATH124 (respectively if MATH125).
- `s147` 记号引入（✅）
  > It is called t-exact if it is both left and right MATH126-exact.
- `s184` 记号引入（❌）
  > We write REF108.

---

<a id="9"></a>
### 9. 2001.07080 · `lem:lattice-constructions` · assertion · 已标

**位置**：Locally compact abelian groups and their automorphisms　**节路径**：[4]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s134` | 是 | Denote by MATH249 the Pontryagin dual of MATH250. |
| 之前第 4 句 | `s135` |  | If MATH251 is a closed subgroup of MATH252, the set MATH253 is a closed subgroup of MATH254 called the annihilator of MATH255. |
| 之前第 3 句 | `s136` |  | If MATH256 is a lattice in MATH257, then MATH258 is a lattice in MATH259 REF66. |
| 之前第 2 句 | `s137` |  | A proof of the following formula is found in REF67: MATH260. |
| 之前第 1 句 | `s138` |  | We will need the following lemma later, which contains elementary observations on lattices in LCA groups. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s139` | leadin (引导) | ✅ | The following hold: |
| `s141` | conclusion (结论) | ✅ | Then MATH263 is a lattice in MATH264 if and only if MATH265 is a lattice in MATH266. |
| `s143` | premise (前提) | ✅ | Let MATH269 be a lattice in MATH270. |
| `s144` | conclusion (结论) | ✅ | Then MATH271 is a lattice in MATH272. |
| `s145` | continuation (接续) | ✅ | In particular, this applies when MATH273 is a compact subgroup of MATH274 and MATH275 is the quotient map MATH276. |
| `s147` | conclusion (结论) | ✅ | Then MATH279 is a lattice in MATH280 if and only if MATH281 is a lattice in MATH282. |

**条目**（并回本命题）：

- `lem:lattice-constructions/item2` ✅
  - `s140` (i) Let MATH261 be a sequence of closed subgroups such that MATH262 is compact.
- `lem:lattice-constructions/item3` ✅
  - `s142` (ii) Let MATH267 be an open surjective map such that MATH268 is compact.
- `lem:lattice-constructions/item4` ✅
  - `s146` (iii) Let MATH277 be a sequence of closed subgroups such that MATH278 is finite.

**上下文**：

- `s123` 约定（✅）
  > Throughout the paper, we will assume, unless otherwise stated, that MATH221 is a locally compact (Hausdorff) abelian group.
- `s126` 记号引入（❌）
  > We write the group operation multiplicatively and we denote by MATH223 the identity element of MATH224.
- `s129` 记号引入（✅）
  > A closed subgroup MATH233 of MATH234 is called cocompact if the quotient group MATH235 is compact.
- `s134` 记号引入（❌）
  > Denote by MATH249 the Pontryagin dual of MATH250.

**约定**：

- `s123` 作用域 [4] ✅
  > Throughout the paper, we will assume, unless otherwise stated, that MATH221 is a locally compact (Hausdorff) abelian group.

---

<a id="10"></a>
### 10. 2103.00377 · `prop:iBAW-levi` · assertion · 已标

**位置**：Reduction to quasi-isolated blocks > Going to Levi subgroups　**节路径**：[20, 21]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s621` |  | We abbreviate MATH1789, MATH1790, MATH1791, MATH1792 to MATH1793, MATH1794, MATH1795, MATH1796 respectively. |
| 之前第 1 句 | `s625` | 是 | We denote by MATH1803 the union of the MATH1804, where MATH1805 runs through the blocks of MATH1806 in MATH1807. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s626` | premise (前提) | ✅ | Assume that the following hold. |
| `s627` | item (条目) | ✅ | (i) |
| `s635` | conclusion (结论) | ✅ | Then any block MATH1839 in MATH1840 is BAW-good. |

**条目**（并回本命题）：

- `prop:iBAW-levi/item3` ✅
  - `s628` (a) In every MATH1808-orbit of MATH1809 there exists a Brauer character MATH1810 such that MATH1811 and MATH1812 extends to MATH1813.
- `prop:iBAW-levi/item4` ✅
  - `s629` (b) For any weight MATH1814, the weight character MATH1815 extends to MATH1816.
- `prop:iBAW-levi/item5` ✅
  - `s630` (ii) There exists a blockwise MATH1817-equivariant bijection MATH1818.
- `prop:iBAW-levi/item6` ✅
  - `s631` (iii) There exists a blockwise MATH1819-equivariant bijection MATH1820 such that
- `prop:iBAW-levi/item7` ✅
  - `s632` (a) for any MATH1821 and MATH1822, if MATH1823 extends to a subgroup MATH1824 of MATH1825, then MATH1826 extends to MATH1827,
- `prop:iBAW-levi/item8` ✅
  - `s633` (b) MATH1828 for any MATH1829.
- `prop:iBAW-levi/item9` ✅
  - `s634` (iv) For every MATH1830, MATH1831 and MATH1832, MATH1833 the following hold: MATH1834, where MATH1835 is the Clifford correspondent of MATH1836 and MATH1837 is the Clifford correspondent of MATH1838.

**上下文**：

- `s615` 记号引入（✅）
  > Let MATH1764 be a regular embedding as in REF185.
- `s620` 记号引入（✅）
  > Let MATH1788.
- `s625` 记号引入（✅）
  > We denote by MATH1803 the union of the MATH1804, where MATH1805 runs through the blocks of MATH1806 in MATH1807.

---

<a id="11"></a>
### 11. 2007.04924 · `cor:Hdual` · assertion · 已标

**位置**：Decategorification of the X(\mathbb{T}) -equivariant GIT {\mathcal H} -schober > Duality　**节路径**：[62, 63]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s757` | conclusion (结论) | ✅ | From Lemma REF319 REF320 we obtain a canonical duality isomorphism in MATH1700 MATH1701, where MATH1702 is like in REF321, and MATH1703 denotes the twist of the MATH1704-action by the automorphism MATH1705 for MATH1706. |

**带上的目标**：

- unit `lem:groth2`（）✅
  - `s750` Whence MATH1683 is a perfect duality between MATH1684 and MATH1685.
  - `s752` The same holds for the pair MATH1691 for MATH1692, MATH1693.
- formula `eq:dualK01`（MATH1492）✅
  - `s672` Concretely, MATH1492

---

<a id="12"></a>
### 12. 0708.2512 · `pr.mt7` · assertion · 已标

**位置**：Another expression of the set \Phi_d^{-1}(\bar{\lambda})　**节路径**：[4]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s285` | conclusion (结论) | ✅ | The assertion (REF199) in Main Theorem REF200 holds. |

**约定**：

- `s62` 作用域 [] ✅
  > Throughout this paper, we always denote by MATH144 the equivalence class of MATH145 in MATH146, i.e., MATH147, and never denote the complex conjugate of MATH148.

---

<a id="13"></a>
### 13. 2007.04924 · `kite:intro` · assertion · 已标

**位置**：Introduction > Kite's result　**节路径**：[1, 6]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s68` |  | The singular locus of the GKZ system on MATH134 is defined by the so-called principal MATH135-discriminant MATH136 REF52. |
| 之前第 1 句 | `s69` |  | This paper started with following beautiful observation in REF53. |
| 之后第 1 句 | `s71` |  | This immediately suggests the question: |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s70` | conclusion (结论) | ✅ | The image of MATH137 (see §REF54) in MATH138 is, up to a translation MATH139 (see §REF55), equal to MATH140, the vanishing locus of MATH141. |

---

<a id="14"></a>
### 14. 2111.12660 · `prop:Kade` · assertion · 已标

**位置**：Limits of measures and Serre's example > The limit of Smyth's method　**节路径**：[9, 10]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s722` |  | In the case that MATH1911 is a large square, the optimization problem of Proposition REF318 approximately reduces to the trace problem. |
| 之前第 1 句 | `s723` |  | Specifically, we have the following result, whose argument follows the proof of REF319. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s724` | premise (前提) | ✅ | Define MATH1912 as in Example REF320. |
| `s725` | conclusion (结论) | ✅ | Given any MATH1913, there is MATH1914 so that, for any square prime power MATH1915 satisfying MATH1916, there are infinitely many MATH1917-simple abelian varieties satisfying MATH1918 and infinitely many more satisfying MATH1919. |

---

<a id="15"></a>
### 15. 1309.3267 · `c.outtouch` · assertion · 已标

**位置**：Tiles　**节路径**：[20]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s543` |  | In particular, we also have that MATH1325 and MATH1326 are both proper Descartes quadruples for some MATH1327 where MATH1328 is the Soddy twin of MATH1329, and by induction, we may assume Lemma REF195 holds for both of these quadruples. |
| 之前第 4 句 | `s544` |  | For the sake of clarity and brevity, Claims REF196 and REF197 below are stated with the aid of Figure REF198 and Figure REF199, respectively. |
| 之前第 3 句 | `s545` |  | For the purposes of the statements of the claims, tiles MATH1330 (from among the MATH1331 and MATH1332, or MATH1333, MATH1334 and MATH1335 labeled in the figure) are considered to be drawn adjacently if their corresponding regions in the figure overlap or share some portion of their boundaries as drawn. |
| 之前第 2 句 | `s546` |  | (MATH1336 and MATH1337 in Figure REF200 are the only tiles drawn with overlap.) |
| 之前第 1 句 | `s547` |  | In the course of our proof of Lemma REF201, we will be verifying that the basic tile layout in the figure is correct. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s548` | conclusion (结论) | ✅ | If MATH1338 is a triple of adjacent labelled tiles in Figure REF202, not all of which are contained in MATH1339, then the MATH1340 form a touching triple, unless MATH1341, in which case the MATH1342's are pairwise intersecting squares. |

**上下文**：

- `s474` 记号引入（✅）
  > We say that MATH1120 and MATH1121 touch if they are non-overlapping and MATH1122 is a simple path of MATH1123 with at least two vertices.
- `s475` 记号引入（✅）
  > We say that three tiles form a touching triple of tiles if they are pairwise touching, and share exactly one common boundary vertex.
- `s481` 记号引入（✅）
  > If MATH1134 is degenerate, we say that MATH1135 touch if MATH1136.
- `s483` 记号引入（✅）
  > Let a prototile MATH1139 be a set of squares MATH1140, and, if empty, have MATH1141 assigned as a singleton in MATH1142 (compared with the definition of a tile, we are dropping the requirement that MATH1143 is a topological disk).
- `s489` 记号引入（✅）
  > When a prototile MATH1171 for a circle MATH1172 satisfies the definition of a tile (i.e., MATH1173 is a topological disk), we say that MATH1174 is a tile for MATH1175.
- `s490` 记号引入（✅）
  > Given a tile MATH1176 for a circle MATH1177 with MATH1178, we say MATH1179 is a subtile of MATH1180 if MATH1181 is one of the tiles in the decomposition (REF161) for MATH1182.

---

<a id="16"></a>
### 16. 2101.12186 · `def:kul-period` · definition · 已标

**位置**：The period map > Markings of Kulikov surfaces　**节路径**：[12, 14]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s291` |  | The notion of a marking naturally extends to equisingular families MATH571 of Kulikov surfaces using local systems. |
| 之前第 1 句 | `s292` |  | We can now define the period map: |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s293` | premise (前提) | ✅ | Let MATH572 be a family of marked MATH573-semistable Kulikov surfaces. |
| `s294` | definition (定义) | ✅ | The period map is defined by MATH574. |
| `s295` | definition (定义) | ✅ | Here MATH575 comes from the exponential exact sequence as in Section REF96, MATH576 is the universal marked elliptic curve MATH577, and MATH578 is the quotient map MATH579 induced by the ordered basis MATH580 of MATH581 (the first element MATH582 of the basis is sent to MATH583). |

**上下文**：

- `s284` 记号引入（✅）
  > Let MATH557 denote a model for MATH558 in MATH559.

---

<a id="17"></a>
### 17. 1904.09434 · `coro:24xa,1` · assertion · 已标

**位置**：Constructions > Nesting of Yoccoz pieces.　**节路径**：[10, 18]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之后第 2 句 | `s277` |  | Lyapunov exponent. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s275` | conclusion (结论) | ✅ | If a component of the domain of MATH620 is contained in MATH621, the domain of univalent extension onto MATH622 mentioned in Proposition REF119 is disjoint from the external ray which lands at MATH623. |

---

<a id="18"></a>
### 18. 2305.02246 · `le-homoclinic` · assertion · 已标

**位置**：Existence of a suitable open subset in End_d^k > Higher dimensions and degrees　**节路径**：[26, 29]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s1287` |  | As a consequence, generically MATH3777 has plenty of homoclinic points. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1288` | conclusion (结论) | ✅ | The set of parameters in MATH3778 where Assumption REF404 holds is open and dense. |

**上下文**：

- `s1233` 记号引入（✅）
  > Let MATH3571 and MATH3572.
- `s1234` 记号引入（❌）
  > We denote by MATH3573 the homogeneous coordinates on MATH3574 and we will mainly work in the affine chart MATH3575.

---

<a id="19"></a>
### 19. 2001.07080 · `theorem#14` · assertion · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s48` |  | We establish this result using a particular description of the Feichtinger algebra, see REF25, and a similar continuity result for MATH81 already proved in REF27, see REF26. |
| 之前第 4 句 | `s49` |  | To give examples of applications of REF28 to groups other than MATH82, we introduce a class of groups which we call higher dimensional MATH83-adeles. |
| 之前第 3 句 | `s50` |  | These groups are built from a global field MATH84, a set MATH85 of finite places on MATH86 and a natural number MATH87. |
| 之前第 2 句 | `s51` |  | If MATH88 is the set of all finite places on MATH89 and MATH90, one recovers the usual adele ring of MATH91, and if MATH92 and MATH93, one recovers MATH94. |
| 之前第 1 句 | `s52` |  | We apply REF29 to all of these groups when MATH95, and the following is the statement for the higher dimensional full adele ring over the rationals: |
| 之后第 1 句 | `s56` |  | Our second main goal is to link the deformation result in REF31 to The Balian-Low theorem for locally compact abelian groups. |
| 之后第 2 句 | `s57` |  | In the Euclidean setting, the Balian-Low theorem is a cornerstone of time-frequency analysis, and concerns the nonexistence of well-localized Gabor frames at the critical density. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s53` | premise (前提) | ✅ | Let MATH96 denote the rational adele ring, and identify MATH97 with its diagonal copy inside MATH98 (see REF30). |
| `s54` | conclusion (结论) | ✅ | Then any lattice MATH99 in MATH100 is of the form MATH101 for a collection of matrices MATH102 where MATH103, MATH104, with MATH105 for all but finitely many primes MATH106. |
| `s55` | continuation (接续) | ✅ | Moreover, if MATH107 is a Gabor frame with MATH108 as above, then there exist open neighbourhoods MATH109 of MATH110, MATH111 of MATH112, MATH113 prime, with MATH114 for all but finitely many MATH115, and a neighbourhood MATH116 of MATH117 in MATH118 such that MATH119 is a Gabor frame whenever MATH120 and MATH121. |

---

<a id="20"></a>
### 20. 2211.08409 · `prop:foamRelations` · assertion · 已标

**位置**：Generalities on colored \mathfrak{sl}(N) homology > Foam evaluation and MOY calculus　**节路径**：[9, 12]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s272` |  | We record some local relations for foams. |
| 之前第 2 句 | `s273` |  | These are relations on morphisms in MATH684 where the web-boundary MATH685 depends on the given relation. |
| 之前第 1 句 | `s274` |  | Most of these relations are drawn from REF77, though some are drawn from REF78 and require checking that they hold equivariantly, which is done in REF79. |
| 之后第 1 句 | `s290` |  | Let MATH717 be integers satisfying MATH718 and MATH719, and consider the web MATH720 and the foam MATH721 given in Figure REF81. |
| 之后第 2 句 | `s291` |  | Note that MATH722 is independent of MATH723. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s275` | reference (引用句) | ✅ | REF7 |
| `s277` | conclusion (结论) | ✅ | If MATH686 is a partition in MATH687, then MATH688where MATH689 is interpreted as linear combinations of collections of dots as in Remark REF80. |
| `s279` | formula (公式句) | ✅ | MATH690 |
| `s281` | conclusion (结论) | ✅ | If MATH691 and MATH692, then MATH693where MATH694 is MATH695 if MATH696 and is MATH697 otherwise. |
| `s283` | formula (公式句) | ✅ | MATH698 |
| `s285` | conclusion (结论) | ✅ | If MATH699 is a partition with at most MATH700 parts, then MATH701where the sum is over partitions MATH702 where MATH703 has at most MATH704 parts and MATH705 has at most MATH706 parts. |
| `s286` | definition (定义) | ✅ | The numbers MATH707 are the Littlewood-Richardson coefficients. |

**条目**（并回本命题）：

- `prop:foamRelations/item2` ✅
  - `s276` 1. Sphere relations.
- `prop:foamRelations/item3` ✅
  - `s278` 2. Thick nilHecke relations.
- `prop:foamRelations/item4` ✅
  - `s280` 3. Blister relations.
- `prop:foamRelations/item5` ✅
  - `s282` 4. Matveev-Piergalini relations.
- `prop:foamRelations/item6` ✅
  - `s284` 5. Dot-migration relations.
- `prop:foamRelations/item7` ✅
  - `s287` 6. The following relation holds: MATH708
- `prop:foamRelations/item8` ✅
  - `s288` 7. The following relation holds: MATH709
- `prop:foamRelations/item9` ✅
  - `s289` 8. If MATH710 and MATH711, then MATH712where MATH713 is MATH714 if MATH715 and is MATH716 otherwise.

**上下文**：

- `s233` 记号引入（✅）
  > Let MATH585 and MATH586 be MATH587 webs having the same boundary.
- `s236` 记号引入（✅）
  > Define MATH601 where a finite sum MATH602 is declared to be equivalent to zero if MATH603 for every foam MATH604 from MATH605 to MATH606.

---

<a id="21"></a>
### 21. 2001.07080 · `intro:thm1` · assertion · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s39` |  | In the general context of a locally compact abelian group MATH60, there is a natural topology on the automorphism group MATH61, called the Braconnier topology. |
| 之前第 4 句 | `s40` |  | First introduced by Braconnier in REF19, it is a topology defined in such a way that the operations of composition and taking inverses of automorphisms are continuous. |
| 之前第 3 句 | `s41` |  | Thus, MATH62 itself becomes a topological group. |
| 之前第 2 句 | `s42` |  | In specific situations, the Braconnier topology coincides with the topology one would expect-in particular, MATH63 as topological groups. |
| 之前第 1 句 | `s43` |  | Our first result is a generalization of the result of Feichtinger and Kaiblinger (REF20), and states that in the setting of a locally compact abelian group MATH64, we can replace MATH65 with the group MATH66, equipped with the Braconnier topology: |
| 之后第 1 句 | `s46` |  | Our main tools are the duality theory for uniform Gabor frames on LCA groups REF21, continuity of various maps between the Feichtinger algebra of different groups REF22, and the existence of dual windows in the Feichtinger algebra REF23. |
| 之后第 2 句 | `s47` |  | At the heart of our approach is the continuity of dilation on MATH79 by automorphisms from MATH80, see REF24. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s44` | premise (前提) | ✅ | Let MATH67 be a locally compact abelian group, let MATH68 be a lattice in MATH69 and let MATH70. |
| `s45` | conclusion (结论) | ✅ | If MATH71 is a Gabor frame, then there exist a neighbourhood MATH72 of MATH73 and a neighbourhood MATH74 of MATH75 such that MATH76 is a Gabor frame for all MATH77 and MATH78. |

---

<a id="22"></a>
### 22. 1802.02089 · `def: order V` · definition · 已标

**位置**：Introduction > Statement of the main results　**节路径**：[1, 2]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s74` |  | We consider weak solutions MATH89 of the the second order equation REF48, and we describe the structure of the zero level set MATH90. |
| 之前第 4 句 | `s75` |  | By standard elliptic regularity, any weak solution is of class MATH91 for every MATH92. |
| 之前第 3 句 | `s76` |  | If MATH93, then weak solutions are in fact classical MATH94 solutions, but since we shall address simultaneously also the case MATH95 we will never use this fact. |
| 之前第 2 句 | `s77` | 是 | From now on, we simply write "solution" insted of "weak solution", for the sake of brevity. |
| 之前第 1 句 | `s78` | 是 | We define the regular part MATH96 and the singular part MATH97 by MATH98; MATH99 is in fact locally a MATH100 MATH101-dimensional hypersurface by the implicit function theorem. |
| 之后第 1 句 | `s82` |  | Here and in what follows, for MATH110 and MATH111, we let MATH112, where MATH113 is the ball of center MATH114 and radius MATH115. |
| 之后第 2 句 | `s83` |  | In the frequent case MATH116, we simply write MATH117 and MATH118 for the sake of brevity. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s79` | premise (前提) | ✅ | Let MATH102 be a solution to REF49, and let MATH103. |
| `s80` | definition (定义) | ✅ | The vanishing order of MATH104 in MATH105 is defined as the number MATH106 with the property that MATH107. |
| `s81` | definition (定义) | ✅ | If no such number exists, then MATH108, and we set MATH109. |

**上下文**：

- `s73` 记号引入（✅）
  > Let MATH82 denote the ball of center MATH83 and radius MATH84 in MATH85, MATH86, and let MATH87 (most of the paper will actually deal with the case MATH88).
- `s77` 约定（✅）
  > From now on, we simply write "solution" insted of "weak solution", for the sake of brevity.
- `s78` 记号引入（❌）
  > We define the regular part MATH96 and the singular part MATH97 by MATH98; MATH99 is in fact locally a MATH100 MATH101-dimensional hypersurface by the implicit function theorem.

**约定**：

- `s77` 作用域 [1, 2] ✅
  > From now on, we simply write "solution" insted of "weak solution", for the sake of brevity.

**带上的目标**：

- formula `eq`（MATH17）✅
  - `s8` In this paper we investigate the structure of the nodal set of solutions to MATH17 where MATH18, MATH19, MATH20 is the unit ball in MATH21, MATH22, and MATH23, MATH24 are the positive and the negative part of MATH25, respectively.

---

<a id="23"></a>
### 23. 1902.05321 · `definition#4` · definition · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s8` |  | An initial observation is that one can connect sum a given slice disc with any 2-knot, to obtain infinitely many mutually non-isotopic slice discs for every slice knot, as can be seen by considering the fundamental group of the exterior. |
| 之前第 4 句 | `s9` |  | We therefore restrict to slice discs MATH14 for which MATH15 is a fixed group. |
| 之前第 3 句 | `s10` |  | We also add a technical homotopy ribbon condition on our discs by requiring that the inclusion map MATH16 induces a surjection MATH17. |
| 之前第 2 句 | `s11` |  | A knot is homotopy ribbon if it admits such a homotopy ribbon disc. |
| 之前第 1 句 | `s12` |  | The (open) topological ribbon-slice conjecture asserts that every slice knot is homotopy ribbon. |
| 之后第 1 句 | `s15` |  | We consider two cases: the infinite cyclic group MATH24 and the Baumslag-Solitar group MATH25, where the generator MATH26 of MATH27 acts on MATH28 via multiplication by MATH29. |
| 之后第 2 句 | `s16` |  | Since both of these groups are solvable, and hence good in the sense of Freedman, topological surgery in dimension MATH30 and the 5-dimensional MATH31-cobordism theorem can be applied to classify MATH32-homotopy ribbon discs. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s13` | definition (定义) | ✅ | Given a group MATH18, a homotopy ribbon disc MATH19 is MATH20-homotopy ribbon if MATH21. |
| `s14` | definition (定义) | ✅ | An oriented knot is MATH22-homotopy ribbon if it bounds a MATH23-homotopy ribbon disc. |

**上下文**：

- `s1` 记号引入（❌）
  > Let MATH1 be either the infinite cyclic group MATH2 or the Baumslag-Solitar group MATH3.
- `s2` 记号引入（❌）
  > Let MATH4 be a slice knot admitting a slice disc MATH5 in the 4-ball whose exterior has fundamental group MATH6.

---

<a id="24"></a>
### 24. 2211.08409 · `prop:bigradedHopfLink` · assertion · 已标

**位置**：Introduction > Variations of the main result > Bigradings　**节路径**：[1, 4, 7]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s93` |  | Under general conditions on MATH232 that are satisfied if MATH233 is a product of unitary groups, Gugenheim and May REF39 prove that this spectral sequence degenerates and MATH234 as graded abelian groups. |
| 之前第 4 句 | `s94` |  | The bigrading on MATH235 is collapsed to a single grading by declaring that the summand in bidegree MATH236 lies in total degree MATH237. |
| 之前第 3 句 | `s95` |  | If MATH238 is a bigraded abelian group whose direct summand in MATH239-bidegree MATH240 is MATH241, then define MATH242 by MATH243. |
| 之后第 1 句 | `s101` |  | The partial flag manifold MATH261 is the homogeneous space MATH262 where MATH263 is the subgroup MATH264 consisting of block diagonal matrices. |
| 之后第 2 句 | `s102` |  | Because MATH265 and MATH266 have the same rank, a theorem of Borel REF40 implies that MATH267 is concentrated in MATH268-grading zero, so Propositions REF41 and REF42 are directly analogous. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s98` | premise (前提) | ✅ | Let MATH251 be the positive Hopf link with components labeled MATH252. |
| `s99` | conclusion (结论) | ✅ | Then MATH253 where MATH254 denotes the partial flag manifold consisting of triples of pairwise orthogonal vector subspaces of MATH255 of dimensions MATH256. |
| `s100` | continuation (接续) | ✅ | There is an isomorphism of bigraded abelian groups MATH257 where MATH258 is supported in MATH259-grading zero and its cohomological grading is its MATH260-grading. |

---

<a id="25"></a>
### 25. 1511.02418 · `theorem#27` · assertion · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s81` |  | The association MATH158 defines the (holomorphic) Borel embedding MATH159. |
| 之前第 4 句 | `s82` |  | There is also an antiholomorphic embedding MATH160 defined using MATH161. |
| 之前第 3 句 | `s83` | 是 | Fix any prime MATH162, and MATH163 a place of the reflex field MATH164. |
| 之前第 2 句 | `s84` | 是 | Denote by MATH165 the rigid-analytic variety, or rather the adic space, corresponding to MATH166, and similarly for MATH167. |
| 之前第 1 句 | `s85` |  | Our first main result refines the theory behind the Hodge-Tate period map from REF55, which can be regarded as a MATH168-adic version of the (antiholomorphic) Borel embedding. |
| 之后第 1 句 | `s89` |  | Moreover, we prove a result saying that all semisimple automorphic vector bundles come via pullback along MATH174. |
| 之后第 2 句 | `s90` |  | The idea here is to chase Hodge tensors through all constructions, which is possible by using Deligne's results that they are absolute Hodge, REF57, (and also satisfy a compatibility under the MATH175-adic comparison isomorphism, REF58), and the results on relative MATH176-adic Hodge theory of REF60. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s86` | premise (前提) | ✅ | Assume that the Shimura datum is of Hodge type. |
| `s87` | conclusion (结论) | ✅ | Then for any sufficiently small compact open subgroup MATH169, there is a perfectoid space MATH170 over MATH171 such that MATH172. |
| `s88` | continuation (接续) | ✅ | Moreover, there is a Hodge-Tate period map MATH173, which agrees with the Hodge-Tate period map constructed in REF56 for the Siegel case, and is functorial in the Shimura datum. |

**上下文**：

- `s4` 记号引入（❌）
  > Let MATH1 be a reductive group.
- `s47` 记号引入（❌）
  > Let us define the critical notion of being decomposed generic.
- `s52` 记号引入（❌）
  > Let us now explain the idea of our proof.
- `s73` 记号引入（❌）
  > Let us now be more precise.
- `s83` 记号引入（✅）
  > Fix any prime MATH162, and MATH163 a place of the reflex field MATH164.
- `s84` 记号引入（✅）
  > Denote by MATH165 the rigid-analytic variety, or rather the adic space, corresponding to MATH166, and similarly for MATH167.

---

<a id="26"></a>
### 26. 2209.02607 · `th:intro:UMF-kal` · assertion · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s66` |  | The proof goes by induction on the height of such trees, and uses a group-theoretic argument about permutational wreath products for the induction step (see REF42). |
| 之前第 4 句 | `s67` |  | REF43 translates to the following statement about root-kaleidoscopic groups. |
| 之前第 1 句 | `s70` |  | Using this theorem, together with the techniques from REF46 and REF47, we obtain the following, from which Theorem REF45 can be deduced as a consequence. |
| 之后第 1 句 | `s74` |  | In order to obtain a more concrete description of the Samuel compactification, we develop model-theoretic framework to represent it as an appropriate type space. |
| 之后第 2 句 | `s75` |  | It encompasses the relational expansions, which are used in REF48 to describe metrizable UMFs of automorphism groups. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s71` | premise (前提) | ✅ | Let MATH126 be a transitive permutation group and let MATH127. |
| `s72` | conclusion (结论) | ✅ | If MATH128 has a comeager orbit, then so does MATH129. |
| `s73` | continuation (接续) | ✅ | More precisely, if MATH130 for some closed MATH131, then MATH132. |

**上下文**：

- `s20` 记号引入（✅）
  > We recall that a flow is called minimal if every orbit is dense, and that, for any topological group MATH29, there exists a universal minimal flow (UMF), denoted by MATH30, characterized by the property that it equivariantly maps onto any other minimal MATH31-flow.
- `s28` 记号引入（❌）
  > Following REF28, we say that a Polish group is CAP if its UMF is metrizable.
- `s45` 记号引入（❌）
  > Recall that a permutation group MATH74 is called oligomorphic if the diagonal action MATH75 has finitely many orbits for all MATH76.

---

<a id="27"></a>
### 27. 2405.18713 · `thm:skoda-l2-division` · assertion · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s5` |  | The classical division problem is to find holomorphic functions MATH10 such that MATH11. |
| 之前第 4 句 | `s6` |  | To determine the condition under which a solution exists for the division problem is an important question in several complex variables. |
| 之前第 3 句 | `s7` |  | It is obtained by Oka REF1 that for any holomorphic function MATH12 which is locally in the ideal generated by MATH13 MATH14, the classical division problem is always solvable on pseudoconvex domains. |
| 之前第 2 句 | `s8` |  | It is natural to consider the division problem with MATH15 estimates. |
| 之前第 1 句 | `s9` |  | Skoda REF2 established the following well-known result, now referred to as the Skoda MATH16 division theorem, which can be regarded as the MATH17 version of Oka's division theorem. |
| 之后第 1 句 | `s12` |  | The Skoda MATH33 division theorem is important in several complex variables, complex analytic and algebraic geometry. |
| 之后第 2 句 | `s13` |  | It is the main ingredient of the Briançon-Skoda theorem REF3. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s10` | premise (前提) | ✅ | Let MATH18 be a pseudoconvex domain. |
| `s11` | conclusion (结论) | ✅ | If MATH19 is a plurisubharmonic function on MATH20, then for any MATH21 whose components have no common zeros and MATH22, and any MATH23 satisfying MATH24, there exists MATH25 such that MATH26 and MATH27, where MATH28, MATH29, MATH30 and MATH31 is the Lebesgue measure on MATH32. |

**上下文**：

- `s4` 记号引入（❌）
  > Let MATH7 be MATH8 holomorphic functions with no common zeros in MATH9.

---

<a id="28"></a>
### 28. 2108.12785 · `CONJ4` · open · 已标

**位置**：Introduction > Analytic varieties > The "étale-to-de Rham" C_{\operatorname{dR} } and C_{\operatorname{st} } conjectures for dagger varieties　**节路径**：[1, 3, 5]　**断言**：False

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s67` |  | The previous conjecture uses Galois action to recover de Rham and Hyodo-Kato cohomologies from pro-étale cohomology. |
| 之前第 2 句 | `s68` |  | If MATH167 is defined over MATH168, there is no Galois action anymore but one can use the VS structure alluded to above to recover part of the structure. |
| 之前第 1 句 | `s69` |  | This leads to the following conjecture: |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s70` | premise (前提) | ✅ | Let MATH169 be a smooth dagger variety defined over MATH170. |
| `s71` | conclusion (结论) | ✅ | We have functorial isomorphisms: MATH171. |

**上下文**：

- `s8` 记号引入（✅）
  > Let MATH2 be a complete discrete valuation ring with fraction field MATH3 of characteristic 0 and with perfect residue field MATH4, countable, of characteristic MATH5.
- `s9` 记号引入（✅）
  > Let MATH6 be an algebraic closure of MATH7, and let MATH8 denote the integral closure of MATH9 in MATH10.
- `s10` 记号引入（✅）
  > Let MATH11 be the MATH12-adic completion of MATH13 and let MATH14 be its field of fractions (i.e., MATH15 is the completion of MATH16; note that MATH17 is countable by our assumption on MATH18).
- `s11` 记号引入（✅）
  > Let MATH19 be the ring of Witt vectors of MATH20 with fraction field MATH21 (i.e, MATH22) and let MATH23 be the absolute Frobenius on MATH24.

---

<a id="29"></a>
### 29. 1707.02643 · `definition#33` · definition · 已标

**位置**：Introduction and Review > Our results > Forbidden hypergraphs for which the extremal family is a star　**节路径**：[1, 3, 5]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s74` |  | We conjecture that this term can be replaced by MATH149 for any constant MATH150, assuming MATH151. |
| 之前第 4 句 | `s75` |  | See Proposition REF38 for a step in this direction. |
| 之前第 3 句 | `s76` |  | Using our general structure theorem, we solve the Turán problems for expansion for several families of forbidden hypergraphs. |
| 之前第 2 句 | `s77` |  | Here, instead of considering each problem (i.e., each forbidden hypergraph) separately as was done in previous works, we focus on the structure of the extremal solutions, and obtain a characterization of all forbidden hypergraphs MATH152 for which the extremal example is a specific family, in terms of intrinsic properties of the hypergraph MATH153. |
| 之前第 1 句 | `s78` |  | The extremal examples we chose to consider are those which appear in many of the extensively studied Turán problems for expansion - in particular, the problems mentioned above. |
| 之后第 1 句 | `s81` |  | Our first exact result is a complete characterization of the forbidden hypergraphs MATH163 for which the extremal family is a MATH164-star. |
| 之后第 2 句 | `s82` |  | It is clear that in order for the MATH165-star to be extremal, it is necessary that the MATH166-star is free of MATH167 and that any family that properly contains a MATH168-star contains a copy of MATH169. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s79` | definition (定义) | ✅ | For MATH154 such that MATH155, the MATH156-star is the family MATH157, for some specific MATH158. |
| `s80` | continuation (接续) | ✅ | In particular, the MATH159-star is the family MATH160 and the MATH161-star is the family MATH162. |

---

<a id="30"></a>
### 30. 2509.03217 · `theorem#11` · assertion · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s21` |  | In higher dimensions, we can also prove a Hessian estimate for solutions with an additional dynamic semi-convexity condition. |
| 之前第 1 句 | `s25` |  | One application of the above a priori interior Hessian estimates is the interior regularity for viscosity solutions to MATH54 in dimension 4. |
| 之后第 1 句 | `s29` |  | Let us briefly review the ideas for establishing Hessian estimates for the MATH63-Hessian equations so far. |
| 之后第 2 句 | `s30` |  | In two dimensional case, Heinz REF14 derived the Hessian estimate for MATH64 via isothermal coordinates. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s26` | premise (前提) | ✅ | Let MATH55 be a continuous viscosity solution to MATH56 on MATH57 with MATH58 in the viscosity sense. |
| `s27` | premise (前提) | ✅ | Suppose that MATH59 and MATH60. |
| `s28` | conclusion (结论) | ✅ | Then MATH61 for any MATH62. |

---

<a id="31"></a>
### 31. 2310.05756 · `k=1case` · assertion · 已标

**位置**：Lusternik-Schnirelman argument > The case k=1　**节路径**：[8, 9]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s356` |  | If MATH757, Theorem REF144 furnishes a continuous path MATH758 in MATH759 from the midpoint of the left side of the parameter space MATH760 to the midpoint of the right side MATH761. |
| 之前第 2 句 | `s357` |  | Such a path is homotopic to the horizontal path MATH762 given by MATH763 for MATH764. |
| 之前第 1 句 | `s358` |  | Thus we obtain a stronger conclusion: |
| 之后第 1 句 | `s360` |  | In this section, inspired by ideas of Hatcher-Ivanov (REF145, REF146) we deform a family of embeddings that is close in the varifold topology to MATH771 to a family that is close to MATH772 in the Hausdorff topology. |
| 之后第 2 句 | `s361` |  | This is accomplished by parametrically retracting filigree REF13 or "hair" that protrudes outside of the small tubular neighborhood of a minimal surface. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s359` | conclusion (结论) | ✅ | For all MATH765 small enough, there exists a map MATH766 homotopic (rel MATH767) to the representative MATH768, with the property that MATH769, for all MATH770. |

**上下文**：

- `s290` 记号引入（❌）
  > Let us denote MATH555.
- `s293` 记号引入（❌）
  > We denote by MATH568 the MATH569-dimensional cell complex on MATH570 given by MATH571
- `s294` 记号引入（❌）
  > For each MATH572 we say MATH573 is a MATH574-cell if and only if MATH575 is a cell of MATH576 for each MATH577 and MATH578.
- `s308` 记号引入（❌）
  > Let us return to the proof of Proposition REF129.

**约定**：

- `s181` 作用域 [] ✅
  > Throughout this paper, MATH315 denotes the two-dimensional Hausdorff measure ("area") of a set.

---

<a id="32"></a>
### 32. 1905.12404 · `lemma:recoverParEndalgebra` · assertion · 已标

**位置**：Isomorphisms between moduli spaces of parabolic vector bundles　**节路径**：[7]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s1390` |  | Using the computation in REF174, we know that MATH3724 is generated by inner automorphisms and the map MATH3725. |
| 之前第 2 句 | `s1391` |  | Therefore, we conclude that MATH3726. |
| 之前第 1 句 | `s1392` |  | Thus, up to product by a morphism MATH3727, MATH3728 is an isomorphism of MATH3729-torsors, i.e., it is an automorphism of Lie algebra bundles. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1393` | premise (前提) | ✅ | Suppose that MATH3730. |
| `s1394` | premise (前提) | ✅ | Let MATH3731 and MATH3732 be generic parabolic vector bundles such that MATH3733. |
| `s1395` | conclusion (结论) | ✅ | Then there exists a constant MATH3734 such that the vector bundle isomorphism MATH3735 defined in Lemma REF175 is an isomorphism of Lie algebras bundles. |

**上下文**：

- `s1046` 记号引入（✅）
  > Let MATH2788 be an isomorphism between the moduli space of parabolic vector bundles of rank MATH2789, determinant MATH2790 and weight system MATH2791 over MATH2792 and the moduli space of parabolic vector bundles of rank MATH2793, determinant MATH2794 and weight system MATH2795 over MATH2796.
- `s1077` 记号引入（❌）
  > Let MATH2876 For each MATH2877, let MATH2878 be closure of the subset of singular curves which are singular over the point MATH2879.
- `s1118` 记号引入（❌）
  > Let MATH2977 be the subset of spectral curves which are singular over each MATH2978.
- `s1132` 记号引入（❌）
  > Let us consider the following intersection variety constructed as a disjoint union of the slices MATH3013 MATH3014
- `s1145` 记号引入（❌）
  > Let MATH3047 and MATH3048 be the canonical projections.
- `s1382` 记号引入（❌）
  > Let MATH3713 denote the subset of nilpotent matrices.

**带上的目标**：

- unit `lemma:recoverParEnd`（）✅
  - `s1273` Suppose that MATH3399.
  - `s1274` Let MATH3400 and MATH3401 be generic parabolic vector bundles such that MATH3402.
  - `s1275` Then MATH3403 induces an isomorphism of vector bundles MATH3404 such that the following diagram commutes MATH3405

---

<a id="33"></a>
### 33. 2010.02884 · `BdM` · assertion · 已标

**位置**：Toeplitz operators > Boutet de Monvel's theorem　**节路径**：[35, 36]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s644` |  | Thus, MATH1498 is a contact form on MATH1499. |
| 之前第 4 句 | `s645` |  | The Hardy space MATH1500 is the space of MATH1501-functions on MATH1502 that extend to a holomorphic function on MATH1503. |
| 之前第 3 句 | `s646` |  | The Szegö projection MATH1504 is the orthogonal projection MATH1505 |
| 之前第 2 句 | `s647` |  | For a continuous map MATH1506, let MATH1507 be the corresponding multiplication operator on MATH1508. |
| 之前第 1 句 | `s648` |  | The Toeplitz operator MATH1509 is the composition of MATH1510 with MATH1511, MATH1512 MATH1513 is a bounded Fredholm operator. |
| 之后第 1 句 | `s650` |  | Here MATH1515 is oriented as the boundary of MATH1516 by the `outward normal first' convention: a frame of tangent vectors MATH1517 on MATH1518 is positively oriented if MATH1519 is positively oriented on MATH1520, where MATH1521 is an outward pointing normal vector, MATH1522. |
| 之后第 2 句 | `s651` |  | Equivalently, the volume form MATH1523 on MATH1524 is positively oriented. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s649` | formula (公式句) | ✅ | [Boutet de Monvel REF124] MATH1514 |

**上下文**：

- `s627` 记号引入（✅）
  > Let MATH1457 be a complex analytic manifold of complex dimension MATH1458, and MATH1459 a relatively compact open submanifold with smooth boundary MATH1460 of real dimension MATH1461.
- `s628` 记号引入（✅）
  > Let MATH1462 be the complex vector bundle of holomorphic tangent vectors on MATH1463 that are tangent to MATH1464, MATH1465
- `s631` 记号引入（✅）
  > The boundary of MATH1473 is called strictly pseudoconvex if the Levi form is strictly positive.
- `s636` 记号引入（✅）
  > Let MATH1477 be the restriction of the MATH1478-form MATH1479 to MATH1480.

**约定**：

- `s149` 作用域 [] ✅
  > Throughout this paper, MATH234 is a smooth closed manifold of dimension MATH235.

---

<a id="34"></a>
### 34. 2005.02821 · `factorisation` · assertion · 已标

**位置**：Complexification of G > \lambda -Complexification of a Locally Compact Group　**节路径**：[3, 5]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s237` | 是 | We write MATH739 for the set of MATH740-vectors for MATH741. |
| 之前第 4 句 | `s238` |  | For MATH742 we define the operator MATH743 with domain MATH744 by MATH745 |
| 之前第 3 句 | `s239` |  | It is known that MATH746 is essentially self-adjoint. |
| 之前第 2 句 | `s240` | 是 | We denote its self-adjoint closure by MATH747 which is the infinitesimal generator of the strongly continuous one-parameter unitary group MATH748, i.e. |
| 之前第 1 句 | `s241` |  | MATH749. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s242` | premise (前提) | ✅ | Let MATH750 be a connected Lie group with Lie algebra MATH751. |
| `s243` | conclusion (结论) | ✅ | Then MATH752 and MATH753. |

**上下文**：

- `s206` 记号引入（✅）
  > Let MATH656 be a locally compact group and let MATH657 be the fundamental multiplicative unitary on MATH658 implementing the coproduct MATH659 on MATH660.
- `s214` 记号引入（✅）
  > Let MATH685.
- `s234` 记号引入（✅）
  > Let MATH726 be a connected Lie group and MATH727 its Lie algebra with the exponential map MATH728.
- `s235` 记号引入（✅）
  > Let MATH729 be a unitary representation of MATH730.
- `s236` 记号引入（✅）
  > A vector MATH731 is called a MATH732-vectors for MATH733 if the map MATH734 from the MATH735-manifold MATH736 to MATH737 is a MATH738-mapping.
- `s237` 记号引入（✅）
  > We write MATH739 for the set of MATH740-vectors for MATH741.
- `s240` 记号引入（✅）
  > We denote its self-adjoint closure by MATH747 which is the infinitesimal generator of the strongly continuous one-parameter unitary group MATH748, i.e.

---

<a id="35"></a>
### 35. 1506.07375 · `proposition#247` · assertion · 已标

**位置**：Construction of F_• H ; General Case > Constructing Strictly Invariant Subsheaves: Proofs of Proposition
 prop:constructing-I and Lemma lemm:invariant-I　**节路径**：[12, 15]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s862` | premise (前提) | ✅ | Let MATH1017 be a strictly invariant sheaf and MATH1018 a continuous subfunctor of MATH1019. |
| `s863` | premise (前提) | ✅ | Suppose that for each MATH1020 and for each excellent dvr MATH1021 we have that MATH1022. |
| `s864` | conclusion (结论) | ✅ | There exists a unique unramified sub-presheaf MATH1023 of MATH1024 extending MATH1025 and with MATH1026 for each MATH1027 and excellent dvr MATH1028. |
| `s865` | continuation (接续) | ✅ | It is a Nisnevich sheaf and we have MATH1029. |

---

<a id="36"></a>
### 36. 2001.07080 · `lem:compact_times_discrete` · assertion · 已标

**位置**：The Balian-Low theorem　**节路径**：[12]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s475` | leadin (引导) | ✅ | The following hold: |

**条目**（并回本命题）：

- `lem:compact_times_discrete/item2` ✅
  - `s476` 1. If MATH1063 is a discrete abelian group, then MATH1064 is a lattice in MATH1065, MATH1066, and MATH1067 is an orthonormal basis for MATH1068.
- `lem:compact_times_discrete/item3` ✅
  - `s477` 2. If MATH1069 is a compact abelian group, then MATH1070 is a lattice in MATH1071, MATH1072, and MATH1073 is an orthonormal basis for MATH1074.
- `lem:compact_times_discrete/item4` ✅
  - `s478` 3. If MATH1075 where MATH1076 is a discrete abelian group and MATH1077 is a compact abelian group, then MATH1078 is a lattice in MATH1079, MATH1080, and MATH1081 is an orthonormal basis for MATH1082.

---

<a id="37"></a>
### 37. 1905.12404 · `proposition#199` · assertion · 已标

**位置**：Basic transformations for quasi-parabolic vector bundles　**节路径**：[5]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s691` |  | By construction, for every MATH1796 and every MATH1797 MATH1798 |
| 之前第 4 句 | `s692` |  | In particular, for MATH1799, one gets MATH1800 |
| 之前第 3 句 | `s693` |  | Therefore MATH1801 is the underlying vector bundle of MATH1802. |
| 之前第 2 句 | `s694` |  | A similar computation shows that, in fact MATH1803 as quasi-parabolic vector bundles. |
| 之前第 1 句 | `s695` | 是 | Let us prove that for each admissible choice of MATH1804, the right hand side is a stable parabolic vector bundle. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s696` | premise (前提) | ✅ | Let MATH1805 be a (semi)-stable parabolic vector bundle with system of weights MATH1806, and let MATH1807 be a parabolic line bundle with system of weights MATH1808. |
| `s697` | conclusion (结论) | ✅ | Then MATH1809 is stable for the induced parabolic structure. |

**上下文**：

- `s610` 记号引入（❌）
  > Let MATH1555 be a point.
- `s612` 记号引入（❌）
  > Let MATH1564 be a parabolic point.
- `s616` 记号引入（❌）
  > Let us restrict the short exact sequence REF90 to the point MATH1581.
- `s628` 记号引入（❌）
  > Let MATH1614 denote an effective divisor on MATH1615 supported on MATH1616.
- `s631` 记号引入（❌）
  > Let MATH1620 be a full flag parabolic vector bundle and let MATH1621 be a parabolic point.
- `s632` 记号引入（❌）
  > We define the Hecke transformation of MATH1622 at MATH1623 to be the parabolic vector bundle MATH1624 obtained by taking the Hecke transformation of MATH1625 with respect to MATH1626 and "rotating" the parabolic structure at MATH1627 in the following way.
- `s686` 记号引入（❌）
  > Let us prove that if a parabolic vector bundle MATH1783 is MATH1784-stable, then its Hecke transformation MATH1785 is MATH1786-stable.
- `s688` 记号引入（❌）
  > Let MATH1787 be an effective divisor, and let MATH1788 be real numbers indexed by MATH1789 such that MATH1790
- `s689` 记号引入（❌）
  > Let MATH1791 be the parabolic line bundle obtained by giving MATH1792 the trivial filtration with weight MATH1793 at MATH1794.
- `s695` 记号引入（❌）
  > Let us prove that for each admissible choice of MATH1804, the right hand side is a stable parabolic vector bundle.

---

<a id="38"></a>
### 38. 1907.09403 · `lem_abstract` · assertion · 已标

**位置**：Technical lemmata　**节路径**：[13]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s719` |  | We conclude this section with a general abstract lemma due to Simon REF395 (see also REF396): |
| 之后第 1 句 | `s724` |  | In this section we recall a classical and simple a priori estimate on the MATH1892 norm of solutions when MATH1893 grows at infinity faster than a linear function with slope given by the first eigenvalue of the Laplacian. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s720` | premise (前提) | ✅ | Let MATH1877 and MATH1878. |
| `s721` | premise (前提) | ✅ | Let MATH1879 be a nonnegative function defined on the class MATH1880 of open balls MATH1881 and satisfying the following subadditivity property: MATH1882. |
| `s722` | premise (前提) | ✅ | Assume also that MATH1883. |
| `s723` | conclusion (结论) | ✅ | Then, there exists MATH1884, depending only on MATH1885 and MATH1886, such that if MATH1887, then MATH1888, where MATH1889 depends only on MATH1890 and MATH1891. |

---

<a id="39"></a>
### 39. 2010.02884 · `corollary#261` · assertion · 已标

**位置**：Appendix. Holomorphic closure of the Fréchet algebra \Symb　**节路径**：[43]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之后第 1 句 | `s883` |  | For the Frechet algebra MATH2059, the topological MATH2060-theory is defined as MATH2061 where MATH2062 is the topological group obtained as the direct limit MATH2063. |
| 之后第 2 句 | `s884` |  | We have (see REF175*III. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s882` | conclusion (结论) | ✅ | If MATH2056 is invertible in MATH2057 then MATH2058. |

**上下文**：

- `s824` 记号引入（✅）
  > Let MATH1906 be the algebra of smoothing operators in the Weyl calculus.
- `s842` 记号引入（✅）
  > Let MATH1952 be the MATH1953-algebra that is the norm closure of MATH1954.

**约定**：

- `s149` 作用域 [] ✅
  > Throughout this paper, MATH234 is a smooth closed manifold of dimension MATH235.

---

<a id="40"></a>
### 40. 2502.03028 · `lem:transitivity_coherence_modulo` · assertion · 已标

**位置**：Linear Gray rewriting modulo > Coherence modulo from convergence modulo　**节路径**：[34, 35]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s435` |  | Morphisms in MATH591 are depicted with unoriented wiggly lines MATH592 (or MATH593). |
| 之前第 4 句 | `s436` |  | Unspecified morphisms MATH594 (resp.MATH595) indicate the mere existence of a morphism in MATH596 (resp.in MATH597) between MATH598 and MATH599. |
| 之前第 3 句 | `s437` |  | Note the use of subscripts to specify the category, used extensively in what follows. |
| 之后第 1 句 | `s442` |  | An MATH616\nobreakdash-branching is a pair MATH617 with MATH618 and MATH619. |
| 之后第 2 句 | `s443` |  | An MATH620\nobreakdash-confluence is a pair MATH621 with MATH622 and MATH623. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s440` | premise (前提) | ✅ | Let MATH607 be a groupoid and MATH608 wide subgroupoids of MATH609. |
| `s441` | conclusion (结论) | ✅ | If MATH610 is coherent modulo MATH611 and MATH612 is coherent modulo MATH613, then MATH614 is coherent modulo MATH615. |

---

<a id="41"></a>
### 41. 1707.02643 · `prop: unbalanced matching lemma` · assertion · 已标

**位置**：Families that are cross free of a matching > The bootstrapping lemma　**节路径**：[21, 27]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s655` |  | We now turn to Step 3 of the proof. |
| 之前第 2 句 | `s656` |  | In this subsection we present Step 3(a) - the bootstrapping lemma which asserts that if some families MATH1364 are cross free of a matching and MATH1365 are `very large', then MATH1366 must be `very small'. |
| 之前第 1 句 | `s657` |  | Our proof relies on a coupling argument which is similar to the argument we used in the proof of Claim REF232. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s658` | premise (前提) | ✅ | For any MATH1367, there exists a constant MATH1368, such that the following holds. |
| `s659` | premise (前提) | ✅ | Let MATH1369, let MATH1370, and let MATH1371 be families that are cross free of a matching. |
| `s660` | conclusion (结论) | ✅ | If MATH1372, then MATH1373. |

---

<a id="42"></a>
### 42. 2007.04924 · `lem:inC2` · assertion · 已标

**位置**：Monodromy of the GKZ system in the quasi-symmetric case > Supporting lemmas　**节路径**：[36, 43]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s541` | premise (前提) | ✅ | Let the setting be as in Lemma REF243. |
| `s542` | conclusion (结论) | ✅ | Then for any MATH1157 one has MATH1158. |

**带上的目标**：

- unit `lem:nonemptyintersect`（）✅
  - `s527` Let MATH1129, MATH1130.
  - `s528` Assume that MATH1131.
  - `s529` Let MATH1132.
  - `s530` Write MATH1133, with MATH1134, MATH1135, MATH1136 and MATH1137 minimal.
  - `s531` Then MATH1138 for MATH1139 as in Lemma REF238.
  - `s532` In particular MATH1140 (see REF239).
  - `s533` Moreover, MATH1141.

---

<a id="43"></a>
### 43. 1703.07443 · `comparison_of_volume` · assertion · 已标

**位置**：Comparison of volumes　**节路径**：[4]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之后第 2 句 | `s204` |  | None of the above inequalities are equalities in general. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s195` | leadin (引导) | ✅ | The following comparisons hold for the representation volume of manifolds: |
| `s197` | conclusion (结论) | ✅ | Given any MATH481 as of Proposition REF43 (1), MATH482. |
| `s199` | conclusion (结论) | ✅ | Given any MATH483 as of Proposition REF44 (2), MATH484. |
| `s201` | conclusion (结论) | ✅ | Given any MATH485 and MATH486 as of Proposition REF45 (3), MATH487. |
| `s203` | conclusion (结论) | ✅ | Given any MATH488 and MATH489 as of Proposition REF46 (4), MATH490, where MATH491 is the permutation group of the finite set MATH492 of indices, and the volume MATH493 is considered to be MATH494 if the dimension of MATH495 mismatches that of MATH496. |

**条目**（并回本命题）：

- `comparison_of_volume/item2` ✅
  - `s196` 1. (Domination Inequality).
- `comparison_of_volume/item3` ✅
  - `s198` 2. (Induction Inequality).
- `comparison_of_volume/item4` ✅
  - `s200` 3. (Connected-Sum Inequality).
- `comparison_of_volume/item5` ✅
  - `s202` 4. (Product Inequality).

**带上的目标**：

- unit `change_of_volume`（）✅
  - `s164` The following formulas hold for volume of representations.
  - `s166` Let MATH386 be any closed oriented smooth manifold of the same dimension as MATH387.
  - `s167` For any smooth map MATH388 where MATH389 is a closed oriented smooth manifold MATH390 of the same dimension as MATH391, and any representation MATH392, MATH393, where MATH394 denotes the signed mapping degree of MATH395.
  - `s169` For any connected real Lie group MATH398 and any homomorphism MATH399 with compact kernel and with closed and cocompact image, the induced action of MATH400 on MATH401 is proper and transitive and preserves MATH402.
  - `s170` Moreover, for any representation MATH403, MATH404.
  - `s172` For all MATH407, let MATH408 be a closed oriented smooth manifold of the same dimension as MATH409, and MATH410 be a representation.
  - `s173` Then MATH411.
  - `s175` Let MATH415 be closed oriented smooth manifolds of the same dimension as MATH416, and let MATH417 be representations.
  - `s176` Then with respect to the triple MATH418, MATH419.
- unit `change_of_volume`（）✅
  - `s164` The following formulas hold for volume of representations.
  - `s166` Let MATH386 be any closed oriented smooth manifold of the same dimension as MATH387.
  - `s167` For any smooth map MATH388 where MATH389 is a closed oriented smooth manifold MATH390 of the same dimension as MATH391, and any representation MATH392, MATH393, where MATH394 denotes the signed mapping degree of MATH395.
  - `s169` For any connected real Lie group MATH398 and any homomorphism MATH399 with compact kernel and with closed and cocompact image, the induced action of MATH400 on MATH401 is proper and transitive and preserves MATH402.
  - `s170` Moreover, for any representation MATH403, MATH404.
  - `s172` For all MATH407, let MATH408 be a closed oriented smooth manifold of the same dimension as MATH409, and MATH410 be a representation.
  - `s173` Then MATH411.
  - `s175` Let MATH415 be closed oriented smooth manifolds of the same dimension as MATH416, and let MATH417 be representations.
  - `s176` Then with respect to the triple MATH418, MATH419.
- unit `change_of_volume`（）✅
  - `s164` The following formulas hold for volume of representations.
  - `s166` Let MATH386 be any closed oriented smooth manifold of the same dimension as MATH387.
  - `s167` For any smooth map MATH388 where MATH389 is a closed oriented smooth manifold MATH390 of the same dimension as MATH391, and any representation MATH392, MATH393, where MATH394 denotes the signed mapping degree of MATH395.
  - `s169` For any connected real Lie group MATH398 and any homomorphism MATH399 with compact kernel and with closed and cocompact image, the induced action of MATH400 on MATH401 is proper and transitive and preserves MATH402.
  - `s170` Moreover, for any representation MATH403, MATH404.
  - `s172` For all MATH407, let MATH408 be a closed oriented smooth manifold of the same dimension as MATH409, and MATH410 be a representation.
  - `s173` Then MATH411.
  - `s175` Let MATH415 be closed oriented smooth manifolds of the same dimension as MATH416, and let MATH417 be representations.
  - `s176` Then with respect to the triple MATH418, MATH419.
- unit `change_of_volume`（）✅
  - `s164` The following formulas hold for volume of representations.
  - `s166` Let MATH386 be any closed oriented smooth manifold of the same dimension as MATH387.
  - `s167` For any smooth map MATH388 where MATH389 is a closed oriented smooth manifold MATH390 of the same dimension as MATH391, and any representation MATH392, MATH393, where MATH394 denotes the signed mapping degree of MATH395.
  - `s169` For any connected real Lie group MATH398 and any homomorphism MATH399 with compact kernel and with closed and cocompact image, the induced action of MATH400 on MATH401 is proper and transitive and preserves MATH402.
  - `s170` Moreover, for any representation MATH403, MATH404.
  - `s172` For all MATH407, let MATH408 be a closed oriented smooth manifold of the same dimension as MATH409, and MATH410 be a representation.
  - `s173` Then MATH411.
  - `s175` Let MATH415 be closed oriented smooth manifolds of the same dimension as MATH416, and let MATH417 be representations.
  - `s176` Then with respect to the triple MATH418, MATH419.

---

<a id="44"></a>
### 44. 1602.03438 · `+On_dim_geq_32` · assertion · 已标

**位置**：Introduction > Results of the present paper　**节路径**：[1, 2]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s78` |  | Theorem REF33 allows us to improve these results by removing the homogeneity hypothesis and obtain the following. |
| 之后第 1 句 | `s86` |  | To prove our results we rely upon recent developments from the theory of real-valued valuations, which will be recalled in Section REF34 for the reader's convenience. |
| 之后第 2 句 | `s87` |  | In addition, we need to develop new techniques, since our assumption of satisfying (VC) is of a different nature than typical covariance or contravariance with respect to some subgroup of MATH122. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s83` | premise (前提) | ✅ | Let MATH111. |

**条目**（并回本命题）：

- `+On_dim_geq_32/item2` ✅
  - `s84` (i) An operator MATH112 satisfies (VC) and is MATH113-covariant if and only if there are MATH114 with MATH115 such that MATH116.
- `+On_dim_geq_32/item3` ✅
  - `s85` (ii) An operator MATH117 satisfies (VC) and is MATH118-covariant if and only if there is a MATH119 such that MATH120 for every MATH121.

**上下文**：

- `s4` 记号引入（❌）
  > An inequality between two geometric quantities associated to a convex body is called affine isoperimetric inequality if the ratio of these two quantities is invariant under the action of all affine transformations of the convex body.
- `s13` 记号引入（✅）
  > We denote by MATH8 the space of convex and compact sets (convex bodies) in MATH9.
- `s58` 记号引入（✅）
  > We denote by MATH67 the space of continuous and translation invariant Minkowski valuations and by MATH68 the subspace of MATH69 consisting of Minkowski valuations with symmetric image.

---

<a id="45"></a>
### 45. 2404.14628 · `lem:Tenenbaum` · assertion · 已标

**位置**：Auxiliary anatomical lemmas　**节路径**：[7]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s140` |  | For non-generic pairs of integers, we use the following estimate. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s142` | premise (前提) | ✅ | Let MATH299 and write MATH300 for the MATH301-th divisor function. |
| `s143` | conclusion (结论) | ✅ | If MATH302 is a multiplicative function such that MATH303, then MATH304. |

---

<a id="46"></a>
### 46. 2004.00523 · `prop:monodromy_free` · assertion · 已标

**位置**：Construction of E_0(\mathbb{L},k_s) for \mathbb{L} \in \mathscr{S}　**节路径**：[14]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s323` |  | To correct the gluing, we introduce three automorphisms. |
| 之前第 4 句 | `s324` |  | For MATH798, we consider MATH799, while for MATH800, we consider MATH801. |
| 之前第 3 句 | `s325` |  | The factors MATH802 are written in terms of the frame of MATH803 on MATH804. |
| 之前第 2 句 | `s326` | 是 | Let MATH805. |
| 之前第 1 句 | `s327` |  | Then a straightforward computation gives the following |
| 之后第 1 句 | `s330` |  | Hence we obtain a rank 2 toric vector bundle MATH808 on MATH809 (for MATH810). |
| 之后第 2 句 | `s331` |  | The mysterious constants MATH811's are indeed irrelevant to the holomorphic structure. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s328` | conclusion (结论) | ✅ | If we impose the condition that MATH806, then MATH807. |
| `s329` | continuation (接续) | ✅ | Moreover, the equivariant structure defined by (REF102) can be extended. |

**上下文**：

- `s296` 记号引入（✅）
  > Let MATH716 be a 2-dimensional integral affine manifold with singularities equipped with a regular polyhedral decomposition MATH717.
- `s297` 记号引入（✅）
  > Let MATH718 be a rank MATH719 tropical Lagrangian multi-section of class MATH720 as in Definition REF101.
- `s300` 记号引入（✅）
  > Let MATH730 be the top dimensional cells that contain MATH731 and MATH732 be the toric affine chart corresponding to MATH733.
- `s310` 记号引入（✅）
  > Let MATH757 be the unique ramification point such that MATH758.
- `s326` 记号引入（✅）
  > Let MATH805.

**约定**：

- `s210` 作用域 [] ✅
  > Throughout this paper, we assume that all closed gluing data are induced by open gluing data for the fan picture.

**带上的目标**：

- formula `eqn:sf_equ_str`（MATH790）✅
  - `s320` More precisely, the equivariant structure on each MATH787 is given by the minus of the slopes of MATH788 on MATH789: MATH790; here MATH791 are fiber coordinates of MATH792.

---

<a id="47"></a>
### 47. 2310.05756 · `minmax` · assertion · 已标

**位置**：Min-max theorem　**节路径**：[6]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s197` | 是 | We define the min-max width as MATH351. |
| 之前第 4 句 | `s198` |  | A minimizing sequence is a sequence of sweepouts MATH352 with MATH353. |
| 之前第 3 句 | `s199` |  | Given a minimizing sequence, a min-max sequence is a sequence MATH354 (for some MATH355) with the property that MATH356. |
| 之前第 2 句 | `s200` |  | The main point of the min-max theory is that if the homotopy class MATH357 is non-trivial, then some min-max sequence converges in a weak sense to a minimal surface. |
| 之前第 1 句 | `s201` |  | In particular we have the following: |
| 之后第 1 句 | `s208` |  | The existence result is due to Simon-Smith REF96 (see REF97 for an exposition when MATH384, and the appendix of REF99 for the extension to several parameters). |
| 之后第 2 句 | `s209` |  | The latter two statements under the assumption that the sweepouts are separating were proved recently by Wang-Zhou (Theorem 7.2 in REF100). |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s202` | conclusion (结论) | ✅ | If MATH358 then there exists a minimizing sequence MATH359 and min-max sequence MATH360 so that MATH361 where MATH362 are a family of smooth embedded pairwise-disjoint minimal surfaces and MATH363 are positive integers. |
| `s203` | continuation (接续) | ✅ | Moreover, MATH364. |
| `s204` | continuation (接续) | ✅ | If MATH365 (resp. MATH366) denotes the subcollection of MATH367 so that MATH368 is orientable (resp. non-orientable), then we have the genus bounds with multiplicity MATH369. |
| `s205` | continuation (接续) | ✅ | If we assume in addition that MATH370 are separating embeddings REF9, then there exist a positive integer MATH371, minimal surfaces MATH372 and positive integers MATH373 as above, REF94 and REF95 hold (with MATH374 in place of MATH375, MATH376 in place of MATH377 and MATH378 in place of MATH379) and in addition |

**条目**（并回本命题）：

- `minmax/item2` ✅
  - `s206` 1. If MATH380 is two-sided and unstable, then MATH381.
- `minmax/item3` ✅
  - `s207` 2. If MATH382 is one-sided, then the connected double cover of MATH383 is stable.

**上下文**：

- `s181` 约定（✅）
  > Throughout this paper, MATH315 denotes the two-dimensional Hausdorff measure ("area") of a set.
- `s183` 记号引入（✅）
  > Let MATH317 be a family of closed subsets of MATH318 and MATH319.
- `s189` 记号引入（✅）
  > Let MATH335 be a genus MATH336 sweepout.
- `s191` 记号引入（✅）
  > Let MATH337 be a continuous map with MATH338 and expressed so that MATH339 is the diffeomorphism corresponding to MATH340.
- `s194` 记号引入（✅）
  > Denote by MATH345 the family of sweepouts obtained from this procedure.
- `s195` 记号引入（✅）
  > We say MATH346 consists of all sweepouts homotopic to MATH347 relative to MATH348.
- `s197` 记号引入（✅）
  > We define the min-max width as MATH351.

**约定**：

- `s181` 作用域 [] ✅
  > Throughout this paper, MATH315 denotes the two-dimensional Hausdorff measure ("area") of a set.

**带上的目标**：

- formula `genusbounds`（MATH369）✅
  - `s204` If MATH365 (resp. MATH366) denotes the subcollection of MATH367 so that MATH368 is orientable (resp. non-orientable), then we have the genus bounds with multiplicity MATH369.
- formula `widthrealized`（MATH364）✅
  - `s203` Moreover, MATH364.

**脚注**：REF9→content9

---

<a id="48"></a>
### 48. 2202.05496 · `thm:diff_eqn_thm_1` · assertion · 已标

**位置**：Rigidity > Generic Fock modules and differential equations　**节路径**：[17, 20]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s872` |  | Thus MATH3057 descends to a well-defined linear map on MATH3058, which then restricts to a map MATH3059. |
| 之前第 4 句 | `s873` |  | If we apply this map to the relation REF426, multiply by MATH3060 for some function MATH3061, use the MATH3062-derivative property for intertwining operators and the product rule, and then divide by MATH3063, we get: |
| 之前第 2 句 | `s875` |  | Since all the coefficient rational functions MATH3078 in this theorem are analytic at MATH3079, the differential equation has a regular singular point at MATH3080. |
| 之前第 1 句 | `s876` |  | We will apply the theorem to MATH3081 and MATH3082 to prove Theorem REF427; we will also use the following result from the theory of ordinary differential equations (see for example REF428 for a proof): |
| 之后第 1 句 | `s880` |  | We can now complete the proof of Theorem REF429: |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s877` | premise (前提) | ✅ | Consider a regular-singular-point differential equation with parameter MATH3083, MATH3084, where the coefficient functions MATH3085 are analytic on MATH3086 for MATH3087 a non-empty open set of MATH3088 and MATH3089 the open ball of radius MATH3090 centered at MATH3091. |
| `s878` | premise (前提) | ✅ | Suppose moreover that MATH3092 is a family of formal series which solve the differential equation for each MATH3093, where MATH3094 and MATH3095 are analytic on MATH3096. |
| `s879` | conclusion (结论) | ✅ | Then for each MATH3097, the series MATH3098 converges absolutely for each MATH3099, and MATH3100 defines a (single-valued) function which is analytic in both MATH3101 and MATH3102 on MATH3103. |

**上下文**：

- `s801` 记号引入（❌）
  > We define the generic Fock module more precisely as follows.
- `s852` 记号引入（❌）
  > Let MATH2976 be the MATH2977-submodule of MATH2978 generated by MATH2979, MATH2980, and MATH2981 for all homogeneous MATH2982, MATH2983, MATH2984, and MATH2985 such that MATH2986.

---

<a id="49"></a>
### 49. 2202.05496 · `prop:Verma_structure` · assertion · 已标

**位置**：Preliminaries > The Virasoro algebra at central charge c_{p,1}　**节路径**：[6, 8]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s207` |  | Non-zero (necessarily injective) homomorphisms between reducible Verma modules MATH618 are completely described by the following embedding diagrams (see for example REF129): |
| 之前第 2 句 | `s210` |  | For each MATH625 and MATH626, every non-zero submodule of MATH627 is generated by its singular vectors, that is, its MATH628-eigenvectors which are annihilated by MATH629 for MATH630 (see REF130). |
| 之前第 1 句 | `s211` |  | Since a singular vector of conformal weight MATH631 in MATH632 induces a non-zero MATH633-module homomorphism MATH634, we can thus make the following observations based on the above embedding diagrams: |
| 之后第 1 句 | `s215` |  | Taking MATH642, the maximal proper submodule of MATH643 is generated by the singular vector MATH644, and the irreducible quotient MATH645 is a vertex operator algebra with vacuum MATH646 and conformal vector MATH647 REF131. |
| 之后第 2 句 | `s216` |  | We use MATH648 to denote MATH649 considered as a vertex operator algebra. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s212` | premise (前提) | ✅ | For MATH635 and MATH636, |

**条目**（并回本命题）：

- `prop:Verma_structure/item2` ✅
  - `s213` 1. Each non-zero submodule MATH637 in MATH638 or one of its quotients is generated by a unique (up to scale) singular vector of minimal conformal weight in MATH639.
- `prop:Verma_structure/item3` ✅
  - `s214` 2. The unique irreducible quotient of MATH640 is MATH641.

**上下文**：

- `s200` 记号引入（✅）
  > Let MATH582 and MATH583.

---

<a id="50"></a>
### 50. 2006.04872 · `prop:whocares` · assertion · 已标

**位置**：Primality of orthogeodesics > Model surfaces, the general case　**节路径**：[9, 13]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s337` |  | The proof of both propositions will use model surfaces. |
| 之前第 4 句 | `s338` |  | Why there is a difference between the two propositions is straightforward however: an oriented orthogeodesic and its opposite define the same immersed pair of pants which in turn define the partial order. |
| 之前第 3 句 | `s339` |  | Hence, the only way to differentiate between them is if they have a different boundary element they leave from. |
| 之前第 2 句 | `s340` |  | Given a topological surface MATH524, homeomorphic to MATH525 and of negative Euler characteristic, we define a MATH526-model surface MATH527 to be a hyperbolic surface with all ordered boundary elements realized as cone points of angles MATH528 provided such a surface exists. |
| 之前第 1 句 | `s341` |  | Note that if MATH529, then the corresponding boundary element of MATH530 is a cusp. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s342` | premise (前提) | ✅ | Let MATH531 and MATH532 be a choices of model surface MATH533 and let MATH534 be a homotopy class of path with end points on boundary elements. |
| `s343` | conclusion (结论) | ✅ | The unique geodesic representative of MATH535 on MATH536 is properly immersed if and only if it is properly immersed on MATH537. |

---

<a id="51"></a>
### 51. 2005.02821 · `spectrum` · assertion · 已标

**位置**：{The spectrum of Beurling-Fourier algebra and complexification} > Point-spectrum Correspondence　**节路径**：[6, 7]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s358` |  | We remark that the above corollary is also clear from the discussion after the proof of Proposition REF101. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s359` | conclusion (结论) | ✅ | For MATH1047 we have MATH1048 if and only if MATH1049 for MATH1050 such that MATH1051. |
| `s360` | conclusion (结论) | ✅ | Consequently, if MATH1052 for any MATH1053 then MATH1054. |

**上下文**：

- `s265` 记号引入（❌）
  > Let MATH839 be a character of MATH840.
- `s278` 约定（✅）
  > Throughout the rest of this section, we use MATH871 for MATH872 and write MATH873 to denote the normal functional on MATH874 given by MATH875, MATH876.

**约定**：

- `s278` 作用域 [6, 7] ✅
  > Throughout the rest of this section, we use MATH871 for MATH872 and write MATH873 to denote the normal functional on MATH874 given by MATH875, MATH876.

---

<a id="52"></a>
### 52. 2409.01182 · `thm` · assertion · 已标

**位置**：Introduction > Statement of the main result　**节路径**：[1, 4]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s76` |  | Hauswirth, Hélein, and Pacard called MATH124 an exceptional domain if there is MATH125 satisfying REF65 and MATH126. |
| 之前第 4 句 | `s77` |  | A classification of exceptional domains in the plane whose boundary has a finite number of components was obtained by Traizet REF66. |
| 之前第 3 句 | `s78` |  | Using this classification, Jerison and Kamburov REF67 analyzed the structure of one-phase free boundaries in the plane. |
| 之前第 2 句 | `s79` |  | Their result, though probably requiring non-trivial adaptations, could potentially justify the previous formal limit as MATH127, provided the solution is known to exist. |
| 之前第 1 句 | `s80` |  | Our main result is the following. |
| 之后第 1 句 | `s85` |  | The method developed in this paper is constructive and does not rely on conformal maps, although complex variables do play an important role in the analysis of some building blocks. |
| 之后第 2 句 | `s86` |  | There are a variety of directions in which Theorem REF69 might be generalized. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s81` | premise (前提) | ✅ | Assume that MATH128 and MATH129. |
| `s82` | conclusion (结论) | ✅ | For MATH130 sufficiently small, problem REF68 has a solution MATH131, MATH132 such that for any MATH133, MATH134 approaches MATH135 and MATH136 in MATH137 as MATH138. |
| `s83` | continuation (接续) | ✅ | Moreover there is MATH139 and MATH140 as MATH141 such that MATH142 approaches MATH143 for any compact set MATH144 and MATH145, uniformly on compact sets of MATH146. |
| `s84` | continuation (接续) | ✅ | Both MATH147 and MATH148 are even with respect to MATH149. |

**上下文**：

- `s67` 记号引入（✅）
  > Let MATH102.
- `s71` 记号引入（✅）
  > Let MATH111 be the width of the neck.

**带上的目标**：

- formula `overd00`（MATH68）✅
  - `s28` In these units MATH66 and MATH67, and our problem becomes MATH68, where MATH69 and MATH70 are now dimensionless parameters and MATH71 is given by MATH72.

---

<a id="53"></a>
### 53. 2110.07080 · `lem5.2` · assertion · 已标

**位置**：A toric complete intersection family　**节路径**：[5]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s324` | 是 | Let MATH596 be a smooth point near the boundary point MATH597, and denote by MATH598 the monodromy operators on MATH599 given by small loops (based at MATH600) about MATH601 and MATH602. |
| 之前第 4 句 | `s325` |  | According to REF82, there is an ordered integral (symplectic) basis MATH603 in terms of which the (dual) intersection matrix is given by MATH604, and the monodromy operators become MATH605. |
| 之前第 3 句 | `s326` |  | The discriminant locus MATH606 touches each coordinate line at a fifth-order tangent point, which provides an MATH607 singularity. |
| 之前第 2 句 | `s327` |  | Resolving any one of these singularities by blowing up MATH608 times, we obtain a sequence of exceptional divisors MATH609, MATH610. |
| 之前第 1 句 | `s328` |  | By REF83, the monodromy matrix corresponding to MATH611 is given by: MATH612 |
| 之后第 2 句 | `s331` |  | By the above lemma, it is enough to consider MATH615 for the purpose of computing monodromy logarithms of all MATH616. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s329` | conclusion (结论) | ✅ | For MATH613, up to constants, all MATH614 have the same unilpotent monodromy logarithm. |

**上下文**：

- `s311` 记号引入（✅）
  > Define the following special family MATH568, where MATH569 are coordinates of two MATH570 respectively, and the indexes MATH571 are considered as elements in MATH572.
- `s317` 记号引入（✅）
  > Denote the intersection points of coordinate hyperplanes by MATH588.
- `s324` 记号引入（✅）
  > Let MATH596 be a smooth point near the boundary point MATH597, and denote by MATH598 the monodromy operators on MATH599 given by small loops (based at MATH600) about MATH601 and MATH602.

---

<a id="54"></a>
### 54. 2108.12785 · `HN17` · assertion · 已标

**位置**：The category \mathscr{BC} > The category \mathscr{BC} and coherent sheaves on the Fargues-Fontaine curve > Harder-Narasimhan filtration on BC's　**节路径**：[17, 21, 26]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s354` | conclusion (结论) | ✅ | (REF134) A sub-BC MATH997 of MATH998, containing no MATH999, satisfies MATH1000 or, equivalently, has slopes MATH1001. |

---

<a id="55"></a>
### 55. 2103.00377 · `lem:cover-weight` · assertion · 已标

**位置**：Modular character triples and the inductive BAW condition > Covering of weights　**节路径**：[7, 10]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s289` |  | Note that MATH768 and denote by MATH769 the associated character in MATH770 which lifts to MATH771. |
| 之前第 4 句 | `s290` |  | Also note that MATH772 is normal in MATH773. |
| 之前第 3 句 | `s291` |  | Following Brough-Späth REF88, a weight MATH774 of MATH775 with MATH776 is said to cover MATH777. |
| 之前第 2 句 | `s292` |  | In addition, there are some Clifford-like properties for weights between MATH778 and MATH779; see REF89. |
| 之前第 1 句 | `s293` |  | For later use, we prove the following lemma. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s294` | premise (前提) | ✅ | Suppose that MATH780 are finite groups with MATH781. |
| `s295` | premise (前提) | ✅ | Let MATH782, MATH783, MATH784 be weights of MATH785, MATH786, MATH787 respectively. |
| `s296` | conclusion (结论) | ✅ | If MATH788 covers MATH789 and MATH790 covers MATH791, then MATH792 covers MATH793. |

**上下文**：

- `s158` 记号引入（❌）
  > Let MATH435 be a finite group, MATH436 and MATH437 with MATH438.
- `s276` 记号引入（✅）
  > Let MATH725 be finite groups such that MATH726 is an MATH727-group and MATH728 a normal MATH729-subgroup of MATH730 contained in MATH731.
- `s278` 记号引入（❌）
  > Let MATH736 be the (unique) block of MATH737 covering MATH738 and MATH739 be a defect group of MATH740.
- `s279` 记号引入（❌）
  > Let MATH741 be the Brauer correspondent of MATH742.
- `s280` 记号引入（✅）
  > Denote MATH743 and let MATH744 be the unique block of MATH745 covered by MATH746.
- `s281` 记号引入（✅）
  > Then by REF86, there is a natural bijection MATH747, which is called the Dade-Glauberman-Nagao (DGN) correspondence.
- `s283` 记号引入（❌）
  > Let MATH751.
- `s285` 记号引入（✅）
  > Let MATH754 be a weight of MATH755 and we set MATH756.
- `s286` 记号引入（✅）
  > Let MATH757 be a subgroup of MATH758 such that MATH759 and MATH760 is an MATH761-group.

---

<a id="56"></a>
### 56. 1708.05648 · `ReifenbergII` · assertion · 已标

**位置**：Background for the proof of the Theorem mainG > {Generalized Reifenberg theorem}　**节路径**：[29, 31]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s462` |  | See Theorem 3.3 in REF245 for the proof. |
| 之前第 3 句 | `s464` |  | We also need the following discrete version of Reifenberg's theorem. |
| 之前第 2 句 | `s465` |  | Here we assume the set MATH971 to be a discrete subset of MATH972 such that the balls MATH973 are pairwise disjoint balls where MATH974. |
| 之前第 1 句 | `s466` | 是 | Define MATH975. |
| 之后第 1 句 | `s468` |  | See Theorem 3.4 in REF246 for the proof. |
| 之后第 2 句 | `s469` |  | In this subsection we state the MATH982-approximation theorem which together with a covering argument, are the main ingredients of the proof of Theorem REF247. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s467` | conclusion (结论) | ✅ | There exist dimensional constant MATH976 and MATH977 such that if MATH978 satisfies MATH979 for all MATH980, then we have MATH981. |

**上下文**：

- `s411` 约定（✅）
  > Throughout this Appendix we assume that MATH856.
- `s466` 记号引入（✅）
  > Define MATH975.

**约定**：

- `s411` 作用域 [29] ✅
  > Throughout this Appendix we assume that MATH856.

---

<a id="57"></a>
### 57. 1907.09403 · `thm:L1-CalphaW12` · assertion · 已标

**位置**：Introduction > Main results　**节路径**：[1, 2]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s50` |  | Hence, as a consequence of Lemma REF47(i), in this situation the notion of stability is independent of the particular representative chosen for MATH85. |
| 之前第 4 句 | `s51` |  | Our first main result provides a universal interior a priori bound on the MATH86 norm of solutions when MATH87. |
| 之前第 3 句 | `s52` |  | Actually, in every dimension we can prove also a higher integrability result for the gradient (with respect to the natural energy space MATH88). |
| 之前第 2 句 | `s53` |  | Since the result is local, we state it in the unit ball. |
| 之前第 1 句 | `s54` |  | Also, because stable solutions MATH89 can be approximated by smooth ones (at least when MATH90 and MATH91 is convex; see REF48), we shall state the result as an a priori bound assuming that MATH92 is smooth. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s55` | premise (前提) | ✅ | Let MATH93 denote the unit ball of MATH94. |
| `s56` | premise (前提) | ✅ | Assume that MATH95 is a stable solution of MATH96, with MATH97 locally Lipschitz and nonnegative. |
| `s57` | conclusion (结论) | ✅ | Then MATH98, where MATH99 and MATH100 are dimensional constants. |
| `s58` | continuation (接续) | ✅ | In addition, if MATH101 then MATH102, where MATH103 and MATH104 are dimensional constants. |

---

<a id="58"></a>
### 58. 2009.03492 · `pro:actionRB` · assertion · 已标

**位置**：Rota-Baxter Lie algebroids and Rota-Baxter Lie groupoids > Rota-Baxter Lie algebroids　**节路径**：[11, 12]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s323` | 是 | Let MATH522 be an action of the Rota-Baxter Lie algebra MATH523 on a manifold MATH524. |
| 之前第 4 句 | `s324` |  | Consider the direct sum bundle MATH525. |
| 之前第 3 句 | `s325` |  | Then MATH526. |
| 之前第 2 句 | `s326` |  | There is naturally a Lie algebroid structure on MATH527 whose anchor MATH528 is the projection to MATH529 and whose bracket is determined by MATH530, for all MATH531. |
| 之前第 1 句 | `s327` |  | Consider the bundle map MATH532 defined by MATH533. |
| 之后第 1 句 | `s329` |  | The Rota-Baxter algebroid MATH536 will be called the action Rota-Baxter algebroid in the sequel. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s328` | conclusion (结论) | ✅ | With the above notations, the bundle map MATH534 defined by REF99 is a Rota-Baxter operator on the Lie algebroid MATH535. |

**上下文**：

- `s316` 记号引入（✅）
  > Let MATH498 be a left action of a Lie algebra MATH499 on a manifold MATH500, that is, a Lie algebra homomorphism from MATH501 to the Lie algebra MATH502 of vector fields.
- `s318` 记号引入（✅）
  > This Lie algebroid is called the action Lie algebroid of the Lie algebra MATH507 and the action MATH508, and denoted by MATH509.
- `s323` 记号引入（✅）
  > Let MATH522 be an action of the Rota-Baxter Lie algebra MATH523 on a manifold MATH524.

**带上的目标**：

- formula `eq:actionRB`（MATH533）✅
  - `s327` Consider the bundle map MATH532 defined by MATH533.

---

<a id="59"></a>
### 59. 2404.14628 · `lem:SmallSetEdges` · assertion · 已标

**位置**：Lemmas on GCD graphs　**节路径**：[12]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s435` | premise (前提) | ✅ | Let MATH892 be a GCD graph with edge density MATH893 and let MATH894. |
| `s436` | leadin (引导) | ✅ | Then one of the following holds: |

**条目**（并回本命题）：

- `lem:SmallSetEdges/item2` ✅
  - `s437` (a) For all sets MATH895 and MATH896 such that MATH897 and MATH898, we have MATH899.
- `lem:SmallSetEdges/item3` ✅
  - `s438` (b) There is a GCD subgraph MATH900 of MATH901 such that MATH902, MATH903 and MATH904.

---

<a id="60"></a>
### 60. 2106.09220 · `cor:lin2` · assertion · 已标

**位置**：Inner problem and the completion of the proof of Theorem thm:main > Linear theory　**节路径**：[16, 17]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s565` | premise (前提) | ✅ | Assume that MATH1380 and REF473 holds. |
| `s566` | conclusion (结论) | ✅ | Then one can find a solution MATH1381 to the equation MATH1382 for a suitable MATH1383, which also satisfies MATH1384. |
| `s567` | continuation (接续) | ✅ | Also, MATH1385 and MATH1386 are linear in MATH1387, and MATH1388 for a constant MATH1389 depending only on MATH1390, MATH1391 and MATH1392. |

**带上的目标**：

- formula `eq:ortho1`（MATH1184）✅
  - `s490` In Subsection REF397, we establish the unique solvability and a priori estimate of the non-uniform inhomogeneous parabolic equation MATH1183 under the assumption that MATH1184.

---

<a id="61"></a>
### 61. 2101.12186 · `theorem#55` · assertion · 已标

**位置**：One-parameter degenerations > Kulikov models　**节路径**：[8, 9]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s144` | 是 | Let MATH251 denote the analytic germ of a smooth curve at a point MATH252 and let MATH253. |
| 之前第 4 句 | `s145` | 是 | Let MATH254 be a family of smooth analytic K3 surfaces. |
| 之前第 1 句 | `s148` |  | A key result is the theorem of Kulikov REF72 and Persson-Pinkham REF73: |
| 之后第 1 句 | `s151` |  | Assume for notational convenience that the strata of MATH268 are globally normal crossings. |
| 之后第 2 句 | `s152` |  | Let MATH269 denote the irreducible components, MATH270 and MATH271 the double curves and triple points, respectively. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s149` | premise (前提) | ✅ | Let MATH262 be a family of analytic K3 surfaces admitting an extension MATH263 for which every component of MATH264 is Kähler. |
| `s150` | conclusion (结论) | ✅ | There is a base change MATH265 and a sequence of bimeromorphic modifications MATH266 of the pullback, such that MATH267 is a Kulikov model. |

**上下文**：

- `s144` 记号引入（✅）
  > Let MATH251 denote the analytic germ of a smooth curve at a point MATH252 and let MATH253.
- `s145` 记号引入（❌）
  > Let MATH254 be a family of smooth analytic K3 surfaces.

---

<a id="62"></a>
### 62. 2404.14628 · `thm:variance` · assertion · 已标

**位置**：Proof outline　**节路径**：[3]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s46` |  | The fact that the above union is disjoint follows readily from our assumption that MATH109. |
| 之前第 4 句 | `s47` |  | For the same reason, we restricted the union to MATH110, because otherwise the interval MATH111 does not intersect MATH112. |
| 之前第 3 句 | `s48` |  | We thus have MATH113, as well as MATH114. |
| 之前第 2 句 | `s49` |  | As a consequence, MATH115. |
| 之前第 1 句 | `s50` |  | We shall deduce Theorem REF40 from the following bound on the variance of the random variable MATH116. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s51` | premise (前提) | ✅ | Assume the above notation. |
| `s52` | conclusion (结论) | ✅ | Then, for every fixed MATH117, we have MATH118; the implied constant depends at most on MATH119. |

**上下文**：

- `s41` 约定（✅）
  > Throughout the rest of this paper, we fix a function MATH94 such that MATH95 (where MATH96 is as defined in REF38) as MATH97.

**约定**：

- `s41` 作用域 [3] ✅
  > Throughout the rest of this paper, we fix a function MATH94 such that MATH95 (where MATH96 is as defined in REF38) as MATH97.

---

<a id="63"></a>
### 63. 1801.01389 · `lm:commT0A` · assertion · 已标

**位置**：Analysis of the excitation Hamiltonian J_N > Analysis of e^{-A} H_N e^{A} .　**节路径**：[13, 16]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 4 句 | `s899` |  | In this section, we analyse the action of the cubic exponential on MATH1909. |
| 之前第 1 句 | `s902` |  | To show the proposition we use the following lemma. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s903` | premise (前提) | ✅ | Let MATH1915 be defined as in REF679 and let MATH1916 as defined in Lemma REF680. |
| `s904` | conclusion (结论) | ✅ | Then, under the assumptions of Proposition REF681, MATH1917 with MATH1918 and MATH1919 |
| `s905` | continuation (接续) | ✅ | For all MATH1920 (but not for MATH1921) we have MATH1922. |

**带上的目标**：

- formula `eq:defA`（MATH723）✅
  - `s314` More precisely, we define the skew-symmetric operator MATH722 by MATH723 where MATH724 corresponds to low momenta and MATH725 to high momenta (by definition MATH726).
- unit `lm:commHA`（）✅
  - `s382` Let MATH870 be non-negative, compactly supported and spherically symmetric.
  - `s383` Let MATH871 and MATH872 be defined as in REF272 and, respectively, after (REF273).
  - `s384` Then, MATH873 where MATH874 and MATH875
  - `s385` We have MATH876 for a constant MATH877, all MATH878, MATH879 and all MATH880, and MATH881 for MATH882 and all MATH883 (but not for MATH884).
- unit `thm:tGNo1`（）✅
  - `s318` Let MATH732 be non-negative, compactly supported and spherically symmetric.
  - `s319` Let MATH733 be defined as in (REF225).
  - `s320` For MATH734, we use again the notation MATH735, MATH736 and we recall the notation MATH737 from (REF226).
  - `s321` Let MATH738
  - `s322` Moreover, for every MATH739 we define MATH740
  - `s323` With the coefficients MATH741 and MATH742, we construct the operator MATH743 quadratic in the MATH744-fields.
  - `s324` Then, we have MATH745 for an error term MATH746 satisfying, on MATH747, MATH748.

---

<a id="64"></a>
### 64. 1809.03803 · `thm:4` · assertion · 已标

**位置**：Jump estimates for discrete operators of Radon type: general theory　**节路径**：[17]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之后第 1 句 | `s345` |  | Inequality REF229 implies inequalities REF230 and REF231 by appealing to REF232 and the Marcinkiewicz interpolation theorem. |
| 之后第 2 句 | `s346` |  | From now on, for every MATH812, we shall abbreviate MATH813, MATH814, and MATH815. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s342` | premise (前提) | ✅ | Suppose that MATH802 is a family of convolution operators satisfying conditions REF224, REF225, REF226, and REF227 from Definition REF228. |
| `s343` | conclusion (结论) | ✅ | Then, for every MATH803, there is MATH804 such that, for every MATH805, we have MATH806. |
| `s344` | continuation (接续) | ✅ | In particular, for every MATH807 and MATH808, there is MATH809 such that MATH810, for every MATH811. |

**上下文**：

- `s326` 记号引入（✅）
  > Let MATH734 be the identity matrix of size MATH735 and let MATH736 be the diagonal MATH737 matrix such that MATH738.
- `s327` 记号引入（✅）
  > Let MATH739 be the quasi-norm associated with MATH740.

**带上的目标**：

- unit `def:1`（）✅
  - `s330` For every MATH744, let MATH745 be an absolutely summable function.
  - `s331` Consider the corresponding convolution operators MATH746 and multipliers MATH747.
  - `s332` Suppose that we are given the following objects.
  - `s336` Suppose that the following conditions hold.
  - `s337` For every MATH765 and every MATH766, MATH767.
  - `s338` For every MATH768, there exist MATH769 and MATH770 such that, for every MATH771, every multi-index MATH772, every integers MATH773 such that MATH774, MATH775, and MATH776, and every MATH777 with MATH778, we have MATH779.
  - `s339` For every MATH780 there exists MATH781 such that, for every MATH782, every MATH783, every MATH784, and every MATH785 with MATH786 for all MATH787, we have MATH788.
  - `s340` There is a family of multipliers MATH789, indexed by MATH790, that are uniformly bounded on MATH791 for all MATH792.
  - `s341` Moreover, for every MATH793 there exists MATH794 such that, for every MATH795, every MATH796, every MATH797, and every MATH798 with MATH799 for all MATH800, we have MATH801.

---

<a id="65"></a>
### 65. 1612.09194 · `letshopeitiscorrect` · assertion · 已标

**位置**：Proof of Proposition newpropindep　**节路径**：[34]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之后第 2 句 | `s622` |  | Finally, we can conclude the proof of Proposition REF264. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s620` | conclusion (结论) | ✅ | Any non-trivial linear combination of the functions MATH1273 is non-zero, i.e., they are linearly independent. |

**上下文**：

- `s512` 记号引入（❌）
  > Let us define MATH1008 as the vector realizing the minimal MATH1009-distance from the unit vector MATH1010 to the subspace MATH1011; namely, if MATH1012, then we require that MATH1013 is orthogonal to all MATH1014, for MATH1015.
- `s522` 记号引入（❌）
  > Let us introduce some notation.
- `s584` 记号引入（❌）
  > Let us prove this Lemma, that was used in the proof of Theorem REF247.
- `s599` 记号引入（❌）
  > Let MATH1215 denote the Identity (infinite) matrix and let us denote MATH1216, where MATH1217 and MATH1218
- `s607` 记号引入（✅）
  > Let us now consider MATH1233.

---

<a id="66"></a>
### 66. 1709.09637 · `prop_counting_Dp_fields` · assertion · 已标

**位置**：Counting families of fields > Dihedral groups D_p　**节路径**：[9, 11]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s156` |  | Klüners REF83 obtained the lower bound MATH407 predicted by Malle's conjecture REF84. |
| 之前第 4 句 | `s157` |  | Klüners also showed that Malle's conjectured upper bound MATH408 follows from a special case of the Cohen-Lenstra heuristics REF85, as well as proving REF86 an unconditional upper bound MATH409. |
| 之前第 3 句 | `s158` |  | This has recently been improved by Cohen and Thorne REF87, based on nontrivial bounds of REF88 for averages of MATH410-torsion over quadratic fields, to MATH411. |
| 之前第 2 句 | `s159` |  | We require a lower bound that includes a ramification restriction. |
| 之前第 1 句 | `s160` |  | We let Property MATH412 be the analog of Property MATH413 in which we only count MATH414-fields and with the ramification restriction MATH415 for all tamely ramified primes. |
| 之后第 1 句 | `s165` |  | Note: here we use the notation MATH431 to denote the MATH432-torsion subgroup of the class group MATH433 of the field MATH434; see e.g. (REF89) for the definition. |
| 之后第 2 句 | `s166` |  | Next we count degree MATH435 MATH436-fields with a fixed discriminant. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s161` | premise (前提) | ✅ | For MATH416 an odd prime, let MATH417 act on the MATH418 vertices of the regular MATH419-gon in the usual way, and let MATH420 count those fields MATH421 with the following ramification restriction MATH422: every rational prime that ramifies tamely in MATH423 has inertia group generated by an element in the conjugacy class MATH424 of reflections. |
| `s162` | conclusion (结论) | ✅ | Then MATH425. |
| `s163` | continuation (接续) | ✅ | Further, MATH426 holds. |
| `s164` | continuation (接续) | ✅ | More generally, if we know that for all quadratic fields MATH427 we have MATH428 for a certain exponent MATH429, then MATH430 holds. |

---

<a id="67"></a>
### 67. 1904.09434 · `theo:30xa,1` · assertion · 已标

**位置**：Metric estimates > Estimates on the ray.　**节路径**：[20, 30]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s377` |  | By picking MATH853 as well as MATH854 in estimate (REF156) suitably small for the desired MATH855 and making MATH856 small enough to produce MATH857 correspondingly large to absorb the constants, we get the claim of Step II. |
| 之前第 4 句 | `s378` |  | Theorem REF157 follows directly from Step II. |
| 之前第 3 句 | `s379` | 是 | Let MATH858 denote the external ray of MATH859 which lands at MATH860. |
| 之前第 2 句 | `s380` |  | Use notations MATH861 and MATH862 from the previous section and let MATH863, etc, by the indicator functions. |
| 之前第 1 句 | `s381` |  | MATH864 is the MATH865-dimensional Lebesgue measure of the plane. |
| 之后第 1 句 | `s383` |  | Let us start with a lemma. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s382` | conclusion (结论) | ✅ | There exist a bound MATH866, MATH867, and MATH868 such that for every MATH869 and if MATH870 MATH871. |

**上下文**：

- `s379` 记号引入（✅）
  > Let MATH858 denote the external ray of MATH859 which lands at MATH860.

---

<a id="68"></a>
### 68. 1902.05321 · `lem:BG` · assertion · 已标

**位置**：The surgery programme for slice disc exteriors. > The homotopy type　**节路径**：[9, 10]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s124` |  | Recall that two MATH254-homotopy ribbon discs MATH255 and MATH256 for a knot MATH257 are called compatible if there is an isomorphism MATH258 that satisfies MATH259, where MATH260 denotes the inclusion induced map and MATH261 for MATH262. |
| 之前第 4 句 | `s125` |  | Such an isomorphism MATH263 will be called a compatible isomorphism. |
| 之前第 3 句 | `s126` | 是 | Let MATH264 and MATH265 be two MATH266-homotopy ribbon discs for a knot MATH267. |
| 之前第 2 句 | `s127` |  | The first step in the surgery programme consists of showing that MATH268 and MATH269 have the same homotopy type. |
| 之前第 1 句 | `s128` |  | To achieve this, we describe the homotopy type of arbitrary MATH270-homotopy ribbon disc exteriors: they are Eilenberg-Maclane spaces MATH271. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s129` | premise (前提) | ✅ | Let MATH272 be either MATH273 or MATH274. |
| `s130` | conclusion (结论) | ✅ | If MATH275 is a MATH276-homotopy ribbon disc for a knot MATH277, then its exterior MATH278 is a MATH279. |
| `s131` | continuation (接续) | ✅ | In particular, |

**条目**（并回本命题）：

- `lem:BG/item2` ✅
  - `s132` 1. all MATH280-homotopy ribbon disc exteriors are homotopy equivalent to one another;
- `lem:BG/item3` ✅
  - `s133` 2. two MATH281-homotopy ribbon discs are compatible if and only if they are homotopy equivalent rel.boundary.

**上下文**：

- `s1` 记号引入（❌）
  > Let MATH1 be either the infinite cyclic group MATH2 or the Baumslag-Solitar group MATH3.
- `s2` 记号引入（❌）
  > Let MATH4 be a slice knot admitting a slice disc MATH5 in the 4-ball whose exterior has fundamental group MATH6.
- `s123` 约定（✅）
  > From now on, MATH251 denotes either MATH252 or MATH253.
- `s126` 记号引入（❌）
  > Let MATH264 and MATH265 be two MATH266-homotopy ribbon discs for a knot MATH267.

**约定**：

- `s123` 作用域 [9] ✅
  > From now on, MATH251 denotes either MATH252 or MATH253.

---

<a id="69"></a>
### 69. 2310.05756 · `hatcher` · assertion · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s2` |  | For MATH2, the conjecture was first proved in 2019 by Bamler-Kleiner using Ricci flow. |
| 之前第 4 句 | `s3` |  | In 1959, S. |
| 之前第 3 句 | `s4` |  | Smale proved that for the round MATH3-sphere MATH4, the inclusion of the isometry group MATH5 into the diffeomorphism group MATH6 is a homotopy equivalence and he conjectured that the analogous result holds for MATH7, that is that MATH8 is a homotopy equivalence. |
| 之前第 2 句 | `s5` |  | In 1982, A. |
| 之前第 1 句 | `s6` |  | Hatcher REF16 proved the "Smale conjecture": |
| 之后第 1 句 | `s8` |  | More generally, the (generalized) Smale conjecture asks |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s7` | conclusion (结论) | ✅ | The inclusion MATH9 is a homotopy equivalence. |

---

<a id="70"></a>
### 70. 1502.01141 · `ori on even CY` · assertion · 已标

**位置**：Orientability for even dimensional Calabi-Yau　**节路径**：[2]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s99` |  | We fix a Calabi-Yau MATH206-fold MATH207, and denote the determinant line bundle of a coarse moduli space MATH208 of simple sheaves by MATH209 with MATH210. |
| 之前第 1 句 | `s100` |  | The Serre duality pairing defines a non-degenerate quadratic form MATH211 on MATH212 and gives a trivialization MATH213. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s101` | premise (前提) | ✅ | Let MATH214 be a projective Calabi-Yau MATH215-fold with MATH216, MATH217 be a coarse moduli space of simple sheaves with fixed Chern classes. |
| `s102` | conclusion (结论) | ✅ | Then the structure group of MATH218 can be reduced to MATH219, i.e. the corresponding real line bundle MATH220 of MATH221 is trivial. |
| `s103` | continuation (接续) | ✅ | In particular, MATH222. |

**上下文**：

- `s73` 记号引入（❌）
  > Let MATH131 be the space of all unitary connections on MATH132, and MATH133 be the group of unitary gauge transformations.
- `s74` 记号引入（❌）
  > We denote the MATH134-principal bundle (of frames) of MATH135 by MATH136, fix a base point MATH137 and introduce the space MATH138 of gauge equivalent classes of framed connections.

---

<a id="71"></a>
### 71. 1803.02716 · `lemm:holder.space.interpolation` · assertion · 已标

**位置**：An interpolation lemma　**节路径**：[33]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s1281` |  | Observe that for MATH2646, MATH2647 on MATH2648. |
| 之前第 4 句 | `s1282` |  | Thus, we can write (because MATH2649 by REF1000): MATH2650. |
| 之前第 3 句 | `s1283` |  | In the last two equalities we used Lemma REF1001. |
| 之前第 2 句 | `s1284` |  | Together with REF1002, Lemma REF1003, we get REF1004. |
| 之前第 1 句 | `s1285` |  | We record a proof of the following interpolation inequality: |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1286` | conclusion (结论) | ✅ | For MATH2651 and MATH2652, we have MATH2653, with MATH2654. |

---

<a id="72"></a>
### 72. 1809.03803 · `prop:major-arc-singular` · assertion · 已标

**位置**：Applications to operators of Radon type on \mathbb{Z}^d > Condition MF:C and MF:D　**节路径**：[30, 33]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s515` |  | For the multipliers associated with the averaging Radon operators we apply Weyl's inequality REF394 with MATH1154, MATH1155 for MATH1156, and obtain MATH1157, provided that MATH1158. |
| 之前第 4 句 | `s516` |  | Choosing MATH1159, we obtain MATH1160 with the implicit constant independent of MATH1161. |
| 之前第 3 句 | `s517` |  | For the multipliers associated with the truncated singular Radon operators, we apply Weyl's inequality REF395 with MATH1162, MATH1163 for MATH1164 and obtain, taking into account REF396 and REF397, that MATH1165, provided that MATH1166. |
| 之前第 2 句 | `s518` |  | As before, choosing MATH1167, we obtain MATH1168 with the implicit constant independent of MATH1169. |
| 之前第 1 句 | `s519` |  | In order to prove inequality REF398 from condition REF399 or inequality REF400 from condition REF401, we will appeal to the following proposition. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s520` | premise (前提) | ✅ | Let MATH1170 be a convex set or a Boolean combination of finitely many convex sets and let MATH1171 be a continuous function. |
| `s521` | conclusion (结论) | ✅ | Then, for every MATH1172, MATH1173, and MATH1174, we have MATH1175, for any sequence MATH1176. |
| `s522` | continuation (接续) | ✅ | The implicit constant is independent of MATH1177, and the kernel MATH1178. |

**上下文**：

- `s468` 记号引入（❌）
  > Let us stress that the continuous Radon transforms play an important role in the proof of Theorem REF334.
- `s478` 记号引入（✅）
  > Let MATH1073 and MATH1074 be the multipliers corresponding to the kernels MATH1075 and MATH1076, respectively.

---

<a id="73"></a>
### 73. 1709.09637 · `thm_HIT` · assertion · 已标

**位置**：Counting families of fields > The alternating groups A_n and proof of Theorem thm_count_G_fields　**节路径**：[9, 18]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s267` |  | The method of proof, in imprecise terms, is as follows. |
| 之前第 4 句 | `s268` |  | Suppose that MATH783 has Galois group MATH784 over MATH785, resulting in, say, MATH786 different fields with Galois group MATH787 as MATH788 varies over all integral tuples with coordinates at most MATH789 in absolute value. |
| 之前第 3 句 | `s269` |  | Then by showing that MATH790 typically has Galois group MATH791 and very rarely has Galois group MATH792 (which occurs when the fields provided by MATH793 and MATH794 collide), we will deduce that MATH795 must have produced many different fields to begin with, that is, MATH796 must grow at least like a small power of MATH797. |
| 之前第 2 句 | `s270` |  | See also REF132 for a hint at a similar philosophy applied to generating infinitely many MATH798-extensions if one such extension is known. |
| 之前第 1 句 | `s271` |  | In order to put this into action in precise terms, we require a quantitative version of the Hilbert irreducibility theorem, for which we cite REF133: |
| 之后第 1 句 | `s275` |  | We also require the following key lemma: |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s272` | premise (前提) | ✅ | Suppose MATH799 is an irreducible polynomial with splitting field MATH800 over MATH801 such that MATH802. |
| `s273` | premise (前提) | ✅ | For any subgroup MATH803 set MATH804. |
| `s274` | conclusion (结论) | ✅ | Then for every MATH805 and every MATH806, MATH807. |

---

<a id="74"></a>
### 74. 1912.05938 · `prop:asymptoticinfinityY` · assertion · 已标

**位置**：Solving the Riemann-Hilbert problem > Asymptotic behavior at infinity　**节路径**：[48, 51]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s790` |  | Using this lemma, we can study the growth of the functions MATH1528 as MATH1529 tends to infinity. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s791` | premise (前提) | ✅ | Assume the quadratic differential MATH1530 is saddle-free and has only poles of order two. |
| `s792` | conclusion (结论) | ✅ | Then for any class MATH1531, there exists MATH1532 such that MATH1533 for MATH1534. |

---

<a id="75"></a>
### 75. 2203.13885 · `i0boundedness` · assertion · 已标

**位置**：Invariant subcategories > I_0 -invariants　**节路径**：[16, 17]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 4 句 | `s315` |  | For the proof of Lemma REF97, we will need a related statement adapted to MATH505. |
| 之前第 3 句 | `s316` |  | Because of the lack of an a priori MATH506-action, we cannot speak directly of MATH507-invariant objects in MATH508. |
| 之前第 2 句 | `s317` |  | Even if we could, there would be no convolution functor. |
| 之前第 1 句 | `s318` |  | Instead, as a proxy, we will look at the images of convolutions with MATH509-invariant objects in MATH510. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s319` | conclusion (结论) | ✅ | For any compact object MATH511, the functor MATH512 is left t-exact up to shift. |

**约定**：

- `s24` 作用域 [] ✅
  > Throughout this paper, we fix a field MATH16 of characteristic MATH17.

---

<a id="76"></a>
### 76. 2012.12019 · `t2` · assertion · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s48` |  | Note that a similar result was obtained in REF18 under different approximation assumptions. |
| 之前第 2 句 | `s49` |  | An interesting situation when the previous results apply is when MATH147 equals a product of tensor powers of several holomorphic line bundles, MATH148, where MATH149, MATH150, are sequences in MATH151 such that MATH152 as MATH153, where MATH154 and MATH155 are given. |
| 之前第 1 句 | `s50` |  | This means that MATH156 approximate the semiclassical ray MATH157 with a remainder MATH158, as MATH159 (cf.also REF19). |
| 之后第 1 句 | `s57` |  | We apply Theorem REF20 to study the asymptotic distribution of common zeros of random sequences of MATH185-tuples of sections of MATH186 as MATH187, see REF21 for previous results and references. |
| 之后第 2 句 | `s58` |  | Let MATH188 be a compact Kähler manifold of dimension MATH189 and let MATH190, MATH191, be a sequence of Hermitian holomorphic line bundles on MATH192. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s51` | premise (前提) | ✅ | Let MATH160 be a compact Kähler manifold of MATH161. |
| `s52` | premise (前提) | ✅ | Let MATH162 be smooth holomorphic Hermitian line bundles on MATH163 with MATH164 for MATH165 and one of them is strictly positive, say, MATH166 for some MATH167. |
| `s53` | premise (前提) | ✅ | Let MATH168, MATH169, be positive real numbers and set MATH170. |
| `s54` | premise (前提) | ✅ | Assume that there exist sequences MATH171, MATH172, in MATH173 and MATH174, MATH175 such that MATH176. |
| `s55` | premise (前提) | ✅ | Let MATH177 be the Bergman kernel function of MATH178. |
| `s56` | conclusion (结论) | ✅ | Then MATH179 where MATH180, MATH181 and MATH182, where MATH183 is the scalar curvature of MATH184. |

**上下文**：

- `s13` 记号引入（✅）
  > Let MATH36 be a compact Kähler manifold of MATH37 with Kähler form MATH38 and complex structure MATH39.
- `s14` 记号引入（❌）
  > Let MATH40, MATH41, be a sequence of holomorphic Hermitian line bundles on MATH42 with smooth Hermitian metrics MATH43.
- `s15` 记号引入（✅）
  > Let MATH44 be the Chern connection on MATH45 with curvature MATH46.
- `s16` 记号引入（✅）
  > Denote by MATH47 the Chern curvature form of MATH48.
- `s17` 记号引入（✅）
  > Let MATH49 be the Riemannian metric on MATH50 induced by MATH51 and MATH52.
- `s20` 记号引入（✅）
  > We denote by MATH59 the completion of MATH60 with respect to this norm.
- `s21` 记号引入（✅）
  > Let MATH61 be the space of holomorphic sections of MATH62 and let MATH63 be the orthogonal projection.
- `s22` 记号引入（✅）
  > The integral kernel MATH64 MATH65 of MATH66 with respect to MATH67 is smooth and is called the Bergman kernel.
- `s30` 记号引入（❌）
  > Let MATH93 be a compact Kähler manifold of dimension MATH94 and MATH95, MATH96, be a sequence of holomorphic Hermitian line bundles on MATH97 with singular Hermitian metrics MATH98 that satisfy MATH99, where MATH100 and MATH101.

---

<a id="77"></a>
### 77. 1707.02643 · `prop:average measure` · assertion · 已标

**位置**：Proof of the Erdős-Chvátal Simplex Conjecture for \frac{n}{C} \leq k\leq \frac{d-1}{d}n > Preliminaries　**节路径**：[59, 61]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s1618` |  | In addition to these previous results, we will need three more propositions. |
| 之前第 1 句 | `s1619` |  | The first proposition obtains an upper bound on the average of MATH3853-biased measures of MATH3854-wise cross intersecting families, using a simple coupling argument. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1620` | premise (前提) | ✅ | Let MATH3855 be some integers, and suppose that MATH3856 are MATH3857-wise cross intersecting families. |
| `s1621` | conclusion (结论) | ✅ | Then MATH3858. |

---

<a id="78"></a>
### 78. 2007.04924 · `eq:groth` · assertion · 已标

**位置**：Decategorification of the GIT {\mathcal H} -schober > Duality　**节路径**：[56, 57]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s671` |  | In this section we will construct a canonical duality isomorphism in MATH1488, MATH1489, where MATH1490 represents the pullback of equivariant KS-data under MATH1491. |
| 之前第 1 句 | `s672` |  | Concretely, MATH1492 |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s673` | leadin (引导) | ✅ | The following holds for the Grothendieck groups of MATH1493, MATH1494. |

**条目**（并回本命题）：

- `eq:groth/item2` ✅
  - `s674` 1. MATH1495 is freely generated by the classes MATH1496 for MATH1497.
- `eq:groth/item3` ✅
  - `s675` 2. MATH1498 is freely generated by the classes MATH1499 for MATH1500.

---

<a id="79"></a>
### 79. 1811.02461 · `proposition#245` · assertion · 已标

**位置**：Mutation, horn fillings, and higher Segal conditions > Outer horn descent and slice mutations　**节路径**：[22, 25]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s620` | conclusion (结论) | ✅ | If a simplicial object MATH1468 satisfies MATH1469-dimensional slice descent then it also satisfies outer horn descent above dimension MATH1470. |
| `s621` | continuation (接续) | ✅ | The converse "only if" is true for MATH1471. |

**上下文**：

- `s474` 记号引入（❌）
  > Let MATH1079 and MATH1080 be a stable MATH1081-category.
- `s491` 记号引入（❌）
  > Let MATH1108 be a stable MATH1109-category and denote the Waldhausen MATH1110-construction of MATH1111 by MATH1112.

---

<a id="80"></a>
### 80. 2007.04924 · `lem:point` · assertion · 已标

**位置**：Descent for weakly equivariant {\mathcal D} -modules > Descent for weakly equivariant {\mathcal D} -modules > The special case that X is a point　**节路径**：[72, 76, 78]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s932` | premise (前提) | ✅ | Assume MATH2107 and MATH2108. |
| `s933` | conclusion (结论) | ✅ | Then the inclusion MATH2109 induces an isomorphism MATH2110. |
| `s934` | continuation (接续) | ✅ | In particular MATH2111. |

---

<a id="81"></a>
### 81. 1607.08880 · `prop-sum` · assertion · 已标

**位置**：Monodromy action on relative cohomology　**节路径**：[9]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s198` | conclusion (结论) | ✅ | Then the image of the morphism MATH406 is the space MATH407 of MATH408-invariants. |
| `s200` | conclusion (结论) | ✅ | Hence by (i) the image of the morphism MATH411 is the space MATH412 of MATH413-invariants. |

**条目**（并回本命题）：

- `prop-sum/item2` ✅
  - `s197` (i) Assume that the morphism MATH405 is injective.
- `prop-sum/item3` ✅
  - `s199` (ii) If MATH409, then the map MATH410 is injective.

**上下文**：

- `s146` 记号引入（✅）
  > Let MATH275 be a smooth complex algebraic variety of dimension MATH276 with a proper morphism MATH277.
- `s147` 记号引入（✅）
  > Let MATH278 be a regular value of MATH279.
- `s149` 记号引入（✅）
  > Let MATH282 be a smooth loop passing through the point MATH283 that goes once around the MATH284 in the counter clockwise direction in such a way that there are no singular values of MATH285 on or inside MATH286.
- `s150` 记号引入（✅）
  > Denote by MATH287 the preimage MATH288.

---

<a id="82"></a>
### 82. 1901.04848 · `Prop:NonisotropicDivisorialContraction` · assertion · 已标

**位置**：Divisorial contractions in the non-isotropic case　**节路径**：[26]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s828` |  | Moreover, the S-equivalence in REF241 true even if MATH2137 is strictly MATH2138-semistable, so the curves contracted by MATH2139 are in direct correspondence with the curves of S-equivalent objects contracted by MATH2140, where this is the analogous morphism for MATH2141. |
| 之前第 4 句 | `s829` |  | When MATH2142 proper, that is, MATH2143 for all MATH2144, the codimension of the exceptional locus of MATH2145 is at least two, so the same remains true of MATH2146. |
| 之前第 3 句 | `s830` |  | When MATH2147, however, this exceptional locus has codimension one and the two moduli spaces MATH2148 are isomorphic. |
| 之前第 2 句 | `s831` |  | We explore in the next section when this divisor is contracted upon crossing the wall MATH2149. |
| 之前第 1 句 | `s832` |  | In this section we aim to prove the following result. |
| 之后第 1 句 | `s836` |  | By Lemma REF242, we know that the locus of strictly MATH2167-semistable objects has codimension one if and only if MATH2168 for some class MATH2169. |
| 之后第 2 句 | `s837` |  | In particular, this condition must be met if MATH2170 induces a divisorial contraction. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s833` | premise (前提) | ✅ | Assume that the potential wall MATH2150 is non-isotropic. |
| `s834` | conclusion (结论) | ✅ | Then MATH2151 induces a divisorial contraction on MATH2152 if and only if either there exists a spherical class MATH2153 such that MATH2154 or there exists an exceptional class MATH2155 such that MATH2156, MATH2157 is spherical, and MATH2158 for a nodal cycle MATH2159. |
| `s835` | continuation (接续) | ✅ | If MATH2160 is a MATH2161-stable spherical object of class MATH2162 (or MATH2163 in the second case), then the contracted divisor can be described as a Brill-Noether divisor for MATH2164: it is given either by the condition MATH2165 or by MATH2166. |

---

<a id="83"></a>
### 83. 1508.02032 · `est` · assertion · 已标

**位置**：The First Branching Law of A_{r,s;s,r}(k_1, k_2) > Matrix Coefficients of \omega(n, n; r,s)　**节路径**：[15, 17]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s567` |  | This will cause no loss of generality. |
| 之前第 4 句 | `s568` |  | Then as an element in MATH969, MATH970. |
| 之前第 3 句 | `s569` |  | We have for any MATH971, MATH972. |
| 之前第 2 句 | `s570` |  | When MATH973, MATH974 is in a compact group. |
| 之前第 1 句 | `s571` |  | We have MATH975. |
| 之后第 1 句 | `s577` |  | Proof: Without loss of generality, assume MATH985 and MATH986. |
| 之后第 2 句 | `s578` |  | This will cause no problem with the estimates of matrix coefficients. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s572` | premise (前提) | ✅ | Suppose MATH976. |
| `s573` | premise (前提) | ✅ | Let MATH977 be a matrix coefficient of smooth vectors for MATH978. |
| `s574` | premise (前提) | ✅ | Let MATH979 and MATH980. |
| `s575` | premise (前提) | ✅ | Let MATH981 be a MATH982-function on MATH983. |
| `s576` | conclusion (结论) | ✅ | Then MATH984. |

**上下文**：

- `s509` 约定（✅）
  > Throughout this section assume MATH872.
- `s510` 记号引入（❌）
  > Let MATH873 be diagonally embedded in MATH874.
- `s511` 记号引入（❌）
  > Let MATH875 be MATH876.
- `s563` 记号引入（✅）
  > Let MATH962.
- `s564` 记号引入（✅）
  > Let MATH963 and MATH964 be diagonally embedded in MATH965.
- `s565` 记号引入（✅）
  > Let MATH966.

**约定**：

- `s135` 作用域 [] ✅
  > Unless otherwise stated, the statements we underline in this paper will be assumed through out the rest of this paper.
- `s196` 作用域 [] ✅
  > Throughout this paper, we mostly work in the category of smooth representations.
- `s509` 作用域 [15] ✅
  > Throughout this section assume MATH872.

---

<a id="84"></a>
### 84. 2412.01216 · `corpolarweil` · assertion · 已标

**位置**：Introduction > Action of endomorphisms > Historical notes　**节路径**：[1, 2, 6]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s51` | 是 | Recall that an endomorphism MATH96 is called MATH97-polarized for some MATH98, if there is an ample line bundle MATH99 such that MATH100. |
| 之前第 4 句 | `s52` |  | For example, if MATH101, the MATH102-Frobenius is MATH103-polarized. |
| 之前第 3 句 | `s53` |  | If MATH104 is MATH105-polarized, then MATH106 for MATH107. |
| 之前第 2 句 | `s54` |  | So all polarized endomorphisms are straight. |
| 之前第 1 句 | `s55` |  | By Theorem REF24, we get the following consequence. |
| 之后第 1 句 | `s58` |  | This result generalizes Deligne's theorem REF27, which proves Weil's Riemann Hypothesis, for any straight endomorphisms. |
| 之后第 2 句 | `s59` |  | However, Deligne's theorem REF28 plays a key role in our proof of Theorem REF25 (hence Corollary REF26). |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s56` | premise (前提) | ✅ | Assume that MATH108 is a MATH109-straight endomorphism for some MATH110. |
| `s57` | conclusion (结论) | ✅ | Then for every MATH111, we have MATH112. |

**上下文**：

- `s1` 记号引入（❌）
  > Let MATH1 be a smooth irreducible projective variety over a field MATH2 with MATH3.
- `s2` 记号引入（✅）
  > Let MATH4 be any field embedding.
- `s3` 记号引入（❌）
  > Let MATH5 be a surjective endomorphism.
- `s10` 记号引入（✅）
  > Let MATH19 be a smooth irreducible projective variety over a field MATH20 with MATH21.
- `s11` 记号引入（✅）
  > Let MATH22 be a surjective endomorphism.
- `s51` 记号引入（❌）
  > Recall that an endomorphism MATH96 is called MATH97-polarized for some MATH98, if there is an ample line bundle MATH99 such that MATH100.

---

<a id="85"></a>
### 85. 2310.05756 · `classification` · assertion · 已标

**位置**：The Smale conjecture in lens spaces > Space of minimal tori in lens spaces　**节路径**：[2, 3]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s94` |  | The quotient MATH137 denotes the space of unoriented and unparameterized images of MATH138 under MATH139. |
| 之前第 4 句 | `s95` |  | Similarly MATH140 denotes the space of oriented but unparameterized images of MATH141 under isometries. |
| 之前第 3 句 | `s96` |  | We need the following classification for minimal tori in lens spaces due to Brendle REF68. |
| 之前第 2 句 | `s97` | 是 | Let MATH142 denote the projection map. |
| 之前第 1 句 | `s98` |  | We have: |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s99` | conclusion (结论) | ✅ | If MATH143 is an embedded minimal torus in round MATH144 then MATH145 for some Clifford torus MATH146 in MATH147. |

**上下文**：

- `s78` 记号引入（✅）
  > Let us denote the round MATH90-sphere MATH91.
- `s85` 记号引入（❌）
  > Let MATH116 denote the connected component of the identity of MATH117.
- `s97` 记号引入（✅）
  > Let MATH142 denote the projection map.

---

<a id="86"></a>
### 86. 1309.3267 · `l.osym` · assertion · 已标

**位置**：Tile odometers > Basic definitions　**节路径**：[22, 23]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s711` |  | When MATH1809 is a sequence of tiles such MATH1810 is a subtile of MATH1811, we call MATH1812 an ancestor tile of MATH1813. |
| 之前第 4 句 | `s712` |  | Restrictions MATH1814 of odometers to ancestor tiles MATH1815 of MATH1816 are called ancestor odometers of MATH1817. |
| 之前第 3 句 | `s713` |  | The following lemma asserts that this makes sense: |
| 之前第 1 句 | `s715` |  | By induction, tile odometers are easily seen to be centrally symmetric: |
| 之后第 1 句 | `s717` |  | Our main goal in this section is to prove inductively that each circle MATH1830 has an associated tile odometer. |
| 之后第 2 句 | `s718` |  | (Note that, inductively, the definition immediately gives that tile odometers for a given circle are unique up to odometer translation.) |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s716` | conclusion (结论) | ✅ | If MATH1825 is a tile odometer with domain MATH1826, then MATH1827 with domain MATH1828 is a translation of MATH1829. |

**上下文**：

- `s693` 记号引入（✅）
  > We write MATH1734 for the domain of MATH1735, and MATH1736 for the slope of MATH1737, which is the average of MATH1738 over squares MATH1739; this is a measure of an average gradient for MATH1740.
- `s695` 记号引入（✅）
  > We say that two partial odometers MATH1742 and MATH1743 are translations of one another if MATH1744, for some MATH1745 and MATH1746.

---

<a id="87"></a>
### 87. 1504.04132 · `prop:1` · assertion · 已标

**位置**：Oscillation seminorm　**节路径**：[3]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s71` |  | It is not difficult to see that every Cauchy sequence has a limit. |
| 之前第 4 句 | `s72` |  | But, unlike the one-parameter situation, it is not true that every convergent two-parameter sequence must be bounded. |
| 之前第 3 句 | `s73` |  | To see this it suffices to consider MATH123 |
| 之前第 2 句 | `s74` |  | This is the main obstacle which prevents the two-parameter supremum norm from being controlled from above by the oscillation seminorm. |
| 之前第 1 句 | `s75` |  | However, the two-parameter oscillation seminorm is still a very useful object in problems involving pointwise convergence. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s76` | premise (前提) | ✅ | Suppose that MATH124 is a sequence of complex numbers such that for every lacunary sequence MATH125 the oscillation seminorm MATH126 is finite. |
| `s77` | conclusion (结论) | ✅ | Then the limit MATH127 exists. |

**上下文**：

- `s65` 记号引入（✅）
  > Let us fix a lacunary sequence MATH103, i.e. a sequence satisfying MATH104 for all MATH105 and some MATH106.
- `s67` 记号引入（✅）
  > We say that a two-parameter sequence of complex numbers MATH109 converges to MATH110 if for every MATH111 there is MATH112 such that for all MATH113 MATH114.
- `s70` 记号引入（✅）
  > We say that a two-parameter sequence MATH118 is a Cauchy sequence if for all MATH119 there is MATH120 such that for all MATH121 MATH122.

---

<a id="88"></a>
### 88. 1309.3267 · `p.diamond` · assertion · 已标

**位置**：Two Degenerate Cases > The diamond circles　**节路径**：[10, 13]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s322` | conclusion (结论) | ✅ | For every diamond circle MATH659, the odometer MATH660 satisfies MATH661 for all MATH662 and MATH663. |
| `s323` | continuation (接续) | ✅ | Moreover, the only infinite connected subset MATH664 such that MATH665 is MATH666. |

---

<a id="89"></a>
### 89. 1808.01468 · `cor:main` · assertion · 已标

**位置**：Main result. > Reformulation of the main result in terms of quantum LS paths.　**节路径**：[9, 14]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s358` | 是 | Let MATH1277 be such that MATH1278, and define MATH1279 as in REF199. |
| 之前第 1 句 | `s359` |  | The following is a corollary of Theorem REF200. |
| 之后第 1 句 | `s361` |  | We will give a proof of this corollary in §REF201. |
| 之后第 2 句 | `s362` |  | Here we apply the formula REF202 in Theorem REF203 to the case that MATH1282 is a minuscule weight, i.e., MATH1283 for all MATH1284; we know that MATH1285 is just a fundamental weight MATH1286 satisfying the condition that MATH1287. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s360` | conclusion (结论) | ✅ | For MATH1280, the following equality holds: MATH1281. |

**上下文**：

- `s358` 记号引入（✅）
  > Let MATH1277 be such that MATH1278, and define MATH1279 as in REF199.

---

<a id="90"></a>
### 90. 1612.09194 · `lm:convolve-bound` · assertion · 已标

**位置**：Proof of Proposition newpropindep　**节路径**：[34]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s599` | 是 | Let MATH1215 denote the Identity (infinite) matrix and let us denote MATH1216, where MATH1217 and MATH1218 |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s600` | premise (前提) | ✅ | Using the same notation as in Lemma REF250, assume that MATH1219 is chosen so that MATH1220. |
| `s601` | conclusion (结论) | ✅ | Then, for any MATH1221 we have MATH1222. |
| `s602` | continuation (接续) | ✅ | In particular, this implies that MATH1223. |
| `s603` | continuation (接续) | ✅ | Inductively, one can show that for every MATH1224 MATH1225. |

**上下文**：

- `s512` 记号引入（❌）
  > Let us define MATH1008 as the vector realizing the minimal MATH1009-distance from the unit vector MATH1010 to the subspace MATH1011; namely, if MATH1012, then we require that MATH1013 is orthogonal to all MATH1014, for MATH1015.
- `s522` 记号引入（❌）
  > Let us introduce some notation.
- `s584` 记号引入（❌）
  > Let us prove this Lemma, that was used in the proof of Theorem REF247.
- `s599` 记号引入（✅）
  > Let MATH1215 denote the Identity (infinite) matrix and let us denote MATH1216, where MATH1217 and MATH1218

**带上的目标**：

- unit `lm:corr-decay`（）✅
  - `s536` For every MATH1073, there exists MATH1074 such that the following holds.
  - `s537` For each MATH1075 there exists MATH1076 such that for any MATH1077 there is MATH1078 such that for each MATH1079 MATH1080 where MATH1081.
  - `s538` Moreover, for MATH1082 we have MATH1083, for some MATH1084 and MATH1085.

---

<a id="91"></a>
### 91. 1901.04848 · `prop: fake or non-walls` · assertion · 已标

**位置**：Flopping walls　**节路径**：[33]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s1430` |  | Now we prove the converse to Proposition REF518, namely that if MATH3848 does not fall into any of the above mentioned cases, then MATH3849 is not a genuine wall. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1431` | premise (前提) | ✅ | Assume that MATH3850 is primitive and that MATH3851 induces neither a divisorial contraction nor a MATH3852-fibration. |
| `s1432` | premise (前提) | ✅ | Assume further that we are not in REF519 of Proposition REF520. |
| `s1433` | conclusion (结论) | ✅ | Then MATH3853 is either a fake wall, or not a wall at all. |

**带上的目标**：

- unit `prop:flops`（）✅
  - `s1372` Assume that MATH3693 is primitive and that MATH3694 induces neither a divisorial contraction nor a MATH3695-fibration.
  - `s1373` If either
  - `s1381` then MATH3712 induces a small contraction on MATH3713.

---

<a id="92"></a>
### 92. 1506.07375 · `corr:preliminary-hurewicz` · assertion · 已标

**位置**：The Case of Motivic Homotopy Theory:
 The Motivic Hurewicz Theorem　**节路径**：[5]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之后第 1 句 | `s263` |  | Here REF145 denotes the homotopy object in REF146, and similarly for REF147. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s261` | premise (前提) | ✅ | Let REF142. |
| `s262` | conclusion (结论) | ✅ | Then REF143 and REF144. |

**上下文**：

- `s224` 记号引入（✅）
  > Let MATH280 be the category of smooth schemes over the perfect field MATH281 and MATH282 the category whose objects are the smooth schemes and whose morphisms are the finite correspondences.
- `s225` 记号引入（✅）
  > We write MATH283 (respectively MATH284) for the categories of Nisnevich sheaves.
- `s226` 记号引入（❌）
  > Write MATH285 and MATH286 for the functors sending an object to the sheaf it represents.
- `s231` 记号引入（✅）
  > Write MATH296 for the category of pointed sheaves.
- `s235` 记号引入（✅）
  > We denote by MATH303 the category of REF116 -spectra in MATH304 and by MATH305 the category of MATH306-spectra in MATH307.
- `s241` 记号引入（✅）
  > The homotopy category of MATH308 (in this model structure) is denoted REF119 and is called the motivic stable homotopy category.

---

<a id="93"></a>
### 93. 2409.01182 · `lemmaH1` · assertion · 已标

**位置**：Modification of the hairpin and linearization　**节路径**：[14]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s675` |  | We use the same sign conventions and orientations described in Section REF537. |
| 之前第 4 句 | `s676` |  | Then the curvature of the boundary of MATH1496 is given by MATH1497. |
| 之前第 3 句 | `s677` |  | For the unperturbed case we have a result without assuming even symmetry in MATH1498 of MATH1499, MATH1500, but instead assuming MATH1501, where MATH1502 is arclength. |
| 之前第 2 句 | `s678` |  | We note that the integrals in REF538 are well defined if MATH1503, MATH1504, by the decay of MATH1505 from Lemma REF539. |
| 之前第 1 句 | `s679` |  | We also remark that if MATH1506 and MATH1507 are even with respect to MATH1508, then REF540 holds. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s680` | premise (前提) | ✅ | Let MATH1509 and MATH1510 satisfy MATH1511, MATH1512, and assume that REF541 holds. |
| `s681` | conclusion (结论) | ✅ | Then there is a function MATH1513 with MATH1514 solving REF542, which defines a linear operator of MATH1515, MATH1516 and such that MATH1517. |

**上下文**：

- `s654` 记号引入（✅）
  > Let MATH1428 be fixed.
- `s657` 记号引入（✅）
  > Let us recall that part of the boundary of MATH1434 was defined as a graph MATH1435, where MATH1436, (see REF530), where MATH1437 and MATH1438 is defined in REF531.
- `s658` 记号引入（✅）
  > We define MATH1439.

**带上的目标**：

- formula `orthog`（MATH1501）✅
  - `s677` For the unperturbed case we have a result without assuming even symmetry in MATH1498 of MATH1499, MATH1500, but instead assuming MATH1501, where MATH1502 is arclength.
- formula `pHairpin3`（MATH1484）✅
  - `s672` A first step is to analyze the problem in the unperturbed hairpin MATH1483: MATH1484, where MATH1485 is the curvature of MATH1486.

---

<a id="94"></a>
### 94. 2008.02221 · `pre.t2` · assertion · 已标

**位置**：Preliminaries　**节路径**：[2]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s155` |  | Theorem REF72 was used to establish the next fact. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s156` | premise (前提) | ✅ | (REF73) Let MATH532 and MATH533 be smooth algebraic varieties and MATH534 be a normal algebraic variety. |
| `s157` | premise (前提) | ✅ | Let MATH535 and MATH536 be dominant morphisms such that MATH537 is smooth for MATH538. |
| `s158` | premise (前提) | ✅ | Suppose that MATH539 is a non-empty open smooth subset of MATH540 so that for MATH541 the morphism MATH542 is smooth. |
| `s159` | premise (前提) | ✅ | Let MATH543 be an algebraically generated subgroup of the group MATH544 of automorphisms of MATH545 over MATH546 such that MATH547 acts 2-transitively on each fiber of MATH548 and let MATH549 be a locally closed reduced subvariety in MATH550. |
| `s160` | premise (前提) | ✅ | (i) Let MATH551 and MATH552 where MATH553. |
| `s161` | conclusion (结论) | ✅ | Then there exists an algebraic MATH554-family MATH555 of automorphisms of MATH556 such that for a general element MATH557 one can find a constructible subset MATH558 of MATH559 of dimension MATH560 for which MATH561 and MATH562 are disjoint and the restriction MATH563 of MATH564 is injective. |
| `s162` | continuation (接续) | ✅ | In particular, if MATH565 and MATH566 is the closure of MATH567 in MATH568, then for a general element MATH569 the map MATH570 is a bijection, while in the case of a pure-dimensional MATH571 and MATH572 the morphism MATH573 is birational. |
| `s163` | premise (前提) | ✅ | (ii) Suppose that MATH574 is MATH575-flexible where MATH576 is generated by a saturated set MATH577 and MATH578. |
| `s164` | premise (前提) | ✅ | Let MATH579 and MATH580. |
| `s165` | conclusion (结论) | ✅ | Then the algebraic family MATH581 from (i) can be chosen so that for a general element MATH582 the morphism MATH583 is bijective and it induces an injective map of the tangent bundle of MATH584 into the tangent bundle of MATH585. |

**上下文**：

- `s1` 记号引入（❌）
  > Let MATH1 be a flexible variety and MATH2 be an isomorphism of closed one-dimensional subschemes of MATH3.

---

<a id="95"></a>
### 95. 2012.12019 · `t2.3` · assertion · 已标

**位置**：Asymptotic expansion of Bergman kernel > Asymptotics of the scaled operators　**节路径**：[6, 8]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s227` |  | Let MATH679 be the smooth positive function defined by the equation MATH680, with MATH681. |
| 之前第 4 句 | `s228` |  | For MATH682, MATH683 and MATH684, set MATH685. |
| 之前第 3 句 | `s229` | 是 | Let MATH686 be an orthonormal basis of MATH687. |
| 之前第 2 句 | `s230` |  | Then MATH688, form an orthonormal basis of MATH689. |
| 之前第 1 句 | `s231` |  | Set MATH690. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s232` | conclusion (结论) | ✅ | The following holds as MATH691: MATH692. |

**上下文**：

- `s229` 记号引入（✅）
  > Let MATH686 be an orthonormal basis of MATH687.

---

<a id="96"></a>
### 96. 1904.09434 · `prop:29xp,1` · assertion · 已标

**位置**：Metric estimates > Estimates based on the conformal measure.　**节路径**：[20, 25]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s337` |  | Consequences for first entry maps. |
| 之前第 4 句 | `s338` |  | We will now use these results to obtain an estimate for the domains of first entry maps. |
| 之前第 3 句 | `s339` |  | Recall how, by Proposition REF140, on every component of its domain the map MATH756 has a univalent extension onto MATH757. |
| 之前第 2 句 | `s340` |  | By composing that with the first entry map into MATH758, one get a univalent extension onto MATH759 with a further continuation onto MATH760. |
| 之前第 1 句 | `s341` |  | Recall that MATH761 is used to denote MATH762-dimensional Lebesgue measure of sets in MATH763. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s342` | premise (前提) | ✅ | Suppose that MATH764 is a component of the domain of the first entry map MATH765 into MATH766 such that MATH767 from MATH768 continues univalently to map onto MATH769. |
| `s343` | premise (前提) | ✅ | Let MATH770 by the intersection of MATH771 with the domain of MATH772. |
| `s344` | conclusion (结论) | ✅ | Then for every MATH773, MATH774. |

**上下文**：

- `s309` 记号引入（❌）
  > Let MATH696 denote the conformal measure on MATH697.

---

<a id="97"></a>
### 97. 2306.04007 · `prop:ha` · assertion · 已标

**位置**：The random K_4 -free graph H_q^* > Pseudorandomness in H_q^*　**节路径**：[6, 7]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s170` |  | Using the approach in this paper, we can show MATH377 which is effective for MATH378, and is in this sense best possible, since MATH379 has independent sets of size MATH380. |
| 之前第 4 句 | `s171` |  | The separation of small from medium cliques is key in eliminating the logarithmic factor in Conlon's bound, and this solves a question raised in the concluding remarks of Conlon REF108. |
| 之前第 3 句 | `s172` |  | For MATH381, the approach in this paper may be used to give a similar lower bound on MATH382. |
| 之前第 2 句 | `s173` |  | However, for our purposes, it is more convenient to use in MATH383 a lower bound of the form MATH384 in order to prove Theorem REF109. |
| 之前第 1 句 | `s174` |  | The main result of this section, which essentially says that sets of large quadratic size in MATH385 induce many edges with high probability, is proved using the Hoeffding-Azuma Inequality REF110, which may be stated in the following form: |
| 之后第 1 句 | `s177` |  | If MATH393 for all MATH394, then the martingale as in Proposition REF111 is called MATH395-Lipschitz. |
| 之后第 2 句 | `s178` |  | For a set MATH396, it is convenient to define the random variable MATH397. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s175` | premise (前提) | ✅ | (Hoeffding-Azuma Inequality) Let MATH386 and MATH387 be reals, and MATH388 be a martingale with MATH389 and MATH390 for all MATH391. |
| `s176` | conclusion (结论) | ✅ | Then MATH392. |

**上下文**：

- `s156` 记号引入（❌）
  > Let MATH339 be the random graph consisting of the union over all maximal cliques MATH340 in MATH341 of the complete bipartite subgraph with parts MATH342 and MATH343.
- `s167` 记号引入（❌）
  > Let MATH369 be defined by taking random complete bipartite graphs in these cliques of order MATH370.

---

<a id="98"></a>
### 98. 2108.12785 · `baco5` · assertion · 已标

**位置**：The category \mathscr{BC} > Categorification of height　**节路径**：[17, 31]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s417` |  | If MATH1216 is a BC, set MATH1217 |
| 之前第 4 句 | `s418` |  | This is a MATH1218-module; hence MATH1219 is a functor from the category MATH1220 to the category of vector spaces over MATH1221. |
| 之前第 3 句 | `s419` |  | Thanks to the arguments in the proof of Corollary REF147, we also have MATH1222 |
| 之前第 2 句 | `s420` |  | We recall (see REF148) that we also have MATH1223. |
| 之前第 1 句 | `s421` |  | This is a MATH1224-module as well. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s422` | conclusion (结论) | ✅ | (i) If MATH1225 is of curvature MATH1226, then MATH1227. |
| `s423` | conclusion (结论) | ✅ | (ii) If MATH1228 is an exact sequence of BC's of curvature MATH1229, the sequence MATH1230 is exact. |

---

<a id="99"></a>
### 99. 2107.09942 · `lemma:caminsBranca1c` · assertion · 已标

**位置**：Analytic continuation of the separatrix > Singularities closest to the real axis > Paths first crossing the real axis at [0,1]　**节路径**：[15, 18, 21]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s476` | conclusion (结论) | ✅ | The singularities MATH907 given by paths MATH908 both crossing MATH909 and MATH910 are not visible. |

**上下文**：

- `s258` 记号引入（✅）
  > Let us recall that MATH421 is a solution of the Hamiltonian system MATH422 in REF147 and it is found at the energy level MATH423.
- `s372` 记号引入（❌）
  > Let us introduce some tools and considerations to simplify the analysis of the integrals in REF216.

---

<a id="100"></a>
### 100. 1905.12404 · `lemma:recoverDx` · assertion · 已标

**位置**：Isomorphisms between moduli spaces of parabolic vector bundles　**节路径**：[7]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1104` | conclusion (结论) | ✅ | The map MATH2944 commutes with MATH2945. |

**上下文**：

- `s1046` 记号引入（✅）
  > Let MATH2788 be an isomorphism between the moduli space of parabolic vector bundles of rank MATH2789, determinant MATH2790 and weight system MATH2791 over MATH2792 and the moduli space of parabolic vector bundles of rank MATH2793, determinant MATH2794 and weight system MATH2795 over MATH2796.
- `s1077` 记号引入（✅）
  > Let MATH2876 For each MATH2877, let MATH2878 be closure of the subset of singular curves which are singular over the point MATH2879.

---

<a id="101"></a>
### 101. 1901.04848 · `Thm:application1` · assertion · 已标

**位置**：Introduction > Summary of Results and Techniques　**节路径**：[1, 2]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s48` |  | One of the most powerful uses of a result like REF26 appears in the next three results. |
| 之前第 4 句 | `s49` |  | They all follow a similar pattern. |
| 之前第 3 句 | `s50` |  | To study a given moduli space MATH112, we apply a Fourier-Mukai transform MATH113 inducing an isomorphism MATH114, where MATH115 has a more familiar form, say that of a well-understand type of coherent sheaf. |
| 之前第 2 句 | `s51` |  | Using REF27, we know that there is a birational map MATH116, where MATH117 is now in the so-called Gieseker chamber so that MATH118 is simply the moduli space of stable sheaves of Mukai vector MATH119 and determinant MATH120. |
| 之前第 1 句 | `s52` |  | An argument exactly along these lines gives the next two results: |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s53` | premise (前提) | ✅ | Let MATH121 be a primitive Mukai vector such that MATH122 is odd. |
| `s54` | conclusion (结论) | ✅ | Then for a general MATH123, there is an (anti-)autoequivalence MATH124 of MATH125 which induces an isomorphism MATH126 where MATH127 and MATH128 are dense open subsets. |
| `s55` | continuation (接续) | ✅ | In particular, MATH129 is birationally equivalent to MATH130, MATH131, MATH132 and MATH133 for MATH134. |
| `s56` | continuation (接续) | ✅ | Moreover, if MATH135, then the complements of MATH136 have codimension at least two. |

**上下文**：

- `s25` 记号引入（❌）
  > Let us turn now to stating our main results and the main tool we use to prove them.
- `s43` 记号引入（❌）
  > Let MATH92 be a smooth projective variety, and suppose we are given a stability condition MATH93 on a wall MATH94 for MATH95 and a sequence of Mukai vectors (or Chern characters) MATH96 of descending slope with respect to a nearby generic stability condition MATH97.

---

<a id="102"></a>
### 102. 1905.12404 · `lemma:preserveR1` · assertion · 已标

**位置**：Isomorphisms between moduli spaces of parabolic vector bundles　**节路径**：[7]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s1117` |  | Then, in particular, their intersection is preserved by MATH2976. |
| 之前第 4 句 | `s1118` | 是 | Let MATH2977 be the subset of spectral curves which are singular over each MATH2978. |
| 之前第 3 句 | `s1119` |  | The only way this can happen is if the spectral curve is non-reduced, so MATH2979 is precisely the set of non-reduced spectral curves. |
| 之前第 2 句 | `s1120` |  | Clearly, it decomposes in irreducible components depending on the degree of the non-reduced factor. |
| 之前第 1 句 | `s1121` |  | MATH2980 where MATH2981 for MATH2982 and, if MATH2983 is even, MATH2984 with MATH2985. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1122` | premise (前提) | ✅ | Suppose that MATH2986 and let MATH2987 be a map such that MATH2988. |
| `s1123` | conclusion (结论) | ✅ | Then it preserves MATH2989. |

**上下文**：

- `s1046` 记号引入（❌）
  > Let MATH2788 be an isomorphism between the moduli space of parabolic vector bundles of rank MATH2789, determinant MATH2790 and weight system MATH2791 over MATH2792 and the moduli space of parabolic vector bundles of rank MATH2793, determinant MATH2794 and weight system MATH2795 over MATH2796.
- `s1077` 记号引入（✅）
  > Let MATH2876 For each MATH2877, let MATH2878 be closure of the subset of singular curves which are singular over the point MATH2879.
- `s1118` 记号引入（✅）
  > Let MATH2977 be the subset of spectral curves which are singular over each MATH2978.

---

<a id="103"></a>
### 103. 1808.01468 · `lem:io-kap` · assertion · 已标

**位置**：Main result. > Semi-infinite Lakshmibai-Seshadri paths.　**节路径**：[9, 10]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s312` |  | If MATH1083 and MATH1084 satisfy MATH1085, that is, if MATH1086, then we define MATH1087 by the following recursive formula: MATH1088; we call MATH1089 the final direction of MATH1090 with respect to MATH1091. |
| 之前第 2 句 | `s313` |  | Similarly, if MATH1092 and MATH1093 satisfy MATH1094, that is, if MATH1095, then we define MATH1096 by the following recursive formula (from MATH1097 to MATH1098): MATH1099; we call MATH1100 the initial direction of MATH1101 with respect to MATH1102. |
| 之前第 1 句 | `s314` |  | The next lemma follows from Lemma REF162 and Corollary REF163. |
| 之后第 1 句 | `s318` |  | We take an arbitrary MATH1110. |
| 之后第 2 句 | `s319` |  | Let MATH1111 denote the (level-zero) extremal weight module of extremal weight MATH1112 over MATH1113, which is defined to be the integrable MATH1114-module generated by a single element MATH1115 with the defining relation that "MATH1116 is an extremal weight vector of weight MATH1117". |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s315` | premise (前提) | ✅ | Let MATH1103. |

**条目**（并回本命题）：

- `lem:io-kap/item2` ✅
  - `s316` 1. If MATH1104, then MATH1105, and MATH1106.
- `lem:io-kap/item3` ✅
  - `s317` 2. If MATH1107, then MATH1108, and MATH1109.

**上下文**：

- `s285` 记号引入（✅）
  > Let MATH985 be of the form REF153.
- `s286` 记号引入（❌）
  > Define MATH986 to be the piecewise-linear, continuous map whose "direction vector" on the interval MATH987 is MATH988 for each MATH989, that is, MATH990; we know from REF154 that MATH991 is an (ordinary) LS path of shape MATH992, introduced in REF155.
- `s290` 记号引入（✅）
  > We define MATH1000 as follows.
- `s293` 记号引入（❌）
  > Let MATH1008 be such that MATH1009 and MATH1010.
- `s299` 记号引入（❌）
  > Let MATH1027 be such that MATH1028 and MATH1029.
- `s305` 记号引入（❌）
  > We denote by MATH1056 the connected component of MATH1057 containing MATH1058; for the description of the connected components of MATH1059, see §REF157 below.

---

<a id="104"></a>
### 104. 1707.02643 · `P:2` · assertion · 已标

**位置**：Detailed Overview of the Proof Strategy in the General Case > Overview of the proof of Theorem thm:Junta-approx-theorem　**节路径**：[30, 31]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 4 句 | `s721` |  | Thus, in order to accomplish Step 2, it is sufficient to show that: |
| 之前第 1 句 | `s724` |  | Thus, in order to accomplish Step 3, it is sufficient to show that: |
| 之后第 1 句 | `s726` |  | Propositions REF254 and REF255 may be of independent interest. |
| 之后第 2 句 | `s727` |  | The proof of their formal versions (namely, Propositions REF256 and REF257, respectively) span Section REF258. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s725` | conclusion (结论) | ✅ | Any MATH1521 MATH1522-uncapturable families MATH1523 cross contain a copy of any MATH1524-expanded hypergraph. |

**上下文**：

- `s699` 记号引入（✅）
  > Fix MATH1453, and let MATH1454 denote a fixed MATH1455-expanded hypergraph of size MATH1456.

---

<a id="105"></a>
### 105. 2203.13885 · `quotientcriterion` · assertion · 已标

**位置**：Generation > Reduction step　**节路径**：[19, 20]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s363` | 是 | As shorthand, we say that a (not necessarily fully faithful) functor MATH590 between categories generates under colimits if the essential image of MATH591 generates MATH592 under colimits. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s364` | premise (前提) | ✅ | Let MATH593 and MATH594 be two categories and let MATH595 be a functor between them. |
| `s365` | conclusion (结论) | ✅ | Then MATH596 generates under colimits if and only if the quotient category, i.e., the colimit of the pushout diagram MATH597 is trivial. |

**上下文**：

- `s363` 记号引入（✅）
  > As shorthand, we say that a (not necessarily fully faithful) functor MATH590 between categories generates under colimits if the essential image of MATH591 generates MATH592 under colimits.

**约定**：

- `s24` 作用域 [] ✅
  > Throughout this paper, we fix a field MATH16 of characteristic MATH17.

---

<a id="106"></a>
### 106. 2005.02821 · `weight_comp` · assertion · 已标

**位置**：{The spectrum of Beurling-Fourier algebra and complexification} > Point-spectrum Correspondence　**节路径**：[6, 7]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s367` |  | Next, we prove a 'partial converse' of Theorem REF104, which shows that every element in MATH1071 can be seen as coming from a weight inverse. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s368` | conclusion (结论) | ✅ | If MATH1072 then there exists a weight inverse MATH1073 and MATH1074 such that MATH1075. |

**上下文**：

- `s265` 记号引入（❌）
  > Let MATH839 be a character of MATH840.
- `s278` 约定（✅）
  > Throughout the rest of this section, we use MATH871 for MATH872 and write MATH873 to denote the normal functional on MATH874 given by MATH875, MATH876.

**约定**：

- `s278` 作用域 [6, 7] ✅
  > Throughout the rest of this section, we use MATH871 for MATH872 and write MATH873 to denote the normal functional on MATH874 given by MATH875, MATH876.

---

<a id="107"></a>
### 107. 1702.02560 · `thm1` · assertion · 已标

**位置**：Complete intersections of residual characteristic not 2　**节路径**：[2]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s32` |  | By REF11 we have MATH95. |
| 之前第 4 句 | `s33` | 是 | Let MATH96 denote the length of an MATH97-module and write MATH98 for the Euler characteristic map: MATH99. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s37` | premise (前提) | ✅ | Let MATH108 be a local ring of dimension MATH109 such that MATH110 is invertible in MATH111. |
| `s38` | conclusion (结论) | ✅ | If MATH112 is a quasi-Roberts ring, then for any non-zero MATH113-module MATH114 of finite length and finite projective dimension, we have MATH115. |
| `s39` | continuation (接续) | ✅ | Moreover, if MATH116 then MATH117 for some regular sequence of elements MATH118. |

**上下文**：

- `s29` 记号引入（✅）
  > Let MATH81 be the MATH82 Adams operation, as defined by Gillet-Soulé REF10.
- `s33` 记号引入（✅）
  > Let MATH96 denote the length of an MATH97-module and write MATH98 for the Euler characteristic map: MATH99.

---

<a id="108"></a>
### 108. 2004.00523 · `theorem#74` · assertion · 已标

**位置**：The Gross-Siebert program > Toric degenerations > The fan construction　**节路径**：[8, 10, 11]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s208` |  | Given such an open gluing data for MATH488, one can associate a closed gluing data MATH489 for the fan picture of MATH490 (see REF77). |
| 之前第 4 句 | `s209` |  | There is then an obstruction map MATH491 such that when MATH492, a projective scheme MATH493 can be constructed. |
| 之前第 3 句 | `s210` | 是 | Throughout this paper, we assume that all closed gluing data are induced by open gluing data for the fan picture. |
| 之前第 2 句 | `s211` |  | We also assume that MATH494 and MATH495. |
| 之前第 1 句 | `s212` |  | One of the main result in REF78 is the following |
| 之后第 2 句 | `s216` |  | As aforementioned, the reconstruction problem in mirror symmetry is to construct a polarized toric degeneration MATH505 whose central fiber is given by MATH506 for some open gluing data MATH507 over MATH508. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s213` | premise (前提) | ✅ | Suppose MATH496 is positive and simple and MATH497 satisfies the (LC) condition in REF79. |
| `s214` | conclusion (结论) | ✅ | Then there exists a log structure on MATH498 and a morphism MATH499 which is log smooth away from a subset MATH500 of codimension 2. |

**上下文**：

- `s192` 记号引入（✅）
  > Let MATH449 be the toric variety associated to MATH450.
- `s205` 记号引入（✅）
  > We define MATH486.
- `s210` 约定（✅）
  > Throughout this paper, we assume that all closed gluing data are induced by open gluing data for the fan picture.

**约定**：

- `s210` 作用域 [] ✅
  > Throughout this paper, we assume that all closed gluing data are induced by open gluing data for the fan picture.

---

<a id="109"></a>
### 109. 1803.02716 · `theo:curvature.estimate` · assertion · 已标

**位置**：Stable phase transitions ( n=3 ) > Curvature estimates　**节路径**：[15, 17]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s408` |  | In fact, Proposition REF333 and REF334-REF335 establish the following: |
| 之前第 3 句 | `s410` |  | This estimate is key for our geometric applications, since it says that the mean curvature of the zero sets MATH715 dominates the effect of interactions between the sheets. |
| 之前第 2 句 | `s411` |  | This will allow us to treat the sheets (essentially) like disjoint minimal surfaces. |
| 之前第 1 句 | `s412` |  | In what follows, we let MATH716 be a smooth MATH717-ball equipped with a Riemannian metric MATH718 so that MATH719 is a geodesic MATH720-ball centered at MATH721 (with respect to MATH722). |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s413` | premise (前提) | ✅ | Suppose MATH723 and MATH724 on MATH725. |
| `s414` | conclusion (结论) | ✅ | If MATH726, MATH727 is a stable critical point of MATH728, and MATH729, then MATH730, where MATH731, MATH732. |

---

<a id="110"></a>
### 110. 2006.04872 · `observation#250` · assertion · 已标

**位置**：Further properties of the identities > Counting problems　**节路径**：[25, 26]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s629` |  | For McShane type identities, there is asymptotic growth, which follows essentially from the work of Mirzakhani on the growth of simple closed geodesics REF81 (see REF82 for a general reference on counting mapping class group orbits of curves). |
| 之前第 4 句 | `s630` |  | Of course, one has to be careful as how one is measuring the length of an element of the index set: if the index set is a collection of orthogeodesics between boundary curves, then the length of the orthogeodesic is a natural measure. |
| 之前第 3 句 | `s631` |  | If the index set is an embedded or immersed pair of pants, the total length of boundary curves would be a natural choice. |
| 之前第 2 句 | `s632` |  | In any event, we don't aim to prove precise asymptotic formulas for our identities, but simply state the problem and make some immediate observations. |
| 之前第 1 句 | `s633` |  | For exact formulas, growth will invariably be dependent on the grading. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s634` | conclusion (结论) | ✅ | For fixed MATH1144, MATH1145 and any admissible metric MATH1146 and the growth of the number of elements in the index set is roughly quadratic if the surface MATH1147 is Euclidean, and roughly exponential when MATH1148 is hyperbolic. |

---

<a id="111"></a>
### 111. 2401.04000 · `cor:compare` · assertion · 已标

**位置**：Main results　**节路径**：[5]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s86` |  | In particular, for any Borel subset MATH158, we have MATH159, where MATH160. |
| 之前第 1 句 | `s90` |  | Although the error term here depends on the Borel set, the estimate can be made uniform over all such sets, provided that MATH172 is small, i.e., there are not too many intervals. |
| 之后第 1 句 | `s95` |  | As mentioned after Proposition REF28, the correlation between primes in two disjoint short intervals is asymptotically inversely proportional to their separation, and is negative. |
| 之后第 2 句 | `s96` |  | Therefore, informally speaking, the weighted prime counts in multiple short intervals resemble jointly normal point charges. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s91` | premise (前提) | ✅ | Assume RH and LI. |
| `s92` | premise (前提) | ✅ | Given a sufficiently small MATH173 and an integer MATH174, let MATH175 and MATH176 be a Borel subset. |
| `s93` | conclusion (结论) | ✅ | Then MATH177. |
| `s94` | continuation (接续) | ✅ | In particular, the total variation distance satisfies MATH178, where MATH179 is an MATH180-dimensional Gaussian random variable with mean MATH181 and covariance matrix MATH182. |

---

<a id="112"></a>
### 112. 2404.14628 · `lem:SmallPrime` · assertion · 已标

**位置**：Proof of Proposition prop:SmallPrimes　**节路径**：[15]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s564` |  | In this section we prove Proposition REF266. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s565` | premise (前提) | ✅ | Consider a GCD graph MATH1132 with edge density MATH1133, and let MATH1134 be a prime. |
| `s566` | leadin (引导) | ✅ | Then one of the following holds: |

**条目**（并回本命题）：

- `lem:SmallPrime/item2` ✅
  - `s567` (a) There is a GCD subgraph MATH1135 of MATH1136 with multiplicative data MATH1137 and edge density MATH1138 such that MATH1139.
- `lem:SmallPrime/item3` ✅
  - `s568` (b) There is some MATH1140 such that MATH1141.

---

<a id="113"></a>
### 113. 2402.19174 · `theorem#144` · assertion · 已标

**位置**：The k=4 case and further considerations > Above the diagonal　**节路径**：[15, 17]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s587` |  | The Stabilization Theorem addresses what happens at or below the MATH1491 diagonal. |
| 之前第 1 句 | `s588` |  | We conclude this section with an observation on what happens above the diagonal and a conjectural converse, which generalizes Conjecture 4.2 of REF201. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s589` | conclusion (结论) | ✅ | For all MATH1492, if MATH1493 has an irreducible with exactly MATH1494 columns then MATH1495. |

**约定**：

- `s16` 作用域 [] ✅
  > Throughout this paper, all vector spaces are taken over a field of characteristic MATH17, say MATH18.

---

<a id="114"></a>
### 114. 1706.03645 · `prop:infty_injective_obj` · assertion · 已标

**位置**：The category \operatorname{Rep}(S_{\infty}) > The category \operatorname{Rep}(S_{\infty})　**节路径**：[13, 16]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s197` | 是 | We denote its simple objects again by MATH460 and the injective hulls by MATH461. |
| 之前第 4 句 | `s198` |  | Note that they are not equivalent as tensor categories with their obvious tensor product as discussed in REF62. |
| 之前第 3 句 | `s199` |  | However both tensor products are exact. |
| 之前第 2 句 | `s200` |  | For MATH462 this can be proven as for MATH463 in REF63. |
| 之前第 1 句 | `s201` |  | We will also use the following facts (see REF64 REF65) which follow from the identification with MATH464. |
| 之后第 1 句 | `s211` |  | The category MATH480 is "generated" by the permutation representation MATH481 in the following sense: the category MATH482 has enough injective objects, and the injective objects are precisely the direct summands of finite direct sums of MATH483 for different MATH484. |
| 之后第 2 句 | `s212` |  | Let us say a few words about morphisms between tensor powers of MATH485. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s202` | leadin (引导) | ✅ | The indecomposable injective objects MATH465 in the category MATH466 satisfy: |
| `s203` | conclusion (结论) | ✅ | The object MATH467 has finite length, and its simple constituents are those MATH468 such that MATH469 REF66. |
| `s204` | conclusion (结论) | ✅ | Given partitions MATH470, we have REF67 MATH471. |
| `s205` | premise (前提) | ✅ | Let MATH472 be a partition. |
| `s206` | premise (前提) | ✅ | Define MATH473. |
| `s207` | conclusion (结论) | ✅ | There are morphisms MATH474 so that MATH475 is an injective resolution. |
| `s208` | continuation (接续) | ✅ | In particular, the injective dimension of MATH476 is MATH477. |
| `s209` | reference (引用句) | ✅ | REF68 |
| `s210` | conclusion (结论) | ✅ | MATH478 appears as a summand of MATH479, |

**上下文**：

- `s192` 记号引入（✅）
  > Let MATH450 and denote by MATH451 the group of permutations of MATH452 which fix all but finitely many elements.
- `s195` 记号引入（✅）
  > We denote by MATH457 the abelian category of algebraic representations.
- `s197` 记号引入（✅）
  > We denote its simple objects again by MATH460 and the injective hulls by MATH461.

---

<a id="115"></a>
### 115. 1805.08538 · `locmodelprop` · assertion · 已标

**位置**：Generalisations of localisation and henselisation > E -localisation　**节路径**：[10, 11]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 4 句 | `s234` |  | The following is the technical key to all of our constructions which follow. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s238` | conclusion (结论) | ✅ | There is a cofibrantly generated model structure (which we call the MATH672-model structure) on the category of those non-negatively graded MATH673-DGAs MATH674 with MATH675, in which weak equivalence are quasi-isomorphisms and fibrations are surjective in strictly positive chain degrees. |
| `s239` | continuation (接续) | ✅ | The inclusion functor to all non-negatively graded MATH676-DGAs is then a right Quillen equivalence. |
| `s240` | continuation (接续) | ✅ | Every transfinite composition of MATH677-morphisms is a cofibration in this model structure, and in particular any MATH678-algebra MATH679 equipped with an MATH680-morphism MATH681 is cofibrant. |

---

<a id="116"></a>
### 116. 1905.12404 · `prop:basicTransPresentation` · assertion · 已标

**位置**：Basic transformations for quasi-parabolic vector bundles　**节路径**：[5]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s765` |  | Then, using the composition rules it is easy to check that the inverse of a basic transformation MATH1977 for MATH1978 is MATH1979 |
| 之前第 2 句 | `s766` |  | And the inverse for MATH1980 is MATH1981 |
| 之前第 1 句 | `s767` |  | With this presentation we can describe the abstract group structure of MATH1982. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s768` | conclusion (结论) | ✅ | The group of basic transformations is isomorphic to the following semidirect product MATH1983 where MATH1984 |

**上下文**：

- `s610` 记号引入（❌）
  > Let MATH1555 be a point.
- `s612` 记号引入（❌）
  > Let MATH1564 be a parabolic point.
- `s616` 记号引入（❌）
  > Let us restrict the short exact sequence REF90 to the point MATH1581.
- `s628` 记号引入（✅）
  > Let MATH1614 denote an effective divisor on MATH1615 supported on MATH1616.
- `s631` 记号引入（✅）
  > Let MATH1620 be a full flag parabolic vector bundle and let MATH1621 be a parabolic point.
- `s632` 记号引入（✅）
  > We define the Hecke transformation of MATH1622 at MATH1623 to be the parabolic vector bundle MATH1624 obtained by taking the Hecke transformation of MATH1625 with respect to MATH1626 and "rotating" the parabolic structure at MATH1627 in the following way.
- `s686` 记号引入（❌）
  > Let us prove that if a parabolic vector bundle MATH1783 is MATH1784-stable, then its Hecke transformation MATH1785 is MATH1786-stable.
- `s688` 记号引入（❌）
  > Let MATH1787 be an effective divisor, and let MATH1788 be real numbers indexed by MATH1789 such that MATH1790
- `s689` 记号引入（❌）
  > Let MATH1791 be the parabolic line bundle obtained by giving MATH1792 the trivial filtration with weight MATH1793 at MATH1794.
- `s695` 记号引入（❌）
  > Let us prove that for each admissible choice of MATH1804, the right hand side is a stable parabolic vector bundle.
- `s708` 记号引入（❌）
  > Let us fix a system of weights MATH1834 for MATH1835.
- `s736` 记号引入（❌）
  > Let MATH1909 such that for every MATH1910 MATH1911.
- `s740` 记号引入（❌）
  > Let MATH1921 be the space of systems of weights over MATH1922, and let MATH1923.
- `s741` 记号引入（❌）
  > Let us define an equivalence relation MATH1924 on MATH1925 as follows.
- `s743` 记号引入（❌）
  > Define MATH1931 as the quotient MATH1932.
- `s745` 记号引入（❌）
  > Let MATH1934 such that MATH1935.

---

<a id="117"></a>
### 117. 1707.02643 · `definition#201` · definition · 已标

**位置**：Families that are cross free of a matching > Proof overview　**节路径**：[21, 22]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s501` |  | The main step of the proof is the first one. |
| 之前第 2 句 | `s502` |  | The basic idea here is to decompose our family MATH1045 into parts that are `easier to understand'. |
| 之前第 1 句 | `s503` |  | For this, we use the notion of capturability, introduced by Dinur and Friedgut REF197. |
| 之后第 1 句 | `s507` |  | Note that an MATH1054-uncapturable family is MATH1055-uncapturable for any MATH1056, and that for any MATH1057, if MATH1058 is MATH1059-uncapturable, then MATH1060 is MATH1061-uncapturable. |
| 之后第 2 句 | `s508` |  | The proof of Step 1 consists of two parts. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s504` | premise (前提) | ✅ | Let MATH1046 be an integer, and let MATH1047. |
| `s505` | definition (定义) | ✅ | A family MATH1048 is said to be MATH1049-capturable, if there exists a set MATH1050 of size at most MATH1051, such that MATH1052. |
| `s506` | definition (定义) | ✅ | Otherwise, it is said to be MATH1053-uncapturable. |

---

<a id="118"></a>
### 118. 1709.09637 · `definition#34` · definition · 已标

**位置**：Overview > New results II: counting number fields　**节路径**：[1, 6]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s89` |  | In general, our approach can be seen as a new strategy that vastly generalizes the applicability of the result of Kowalski and Michel to families of automorphic MATH242-functions corresponding not just to cuspidal automorphic representations but also to isobaric automorphic representations. |
| 之前第 4 句 | `s90` |  | We expect this new method will be relevant to other problems of interest. |
| 之前第 3 句 | `s91` |  | Our new effective Chebotarev theorem for families of fields relies on quantitative counts for number fields in two ways. |
| 之前第 2 句 | `s92` |  | First, we must bound from above the number of fields in the family that have a fixed discriminant; second we must bound from below the number of fields in the family with bounded discriminant. |
| 之前第 1 句 | `s93` |  | In general, such questions lie in the arena of Malle's conjecture REF50 and the Malle-Bhargava principle REF51, and many questions remain open. |
| 之后第 1 句 | `s95` |  | Each of our main results takes the form of an effective Chebotarev density theorem that holds for each field within a family of fields, except for fields belonging to a possible subfamily of density zero. |
| 之后第 2 句 | `s96` |  | In all cases, proving an upper bound for MATH249 is a significant part of our new work; in many cases, proving a lower bound for MATH250 is also a significant part of our new work. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s94` | definition (定义) | ✅ | Within a certain family MATH243, we say a subset MATH244 has density zero if for some MATH245 and some MATH246, for all MATH247, MATH248. |

---

<a id="119"></a>
### 119. 2108.12785 · `definition#284` · definition · 已标

**位置**：Filtered (\varphi,N) -modules > Filtered (\varphi,N) -modules over C > Filtered (\varphi,N) -modules and vector bundles　**节路径**：[44, 51, 52]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s792` |  | A filtered MATH2651-module MATH2652 over MATH2653 is a pair MATH2654, where: |
| 之前第 2 句 | `s795` |  | To such an MATH2660 one can attach a vector bundle MATH2661 on MATH2662, characterized by MATH2663. |
| 之前第 1 句 | `s796` |  | We set MATH2664 |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s797` | definition (定义) | ✅ | MATH2665 is weakly admissible if MATH2666 is semistable, of slope MATH2667. |
| `s798` | definition (定义) | ✅ | It is acyclic if the slopes of MATH2668 are MATH2669. |

---

<a id="120"></a>
### 120. 1511.02418 · `definition#218` · definition · 已标

**位置**：The Newton stratification on the flag variety > The mixed characteristic affine Grassmannian　**节路径**：[6, 10]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s614` |  | Now, we fix a conjugacy class MATH1382 of cocharacters MATH1383, defined over MATH1384. |
| 之前第 4 句 | `s615` |  | In the following, we assume that MATH1385 is an MATH1386-algebra. |
| 之前第 3 句 | `s616` |  | Any choice of representative MATH1387 in this conjugacy class determines an ascending filtration MATH1388 on MATH1389, where MATH1390 is the direct sum of all subspaces where MATH1391 acts through weights MATH1392 REF15. |
| 之前第 2 句 | `s617` | 是 | Let MATH1393 be the rigid-analytic flag variety parametrizing all such filtrations. |
| 之前第 1 句 | `s618` |  | The choice of MATH1394 identifies MATH1395, where MATH1396 is the stabilizer of MATH1397. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s619` | definition (定义) | ✅ | Let MATH1398 be the subfunctor sending a perfectoid affinoid MATH1399-algebra MATH1400 to the set of those MATH1401-torsors over MATH1402 trivialized over MATH1403 whose relative position MATH1404 is given by MATH1405, for all MATH1406. |

**上下文**：

- `s449` 约定（✅）
  > Throughout this section, our notation will be purely local, so fix a prime MATH997 and a connected reductive group MATH998 over MATH999.
- `s601` 约定（✅）
  > Throughout this section, MATH1351 is a connected reductive group over MATH1352.
- `s603` 记号引入（✅）
  > Let MATH1353 a perfectoid affinoid algebra over MATH1354, in the sense of REF142 REF13.
- `s617` 记号引入（❌）
  > Let MATH1393 be the rigid-analytic flag variety parametrizing all such filtrations.

**约定**：

- `s449` 作用域 [6] ✅
  > Throughout this section, our notation will be purely local, so fix a prime MATH997 and a connected reductive group MATH998 over MATH999.
- `s601` 作用域 [6, 10] ✅
  > Throughout this section, MATH1351 is a connected reductive group over MATH1352.

---

<a id="121"></a>
### 121. 2009.03492 · `definition#148` · definition · 已标

**位置**：Rota-Baxter Lie algebroids and Rota-Baxter Lie groupoids > Rota-Baxter Lie groupoids and integration of Rota-Baxter Lie algebroids　**节路径**：[11, 14]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s410` |  | When MATH674 for MATH675, we call the Lie groupoid a transitive Lie groupoid. |
| 之前第 4 句 | `s411` |  | The Lie algebroid associated to a transitive Lie groupoid is a transitive Lie algebroid. |
| 之前第 3 句 | `s412` | 是 | Let MATH676 be a transitive Lie groupoid. |
| 之前第 2 句 | `s413` |  | Its isotropy group at MATH677 is defined to be MATH678. |
| 之前第 1 句 | `s414` | 是 | Denote by MATH679 the bundle of Lie groups over MATH680 whose fiber at MATH681 is the Lie group MATH682. |
| 之后第 1 句 | `s416` |  | The requirements MATH688 and MATH689 are to ensure that the multiplications appeared in the above formula are well defined. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s415` | definition (定义) | ✅ | A Rota-Baxter operator on a transitive Lie groupoid MATH683 is a map MATH684 covering the identity map on MATH685 with respect to the target map, that is, MATH686, satisfying MATH687. |

**上下文**：

- `s409` 记号引入（✅）
  > Denote by MATH672 for MATH673.
- `s412` 记号引入（✅）
  > Let MATH676 be a transitive Lie groupoid.
- `s414` 记号引入（✅）
  > Denote by MATH679 the bundle of Lie groups over MATH680 whose fiber at MATH681 is the Lie group MATH682.

---

<a id="122"></a>
### 122. 1511.02418 · `definition#419` · definition · 已标

**位置**：The geometry of Newton strata and Igusa varieties > A product formula　**节路径**：[12, 15]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s1313` |  | Now we go back to the study of Igusa varieties. |
| 之前第 1 句 | `s1314` | 是 | Let MATH3338 be the adic generic fiber of the formal scheme MATH3339. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1315` | definition (定义) | ✅ | Let MATH3340 be the functor on complete affinoid MATH3341-algebras sending MATH3342 to the set of triples MATH3343, where MATH3344 and MATH3345 is a morphism of MATH3346-modules such that |

**条目**（并回本命题）：

- `definition#419/item2` ✅
  - `s1316` 1. the pairing MATH3347 on MATH3348 matches the pairing on MATH3349 induced by the polarization and the fixed choice of MATH3350-power roots of unity, and
- `definition#419/item3` ✅
  - `s1317` 2. the induced maps MATH3351, on all geometric points MATH3352 of MATH3353 are isomorphisms.

**上下文**：

- `s1136` 记号引入（✅）
  > Let MATH2802 be a finite-dimensional simple MATH2803-algebra with center MATH2804, and let MATH2805 be a faithful finitely generated MATH2806-representation.
- `s1137` 记号引入（✅）
  > Let MATH2807 be a positive involution on MATH2808, and MATH2809.
- `s1139` 记号引入（✅）
  > Let MATH2816 be the algebraic group whose MATH2817-valued points are MATH2818.
- `s1148` 记号引入（✅）
  > Let MATH2843 be a compact open subgroup, and fix a place MATH2844 of MATH2845.
- `s1152` 记号引入（✅）
  > Let MATH2853 be the residue field of MATH2854.
- `s1159` 记号引入（✅）
  > Let MATH2873 be the integral data corresponding to the base extension of MATH2874 to MATH2875, and MATH2876.
- `s1185` 记号引入（✅）
  > Let MATH2949 be the MATH2950-divisible group of the universal abelian variety MATH2951 restricted to MATH2952.
- `s1233` 记号引入（✅）
  > Fix a lift MATH3093 of MATH3094 to MATH3095 as above.
- `s1234` 记号引入（❌）
  > We define a map of formal schemes over MATH3096, MATH3097.
- `s1314` 记号引入（✅）
  > Let MATH3338 be the adic generic fiber of the formal scheme MATH3339.

---

<a id="123"></a>
### 123. 2505.00943 · `definition#46` · definition · 已标

**位置**：Dimension, Nerves, and Helly-type Theorems　**节路径**：[6]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s108` |  | But MATH252 contains MATH253 as a subgroup of finite index, and this acts non-trivially on a tree via its projection to any factor, so MATH254. |
| 之前第 4 句 | `s109` |  | In this section we record the basic facts about dimension that we need, along with the consequences of Theorem REF62 that will be most useful for us. |
| 之前第 3 句 | `s110` |  | The treatise of Hurewicz and Wallmann REF63 summarizes the classical results on dimension theory due to Borsuk, Kuratowski and others, proving in particular that various definitions of dimension (inductive covering dimension, Cech cohomological dimension, etc.) |
| 之前第 2 句 | `s111` |  | are equivalent for second countable metric spaces. |
| 之前第 1 句 | `s112` |  | For our purposes, the most useful definition is the following. |
| 之后第 1 句 | `s114` |  | The metric on a geodesic space MATH262 is convex if for any pair of geodesics MATH263 parameterized proportional to arc length, MATH264 is a convex function. |
| 之后第 2 句 | `s115` |  | In this circumstance, we say that MATH265 is a convex metric space. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s113` | definition (定义) | ✅ | A topological space MATH255 has dimension at most MATH256, written MATH257, if for every closed subspace MATH258, every continuous map MATH259 to a sphere of dimension MATH260 extends to a continuous map MATH261. |

---

<a id="124"></a>
### 124. 1612.09194 · `defrationalint` · definition · 已标

**位置**：Introduction > Integrable billiards and Birkhoff conjecture　**节路径**：[1, 2]　**断言**：True

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s66` |  | Despite its long history and the amount of attention that this conjecture has captured, it remains still open. |
| 之前第 2 句 | `s67` |  | As far as our understanding of integrable billiards is concerned, the most important related results are the above-mentioned theorem by Bialy REF44 (see also REF45), a result by Innami REF5 REF46, in which he shows that the existence of caustics with rotation numbers accumulating to MATH60 implies that the billiard must be an ellipse REF6, a result by Delshams and Ramírez-Ros REF47 in which they study entire perturbations of elliptic billiards and prove that any nontrivial symmetric perturbation of the elliptic billiard is not integrable, near homoclinic solutions, and a very recent result by Avila, De Simoi and Kaloshin REF48 in which they show a perturbative version of this conjecture for ellipses of small eccentricity. |
| 之前第 1 句 | `s68` | 是 | Let us introduce an important notion for this paper. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s69` | definition (定义) | ✅ | (i) We say MATH61 is an integrable rational caustic for the billiard map in MATH62, if the corresponding (non-contractible) invariant curve MATH63 consists of periodic points; in particular, the corresponding rotation number is rational. |
| `s70` | definition (定义) | ✅ | (ii) If the billiard map inside MATH64 admits integrable rational caustics of rotation number MATH65 for all MATH66, we say that MATH67 is rationally integrable. |

**上下文**：

- `s13` 记号引入（❌）
  > Let us first recall some properties of the billiard map.
- `s15` 记号引入（✅）
  > Let MATH1 be a strictly convex domain in MATH2 with MATH3 boundary MATH4, with MATH5.
- `s20` 记号引入（❌）
  > Let us introduce coordinates on MATH20.
- `s22` 记号引入（❌）
  > Let MATH26 be the angle between MATH27 and the positive tangent to MATH28 at MATH29.
- `s26` 记号引入（❌）
  > Let us denote by MATH39 the Euclidean distance between two points on MATH40.
- `s68` 记号引入（❌）
  > Let us introduce an important notion for this paper.

---

<a id="125"></a>
### 125. 2006.04872 · `definition#61` · definition · 已标

**位置**：Orthogeodesics, natural collars and concave cores > Natural collars and concave cores　**节路径**：[5, 7]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s152` |  | In particular, a geodesic loop which turns at least one time around the boundary component enters the first natural collar. |
| 之前第 4 句 | `s153` |  | We prove a more general proposition in the next section. |
| 之前第 3 句 | `s154` |  | This proposition suggests a natural generalization of the notion of natural collar (hence the use of the word "first" before). |
| 之前第 2 句 | `s155` |  | A geodesic that enters the first natural collar either hits the boundary element or wraps around it at least once. |
| 之前第 1 句 | `s156` |  | For a positive integer MATH178, we want to define the MATH179-th natural collar as the geometric region in which geodesics either hit the boundary element or wrap around it at least MATH180 times. |
| 之后第 1 句 | `s161` |  | REF6 |
| 之后第 2 句 | `s162` |  | Note that the MATH192-th natural collar makes sense for all MATH193 for boundary geodesics or cusps but only makes sense for cone points of angle less than or equal to MATH194, and it is empty in case of equality. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s157` | definition (定义) | ✅ | The MATH181-th natural collar MATH182 of a boundary component MATH183 is |
| `s158` | definition (定义) | ✅ | an open horoball of boundary length MATH184 around if MATH185 is a cusp, |
| `s159` | definition (定义) | ✅ | the set of points at distance strictly less than MATH186 if MATH187 is a cone point of angle MATH188, |
| `s160` | definition (定义) | ✅ | the set of points at distance strictly less than MATH189 if MATH190 is a simple geodesic of length MATH191. |

---

<a id="126"></a>
### 126. 2211.08409 · `definition#191` · definition · 已标

**位置**：Proofs of the main results > Koszul resolutions　**节路径**：[25, 27]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之后第 1 句 | `s928` |  | The following proposition is well-known. |
| 之后第 2 句 | `s929` |  | See for example REF242. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s927` | definition (定义) | ✅ | A sequence of elements MATH2347 in a commutative ring MATH2348 is regular if MATH2349 and if MATH2350 is not a zero divisor in MATH2351 for MATH2352. |

**上下文**：

- `s920` 记号引入（❌）
  > Let MATH2315 be a commutative ring, and let MATH2316 be a basis for MATH2317.
- `s921` 记号引入（❌）
  > Let MATH2318 denote the MATH2319th exterior power of MATH2320, and recall that a basis for MATH2321 as a free MATH2322-module consists of the elements MATH2323.

---

<a id="127"></a>
### 127. 2004.00523 · `definition#133` · definition · 已标

**位置**：Construction of E_0(\mathbb{L},k_s) for \mathbb{L} \in \mathscr{S}　**节路径**：[14]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s395` | definition (定义) | ✅ | If MATH979, with a choice of MATH980 as in Theorem REF110, we define MATH981. |

**上下文**：

- `s296` 记号引入（✅）
  > Let MATH716 be a 2-dimensional integral affine manifold with singularities equipped with a regular polyhedral decomposition MATH717.
- `s297` 记号引入（✅）
  > Let MATH718 be a rank MATH719 tropical Lagrangian multi-section of class MATH720 as in Definition REF101.
- `s300` 记号引入（✅）
  > Let MATH730 be the top dimensional cells that contain MATH731 and MATH732 be the toric affine chart corresponding to MATH733.
- `s310` 记号引入（❌）
  > Let MATH757 be the unique ramification point such that MATH758.
- `s326` 记号引入（❌）
  > Let MATH805.
- `s338` 约定（✅）
  > From now on, we will take MATH827, for all MATH828.
- `s349` 记号引入（❌）
  > Recall that a locally free sheaf MATH847 on a scheme MATH848 is called simple if MATH849, or equivalently, MATH850 where MATH851 denotes the sheaf of traceless endomorphisms.
- `s357` 记号引入（❌）
  > Let us go back to the construction of MATH873.
- `s359` 记号引入（✅）
  > Denote the corresponding bundle on MATH876 by MATH877 and put MATH878, which is a rank MATH879 bundle on MATH880.
- `s364` 记号引入（✅）
  > Let MATH891.
- `s367` 记号引入（✅）
  > Let MATH904, with MATH905 being an edge.

**约定**：

- `s210` 作用域 [] ✅
  > Throughout this paper, we assume that all closed gluing data are induced by open gluing data for the fan picture.
- `s338` 作用域 [14] ✅
  > From now on, we will take MATH827, for all MATH828.

**带上的目标**：

- unit `thm:existence`（）✅
  - `s390` If MATH963, then the rank MATH964 locally free sheaves MATH965 can be glued to a locally free sheaf of rank MATH966 over MATH967.

---

<a id="128"></a>
### 128. 2101.12186 · `moduli-conditions` · definition · 已标

**位置**：Moduli of stable slc pairs > Compact moduli of stable pairs　**节路径**：[20, 22]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s499` |  | Sections 6.4 and 8.3 of REF130 are closely related to our setup. |
| 之前第 4 句 | `s500` |  | The situation for K3 surfaces (note MATH1073) is easier because if MATH1074 is the stable limit of a one-parameter family of K3 pairs MATH1075 then the divisor MATH1076 is, perhaps surprisingly, Cartier and not merely MATH1077-Cartier. |
| 之前第 3 句 | `s501` |  | Indeed, the pair MATH1078 is the central fiber of the stable model of a divisor model we defined and discussed in Section REF131. |
| 之前第 2 句 | `s502` |  | We state the main theorem for the moduli functor we need in this paper. |
| 之前第 1 句 | `s503` |  | The details are in given in REF132. |
| 之后第 2 句 | `s509` |  | By REF133, for a fixed degree MATH1097 there exists an MATH1098 such that for any MATH1099 the moduli stacks MATH1100 and MATH1101 coincide. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s504` | definition (定义) | ✅ | For a fixed degree MATH1079 and fixed rational number MATH1080, a stable MATH1081-trivial pair of type MATH1082 is a pair MATH1083 such that |

**条目**（并回本命题）：

- `moduli-conditions/item2` ✅
  - `s505` 1. MATH1084 is a Gorenstein surface with MATH1085,
- `moduli-conditions/item3` ✅
  - `s506` 2. The divisor MATH1086 is an effective, ample Cartier divisor of degree MATH1087.
- `moduli-conditions/item4` ✅
  - `s507` 3. The pair MATH1088 has semi log canonical singularities.

---

<a id="129"></a>
### 129. 1509.07711 · `def_negligible` · definition · 已标

**位置**：Existence and properties of tangent currents　**节路径**：[3]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s291` |  | We now prove the third inequality. |
| 之前第 4 句 | `s292` | 是 | Let MATH687 be a smooth function with compact support in MATH688 such that MATH689 and MATH690 in a neighbourhood of the support of MATH691. |
| 之前第 3 句 | `s293` |  | We have by the Cauchy-Schwarz inequality MATH692. |
| 之前第 2 句 | `s294` |  | We deduce the third inequality in the proposition from the first and second ones by replacing MATH693 with MATH694. |
| 之前第 1 句 | `s295` |  | The last inequality can be obtained in the same way. |
| 之后第 1 句 | `s300` |  | Note that Property (1) is often easy to check. |
| 之后第 2 句 | `s301` |  | If we use the coordinates MATH713 instead of MATH714, then Property (2) is equivalent to (2a) the coefficients of MATH715 are bounded and (2b) the sup-norm of the coefficient of MATH716 tends to 0 as MATH717. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s296` | premise (前提) | ✅ | Let MATH695 be a family of 2-forms in MATH696 or in MATH697 depending on MATH698 with MATH699 larger than a constant. |
| `s297` | definition (定义) | ✅ | We say that this family is negligible if the support MATH700 tends to MATH701 as MATH702 and if we have in any local coordinate system as above |

**条目**（并回本命题）：

- `def_negligible/item2` ✅
  - `s298` (1) MATH703 is contained in MATH704 for some constant MATH705 independent of MATH706;
- `def_negligible/item3` ✅
  - `s299` (2) The coefficient of MATH707 in MATH708 is bounded, the sup-norm of the coefficient of MATH709 is MATH710 and the sup-norms of the other coefficients are MATH711 as MATH712.

**上下文**：

- `s255` 记号引入（❌）
  > Let MATH603 be the integer such that MATH604.
- `s259` 记号引入（❌）
  > Let MATH612 be a quasi-psh function on MATH613 such that MATH614 for some real smooth closed MATH615-form MATH616.
- `s262` 记号引入（❌）
  > Let MATH622 be a constant such that MATH623 on MATH624.
- `s263` 记号引入（❌）
  > Let MATH625 be an increasing convex smooth function such that MATH626 for MATH627, MATH628 for MATH629, MATH630, and MATH631 in MATH632.
- `s264` 记号引入（❌）
  > Fix also a Kähler form MATH633 on MATH634 and choose a constant MATH635 large enough.
- `s265` 记号引入（❌）
  > Define MATH636.
- `s292` 记号引入（❌）
  > Let MATH687 be a smooth function with compact support in MATH688 such that MATH689 and MATH690 in a neighbourhood of the support of MATH691.

---

<a id="130"></a>
### 130. 1901.04848 · `definition#41` · definition · 已标

**位置**：Review: Stability conditions on Enriques surfaces, K3 surfaces, and moduli spaces > The algebraic Mukai lattice　**节路径**：[7, 8]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s131` |  | The main references are REF48. |
| 之前第 4 句 | `s132` | 是 | Throughout this section, MATH286 will denote a K3 or Enriques surface. |
| 之前第 3 句 | `s133` | 是 | Let MATH287 be an Enriques surface over an algebraically closed field MATH288 of MATH289, and let MATH290 be its covering K3 surface with covering map MATH291 and covering involution MATH292. |
| 之前第 2 句 | `s134` | 是 | We denote by MATH293 the algebraic part of the whole cohomology of MATH294, namely MATH295. |
| 之前第 1 句 | `s135` |  | Similarly, for the Enriques surface MATH296, we define MATH297, where MATH298. |
| 之后第 1 句 | `s142` |  | Given a Mukai vector MATH316, we denote its orthogonal complement by MATH317. |
| 之后第 2 句 | `s143` |  | We call a Mukai vector MATH318 primitive if it is not divisible in MATH319. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s136` | premise (前提) | ✅ | Let MATH299 or MATH300. |
| `s138` | conclusion (结论) | ✅ | When MATH303, the Mukai vector takes the form MATH304, in the decomposition REF49, and when MATH305 it takes the form MATH306, in the decomposition REF50. |
| `s140` | conclusion (结论) | ✅ | The Mukai pairing has signature MATH312 and satisfies MATH313 for all MATH314. |

**条目**（并回本命题）：

- `definition#41/item2` ✅
  - `s137` 1. We denote by MATH301, the Mukai vector MATH302.
- `definition#41/item3` ✅
  - `s139` 2. The Mukai pairing MATH307 is defined on MATH308 by MATH309, where MATH310 is the intersection pairing on MATH311.
- `definition#41/item4` ✅
  - `s141` 3. The algebraic Mukai lattice is defined to be the pair MATH315.

**上下文**：

- `s132` 约定（✅）
  > Throughout this section, MATH286 will denote a K3 or Enriques surface.
- `s133` 记号引入（✅）
  > Let MATH287 be an Enriques surface over an algebraically closed field MATH288 of MATH289, and let MATH290 be its covering K3 surface with covering map MATH291 and covering involution MATH292.
- `s134` 记号引入（✅）
  > We denote by MATH293 the algebraic part of the whole cohomology of MATH294, namely MATH295.

**约定**：

- `s132` 作用域 [7] ✅
  > Throughout this section, MATH286 will denote a K3 or Enriques surface.

**带上的目标**：

- formula `eq:AlgebraicMukaiLattice`（MATH295）✅
  - `s134` We denote by MATH293 the algebraic part of the whole cohomology of MATH294, namely MATH295.
- formula `EnriquesLattice`（MATH297）✅
  - `s135` Similarly, for the Enriques surface MATH296, we define MATH297, where MATH298.

---

<a id="131"></a>
### 131. 2502.03028 · `defn:linear-rewriting-system-modulo` · definition · 已标

**位置**：Linear Gray rewriting modulo > Linear rewriting modulo > Linear rewriting system modulo　**节路径**：[34, 46, 47]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s665` |  | For MATH1211 a vector in MATH1212, we set MATH1213 and call MATH1214 the MATH1215\nobreakdash-projective support of MATH1216. |
| 之前第 1 句 | `s669` |  | A set MATH1221 of linear relations on MATH1222 is said to be MATH1223\nobreakdash-adapted if it is left-monomial and we have MATH1224 for every MATH1225. |
| 之后第 1 句 | `s671` |  | We sometimes leave MATH1232 implicit, and call MATH1233 a linear REF73. |
| 之后第 2 句 | `s672` |  | Note that if MATH1234 (i.e.the set of relations in MATH1235 is empty), we recover the notion of linear rewriting system. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s670` | definition (定义) | ✅ | A linear rewriting system modulo (linear REF72 ) is the data MATH1226 of two linear 1\nobreakdash-poly\-graphs MATH1227 and MATH1228, such that MATH1229 is monomial-invertible and MATH1230 is MATH1231\nobreakdash-adapted. |

**上下文**：

- `s648` 记号引入（❌）
  > We say that MATH1163 is left-monomial if for all MATH1164, we have MATH1165; in other words, each MATH1166 is of the form MATH1167, with MATH1168 and MATH1169.
- `s649` 记号引入（❌）
  > We say that MATH1170 is adapted if it is left-monomial and we have MATH1171 for every MATH1172.
- `s658` 记号引入（❌）
  > Let MATH1184 be another set of linear relations on MATH1185: MATH1186.
- `s659` 记号引入（❌）
  > Denote MATH1187 the subset of MATH1188 consisting of vectors of the form MATH1189 for MATH1190 and MATH1191.
- `s660` 记号引入（❌）
  > We say that MATH1192 is monomial-invertible if it is left-monomial and for all MATH1193, we have MATH1194; in other words, each MATH1195 is of the form MATH1196, with MATH1197 and MATH1198.
- `s663` 记号引入（❌）
  > Similarly to abstract REF71, we write MATH1199 if there exists MATH1200 such that MATH1201 and MATH1202, and in that case we say that MATH1203 and MATH1204 are MATH1205\nobreakdash-congruent.

---

<a id="132"></a>
### 132. 2101.12186 · `exact-sequence` · definition · 已标

**位置**：The period map > Partial markings of K3 surfaces　**节路径**：[12, 15]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s308` | conclusion (结论) | ✅ | The parabolic stabilizer of an isotropic lattice MATH611 fits into an exact sequence MATH612 where MATH613 is the unipotent radical: the normal subgroup acting trivially on the graded pieces MATH614 and MATH615. |
| `s309` | continuation (接续) | ✅ | In Type III, MATH616 is isomorphic to the additive group MATH617. |
| `s310` | continuation (接续) | ✅ | In Type II, MATH618 is a central MATH619-extension of MATH620. |
| `s311` | continuation (接续) | ✅ | The quotient has the structure MATH621. |
| `s312` | other (未定) | ❌ | These exact sequences play an important role in the toroidal compactifications (Sec. REF98). |

**上下文**：

- `s298` 记号引入（❌）
  > Let MATH587 be a Kulikov model.

---

<a id="133"></a>
### 133. 2101.12186 · `definition#333` · definition · 已标

**位置**：Main theorem for recognizable divisors > Moduli of anticanonical pairs　**节路径**：[30, 32]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 4 句 | `s958` |  | More precisely, if MATH2220 is an isotropic vector corresponding to some MATH2221-cusp of MATH2222, we restrict the decomposition MATH2223 to the subspace MATH2224. |
| 之前第 2 句 | `s960` |  | We prove here that Type III slc strata contain no complete curve by considering the periods of anticanonical pairs. |
| 之前第 1 句 | `s961` |  | A useful general reference is REF239. |
| 之后第 2 句 | `s965` |  | It suffices to take a deformation for which MATH2234. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s962` | premise (前提) | ✅ | Let MATH2227 be an anticanonical pair with MATH2228 an oriented, labeled cycle of rational curves. |
| `s963` | definition (定义) | ✅ | Define MATH2229 and define the period point MATH2230 to be the restriction map MATH2231. |

---

<a id="134"></a>
### 134. 2101.12186 · `gm-mod` · definition · 已标

**位置**：\lambda -families > The global Friedman-Scattone theorem　**节路径**：[23, 26]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 2 句 | `s663` |  | REF164 states that any two Kulikov models with the same MATH1441 are related by M0, M1, and M2 modifications and topologically trivial deformations. |
| 之前第 1 句 | `s664` |  | We require an analogue of this statement on the level of the entire MATH1442-family. |
| 之后第 1 句 | `s671` |  | In all three cases, the divisor MATH1463 is smooth. |
| 之后第 2 句 | `s672` |  | Indeed in the GM1, GM2 cases, MATH1464 is the (smooth) discriminant divisor MATH1465, and in the GM0 case it is the closure of Noether-Lefschetz divisor, a hypersurface subtorus, in the divisorial toroidal extension MATH1466. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s665` | premise (前提) | ✅ | Let MATH1443 be the MATH1444-family associated to some ordered toric model of MATH1445. |
| `s666` | premise (前提) | ✅ | Let MATH1446 be a smooth divisor and let MATH1447 be a smooth MATH1448-fibration for which the normal bundle to MATH1449 restricts to MATH1450 on every fiber. |
| `s667` | definition (定义) | ✅ | We call the relative flop along MATH1451: |

**条目**（并回本命题）：

- `gm-mod/item2` ✅
  - `s668` (GM0) if MATH1452 is the closure in MATH1453 of a Noether-Lefschetz divisor of K3 surfaces with a MATH1454-curve, and MATH1455 is the family of MATH1456-curves.
- `gm-mod/item3` ✅
  - `s669` (GM1) if MATH1457 is the discriminant, and MATH1458 is a family of internal exceptional curves meeting a relative double curve MATH1459.
- `gm-mod/item4` ✅
  - `s670` (GM2) MATH1460 is the discriminant, and MATH1461 is a family of relative double curves MATH1462 which is, on each fiber, exceptional on both components.

**上下文**：

- `s652` 记号引入（✅）
  > Let MATH1416 be a Kulikov model of Type I, II, or III.

---

<a id="135"></a>
### 135. 2008.02221 · `def.d1` · definition · 已标

**位置**：Preliminaries　**节路径**：[2]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s87` |  | Acknowledgements. |
| 之前第 4 句 | `s88` |  | The authors are grateful to Leonid Vaserstein and Mikhail Zaidenberg for useful consultations. |
| 之前第 3 句 | `s89` |  | They are also deeply indebted to the referee for a very thorough and helpful review. |
| 之前第 2 句 | `s90` |  | In particular, the referee corrected a mistake in the original proof of Lemma REF44 and suggested a better proof of Proposition REF45 which we use in this text. |
| 之前第 1 句 | `s91` |  | In this section we present some technical tools developed in REF46 which require the following definitions. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s92` | definition (定义) | ✅ | (1) Given an irreducible algebraic variety MATH267 and a map MATH268 (where MATH269 is the group of algebraic automorphisms of MATH270) we say that MATH271 is an algebraic family of automorphisms of MATH272 if the induced map MATH273, MATH274 is a morphism (see REF47). |
| `s93` | definition (定义) | ✅ | (2) If we want to emphasize additionally that MATH275 is contained in a subgroup MATH276 of MATH277, then we say that MATH278 is an algebraic MATH279-family of automorphisms of MATH280. |
| `s94` | definition (定义) | ✅ | (3) In the case when MATH281 is a connected algebraic group and the induced map MATH282 is not only a morphism but also an action of MATH283 on MATH284 we call this family a connected algebraic subgroup of MATH285. |

**上下文**：

- `s1` 记号引入（❌）
  > Let MATH1 be a flexible variety and MATH2 be an isomorphism of closed one-dimensional subschemes of MATH3.

---

<a id="136"></a>
### 136. 2106.09220 · `defn:norm0` · definition · 已标

**位置**：Introduction > Norms　**节路径**：[1, 6]　**断言**：True

**在引言里**；`restated_by`: —

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s113` | definition (定义) | ✅ | [A Hölder norm for functions on MATH292] For numbers MATH293 and MATH294 and functions MATH295 and MATH296, we define MATH297. |

**上下文**：

- `s105` 记号引入（❌）
  > Let MATH269 be the small number in the statement of Theorem REF83, for which we impose that MATH270.
- `s106` 记号引入（✅）
  > Let also MATH271 be a large number, and MATH272 and MATH273 be small functions on MATH274 tending to MATH275 as MATH276.

---

<a id="137"></a>
### 137. 2108.12785 · `CONJ2` · open · 已标

**位置**：Introduction > Analytic varieties > The "de Rham-to-étale" C_{\operatorname{dR} } and C_{\operatorname{st} } conjectures for dagger varieties　**节路径**：[1, 3, 4]　**断言**：False

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s45` |  | In this paper, we will consider smooth dagger varieties over MATH114 or MATH115 (without any assumption on the existence of nice models): |
| 之前第 4 句 | `s46` |  | MATH116 Any proper or partially proper rigid analytic variety has a natural dagger structure, and this includes, in particular, analytifications of algebraic varieties, Stein varieties (e.g. étale coverings of Drinfeld's spaces in any dimension), or, more generally, holomorphically convex varieties (proper fibrations over a Stein base). |
| 之前第 3 句 | `s47` |  | MATH117 Dagger varieties that are not necessarily partially proper include overconvergent affinoids or, more generally, quasi-compact rigid analytic varieties with an overconvergent structure. |
| 之前第 2 句 | `s48` |  | As we have seen in the case of algebraic varieties, Fontaine's conjectures MATH118 and MATH119 can be split in two: a "de Rham-to-étale" direction, and a "étale-to-de Rham" direction. |
| 之前第 1 句 | `s49` |  | We are going to state analogous conjectures for analytic varieties but with étale cohomology replaced with pro-étale cohomology (i.e., we are dealing with "rational" MATH120-adic Hodge theory and not "integral" MATH121-adic Hodge theory; in particular, the pro-étale cohomology of the analytication of an algebraic variety is much bigger than the étale cohomology of the algebraic variety - the latter is finite dimensional). |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s50` | premise (前提) | ✅ | (de Rham-to-pro-étale MATH122 + MATH123) Let MATH124 be a smooth dagger variety over MATH125. |
| `s51` | premise (前提) | ✅ | Let MATH126. |
| `s52` | conclusion (结论) | ✅ | We have a functorial bicartesian diagram: MATH127 |

**上下文**：

- `s8` 记号引入（✅）
  > Let MATH2 be a complete discrete valuation ring with fraction field MATH3 of characteristic 0 and with perfect residue field MATH4, countable, of characteristic MATH5.
- `s9` 记号引入（✅）
  > Let MATH6 be an algebraic closure of MATH7, and let MATH8 denote the integral closure of MATH9 in MATH10.
- `s10` 记号引入（✅）
  > Let MATH11 be the MATH12-adic completion of MATH13 and let MATH14 be its field of fractions (i.e., MATH15 is the completion of MATH16; note that MATH17 is countable by our assumption on MATH18).
- `s11` 记号引入（✅）
  > Let MATH19 be the ring of Witt vectors of MATH20 with fraction field MATH21 (i.e, MATH22) and let MATH23 be the absolute Frobenius on MATH24.

---

<a id="138"></a>
### 138. 1903.09490 · `c.Hirs` · open · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：False

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s23` |  | In fact, Arnold (REF5) discovered a line bundle of degree 0 on an elliptic curve that does not satisfy the formal principle. |
| 之前第 4 句 | `s24` |  | On the other hand, the formal principle holds in many cases of MATH39, if the normal bundle MATH40 satisfies certain positivity or negativity conditions (see the surveys in REF6 and Section VII.4 of REF7). |
| 之前第 3 句 | `s25` |  | In REF8, Hirschowitz explored the possibility of replacing complex-analytic or differential-geometric positivity conditions on the normal bundle MATH41 by more geometric conditions in terms of the deformations of the submanifold MATH42 in MATH43 and proposed a very interesting conjecture. |
| 之前第 2 句 | `s26` |  | To avoid technicalities, let us assume that the submanifold MATH44 is unobstructed, i.e., all infinitesimal deformations MATH45 can be realized as actual deformations of MATH46 in MATH47 (this is equivalent to the smoothness of the Douady space of MATH48 at the point corresponding to MATH49). |
| 之前第 1 句 | `s27` |  | Then we can state Hirschowitz's conjecture in the introduction of REF9 in the following way. |
| 之后第 1 句 | `s31` |  | Note that the zero section MATH57 in Definition REF10 is always unobstructed. |
| 之后第 2 句 | `s32` |  | So Conjecture REF11 predicts the following. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s28` | premise (前提) | ✅ | Let MATH50 be an unobstructed compact submanifold of a complex manifold. |
| `s29` | premise (前提) | ✅ | Assume that the normal bundle MATH51 is globally generated, i.e., the sequence MATH52, where MATH53 is the maximal ideal at MATH54, is exact at every MATH55. |
| `s30` | conclusion (结论) | ✅ | Then MATH56 satisfies the formal principle. |

---

<a id="139"></a>
### 139. 2108.12785 · `cst1` · open · 已标

**位置**：Pro-étale-to-de Rham comparison theorems > The pro-étale-to-de Rham C_st -conjecture for varieties over K　**节路径**：[81, 82]　**断言**：False

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s1197` |  | In this chapter we propose a recipe to extract, from the pro-étale cohomology of varieties defined over MATH3468, the Hyodo-Kato and de Rham cohomologies (as modules over the relevant rings) and, for varieties defined over MATH3469, to extract also Frobenius, monodromy, and the naive Hodge filtration. |
| 之前第 2 句 | `s1198` |  | In this section, we study the following conjecture extracting, for analytic spaces over MATH3470, the Hyodo-Kato and de Rham cohomologies from the pro-étale cohomology. |
| 之前第 1 句 | `s1199` |  | This extends to MATH3471-adic analytic spaces the MATH3472-conjecture of Fontaine. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1200` | premise (前提) | ✅ | Let MATH3473 be a smooth dagger variety over MATH3474. |
| `s1201` | conclusion (结论) | ✅ | We have natural strict isomorphisms: MATH3475. |

---

<a id="140"></a>
### 140. 1610.04424 · `schrconj1` · open · 已标

**位置**：Introduction　**节路径**：[1]　**断言**：False

**在引言里**；`restated_by`: —

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s57` |  | Since MATH134, one has the following inequality (see also Section REF38) MATH135. |
| 之前第 4 句 | `s58` |  | It was originally expected that the inequality (REF39) is always an equality for MATH136. |
| 之前第 3 句 | `s59` |  | This, however, is now known to fail. |
| 之前第 2 句 | `s60` |  | Indeed, Bopp REF40 showed that the for a general MATH137-gonal curve of sufficiently high genus, if MATH138, then MATH139. |
| 之前第 1 句 | `s61` |  | Schreyer's Conjecture REF42 concerns the value of the highest non-zero Betti number in the linear strand and predicts that in this case, under suitable generality assumptions, inequality (REF41) is an equality. |
| 之后第 1 句 | `s65` |  | The converse statement is straightforward. |
| 之后第 2 句 | `s66` |  | Indeed, if MATH147 does not consist of a reduced single point, then MATH148, see REF43. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s62` | premise (前提) | ✅ | Let MATH140 be a curve of genus MATH141 and non-maximal gonality MATH142. |
| `s63` | premise (前提) | ✅ | Assume MATH143 is a reduced single point and MATH144 is the unique line bundle of degree at most MATH145 achieving the Clifford index. |
| `s64` | conclusion (结论) | ✅ | Then MATH146. |

**上下文**：

- `s7` 记号引入（❌）
  > Let MATH12 be a smooth complex algebraic curve and MATH13 a very ample line bundle on MATH14 inducing an embedding MATH15.
- `s27` 记号引入（❌）
  > In the interest of convenience, we say that a smooth curve MATH60 of genus MATH61 and gonality MATH62 satisfies the Effective Gonality Conjecture if for each line bundle MATH63, where MATH64, one has MATH65.

---

<a id="141"></a>
### 141. 2008.02221 · `main.n1` · notation · 已标

**位置**：Main Theorem　**节路径**：[7]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s509` | premise (前提) | ✅ | Let the notations of Lemma REF172 hold. |
| `s510` | premise (前提) | ✅ | Let MATH1739 be an open subset of MATH1740 containing a finite set MATH1741 and MATH1742. |
| `s511` | premise (前提) | ✅ | Let MATH1743 be as in Remark REF173, i.e., MATH1744, MATH1745 is a smooth morphism and MATH1746 does not vanish on MATH1747. |
| `s512` | premise (前提) | ✅ | Suppose that for every MATH1748 (a) MATH1749 is contained in MATH1750; (b) MATH1751 is an isomorphism and the morphism MATH1752 is proper; (c) for every MATH1753 the vectors MATH1754 are linearly independent in MATH1755 and their span meets MATH1756 at zero only. |
| `s513` | premise (前提) | ✅ | Taking a smaller MATH1757 we can suppose that (c) holds for every MATH1758 as well (note that this implies that the vector fields MATH1759 induce a basis of MATH1760). |
| `s514` | premise (前提) | ✅ | Choose functions MATH1761 such that they vanish on MATH1762 and at every point of MATH1763 their differential are linearly independent (this is possible since MATH1764 and MATH1765 are smooth). |
| `s515` | premise (前提) | ✅ | Shrinking MATH1766 further we can suppose that the same is true for every point of MATH1767. |

**上下文**：

- `s1` 记号引入（❌）
  > Let MATH1 be a flexible variety and MATH2 be an isomorphism of closed one-dimensional subschemes of MATH3.
- `s429` 记号引入（❌）
  > Let us start with terminology.
- `s477` 记号引入（❌）
  > Let MATH1611 be an MATH1612-automorphism induced by an automorphism MATH1613.

**带上的目标**：

- unit `main.l3`（）✅
  - `s501` (cf. REF170) Let MATH1701, MATH1702 and MATH1703 be as in Theorem REF171 and MATH1704.
  - `s502` Let MATH1705 and MATH1706 for every MATH1707.
  - `s503` Suppose that MATH1708 for some MATH1709.
  - `s504` Suppose that MATH1710 and MATH1711 are regular functions on MATH1712 such that each MATH1713 vanishes on MATH1714.
  - `s505` Let MATH1715 be the flow of the locally nilpotent vector field MATH1716 at time MATH1717 and let MATH1718 for every MATH1719.
  - `s506` (i) Then for every MATH1720 the automorphism MATH1721 leaves each point of MATH1722 fixed (i.e., it preserves MATH1723) and it induces an automorphism of the bundle MATH1724 (and, hence, of MATH1725) such that MATH1726 and MATH1727 for MATH1728.
  - `s507` (ii) For MATH1729 the locally nilpotent vector fields MATH1730 and MATH1731 commute, i.e., the vector field MATH1732 is locally nilpotent.
  - `s508` In particular, the flow of MATH1733 at time MATH1734 induces an automorphism of MATH1735 such that MATH1736 and MATH1737 for MATH1738.

---

<a id="142"></a>
### 142. 2502.03028 · `term:i_strand` · notation · 已标

**位置**：A basis for graded {\mathfrak{gl}_{2}} -foams > Graded {\mathfrak{gl}_{2}} -foams > Presentation by a linear Gray polygraph　**节路径**：[62, 63, 64]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s1031` |  | The set of 1-cells MATH2042 is given by the following, for all MATH2043: MATH2044 |
| 之前第 4 句 | `s1032` |  | We read 1\nobreakdash-morphism from right to left: for instance if MATH2045, then the first 1\nobreakdash-cell is a 1\nobreakdash-morphism from MATH2046 to MATH2047. |
| 之前第 3 句 | `s1033` |  | The label MATH2048, called the colour of the strand, has value MATH2049. |
| 之前第 2 句 | `s1034` |  | One side of the strand is shaded: this encodes the fact that MATH2050, where MATH2051 labels the shaded region. |
| 之前第 1 句 | `s1035` |  | The label of one region determines the label on the other region. |
| 之后第 1 句 | `s1037` |  | We shall omit to label regions with objects, and instead record shadings. |
| 之后第 2 句 | `s1038` |  | For instance, the two diagrams MATH2056 encodes the same data. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s1036` | definition (定义) | ✅ | A strand labelled by a colour MATH2052 is called an MATH2053-strand and a region shaded with a colour MATH2054 is called an MATH2055-shading. |

**上下文**：

- `s1024` 记号引入（✅）
  > Fix a positive integer MATH2026.
- `s1025` 记号引入（✅）
  > We define a certain linear Gray polygraph MATH2027.
- `s1030` 记号引入（❌）
  > We write MATH2038 whenever MATH2039, keeping in mind that MATH2040 is not well-defined for all MATH2041.

---

<a id="143"></a>
### 143. 2502.03028 · `notation#172` · notation · 已标

**位置**：Linear Gray rewriting modulo　**节路径**：[34]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s421` |  | Each of these features requires its own treatment, in addition to a description of how they combine. |
| 之前第 4 句 | `s422` |  | REF328 introduce coherence modulo, abstract rewriting modulo and higher rewriting modulo, respectively. |
| 之前第 3 句 | `s423` |  | After reading these sections, the reader is equipped to read the application to foam isotopies given in REF329. |
| 之前第 2 句 | `s424` |  | REF330 discuss linear rewriting modulo and higher linear rewriting modulo, respectively; these sections are the technical core of the paper. |
| 之前第 1 句 | `s425` |  | We sometimes use graded MATH576-foams (REF331) as a source of (counter)examples; the reader is then referred to REF332 for the definitions. |
| 之后第 1 句 | `s428` |  | Given a groupoid MATH583, one may be interested in understanding its set of connected components MATH584, or its MATH585, that is, its coherence. |
| 之后第 2 句 | `s429` |  | In this section, we describe how to use convergence to answer both questions. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s426` | premise (前提) | ✅ | We fix the same notations MATH577, MATH578 and MATH579 as in REF333 throughout the section. |
| `s427` | definition (定义) | ✅ | We use blackboard fonts (e.g.MATH580) for abstract notions, typewriter fonts (e.g.MATH581) for linear notions and sans serif fonts (e.g.MATH582) for (linear) higher notions. |

**带上的目标**：

- unit `not:sesquicat_notation`（）✅
  - `s388` We fix throughout the section an abelian group MATH482, a commutative ring MATH483 and a MATH484\nobreakdash-bilinear map MATH485.
  - `s389` The word "graded" always refers to MATH486\nobreakdash-graded, and "linear" to MATH487\nobreakdash-linear.
  - `s390` Given a homogeneous element MATH488, we write MATH489 its grading.

---

<a id="144"></a>
### 144. 2007.04924 · `convention#265` · notation · 已标

**位置**：Decategorification of the X(\mathbb{T}) -equivariant GIT {\mathcal H} -schober > Duality　**节路径**：[62, 63]　**断言**：True

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s756` | premise (前提) | ✅ | From now on we will consider MATH1697 for MATH1698 as objects in the category MATH1699 via Observation REF317 and the decomposition REF318. |

**带上的目标**：

- unit `obs:stab`（）✅
  - `s585` We will encounter the following situation.
  - `s586` Assume that in addition MATH1271 is equipped with an affine, MATH1272-preserving, group action by a group MATH1273 as in §REF263 such that MATH1274 sends every element of MATH1275 to itself.
  - `s587` Then there is an isomorphism of categories MATH1276 where MATH1277 is the group ring of MATH1278.
- formula `eq:times`（MATH1622）✅
  - `s733` In other words with our choices we have defined an isomorphism MATH1622 where MATH1623 are given by the appropriate inclusion and projection maps.

---

<a id="145"></a>
### 145. 1811.02461 · `notation#157` · notation · 已标

**位置**：Higher reflection functors in type \mathbb{A} > Relation to the higher Waldhausen
 \operatorname{S}_{•} -constructions　**节路径**：[14, 19]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s381` | 是 | Let MATH854 be a field and MATH855. |
| 之前第 4 句 | `s382` |  | In Corollary REF145 and Corollary REF146 we established equivalences MATH856 and MATH857, respectively. |
| 之前第 3 句 | `s383` |  | In § REF147 we have seen that these equivalences allow us to develop a combinatorial approach to higher reflection functors in type MATH858. |
| 之前第 2 句 | `s384` |  | However, there is more to be learnt: It follows from equivalence REF148 that the various derived categories MATH859 can be organised into a simplicial object and equivalence REF149 implies that this simplicial object carries a canonical paracyclic structure. |
| 之前第 1 句 | `s385` |  | We formulate this statement more generally as follows. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s386` | definition (定义) | ✅ | Following Section 1.1.4 in REF150, we denote the MATH860-category of (small) stable MATH861-categories and exact functors between them by MATH862. |

**上下文**：

- `s381` 记号引入（❌）
  > Let MATH854 be a field and MATH855.

---

<a id="146"></a>
### 146. 1805.08538 · `openetale` · setup · 已标

**位置**：Generalisations of localisation and henselisation　**节路径**：[10]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 3 句 | `s184` |  | We now generalise the ideas from REF70, finding ways to replace the standard model structure with Quillen equivalent model structures having many more cofibrant objects, thus allowing us to calculate mapping spaces and cotangent complexes more easily in cases of interest. |
| 之前第 2 句 | `s185` |  | Recall that we are fixing a rational Fermat theory MATH508. |
| 之前第 1 句 | `s186` |  | We now consider classes of morphisms behaving like open immersions or étale maps. |
| 之后第 1 句 | `s191` |  | If we think of MATH523-algebras as rings of functions on spaces, then the final condition says that if we have MATH524 in MATH525 and a map MATH526 with MATH527 closed, then there exists MATH528 in MATH529 with the projection MATH530 being an isomorphism, and the projection MATH531 then being MATH532. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s187` | premise (前提) | ✅ | From now on, we assume that MATH509 is a class of flat morphisms between finitely presented MATH510-algebras such that |

**条目**（并回本命题）：

- `openetale/item2` ✅
  - `s188` 1. MATH511 is closed under pushouts along arbitrary maps of finitely presented MATH512-algebras;
- `openetale/item3` ✅
  - `s189` 2. MATH513 satisfies right cancellation (Definition REF71);
- `openetale/item4` ✅
  - `s190` 3. if we have a map MATH514 in MATH515, and a map MATH516 with surjective composition MATH517, then there exists a factorisation MATH518 of MATH519, with MATH520 a morphism in MATH521, such that the induced map MATH522 is an isomorphism.

**带上的目标**：

- unit `cancellative`（）✅
  - `s31` As in REF18, we say that a class MATH35 of morphisms in a category satisfies right cancellation if, for diagrams MATH36, we have that MATH37 lies in MATH38 whenever MATH39 and MATH40 do so.
  - `s32` Similarly, a class MATH41 satisfies left cancellation if MATH42 lies in MATH43 whenever MATH44 and MATH45 do so.

---

<a id="147"></a>
### 147. 2008.02221 · `nor.s1` · setup · 已标

**位置**：Notations and Convention　**节路径**：[4]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s272` | 是 | Let us list some notations which will remain unchanged through the rest of the paper. |
| 之后第 1 句 | `s274` |  | In the case when MATH973 contains an irreducible component which is not a once-punctured curve we shall often use the following important convention. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s273` | premise (前提) | ✅ | We suppose further that - MATH943 is a normal quasi-affine variety of dimension MATH944; - MATH945 is a locally nilpotent nonzero vector field on MATH946; - MATH947 is a partial quotient morphism associated with MATH948; - MATH949 is a smooth open dense subset of MATH950 such that MATH951 is a smooth morphism and MATH952 does not vanish on MATH953 (i.e., MATH954 is as in Remark REF105); - for any MATH955 we let MATH956 and MATH957 (i.e., MATH958 is a partial quotient morphism associated with MATH959); - MATH960 is a smooth (but not necessarily irreducible) curve in MATH961 such that MATH962 and MATH963 is closed in an affine variety containing MATH964 as a dense open subset; - MATH965 is the defining ideal of MATH966 in MATH967 (except for Section 5 where MATH968 is an identity matrix); - MATH969 is the natural projection onto the normal bundle MATH970 of MATH971 in MATH972. |

**上下文**：

- `s1` 记号引入（❌）
  > Let MATH1 be a flexible variety and MATH2 be an isomorphism of closed one-dimensional subschemes of MATH3.
- `s272` 记号引入（❌）
  > Let us list some notations which will remain unchanged through the rest of the paper.

---

<a id="148"></a>
### 148. 2004.00523 · `assumption#57` · setup · 已标

**位置**：The Gross-Siebert program > Affine manifolds with singularities and their polyhedral decompositions　**节路径**：[8, 9]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 4 句 | `s169` |  | The sheaf MATH391 also fits into the following exact sequence: MATH392, where MATH393 is the lattice inherited from the integral structure and MATH394 is the dual lattice. |
| 之后第 1 句 | `s174` |  | Given a regular polyhedral decomposition MATH405, one can obtain another affine manifold with singularities MATH406 together with a regular polyhedral decomposition MATH407 by taking the dual cell of each cell in MATH408. |
| 之后第 2 句 | `s175` |  | We will not give the precise construction here but let us mention some facts about MATH409. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s173` | premise (前提) | ✅ | All polyhedral decompositions in this paper are assumed to be regular; in particular, they are integral and toric. |

**上下文**：

- `s142` 记号引入（❌）
  > Fix a rank MATH288 free abelian group MATH289 and let MATH290.

---

<a id="149"></a>
### 149. 2103.00377 · `assumption:stabilizer-extend` · setup · 已标

**位置**：Reduction to quasi-isolated blocks > Going to Levi subgroups　**节路径**：[20, 21]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 1 句 | `s677` |  | In the spirit of Theorem REF223 (iv.a) and Proposition REF224 (i.a), we make the following assumption: |
| 之后第 1 句 | `s679` |  | If Assumption REF225 is true then we say that it holds for MATH1954. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s678` | premise (前提) | ✅ | In every MATH1948-orbit of MATH1949 there exists a Brauer character MATH1950 such that MATH1951 and MATH1952 extends to MATH1953. |

**上下文**：

- `s615` 记号引入（✅）
  > Let MATH1764 be a regular embedding as in REF185.
- `s620` 记号引入（✅）
  > Let MATH1788.
- `s625` 记号引入（✅）
  > We denote by MATH1803 the union of the MATH1804, where MATH1805 runs through the blocks of MATH1806 in MATH1807.

---

<a id="150"></a>
### 150. 1709.09637 · `KM_condition_composed` · setup · 已标

**位置**：A zero density result for families of Dedekind zeta functions > Defining a family of automorphic representations　**节路径**：[33, 35]　**断言**：True

**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：

| 位置 | 句号 | 已在上下文 | 原文 |
|:--|:--|:--:|:--|
| 之前第 5 句 | `s615` |  | We need to rule out this possibility that a "bad" exceptional representation in MATH1892 could lead to an MATH1893-function that "contaminates" MATH1894 for a positive proportion of fields in MATH1895. |
| 之前第 4 句 | `s616` |  | In this section, we state appropriate conditions on a set MATH1896 of Galois extensions that allow us to rule out this problem (see in particular the condition (REF339) below). |
| 之前第 3 句 | `s617` |  | In § REF340, we show that the families of fields that we consider in our main theorems obey these conditions. |
| 之前第 2 句 | `s618` |  | Now we state the conditions we assume on the set MATH1897 of Galois extensions and the associated families MATH1898 of automorphic representations (MATH1899), building on Condition REF341. |
| 之前第 1 句 | `s619` |  | (Note that we explicitly assume the Strong Artin Conjecture below, but for certain groups MATH1900 it is known; see § REF342.) |
| 之后第 1 句 | `s627` |  | We will call MATH1926 and MATH1927 for MATH1928 the family parameters for MATH1929. |
| 之后第 2 句 | `s628` |  | To bound on average the number of zeroes of MATH1930-functions MATH1931 in a certain region, as the field MATH1932 varies over the family MATH1933, we will apply Theorem REF345 repeatedly, under the assumption of Condition REF346. |

| 句号 | 角色 | 保留 | 原文 |
|:--|:--|:--:|:--|
| `s620` | premise (前提) | ✅ | Let MATH1901 be a set of Galois extensions as specified above. |
| `s621` | premise (前提) | ✅ | For each MATH1902 and each MATH1903, define the set MATH1904 of automorphic representations as above, assuming the Strong Artin Conjecture. |
| `s622` | premise (前提) | ✅ | Assume that for each MATH1905, the family MATH1906 satisfies Condition REF343, with corresponding parameters MATH1907. |
| `s623` | continuation (接续) | ✅ | In particular, for MATH1908, MATH1909 is a family in the sense of Theorem REF344. |
| `s624` | premise (前提) | ✅ | Let MATH1910, MATH1911 be such that for all MATH1912, for every field MATH1913, the representation MATH1914 associated to MATH1915 has MATH1916. |
| `s625` | premise (前提) | ✅ | Let MATH1917 be such that for all MATH1918, MATH1919. |
| `s626` | premise (前提) | ✅ | We assume that for each MATH1920, there exists MATH1921 and a constant MATH1922 such that for all MATH1923, for any fixed MATH1924, MATH1925. |

**上下文**：

- `s602` 记号引入（✅）
  > Fix MATH1843 and a transitive subgroup MATH1844.
- `s603` 记号引入（✅）
  > Let MATH1845 be a set of Galois extensions MATH1846 with MATH1847, and let MATH1848 denote the finite subset comprised of those fields with MATH1849.
- `s605` 记号引入（✅）
  > Denote the irreducible representations of MATH1852 by MATH1853, with MATH1854 being the trivial representation.

**带上的目标**：

- unit `KM_condition`（）✅
  - `s588` For each MATH1803 let MATH1804 be a finite (possibly empty) set of cuspidal automorphic representations MATH1805 of MATH1806 such that the following properties hold for MATH1807:
  - `s593` For any MATH1822 there exists a constant MATH1823 such that for all MATH1824 we have the convexity bound MATH1825
- unit `thm_KM_original`（）✅
  - `s599` Let MATH1831 be a family of cuspidal automorphic representations of MATH1832 satisfying Condition REF335.
  - `s600` Let MATH1833 and MATH1834.
  - `s601` Then there exists a constant MATH1835, in particular MATH1836, and a constant MATH1837, depending only on the family parameters, such that for every choice of MATH1838 we have that there exists a constant MATH1839 depending only on MATH1840 such that for all MATH1841, MATH1842.

---

生成：`python3 out/selection-survey/gold_md.py`；数据源 `nlprep/data/selection_gold.jsonl`。
