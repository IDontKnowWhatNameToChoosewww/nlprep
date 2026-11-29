import Whitney.Immersion
import Mathlib.MeasureTheory.Function.Jacobian
import Mathlib.Analysis.SpecialFunctions.PolarCoord
import Mathlib.Analysis.SpecialFunctions.JapaneseBracket
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.MeasureTheory.Integral.Prod

set_option autoImplicit false

/-!
# The model integral behind the `4π` per zero

`∫_{ℝ²} 2|ξ|²/(|ξ|⁴/4 + 1)² dξ = 4π`, via polar coordinates, together with the version for a positive
definite quadratic form and an integrable majorant for the rescaled densities.
-/

open MeasureTheory Set Filter Topology

noncomputable section

namespace Whitney

/-- The model concentration density `m(ξ) = 2|ξ|²/(|ξ|⁴/4 + 1)²` on `ℝ²`. -/
noncomputable def modelDens (ξ : E 2) : ℝ := 2 * ‖ξ‖ ^ 2 / (‖ξ‖ ^ 4 / 4 + 1) ^ 2

/-- Antiderivative of `r ↦ 2r³/(r⁴/4+1)²`. -/
def mi_G (r : ℝ) : ℝ := -2 * (r ^ 4 / 4 + 1)⁻¹

lemma mi_hasDerivAt (r : ℝ) :
    HasDerivAt mi_G (r * (2 * r ^ 2 / (r ^ 4 / 4 + 1) ^ 2)) r := by
  have hu : HasDerivAt (fun r : ℝ => r ^ 4 / 4 + 1) (r ^ 3) r := by
    have := (((hasDerivAt_pow 4 r).div_const 4).add_const 1)
    refine this.congr_deriv ?_
    norm_num
  have hne : r ^ 4 / 4 + 1 ≠ 0 := by positivity
  have := (hu.inv hne).const_mul (-2)
  refine HasDerivAt.congr_deriv this ?_
  field_simp

lemma mi_tendsto : Tendsto mi_G atTop (𝓝 0) := by
  have h1 : Tendsto (fun r : ℝ => r ^ 4 / 4 + 1) atTop atTop :=
    tendsto_atTop_add_const_right _ _
      ((tendsto_pow_atTop (by norm_num : (4:ℕ) ≠ 0)).atTop_div_const (by norm_num))
  have := (tendsto_inv_atTop_zero.comp h1).const_mul (-2)
  have e : mi_G = fun x => -(2 * (x ^ 4 / 4 + 1)⁻¹) := by funext x; simp [mi_G]
  rw [e]; simpa [Function.comp_def] using this

