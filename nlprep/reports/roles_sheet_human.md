# 公式角色：待人工判定的 60 条

每条读三段：上一句 / 目标句（`<<MATHn>>` 是待判的那条公式）/ 下一句。

| 答案 | 什么时候用 |
|:--|:--|
| `constraint` | 公式是**对某个东西的限制**：范围、隶属、"let/assume/suppose/with/such that/if/for each" 引出的条件 |
| `proposition` | 公式**就是被定义/命名的那个东西**（定义式、集合构造、"write X for …"），或句子在**断言**某事（"note that …"、"so that …"） |
| `unsure` | 三句话没法定 |

填法：把每条的 `introducer` 写成决定性的那两三个词，`answer` 写成上面三者之一。
填完的文件用 `roles.py --merge-answers` 合并（见文件 `meta.merge_back`）。


## 0708.2512 / df.1.6/item3

**1. MATH276**（机械判定：constraint，构造：for each | ≤）
- 公式：`1\leq w\leq q`
  > Note that the equality MATH271 always holds by definition.
  > We put MATH272 for MATH273 and denote by MATH274 the greatest common divisor of MATH275 for each <<MATH276>>.
  > We define the function MATH277 by MATH278 for MATH279.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 0708.2512 / pr.1.2

**2. MATH123**（机械判定：constraint，构造：number with | ≥）
- 公式：`d \geq 2`
  > Note that a fixed point MATH120 is multiple if and only if MATH121.
  > Let MATH122 be a natural number with <<MATH123>> and suppose that a polynomial map MATH124 has no multiple fixed point.
  > Then we have MATH125.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 0708.2512 / prose#133

**3. MATH787**（机械判定：constraint，构造：in with | =）
- 公式：`\dim C =k`
  > Next we state the relation among the intersection multiplicities defined above.
  > Let MATH785 be algebraic varieties in MATH786 with <<MATH787>> and MATH788, and MATH789 the irreducible components of MATH790.
  > Suppose that the equality MATH791 holds for any MATH792.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 0708.2512 / prose#36

**4. MATH110**（机械判定：constraint，构造：put for | ∈）
- 公式：`f \in \mathrm{Poly}_d`
  > Since MATH104 naturally acts on MATH105 by MATH106, we can define its quotient MATH107, which we usually call the moduli space of polynomial maps of degree MATH108.
  > We put MATH109 for <<MATH110>>, where MATH111 is considered counted with multiplicity.
  > Hence we always have MATH112.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 0708.2512 / prose#45

**5. MATH159**（机械判定：constraint，构造：number with | ≥）
- 公式：`d \geq 4`
  > We now state the first main theorem in this paper.
  > Let MATH158 be a natural number with <<MATH159>> and suppose MATH160.
  > Then the following statements hold:
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1504.04132 / eq:13

**6. MATH300**（机械判定：constraint，构造：where for | ∈）
- 公式：`x \in \mathbb{R}`
  > Therefore, MATH294 where MATH295 is a continuous Fejér kernel, defined for MATH296 by MATH297.
  > Let MATH298 be the Hardy-Littlewood maximal function where MATH299 for <<MATH300>> and MATH301.
  > Since for every MATH302 we have the following pointwise bound MATH303, we immediately conclude that MATH304, where MATH305.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1504.04132 / eq:51

**7. MATH339**（机械判定：constraint，构造：for each | ∈）
- 公式：`j \in \mathbb{Z}`
  > Hence, it suffices to show that there is a constant MATH330 such that for all MATH331 MATH332 where MATH333 and MATH334.
  > Let MATH335 be a Littlewood-Paley projection MATH336 associated with MATH337 a smooth partition of unity of MATH338 such that for each <<MATH339>> we have MATH340 and MATH341.
  > Then we have MATH342.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1504.04132 / eq:52

**8. MATH137**（机械判定：constraint，构造：let | =）
- 公式：`N_1 = 1`
  > We are going to construct a sequence MATH134 such that for all MATH135 MATH136.
  > Let <<MATH137>>.
  > Having chosen MATH138, by REF34, we can find MATH139 so that MATH140.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1504.04132 / prose#3

