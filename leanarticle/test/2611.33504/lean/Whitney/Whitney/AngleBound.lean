import Whitney.ZeroEstimates
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.InnerProductSpace.Calculus

set_option autoImplicit false

/-!
# The angle `ϑ = arg(½|X|² + iφ)` near a zero (coordinates)

With the hypotheses of `ZeroEstimates` (`X` smooth immersion, Lagrangian at `y₀`, `X y₀ = 0`,
`φ` a height with `φ y₀ = 0`), put `a = ½|X|²`, `ρ = a² + φ²`, `ϑ = arg(a + iφ)`. Near `y₀`
(with `r = ‖y − y₀‖`):

* `rho_bounds`: `c r⁴ ≤ ρ ≤ C r⁴`;
* `fderiv_rho_le`: `|Dρ| ≤ C r³`;
* `fderiv_angle_le`: for `y ≠ y₀`, `|Dϑ| ≤ C` and `|ϑ| ≤ C r`.

This is the statement "ϑ is Lipschitz near `x₀`" in the proof of Proposition 1(ii) of Chen–Warren.
-/

open Filter Topology Metric
open scoped ContDiff RealInnerProductSpace

noncomputable section

namespace Whitney

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- `a = ½|X|²`. -/
def ab_a (X : EI ι → AmbI ι) (y : EI ι) : ℝ := ‖X y‖ ^ 2 / 2

/-- `ρ = a² + φ² = |ζ|²`. -/
def ab_rho (X : EI ι → AmbI ι) (φ : EI ι → ℝ) (y : EI ι) : ℝ := ab_a X y ^ 2 + φ y ^ 2

/-- `ϑ = arg ζ`, `ζ = a + iφ`. -/
def ab_theta (X : EI ι → AmbI ι) (φ : EI ι → ℝ) (y : EI ι) : ℝ :=
  Complex.arg ((ab_a X y : ℂ) + (φ y : ℂ) * Complex.I)

variable {X : EI ι → AmbI ι} {y₀ : EI ι} {U : Set (EI ι)} {φ : EI ι → ℝ}

theorem ab_bounds (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : IsImmersionAt X y₀) (hL : IsLagrangianAt X y₀) (h0 : X y₀ = 0)
    (hφs : ContDiffOn ℝ ∞ φ U)
    (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) (hφ0 : φ y₀ = 0) :
    ∃ c C δ : ℝ, 0 < c ∧ 0 < C ∧ 0 < δ ∧ δ ≤ 1 ∧ ∀ y, ‖y - y₀‖ < δ →
      y ∈ U ∧ c * ‖y - y₀‖ ≤ ‖X y‖ ∧ ‖X y‖ ≤ C * ‖y - y₀‖ ∧ ‖fderiv ℝ X y‖ ≤ C ∧
      ‖fderiv ℝ φ y‖ ≤ C * ‖y - y₀‖ ^ 2 ∧ |φ y| ≤ C * ‖y - y₀‖ ^ 3 := by
  obtain ⟨c, δ1, hc, hδ1, h1⟩ := norm_ge_near_zero hU hy₀ hX hI h0
  obtain ⟨C1, δ2, hδ2, h2⟩ := norm_le_near_zero hU hy₀ hX h0
  obtain ⟨C2, δ3, hδ3, h3⟩ := fderiv_height_le hU hy₀ hX hL h0 hφ
  obtain ⟨C3, δ4, hδ4, h4⟩ := height_le hU hy₀ hX hφs hL h0 hφ hφ0
  obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 hU y₀ hy₀
  refine ⟨c, max (max (max C1 C2) C3) 1, min (min (min δ1 δ2) (min δ3 δ4)) (min ε 1), hc,
    lt_max_of_lt_right one_pos,
    lt_min (lt_min (lt_min hδ1 hδ2) (lt_min hδ3 hδ4)) (lt_min hε one_pos),
    (min_le_right _ _).trans (min_le_right _ _), fun y hy => ?_⟩
  simp only [lt_min_iff] at hy
  obtain ⟨⟨⟨a1, a2⟩, a3, a4⟩, a5, a6⟩ := hy
  have hr0 : 0 ≤ ‖y - y₀‖ := norm_nonneg _
  have hC1 : C1 ≤ max (max (max C1 C2) C3) 1 :=
    le_trans (le_trans (le_max_left _ _) (le_max_left _ _)) (le_max_left _ _)
  have hC2 : C2 ≤ max (max (max C1 C2) C3) 1 :=
    le_trans (le_trans (le_max_right _ _) (le_max_left _ _)) (le_max_left _ _)
  have hC3 : C3 ≤ max (max (max C1 C2) C3) 1 :=
    le_trans (le_max_right _ _) (le_max_left _ _)
  refine ⟨hball (by rw [mem_ball, dist_eq_norm]; exact a5), h1 y a1, ?_, ?_, ?_, ?_⟩
  · exact (h2 y a2).1.trans (mul_le_mul_of_nonneg_right hC1 hr0)
  · exact (h2 y a2).2.trans hC1
  · exact (h3 y a3).trans (mul_le_mul_of_nonneg_right hC2 (by positivity))
  · exact (h4 y a4).trans (mul_le_mul_of_nonneg_right hC3 (by positivity))

