import Whitney.TorusNDouble
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv

/-!
# The Lagrangian angle of the Chen–Warren tori `F_{N;m₁,m₂}` and its periods

With the complex coordinates `cc` of `ℂ²`, `det_ℂ(∂_σF, ∂_τF) = R e^{iθ}` with `R > 0` and the continuous
angle `θ = 2 α_N(σ) + σ + (m₁ − m₂) τ`; hence `θ_σ = 2 − A/D`, `θ_τ = m₁ − m₂`, and since
`∫₀^{2π} ds/D = 2π` the Maslov indices of the generating loops are `2(1 − 2N)` and `2(m₁ − m₂)`
(Chen–Warren, proof of Theorem 2(ii) and Proposition 2(i)).
-/

set_option autoImplicit false

open Real

noncomputable section

namespace Whitney

open TorusN

variable {N : ℕ}

/-- Complex coordinates on `Amb 2`. -/
def cc (v : Amb 2) (j : Fin 2) : ℂ := (v (Sum.inl j) : ℂ) + (v (Sum.inr j) : ℂ) * Complex.I

/-- The complex determinant `det_ℂ(v, w)`. -/
def cdet (v w : Amb 2) : ℂ := cc v 0 * cc w 1 - cc v 1 * cc w 0

theorem tm_cc_add (v w : Amb 2) (j : Fin 2) : cc (v + w) j = cc v j + cc w j := by
  simp only [cc, PiLp.add_apply]; push_cast; ring

theorem tm_cc_cv (a b : ℝ) (v : Amb 2) (j : Fin 2) :
    cc (cv a b v) j = ((a : ℂ) + (b : ℂ) * Complex.I) * cc v j := by
  simp only [cc, cv, PiLp.add_apply, PiLp.smul_apply, J_inl, J_inr, smul_eq_mul]
  push_cast
  linear_combination (-(b : ℂ)) * (v (Sum.inr j) : ℂ) * Complex.I_sq

theorem tm_cc_incl_e (i j : Fin 2) :
    cc (incl (e i : E 2)) j = if i = j then 1 else 0 := by
  simp only [cc, incl_inl, incl_inr, PiLp.single_apply]
  by_cases h : j = i
  · subst h; simp
  · simp [h, Ne.symm h]

theorem tm_exp (c t : ℝ) :
    (c : ℂ) * Complex.exp ((t : ℂ) * Complex.I) = ((c * Real.cos t : ℝ) : ℂ) + ((c * Real.sin t : ℝ) : ℂ) * Complex.I := by
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  push_cast; ring

/-! ### The integral `∫₀^{2π} ds/D = 2π` -/

/-- `r = P/(N+1)`. -/
def tm_r (N : ℕ) : ℝ := PN N / (N + 1)

theorem tm_r_nonneg (N : ℕ) : 0 ≤ tm_r N :=
  div_nonneg (Real.sqrt_nonneg _) (by positivity)

theorem tm_r_pos (hN : 0 < N) : 0 < tm_r N := by
  unfold tm_r; have := tn_P_pos hN; positivity

theorem tm_r_sq (N : ℕ) : tm_r N ^ 2 * (N + 1) = N := by
  unfold tm_r
  have h := tn_P_sq N
  field_simp
  linear_combination h

theorem tm_r_lt (N : ℕ) : tm_r N < 1 := by
  have h := tm_r_sq N
  have h0 := tm_r_nonneg N
  by_contra hc
  have hc' : 1 ≤ tm_r N := not_lt.1 hc
  have h1 : 1 ≤ tm_r N ^ 2 := by nlinarith
  nlinarith [mul_nonneg (sub_nonneg.2 h1) (by positivity : (0 : ℝ) ≤ N + 1)]

theorem tm_D_eq (N : ℕ) (σ : ℝ) :
    DN N σ = (N + 1) * (1 + 2 * tm_r N * Real.cos σ + tm_r N ^ 2) := by
  have h := tm_r_sq N
  have hP : PN N = tm_r N * (N + 1) := by
    unfold tm_r; field_simp
  unfold DN
  rw [hP]
  linear_combination -h