**9. MATH2**（机械判定：constraint，构造：let | =）
- 公式：`A_n=(-2^{-n-1}, 2^{-n-1})`
  > The method allows us to control an oscillation seminorm as well.
  > Let <<MATH2>> for MATH3.
  > Suppose that MATH4 is a finite set satisfying the following separation condition: for any MATH5, if MATH6 then MATH7.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1504.04132 / th:4

**10. MATH307**（机械判定：constraint，构造：let | ∈）
- 公式：`p \in (1, \infty)`
  > In the two-parameter setup we do not have this property anymore so we have to provide a second proof.
  > Let <<MATH307>> and MATH308 be a lacunary sequence.
  > Then there is a constant MATH309 such that for all MATH310 MATH311.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1607.08880 / definition#75

**11. MATH381**（机械判定：constraint，构造：composition for | ∈）
- 公式：`y\in H_i(V,V_b)`
  > The inclusion of the pairs MATH376 induces a morphism of the homology sequences
  > Let us define for each MATH378 the endomorphism MATH379 as the composition MATH380 for <<MATH381>>.
  > In particular, MATH382 on MATH383.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1607.08880 / prose#22

**12. MATH72**（机械判定：proposition，构造：denote by | =）
- 公式：`n=\dim Y=\dim Z`
  > Assume that we are given a Landau-Ginzburg model MATH70 with a tame compactification MATH71 as above.
  > We denote by <<MATH72>> the (complex) dimension of MATH73 and MATH74.
  > Choose a point MATH75 which is near MATH76 and such that the fiber MATH77 is smooth.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1607.08880 / prose#29

**13. MATH107**（机械判定：proposition，构造：such that | =）
- 公式：`N^{m+1}=0`
  > The Landau-Ginzburg Hodge numbers MATH103 are defined as follows:
  > Let MATH105 be a nilpotent operator on a finite dimensional vector space MATH106 such that <<MATH107>>.
  > Recall that this data defines a canonical (monodromy) { weight filtration centered at MATH108}, MATH109 of MATH110
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1607.08880 / prose#35

**14. MATH115**（机械判定：proposition，构造：let | ⊂）
- 公式：`S^1\simeq C\subset {\mathbb P} ^1`
  > [2.] the map MATH113 is an isomorphism for all MATH114.
  > Let <<MATH115>> be a smooth loop passing through the point MATH116 that goes once around MATH117 in the counter clockwise direction in such a way that there are no singular points of MATH118 on or inside MATH119.
  > It gives the monodromy transformation MATH120 and also the corresponding monodromy transformation on the relative cohomology MATH121 in such a way that the sequence MATH122 is MATH123-equivariant, where MATH124 acts trivially on MATH125.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1607.08880 / prose#62

**15. MATH267**（机械判定：constraint，构造：let | ∈）
- 公式：`b \in {\mathbb C}`
  > Let MATH264 be a smooth complex algebraic variety of dimension MATH265 with a proper morphism MATH266.
  > Let <<MATH267>> be a regular value of MATH268.
  > In this section we construct the monodromy action on the relative homology MATH269, which by duality will induce the desired action on MATH270.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1708.05648 / IterationS

**16. MATH331**（机械判定：constraint，构造：suppose | ∈）
- 公式：`u\in H^1(B_r(x_0),N)`
  > There exists a constant MATH327 depending on MATH328, MATH329 and MATH330 such that the following holds.
  > Suppose <<MATH331>> satisfies equation (REF108) with MATH332.
  > Then MATH333 for any MATH334.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1708.05648 / prose#123

**17. MATH732**（机械判定：constraint，构造：and for | =）
- 公式：`i=j`
  > This will follow by Lemma REF195.
  > Assume now that we have a covering which satisfies (REF196) and (REF197) for <<MATH732>>.
  > We leave the balls with property MATH733 as they are and we use a rescaled version of the Lemma REF198 to cover again the balls centered at MATH734 which satisfy the drop condition MATH735 for all MATH736.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1708.05648 / prose#32