lemma mi_radial_int :
    ∫ r in Ioi (0:ℝ), r * (2 * r ^ 2 / (r ^ 4 / 4 + 1) ^ 2) = 2 := by
  have hd : ∀ x ∈ Ici (0:ℝ), HasDerivAt mi_G (x * (2 * x ^ 2 / (x ^ 4 / 4 + 1) ^ 2)) x :=
    fun x _ => mi_hasDerivAt x
  have hpos : ∀ x ∈ Ioi (0:ℝ), 0 ≤ x * (2 * x ^ 2 / (x ^ 4 / 4 + 1) ^ 2) := by
    intro x hx; have : 0 < x := hx; positivity
  rw [integral_Ioi_of_hasDerivAt_of_nonneg' hd hpos mi_tendsto]
  simp [mi_G]

/-- The measurable equivalence `ℝ × ℝ ≃ᵐ E 2`. -/
def mi_Φ : (ℝ × ℝ) ≃ᵐ E 2 :=
  MeasurableEquiv.finTwoArrow.symm.trans (MeasurableEquiv.toLp 2 (Fin 2 → ℝ))

lemma mi_Φ_mp : MeasurePreserving mi_Φ volume volume :=
  (PiLp.volume_preserving_toLp (Fin 2)).comp (volume_preserving_finTwoArrow ℝ).symm

lemma mi_Φ_norm_sq (p : ℝ × ℝ) : ‖mi_Φ p‖ ^ 2 = p.1 ^ 2 + p.2 ^ 2 := by
  simp [mi_Φ, EuclideanSpace.norm_sq_eq, Fin.sum_univ_two, MeasurableEquiv.finTwoArrow]

lemma mi_integral_R2 : ∫ p : ℝ × ℝ, modelDens (mi_Φ p) = 4 * Real.pi := by
  rw [← integral_comp_polarCoord_symm]
  have hf : ∀ p : ℝ × ℝ, p.1 • modelDens (mi_Φ (polarCoord.symm p))
      = (p.1 * (2 * p.1 ^ 2 / (p.1 ^ 4 / 4 + 1) ^ 2)) * (1 : ℝ) := by
    intro p
    have h2 : ‖mi_Φ (polarCoord.symm p)‖ ^ 2 = p.1 ^ 2 := by
      rw [mi_Φ_norm_sq, polarCoord_symm_apply]
      have := Real.sin_sq_add_cos_sq p.2
      calc (p.1 * Real.cos p.2) ^ 2 + (p.1 * Real.sin p.2) ^ 2
          = p.1 ^ 2 * (Real.sin p.2 ^ 2 + Real.cos p.2 ^ 2) := by ring
        _ = p.1 ^ 2 := by rw [this, mul_one]
    have h4 : ‖mi_Φ (polarCoord.symm p)‖ ^ 4 = (p.1 ^ 2) ^ 2 := by
      rw [← h2]; ring
    simp only [modelDens, h4, h2, smul_eq_mul]
    ring
  simp_rw [hf]
  rw [polarCoord_target, Measure.volume_eq_prod,
    setIntegral_prod_mul (fun r : ℝ => r * (2 * r ^ 2 / (r ^ 4 / 4 + 1) ^ 2)) (fun _ => (1 : ℝ))
      (Ioi 0) (Ioo (-Real.pi) Real.pi), mi_radial_int]
  simp [Real.volume_real_Ioo]
  rw [max_eq_left (by positivity)]
  ring

theorem integral_modelDens : ∫ ξ, modelDens ξ = 4 * Real.pi := by
  rw [← mi_Φ_mp.integral_comp' (f := mi_Φ), mi_integral_R2]

theorem integrable_majorant {c : ℝ} (hc : 0 < c) :
    Integrable (fun ξ : E 2 => ‖ξ‖ ^ 2 / (1 + c * ‖ξ‖ ^ 4) ^ 2) := by
  set m : ℝ := min 1 c with hm
  have hm0 : 0 < m := lt_min one_pos hc
  have hm1 : m ≤ 1 := min_le_left _ _
  have hmc : m ≤ c := min_le_right _ _
  have hint : Integrable (fun ξ : E 2 => (1 + ‖ξ‖) ^ (-(4 : ℝ))) := by
    apply integrable_one_add_norm
    simp
    norm_num
  refine (hint.const_mul (4 / m ^ 2)).mono' ?_ ?_
  · exact (Continuous.div (by fun_prop) (by fun_prop) (fun x => by positivity)).aestronglyMeasurable
  · refine Filter.Eventually.of_forall fun ξ => ?_
    set r := ‖ξ‖ with hr
    have hr0 : 0 ≤ r := norm_nonneg ξ
    rw [Real.norm_eq_abs, abs_of_nonneg (by positivity), Real.rpow_neg (by positivity),
      show (4 : ℝ) = ((4 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
    have e : 4 / m ^ 2 * ((1 + r) ^ 4)⁻¹ = 4 / (m ^ 2 * (1 + r) ^ 4) := by
      field_simp
    rw [Nat.cast_ofNat, e, div_le_div_iff₀ (by positivity) (by positivity)]
    have h1 : m * (1 + r ^ 4) ≤ 1 + c * r ^ 4 := by
      have : m * r ^ 4 ≤ c * r ^ 4 := mul_le_mul_of_nonneg_right hmc (by positivity)
      nlinarith
    have h2 : (1 + r) ^ 4 ≤ 8 * (1 + r ^ 4) := by
      nlinarith [sq_nonneg (r - 1), sq_nonneg (r ^ 2 - 1), sq_nonneg (r + 1), sq_nonneg r]
    have h3 : r ^ 2 * (1 + r) ^ 4 ≤ 4 * (1 + r ^ 4) ^ 2 := by
      have : r ^ 2 ≤ (1 + r ^ 4) / 2 := by nlinarith [sq_nonneg (r ^ 2 - 1)]
      calc r ^ 2 * (1 + r) ^ 4 ≤ ((1 + r ^ 4) / 2) * (8 * (1 + r ^ 4)) :=
            mul_le_mul this h2 (by positivity) (by positivity)
        _ = 4 * (1 + r ^ 4) ^ 2 := by ring
    have h4 : (m * (1 + r ^ 4)) ^ 2 ≤ (1 + c * r ^ 4) ^ 2 :=
      pow_le_pow_left₀ (by positivity) h1 2
    calc r ^ 2 * (m ^ 2 * (1 + r) ^ 4) = m ^ 2 * (r ^ 2 * (1 + r) ^ 4) := by ring
      _ ≤ m ^ 2 * (4 * (1 + r ^ 4) ^ 2) := by gcongr
      _ = 4 * (m * (1 + r ^ 4)) ^ 2 := by ring
      _ ≤ 4 * (1 + c * r ^ 4) ^ 2 := by gcongr

theorem integrable_modelDens : Integrable modelDens := by
  have := (integrable_majorant (c := 1 / 4) (by norm_num)).const_mul 2
  refine this.congr (Filter.Eventually.of_forall fun ξ => ?_)
  simp only [modelDens]
  have e : ‖ξ‖ ^ 4 / 4 + 1 = 1 + 1 / 4 * ‖ξ‖ ^ 4 := by ring
  rw [e, mul_div_assoc]

theorem integral_modelDens_linear (B : E 2 ≃L[ℝ] E 2) :
    ∫ ξ, 2 * ‖B ξ‖ ^ 2 / (‖B ξ‖ ^ 4 / 4 + 1) ^ 2 * |LinearMap.det (B : E 2 →ₗ[ℝ] E 2)|
      = 4 * Real.pi := by
  have hdet : LinearMap.det (B : E 2 →ₗ[ℝ] E 2) ≠ 0 :=
    (LinearEquiv.isUnit_det' B.toLinearEquiv).ne_zero
  have hmap := Measure.map_linearMap_addHaar_eq_smul_addHaar (volume : Measure (E 2)) hdet
  have h1 : ∫ ξ, modelDens (B ξ) = |(LinearMap.det (B : E 2 →ₗ[ℝ] E 2))⁻¹| * (4 * Real.pi) := by
    have := B.toHomeomorph.measurableEmbedding.integral_map (μ := (volume : Measure (E 2)))
      modelDens
    have e2 : ∫ ξ, modelDens (B ξ) = ∫ y, modelDens y ∂Measure.map (⇑(B : E 2 →ₗ[ℝ] E 2)) volume :=
      this.symm
    rw [e2]
    rw [hmap, integral_smul_measure, integral_modelDens, ENNReal.toReal_ofReal (abs_nonneg _),
      smul_eq_mul]
  have h2 : ∫ ξ, 2 * ‖B ξ‖ ^ 2 / (‖B ξ‖ ^ 4 / 4 + 1) ^ 2 * |LinearMap.det (B : E 2 →ₗ[ℝ] E 2)|
      = (∫ ξ, modelDens (B ξ)) * |LinearMap.det (B : E 2 →ₗ[ℝ] E 2)| :=
    integral_mul_const _ _
  rw [h2, h1, mul_assoc, mul_comm (4 * Real.pi), ← mul_assoc, ← abs_mul, inv_mul_cancel₀ hdet]
  simp


/-- info: 'Whitney.integral_modelDens' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms integral_modelDens

/-- info: 'Whitney.integrable_modelDens' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms integrable_modelDens

/-- info: 'Whitney.integral_modelDens_linear' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms integral_modelDens_linear

/-- info: 'Whitney.integrable_majorant' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms integrable_majorant

end Whitney
