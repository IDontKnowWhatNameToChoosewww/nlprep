# 公式角色：待人工判定的 65 条

每条读三段：上一句 / 目标句（`<<MATHn>>` 是待判的那条公式）/ 下一句。

| 答案 | 什么时候用 |
|:--|:--|
| `constraint` | 公式是**对某个东西的限制**：范围、隶属、"let/assume/suppose/with/such that/if/for each" 引出的条件 |
| `proposition` | 公式**就是被定义/命名的那个东西**（定义式、集合构造、"write X for …"），或句子在**断言**某事（"note that …"、"so that …"） |
| `unsure` | 三句话没法定 |

填法：把每条的 `introducer` 写成决定性的那两三个词，`answer` 写成上面三者之一。
填完的文件用 `roles.py --merge-answers` 合并（见 `meta.merge_back`）。


## 0708.2512 / df.1.6/item3

**1. MATH278**（机械判定：constraint，构造：for each | ≤）

- 公式：`1\leq w\leq q`
  > Note that the equality MATH273 always holds by definition.
  > We put MATH274 for MATH275 and denote by MATH276 the greatest common divisor of MATH277 for each <<MATH278>>.
  > We define the function MATH279 by MATH280 for MATH281.
- `introducer`：________  `answer`：________


## 0708.2512 / df.1.6/item1

**2. MATH256**（机械判定：proposition，构造：let | =）

- 公式：`\lambda=(\lambda_1,…,\lambda_d)`
  > After reading Sections REF78, REF79, REF80 and REF81, the readers will find that the process in Main Theorem REF82 is natural.
  > Let <<MATH256>> be an element of MATH257.
  > Then
- `introducer`：________  `answer`：________


## 0708.2512 / eq.5.Mprime

**3. MATH1428**（机械判定：constraint，构造：and for | ≤）

- 公式：`2 \leq u \leq l`
  > In the following, we show the equality (REF335) by induction of MATH1425.
  > We put MATH1426 and MATH1427 for <<MATH1428>>.
  > Then by Lemma REF336, we have MATH1429, where we put MATH1430, and MATH1431 denotes the identity matrix of size MATH1432.
- `introducer`：________  `answer`：________


## 0708.2512 / eq.2.2

**4. MATH573**（机械判定：proposition，构造：the form | =）

- 公式：`f(z) = z + \rho(z - \zeta_1)(z - \zeta_2) … (z - \zeta_d)`
  > The following is the key for the proof of the main theorems.
  > Let MATH571 be a polynomial map of degree MATH572 expressed in the form <<MATH573>>, where MATH574 and MATH575 are complex numbers with MATH576.
  > Then for MATH577, the equalities MATH578 hold for MATH579 if and only if the equalities MATH580 hold and MATH581 are mutually distinct.
- `introducer`：________  `answer`：________


## 0708.2512 / mthm.1/item1

**5. MATH159**（机械判定：constraint，构造：number with | ≥）

- 公式：`d \geq 4`
  > We now state the first main theorem in this paper.
  > Let MATH158 be a natural number with <<MATH159>> and suppose MATH160.
  > Then the following statements hold:
- `introducer`：________  `answer`：________


## 1504.04132 / eq:13

**6. MATH305**（机械判定：constraint，构造：where for | ∈）

- 公式：`x \in \mathbb{R}`
  > Therefore, MATH299 where MATH300 is a continuous Fejér kernel, defined for MATH301 by MATH302.
  > Let MATH303 be the Hardy-Littlewood maximal function where MATH304 for <<MATH305>> and MATH306.
  > Since for every MATH307 we have the following pointwise bound MATH308, we immediately conclude that MATH309, where MATH310.
- `introducer`：________  `answer`：________


## 1504.04132 / eq:43

**7. MATH378**（机械判定：proposition，构造：where and | =）

- 公式：`s_2 = \lceil \log_2 \log_2 Q_2 \sqrt{{\lvert {\Lambda} \rvert}}\rceil`
  > Moreover, for every lacunary sequence MATH371 there is a constant MATH372 such that for all MATH373 we have MATH374.
  > Let us define MATH375 and MATH376 where MATH377 and <<MATH378>>.
  > We set MATH379 and split MATH380 into four regions as in REF76.
- `introducer`：________  `answer`：________


## 1504.04132 / eq:51