**18. MATH161**（机械判定：constraint，构造：with for | ∈）
- 公式：`x\in B_{r(1-\epsilon)}(0)`
  > Without loss of generality we can assume MATH154 and MATH155 for some MATH156.
  > Define the vector field MATH157 as follows: let MATH158 be a compactly supported smooth function on MATH159 with MATH160 for <<MATH161>>.
  > Then we define MATH162.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1708.05648 / prose#88

**19. MATH525**（机械判定：constraint，构造：let | ∈）
- 公式：`u\in H^1(B_ (0),N)`
  > To see that MATH521 satisfies (REF139), note that for every MATH522 in MATH523 MATH524.
  > Let <<MATH525>> be a stationary F-harmonic map.
  > Define the map MATH526 for MATH527 and MATH528.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1708.05648 / q-regularity

**20. MATH806**（机械判定：constraint，构造：let | ∈）
- 公式：`u\in H_\Lambda`
  > Let MATH805.
  > Let <<MATH806>> be a minimizing F-harmonic map.
  > Then there exists MATH807 such that if MATH808 is not MATH809-symmetric, then MATH810.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1802.02089 / def: order V

**21. MATH103**（机械判定：constraint，构造：and let | ∈）
- 公式：`x_0 \in Z(u)`
  > We define the regular part MATH96 and the singular part MATH97 by MATH98; MATH99 is in fact locally a MATH100 MATH101-dimensional hypersurface by the implicit function theorem.
  > Let MATH102 be a solution to REF45, and let <<MATH103>>.
  > The vanishing order of MATH104 in MATH105 is defined as the number MATH106 with the property that MATH107.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1802.02089 / prose#25

**22. MATH82**（机械判定：constraint，构造：let | =）
- 公式：`B_1= B_1(0)`
  > In the next subsection we state our results in a precise form, and introduce the notation and the terminology which will be used throughout the paper.
  > Let <<MATH82>> denote the ball of center MATH83 and radius MATH84 in MATH85, MATH86, and let MATH87 (most of the paper will actually deal with the case MATH88).
  > We consider weak solutions MATH89 of the the second order equation REF44, and we describe the structure of the zero level set MATH90.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1802.02089 / thm: non-deg V

**23. MATH157**（机械判定：constraint，构造：and let | ∈）
- 公式：`x_0 \in Z(u)`
  > We also have an important non-degeneracy property.
  > Let MATH154, MATH155, MATH156 solve REF55, and let <<MATH157>>.
  > Then MATH158.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1802.02089 / thm: strong intro

**24. MATH134**（机械判定：constraint，构造：and let | ∈）
- 公式：`x_0 \in Z(u)`
  > Our first main result establishes the validity of the strong unique continuation principle for every MATH127, for every MATH128 and MATH129.
  > Let MATH130, MATH131, MATH132, MATH133 solve REF52, and let <<MATH134>>.
  > If MATH135, then necessarily MATH136; in particular, if for every MATH137 it results that MATH138, then necessarily MATH139.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1802.02089 / thm: very strong V

**25. MATH150**（机械判定：constraint，构造：and let | ∈）
- 公式：`x_0 \in Z(u)`
  > Let MATH144 be the larger positive integer strictly smaller than MATH145:
  > Let MATH147, MATH148, MATH149 solve REF54, and let <<MATH150>>.
  > Then MATH151.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1808.01468 / lem:si

**26. MATH516**（机械判定：constraint，构造：let | ∈）
- 公式：`x \in (W^{J})_{\mathrm{af}}`
  > Take and fix MATH514 such that MATH515.
  > Let <<MATH516>> and MATH517.
  > Then, MATH518.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1808.01468 / prose#110

**27. MATH397**（机械判定：constraint，构造：to for | ∈）
- 公式：`i \in I_{\mathrm{af}}`
  > We remark that for each MATH388, MATH389 is identical to MATH390, which is called the level-zero fundamental weight in REF94.
  > Let MATH391 and MATH392 be the (finite) Weyl group of MATH393 and the (affine) Weyl group of MATH394, respectively, where MATH395 is the simple reflection with respect to MATH396 for <<MATH397>>.
  > We denote by MATH398 the length function on MATH399, whose restriction to MATH400 agrees with the one on MATH401, by MATH402 the identity element, and by MATH403 the longest element.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1808.01468 / prose#134

