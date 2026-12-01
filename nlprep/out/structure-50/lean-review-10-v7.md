# Lean 格式答案（v7，含 inferences）：7 条抽检

`verdict` 填：结构对 / 结构错；如果是「因此/从而」的句子，重点看 inferences 的 premises/conclusion 对不对。

## 1. `001f3310953f:s2`

原文：We know that the map of quasi-parabolic vector bundles MATH2800 induces an isomorphism MATH2801.

原子：A1=the map of quasi-parabolic vector bundles MATH2800 induces an isomorphism MATH2801

公式：`A1`

推理：`[]`

判定：＿＿＿　备注：＿＿＿

## 2. `001f3310953f:s4`

原文：As we can do this for every automorphism of the marked curve, we can assume without loss of generality that MATH2804 induced the identity map on MATH2805.

原子：A1=we can do this for every automorphism of the marked curve; A2=MATH2804 induced the identity map on MATH2805

公式：`A1 ∧ A2`

推理：`[{"rule": "without_loss_of_generality", "premises": ["A1"], "conclusion": "A2"}]`

判定：＿＿＿　备注：＿＿＿

## 3. `012ff637cdea:s1`

原文：An important property of the situation is that the Hecke operators away from MATH114 act trivially on MATH115, so the passage to the localization at MATH116 can already be done on the sheaf MATH117.

原子：A1=the Hecke operators away from MATH114 act trivially on MATH115; A2=the passage to the localization at MATH116 can already be done on the sheaf MATH117

公式：`A1 ∧ A2`

推理：`[{"rule": "trivial_action_implies_passage", "premises": ["A1"], "conclusion": "A2"}]`

判定：＿＿＿　备注：＿＿＿

## 4. `012ff637cdea:s2`

原文：This makes it possible to use geometry on MATH118.

原子：A1=This makes it possible to use geometry on MATH118.

公式：`A1`

推理：`[]`

判定：＿＿＿　备注：＿＿＿

## 5. `012ff637cdea:s3`

原文：More specifically, in the actual setup considered below, (the localization at MATH119 of) MATH120 will turn out to be perverse (up to shift), and thus is concentrated in one degree on the largest stratum where it is nonzero.

原子：A1=More specifically, in the actual setup considered below, (the localization at MATH119 of) MATH120 will turn out to be perverse (up to shift); A2=and thus is concentrated in one degree on the largest stratum where it is nonzero.

公式：`A1 ∧ A2`

推理：`[{"rule": "perverse_implies_concentration", "premises": ["A1"], "conclusion": "A2"}]`

判定：＿＿＿　备注：＿＿＿

## 6. `012ff637cdea:s4`

原文：In that case, (the localization at MATH121 of) MATH122 will be concentrated in one degree and flat.

原子：A1=(the localization at MATH121 of) MATH122 will be concentrated in one degree and flat

公式：`A1`

推理：`[]`

判定：＿＿＿　备注：＿＿＿

## 7. `012ff637cdea:s6`

原文：Specifically, we will use this argument inductively to show that MATH124 is trivial on all strata except the MATH125-dimensional stratum, which will then give the desired bound.

原子：A1=Specifically, we will use this argument inductively to show that MATH124 is trivial on all strata except the MATH125-dimensional stratum; A2=which will then give the desired bound.

公式：`A1 ∧ A2`

推理：`[{"rule": "proof_plan", "premises": ["A1"], "conclusion": "A2"}]`

判定：＿＿＿　备注：＿＿＿