**8. MATH344**（机械判定：constraint，构造：for each | ∈）

- 公式：`j \in \mathbb{Z}`
  > Hence, it suffices to show that there is a constant MATH335 such that for all MATH336 MATH337 where MATH338 and MATH339.
  > Let MATH340 be a Littlewood-Paley projection MATH341 associated with MATH342 a smooth partition of unity of MATH343 such that for each <<MATH344>> we have MATH345 and MATH346.
  > Then we have MATH347.
- `introducer`：________  `answer`：________


## 1504.04132 / eq:5

**9. MATH236**（机械判定：proposition，构造：us fix | ∈）

- 公式：`i_1 \in \{0, …, s_1\}`
  > Then, by Lemma REF50 we can estimate MATH235.
  > Let us fix <<MATH236>> and MATH237.
  > By Plancherel's theorem and REF51, for any MATH238 and MATH239 we have MATH240.
- `introducer`：________  `answer`：________


## 1504.04132 / eq:52

**10. MATH137**（机械判定：constraint，构造：let | =）

- 公式：`N_1 = 1`
  > We are going to construct a sequence MATH134 such that for all MATH135 MATH136.
  > Let <<MATH137>>.
  > Having chosen MATH138, by REF34, we can find MATH139 so that MATH140.
- `introducer`：________  `answer`：________


## 1607.08880 / definition#74

**11. MATH393**（机械判定：constraint，构造：composition for | ∈）

- 公式：`y\in H_i(V,V_b)`
  > The inclusion of the pairs MATH388 induces a morphism of the homology sequences
  > Let us define for each MATH390 the endomorphism MATH391 as the composition MATH392 for <<MATH393>>.
  > In particular, MATH394 on MATH395.
- `introducer`：________  `answer`：________


## 1607.08880 / proof#78/item2

**12. MATH431**（机械判定：proposition，构造：let | ⊂）

- 公式：`\Delta \subset {\mathbb P} ^1`
  > By an easy diagram chasing one sees that if MATH429 is injective, then so is MATH430.
  > Let <<MATH431>> be the closed disc containing MATH432 and bounded by the loop MATH433.
  > Let MATH434 be its interior.
- `introducer`：________  `answer`：________


## 1607.08880 / prose#61

**13. MATH279**（机械判定：constraint，构造：let | ∈）

- 公式：`b \in {\mathbb C}`
  > Let MATH276 be a smooth complex algebraic variety of dimension MATH277 with a proper morphism MATH278.
  > Let <<MATH279>> be a regular value of MATH280.
  > In this section we construct the monodromy action on the relative homology MATH281, which by duality will induce the desired action on MATH282.
- `introducer`：________  `answer`：________


## 1607.08880 / prose#22

**14. MATH74**（机械判定：proposition，构造：denote by | =）

- 公式：`n=\dim Y=\dim Z`
  > Assume that we are given a Landau-Ginzburg model MATH72 with a tame compactification MATH73 as above.
  > We denote by <<MATH74>> the (complex) dimension of MATH75 and MATH76.
  > Choose a point MATH77 which is near MATH78 and such that the fiber MATH79 is smooth.
- `introducer`：________  `answer`：________


## 1607.08880 / theorem:main/item1

**15. MATH255**（机械判定：constraint，构造：curve for | =）

- 公式：`d=0`
  > The next theorem summarizes the main results of our paper.
  > Let MATH251 be an elliptic surface with the reduced infinite fiber MATH252 which is a wheel of MATH253 rational curves for MATH254 or is a smooth elliptic curve for <<MATH255>>.
  > We assume that MATH256 has a section.
- `introducer`：________  `answer`：________


## 1708.05648 / IterationG

**16. MATH626**（机械判定：constraint，构造：suppose | ∈）

- 公式：`u\in H^1(B_r(x_0),N)`
  > First we generalize Lemma REF157.
  > Suppose <<MATH626>> satisfies equation (REF158) with MATH627.
  > Then there exists a constant MATH628 such that the following holds:
- `introducer`：________  `answer`：________


## 1708.05648 / IterationS

**17. MATH335**（机械判定：proposition，构造：equation with | ≤）

- 公式：`r^{2-n} \int_{B_{r}(x_0)}F'(|\nabla u|^2)|\nabla u|^2\leq \epsilon`
  > There exists a constant MATH330 depending on MATH331, MATH332 and MATH333 such that the following holds.
  > Suppose MATH334 satisfies equation (REF108) with <<MATH335>>.
  > Then MATH336 for any MATH337.