theorem ab_norm_da (x : AmbI ι) (L : EI ι →L[ℝ] AmbI ι) :
    ‖(innerSL ℝ x).comp L‖ ≤ ‖x‖ * ‖L‖ := by
  refine (ContinuousLinearMap.opNorm_comp_le _ _).trans ?_
  rw [innerSL_apply_norm]

theorem ab_hasFDerivAt_a {y : EI ι} (hd : DifferentiableAt ℝ X y) :
    HasFDerivAt (ab_a X) ((innerSL ℝ (X y)).comp (fderiv ℝ X y)) y := by
  have h := (hd.hasFDerivAt.norm_sq).const_mul (1 / 2 : ℝ)
  have e : ab_a X = fun z => (1 / 2 : ℝ) * ‖X z‖ ^ 2 := by
    funext z; simp only [ab_a]; ring
  rw [e]
  refine h.congr_fderiv ?_
  ext v
  simp [two_smul]
  ring

theorem ab_hasFDerivAt_rho {y : EI ι} (hd : DifferentiableAt ℝ X y)
    (hdφ : DifferentiableAt ℝ φ y) :
    HasFDerivAt (ab_rho X φ)
      ((2 * ab_a X y) • ((innerSL ℝ (X y)).comp (fderiv ℝ X y)) + (2 * φ y) • fderiv ℝ φ y) y := by
  have ha := ab_hasFDerivAt_a hd
  have hp := hdφ.hasFDerivAt
  have h := (ha.mul ha).add (hp.mul hp)
  have e : ab_rho X φ = fun z => ab_a X z * ab_a X z + φ z * φ z := by
    funext z; simp [ab_rho, sq]
  rw [e]
  refine h.congr_fderiv ?_
  ext v
  simp
  ring

theorem ab_abs_arctan_le (x : ℝ) : |Real.arctan x| ≤ |x| := by
  have hx := Real.arctan_mem_Ioo x
  have ht := Real.tan_arctan x
  rcases lt_trichotomy (Real.arctan x) 0 with h | h | h
  · have := Real.lt_tan (x := -Real.arctan x) (by linarith) (by linarith [hx.1])
    rw [Real.tan_neg, ht] at this
    rw [abs_of_neg h]
    linarith [neg_le_abs x]
  · rw [h]; simp
  · have := Real.lt_tan h hx.2
    rw [ht] at this
    rw [abs_of_pos h]
    linarith [le_abs_self x]

theorem ab_arg_eq (a b : ℝ) (ha : 0 < a) :
    Complex.arg ((a : ℂ) + (b : ℂ) * Complex.I) = Real.arctan (b / a) := by
  have hre : (((a : ℂ) + (b : ℂ) * Complex.I)).re = a := by simp
  have him : (((a : ℂ) + (b : ℂ) * Complex.I)).im = b := by simp
  have hx := (Complex.abs_arg_lt_pi_div_two_iff (z := (a : ℂ) + (b : ℂ) * Complex.I)).2
    (Or.inl (by rw [hre]; exact ha))
  have ht := Complex.tan_arg ((a : ℂ) + (b : ℂ) * Complex.I)
  rw [hre, him] at ht
  exact (Real.arctan_eq_of_tan_eq ht (abs_lt.1 hx)).symm

