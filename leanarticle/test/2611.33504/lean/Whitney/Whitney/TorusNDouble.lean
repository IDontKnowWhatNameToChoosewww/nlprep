import Whitney.TorusN
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Topology.Order.IntermediateValue

/-!
# Double points of the Chen–Warren tori `F_{N;m₁,m₂}`

`z_N(2π − σ) = conj z_N(σ)`, and `z_N(σ) = z_N(0) exp(ℓ(σ) + i α(σ))` with `α(σ) = ∫₀^σ P cos s/D`.
Since `α(π/2) > 0 > α(π)` there is `σ₀ ∈ (π/2, π)` with `α(σ₀) = 0`, so `z_N(σ₀)` is real and
`z_N(2π − σ₀) = z_N(σ₀)`: the tori have double points whose Legendrian heights differ by
`2 P sin σ₀ > 0` (Chen–Warren, Prop. 2(iii)).
-/

set_option autoImplicit false

open Real

noncomputable section

namespace Whitney

open TorusN

variable {N : ℕ}

/-- The integrand `P cos s / D(s)` of the argument. -/
def td_f (N : ℕ) (s : ℝ) : ℝ := PN N * Real.cos s / DN N s

/-- The integrand `-(P sin s / D(s))` of the logarithm of the modulus. -/
def td_g (N : ℕ) (s : ℝ) : ℝ := -(PN N * Real.sin s / DN N s)

theorem td_cont_D (N : ℕ) : Continuous (DN N) :=
  continuous_iff_continuousAt.2 fun σ => (tn_hasDerivAt_D N σ).continuousAt

theorem td_cont_f (hN : 0 < N) : Continuous (td_f N) := by
  unfold td_f
  exact (continuous_const.mul Real.continuous_cos).div (td_cont_D N) (tn_D_ne hN)

theorem td_cont_g (hN : 0 < N) : Continuous (td_g N) := by
  unfold td_g
  exact ((continuous_const.mul Real.continuous_sin).div (td_cont_D N) (tn_D_ne hN)).neg

theorem zN_two_pi_sub (N : ℕ) (σ : ℝ) : zN N (2 * π - σ) = (starRingEnd ℂ) (zN N σ) := by
  have h : Complex.exp (((2 * π - σ : ℝ) : ℂ) * Complex.I) =
      (starRingEnd ℂ) (Complex.exp ((σ : ℂ) * Complex.I)) := by
    rw [← Complex.exp_conj]
    have e1 : (starRingEnd ℂ) ((σ : ℂ) * Complex.I) = -((σ : ℂ) * Complex.I) := by
      simp [map_mul, Complex.conj_ofReal, Complex.conj_I]
    rw [e1]
    have e2 : ((2 * π - σ : ℝ) : ℂ) * Complex.I =
        2 * π * Complex.I + -((σ : ℂ) * Complex.I) := by
      push_cast; ring
    rw [e2, Complex.exp_add, Complex.exp_two_pi_mul_I, one_mul]
  unfold zN
  rw [h]
  simp only [map_div₀, map_pow, map_add, map_mul, Complex.conj_ofReal]

/-- The continuous argument of `z_N`, `α_N(σ) = ∫₀^σ P cos s / D(s) ds`. -/
noncomputable def argN (N : ℕ) (σ : ℝ) : ℝ := ∫ s in (0)..σ, PN N * Real.cos s / DN N s

theorem td_argN_eq (N : ℕ) (σ : ℝ) : argN N σ = ∫ s in (0)..σ, td_f N s := rfl

theorem td_hasDerivAt_arg (hN : 0 < N) (σ : ℝ) : HasDerivAt (argN N) (td_f N σ) σ :=
  ((td_cont_f hN).integral_hasStrictDerivAt 0 σ).hasDerivAt

theorem td_hasDerivAt_log (hN : 0 < N) (σ : ℝ) :
    HasDerivAt (fun σ => ∫ s in (0)..σ, td_g N s) (td_g N σ) σ :=
  ((td_cont_g hN).integral_hasStrictDerivAt 0 σ).hasDerivAt

theorem td_q_eq (N : ℕ) (σ : ℝ) :
    tnq N σ = ((td_g N σ : ℝ) : ℂ) + ((td_f N σ : ℝ) : ℂ) * Complex.I := by
  unfold tnq td_g td_f
  rw [tn_E_eq]
  simp only [Complex.ofReal_div, Complex.ofReal_neg, Complex.ofReal_mul]
  linear_combination ((PN N : ℂ) / (DN N σ : ℂ) * (Real.sin σ : ℂ)) * Complex.I_sq