- `introducer`：________  `answer`：________


## 1708.05648 / L2-approximation

**18. MATH987**（机械判定：constraint，构造：ball with | ∈）

- 公式：`x \in B_{1}(0)`
  > Let MATH985 satisfies (REF248).
  > Let MATH986 be a ball with <<MATH987>> and MATH988.
  > For every MATH989 there exists a constant MATH990 such that if MATH991 is MATH992-symmetric but not MATH993-symmetric then MATH994, where MATH995 is a non-negative finite measure on MATH996 and MATH997.
- `introducer`：________  `answer`：________


## 1708.05648 / Jensen/item1

**19. MATH196**（机械判定：proposition，构造：function with | ≥）

- 公式：`g'(x)\geq 0`
  > Before we state our main monotonicity theorem we prove the following lemma which is crucial ingredients in the proof of this theorem.
  > Let MATH195 be a positive function with <<MATH196>> for all MATH197.
  > Then
- `introducer`：________  `answer`：________


## 1708.05648 / compactness

**20. MATH820**（机械判定：constraint，构造：let | ∈）

- 公式：`u_i\in H_\Lambda`
  > For the sake of completeness we mention the steps of the proof as each step is an interesting result on its own.
  > Let <<MATH820>> be minimizing F-harmonic maps.
  > Then MATH821 converges strongly in MATH822 to a map MATH823 which is again minimizing F-harmonic map.
- `introducer`：________  `answer`：________


## 1802.02089 / def: order V

**21. MATH103**（机械判定：constraint，构造：and let | ∈）

- 公式：`x_0 \in Z(u)`
  > We define the regular part MATH96 and the singular part MATH97 by MATH98; MATH99 is in fact locally a MATH100 MATH101-dimensional hypersurface by the implicit function theorem.
  > Let MATH102 be a solution to REF45, and let <<MATH103>>.
  > The vanishing order of MATH104 in MATH105 is defined as the number MATH106 with the property that MATH107.
- `introducer`：________  `answer`：________


## 1802.02089 / d-dim

**22. MATH1287**（机械判定：proposition，构造：contradiction that | =）

- 公式：`d=N-1`
  > Moreover, there exists a MATH1274-dimensional linear subspace MATH1275, and a MATH1276-homogeneous solution MATH1277 to MATH1278 (for some MATH1279 and MATH1280) such that MATH1281, and MATH1282; identity REF333 means that MATH1283 is MATH1284-homogeneous with respect to all the points in MATH1285, and hence, up to a rotation, it depends only on MATH1286 variables.
  > Let us suppose by contradiction that <<MATH1287>>.
  > Then, without loss of generality, we can suppose that MATH1288 for a function MATH1289 with MATH1290.
- `introducer`：________  `answer`：________


## 1802.02089 / lem 2

**23. MATH906**（机械判定：constraint，构造：let | ∈）

- 公式：`v \in H^1(B_1(x_0))`
  > We start with a few auxiliary statements.
  > Let <<MATH906>> be a solution to REF253 with MATH907 and MATH908, for some MATH909.
  > Suppose that there exist MATH910 and MATH911 such that MATH912.
- `introducer`：________  `answer`：________


## 1802.02089 / eq phi contr

**24. MATH1321**（机械判定：proposition，构造：there exists | ∈）

- 公式：`p =(\cos{\bar \theta}, \sin{\bar \theta})\in S_1 \cap \Sigma(v)`
  > If MATH1316 is a non-trivial global MATH1317-homogeneous solution to REF337 in MATH1318 for some MATH1319, then MATH1320.
  > Suppose by contradiction that there exists <<MATH1321>>.
  > Up to a rotation, we can suppose that MATH1322.
- `introducer`：________  `answer`：________


## 1802.02089 / lem 3/item1

**25. MATH922**（机械判定：constraint，构造：let | ∈）

- 公式：`v \in H^1(B_1(x_0))`
  > As a consequence, recalling definition REF254 of MATH921, we obtain the desired result.
  > Let <<MATH922>> be a solution to REF255 with MATH923 and MATH924, for some MATH925.
  > Suppose that, for some MATH926 and MATH927, there holds:
- `introducer`：________  `answer`：________