**28. MATH472**（机械判定：constraint，构造：projection where | =）
- 公式：`x= x_1 x_2`
  > We know from REF99 (see also REF100) that for each MATH467, there exist a unique MATH468 and a unique MATH469 such that MATH470; let
  > denote the projection, where <<MATH472>> with MATH473 and MATH474.
  > {enumerate}
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1808.01468 / prose#136

**29. MATH485**（机械判定：constraint，构造：let | ∈）
- 公式：`x \in W_{\mathrm{af}}`
  > [3.] For MATH482, MATH483 if and only if MATH484.
  > Let <<MATH485>>, and write it as MATH486 with MATH487 and MATH488.
  > We define the semi-infinite length MATH489 of MATH490 by: MATH491.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1808.01468 / prose#67

**30. MATH307**（机械判定：constraint，构造：set for | ∈）
- 公式：`i \in I`
  > Based on this fact, we make essential use of standard monomial theory for semi-infinite LS paths (established in REF60) to prove the following theorem (see Theorem REF58); we also need a string property of Demazure-like subsets of the crystal basis of an extremal weight module (see Proposition REF59).
  > Let MATH303 be dominant integral weights such that MATH304, and set MATH305, MATH306 for <<MATH307>>{;} note that MATH308 for all MATH309.
  > Then, for MATH310, we have
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1901.04848 / prose#14

**31. MATH93**（机械判定：proposition，构造：stability condition | ∈）
- 公式：`\sigma\in\mathop{\mathop{\mathrm{Stab}}\nolimits^{\dagger}}\nolimits(Y)`
  > In fact, the first author has already used this tool to obtain analogous results for bielliptic surfaces REF14.
  > Let MATH92 be a smooth projective variety, and suppose we are given a stability condition <<MATH93>> on a wall MATH94 for MATH95 and a sequence of Mukai vectors (or Chern characters) MATH96 of descending slope with respect to a nearby generic stability condition MATH97.
  > Then under some mild assumptions on MATH98, we prove in REF15 that the substack of MATH99-semistable objects whose Harder-Narasimhan filtration with respect to MATH100 has MATH101-th MATH102-semistable factor of class MATH103 has dimension MATH104.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1901.04848 / prose#255

**32. MATH1361**（机械判定：constraint，构造：let | ⊂）
- 公式：`G_{\mathcal H}\subset\mathop{\mathrm{Aut}}\nolimits(\mathcal H)`
  > Such a Mukai vector is called minimal in its MATH1360-orbit, or simply minimal for short, because of the following definition.
  > Let <<MATH1361>> be the group generated by spherical and exceptional reflections associated to effective spherical and exceptional classes in MATH1362.
  > For a given positive class MATH1363, the MATH1364-orbit of MATH1365 contains a unique class MATH1366 such that MATH1367 for all effective spherical and exceptional classes MATH1368.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1901.04848 / prose#296

**33. MATH1580**（机械判定：constraint，构造：with for | =）
- 公式：`i=0`
  > It follows that MATH1574 for all MATH1575.
  > Let MATH1576 and MATH1577 be MATH1578-semistable objects with MATH1579 for <<MATH1580>> and MATH1581, respectively.
  > By construction, MATH1582 is MATH1583-stable, and we claim that MATH1584 is as well.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1901.04848 / prose#59

**34. MATH299**（机械判定：constraint，构造：let | =）
- 公式：`Y=X`
  > Similarly, for the Enriques surface MATH296, we define MATH297, where MATH298.
  > Let <<MATH299>> or MATH300.
  > {enumerate}
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1901.04848 / prose#9

**35. MATH71**（机械判定：proposition，构造：let | ∈）
- 公式：`\mathbf{v}\in H^*_{\mathrm{alg}}(X,\mathbb{Z})`
  > Our first main result states that any two Bridgeland moduli spaces are birational.
  > Let <<MATH71>> satisfy MATH72, and let MATH73 be generic stability conditions with respect to MATH74 (that is, they are not contained on any wall for MATH75).
  > {enumerate}
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1906.11723 / proof#35