theorem zN_eq_exp (hN : 0 < N) (σ : ℝ) :
    zN N σ = zN N 0 * Complex.exp ((∫ s in (0)..σ, -(PN N * Real.sin s / DN N s) : ℝ) +
      argN N σ * Complex.I) := by
  set L : ℝ → ℝ := fun σ => ∫ s in (0)..σ, td_g N s with hL
  set X : ℝ → ℂ := fun σ => (L σ : ℂ) + (argN N σ : ℂ) * Complex.I with hX
  have hXd : ∀ σ, HasDerivAt X (((td_g N σ : ℝ) : ℂ) + ((td_f N σ : ℝ) : ℂ) * Complex.I) σ := by
    intro σ
    exact ((td_hasDerivAt_log hN σ).ofReal_comp).add
      (((td_hasDerivAt_arg hN σ).ofReal_comp).mul_const Complex.I)
  set G : ℝ → ℂ := fun σ => zN N σ * Complex.exp (-X σ) with hG
  have hGd : ∀ σ, HasDerivAt G 0 σ := by
    intro σ
    have h1 := (tn_hasDerivAt_z hN σ).mul ((hXd σ).neg.cexp)
    refine h1.congr_deriv ?_
    rw [td_q_eq]
    ring
  have hconst : G σ = G 0 :=
    is_const_of_deriv_eq_zero (fun x => (hGd x).differentiableAt) (fun x => (hGd x).deriv) σ 0
  have hX0 : X 0 = 0 := by simp [hX, hL, argN]
  have h0 : G 0 = zN N 0 := by simp [hG, hX0]
  have : zN N σ = G σ * Complex.exp (X σ) := by
    simp only [hG]
    rw [mul_assoc, ← Complex.exp_add]
    simp
  rw [this, hconst, h0]
  simp only [hX, hL, td_g]

theorem td_z_zero (hN : 0 < N) : ∃ r : ℝ, 0 < r ∧ zN N 0 = (r : ℂ) := by
  have h1 : 0 < Real.sqrt ((N : ℝ) + 1) := Real.sqrt_pos.2 (by positivity)
  have h2 : 0 < Real.sqrt (N : ℝ) := Real.sqrt_pos.2 (by exact_mod_cast hN)
  refine ⟨(Real.sqrt ((N : ℝ) + 1) + Real.sqrt N) ^ (N + 1) /
    (Real.sqrt N + Real.sqrt ((N : ℝ) + 1)) ^ N, by positivity, ?_⟩
  unfold zN
  push_cast
  simp

theorem td_D_swap (N : ℕ) (s : ℝ) : DN N (π - s) = tnA N - 2 * PN N * Real.cos s := by
  rw [tn_D_eq, Real.cos_pi_sub]; ring

theorem td_f_swap (N : ℕ) (s : ℝ) : td_f N (π - s) = -(PN N * Real.cos s / DN N (π - s)) := by
  unfold td_f
  rw [Real.cos_pi_sub]
  ring

theorem argN_pi_half_pos (hN : 0 < N) : 0 < argN N (π / 2) := by
  rw [td_argN_eq]
  refine intervalIntegral.intervalIntegral_pos_of_pos_on
    ((td_cont_f hN).intervalIntegrable _ _) (fun s hs => ?_) (by positivity)
  have hc : 0 < Real.cos s := Real.cos_pos_of_mem_Ioo ⟨by linarith [hs.1, Real.pi_pos], hs.2⟩
  unfold td_f
  exact div_pos (mul_pos (tn_P_pos hN) hc) (tn_D_pos hN s)