## 1808.01468 / c:str2/item1

**26. MATH2144**（机械判定：constraint，构造：let | ∈）

- 公式：`y \in W_{\mathrm{af}}`
  > Also, it follows from Lemma REF367 and Lemma REF368(3) that
  > Let <<MATH2144>> be such that MATH2145.
  > [1.] If MATH2146, then MATH2147.
- `introducer`：________  `answer`：________


## 1808.01468 / c:str3

**27. MATH2179**（机械判定：proposition，构造：assume that | =）

- 公式：`\mathbb{B}^{\frac{\infty}{2}}_{\succeq v}(\mu) \cap \mathsf{S} = \mathsf{S}`
  > Hence we obtain MATH2178, as desired.
  > Assume that <<MATH2179>>{;} note that MATH2180 by REF375 and REF376.
  > If MATH2181, then MATH2182, and hence MATH2183.
- `introducer`：________  `answer`：________


## 1808.01468 / cor:maxs

**28. MATH982**（机械判定：constraint，构造：let | ∈）

- 公式：`y \in W_{\mathrm{af}}`
  > Then, MATH980 and MATH981.
  > Let <<MATH982>> and MATH983 be such that MATH984.
  > Write MATH985 as MATH986 for some MATH987 and MATH988.
- `introducer`：________  `answer`：________


## 1808.01468 / c:str4

**29. MATH2207**（机械判定：proposition，构造：assume that | =）

- 公式：`\mathbb{B}^{\frac{\infty}{2}}_{\succeq v}(\mu) \cap \mathsf{S} = \mathsf{S}`
  > From REF382, REF383, and REF384, we conclude that MATH2206, as desired.
  > Assume that <<MATH2207>>.
  > If MATH2208, then MATH2209 is identical to MATH2210 or MATH2211.
- `introducer`：________  `answer`：________


## 1808.01468 / cor:mins

**30. MATH916**（机械判定：constraint，构造：let | ∈）

- 公式：`y \in W_{\mathrm{af}}`
  > This completes the proof of the proposition.
  > Let <<MATH916>> and MATH917 be such that MATH918.
  > We write MATH919 as MATH920 with MATH921 and MATH922.
- `introducer`：________  `answer`：________


## 1901.04848 / Lem:alternative sequence is equivalent for stable E

**31. MATH5182**（机械判定：constraint，构造：in for | ∈）

- 公式：`Z\in\mathop{\mathrm{Hilb}}\nolimits^2(X)`
  > We show that the converse holds as well if MATH5179 is stable.
  > Let MATH5180 be a stable sheaf fitting into a short exact sequence as in REF676, MATH5181 for <<MATH5182>>.
  > Then MATH5183 fits into a short exact sequence as in REF677.
- `introducer`：________  `answer`：________


## 1901.04848 / Cor:Picard/item1

**32. MATH169**（机械判定：proposition，构造：vector with | ≥）

- 公式：`\mathbf{v}^2 \geq 3`
  > Then using REF23, we obtain the following result.
  > Let MATH168 be a primitive Mukai vector with <<MATH169>> and MATH170 a generic stability condition with respect to MATH171.
  > If either
- `introducer`：________  `answer`：________


## 1901.04848 / PropDef: minimal vectors

**33. MATH1366**（机械判定：constraint，构造：let | ⊂）

- 公式：`G_{\mathcal H}\subset\mathop{\mathrm{Aut}}\nolimits(\mathcal H)`
  > Such a Mukai vector is called minimal in its MATH1365-orbit, or simply minimal for short, because of the following definition.
  > Let <<MATH1366>> be the group generated by spherical and exceptional reflections associated to effective spherical and exceptional classes in MATH1367.
  > For a given positive class MATH1368, the MATH1369-orbit of MATH1370 contains a unique class MATH1371 such that MATH1372 for all effective spherical and exceptional classes MATH1373.
- `introducer`：________  `answer`：________


## 1901.04848 / Ex:ConfusingSmallContraction

**34. MATH3659**（机械判定：proposition，构造：suppose that | =）

- 公式：`\langle\mathbf{v},\mathbf{w}\rangle=0`
  > An important example arises in the context of REF487.
  > Suppose that <<MATH3659>> for the effective exceptional class MATH3660 in the isotropic lattice MATH3661.
  > Then we have seen that if MATH3662 for all primitive isotropic MATH3663, then MATH3664 is a divisor that does not get contracted.