theorem ab_t1 {x K m r A : ℝ} (hx : 0 ≤ x) (hxK : x ≤ K * r ^ 4) (hK : 0 ≤ K) (hm : 0 < m)
    (hr : 0 < r) (hA : m * r ^ 2 ≤ A) : x * (A ^ 2)⁻¹ ≤ K / m ^ 2 := by
  have hA2 : m ^ 2 * r ^ 4 ≤ A ^ 2 := by
    have := pow_le_pow_left₀ (by positivity) hA 2
    calc m ^ 2 * r ^ 4 = (m * r ^ 2) ^ 2 := by ring
      _ ≤ _ := this
  have hpos : 0 < m ^ 2 * r ^ 4 := by positivity
  rw [← div_eq_mul_inv]
  calc x / A ^ 2 ≤ (K * r ^ 4) / (m ^ 2 * r ^ 4) :=
        div_le_div₀ (by positivity) hxK hpos hA2
    _ = K / m ^ 2 := by field_simp

theorem ab_t2 {x K m r A : ℝ} (hx : 0 ≤ x) (hxK : x ≤ K * r ^ 2) (hK : 0 ≤ K) (hm : 0 < m)
    (hr : 0 < r) (hA : m * r ^ 2 ≤ A) : x * A⁻¹ ≤ K / m := by
  have hpos : 0 < m * r ^ 2 := by positivity
  rw [← div_eq_mul_inv]
  calc x / A ≤ (K * r ^ 2) / (m * r ^ 2) := div_le_div₀ (by positivity) hxK hpos hA
    _ = K / m := by field_simp

theorem ab_t3 {x K m r A : ℝ} (hx : 0 ≤ x) (hxK : x ≤ K * r ^ 3) (hK : 0 ≤ K) (hm : 0 < m)
    (hr : 0 < r) (hA : m * r ^ 2 ≤ A) : x * A⁻¹ ≤ (K / m) * r := by
  have hpos : 0 < m * r ^ 2 := by positivity
  rw [← div_eq_mul_inv]
  calc x / A ≤ (K * r ^ 3) / (m * r ^ 2) := div_le_div₀ (by positivity) hxK hpos hA
    _ = (K / m) * r := by field_simp

