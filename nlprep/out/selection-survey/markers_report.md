# 保留关键词表：在 100 篇里的出现次数

表在 `nlprep/data/selection_markers.json`；计数是 100 篇样本里的句子数。

| 关键词 | 类别 | 位置 | 含义 | 出现 | 例句 |
|:--|:--|:--|:--|--:|:--|
| `^let\b` | premise | initial | 引入对象/假设 | 3453 | Let MATH122 be a natural number with MATH123 and suppose that a polynomial map MATH124 has no multiple fixed point. / Let MATH158 be a natural number with MATH159 and suppose MATH160. |
| `^assume\b` | premise | initial | 假设 | 385 | Assume that MATH873 is a submanifold with a MATH874-structure MATH875, such that the first coordinate MATH876 has the na / Assume that MATH34 is an MATH35-divisor such that MATH36 is nef MATH37 and MATH38 is nef and big MATH39. |
| `^suppose\b` | premise | initial | 假设 | 496 | Suppose oppositely the equalities (REF175) and the mutual distinctness of MATH591. / Suppose that an element MATH1250 is maximal. |
| `^fix\b` | premise | initial | 固定一个对象 | 135 | Fix an ample Cartier divisor MATH581 and let MATH582 be as in the statement of the proposition. / Fix a closed point MATH669. |
| `^choose\b` | premise | initial | 选取 | 94 | Choose a surface MATH1536 containing MATH1537 such that MATH1538 is surjective. / Choose MATH2584. |
| `^take\b` | premise | initial | 取一个对象 | 109 | Take a resolution MATH1470. / Take the Stein factorization MATH2272 of MATH2273 with MATH2274 birational and MATH2275 finite. |
| `^then\b` | conclusion | initial | 结论（或引导，视后文条目） | 2527 | Then we have MATH125. / Then the following statements hold: |
| `^hence\b` | conclusion | initial | 推论 | 611 | Hence by the equality (REF104), we have MATH400, which implies MATH401. / Hence by (REF110), we have MATH444. |
| `^therefore\b` | conclusion | initial | 推论 | 607 | Therefore by (REF117) we have MATH495. / Therefore the invertibility of the square matrix in the left hand side of the equality (REF179) implies MATH597 for MATH |
| `^thus\b` | conclusion | initial | 推论 | 645 | Thus the necessary condition of (REF186) is verified. / Thus the set MATH716 is empty. |
| `^consequently\b` | conclusion | initial | 推论 | 58 | Consequently we have shown that for MATH270 we also have MATH271. / Consequently MATH642 contains all objects of MATH643, by compact-rigid generation. |
| `^it follows\b` | conclusion | initial | 由前文推出 | 300 | It follows that MATH298. / It follows that the sum of MATH1774 over any cycle is zero and therefore that MATH1775 can be written the gradient of a  |
| `^we conclude\b` | conclusion | initial | 结论 | 54 | We conclude by showing the MATH279 are precompact. / We conclude after reading off the base case MATH814 from the beginning of this section. |
| `^as a consequence\b` | conclusion | initial | 推论 | 21 | As a consequence, we see that the MATH4212-representation MATH4213 can be written in terms of the transfer to MATH4214 o / As a consequence, the function MATH397 is one-to-one in pre-image of MATH398, and this pre-image equals MATH399. |
| `^moreover\b` | continuation | initial | 附加结论 | 607 | Moreover for MATH38 or MATH39, she found all MATH40 whose inverse image of MATH41 is empty. / Moreover if MATH44 is finite, then MATH45 always holds. |
| `^further\b` | continuation | initial | 附加结论 | 19 | Further, for such a point, MATH391. / Further, we have a natural isomorphism MATH398, and we know, by the assumptions on MATH399, that MATH400. |
| `^furthermore\b` | continuation | initial | 附加结论 | 138 | Furthermore we put MATH1579 for MATH1580 and MATH1581. / Furthermore, from the proof of REF66, it is clear that MATH477 can be chosen so that the restriction of MATH478 to MATH4 |
| `^in addition\b` | continuation | initial | 附加结论 | 68 | In addition, over MATH1907 the divisor MATH1908 is effective and its support is the reduced exceptional divisor of MATH1 / In addition, each MATH92 can only appear as a subrepresentation in at most one discrete series representation in each L- |
| `^in particular\b` | continuation | initial | 特例 | 541 | In particular, for fixed MATH287, there are only finitely many possibilities for MATH288. / In particular, any circle in the plane is either enclosed by some circle of MATH303 or strictly encloses some circle of  |
| `^also\b` | continuation | initial | 附加结论 | 108 | Also for MATH241, given MATH242 we get a factorisation MATH243. / Also MATH337 is exact, so we get the right exact sequence REF177 The first arrow is zero and REF178 by the previous coro |
| `^more generally\b` | continuation | initial | 推广 | 10 | More generally, if we know that for all quadratic fields MATH427 we have MATH428 for a certain exponent MATH429, then MA / More generally, we say MATH67 has Morse index MATH68, denoted MATH69, if MATH70, where the maximum is taken over all sub |
| `^similarly\b` | continuation | initial | 同理 | 125 | Similarly we have MATH420 with MATH421, MATH422 with MATH423 and MATH424 with MATH425. / Similarly MATH474, MATH475, MATH476, MATH477 and MATH478 are of the form MATH479 respectively for MATH480 and MATH481. |
| `^then[:.]?$` | leadin | whole | 引导后面的条目 | 31 | Then / Then |
| `^then (one of )?the following\b.*:$` | leadin | whole | 引导后面的条目 | 43 | Then the following statements hold: / Then the following statements hold true: |
| `\bwe say\b` | definition | any | 定义标记（定义类命题里） | 327 | When this holds, we say that the matrix MATH19 is integer superharmonic, and we call MATH20 an integer superharmonic rep / In an abuse of terminology, we say that tiles MATH858 and MATH859 intersect if MATH860, and overlap if MATH861. |
| `\bis called\b` | definition | any | 命名 | 272 | A germ MATH337 of an embedding of the core into MATH338, is called collared embedding if for some MATH339 and MATH340 a  / A simplicial complex MATH368 is called MATH369 MATH370 of dimension MATH371 and it is denoted by MATH372 if it is MATH37 |
| `\bis said to be\b` | definition | any | 定义标记 | 74 | A weak lc model or log minimal model MATH283 is said to be good if MATH284 is semi-ample MATH285. / Here, an action of MATH4887 on a MATH4888-vector space is said to be of type MATH4889 if the vector space decomposes as  |
| `^throughout\b` | convention | initial | 约定 | 18 | Throughout the proof we assume that MATH3977 is smaller than a sufficiently small constant depending only on MATH3978, f / Throughout this proof MATH355 and MATH356 denote the numbers defined in Lemma REF128. |
| `^henceforth\b` | convention | initial | 约定 | 0 |  |
| `^from now on\b` | convention | initial | 约定 | 7 | From now on we assume MATH596 is not big. / From now on let's work in the coordinate chart induced on MATH579 by MATH580. |
| `^unless otherwise\b` | convention | initial | 约定 | 0 |  |
| `^let\b` | context | initial | 上下文候选：引入符号 | 4986 | Let MATH15 be the family of affine conjugacy classes of polynomial maps of one complex variable with degree MATH16, and  / Let MATH122 be a natural number with MATH123 and suppose that a polynomial map MATH124 has no multiple fixed point. |
| `^we denote\b` | context | initial | 上下文候选：记号 | 193 | We denote by MATH270 the collection of maximal elements of MATH271 with respect to the inclusion relations, i.e., MATH27 / We denote by MATH364 the fixed-point multiplicity of MATH365 at MATH366. |
| `^we write\b` | context | initial | 上下文候选：记号 | 90 | We write MATH326 for the Ford circle associated to the reduced fraction MATH327. / We write MATH758 and compute MATH759, using the induction hypotheses and the linear Soddy relation. |
| `^we define\b` | context | initial | 上下文候选：定义 | 174 | We define the function MATH279 by MATH280 for MATH281. / We define the subgroup MATH516 of MATH517 acting on MATH518, and show the existence of the bijection MATH519 in Proposit |
| `^fix\b` | context | initial | 上下文候选：固定对象 | 229 | Fix once for all a coordinate patch near the boundary MATH517, which is disjoint from the embedding MATH518 that we used / Fix an ample Cartier divisor MATH581 and let MATH582 be as in the statement of the proposition. |
| `\bwe say\b` | context | any | 上下文候选：定义 | 327 | When this holds, we say that the matrix MATH19 is integer superharmonic, and we call MATH20 an integer superharmonic rep / In an abuse of terminology, we say that tiles MATH858 and MATH859 intersect if MATH860, and overlap if MATH861. |

## 按类别

| 类别 | 出现次数 |
|:--|--:|
| premise | 4672 |
| conclusion | 4823 |
| continuation | 1616 |
| leadin | 74 |
| definition | 673 |
| convention | 25 |
| context | 5999 |