- `introducer`：________  `answer`：________


## 1901.04848 / definition#41/item1

**35. MATH299**（机械判定：constraint，构造：let | =）

- 公式：`Y=X`
  > Similarly, for the Enriques surface MATH296, we define MATH297, where MATH298.
  > Let <<MATH299>> or MATH300.
  > [1.] We denote by MATH301, the Mukai vector MATH302.
- `introducer`：________  `answer`：________


## 1912.05938 / eqn:properlydiscontinuous

**36. MATH2074**（机械判定：constraint，构造：let | ⊂）

- 公式：`V\subset\operatorname{\operatorname{Quad}}^\pm(\mathbb{S},\mathbb{M})`
  > Then since MATH2069 acts properly discontinuously on MATH2070, we can find a neighborhood MATH2071 such that for MATH2072, we have MATH2073.
  > Let <<MATH2074>> be the set of signed differentials defined on Riemann surfaces in MATH2075.
  > There is a local system of sets over MATH2076 parametrizing choices of marking for the points of MATH2077.
- `introducer`：________  `answer`：________


## 1912.05938 / proof#346

**37. MATH1540**（机械判定：proposition，构造：us write | =）

- 公式：`r=\mathbb{R}_{>0}\cdot e^{i\theta}`
  > For each non-active ray MATH1535 and each class MATH1536, we have MATH1537 as MATH1538 in MATH1539.
  > Let us write <<MATH1540>> for some phase MATH1541.
  > Using the Gauss-Manin connection, we can identify MATH1542 with the lattice MATH1543.
- `introducer`：________  `answer`：________


## 1912.05938 / proof#257

**38. MATH1167**（机械判定：constraint，构造：let | =）

- 公式：`B=\mathcal{T}(g,d)`
  > Assume first that if MATH1165 then MATH1166.
  > Let <<MATH1167>> denote the Teichmüller space parametrizing marked Riemann surfaces of genus MATH1168 with MATH1169 marked points.
  > There is a universal curve MATH1170 with MATH1171 disjoint sections MATH1172.
- `introducer`：________  `answer`：________


## 1912.05938 / proof#464

**39. MATH2107**（机械判定：proposition，构造：denote by | ⊂）

- 公式：`B_0\subset\mathscr{Q}^\pm(\mathbb{S},\mathbb{M})`
  > Then there is an isomorphism of complex manifolds MATH2104 which is equivariant with respect to the actions of MATH2105 and MATH2106.
  > Let us denote by <<MATH2107>> the set consisting of all complete, saddle-free differentials.
  > Choose a basepoint MATH2108 in this set.
- `introducer`：________  `answer`：________


## 1912.05938 / prose#246

**40. MATH1124**（机械判定：constraint，构造：sections for | =）

- 公式：`i=1,…,d`
  > Let us assume that MATH1121 is proper so that the fibers MATH1122 are compact.
  > Choose disjoint holomorphic sections MATH1123 for <<MATH1124>> so that each Riemann surface MATH1125 has MATH1126 marked points MATH1127.
  > Let us also choose MATH1128 positive integers MATH1129 and consider the effective divisor
- `introducer`：________  `answer`：________


## 2006.04872 / prose#310

**41. MATH1184**（机械判定：constraint，构造：and let | ∈）

- 公式：`r_i\in {\mathbb N}`
  > This identity lifts to an identity on MATH1178 with grades MATH1179 where the grades MATH1180 are computed as follows.
  > Let MATH1181 be the image of boundary component MATH1182 by MATH1183 and let <<MATH1184>> be the degree of ramification.
  > Then MATH1185.
- `introducer`：________  `answer`：________


## 2006.04872 / prose#167

**42. MATH721**（机械判定：proposition，构造：we set | =）

- 公式：`\Lambda_{\epsilon}=\cup_{\rho \in \Lambda} \Lambda_{\rho, \epsilon}`
  > We consider the set of geodesic rays based in MATH715 whose initial point is a distance less than MATH716 from MATH717 along MATH718 which have a lift asymptotic to MATH719 (see Figure REF34).
  > We denote this set of geodesic rays by MATH720 and we set <<MATH721>>.
  > While the geodesic rays in the set MATH722 do not necessarily stay in MATH723 they do stay within a distance MATH724 of MATH725.
