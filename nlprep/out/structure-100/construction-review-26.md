# 构式表（qwen3.8-flash + 两条机械检查）：26 条抽检

`verdict` 填：结构对 / 结构错；重点看构式选择与 slot。

## 1. `001f3310953f:s2`

原文：We know that the map of quasi-parabolic vector bundles MATH2800 induces an isomorphism MATH2801.

构式：0 plain_assertion

原子：A1=the map of quasi-parabolic vector bundles MATH2800 induces an isomorphism MATH2801.

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 2. `001f3310953f:s3`

原文：Therefore, MATH2802 is an isomorphism between moduli spaces of parabolic vector bundles on MATH2803 such that the induced automorphism on the marked curve is the identity.

构式：17 conclusion_from_context

原子：A1=MATH2802 is an isomorphism between moduli spaces of parabolic vector bundles on MATH2803 such that the induced automorphism on the marked curve is the identity.

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 3. `001f3310953f:s4`

原文：As we can do this for every automorphism of the marked curve, we can assume without loss of generality that MATH2804 induced the identity map on MATH2805.

构式：1 conditional

原子：A1=we can do this for every automorphism of the marked curve; A2=we can assume without loss of generality that MATH2804 induced the identity map on MATH2805.

slot：`{"premise": "A1", "conclusion": "A2"}`

公式：`A1 → A2`

判定：＿＿＿　备注：＿＿＿

## 4. `012ff637cdea:s1`

原文：An important property of the situation is that the Hecke operators away from MATH114 act trivially on MATH115, so the passage to the localization at MATH116 can already be done on the sheaf MATH117.

构式：1 conditional

原子：A1=the Hecke operators away from MATH114 act trivially on MATH115; A2=the passage to the localization at MATH116 can already be done on the sheaf MATH117.

slot：`{"premise": "A1", "conclusion": "A2"}`

公式：`A1 → A2`

判定：＿＿＿　备注：＿＿＿

## 5. `012ff637cdea:s2`

原文：This makes it possible to use geometry on MATH118.

构式：18 consequence_assertion

原子：A1=to use geometry on MATH118

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 6. `012ff637cdea:s3`

原文：More specifically, in the actual setup considered below, (the localization at MATH119 of) MATH120 will turn out to be perverse (up to shift), and thus is concentrated in one degree on the largest stratum where it is nonzero.

构式：2 shared_subject_conjunction

原子：A1=(the localization at MATH119 of) MATH120 will turn out to be perverse (up to shift); A2=is concentrated in one degree on the largest stratum where it is nonzero

slot：`{"predicates": ["A1", "A2"]}`

公式：`(A1 ∧ A2)`

判定：＿＿＿　备注：＿＿＿

## 7. `012ff637cdea:s4`

原文：In that case, (the localization at MATH121 of) MATH122 will be concentrated in one degree and flat.

构式：2 shared_subject_conjunction

原子：A1=(the localization at MATH121 of) MATH122 will be concentrated in one degree; A2=flat

slot：`{"predicates": ["A1", "A2"]}`

公式：`(A1 ∧ A2)`

判定：＿＿＿　备注：＿＿＿

## 8. `012ff637cdea:s5`

原文：Thus, not much information is lost by passing to the alternating sum of the MATH123-cohomology groups.

构式：17 conclusion_from_context

原子：A1=not much information is lost by passing to the alternating sum of the MATH123-cohomology groups

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 9. `012ff637cdea:s6`

原文：Specifically, we will use this argument inductively to show that MATH124 is trivial on all strata except the MATH125-dimensional stratum, which will then give the desired bound.

构式：3 relative_clause_independent

原子：A1=we will use this argument inductively to show that MATH124 is trivial on all strata except the MATH125-dimensional stratum; A2=which will then give the desired bound

slot：`{"predicates": ["A1", "A2"]}`

公式：`(A1 ∧ A2)`

判定：＿＿＿　备注：＿＿＿

## 10. `042718813287:s2`

原文：If MATH3879 is a finite place of MATH3880 such that MATH3881, then the dual map to the MATH3882-morphism MATH3883 defines the transfer MATH3884, (Case 1) of Section 4.2 of REF350.

构式：1 conditional

原子：A1=MATH3879 is a finite place of MATH3880 such that MATH3881; A2=the dual map to the MATH3882-morphism MATH3883 defines the transfer MATH3884, (Case 1) of Section 4.2 of REF350

slot：`{"premise": "A1", "conclusion": "A2"}`

公式：`A1 → A2`

判定：＿＿＿　备注：＿＿＿

## 11. `042718813287:s3`

原文：Otherwise, if MATH3885 then Section 4.2 of loc. cit., (Case 2), constructs a MATH3886-transfer MATH3887 of MATH3888.

构式：1 conditional

原子：A1=MATH3885; A2=Section 4.2 of loc. cit., (Case 2), constructs a MATH3886-transfer MATH3887 of MATH3888

slot：`{"premise": "A1", "conclusion": "A2"}`

公式：`A1 → A2`

判定：＿＿＿　备注：＿＿＿

## 12. `042718813287:s4`

原文：We remark that, if MATH3889 splits in MATH3890 (e.g. if MATH3891), one can check directly that MATH3892 is surjective.

构式：1 conditional

原子：A1=MATH3889 splits in MATH3890 (e.g. if MATH3891); A2=MATH3892 is surjective

slot：`{"premise": "A1", "conclusion": "A2"}`

公式：`A1 → A2`

判定：＿＿＿　备注：＿＿＿

## 13. `042718813287:s5`

原文：It is also possible to define a transfer MATH3893, as in Section 4 of loc. cit., making the obvious diagram commutative.

构式：0 plain_assertion