**36. MATH139**（机械判定：proposition，构造：sequence of | ∈）
- 公式：`z_{n} \in \Gamma \smallsetminus S_{n}`
  > If the Martin boundary of MATH129 with respect to MATH130 is trivial, then for any exhausting sequence MATH131 of MATH132 and MATH133, we have that MATH134 as MATH135.
  > Assume to the contrary that there exists an exhausting sequence MATH136 of MATH137, MATH138, <<MATH139>> and MATH140, such that MATH141 for any MATH142.
  > Since MATH143 is diverging, it follows that after passing to a subsequence, if necessary, we may assume that MATH144 pointwise as MATH145, for some positive MATH146-superharmonic function MATH147 on MATH148.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1912.05938 / prose#106

**37. MATH476**（机械判定：proposition，构造：denote by | ⊂）
- 公式：`\operatorname{\operatorname{Pol}}(\phi)\subset S`
  > where MATH474 is a meromorphic function in the local coordinate.
  > We denote by MATH475, <<MATH476>> the sets of zeros and poles of MATH477, respectively.
  > The union MATH478 forms the set of critical points of MATH479.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1912.05938 / prose#114

**38. MATH493**（机械判定：proposition，构造：the points | ∈）
- 公式：`p_i\in S`
  > A GMN differential is said to be complete if it has no simple poles so that every pole has order MATH489.
  > Let MATH490 be a GMN differential on a compact Riemann surface MATH491 with poles of order MATH492 at the points <<MATH493>>.
  > We can also view MATH494 as a holomorphic section
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1912.05938 / prose#175

**39. MATH697**（机械判定：proposition，构造：and let | =）
- 公式：`\mathbb{S}^*=\mathbb{S}\setminus\mathbb{P}`
  > Our treatment is based on REF85.
  > Let MATH696 be a marked bordered surface, and let <<MATH697>> be the associated punctured surface.
  > In the following, we will always write MATH698 for the group MATH699.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1912.05938 / prose#180

**40. MATH731**（机械判定：proposition，构造：a basepoint | ∈）
- 公式：`x\in\mathbb{S}^*`
  > An isomorphism of two framed MATH722-local systems MATH723 and MATH724 on MATH725 is an isomorphism MATH726 of the underlying MATH727-local systems on MATH728 which preserves the framings in the sense that MATH729 for all MATH730.
  > Let us fix a basepoint <<MATH731>>.
  > By a rigidified framed MATH732-local system on MATH733, we mean a framed MATH734-local system MATH735 together with a chosen point MATH736 of the fiber MATH737.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 1912.05938 / theorem#62

**41. MATH266**（机械判定：proposition，构造：let | ∈）
- 公式：`\sigma\in\Sigma(Q,W)`
  > We will refer to this modified problem as the weak Riemann-Hilbert problem.
  > Let <<MATH266>> be a generic stability condition where MATH267 is the quiver with potential associated to an ideal triangulation of an amenable marked bordered surface MATH268.
  > Then there is a canonical solution of the weak Riemann-Hilbert problem associated to MATH269 and the distinguished point MATH270.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2006.04872 / prose#167

**42. MATH718**（机械判定：proposition，构造：we set | =）
- 公式：`\Lambda_{\epsilon}=\cup_{\rho \in \Lambda} \Lambda_{\rho, \epsilon}`
  > We consider the set of geodesic rays based in MATH712 whose initial point is a distance less than MATH713 from MATH714 along MATH715 which have a lift asymptotic to MATH716 (see Figure REF34).
  > We denote this set of geodesic rays by MATH717 and we set <<MATH718>>.
  > While the geodesic rays in the set MATH719 do not necessarily stay in MATH720 they do stay within a distance MATH721 of MATH722.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2006.04872 / prose#179

**43. MATH837**（机械判定：proposition，构造：let | ∈）
- 公式：`Q_\mu \in \mathcal P_{\vec{k}}(X)`
  > Consider MATH832, a MATH833-prime orthogeodesic between MATH834 and MATH835, boundary elements of MATH836.
  > Let <<MATH837>> be the immersed pair of pants associated to MATH838.
  > To each MATH839, we associate an orthoray MATH840.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2006.04872 / prose#221

