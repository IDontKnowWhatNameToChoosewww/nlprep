import Whitney.Immersion
import Mathlib.Analysis.Normed.Operator.Banach
import Mathlib.Analysis.Calculus.FDeriv.Basic
import Mathlib.Topology.MetricSpace.HausdorffDistance

set_option autoImplicit false

/-!
# Zeros of an immersion: isolation and limiting directions (coordinates)

Let `X : ℝᵏ → ℂⁿ` have injective derivative `A` at `y₀`.

* `eventually_ne_of_injective_fderiv`: if `X` is strictly differentiable at `y₀`, then `X y ≠ X y₀`
  for `y ≠ y₀` near `y₀`; in particular zeros of an immersion are isolated.
* `tendsto_infDist_direction`: if `X y₀ = 0`, every limiting unit direction of `X` at `y₀` lies in the
  image plane of `A` (the unit vectors `‖X y‖⁻¹ X y` approach `range A`).

These are the "zeros" step of Theorem 4 of Chen–Warren.
-/

open Filter Topology Metric

noncomputable section

namespace Whitney

set_option linter.unusedSectionVars false

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν]

/-- A lower bound `m ‖v‖ ≤ ‖A v‖` for an injective linear map in finite dimension. -/
theorem zd_lower {A : EI ι →L[ℝ] AmbI ν} (hA : Function.Injective A) :
    ∃ m : ℝ, 0 < m ∧ ∀ v, m * ‖v‖ ≤ ‖A v‖ := by
  obtain ⟨K, hK⟩ := A.antilipschitz_of_injective_of_isClosed_range hA
    (by
      show IsClosed ((LinearMap.range (A : EI ι →ₗ[ℝ] AmbI ν) : Submodule ℝ (AmbI ν)) : Set (AmbI ν))
      exact Submodule.closed_of_finiteDimensional _)
  refine ⟨((K : ℝ) + 1)⁻¹, by positivity, fun v => ?_⟩
  rw [inv_mul_le_iff₀ (by positivity)]
  have := A.bound_of_antilipschitz hK v
  nlinarith [norm_nonneg (A v), K.coe_nonneg]

/-- Near a point with injective derivative, `X` is injective; in particular zeros are isolated. -/
theorem eventually_ne_of_injective_fderiv {X : EI ι → AmbI ν} {A : EI ι →L[ℝ] AmbI ν} {y₀ : EI ι}
    (hX : HasStrictFDerivAt X A y₀) (hA : Function.Injective A) :
    ∀ᶠ y in 𝓝[≠] y₀, X y ≠ X y₀ := by
  obtain ⟨m, hm, hlow⟩ := zd_lower hA
  have h1 := hX.isLittleO.def (c := m / 2) (by positivity)
  have h2 : Tendsto (fun y : EI ι => (y, y₀)) (𝓝 y₀) (𝓝 (y₀, y₀)) :=
    tendsto_id.prodMk_nhds tendsto_const_nhds
  have h3 := h2.eventually h1
  filter_upwards [nhdsWithin_le_nhds h3, self_mem_nhdsWithin] with y hy hne
  intro heq
  have hw : 0 < ‖y - y₀‖ := norm_pos_iff.2 (sub_ne_zero.2 hne)
  simp only [heq, sub_self, zero_sub, norm_neg, map_sub] at hy
  have := hlow (y - y₀)
  simp only [map_sub] at this
  nlinarith

/-- Limiting unit directions at a zero lie in the image plane of the derivative. -/
theorem tendsto_infDist_direction {X : EI ι → AmbI ν} {A : EI ι →L[ℝ] AmbI ν} {y₀ : EI ι}
    (hX : HasFDerivAt X A y₀) (hA : Function.Injective A) (h0 : X y₀ = 0) :
    Filter.Tendsto (fun y => Metric.infDist (‖X y‖⁻¹ • X y) (LinearMap.range A.toLinearMap : Set (AmbI ν)))
      (𝓝[≠] y₀) (𝓝 0) := by
  obtain ⟨m, hm, hlow⟩ := zd_lower hA
  rw [Metric.tendsto_nhds]
  intro δ hδ
  set c : ℝ := min (m / 2) (δ * m / 4) with hc
  have hcpos : 0 < c := by positivity
  have hc1 : c ≤ m / 2 := min_le_left _ _
  have hc2 : c ≤ δ * m / 4 := min_le_right _ _
  have h1 := hX.isLittleO.def hcpos
  filter_upwards [nhdsWithin_le_nhds h1, self_mem_nhdsWithin] with y hy hne
  have hw : 0 < ‖y - y₀‖ := norm_pos_iff.2 (sub_ne_zero.2 hne)
  rw [h0, sub_zero] at hy
  set r := ‖y - y₀‖ with hr
  have hAw := hlow (y - y₀)
  have hN : m / 2 * r ≤ ‖X y‖ := by
    have := norm_sub_norm_le (A (y - y₀)) (A (y - y₀) - X y)
    rw [norm_sub_rev] at hy
    have h5 : ‖A (y - y₀) - X y‖ = ‖X y - A (y - y₀)‖ := norm_sub_rev _ _
    have h6 : ‖A (y - y₀)‖ - ‖X y‖ ≤ ‖A (y - y₀) - X y‖ := by
      have := norm_sub_norm_le (A (y - y₀)) (X y)
      exact this
    nlinarith
  have hNpos : 0 < ‖X y‖ := by nlinarith
  have hmem : ‖X y‖⁻¹ • A (y - y₀) ∈ (LinearMap.range A.toLinearMap : Set (AmbI ν)) :=
    ⟨‖X y‖⁻¹ • (y - y₀), by simp⟩
  have hd : Metric.infDist (‖X y‖⁻¹ • X y) (LinearMap.range A.toLinearMap : Set (AmbI ν)) ≤
      dist (‖X y‖⁻¹ • X y) (‖X y‖⁻¹ • A (y - y₀)) :=
    Metric.infDist_le_dist_of_mem hmem
  have hdist : dist (‖X y‖⁻¹ • X y) (‖X y‖⁻¹ • A (y - y₀)) ≤ ‖X y‖⁻¹ * (c * r) := by
    rw [dist_eq_norm, ← smul_sub, norm_smul, norm_inv, norm_norm]
    exact mul_le_mul_of_nonneg_left hy (by positivity)
  have hlt : ‖X y‖⁻¹ * (c * r) < δ := by
    rw [inv_mul_lt_iff₀ hNpos]
    nlinarith
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (Metric.infDist_nonneg)]
  linarith

/-- info: 'Whitney.eventually_ne_of_injective_fderiv' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms eventually_ne_of_injective_fderiv

/-- info: 'Whitney.tendsto_infDist_direction' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms tendsto_infDist_direction

end Whitney
