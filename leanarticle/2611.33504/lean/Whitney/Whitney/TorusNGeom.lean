import Whitney.TorusN
import Whitney.Heisenberg

/-!
# Pointwise geometry of the Chen–Warren tori `F_{N;m₁,m₂}`

The Legendrian height `φ_N = P sin σ` (`pd φ_N = ⟨J F, dF⟩`), the Heisenberg circle, `div(JH) = c_N φ_N`,
the radius bounds `√(N+1) − √N ≤ |F| ≤ √(N+1) + √N`, `|H|²` and the Gaussian curvature `cos σ / P`.
-/

set_option autoImplicit false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

/-- The Legendrian height `φ_N = 2 f_N = P sin σ`. -/
noncomputable def heightN (N : ℕ) (x : E 2) : ℝ := PN N * Real.sin (x 0)

open TorusN

theorem pd_heightN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2)
    (i : Fin 2) :
    pd (heightN N) i x = ⟪J (torusN N m₁ m₂ x), dX (torusN N m₁ m₂) x i⟫ := by
  have F := Torus.isLegFrame_psi hm₁ hm₂
  have hh : heightN N = fun y : E 2 => (fun s => PN N * Real.sin s) (y 0) := rfl
  have hd : HasDerivAt (fun s => PN N * Real.sin s) (PN N * Real.cos (x 0)) (x 0) :=
    (hasDerivAt_sin (x 0)).const_mul _
  have h0 : pd (heightN N) 0 x = PN N * Real.cos (x 0) := by
    rw [hh]; exact (pd_comp_coord 0 0 hd).trans (if_pos rfl)
  have h1 : pd (heightN N) 1 x = 0 := by
    rw [hh]; exact (pd_comp_coord 0 1 hd).trans (if_neg (by decide))
  fin_cases i
  · show pd (heightN N) 0 x = ⟪J (torusN N m₁ m₂ x), dX (torusN N m₁ m₂) x 0⟫
    rw [h0, torusN_eq, dX_prof_zero (tn_hasDerivAt_a hN)
      (tn_hasDerivAt_b hN) (Torus.hasDerivAt_psi m₁ m₂)]
    rw [prof, J_cv, inner_cv_cv, F.norm, inner_self_J]
    linear_combination (-1 : ℝ) * tn_a_mul_b1_sub hN (x 0)
  · show pd (heightN N) 1 x = ⟪J (torusN N m₁ m₂ x), dX (torusN N m₁ m₂) x 1⟫
    rw [h1, torusN_eq, dX_prof_one (tn_hasDerivAt_a hN)
      (tn_hasDerivAt_b hN) (Torus.hasDerivAt_psi m₁ m₂)]
    rw [prof, J_cv, inner_cv_cv, F.orth, F.leg]
    ring

theorem normSq_torusN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2) :
    ‖torusN N m₁ m₂ x‖ ^ 2 = DN N (x 0) := by
  have F := Torus.isLegFrame_psi hm₁ hm₂
  rw [← real_inner_self_eq_norm_sq, torusN_eq, prof, inner_cv_cv, F.norm, inner_self_J,
    ← tn_a_sq_add_b_sq hN (x 0)]
  ring

/-- The Heisenberg lift `ζ_N = ½|F|² + iφ_N` lies on the circle of radius `P` about `A/2`. -/
theorem heisenberg_circle {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (x : E 2) :
    (‖torusN N m₁ m₂ x‖ ^ 2 / 2 - (2 * N + 1) / 2) ^ 2 + heightN N x ^ 2 = PN N ^ 2 := by
  rw [normSq_torusN hN hm₁ hm₂, heightN, DN]
  linear_combination PN N ^ 2 * Real.sin_sq_add_cos_sq (x 0)

/-- `div(JH) = c_N φ_N`. -/
theorem flowPot_eq_heightN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    flowPot (torusN N m₁ m₂) = fun x => 4 / ((N : ℝ) * ((N : ℝ) + 1)) * heightN N x := by
  funext x
  have hP := (tn_P_pos hN).ne'
  rw [flowPot_torusN hN hm₁ hm₂, heightN, ← tn_P_sq N]
  field_simp

/-! ### Radii -/

theorem tg_norm_eq {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2) :
    ‖torusN N m₁ m₂ x‖ = √(DN N (x 0)) := by
  rw [← normSq_torusN hN hm₁ hm₂, Real.sqrt_sq (norm_nonneg _)]

theorem tg_lt (N : ℕ) : √(N : ℝ) < √((N : ℝ) + 1) :=
  Real.sqrt_lt_sqrt (Nat.cast_nonneg N) (by linarith)

theorem tg_sq_plus (N : ℕ) : (√((N : ℝ) + 1) + √(N : ℝ)) ^ 2 = tnA N + 2 * PN N := by
  rw [tn_P_eq, tnA]
  linear_combination tn_r_sq N + tn_n_sq N

theorem tg_sq_minus (N : ℕ) : (√((N : ℝ) + 1) - √(N : ℝ)) ^ 2 = tnA N - 2 * PN N := by
  rw [tn_P_eq, tnA]
  linear_combination tn_r_sq N + tn_n_sq N

theorem norm_torusN_le {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2) :
    ‖torusN N m₁ m₂ x‖ ≤ √((N : ℝ) + 1) + √(N : ℝ) := by
  have hP := (tn_P_pos hN).le
  rw [tg_norm_eq hN hm₁ hm₂]
  refine Real.sqrt_le_iff.2 ⟨by have := tg_lt N; positivity, ?_⟩
  rw [tg_sq_plus, tn_D_eq]
  nlinarith [mul_nonneg hP (sub_nonneg.2 (Real.cos_le_one (x 0)))]

theorem le_norm_torusN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2) :
    √((N : ℝ) + 1) - √(N : ℝ) ≤ ‖torusN N m₁ m₂ x‖ := by
  have hP := (tn_P_pos hN).le
  rw [tg_norm_eq hN hm₁ hm₂]
  refine le_trans (le_abs_self _) (Real.abs_le_sqrt ?_)
  rw [tg_sq_minus, tn_D_eq]
  nlinarith [mul_nonneg hP (sub_nonneg.2 (Real.neg_one_le_cos (x 0)))]