theorem argN_pi_neg (hN : 0 < N) : argN N π < 0 := by
  have hf := td_cont_f hN
  have hsplit : argN N π = (∫ s in (0)..(π / 2), td_f N s) + ∫ s in (π / 2)..π, td_f N s :=
    (intervalIntegral.integral_add_adjacent_intervals (hf.intervalIntegrable _ _)
      (hf.intervalIntegrable _ _)).symm
  have hsw : (∫ s in (π / 2)..π, td_f N s) = ∫ s in (0)..(π / 2), td_f N (π - s) := by
    rw [intervalIntegral.integral_comp_sub_left (fun s => td_f N s) π]
    congr 1 <;> ring
  have hfs : Continuous fun s => td_f N (π - s) := hf.comp (continuous_const.sub continuous_id)
  have hsum : argN N π = ∫ s in (0)..(π / 2), (td_f N s + td_f N (π - s)) := by
    rw [hsplit, hsw, intervalIntegral.integral_add (hf.intervalIntegrable _ _)
      (hfs.intervalIntegrable _ _)]
  have hpos : 0 < ∫ s in (0)..(π / 2), -(td_f N s + td_f N (π - s)) := by
    refine intervalIntegral.intervalIntegral_pos_of_pos_on
      ((hf.add hfs).neg.intervalIntegrable _ _) (fun s hs => ?_) (by positivity)
    have hc : 0 < Real.cos s := Real.cos_pos_of_mem_Ioo ⟨by linarith [hs.1, Real.pi_pos], hs.2⟩
    have hP := tn_P_pos hN
    have hD := tn_D_pos hN s
    have hD' := tn_D_pos hN (π - s)
    have hlt : DN N (π - s) < DN N s := by
      rw [td_D_swap, tn_D_eq]; nlinarith
    rw [td_f_swap]
    unfold td_f
    have : PN N * Real.cos s / DN N s < PN N * Real.cos s / DN N (π - s) :=
      div_lt_div_of_pos_left (mul_pos hP hc) hD' hlt
    linarith
  rw [hsum]
  rw [intervalIntegral.integral_neg] at hpos
  linarith

theorem td_exists_zero (hN : 0 < N) : ∃ σ₀ ∈ Set.Ioo (π / 2) π, argN N σ₀ = 0 := by
  have hc : Continuous (argN N) :=
    continuous_iff_continuousAt.2 fun σ => (td_hasDerivAt_arg hN σ).continuousAt
  have h1 := argN_pi_half_pos hN
  have h2 := argN_pi_neg hN
  obtain ⟨σ₀, hσ, h0⟩ := intermediate_value_Icc' (by linarith [Real.pi_pos] : π / 2 ≤ π)
    hc.continuousOn (show (0 : ℝ) ∈ Set.Icc (argN N π) (argN N (π / 2)) from ⟨h2.le, h1.le⟩)
  refine ⟨σ₀, ⟨lt_of_le_of_ne hσ.1 ?_, lt_of_le_of_ne hσ.2 ?_⟩, h0⟩
  · rintro rfl
    linarith
  · rintro rfl
    linarith

/-- **Double points with positive primitive difference** (Prop. 2(iii)): there is `σ_N ∈ (π/2, π)`
such that `F(σ_N, τ) = F(2π − σ_N, τ)` for every `τ`, and the Legendrian height `φ_N = P sin σ`
(`= 2 f_N`) differs by `2 P sin σ_N > 0` between the two preimages. -/
theorem torusN_double_point (hN : 0 < N) (m₁ m₂ : ℝ) :
    ∃ σ₀ ∈ Set.Ioo (π / 2) π, ∀ x y : E 2, x 0 = σ₀ → y 0 = 2 * π - σ₀ → x 1 = y 1 →
      torusN N m₁ m₂ x = torusN N m₁ m₂ y ∧ x ≠ y ∧
      0 < PN N * Real.sin (x 0) - PN N * Real.sin (y 0) := by
  obtain ⟨σ₀, hσ, h0⟩ := td_exists_zero hN
  refine ⟨σ₀, hσ, fun x y hx hy hτ => ?_⟩
  obtain ⟨r, -, hr⟩ := td_z_zero hN
  have hz : zN N (2 * π - σ₀) = zN N σ₀ := by
    have e := zN_eq_exp hN σ₀
    rw [h0, hr] at e
    simp only [Complex.ofReal_zero, zero_mul, add_zero] at e
    rw [zN_two_pi_sub, e, ← Complex.ofReal_exp, ← Complex.ofReal_mul]
    rw [Complex.conj_ofReal]
  refine ⟨?_, ?_, ?_⟩
  · simp only [torusN, prof, hx, hy, hτ, hz]
  · intro h
    have h0' := congrArg (fun v : E 2 => v 0) h
    simp only [hx, hy] at h0'
    linarith [hσ.2]
  · rw [hx, hy, Real.sin_two_pi_sub]
    have hs : 0 < Real.sin σ₀ :=
      Real.sin_pos_of_pos_of_lt_pi (by linarith [hσ.1, Real.pi_pos]) hσ.2
    have := mul_pos (tn_P_pos hN) hs
    linarith

/-- info: 'Whitney.zN_two_pi_sub' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms zN_two_pi_sub

/-- info: 'Whitney.zN_eq_exp' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms zN_eq_exp

/-- info: 'Whitney.argN_pi_neg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms argN_pi_neg

/-- info: 'Whitney.torusN_double_point' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_double_point

end Whitney
