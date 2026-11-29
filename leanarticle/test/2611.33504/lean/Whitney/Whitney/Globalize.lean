import Whitney.Immersion
import Mathlib.Analysis.Calculus.BumpFunction.Basic
import Mathlib.Analysis.Calculus.BumpFunction.InnerProduct
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Normed.Operator.Banach

set_option autoImplicit false

/-!
# Globalizing an immersion

A map `X`, smooth on an open set `U` and an immersion at `x ∈ U`, agrees near `x` with a globally
smooth map `Y` that is an immersion everywhere (cut `X` off to its affine approximation at `x`).
-/

open Filter Topology Metric
open scoped ContDiff

noncomputable section

namespace Whitney

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν]

theorem gl_isImmersionAt_iff (X : EI ι → AmbI ν) (y : EI ι) :
    IsImmersionAt X y ↔ Function.Injective (fderiv ℝ X y) := by
  let b := (EuclideanSpace.basisFun ι ℝ).toBasis
  have hb : ∀ i, b i = e i := fun i => by simp [b]
  constructor
  · intro h
    rw [injective_iff_map_eq_zero]
    intro v hv
    have hv' : v = ∑ i, v i • e i := by
      have := (EuclideanSpace.basisFun ι ℝ).sum_repr v
      simpa [EuclideanSpace.basisFun_apply] using this.symm
    have hsum : ∑ i, v i • dX X y i = 0 := by
      calc ∑ i, v i • dX X y i = fderiv ℝ X y v := by
            conv_rhs => rw [hv']
            simp only [map_sum, map_smul, dX]
        _ = 0 := hv
    have := Fintype.linearIndependent_iff.1 h (fun i => v i) hsum
    ext j
    simpa using this j
  · intro h
    have := b.linearIndependent.map' (fderiv ℝ X y : EI ι →ₗ[ℝ] AmbI ν)
      (LinearMap.ker_eq_bot.2 h)
    have hfun : dX X y = (fderiv ℝ X y : EI ι →ₗ[ℝ] AmbI ν) ∘ b := by
      funext i
      simp [dX, hb]
    unfold IsImmersionAt
    rw [hfun]
    exact this

theorem gl_bump : ∃ (c : EI ι → ℝ) (C : ℝ), ContDiff ℝ ∞ c ∧ 0 ≤ C ∧
    (∀ w, ‖w‖ ≤ 1 / 2 → c w = 1) ∧ (∀ w, 1 ≤ ‖w‖ → c w = 0) ∧ (∀ w, 0 ≤ c w ∧ c w ≤ 1) ∧
    ∀ w, ‖fderiv ℝ c w‖ ≤ C := by
  let f : ContDiffBump (0 : EI ι) := ⟨1 / 2, 1, by norm_num, by norm_num⟩
  have hcd : ContDiff ℝ ∞ (f : EI ι → ℝ) := f.contDiff
  have hcont : Continuous (fderiv ℝ (f : EI ι → ℝ)) := hcd.continuous_fderiv (by simp)
  obtain ⟨C, hC⟩ := (hcont.norm).bddAbove_range_of_hasCompactSupport (f.hasCompactSupport.fderiv (𝕜 := ℝ)).norm
  refine ⟨f, max C 0, hcd, le_max_right _ _, ?_, ?_, fun w => ⟨f.nonneg, f.le_one⟩, ?_⟩
  · intro w hw
    apply f.one_of_mem_closedBall
    simpa [f] using hw
  · intro w hw
    apply f.zero_of_le_dist
    simpa [f] using hw
  · intro w
    exact le_trans (hC ⟨w, rfl⟩) (le_max_left _ _)

theorem gl_inj_of_lower {D : EI ι →L[ℝ] AmbI ν} {m : ℝ} (hm : 0 < m)
    (h : ∀ v, m * ‖v‖ ≤ ‖D v‖) : Function.Injective D := by
  rw [injective_iff_map_eq_zero]
  intro v hv
  have := h v
  rw [hv, norm_zero] at this
  have : ‖v‖ ≤ 0 := by nlinarith [norm_nonneg v]
  exact norm_le_zero_iff.1 this

theorem exists_global_immersion {X : EI ι → AmbI ν} {U : Set (EI ι)} (hU : IsOpen U) {x : EI ι}
    (hx : x ∈ U) (hX : ContDiffOn ℝ ∞ X U) (hI : IsImmersionAt X x) :
    ∃ Y : EI ι → AmbI ν, ContDiff ℝ ∞ Y ∧ (∀ y, IsImmersionAt Y y) ∧ Y =ᶠ[𝓝 x] X := by
  have hXat : ∀ y ∈ U, ContDiffAt ℝ ∞ X y := fun y hy => hX.contDiffAt (hU.mem_nhds hy)
  set A : EI ι →L[ℝ] AmbI ν := fderiv ℝ X x with hA
  have hAinj : Function.Injective A := (gl_isImmersionAt_iff X x).1 hI
  -- lower bound
  obtain ⟨K, hK⟩ := A.antilipschitz_of_injective_of_isClosed_range hAinj
    (by
      show IsClosed ((LinearMap.range (A : EI ι →ₗ[ℝ] AmbI ν) : Submodule ℝ (AmbI ν)) : Set (AmbI ν))
      exact Submodule.closed_of_finiteDimensional _)
  set m : ℝ := ((K : ℝ) + 1)⁻¹ with hm
  have hmpos : 0 < m := by positivity
  have hlow : ∀ v, m * ‖v‖ ≤ ‖A v‖ := by
    intro v
    rw [hm, inv_mul_le_iff₀ (by positivity)]
    have := A.bound_of_antilipschitz hK v
    nlinarith [norm_nonneg (A v), K.coe_nonneg]
  -- bump
  obtain ⟨c, C₁, hc, hC₁, hc1, hc0, hc01, hcd⟩ := gl_bump (ι := ι)
  set ε : ℝ := m / (2 * (1 + C₁)) with hε
  have hεpos : 0 < ε := by positivity
  have hεC : ε * (1 + C₁) = m / 2 := by rw [hε]; field_simp
  -- choice of r
  have hcont : ContinuousAt (fderiv ℝ X) x :=
    (hXat x hx).continuousAt_fderiv (by simp)
  obtain ⟨δ, hδ, hδε⟩ := Metric.continuousAt_iff.1 hcont ε hεpos
  obtain ⟨ρ, hρ, hρU⟩ := Metric.isOpen_iff.1 hU x hx
  set r : ℝ := min (δ / 2) (ρ / 2) with hr
  have hrpos : 0 < r := by positivity
  have hrU : closedBall x r ⊆ U := fun y hy =>
    hρU (by
      have : r ≤ ρ / 2 := min_le_right _ _
      rw [mem_ball]; rw [mem_closedBall] at hy; linarith)
  have hrδ : ∀ y ∈ closedBall x r, ‖fderiv ℝ X y - A‖ ≤ ε := by
    intro y hy
    have : r ≤ δ / 2 := min_le_left _ _
    rw [mem_closedBall] at hy
    have hd : dist y x < δ := by linarith
    have h := hδε hd
    rw [dist_eq_norm] at h
    exact h.le
  -- mean value
  have hmv : ∀ y ∈ closedBall x r, ‖X y - (X x + A (y - x))‖ ≤ ε * r := by
    intro y hy
    have hdiff : ∀ z ∈ closedBall x r, DifferentiableAt ℝ (fun z => X z - A z) z := fun z hz =>
      ((hXat z (hrU hz)).differentiableAt (by simp)).sub A.differentiableAt
    have hder : ∀ z ∈ closedBall x r, ‖fderiv ℝ (fun z => X z - A z) z‖ ≤ ε := by
      intro z hz
      have : fderiv ℝ (fun z => X z - A z) z = fderiv ℝ X z - A :=
        (((hXat z (hrU hz)).differentiableAt (by simp)).hasFDerivAt.sub
          A.hasFDerivAt).fderiv
      rw [this]; exact hrδ z hz
    have := (convex_closedBall x r).norm_image_sub_le_of_norm_fderiv_le hdiff hder
      (mem_closedBall_self hrpos.le) hy
    have e1 : (X y - A y) - (X x - A x) = X y - (X x + A (y - x)) := by
      rw [map_sub]; abel
    rw [e1] at this
    have hy' : ‖y - x‖ ≤ r := by rw [← dist_eq_norm]; exact mem_closedBall.1 hy
    calc _ ≤ ε * ‖y - x‖ := this
      _ ≤ ε * r := by gcongr
  -- definitions
  let Aff : EI ι → AmbI ν := fun y => X x + A (y - x)
  let χ : EI ι → ℝ := fun y => c (r⁻¹ • (y - x))
  let Y : EI ι → AmbI ν := fun y => Aff y + χ y • (X y - Aff y)
  have hAffd : ∀ y, HasFDerivAt Aff A y := fun y => by
    have := ((A.hasFDerivAt (x := y - x)).comp y ((hasFDerivAt_id y).sub_const x)).const_add (X x)
    simpa [Aff] using this
  have hAffs : ContDiff ℝ ∞ Aff :=
    contDiff_const.add (A.contDiff.comp (contDiff_id.sub contDiff_const))
  have hχs : ContDiff ℝ ∞ χ :=
    hc.comp ((contDiff_id.sub contDiff_const).const_smul r⁻¹)
  have hχd : ∀ y, HasFDerivAt χ
      ((fderiv ℝ c (r⁻¹ • (y - x))).comp (r⁻¹ • ContinuousLinearMap.id ℝ (EI ι))) y := fun y => by
    have h1 : HasFDerivAt (fun y => r⁻¹ • (y - x)) (r⁻¹ • ContinuousLinearMap.id ℝ (EI ι)) y :=
      ((hasFDerivAt_id y).sub_const x).const_smul r⁻¹
    exact (hc.differentiable (by simp)).differentiableAt.hasFDerivAt.comp y h1
  have hχn : ∀ y, ‖fderiv ℝ χ y‖ ≤ C₁ / r := by
    intro y
    rw [(hχd y).fderiv]
    refine (ContinuousLinearMap.opNorm_comp_le _ _).trans ?_
    have h2 : ‖r⁻¹ • ContinuousLinearMap.id ℝ (EI ι)‖ ≤ r⁻¹ := by
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.2 hrpos)]
      calc _ ≤ r⁻¹ * 1 := by gcongr; exact ContinuousLinearMap.norm_id_le
        _ = r⁻¹ := mul_one _
    calc _ ≤ C₁ * r⁻¹ := by
          gcongr
          exact hcd _
      _ = C₁ / r := by rw [div_eq_mul_inv]
  have hχ0 : ∀ y, y ∉ closedBall x r → χ y = 0 := by
    intro y hy
    apply hc0
    rw [mem_closedBall, dist_eq_norm, not_le] at hy
    simp only [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.2 hrpos)]
    rw [← div_eq_inv_mul, le_div_iff₀ hrpos]
    linarith
  have hχ1 : ∀ y ∈ ball x (r / 2), χ y = 1 := by
    intro y hy
    apply hc1
    rw [mem_ball, dist_eq_norm] at hy
    simp only [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.2 hrpos)]
    rw [← div_eq_inv_mul, div_le_iff₀ hrpos]
    linarith
  have hYout : ∀ y, y ∉ closedBall x r → Y =ᶠ[𝓝 y] Aff := by
    intro y hy
    filter_upwards [isClosed_closedBall.isOpen_compl.mem_nhds hy] with z hz
    simp [Y, hχ0 z hz]
  have hYs : ContDiff ℝ ∞ Y := by
    rw [contDiff_iff_contDiffAt]
    intro y
    by_cases hy : y ∈ closedBall x r
    · exact hAffs.contDiffAt.add (hχs.contDiffAt.smul ((hXat y (hrU hy)).sub hAffs.contDiffAt))
    · exact hAffs.contDiffAt.congr_of_eventuallyEq (hYout y hy)
  refine ⟨Y, hYs, ?_, ?_⟩
  · intro y
    rw [gl_isImmersionAt_iff]
    by_cases hy : y ∈ closedBall x r
    · have hXd : HasFDerivAt X (fderiv ℝ X y) y :=
        ((hXat y (hrU hy)).differentiableAt (by simp)).hasFDerivAt
      have hYd := (hAffd y).add ((hχd y).smul (hXd.sub (hAffd y)))
      have hder : fderiv ℝ Y y = A + (χ y • (fderiv ℝ X y - A) +
          (fderiv ℝ χ y).smulRight (X y - Aff y)) := by
        rw [← (hχd y).fderiv] at hYd
        exact hYd.fderiv
      have hbound : ‖fderiv ℝ Y y - A‖ ≤ m / 2 := by
        rw [hder, add_sub_cancel_left]
        have h0 := hc01 (r⁻¹ • (y - x))
        calc _ ≤ ‖χ y • (fderiv ℝ X y - A)‖ + ‖(fderiv ℝ χ y).smulRight (X y - Aff y)‖ :=
              norm_add_le _ _
          _ ≤ ε + (C₁ / r) * (ε * r) := by
              gcongr
              · rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg h0.1]
                calc _ ≤ 1 * ‖fderiv ℝ X y - A‖ := by gcongr; exact h0.2
                  _ ≤ ε := by rw [one_mul]; exact hrδ y hy
              · rw [ContinuousLinearMap.norm_smulRight_apply]
                gcongr
                · exact hχn y
                · exact hmv y hy
          _ = ε * (1 + C₁) := by field_simp
          _ = m / 2 := hεC
      apply gl_inj_of_lower (m := m / 2) (by positivity)
      intro v
      have h1 : ‖A v‖ ≤ ‖fderiv ℝ Y y v‖ + ‖(fderiv ℝ Y y - A) v‖ := by
        calc ‖A v‖ = ‖fderiv ℝ Y y v - (fderiv ℝ Y y - A) v‖ := by simp
          _ ≤ _ := norm_sub_le _ _
      have h2 : ‖(fderiv ℝ Y y - A) v‖ ≤ m / 2 * ‖v‖ :=
        ((fderiv ℝ Y y - A).le_opNorm v).trans (by gcongr)
      linarith [hlow v]
    · rw [(hYout y hy).fderiv_eq, (hAffd y).fderiv]
      exact hAinj
  · filter_upwards [ball_mem_nhds x (half_pos hrpos)] with y hy
    have hyc : y ∈ closedBall x r := ball_subset_closedBall (ball_subset_ball (by linarith) hy)
    simp [Y, hχ1 y hy]

/-- info: 'Whitney.exists_global_immersion' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exists_global_immersion

end Whitney