- `introducer`：________  `answer`：________


## 2006.04872 / theorem#32

**43. MATH115**（机械判定：constraint，构造：and let | ≤）

- 公式：`k\leq l \leq m`
  > As an example of these, we get the following identity for thrice punctured spheres.
  > Let MATH114 be the thrice punctured sphere and let <<MATH115>> be positive integers so that MATH116.
  > Then MATH117.
- `introducer`：________  `answer`：________


## 2006.04872 / prose#179

**44. MATH840**（机械判定：proposition，构造：let | ∈）

- 公式：`Q_\mu \in \mathcal P_{\vec{k}}(X)`
  > Consider MATH835, a MATH836-prime orthogeodesic between MATH837 and MATH838, boundary elements of MATH839.
  > Let <<MATH840>> be the immersed pair of pants associated to MATH841.
  > To each MATH842, we associate an orthoray MATH843.
- `introducer`：________  `answer`：________


## 2006.04872 / thm:klm

**45. MATH1097**（机械判定：constraint，构造：and let | ≤）

- 公式：`k\leq l \leq m`
  > In the case where the surface is homeomorphic to a pair of pants, and the boundary curves are all cusps, we get the following identity (the k-l-m identity):
  > Let MATH1096 be the thrice punctured sphere and let <<MATH1097>> be positive integers so that MATH1098.
  > Then MATH1099.
- `introducer`：________  `answer`：________


## 2011.07716 / eqn:globalsectionpq

**46. MATH678**（机械判定：constraint，构造：suppose | ∈）

- 公式：`P\in\mathbb P(\overline{K})`
  > It is equivalent to show MATH676 separates tangent vectors away from isotropy since the quotient map MATH677 is an isomorphism on tangent spaces away from isotropy.
  > Suppose <<MATH678>> has trivial isotropy group and MATH679.
  > Choose a hyperplane MATH680 passing through MATH681, disjoint from MATH682, and not tangent to MATH683.
- `introducer`：________  `answer`：________


## 2011.07716 / eqn:affinecoordsofunit

**47. MATH781**（机械判定：proposition，构造：of heights | =）

- 公式：`h(\phi(L,x)) = |G|\log H(u) + O(1)`
  > We will use the Weil height MATH772 on MATH773 associated to MATH774 for which MATH775 is MATH776 where MATH777 is the local degree of MATH778 at MATH779.
  > (We call this the standard metric on MATH780.) By the theory of heights, <<MATH781>> for a bounded function MATH782.
  > Let MATH783 be the local degree of MATH784 at any of its infinite places.
- `introducer`：________  `answer`：________


## 2011.07716 / eqn:propclaim

**48. MATH1042**（机械判定：constraint，构造：let for | ≤）

- 公式：`1 \leq i \leq m`
  > Let MATH1039 denote the set of global sections of MATH1040 arising in this way.
  > Let MATH1041 for <<MATH1042>>.
  > First note that MATH1043 and thus MATH1044.
- `introducer`：________  `answer`：________


## 2011.07716 / prop:fiber

**49. MATH285**（机械判定：proposition，构造：let | ∈）

- 公式：`(S,x)\in \mathcal X (R)`
  > For MATH279-torsors MATH280 obtained by pulling back MATH281 along an MATH282-point MATH283 of MATH284, the next proposition gives a formula for such a section after a suitable base change.
  > Let <<MATH285>>.
  > Let MATH286 be an MATH287-algebra and suppose there is an MATH288-algebra homomorphism MATH289.
- `introducer`：________  `answer`：________


## 2011.07716 / prose#13

**50. MATH61**（机械判定：constraint，构造：suppose | =）

- 公式：`L = K`
  > The formula REF4 indicates that rational points of MATH60 corresponding to self-dual elements are of particular interest.
  > Suppose <<MATH61>> for simplicity, and let MATH62 be any self-dual element.
  > The first indication is that
- `introducer`：________  `answer`：________


## 2105.02998 / lem: fullgeommon

**51. MATH290**（机械判定：constraint，构造：let | ⊂）

- 公式：`E\subset\mathcal{A}_g[r]^{\operatorname{ord}}`
  > By increasing MATH286 if necessary, we pick finitely many points MATH287 whose Frobenius-images contain every conjugacy class in MATH288, and we set MATH289.
  > Let <<MATH290>> be an irreducible curve defined over MATH291 whose smooth locus contains MATH292.
  > Then the geometric fundamental group of MATH293 surjects onto MATH294.