/-- Near a zero, `ζ ≠ 0` off `y₀`, and `ρ ≥ c r⁴`, `ρ ≤ C r⁴`. -/
theorem rho_bounds (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : IsImmersionAt X y₀) (hL : IsLagrangianAt X y₀) (h0 : X y₀ = 0)
    (hφs : ContDiffOn ℝ ∞ φ U)
    (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) (hφ0 : φ y₀ = 0) :
    ∃ c C δ : ℝ, 0 < c ∧ 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ →
      c * ‖y - y₀‖ ^ 4 ≤ ab_rho X φ y ∧ ab_rho X φ y ≤ C * ‖y - y₀‖ ^ 4 := by
  obtain ⟨c, C, δ, hc, hC, hδ, hδ1, hb⟩ := ab_bounds hU hy₀ hX hI hL h0 hφs hφ hφ0
  refine ⟨(c ^ 2 / 2) ^ 2, (C ^ 2 / 2) ^ 2 + C ^ 2, δ, by positivity, hδ, fun y hy => ?_⟩
  obtain ⟨-, h1, h2, -, -, h4⟩ := hb y hy
  have hr0 : 0 ≤ ‖y - y₀‖ := norm_nonneg _
  have hr1 : ‖y - y₀‖ ≤ 1 := hy.le.trans hδ1
  set r := ‖y - y₀‖ with hr
  have hX2 : (c * r) ^ 2 ≤ ‖X y‖ ^ 2 := pow_le_pow_left₀ (by positivity) h1 2
  have hX2' : ‖X y‖ ^ 2 ≤ (C * r) ^ 2 := pow_le_pow_left₀ (norm_nonneg _) h2 2
  unfold ab_rho ab_a
  constructor
  · have ha : c ^ 2 * r ^ 2 / 2 ≤ ‖X y‖ ^ 2 / 2 := by nlinarith
    have := pow_le_pow_left₀ (by positivity) ha 2
    calc (c ^ 2 / 2) ^ 2 * r ^ 4 = (c ^ 2 * r ^ 2 / 2) ^ 2 := by ring
      _ ≤ _ := this
      _ ≤ _ := le_add_of_nonneg_right (sq_nonneg _)
  · have ha : ‖X y‖ ^ 2 / 2 ≤ C ^ 2 * r ^ 2 / 2 := by nlinarith
    have h5 := pow_le_pow_left₀ (by positivity) ha 2
    have h6 : φ y ^ 2 ≤ (C * r ^ 3) ^ 2 := by
      rw [← sq_abs]; exact pow_le_pow_left₀ (abs_nonneg _) h4 2
    have h7 : r ^ 6 ≤ r ^ 4 := by
      have : r ^ 2 ≤ 1 := by nlinarith
      calc r ^ 6 = r ^ 4 * r ^ 2 := by ring
        _ ≤ r ^ 4 * 1 := mul_le_mul_of_nonneg_left this (by positivity)
        _ = r ^ 4 := by ring
    calc (‖X y‖ ^ 2 / 2) ^ 2 + φ y ^ 2 ≤ (C ^ 2 * r ^ 2 / 2) ^ 2 + (C * r ^ 3) ^ 2 :=
          add_le_add h5 h6
      _ = (C ^ 2 / 2) ^ 2 * r ^ 4 + C ^ 2 * r ^ 6 := by ring
      _ ≤ (C ^ 2 / 2) ^ 2 * r ^ 4 + C ^ 2 * r ^ 4 :=
          add_le_add_right (mul_le_mul_of_nonneg_left h7 (by positivity)) _
      _ = _ := by ring

/-- `|Dρ| ≤ C r³`. -/
theorem fderiv_rho_le (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : IsImmersionAt X y₀) (hL : IsLagrangianAt X y₀) (h0 : X y₀ = 0)
    (hφs : ContDiffOn ℝ ∞ φ U)
    (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) (hφ0 : φ y₀ = 0) :
    ∃ C δ : ℝ, 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ →
      ‖fderiv ℝ (ab_rho X φ) y‖ ≤ C * ‖y - y₀‖ ^ 3 := by
  obtain ⟨c, C, δ, hc, hC, hδ, hδ1, hb⟩ := ab_bounds hU hy₀ hX hI hL h0 hφs hφ hφ0
  refine ⟨C ^ 4 + 2 * C ^ 2, δ, hδ, fun y hy => ?_⟩
  obtain ⟨hyU, h1, h2, h3, h4, h5⟩ := hb y hy
  have hr0 : 0 ≤ ‖y - y₀‖ := norm_nonneg _
  have hr1 : ‖y - y₀‖ ≤ 1 := hy.le.trans hδ1
  have hdX : DifferentiableAt ℝ X y :=
    (hX.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hyU)
  have hdφ : DifferentiableAt ℝ φ y :=
    (hφs.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hyU)
  rw [(ab_hasFDerivAt_rho hdX hdφ).fderiv]
  set r := ‖y - y₀‖ with hr
  have hXn := norm_nonneg (X y)
  have hDa : ‖(innerSL ℝ (X y)).comp (fderiv ℝ X y)‖ ≤ C * r * C :=
    (ab_norm_da _ _).trans (mul_le_mul h2 h3 (norm_nonneg _) (by positivity))
  have ha0 : 0 ≤ ab_a X y := by unfold ab_a; positivity
  have ha1 : ab_a X y ≤ C ^ 2 * r ^ 2 / 2 := by
    unfold ab_a
    have := pow_le_pow_left₀ hXn h2 2
    nlinarith
  have hφa : |φ y| ≤ C * r ^ 3 := h5
  refine (norm_add_le _ _).trans ?_
  rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs, abs_mul, abs_mul,
    abs_of_nonneg ha0, abs_two]
  have e1 : 2 * ab_a X y * ‖(innerSL ℝ (X y)).comp (fderiv ℝ X y)‖ ≤
      2 * (C ^ 2 * r ^ 2 / 2) * (C * r * C) :=
    mul_le_mul (by linarith) hDa (norm_nonneg _) (by positivity)
  have e2 : 2 * |φ y| * ‖fderiv ℝ φ y‖ ≤ 2 * (C * r ^ 3) * (C * r ^ 2) :=
    mul_le_mul (by linarith) h4 (norm_nonneg _) (by positivity)
  have hr2 : r ^ 5 ≤ r ^ 3 := by
    calc r ^ 5 = r ^ 3 * r ^ 2 := by ring
      _ ≤ r ^ 3 * 1 := mul_le_mul_of_nonneg_left (by nlinarith) (by positivity)
      _ = r ^ 3 := by ring
  have e3 : 2 * C ^ 2 * r ^ 5 ≤ 2 * C ^ 2 * r ^ 3 :=
    mul_le_mul_of_nonneg_left hr2 (by positivity)
  calc _ ≤ 2 * (C ^ 2 * r ^ 2 / 2) * (C * r * C) + 2 * (C * r ^ 3) * (C * r ^ 2) :=
        add_le_add e1 e2
    _ = C ^ 4 * r ^ 3 + 2 * C ^ 2 * r ^ 5 := by ring
    _ ≤ C ^ 4 * r ^ 3 + 2 * C ^ 2 * r ^ 3 := add_le_add_right e3 _
    _ = _ := by ring