theorem tm_denom_pos (N : ℕ) (σ : ℝ) : 0 < 1 + tm_r N * Real.cos σ := by
  have h := tm_r_lt N
  have h0 := tm_r_nonneg N
  nlinarith [Real.neg_one_le_cos σ, Real.cos_le_one σ]

theorem tm_hasDerivAt_G (N : ℕ) (σ : ℝ) :
    HasDerivAt (fun σ => σ - 2 * Real.arctan (tm_r N * Real.sin σ / (1 + tm_r N * Real.cos σ)))
      (1 / DN N σ) σ := by
  have hd := (tm_denom_pos N σ).ne'
  have hu : HasDerivAt (fun σ => tm_r N * Real.sin σ / (1 + tm_r N * Real.cos σ))
      ((tm_r N * Real.cos σ * (1 + tm_r N * Real.cos σ) -
        tm_r N * Real.sin σ * (-(tm_r N * Real.sin σ))) / (1 + tm_r N * Real.cos σ) ^ 2) σ :=
    (((hasDerivAt_sin σ).const_mul (tm_r N)).div
      (((hasDerivAt_cos σ).const_mul (tm_r N)).const_add 1) hd).congr_deriv (by ring)
  have h := (hasDerivAt_id σ).sub (hu.arctan.const_mul 2)
  refine h.congr_deriv ?_
  have hsc := Real.sin_sq_add_cos_sq σ
  have hr := tm_r_sq N
  have hpos : (0 : ℝ) < 1 + 2 * tm_r N * Real.cos σ + tm_r N ^ 2 := by
    nlinarith [tm_denom_pos N σ, sq_nonneg (tm_r N), Real.sin_sq_add_cos_sq σ]
  rw [tm_D_eq]
  have hN1 : (N : ℝ) + 1 ≠ 0 := by positivity
  have h2 : 1 + (tm_r N * Real.sin σ / (1 + tm_r N * Real.cos σ)) ^ 2 =
      (1 + 2 * tm_r N * Real.cos σ + tm_r N ^ 2) / (1 + tm_r N * Real.cos σ) ^ 2 := by
    field_simp
    linear_combination (tm_r N ^ 2) * hsc
  rw [h2]
  field_simp
  linear_combination (-2 * tm_r N ^ 2 * ((N : ℝ) + 1)) * hsc - hr

theorem integral_inv_DN (hN : 0 < N) : ∫ s in (0)..(2 * π), 1 / DN N s = 2 * π := by
  have hc : Continuous fun s => 1 / DN N s := continuous_const.div (td_cont_D N) (tn_D_ne hN)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt
    (f := fun σ => σ - 2 * Real.arctan (tm_r N * Real.sin σ / (1 + tm_r N * Real.cos σ)))
    (fun x _ => tm_hasDerivAt_G N x) (hc.intervalIntegrable _ _)]
  simp

theorem argN_two_pi (hN : 0 < N) : argN N (2 * π) = -(2 * N * π) := by
  have hc : Continuous fun s => 1 / DN N s := continuous_const.div (td_cont_D N) (tn_D_ne hN)
  have h1 : ∀ s, PN N * Real.cos s / DN N s = 1 / 2 - (tnA N / 2) * (1 / DN N s) := by
    intro s
    have hD := tn_D_ne hN s
    have e : 2 * (PN N * Real.cos s) = DN N s - tnA N := by rw [tn_D_eq]; ring
    rw [show PN N * Real.cos s = (DN N s - tnA N) / 2 by linarith [e]]
    field_simp
  unfold argN
  simp only [h1]
  rw [intervalIntegral.integral_sub intervalIntegrable_const
    ((hc.const_mul _).intervalIntegrable _ _), intervalIntegral.integral_const_mul,
    integral_inv_DN hN]
  simp only [intervalIntegral.integral_const, tnA]
  simp
  ring

/-! ### Complex coordinates of the frame -/