原子：A1=It is also possible to define a transfer MATH3893, as in Section 4 of loc. cit., making the obvious diagram commutative

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 14. `045b6185bb3e:s1`

原文：When MATH1234 is trivially MATH1235, the cohomology is usually called the cohomology of the Lie algebra MATH1236, denoted simply by MATH1237.

构式：1 conditional

原子：A1=MATH1234 is trivially MATH1235; A2=the cohomology is usually called the cohomology of the Lie algebra MATH1236, denoted simply by MATH1237

slot：`{"premise": "A1", "conclusion": "A2"}`

公式：`A1 → A2`

判定：＿＿＿　备注：＿＿＿

## 15. `04c45e74f5a0:s1`

原文：Let MATH282 be a marked bordered surface.

构式：14 setting

原子：A1=MATH282 be a marked bordered surface

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 16. `04c45e74f5a0:s2`

原文：By an arc on MATH283, we mean a smooth path MATH284 on MATH285 connecting points of MATH286 whose interior lies in the interior of MATH287 and which has no self-intersections in its interior.

构式：12 definition_iff

原子：A1=an arc on MATH283; A2=a smooth path MATH284 on MATH285 connecting points of MATH286 whose interior lies in the interior of MATH287 and which has no self-intersections in its interior

slot：`{"left": "A1", "right": "A2"}`

公式：`A1 ↔ A2`

判定：＿＿＿　备注：＿＿＿

## 17. `04c45e74f5a0:s3`

原文：We also require that MATH288 is not homotopic, relative to its endpoints, to a single point or to a path in MATH289 whose interior contains no marked points.

构式：11 sentence_negation

原子：A1=MATH288 is not homotopic, relative to its endpoints, to a single point or to a path in MATH289 whose interior contains no marked points

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 18. `04c45e74f5a0:s4`

原文：A segment of the boundary of MATH290 that connects two marked points (possibly coinciding) without passing through a third marked point is called a boundary segment.

构式：12 definition_iff

原子：A1=a boundary segment; A2=A segment of the boundary of MATH290 that connects two marked points (possibly coinciding) without passing through a third marked point

slot：`{"left": "A1", "right": "A2"}`

公式：`A1 ↔ A2`

判定：＿＿＿　备注：＿＿＿

## 19. `0580cb2fe454:s1`

原文：We get the following analogue of Theorem REF413, which is proved in the same way.

构式：3 relative_clause_independent

原子：A1=We get the following analogue of Theorem REF413; A2=which is proved in the same way.

slot：`{"predicates": ["A1", "A2"]}`

公式：`(A1 ∧ A2)`

判定：＿＿＿　备注：＿＿＿

## 20. `0762676102a9:s1`

原文：Let MATH399 and MATH400 be the (finite) Weyl group of MATH401 and the (affine) Weyl group of MATH402, respectively, where MATH403 is the simple reflection with respect to MATH404 for MATH405.

构式：14 setting

原子：A1=MATH399 and MATH400 be the (finite) Weyl group of MATH401 and the (affine) Weyl group of MATH402, respectively, where MATH403 is the simple reflection with respect to MATH404 for MATH405.

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 21. `0762676102a9:s2`

原文：We denote by MATH406 the length function on MATH407, whose restriction to MATH408 agrees with the one on MATH409, by MATH410 the identity element, and by MATH411 the longest element.

构式：14 setting

原子：A1=We denote by MATH406 the length function on MATH407, whose restriction to MATH408 agrees with the one on MATH409, by MATH410 the identity element, and by MATH411 the longest element.

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 22. `0762676102a9:s3`

原文：For each MATH412, let MATH413 denote the translation in MATH414 by MATH415 (see REF102); for MATH416, we have MATH417.

构式：9 forall_with_range

原子：A1=let MATH413 denote the translation in MATH414 by MATH415 (see REF102); for MATH416, we have MATH417.

slot：`{"binds": ["MATH412"], "body": "A1"}`

公式：`(∀ x : Nat, A1)`

判定：＿＿＿　备注：＿＿＿

## 23. `0cc5c44e229e:s1`

原文：Note that the definition of MATH563 did not make use of the Hodge filtration.

构式：0 plain_assertion

原子：A1=the definition of MATH563 did not make use of the Hodge filtration

slot：`{"atom": "A1"}`

公式：`A1`

判定：＿＿＿　备注：＿＿＿

## 24. `0cc5c44e229e:s2`

原文：The relation between these two lattices is given by the following proposition, which reformulates the condition of being associated.

构式：3 relative_clause_independent

原子：A1=given by the following proposition; A2=reformulates the condition of being associated

slot：`{"predicates": ["A1", "A2"]}`

公式：`(A1 ∧ A2)`

判定：＿＿＿　备注：＿＿＿

## 25. `156cf0b49b02:s1`

原文：Our second main result of this paper is a Chevalley formula for anti-dominant weights in the torus-equivariant MATH250-group MATH251, which is obtained from MATH252 by the specialization MATH253 (of coefficients).

构式：3 relative_clause_independent

原子：A1=a Chevalley formula for anti-dominant weights in the torus-equivariant MATH250-group MATH251; A2=obtained from MATH252 by the specialization MATH253 (of coefficients)

slot：`{"predicates": ["A1", "A2"]}`

公式：`(A1 ∧ A2)`

判定：＿＿＿　备注：＿＿＿

## 26. `156cf0b49b02:s2`

原文：Since the equality in Theorem REF39 above is, in fact, the one in MATH254, it immediately implies the following:

构式：1 conditional

原子：A1=the equality in Theorem REF39 above is, in fact, the one in MATH254; A2=it immediately implies the following

slot：`{"premise": "A1", "conclusion": "A2"}`

公式：`A1 → A2`

判定：＿＿＿　备注：＿＿＿