/-- `|Dϑ| ≤ C` near `y₀` (off `y₀`), and `|ϑ| ≤ C r`. -/
theorem fderiv_angle_le (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : IsImmersionAt X y₀) (hL : IsLagrangianAt X y₀) (h0 : X y₀ = 0)
    (hφs : ContDiffOn ℝ ∞ φ U)
    (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) (hφ0 : φ y₀ = 0) :
    ∃ C δ : ℝ, 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ → y ≠ y₀ →
      ‖fderiv ℝ (ab_theta X φ) y‖ ≤ C ∧ |ab_theta X φ y| ≤ C * ‖y - y₀‖ := by
  obtain ⟨c, C, δ, hc, hC, hδ, hδ1, hb⟩ := ab_bounds hU hy₀ hX hI hL h0 hφs hφ hφ0
  have hm : 0 < c ^ 2 / 2 := by positivity
  set m := c ^ 2 / 2 with hmdef
  have key : ∀ y, ‖y - y₀‖ < δ → m * ‖y - y₀‖ ^ 2 ≤ ab_a X y := by
    intro y hy
    obtain ⟨-, h1, -⟩ := hb y hy
    have := pow_le_pow_left₀ (by positivity) h1 2
    unfold ab_a
    rw [hmdef]
    nlinarith
  have hC' : 0 ≤ C ^ 3 / m ^ 2 := by positivity
  have hC'' : 0 ≤ C / m := by positivity
  refine ⟨C ^ 3 / m ^ 2 + C / m, δ, hδ, fun y hy hne => ?_⟩
  obtain ⟨hyU, h1, h2, h3, h4, h5⟩ := hb y hy
  have hr : 0 < ‖y - y₀‖ := norm_pos_iff.2 (sub_ne_zero.2 hne)
  set r := ‖y - y₀‖ with hrdef
  have hA := key y hy
  set A := ab_a X y with hAdef
  have hApos : 0 < A := lt_of_lt_of_le (by positivity) hA
  have hdX : DifferentiableAt ℝ X y :=
    (hX.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hyU)
  have hdφ : DifferentiableAt ℝ φ y :=
    (hφs.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hyU)
  have hFD := ab_hasFDerivAt_a hdX
  have hinv := (hasDerivAt_inv hApos.ne').comp_hasFDerivAt y hFD
  have hg := hdφ.hasFDerivAt.mul hinv
  have hθ := hg.arctan
  have hopen : IsOpen (ball y₀ δ \ {y₀}) := isOpen_ball.sdiff isClosed_singleton
  have hy' : y ∈ ball y₀ δ \ {y₀} := ⟨by rwa [mem_ball, dist_eq_norm], hne⟩
  have hev : ab_theta X φ =ᶠ[𝓝 y] fun z => Real.arctan (φ z * (ab_a X z)⁻¹) := by
    filter_upwards [hopen.mem_nhds hy'] with z hz
    obtain ⟨hz1, hz2⟩ := hz
    have hzr : ‖z - y₀‖ < δ := by rwa [mem_ball, dist_eq_norm] at hz1
    have hzne : z ≠ y₀ := fun h => hz2 (by simp [h])
    have hzr0 : 0 < ‖z - y₀‖ := norm_pos_iff.2 (sub_ne_zero.2 hzne)
    have hzA := key z hzr
    have hzpos : 0 < ab_a X z := lt_of_lt_of_le (by positivity) hzA
    unfold ab_theta
    rw [ab_arg_eq _ _ hzpos, div_eq_mul_inv]
  have hθ2 := hθ.congr_of_eventuallyEq hev
  have hval : ab_theta X φ y = Real.arctan (φ y * A⁻¹) := hev.eq_of_nhds
  have hDa : ‖(innerSL ℝ (X y)).comp (fderiv ℝ X y)‖ ≤ C * r * C :=
    (ab_norm_da _ _).trans (mul_le_mul h2 h3 (norm_nonneg _) (by positivity))
  have hD : fderiv ℝ (ab_theta X φ) y =
      (1 / (1 + (φ y * A⁻¹) ^ 2)) •
        (φ y • ((-(A ^ 2)⁻¹) • (innerSL ℝ (X y)).comp (fderiv ℝ X y)) +
          A⁻¹ • fderiv ℝ φ y) := hθ2.fderiv
  have hT1 : |φ y| * ‖(innerSL ℝ (X y)).comp (fderiv ℝ X y)‖ * (A ^ 2)⁻¹ ≤ C ^ 3 / m ^ 2 := by
    refine ab_t1 (by positivity) ?_ (by positivity) hm hr hA
    calc |φ y| * ‖(innerSL ℝ (X y)).comp (fderiv ℝ X y)‖ ≤ (C * r ^ 3) * (C * r * C) :=
          mul_le_mul h5 hDa (norm_nonneg _) (by positivity)
      _ = C ^ 3 * r ^ 4 := by ring
  have hT2 : ‖fderiv ℝ φ y‖ * A⁻¹ ≤ C / m :=
    ab_t2 (norm_nonneg _) h4 hC.le hm hr hA
  constructor
  · rw [hD]
    rw [norm_smul]
    have hfac : ‖(1 / (1 + (φ y * A⁻¹) ^ 2))‖ ≤ 1 := by
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      rw [div_le_one (by positivity)]
      nlinarith [sq_nonneg (φ y * A⁻¹)]
    refine (mul_le_of_le_one_left (norm_nonneg _) hfac).trans ?_
    refine (norm_add_le _ _).trans ?_
    have e : ‖φ y • ((-(A ^ 2)⁻¹) • (innerSL ℝ (X y)).comp (fderiv ℝ X y))‖ =
        |φ y| * ‖(innerSL ℝ (X y)).comp (fderiv ℝ X y)‖ * (A ^ 2)⁻¹ := by
      rw [norm_smul, norm_smul, Real.norm_eq_abs, norm_neg, Real.norm_of_nonneg (by positivity)]
      ring
    have e' : ‖A⁻¹ • fderiv ℝ φ y‖ = ‖fderiv ℝ φ y‖ * A⁻¹ := by
      rw [norm_smul, Real.norm_of_nonneg (by positivity)]
      ring
    rw [e, e']
    linarith
  · rw [hval]
    refine (ab_abs_arctan_le _).trans ?_
    rw [abs_mul, abs_inv, abs_of_pos hApos]
    have := ab_t3 (abs_nonneg (φ y)) h5 hC.le hm hr hA
    nlinarith [mul_nonneg hC' hr.le]

/-- info: 'Whitney.rho_bounds' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms rho_bounds

/-- info: 'Whitney.fderiv_rho_le' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms fderiv_rho_le

/-- info: 'Whitney.fderiv_angle_le' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms fderiv_angle_le

end Whitney