theorem norm_torusN_of_zero {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (x : E 2) (hx : x 0 = 0) : ‖torusN N m₁ m₂ x‖ = √((N : ℝ) + 1) + √(N : ℝ) := by
  have h := tg_lt N
  rw [tg_norm_eq hN hm₁ hm₂, ← Real.sqrt_sq (show 0 ≤ √((N : ℝ) + 1) + √(N : ℝ) by positivity),
    tg_sq_plus, tn_D_eq, hx, Real.cos_zero]
  ring_nf

theorem norm_torusN_of_pi {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (x : E 2) (hx : x 0 = π) : ‖torusN N m₁ m₂ x‖ = √((N : ℝ) + 1) - √(N : ℝ) := by
  have h := tg_lt N
  rw [tg_norm_eq hN hm₁ hm₂, ← Real.sqrt_sq (show 0 ≤ √((N : ℝ) + 1) - √(N : ℝ) by linarith),
    tg_sq_minus, tn_D_eq, hx, Real.cos_pi]
  ring_nf

/-- The ratio `max|F|/min|F| = (√(N+1) + √N)²`. -/
theorem radius_ratio (N : ℕ) :
    (√((N : ℝ) + 1) + √(N : ℝ)) / (√((N : ℝ) + 1) - √(N : ℝ)) =
      (√((N : ℝ) + 1) + √(N : ℝ)) ^ 2 := by
  have h : √((N : ℝ) + 1) - √(N : ℝ) ≠ 0 := (sub_pos.2 (tg_lt N)).ne'
  rw [div_eq_iff h]
  linear_combination (-(√((N : ℝ) + 1) + √(N : ℝ))) * (tn_r_sq N - tn_n_sq N)

/-! ### Mean curvature -/

theorem tg_al_sq {N : ℕ} (hN : 0 < N) (σ : ℝ) :
    tnal1 N σ ^ 2 + tnal2 N σ ^ 2 =
      (2 * DN N σ - (2 * N + 1)) ^ 2 / (PN N ^ 2 * DN N σ) := by
  have hD := tn_D_ne hN σ
  have hP := (tn_P_pos hN).ne'
  have h1 := tn_a_sq_add_b_sq hN σ
  unfold tna tnb at h1
  have hk : (tnκ N σ).re ^ 2 + (tnκ N σ).im ^ 2 = tnk N σ ^ 2 := by
    simp only [tnκ, Complex.re_ofReal_mul, Complex.im_ofReal_mul, tn_E_re, tn_E_im]
    linear_combination tnk N σ ^ 2 * Real.sin_sq_add_cos_sq σ
  have : tnal1 N σ ^ 2 + tnal2 N σ ^ 2 = DN N σ * tnk N σ ^ 2 := by
    unfold tnal1 tnal2
    rw [tn_sq_mul, h1, hk]
  rw [this, tnk, tnA]
  field_simp

theorem norm_meanCurv_torusN_sq {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (x : E 2) :
    ‖meanCurv (torusN N m₁ m₂) x‖ ^ 2 =
      (2 * DN N (x 0) - (2 * N + 1)) ^ 2 / (PN N ^ 2 * DN N (x 0)) +
        (m₁ - m₂) ^ 2 / (m₁ * m₂ * DN N (x 0)) := by
  have hD := tn_D_ne hN (x 0)
  have hm : m₁ * m₂ ≠ 0 := (mul_pos hm₁ hm₂).ne'
  have hP := (tn_P_pos hN).ne'
  rw [tn_meanCurv hN hm₁ hm₂ x, smul_cv, Torus.norm_sq_cv_cv (Torus.isLegFrame_psi hm₁ hm₂),
    tn_a_sq_add_b_sq hN]
  have e1 : ((m₁ - m₂) * (-tnb N (x 0) / (m₁ * m₂ * DN N (x 0)))) ^ 2 +
      ((m₁ - m₂) * (tna N (x 0) / (m₁ * m₂ * DN N (x 0)))) ^ 2 =
      (m₁ - m₂) ^ 2 * (tna N (x 0) ^ 2 + tnb N (x 0) ^ 2) / (m₁ * m₂ * DN N (x 0)) ^ 2 := by
    ring
  rw [e1, tn_a_sq_add_b_sq hN, tg_al_sq hN]
  field_simp
  try ring

/-! ### Gaussian curvature -/

/-- Gaussian curvature of a metric `E(σ) dσ² + G(σ) dτ²` (`E, G > 0`):
`K = −(EG)^{-1/2} ∂_σ(∂_σ√G / √E)`. -/
noncomputable def gaussCurvOrth (E G : ℝ → ℝ) (σ : ℝ) : ℝ :=
  -(deriv (fun s => deriv (fun s' => √(G s')) s / √(E s)) σ) / √(E σ * G σ)

theorem tg_dG {N : ℕ} (hN : 0 < N) {m : ℝ} (hm : 0 < m) (s : ℝ) :
    deriv (fun s' => √(m * DN N s')) s = m * (-(2 * PN N * Real.sin s)) / (2 * √(m * DN N s)) :=
  (((tn_hasDerivAt_D N s).const_mul m).sqrt (mul_pos hm (tn_D_pos hN s)).ne').deriv

theorem tg_ratio {N : ℕ} (hN : 0 < N) {m : ℝ} (hm : 0 < m) (s : ℝ) :
    deriv (fun s' => √(m * DN N s')) s / √(PN N ^ 2 / DN N s) = -√m * Real.sin s := by
  have hD := tn_D_pos hN s
  have hP := tn_P_pos hN
  rw [tg_dG hN hm, Real.sqrt_mul hm.le, Real.sqrt_div' _ hD.le, Real.sqrt_sq hP.le]
  have hsD : 0 < √(DN N s) := Real.sqrt_pos.2 hD
  have hc : 0 < √m := Real.sqrt_pos.2 hm
  have e : √m ^ 2 = m := Real.sq_sqrt hm.le
  generalize √(DN N s) = r at *
  generalize √m = c at *
  subst e
  field_simp

theorem tg_sqrt_EG {N : ℕ} (hN : 0 < N) {m : ℝ} (hm : 0 < m) (s : ℝ) :
    √(PN N ^ 2 / DN N s * (m * DN N s)) = PN N * √m := by
  have hD := tn_D_ne hN s
  have hP := tn_P_pos hN
  rw [show PN N ^ 2 / DN N s * (m * DN N s) = PN N ^ 2 * m by field_simp,
    Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq hP.le]

/-- `K = cos σ / P` for the metric `P²/D dσ² + m₁m₂ D dτ²` of `F_{N;m₁,m₂}` (`metric_torusN`). -/
theorem gaussCurv_torusN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (σ : ℝ) :
    gaussCurvOrth (fun s => PN N ^ 2 / DN N s) (fun s => m₁ * m₂ * DN N s) σ =
      Real.cos σ / PN N := by
  have hm := mul_pos hm₁ hm₂
  have hP := (tn_P_pos hN).ne'
  have hc : 0 < √(m₁ * m₂) := Real.sqrt_pos.2 hm
  have h : (fun s => deriv (fun s' => √(m₁ * m₂ * DN N s')) s / √(PN N ^ 2 / DN N s)) =
      fun s => -√(m₁ * m₂) * Real.sin s := funext fun s => tg_ratio hN hm s
  simp only [gaussCurvOrth]
  rw [h, ((hasDerivAt_sin σ).const_mul (-√(m₁ * m₂))).deriv, tg_sqrt_EG hN hm]
  field_simp

/-- info: 'Whitney.pd_heightN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms pd_heightN

/-- info: 'Whitney.normSq_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms normSq_torusN

/-- info: 'Whitney.heisenberg_circle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms heisenberg_circle

/-- info: 'Whitney.flowPot_eq_heightN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms flowPot_eq_heightN

/-- info: 'Whitney.norm_torusN_le' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms norm_torusN_le

/-- info: 'Whitney.le_norm_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms le_norm_torusN

/-- info: 'Whitney.norm_torusN_of_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms norm_torusN_of_zero

/-- info: 'Whitney.norm_torusN_of_pi' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms norm_torusN_of_pi

/-- info: 'Whitney.radius_ratio' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms radius_ratio

/-- info: 'Whitney.norm_meanCurv_torusN_sq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms norm_meanCurv_torusN_sq

/-- info: 'Whitney.gaussCurv_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms gaussCurv_torusN

end Whitney