**44. MATH964**（机械判定：proposition，构造：another way | =）
- 公式：`M=\coth \mu`
  > We see that MATH962 is the solution when MATH963.
  > Put another way, <<MATH964>> is a solution of the equation, \label MATH965.
  > Note that in the case MATH966 is the same measure as in the orthogeodesic identity of REF46, namely MATH967.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2006.04872 / theorem#30

**45. MATH110**（机械判定：proposition，构造：cusps with | ≤）
- 公式：`\chi(X) = 2-2g -n \leq -1`
  > Here MATH103 is the geometric length of the boundary curve of the immersed pair of pants associated to MATH104, and this is the "simplest" form of the identity, because all of the grades are set to be MATH105 (we use the notation MATH106).
  > Let MATH107 be a surface of genus MATH108 and MATH109 cusps with <<MATH110>> and MATH111.
  > Then MATH112.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2006.04872 / theorem#32

**46. MATH116**（机械判定：proposition，构造：so that | >）
- 公式：`k + l + m >4`
  > As an example of these, we get the following identity for thrice punctured spheres.
  > Let MATH114 be the thrice punctured sphere and let MATH115 be positive integers so that <<MATH116>>.
  > Then MATH117.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2011.07716 / eqn:globalsectionpq

**47. MATH672**（机械判定：proposition，构造：group and | ∈）
- 公式：`0\neq v\in T_P(\mathbb P)`
  > It is equivalent to show MATH669 separates tangent vectors away from isotropy since the quotient map MATH670 is an isomorphism on tangent spaces away from isotropy.
  > Suppose MATH671 has trivial isotropy group and <<MATH672>>.
  > Choose a hyperplane MATH673 passing through MATH674, disjoint from MATH675, and not tangent to MATH676.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2011.07716 / prop:fiber

**48. MATH285**（机械判定：proposition，构造：let | ∈）
- 公式：`(S,x)\in \mathcal X (R)`
  > For MATH279-torsors MATH280 obtained by pulling back MATH281 along an MATH282-point MATH283 of MATH284, the next proposition gives a formula for such a section after a suitable base change.
  > Let <<MATH285>>.
  > Let MATH286 be an MATH287-algebra and suppose there is an MATH288-algebra homomorphism MATH289.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2011.07716 / prose#2

**49. MATH16**（机械判定：proposition，构造：and let | =）
- 公式：`\mathbb P = \mathbb P(V)`
  > We provide a formula for the height of any pair MATH10 in terms of algebraic invariants of MATH11 and MATH12 with respect to a natural adelic metric on the anticanonical divisor of MATH13.
  > Let MATH14 be a finite group acting linearly on a finite-dimensional rational vector space MATH15, and let <<MATH16>> denote the projective space of MATH17.
  > In this paper we study heights of rational points on MATH18.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2011.07716 / prose#62

**50. MATH489**（机械判定：proposition，构造：projective space | =）
- 公式：`\mathbb P(V)=\operatorname{Proj} \operatorname{Sym} V^\vee`
  > {Quotient of the regular representation}
  > Let MATH486 denote the {regular representation of MATH487}, and write MATH488 for the projective space <<MATH489>> of MATH490 regarded as a variety over MATH491.
  > Let MATH492 denote the quotient map MATH493.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2011.07716 / prose#85

**51. MATH773**（机械判定：proposition，构造：of heights | =）
- 公式：`h(\phi(L,x)) = \|G\|\log H(u) + O(1)`
  > \varphi(g(x)) |_w^{{d_w}/[K:\mathbb Q]} =H_\infty(u) H_f(u) where MATH769 is the local degree of MATH770 at MATH771.
  > (We call this the standard metric on MATH772.) By the theory of heights, <<MATH773>> for a bounded function MATH774.
  > Let MATH775 be the local degree of MATH776 at any of its infinite places.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2105.02998 / proof#56