- `introducer`：________  `answer`：________


## 2105.02998 / proof#115

**52. MATH1045**（机械判定：proposition，构造：let | ⊂）

- 公式：`\mathcal{A}_g[r][\tau] \subset \mathcal{A}_g[r] \times \mathcal{A}_g[r]`
  > Then, for any proper curve MATH1043 we have MATH1044.
  > Let <<MATH1045>> denote graph of MATH1046, and let MATH1047 denote the two projections restricted to MATH1048.
  > It suffices to prove that MATH1049 is isomorphic to MATH1050.
- `introducer`：________  `answer`：________


## 2105.02998 / lemma:hypersymmetric

**53. MATH654**（机械判定：constraint，构造：let | ∈）

- 公式：`x\in \mathcal{A}_g[r](\mathbb{F}_q)`
  > We say that MATH652 is a hypersymmetric point if MATH653 is a hypersymmetric abelian variety.
  > Let <<MATH654>> be ordinary and hypersymmetric, and let MATH655 be a MATH656-power Hecke operator.
  > Then, MATH657.
- `introducer`：________  `answer`：________


## 2105.02998 / proof#118

**54. MATH1077**（机械判定：proposition，构造：and consider | =）

- 公式：`B = \operatorname{Res}_{C/\mathbb{P}^1}(A)`
  > There exists a constant MATH1067 such that for any positive integer MATH1068, there exists a number field MATH1069 which is Galois and has degree MATH1070, and a primitive point MATH1071 such that the monodromy of MATH1072 has index bounded by MATH1073 in MATH1074.
  > Let MATH1075 denote a finite map of degree MATH1076, and consider <<MATH1077>>, which is an abelian scheme over an open subset MATH1078 of dimension MATH1079.
  > Work of Zywina REF70 implies that for any number field MATH1080, there exists a constant MATH1081 such that for a density 1 set of points MATH1082, the monodromy of MATH1083 has index bounded by MATH1084 in the monodromy of MATH1085.
- `introducer`：________  `answer`：________


## 2105.02998 / mainnumberfield

**55. MATH1127**（机械判定：constraint，构造：let | ⊊）

- 公式：`V\subsetneq \mathcal{A}_g[r]`
  > The lemma follows by taking MATH1125 and MATH1126.
  > Let <<MATH1127>> denote a closed subvariety over MATH1128.
  > Then, there exists an abelian variety over a number field which is not isogenous to any point of MATH1129.
- `introducer`：________  `answer`：________


## 2111.12660 / defn:comp_Q/item1

**56. MATH1069**（机械判定：constraint，构造：an integer | ≥）

- 公式：`r \geq 2`
  > Take MATH1063, MATH1064, MATH1065, and MATH1066 as above.
  > Choose a real monic polynomial MATH1067 of degree MATH1068 and an integer <<MATH1069>>.
  > We then define a complementary polynomial to MATH1070 of degree MATH1071 as follows.
- `introducer`：________  `answer`：________


## 2111.12660 / eq:intlogt

**57. MATH1779**（机械判定：proposition，构造：such that | ∈）

- 公式：`\frac{F(x)}{\log|x|} > \frac{2(c_1 - c_0)}{\log \kappa} <TXT1> x \in \Sigma \backslash [-M, M]`
  > We also take MATH1777.
  > Choose MATH1778 such that <<MATH1779>>.
  > We claim that MATH1780 satisfies the conditions of the proposition.
- `introducer`：________  `answer`：________


## 2111.12660 / eq:Holder_spaced

**58. MATH437**（机械判定：constraint，构造：for with | =）

- 公式：`C = C_0`
  > Choose MATH430 so MATH431 is MATH432-Hölder.
  > Choose MATH433 so that MATH434 is contained in MATH435 and so that REF74 holds for MATH436 with <<MATH437>>.
  > From this condition, we find that MATH438 for MATH439.
- `introducer`：________  `answer`：________


## 2111.12660 / eq:mu_winner

**59. MATH2068**（机械判定：proposition，构造：choose | >）