theorem tm_cc_psi_zero (m₁ m₂ τ : ℝ) :
    cc (Torus.psi m₁ m₂ τ) 0 = (Torus.k₂ m₁ m₂ : ℂ) * tn_E (m₁ * τ) := by
  simp only [Torus.psi, tm_cc_add, tm_cc_cv, tm_cc_incl_e]
  simp only [tn_E, tm_exp, if_true]
  simp

theorem tm_cc_psi_one (m₁ m₂ τ : ℝ) :
    cc (Torus.psi m₁ m₂ τ) 1 = (Torus.k₁ m₁ m₂ : ℂ) * tn_E (-(m₂ * τ)) := by
  simp only [Torus.psi, tm_cc_add, tm_cc_cv, tm_cc_incl_e]
  simp only [tn_E]
  rw [tm_exp]
  simp [Real.cos_neg, Real.sin_neg]

theorem tm_cc_psi1_zero (m₁ m₂ τ : ℝ) :
    cc (Torus.psi1 m₁ m₂ τ) 0 = Complex.I * m₁ * Torus.k₂ m₁ m₂ * tn_E (m₁ * τ) := by
  simp only [Torus.psi1, tm_cc_add, tm_cc_cv, tm_cc_incl_e]
  simp only [tn_E]
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  simp
  push_cast
  linear_combination (-((Torus.k₂ m₁ m₂ : ℂ) * m₁ * Complex.sin ((m₁ : ℂ) * τ))) * Complex.I_sq

theorem tm_cc_psi1_one (m₁ m₂ τ : ℝ) :
    cc (Torus.psi1 m₁ m₂ τ) 1 = -(Complex.I * m₂ * Torus.k₁ m₁ m₂ * tn_E (-(m₂ * τ))) := by
  simp only [Torus.psi1, tm_cc_add, tm_cc_cv, tm_cc_incl_e]
  simp only [tn_E]
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  simp [Real.cos_neg, Real.sin_neg]
  push_cast
  linear_combination (-((Torus.k₁ m₁ m₂ : ℂ) * m₂ * Complex.sin ((m₂ : ℂ) * τ))) * Complex.I_sq

/-- The continuous Lagrangian angle `θ = 2 α_N(σ) + σ + (m₁ − m₂) τ` of `F_{N;m₁,m₂}`. -/
noncomputable def lagAngleN (N : ℕ) (m₁ m₂ : ℝ) (x : E 2) : ℝ :=
  2 * argN N (x 0) + x 0 + (m₁ - m₂) * x 1

theorem tm_re_im (c : ℂ) : (c.re : ℂ) + (c.im : ℂ) * Complex.I = c := Complex.re_add_im c

