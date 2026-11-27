# 正文调研人工样本（40 段，固定种子 20261127）

**怎么填**：只填 `kind` 和 `keep` 两列，不看模型答案，也不看机械特征。

- `kind` ∈ `definition` / `assertion` / `setup` / `argument` / `navigation` / `other`
- `keep` ∈ `yes` / `no` / `abstain`

填完后运行：`python3 out/prose-survey/prose_agreement.py`，它会算人与模型的一致率。

可编辑文件：`prose_human_sample.csv`（下表同内容，方便阅读）。

| # | paper | section | text | kind | keep |
|--:|:--|:--|:--|:--|:--|
| 1 | 1511.02418 | Refining the Hodge-Tate period map > Rec | 3. MATH331 has no factor defined over MATH332 whose real points form a compact group. |  |  |
| 2 | 1905.12404 | Hitchin Discriminant and Torelli Theorem | The previous Lemma allow us to recover the Hitchin map canonically with the corresponding MATH1374 action up to an automorphism of the Hitchin space. The MATH1375 action stratifies the space MATH1376 in subspaces corresponding to the elements whose rate of dec |  |  |
| 3 | 1912.05938 | Introduction > Meromorphic differentials | Let us now consider a compact, connected Riemann surface MATH68 and a meromorphic quadratic differential MATH69 on MATH70. In other words, MATH71 is a meromorphic section of the line bundle MATH72. If MATH73 is a pole of MATH74 of order MATH75, then we will se |  |  |
| 4 | 1802.02089 | Introduction > Statement of the main res | For MATH140 and MATH141, this answers an open question raised in REF57. |  |  |
| 5 | 1808.01468 | Introduction. | Our second main result of this paper is a Chevalley formula for anti-dominant weights in the torus-equivariant MATH250-group MATH251, which is obtained from MATH252 by the specialization MATH253 (of coefficients). Since the equality in Theorem REF39 above is,  |  |  |
| 6 | 1905.12404 | Concentrated stability chamber | In the analysis of isomorphisms and MATH4719-birational transformations between moduli spaces of parabolic vector bundles held through the previous sections the systems of weights were allowed to belong to different stability chambers. This flexibility allowed |  |  |
| 7 | 2006.04872 | The identities > Cusp identities | One interesting case of the identity is when the surface has only cusp boundary and MATH1089. In this case the identity counts the number of cusps: |  |  |
| 8 | 1901.04848 | Appendix: Some non-normal moduli spaces  | Thus the complement of the open subset of MATH5385-stable locally free sheaves in MATH5386 is parameterized by two copies of MATH5387, and this locus is not contracted by the morphism to the Uhlenbeck compactification. |  |  |
| 9 | 1905.12404 | Basic transformations for quasi-paraboli | If MATH1902 is a line bundle, we define MATH1903 |  |  |
| 10 | 1511.02418 | The cohomology of Igusa varieties > Simp | We get the following analogue of Theorem REF413, which is proved in the same way. |  |  |
| 11 | 1802.02089 | Blow-up limits | We observe that the lemma is written in a slightly different form in REF302; instead of MATH1174 it is required that MATH1175 for any multi-index MATH1176 with MATH1177. Since harmonic functions are smooth, this means precisely that MATH1178 is a zero of MATH1 |  |  |
| 12 | 2302.09603 | The simplicial example | We work with the Laurent polynomial MATH482 and use the construction given in the previous section with the trivial symmetry group MATH483. From REF86 we have the following, |  |  |
| 13 | 1511.02418 | Introduction | There is a close relation between the fibres of MATH253 over points in MATH254 and the perfect schemes MATH255; note however that the former are of characteristic MATH256 while the latter are of characteristic MATH257. Roughly, one is the canonical lift of the |  |  |
| 14 | 1802.02089 | Multiplicity of global homogeneous solut | The notation MATH1444 will always be used to denote the derivative with respect to MATH1445. |  |  |
| 15 | 1901.04848 | Review: Stability conditions on Enriques | A non-fake wall MATH747 such that MATH748 is necessarily a flopping wall by REF87 and REF88. |  |  |
| 16 | 1511.02418 | Refining the Hodge-Tate period map > The | The following sheaves on MATH512 are defined in REF84: the completed structure sheaf MATH513, the tilted completed structure sheaf MATH514, the relative period sheaves MATH515 and MATH516 as well as the structural de Rham sheaves MATH517 and MATH518. We recall |  |  |
| 17 | 2402.19174 | Proof of the Stabilization Theorem, Part | Note that if we view MATH1094 as the Hasse diagram of a poset MATH1095 in which the root is the maximum element then the notion of MATH1096-partition of MATH1097 is the same as Stanley's MATH1098-partition of MATH1099; see REF148. Note also that the MATH1100-p |  |  |
| 18 | 1802.02089 | Introduction > Statement of the main res | In Section REF112 we give the description of the nodal set, proving Theorems REF113 and REF114. |  |  |
| 19 | 1502.01141 | Appendix > Some standard material from g | We fix a compact spin manifold MATH605 of even dimension and a Hermitian complex vector bundle MATH606. Given an unitary connection MATH607 on MATH608, we can define the twisted Dirac operator MATH609 following Theorem 13.10 of REF137. MATH610 exists as an ele |  |  |
| 20 | 1511.02418 | The Newton stratification on the flag va | There is a natural map of locally ringed topological spaces MATH1223. In particular, there is a natural functor from vector bundles on MATH1224 to vector bundles on MATH1225. This functor is an equivalence of categories, cf. REF135 and REF136. The following th |  |  |
| 21 | 2206.12386 |  | For MATH1, MATH2, the "best MATH3-Sobolev inequality" on an open set MATH4 is identified with a family MATH5 of variational problems with critical volume and trace constraints. When MATH6 is bounded we prove: (i) for every MATH7 and MATH8, the existence of gen |  |  |
| 22 | 1905.12404 | The algebra of parabolic endomorphisms | Then, MATH2298 and the matrix MATH2299 is the diagonal matrix MATH2300 |  |  |
| 23 | 2307.14871 | Dispersion | We require a quantitative description of how dense a finite set of points is. Whereas previous authors have used discrepancy, we use dispersion. Given a set MATH254 of MATH255 elements MATH256, its dispersion (the largest gap in the nearest neighbour spacing s |  |  |
| 24 | 1511.02418 | Introduction | The final ingredient necessary for the argument as outlined above is that MATH264 is perverse. Obviously, MATH265 should be constructible with respect to the stratification MATH266. |  |  |
| 25 | 1511.02418 | Introduction | An important property of the situation is that the Hecke operators away from MATH114 act trivially on MATH115, so the passage to the localization at MATH116 can already be done on the sheaf MATH117. This makes it possible to use geometry on MATH118. More speci |  |  |
| 26 | 2307.14871 | Dispersion | This will enable us to show that MATH295 is generically small, and we will see from there that MATH296 concentrates around MATH297. |  |  |
| 27 | 1905.12404 | Introduction | Then, it is proven that such an automorphism exists if and only if MATH32 is obtained from MATH33 by one of the previously described transformations. The argument was further generalized to the moduli space of symplectic bundles in REF4. In this paper, we will |  |  |
| 28 | 1808.01468 | Semi-infinite Bruhat order and quantum B | Let MATH399 and MATH400 be the (finite) Weyl group of MATH401 and the (affine) Weyl group of MATH402, respectively, where MATH403 is the simple reflection with respect to MATH404 for MATH405. We denote by MATH406 the length function on MATH407, whose restricti |  |  |
| 29 | 2006.04872 | Computations of the measures > Computati | Using standard trigonometry identities, we have MATH926 We set MATH927 to be the polynomial MATH928. |  |  |
| 30 | 1905.12404 | Moduli space of parabolic vector bundles | Then MATH314 is a subset of the weights in MATH315. While this would be the "canonical" form of the parabolic structure of MATH316, it will be useful to present it in terms of the original system of weights MATH317. In particular, if MATH318, let us take inste |  |  |
| 31 | 1802.02089 | Classification of the vanishing order {\ | We recall that MATH599, MATH600 and MATH601 have been defined in REF166, REF167 and Definition REF168, respectively. |  |  |
| 32 | 1905.12404 | Isomorphisms between moduli spaces of pa | By Torelli Theorem REF120, we know that MATH2797 and that MATH2798 induces an isomorphism between the marked curves MATH2799. We know that the map of quasi-parabolic vector bundles MATH2800 induces an isomorphism MATH2801. Therefore, MATH2802 is an isomorphism |  |  |
| 33 | 2103.15360 | Introduction > Sketch of the proof | Suppose MATH124 satisfies REF22 with a family of MATH125-interacting bubbles. Consider the following variational problem MATH126. |  |  |
| 34 | 1708.05648 | Background for the proof of the Theorem  | Now assume (REF260) is true for MATH1095, we want to show (REF261) for MATH1096. First we show the following weaker estimate for MATH1097 and then we improve our estimate by use of MATH1098-approximation Theorem and Reifenberg Theorem. We claim MATH1099. To pr |  |  |
| 35 | 2302.09603 | Introduction and main results | We note, given the MATH61, equation REF8 allows us to express the coefficients MATH62 in terms of the power series MATH63. Therefore, for any set of MATH64-adic constants MATH65 one has a unique collection of power series MATH66 for which equation REF9 holds.  |  |  |
| 36 | 1901.04848 | Appendix: Some non-normal moduli spaces  | We have seen that any MATH5178 fitting into REF680 fits into REF681. We show that the converse holds as well if MATH5179 is stable. |  |  |
| 37 | 1905.12404 | Birational geometry | Moreover, we obtain an analogue of Lemma REF221 |  |  |
| 38 | 2410.11622 | Reduction of the Mathieu conjecture | Theorem REF91 applies to all compact connected Lie groups that are direct products of simple groups and circles. While in view of examples like MATH1030 it is not the case that every compact connected Lie group is of this form, Theorem REF92 shows that we are  |  |  |
| 39 | 1703.07443 | Central extension > Associated homogeneo | The homogeneous space MATH969 is equipped with a proper transitive action MATH970 defined by MATH971. |  |  |
| 40 | 1905.12404 | Basic transformations for quasi-paraboli | Tensor with a line bundle MATH1875 |  |  |