- 公式：`\epsilon > 0`
  > By considering MATH2066, we see that MATH2067 must be positive.
  > Choose <<MATH2068>>, take MATH2069 to be the restriction of MATH2070 to MATH2071, and take MATH2072.
  > We consider the sweetened measures MATH2073 defined with respect to MATH2074 and MATH2075, and we define MATH2076 from this measure as in Definition REF352.
- `introducer`：________  `answer`：________


## 2111.12660 / eq:RGk

**60. MATH720**（机械判定：constraint，构造：choose | >）

- 公式：`C_0 > 0`
  > Then MATH719.
  > Choose <<MATH720>> so Lemma REF122 and Theorem REF123 hold for MATH721 with MATH722, and so MATH723 lies in MATH724.
  > If MATH725 is MATH726, then MATH727 and the Lemma is immediate from Proposition REF124.
- `introducer`：________  `answer`：________


## 2206.12386 / theorem main existence part i implies

**61. MATH831**（机械判定：constraint，构造：let | ≥）

- 公式：`n\geq 2`
  > Recall that MATH830 was defined in REF197.
  > Let <<MATH831>>, MATH832, and let MATH833 be a bounded open set with MATH834-boundary in MATH835.
  > Then: { (i):} for every MATH836, MATH837; { (ii):} there is a minimizer MATH838 of MATH839; { (iii):} if MATH840 is a minimizer of MATH841 with MATH842, then MATH843, MATH844, and there exists MATH845 such that MATH846
- `introducer`：________  `answer`：________


## 2206.12386 / lemma boundary concentration

**62. MATH689**（机械判定：proposition，构造：and let | =）

- 公式：`\hat{g}=\hat{f}^{-1}`
  > Fix MATH681, MATH682, MATH683, MATH684.
  > Let MATH685 be an open set with MATH686-boundary, MATH687, and let MATH688, <<MATH689>>, MATH690 and MATH691 be determined as in Remark REF136 starting from MATH692 and MATH693.
  > Then the following statements hold: { (i):} If MATH694, MATH695, MATH696, MATH697, and MATH698 is a cut-off function between MATH699 and MATH700 with MATH701, then MATH702, satisfies MATH703.
- `introducer`：________  `answer`：________


## 2206.12386 / theorem main rigidity

**63. MATH184**（机械判定：constraint，构造：let | ≥）

- 公式：`n\geq 2`
  > (We notice for future use an important consequence of REF32, namely, we have MATH181; indeed, by REF33, MATH182 admits minimizers for every MATH183.) With these premises, we now state our main results concerning Question 2.
  > Let <<MATH184>>, MATH185, MATH186 an open, bounded, connected set with MATH187-boundary in MATH188, and assume that { one} of the following two conditions holds: { (i):} there is MATH189 such that MATH190 for every MATH191; or { (ii):} MATH192, the boundary of MATH193 is of class MATH194, and there is MATH195 such that MATH196.
  > Then, MATH197 is a ball.
- `introducer`：________  `answer`：________


## 2206.12386 / lemma lions

**64. MATH288**（机械判定：proposition，构造：and let | ⊂）

- 公式：`\Omega\subset\mathbb{R}^n`
  > The following lemma is a version of Lions' celebrated concentration-compactness lemma and provides a natural starting point to study minimizing sequences of MATH285.
  > Let MATH286, MATH287, and let <<MATH288>> be open and bounded with MATH289-boundary.
  > If MATH290 is a sequence in MATH291, MATH292 is bounded in MATH293 and MATH294 as distributions in MATH295, then the Radon measures on MATH296 defined by MATH297, have subsequential weak-star limits MATH298, MATH299 and MATH300 which satisfy MATH301, where MATH302 is at most countable set, MATH303 and MATH304 for every MATH305, MATH306 only if MATH307, and MATH308.
- `introducer`：________  `answer`：________


## 2206.12386 / prose#2

**65. MATH18**（机械判定：proposition，构造：we call | =）

- 公式：`\int_{\Omega}|u|^{p^{\star}}=1`
  > Given an integer MATH13 and MATH14, these problems are defined as MATH15, and their minimizers, whenever they exist, satisfy the Euler-Lagrange equation MATH16, for suitable Lagrange multipliers MATH17.
  > We call <<MATH18>> and MATH19 the "volume" and "trace" constraints of MATH20.
  > The critical Sobolev exponents associated to MATH21 and MATH22, MATH23 and MATH24, are defined by
- `introducer`：________  `answer`：________