theorem cdet_torusN {m₁ m₂ : ℝ} (hN : 0 < N) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2) :
    ∃ R : ℝ, 0 < R ∧ cdet (dX (torusN N m₁ m₂) x 0) (dX (torusN N m₁ m₂) x 1) =
      R * Complex.exp (lagAngleN N m₁ m₂ x * Complex.I) := by
  obtain ⟨r, hr, hz0⟩ := td_z_zero hN
  have hz := zN_eq_exp hN (x 0)
  rw [hz0, Complex.exp_add, ← Complex.ofReal_exp] at hz
  set L : ℝ := ∫ s in (0)..(x 0), -(PN N * Real.sin s / DN N s) with hL
  have hk₁ : 0 < Torus.k₁ m₁ m₂ := Real.sqrt_pos.2 (by positivity)
  have hk₂ : 0 < Torus.k₂ m₁ m₂ := Real.sqrt_pos.2 (by positivity)
  have hP := tn_P_pos hN
  have hD := tn_D_pos hN (x 0)
  refine ⟨(m₁ + m₂) * Torus.k₁ m₁ m₂ * Torus.k₂ m₁ m₂ * (PN N / DN N (x 0)) *
    (r * Real.exp L) ^ 2, by positivity, ?_⟩
  rw [torusN_eq, dX_prof_zero (tn_hasDerivAt_a hN) (tn_hasDerivAt_b hN) (Torus.hasDerivAt_psi m₁ m₂),
    dX_prof_one (tn_hasDerivAt_a hN) (tn_hasDerivAt_b hN) (Torus.hasDerivAt_psi m₁ m₂)]
  unfold cdet
  simp only [prof, tm_cc_cv, tm_cc_psi_zero, tm_cc_psi_one, tm_cc_psi1_zero, tm_cc_psi1_one]
  have e1 : (tna1 N (x 0) : ℂ) + (tnb1 N (x 0) : ℂ) * Complex.I = zN N (x 0) * tnq N (x 0) :=
    tm_re_im _
  have e2 : (tna N (x 0) : ℂ) + (tnb N (x 0) : ℂ) * Complex.I = zN N (x 0) := tm_re_im _
  rw [e1, e2]
  have eθ : Complex.exp ((lagAngleN N m₁ m₂ x : ℝ) * Complex.I) =
      Complex.exp ((argN N (x 0) : ℂ) * Complex.I) * Complex.exp ((argN N (x 0) : ℂ) * Complex.I) *
        tn_E (x 0) * (tn_E (m₁ * x 1) * tn_E (-(m₂ * x 1))) := by
    simp only [tn_E, ← Complex.exp_add]
    congr 1
    unfold lagAngleN
    push_cast
    ring
  rw [eθ, hz]
  have hq : tnq N (x 0) = ((PN N / DN N (x 0) : ℝ) : ℂ) * (Complex.I * tn_E (x 0)) := rfl
  rw [hq]
  generalize Complex.exp ((argN N (x 0) : ℂ) * Complex.I) = ea
  generalize tn_E (x 0) = Es
  generalize tn_E (m₁ * x 1) = E1
  generalize tn_E (-(m₂ * x 1)) = E2
  push_cast
  linear_combination (-(((r : ℂ) * Complex.exp (L : ℂ) * ea) ^ 2 * ((PN N : ℂ) / (DN N (x 0) : ℂ)) * Es *
    (Torus.k₁ m₁ m₂ : ℂ) * (Torus.k₂ m₁ m₂ : ℂ) * E1 * E2 * ((m₁ : ℂ) + m₂))) * Complex.I_sq

/-! ### Derivatives of the angle -/