**52. MATH345**（机械判定：proposition，构造：so that | >）
- 公式：`\ell^{\alpha}> \|\operatorname{GL}_g(\mathbb{F}_p)\|`
  > Now for any MATH337, and any MATH338, note that MATH339 has a normal-cofinite pro-MATH340 subgroup MATH341, all of whose elements are MATH342-powers in MATH343.
  > We choose MATH344 so that <<MATH345>>.
  > If the kernel of the quotient map to MATH346 doesn't contain MATH347, it follows that MATH348 must contain an element whose order is a multiple of MATH349, which is impossible as MATH350 is also a quotient of MATH351.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2105.02998 / prose#42

**53. MATH212**（机械判定：proposition，构造：the formula | =）
- 公式：`\tau_{\gamma}[A] = \bigsqcup_{i} [A_i]`
  > Further, the level MATH206-structure on MATH207 uniquely determines a level-MATH208 structure on each MATH209.
  > We define the Hecke operator MATH210 to be the correspondence from MATH211 to itself, defined by the formula <<MATH212>>.
  > We may similarly define MATH213-power Hecke operators by going through the same process, except we replace MATH214 with the principal congruence subgroup MATH215 consisting of those elements of MATH216 that are congruent to 1 mod MATH217.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2105.02998 / thm:main

**54. MATH41**（机械判定：proposition，构造：let and | >）
- 公式：`g>1`
  > As a stepping stone to our main theorem, we first prove the following (which is sufficient for the case of the Torelli locus):
  > Let MATH40, and <<MATH41>>.
  > Let MATH42 be a divisor, where MATH43 is a power of MATH44.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2105.02998 / thm:main1

**55. MATH34**（机械判定：proposition，构造：let and | >）
- 公式：`g>1`
  > Our main theorem is as follows:
  > Let MATH33, and <<MATH34>>.
  > Let MATH35 be a divisor.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2105.02998 / thm:tamelyramified

**56. MATH143**（机械判定：proposition，构造：such that | ∤）
- 公式：`p\nmid n`
  > The assumptions above yield the following result:
  > Suppose that MATH142 is an integer such that <<MATH143>>, and let MATH144 be a field having characteristic MATH145.
  > Then the local system MATH146 is tamely ramifed at the boundary MATH147.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2111.12660 / lem:RSphere

**57. MATH243**（机械判定：proposition，构造：suppose | =）
- 公式：`\lim_{n \rightarrow \infty} \|\|w_{\mu}^{\deg P_n} P_n\|\|_{\Sigma}^{1/\deg P_n} = 1`
  > We assume these polynomials have all roots in MATH242.
  > Suppose <<MATH243>>.
  > Then the measures MATH244 converge to MATH245 in the MATH246 topology on MATH247.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2111.12660 / lem:squarefree_nocommon

**58. MATH334**（机械判定：proposition，构造：choose integers | ≥）
- 公式：`k\geq 1`
  > By Gauss's lemma, we see that MATH332 is an integer polynomial for MATH333.
  > Choose integers <<MATH334>> and MATH335, and choose nonzero integer polynomials MATH336 of degree at most MATH337.
  > We assume some MATH338 has degree exactly MATH339.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2111.12660 / proof#45

**59. MATH173**（机械判定：proposition，构造：choose | ∈）
- 公式：`x, y \in \mathbb{R}`
  > Choose MATH170 so that REF53 holds for the measure MATH171 with MATH172.
  > Choose <<MATH173>> and take MATH174.
  > The statement is clear if MATH175, so we suppose MATH176.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_

## 2111.12660 / thm:squarefree

**60. MATH483**（机械判定：proposition，构造：suppose | ≥）
- 公式：`\int \log\|Q\| d\mu \geq 0`
  > Choose a compact subset MATH479 of MATH480, and choose a Hölder probability measure MATH481 on MATH482.
  > Suppose <<MATH483>> for every nonzero integer polynomial MATH484.
  > Then there is a MATH485 determined from MATH486 and MATH487 so, for all degrees MATH488, there is a squarefree integer polynomial MATH489 of degree MATH490 satisfying MATH491.
- `introducer`：\_\_\_\_\_\_  `answer`：\_\_\_\_\_\_