theorem tm_pd_angle {G : ℝ → ℝ} {G' : ℝ} (c : ℝ) (x : E 2) (hG : HasDerivAt G G' (x 0))
    (j : Fin 2) :
    pd (fun y : E 2 => G (y 0) + c * y 1) j x = if j = 0 then G' else c := by
  have h : HasFDerivAt (fun y : E 2 => G (y 0) + c * y 1)
      (G' • (EuclideanSpace.proj 0 : E 2 →L[ℝ] ℝ) + c • (EuclideanSpace.proj 1 : E 2 →L[ℝ] ℝ)) x :=
    (hG.comp_hasFDerivAt x (EuclideanSpace.proj (0 : Fin 2) : E 2 →L[ℝ] ℝ).hasFDerivAt).add
      (((EuclideanSpace.proj (1 : Fin 2) : E 2 →L[ℝ] ℝ).hasFDerivAt).const_mul c)
  rw [pd, h.fderiv]
  fin_cases j <;> simp

theorem tm_lagAngleN_eq (N : ℕ) (m₁ m₂ : ℝ) :
    lagAngleN N m₁ m₂ = fun y : E 2 => (fun σ => 2 * argN N σ + σ) (y 0) + (m₁ - m₂) * y 1 := rfl

theorem pd_lagAngleN_zero (hN : 0 < N) (m₁ m₂ : ℝ) (x : E 2) :
    pd (lagAngleN N m₁ m₂) 0 x = 2 - (2 * N + 1) / DN N (x 0) := by
  have hG : HasDerivAt (fun σ => 2 * argN N σ + σ) (2 * td_f N (x 0) + 1) (x 0) :=
    ((td_hasDerivAt_arg hN (x 0)).const_mul 2).add (hasDerivAt_id (x 0))
  rw [tm_lagAngleN_eq, tm_pd_angle _ x hG, if_pos rfl]
  have hD := tn_D_ne hN (x 0)
  have e : 2 * (PN N * Real.cos (x 0)) = DN N (x 0) - (2 * N + 1) := by
    rw [tn_D_eq, tnA]; ring
  unfold td_f
  rw [show PN N * Real.cos (x 0) = (DN N (x 0) - (2 * N + 1)) / 2 by linarith [e]]
  field_simp
  ring

theorem tm_argN_deriv (N : ℕ) (σ : ℝ) : ∃ d, HasDerivAt (argN N) d σ := by
  rcases Nat.eq_zero_or_pos N with rfl | hN
  · refine ⟨0, ?_⟩
    have : argN 0 = fun _ => 0 := by
      funext s; simp [argN, PN]
    rw [this]; exact hasDerivAt_const _ _
  · exact ⟨_, td_hasDerivAt_arg hN σ⟩

theorem pd_lagAngleN_one (N : ℕ) (m₁ m₂ : ℝ) (x : E 2) : pd (lagAngleN N m₁ m₂) 1 x = m₁ - m₂ := by
  obtain ⟨d, hd⟩ := tm_argN_deriv N (x 0)
  have hG : HasDerivAt (fun σ => 2 * argN N σ + σ) (2 * d + 1) (x 0) :=
    (hd.const_mul 2).add (hasDerivAt_id (x 0))
  rw [tm_lagAngleN_eq, tm_pd_angle _ x hG, if_neg (by decide)]

/-! ### Maslov indices -/

/-- The Maslov indices `(2(1 − 2N), 2(m₁ − m₂))`: the increase of `θ / π` along the two generating
loops (expanded form). -/
theorem maslov_torusN (hN : 0 < N) (m₁ m₂ : ℝ) (σ τ : ℝ) :
    (2 * argN N (2 * π) + 2 * π + (m₁ - m₂) * τ - (2 * argN N 0 + 0 + (m₁ - m₂) * τ)) / π =
      2 * (1 - 2 * N) ∧
    (2 * argN N σ + σ + (m₁ - m₂) * (τ + 2 * π) - (2 * argN N σ + σ + (m₁ - m₂) * τ)) / π =
      2 * (m₁ - m₂) := by
  have h0 : argN N 0 = 0 := by simp [argN]
  have hπ := Real.pi_pos.ne'
  constructor
  · rw [argN_two_pi hN, h0]
    field_simp
    ring
  · field_simp
    ring

/-- The Maslov indices of the two generating loops, stated for `lagAngleN` on points of `E 2`. -/
theorem maslov_torusN_E (hN : 0 < N) (m₁ m₂ : ℝ) (x y : E 2) :
    (x 0 = 0 → y 0 = 2 * π → x 1 = y 1 →
      (lagAngleN N m₁ m₂ y - lagAngleN N m₁ m₂ x) / π = 2 * (1 - 2 * N)) ∧
    (x 0 = y 0 → y 1 = x 1 + 2 * π →
      (lagAngleN N m₁ m₂ y - lagAngleN N m₁ m₂ x) / π = 2 * (m₁ - m₂)) := by
  have h := maslov_torusN hN m₁ m₂ (x 0) (x 1)
  refine ⟨fun hx hy hτ => ?_, fun hσ hτ => ?_⟩
  · have := (maslov_torusN hN m₁ m₂ 0 (x 1)).1
    unfold lagAngleN
    rw [hx, hy, ← hτ]
    exact this
  · have := (maslov_torusN hN m₁ m₂ (x 0) (x 1)).2
    unfold lagAngleN
    rw [← hσ, hτ]
    exact this

/-- info: 'Whitney.cdet_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms cdet_torusN

/-- info: 'Whitney.pd_lagAngleN_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms pd_lagAngleN_zero

/-- info: 'Whitney.pd_lagAngleN_one' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms pd_lagAngleN_one

/-- info: 'Whitney.integral_inv_DN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms integral_inv_DN

/-- info: 'Whitney.argN_two_pi' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms argN_two_pi

/-- info: 'Whitney.maslov_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms maslov_torusN

/-- info: 'Whitney.maslov_torusN_E' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms maslov_torusN_E

end Whitney
