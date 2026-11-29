import Whitney.AngleBound
import Whitney.ModelIntegral
import Mathlib.Analysis.InnerProductSpace.NormDet
import Mathlib.Topology.Instances.Matrix
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Measure.Haar.NormedSpace
import Mathlib.Analysis.Calculus.Deriv.Slope

set_option autoImplicit false

/-!
# The local concentration limit

Near a zero `y₀` of a Lagrangian immersion `X : ℝ² → ℂ²` with height `φ`, put `ρ = (|X|²/2)² + φ²`.
The concentrating part of the regularized Laplacian is
`concDens ε = ε²|∇ρ|²_g / (2ρ(ρ+ε²)²) · √det g`. We prove that for small `δ`,
`∫_{B(y₀,δ)} concDens ε → 4π` as `ε → 0⁺` (`tendsto_integral_concDens`), by rescaling
`y = y₀ + √ε ξ`, the pointwise limit to the model density `2|Aξ|²/(|Aξ|⁴/4+1)² √det g₀`, a uniform
integrable majorant, and dominated convergence. Away from `y₀` the density is `O(ε²)`
(`concDens_le_of_rho_ge`).
-/

open Filter Topology Metric MeasureTheory
open scoped ContDiff RealInnerProductSpace

noncomputable section

namespace Whitney

/-! ### The linear model -/

lemma co_exists_B (A : E 2 →L[ℝ] Amb 2) (hA : Function.Injective A) :
    ∃ B : E 2 ≃L[ℝ] E 2, ∀ ξ η, ⟪B ξ, B η⟫ = ⟪A ξ, A η⟫ := by
  let K : Submodule ℝ (Amb 2) := LinearMap.range (A : E 2 →ₗ[ℝ] Amb 2)
  have hK : Module.finrank ℝ K = 2 := by
    rw [LinearMap.finrank_range_of_inj hA]; simp
  let R : K ≃ₗᵢ[ℝ] E 2 := ((stdOrthonormalBasis ℝ K).reindex (finCongr hK)).repr
  let L : E 2 ≃ₗ[ℝ] E 2 :=
    (LinearEquiv.ofInjective (A : E 2 →ₗ[ℝ] Amb 2) hA).trans R.toLinearEquiv
  refine ⟨L.toContinuousLinearEquiv, fun ξ η => ?_⟩
  show ⟪R (LinearEquiv.ofInjective (A : E 2 →ₗ[ℝ] Amb 2) hA ξ),
    R (LinearEquiv.ofInjective (A : E 2 →ₗ[ℝ] Amb 2) hA η)⟫ = _
  rw [R.inner_map_map]
  rfl

lemma co_gram_det (A : E 2 →L[ℝ] Amb 2) (B : E 2 ≃L[ℝ] E 2)
    (hB : ∀ ξ η, ⟪B ξ, B η⟫ = ⟪A ξ, A η⟫) :
    (Matrix.gram ℝ fun i => A (e i)).det = |LinearMap.det (B : E 2 →ₗ[ℝ] E 2)| ^ 2 := by
  have h2 := LinearMap.normDet_sq_eq_det_gram (𝕜 := ℝ) (B : E 2 →ₗ[ℝ] E 2)
    (EuclideanSpace.basisFun (Fin 2) ℝ)
  have hg : Matrix.gram ℝ (fun i => A (e i)) =
      Matrix.gram ℝ (fun i => (B : E 2 →ₗ[ℝ] E 2) (EuclideanSpace.basisFun (Fin 2) ℝ i)) := by
    ext i j
    simp only [Matrix.gram_apply, EuclideanSpace.basisFun_apply]
    exact (hB _ _).symm
  have h3 : (B : E 2 →ₗ[ℝ] E 2).normDet = |LinearMap.det (B : E 2 →ₗ[ℝ] E 2)| := by
    rw [LinearMap.normDet_eq_norm_det]; rfl
  rw [hg, ← h3]
  simpa using h2.symm

/-! ### The tangential gradient as a function of the differential -/

variable {X : E 2 → Amb 2} {y₀ : E 2} {U : Set (E 2)} {φ : E 2 → ℝ}

/-- `∇^M f = gⁱʲ ∂ᵢf ∂ⱼX` as a function of the differential `ℓ = Df`. -/
def co_tg (X : E 2 → Amb 2) (y : E 2) (ℓ : E 2 →L[ℝ] ℝ) : Amb 2 :=
  ∑ i, ∑ j, ((metric X y)⁻¹ i j * ℓ (e i)) • dX X y j

lemma co_tgrad_eq (X : E 2 → Amb 2) (f : E 2 → ℝ) (y : E 2) :
    tgrad X f y = co_tg X y (fderiv ℝ f y) := rfl

lemma co_tg_smul {y : E 2} (c : ℝ) (ℓ : E 2 →L[ℝ] ℝ) :
    co_tg X y (c • ℓ) = c • co_tg X y ℓ := by
  simp only [co_tg, Finset.smul_sum, smul_smul]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  simp [mul_left_comm]

lemma co_tg_mem (y : E 2) (ℓ : E 2 →L[ℝ] ℝ) : ∃ w, co_tg X y ℓ = fderiv ℝ X y w := by
  refine ⟨∑ j, (∑ i, (metric X y)⁻¹ i j * ℓ (e i)) • e j, ?_⟩
  simp only [map_sum, map_smul, co_tg, Finset.sum_smul, dX]
  exact Finset.sum_comm

lemma co_eq_of_inner (L : E 2 →L[ℝ] Amb 2) {t s : Amb 2} (ht : ∃ w, t = L w) (hs : ∃ v, s = L v)
    (h : ∀ l, ⟪t, L (e l)⟫ = ⟪s, L (e l)⟫) : t = s := by
  obtain ⟨w, rfl⟩ := ht
  obtain ⟨v, rfl⟩ := hs
  have h1 : ∀ u, ⟪L w - L v, L u⟫ = 0 := by
    intro u
    rw [← ze_sum_e u]
    simp only [map_sum, map_smul, inner_sum, real_inner_smul_right, inner_sub_left, h, sub_self,
      Finset.sum_const_zero]
  have h2 := h1 (w - v)
  rw [map_sub] at h2
  exact sub_eq_zero.1 (inner_self_eq_zero.1 h2)

lemma co_tg_inner {y : E 2} (hI : IsImmersionAt X y) (ℓ : E 2 →L[ℝ] ℝ) (l : Fin 2) :
    ⟪co_tg X y ℓ, fderiv ℝ X y (e l)⟫ = ℓ (e l) :=
  inner_lift_dX hI (fun i => ℓ (e i)) l

/-- If `ℓ = ⟨s, DX ·⟩` with `s` tangent, then `∇ℓ = s`. -/
lemma co_tg_eq {y : E 2} (hI : IsImmersionAt X y) (v : E 2) (ℓ : E 2 →L[ℝ] ℝ)
    (hℓ : ∀ u, ℓ u = ⟪fderiv ℝ X y v, fderiv ℝ X y u⟫) :
    co_tg X y ℓ = fderiv ℝ X y v :=
  co_eq_of_inner _ (co_tg_mem y ℓ) ⟨v, rfl⟩ fun l => by
    rw [co_tg_inner hI, hℓ, real_inner_comm]

/-! ### Continuity at `y₀` -/

section Cont

variable (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)

include hU hy₀ hX

lemma co_cont_fderiv : ContinuousAt (fun y => fderiv ℝ X y) y₀ := by
  have hc : ContDiffAt ℝ ∞ X y₀ := hX.contDiffAt (hU.mem_nhds hy₀)
  exact (hc.fderiv_right (m := 0) (by simp)).continuousAt

lemma co_cont_dX (i : Fin 2) : ContinuousAt (fun y => dX X y i) y₀ :=
  (co_cont_fderiv hU hy₀ hX).clm_apply continuousAt_const

lemma co_cont_metric : ContinuousAt (metric X) y₀ := by
  refine continuousAt_pi.2 fun i => continuousAt_pi.2 fun j => ?_
  exact (co_cont_dX hU hy₀ hX i).inner (co_cont_dX hU hy₀ hX j)

lemma co_cont_inv (hI : IsImmersionAt X y₀) :
    ContinuousAt (fun y => (metric X y)⁻¹) y₀ := by
  have hdet : (metric X y₀).det ≠ 0 := (isUnit_iff_ne_zero.1 (isUnit_det_metric hI))
  have h1 : ContinuousAt Ring.inverse (metric X y₀).det := by
    have : (Ring.inverse : ℝ → ℝ) = Inv.inv := by exact Ring.inverse_eq_inv'
    rw [this]; exact continuousAt_inv₀ hdet
  exact (continuousAt_matrix_inv _ h1).comp (co_cont_metric hU hy₀ hX)

lemma co_cont_sqrtdet : ContinuousAt (fun y => Real.sqrt (metric X y).det) y₀ :=
  (Continuous.continuousAt (Continuous.matrix_det continuous_id)).comp
    (co_cont_metric hU hy₀ hX) |>.sqrt

lemma co_tg_tendsto (hI : IsImmersionAt X y₀) {α : Type*} {l : Filter α} {y : α → E 2}
    {ℓ : α → E 2 →L[ℝ] ℝ} {ℓ₀ : E 2 →L[ℝ] ℝ} (hy : Tendsto y l (𝓝 y₀))
    (hℓ : Tendsto ℓ l (𝓝 ℓ₀)) :
    Tendsto (fun a => co_tg X (y a) (ℓ a)) l (𝓝 (co_tg X y₀ ℓ₀)) := by
  unfold co_tg
  refine tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun j _ => ?_
  have h1 : Tendsto (fun a => (metric X (y a))⁻¹ i j) l (𝓝 ((metric X y₀)⁻¹ i j)) :=
    (continuousAt_pi.1 (continuousAt_pi.1 (co_cont_inv hU hy₀ hX hI) i) j).tendsto.comp hy
  have h2 : Tendsto (fun a => ℓ a (e i)) l (𝓝 (ℓ₀ (e i))) :=
    ((ContinuousLinearMap.apply ℝ ℝ (e i)).continuous.tendsto ℓ₀).comp hℓ
  have h3 : Tendsto (fun a => dX X (y a) j) l (𝓝 (dX X y₀ j)) :=
    (co_cont_dX hU hy₀ hX j).tendsto.comp hy
  exact (h1.mul h2).smul h3

/-- Uniform bounds near `y₀`. -/
lemma co_bound (hI : IsImmersionAt X y₀) :
    ∃ K δ : ℝ, 0 < K ∧ 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ →
      (∀ ℓ : E 2 →L[ℝ] ℝ, ‖co_tg X y ℓ‖ ≤ K * ‖ℓ‖) ∧ Real.sqrt (metric X y).det ≤ K := by
  set K₁ : ℝ := ∑ i, ∑ j, (|(metric X y₀)⁻¹ i j| + 1) * (‖dX X y₀ j‖ + 1) with hK₁
  have hK₁0 : 0 ≤ K₁ := by
    refine Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => ?_
    positivity
  have hev1 : ∀ᶠ y in 𝓝 y₀, ∀ i j, |(metric X y)⁻¹ i j| < |(metric X y₀)⁻¹ i j| + 1 := by
    rw [Filter.eventually_all]; intro i
    rw [Filter.eventually_all]; intro j
    have hc : ContinuousAt (fun y => (metric X y)⁻¹ i j) y₀ :=
      continuousAt_pi.1 (continuousAt_pi.1 (co_cont_inv hU hy₀ hX hI) i) j
    exact (hc.abs.tendsto).eventually (eventually_lt_nhds (lt_add_one _))
  have hev2 : ∀ᶠ y in 𝓝 y₀, ∀ j, ‖dX X y j‖ < ‖dX X y₀ j‖ + 1 := by
    rw [Filter.eventually_all]; intro j
    exact ((co_cont_dX hU hy₀ hX j).norm.tendsto).eventually (eventually_lt_nhds (lt_add_one _))
  have hev3 : ∀ᶠ y in 𝓝 y₀, Real.sqrt (metric X y).det < Real.sqrt (metric X y₀).det + 1 :=
    ((co_cont_sqrtdet hU hy₀ hX).tendsto).eventually (eventually_lt_nhds (lt_add_one _))
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff.1 (hev1.and (hev2.and hev3))
  refine ⟨K₁ + Real.sqrt (metric X y₀).det + 1, δ, by positivity, hδ, fun y hy => ?_⟩
  obtain ⟨h1, h2, h3⟩ := hball (by rwa [dist_eq_norm])
  refine ⟨fun ℓ => ?_, by linarith [Real.sqrt_nonneg (metric X y₀).det]⟩
  have hℓ : ∀ i, |ℓ (e i)| ≤ ‖ℓ‖ := fun i => by
    have := ℓ.le_opNorm (e i)
    simpa [PiLp.norm_single] using this
  have hℓ0 := norm_nonneg ℓ
  calc ‖co_tg X y ℓ‖ ≤ ∑ i, ∑ j, ‖((metric X y)⁻¹ i j * ℓ (e i)) • dX X y j‖ := by
        refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun i _ => norm_sum_le _ _)
    _ ≤ ∑ i, ∑ j, (|(metric X y₀)⁻¹ i j| + 1) * (‖dX X y₀ j‖ + 1) * ‖ℓ‖ := by
        refine Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => ?_
        rw [norm_smul, Real.norm_eq_abs, abs_mul]
        have a1 := (h1 i j).le
        have a2 := (h2 j).le
        have a3 := hℓ i
        have : 0 ≤ |(metric X y)⁻¹ i j| := abs_nonneg _
        calc |(metric X y)⁻¹ i j| * |ℓ (e i)| * ‖dX X y j‖
            ≤ (|(metric X y₀)⁻¹ i j| + 1) * ‖ℓ‖ * (‖dX X y₀ j‖ + 1) := by
              gcongr
          _ = _ := by ring
    _ = K₁ * ‖ℓ‖ := by
        rw [hK₁, Finset.sum_mul]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [Finset.sum_mul]
    _ ≤ (K₁ + Real.sqrt (metric X y₀).det + 1) * ‖ℓ‖ := by
        refine mul_le_mul_of_nonneg_right ?_ hℓ0
        linarith [Real.sqrt_nonneg (metric X y₀).det]

end Cont

/-- The concentration density. -/
noncomputable def concDens (X : E 2 → Amb 2) (φ : E 2 → ℝ) (ε : ℝ) (y : E 2) : ℝ :=
  ε ^ 2 * ‖tgrad X (ab_rho X φ) y‖ ^ 2 / (2 * ab_rho X φ y * (ab_rho X φ y + ε ^ 2) ^ 2) *
    Real.sqrt (metric X y).det

/-! ### The pointwise limit -/

/-- The rescaled differential `s⁻³ Dρ(y₀ + sξ)`, written in terms of convergent pieces. -/
def co_L (X : E 2 → Amb 2) (φ : E 2 → ℝ) (y₀ ξ : E 2) (s : ℝ) : E 2 →L[ℝ] ℝ :=
  (2 * (ab_a X (y₀ + s • ξ) / s ^ 2)) •
      (innerSL ℝ (s⁻¹ • X (y₀ + s • ξ))).comp (fderiv ℝ X (y₀ + s • ξ)) +
    (2 * (φ (y₀ + s • ξ) / s ^ 2)) • (s⁻¹ • fderiv ℝ φ (y₀ + s • ξ))

section Pt

variable (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U) (hI : IsImmersionAt X y₀)
  (hL : IsLagrangianAt X y₀) (h0 : X y₀ = 0) (hφs : ContDiffOn ℝ ∞ φ U)
  (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) (hφ0 : φ y₀ = 0)

lemma co_tendsto_y (ξ : E 2) : Tendsto (fun s : ℝ => y₀ + s • ξ) (𝓝[>] 0) (𝓝 y₀) := by
  have : Tendsto (fun s : ℝ => y₀ + s • ξ) (𝓝 0) (𝓝 (y₀ + (0 : ℝ) • ξ)) :=
    (continuous_const.add (continuous_id.smul continuous_const)).tendsto 0
  simpa using this.mono_left nhdsWithin_le_nhds

lemma co_eventually_small {δ : ℝ} (hδ : 0 < δ) (ξ : E 2) :
    ∀ᶠ s in 𝓝[>] (0 : ℝ), 0 < s ∧ ‖(y₀ + s • ξ) - y₀‖ < δ := by
  have h : Set.Ioo 0 (δ / (‖ξ‖ + 1)) ∈ 𝓝[>] (0 : ℝ) := Ioo_mem_nhdsGT (by positivity)
  filter_upwards [h] with s hs
  refine ⟨hs.1, ?_⟩
  rw [add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos hs.1]
  have := hs.2
  rw [lt_div_iff₀ (by positivity)] at this
  nlinarith [norm_nonneg ξ]

include hU hy₀ hX h0 in
lemma co_tendsto_X (ξ : E 2) :
    Tendsto (fun s : ℝ => s⁻¹ • X (y₀ + s • ξ)) (𝓝[>] 0) (𝓝 (fderiv ℝ X y₀ ξ)) := by
  have hdX : DifferentiableAt ℝ X y₀ :=
    (hX.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hy₀)
  have hγ : HasDerivAt (fun s : ℝ => y₀ + s • ξ) ξ 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const ξ).const_add y₀
  have hc := hdX.hasFDerivAt.comp_hasDerivAt_of_eq (x := (0 : ℝ)) hγ (by simp)
  simpa [h0] using hc.tendsto_slope_zero_right

include hU hy₀ hX hL h0 hφs hφ hφ0 in
lemma co_tendsto_phi (ξ : E 2) :
    Tendsto (fun s : ℝ => φ (y₀ + s • ξ) / s ^ 2) (𝓝[>] 0) (𝓝 0) := by
  obtain ⟨C, δ, hδ, hb⟩ := height_le hU hy₀ hX hφs hL h0 hφ hφ0
  refine squeeze_zero_norm' (a := fun s => |C| * ‖ξ‖ ^ 3 * s) ?_ ?_
  · filter_upwards [co_eventually_small (y₀ := y₀) hδ ξ] with s hs
    obtain ⟨hs, hsδ⟩ := hs
    have h1 := hb _ hsδ
    rw [add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos hs] at h1
    rw [Real.norm_eq_abs, abs_div, abs_of_pos (by positivity : (0 : ℝ) < s ^ 2),
      div_le_iff₀ (by positivity)]
    calc |φ (y₀ + s • ξ)| ≤ C * (s * ‖ξ‖) ^ 3 := h1
      _ ≤ |C| * (s * ‖ξ‖) ^ 3 := by gcongr; exact le_abs_self C
      _ = _ := by ring
  · have : Tendsto (fun s : ℝ => |C| * ‖ξ‖ ^ 3 * s) (𝓝 0) (𝓝 (|C| * ‖ξ‖ ^ 3 * 0)) :=
      (continuous_const.mul continuous_id).tendsto 0
    simpa using this.mono_left nhdsWithin_le_nhds

include hU hy₀ hX hL h0 hφ in
lemma co_tendsto_dphi (ξ : E 2) :
    Tendsto (fun s : ℝ => s⁻¹ • fderiv ℝ φ (y₀ + s • ξ)) (𝓝[>] 0) (𝓝 0) := by
  obtain ⟨C, δ, hδ, hb⟩ := fderiv_height_le hU hy₀ hX hL h0 hφ
  refine squeeze_zero_norm' (a := fun s => |C| * ‖ξ‖ ^ 2 * s) ?_ ?_
  · filter_upwards [co_eventually_small (y₀ := y₀) hδ ξ] with s hs
    obtain ⟨hs, hsδ⟩ := hs
    have h1 := hb _ hsδ
    rw [add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos hs] at h1
    rw [norm_smul, Real.norm_eq_abs, abs_inv, abs_of_pos hs, inv_mul_le_iff₀ hs]
    calc ‖fderiv ℝ φ (y₀ + s • ξ)‖ ≤ C * (s * ‖ξ‖) ^ 2 := h1
      _ ≤ |C| * (s * ‖ξ‖) ^ 2 := by gcongr; exact le_abs_self C
      _ = _ := by ring
  · have : Tendsto (fun s : ℝ => |C| * ‖ξ‖ ^ 2 * s) (𝓝 0) (𝓝 (|C| * ‖ξ‖ ^ 2 * 0)) :=
      (continuous_const.mul continuous_id).tendsto 0
    simpa using this.mono_left nhdsWithin_le_nhds

include hU hy₀ hX h0 in
lemma co_tendsto_a (ξ : E 2) :
    Tendsto (fun s : ℝ => ab_a X (y₀ + s • ξ) / s ^ 2) (𝓝[>] 0)
      (𝓝 (‖fderiv ℝ X y₀ ξ‖ ^ 2 / 2)) := by
  have hZ := co_tendsto_X hU hy₀ hX h0 ξ
  have h1 : Tendsto (fun s : ℝ => ‖s⁻¹ • X (y₀ + s • ξ)‖ ^ 2 / 2) (𝓝[>] 0)
      (𝓝 (‖fderiv ℝ X y₀ ξ‖ ^ 2 / 2)) := (hZ.norm.pow 2).div_const 2
  refine h1.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with s hs
  have hs : (0 : ℝ) < s := hs
  unfold ab_a
  rw [norm_smul, Real.norm_eq_abs, abs_inv, abs_of_pos hs]
  field_simp

include hU hy₀ hX h0 in
lemma co_tendsto_comp (ξ : E 2) :
    Tendsto (fun s : ℝ => (innerSL ℝ (s⁻¹ • X (y₀ + s • ξ))).comp (fderiv ℝ X (y₀ + s • ξ)))
      (𝓝[>] 0) (𝓝 ((innerSL ℝ (fderiv ℝ X y₀ ξ)).comp (fderiv ℝ X y₀))) := by
  have hZ := co_tendsto_X hU hy₀ hX h0 ξ
  have hD : Tendsto (fun s : ℝ => fderiv ℝ X (y₀ + s • ξ)) (𝓝[>] 0) (𝓝 (fderiv ℝ X y₀)) :=
    (co_cont_fderiv hU hy₀ hX).tendsto.comp (co_tendsto_y ξ)
  have hi : Continuous (fun z : Amb 2 => innerSL ℝ z) :=
    (innerSL ℝ : Amb 2 →L[ℝ] Amb 2 →L[ℝ] ℝ).continuous
  have hc : Continuous (fun p : Amb 2 × (E 2 →L[ℝ] Amb 2) => (innerSL ℝ p.1).comp p.2) :=
    (hi.comp continuous_fst).clm_comp continuous_snd
  have hp := hZ.prodMk_nhds hD
  have h1 := hc.continuousAt.tendsto.comp hp
  exact h1

include hU hy₀ hX hL h0 hφs hφ hφ0 in
lemma co_tendsto_L (ξ : E 2) :
    Tendsto (co_L X φ y₀ ξ) (𝓝[>] 0)
      (𝓝 ((‖fderiv ℝ X y₀ ξ‖ ^ 2) • (innerSL ℝ (fderiv ℝ X y₀ ξ)).comp (fderiv ℝ X y₀))) := by
  have ha := co_tendsto_a hU hy₀ hX h0 ξ
  have hcomp := co_tendsto_comp hU hy₀ hX h0 ξ
  have hφ2 := (co_tendsto_phi hU hy₀ hX hL h0 hφs hφ hφ0 ξ).const_mul 2
  have hdφ := co_tendsto_dphi hU hy₀ hX hL h0 hφ ξ
  have := ((ha.const_mul 2).smul hcomp).add (hφ2.smul hdφ)
  have e1 : 2 * (‖fderiv ℝ X y₀ ξ‖ ^ 2 / 2) = ‖fderiv ℝ X y₀ ξ‖ ^ 2 := by ring
  rw [e1, mul_zero, zero_smul, add_zero] at this
  exact this

include hU hX hφs in
lemma co_fderiv_rho {ξ : E 2} {s : ℝ} (hs : s ≠ 0) (hyU : y₀ + s • ξ ∈ U) :
    fderiv ℝ (ab_rho X φ) (y₀ + s • ξ) = s ^ 3 • co_L X φ y₀ ξ s := by
  have hdX : DifferentiableAt ℝ X (y₀ + s • ξ) :=
    (hX.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hyU)
  have hdφ : DifferentiableAt ℝ φ (y₀ + s • ξ) :=
    (hφs.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hyU)
  rw [(ab_hasFDerivAt_rho hdX hdφ).fderiv]
  unfold co_L
  ext u
  simp only [add_apply, smul_apply,
    ContinuousLinearMap.comp_apply, innerSL_apply_apply, real_inner_smul_left, smul_eq_mul]
  field_simp

include hU hy₀ hX hI hL h0 hφs hφ hφ0 in
lemma co_tendsto_T (ξ : E 2) :
    Tendsto (fun s : ℝ => ‖co_tg X (y₀ + s • ξ) (co_L X φ y₀ ξ s)‖ ^ 2) (𝓝[>] 0)
      (𝓝 (‖fderiv ℝ X y₀ ξ‖ ^ 6)) := by
  have h1 := co_tg_tendsto hU hy₀ hX hI (co_tendsto_y ξ) (co_tendsto_L hU hy₀ hX hL h0 hφs hφ hφ0 ξ)
  have h2 : co_tg X y₀ ((‖fderiv ℝ X y₀ ξ‖ ^ 2) • (innerSL ℝ (fderiv ℝ X y₀ ξ)).comp
      (fderiv ℝ X y₀)) = fderiv ℝ X y₀ (‖fderiv ℝ X y₀ ξ‖ ^ 2 • ξ) :=
    co_tg_eq hI _ _ fun u => by
      simp only [smul_apply, ContinuousLinearMap.comp_apply,
        innerSL_apply_apply, map_smul, real_inner_smul_left, smul_eq_mul]
  rw [h2] at h1
  have h3 : ‖fderiv ℝ X y₀ (‖fderiv ℝ X y₀ ξ‖ ^ 2 • ξ)‖ ^ 2 = ‖fderiv ℝ X y₀ ξ‖ ^ 6 := by
    rw [map_smul, norm_smul, Real.norm_of_nonneg (by positivity)]
    ring
  have h4 := h1.norm.pow 2
  rw [h3] at h4
  exact h4

include hU hy₀ hX h0 hL hφs hφ hφ0 in
lemma co_tendsto_r (ξ : E 2) :
    Tendsto (fun s : ℝ => ab_rho X φ (y₀ + s • ξ) / s ^ 4) (𝓝[>] 0)
      (𝓝 (‖fderiv ℝ X y₀ ξ‖ ^ 4 / 4)) := by
  have h1 := (co_tendsto_a hU hy₀ hX h0 ξ).pow 2
  have h2 := (co_tendsto_phi hU hy₀ hX hL h0 hφs hφ hφ0 ξ).pow 2
  have h3 := h1.add h2
  have e : (‖fderiv ℝ X y₀ ξ‖ ^ 2 / 2) ^ 2 + (0 : ℝ) ^ 2 = ‖fderiv ℝ X y₀ ξ‖ ^ 4 / 4 := by ring
  rw [e] at h3
  refine h3.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with s hs
  have hs : (0 : ℝ) < s := hs
  unfold ab_rho
  field_simp

include hU hy₀ hX hI hL h0 hφs hφ hφ0 in
lemma co_pt_limit (ξ : E 2) (hξ : ξ ≠ 0) :
    Tendsto (fun s : ℝ => s ^ 2 * concDens X φ (s ^ 2) (y₀ + s • ξ)) (𝓝[>] 0)
      (𝓝 (2 * ‖fderiv ℝ X y₀ ξ‖ ^ 2 / (‖fderiv ℝ X y₀ ξ‖ ^ 4 / 4 + 1) ^ 2 *
        Real.sqrt (metric X y₀).det)) := by
  have hAξ : fderiv ℝ X y₀ ξ ≠ 0 := fun h => hξ ((ze_inj hI) (by rw [h, map_zero]))
  have hm : 0 < ‖fderiv ℝ X y₀ ξ‖ := norm_pos_iff.2 hAξ
  set m := ‖fderiv ℝ X y₀ ξ‖ with hmdef
  have hT := co_tendsto_T hU hy₀ hX hI hL h0 hφs hφ hφ0 ξ
  have hr := co_tendsto_r hU hy₀ hX hL h0 hφs hφ hφ0 ξ
  have hsd : Tendsto (fun s : ℝ => Real.sqrt (metric X (y₀ + s • ξ)).det) (𝓝[>] 0)
      (𝓝 (Real.sqrt (metric X y₀).det)) :=
    (co_cont_sqrtdet hU hy₀ hX).tendsto.comp (co_tendsto_y ξ)
  have hden : Tendsto (fun s : ℝ => 2 * (ab_rho X φ (y₀ + s • ξ) / s ^ 4) *
      (ab_rho X φ (y₀ + s • ξ) / s ^ 4 + 1) ^ 2) (𝓝[>] 0)
      (𝓝 (2 * (m ^ 4 / 4) * (m ^ 4 / 4 + 1) ^ 2)) :=
    (hr.const_mul 2).mul ((hr.add_const 1).pow 2)
  have hne : 2 * (m ^ 4 / 4) * (m ^ 4 / 4 + 1) ^ 2 ≠ 0 := by positivity
  have hP := (hT.mul hsd).div hden hne
  have e : m ^ 6 * Real.sqrt (metric X y₀).det / (2 * (m ^ 4 / 4) * (m ^ 4 / 4 + 1) ^ 2) =
      2 * m ^ 2 / (m ^ 4 / 4 + 1) ^ 2 * Real.sqrt (metric X y₀).det := by
    field_simp
    ring
  rw [e] at hP
  refine hP.congr' ?_
  obtain ⟨c, C, δ, hc, hδ, hb⟩ := rho_bounds hU hy₀ hX hI hL h0 hφs hφ hφ0
  filter_upwards [co_eventually_small (y₀ := y₀) hδ ξ,
    (co_tendsto_y ξ).eventually (hU.mem_nhds hy₀)] with s hs1 hs2
  obtain ⟨hs, hsδ⟩ := hs1
  have hρ := (hb _ hsδ).1
  rw [add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos hs] at hρ
  have hrpos : 0 < c * (s * ‖ξ‖) ^ 4 := by
    have : 0 < ‖ξ‖ := norm_pos_iff.2 hξ
    positivity
  have hρ0 : ab_rho X φ (y₀ + s • ξ) ≠ 0 := (lt_of_lt_of_le hrpos hρ).ne'
  have ht : ‖tgrad X (ab_rho X φ) (y₀ + s • ξ)‖ ^ 2 =
      s ^ 6 * ‖co_tg X (y₀ + s • ξ) (co_L X φ y₀ ξ s)‖ ^ 2 := by
    rw [co_tgrad_eq, co_fderiv_rho hU hX hφs hs.ne' hs2, co_tg_smul, norm_smul,
      Real.norm_eq_abs, abs_of_pos (pow_pos hs 3)]
    ring
  simp only [Pi.div_apply, concDens]
  rw [ht]
  generalize ab_rho X φ (y₀ + s • ξ) = ρ at hρ0 ⊢
  have hs0 : s ≠ 0 := hs.ne'
  field_simp

include h0 hφ0 in
lemma co_concDens_zero (ε : ℝ) : concDens X φ ε y₀ = 0 := by
  have : ab_rho X φ y₀ = 0 := by simp [ab_rho, ab_a, h0, hφ0]
  simp [concDens, this]

include hU hy₀ hX hI hL h0 hφs hφ hφ0 in
lemma co_dominate : ∃ K c δ : ℝ, 0 ≤ K ∧ 0 < c ∧ 0 < δ ∧ ∀ s : ℝ, 0 < s → ∀ ξ : E 2,
    s * ‖ξ‖ < δ →
      ‖s ^ 2 * concDens X φ (s ^ 2) (y₀ + s • ξ)‖ ≤ K * (‖ξ‖ ^ 2 / (1 + c * ‖ξ‖ ^ 4) ^ 2) := by
  obtain ⟨c, C, δ₁, hc, hδ₁, hb⟩ := rho_bounds hU hy₀ hX hI hL h0 hφs hφ hφ0
  obtain ⟨C₂, δ₂, hδ₂, hb₂⟩ := fderiv_rho_le hU hy₀ hX hI hL h0 hφs hφ hφ0
  obtain ⟨K₃, δ₃, hK₃, hδ₃, hb₃⟩ := co_bound hU hy₀ hX hI
  refine ⟨K₃ ^ 3 * C₂ ^ 2 / (2 * c), c, min δ₁ (min δ₂ δ₃), by positivity, hc,
    lt_min hδ₁ (lt_min hδ₂ hδ₃), fun s hs ξ hsξ => ?_⟩
  by_cases hξ : ξ = 0
  · subst hξ
    simp [co_concDens_zero h0 hφ0]
  have ht : 0 < ‖ξ‖ := norm_pos_iff.2 hξ
  set t := ‖ξ‖ with htdef
  have hy : ‖y₀ + s • ξ - y₀‖ = s * t := by
    rw [add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos hs]
  simp only [lt_min_iff] at hsξ
  obtain ⟨h1, h2, h3⟩ := hsξ
  have hρ := (hb (y₀ + s • ξ) (by rw [hy]; exact h1)).1
  have hD := hb₂ (y₀ + s • ξ) (by rw [hy]; exact h2)
  obtain ⟨hT, hsd⟩ := hb₃ (y₀ + s • ξ) (by rw [hy]; exact h3)
  rw [hy] at hρ hD
  have hN : ‖tgrad X (ab_rho X φ) (y₀ + s • ξ)‖ ≤ K₃ * (C₂ * (s * t) ^ 3) := by
    rw [co_tgrad_eq]
    exact (hT _).trans (mul_le_mul_of_nonneg_left hD hK₃.le)
  have hN2 := pow_le_pow_left₀ (norm_nonneg _) hN 2
  set ρ := ab_rho X φ (y₀ + s • ξ) with hρdef
  set sd := Real.sqrt (metric X (y₀ + s • ξ)).det with hsddef
  set N := ‖tgrad X (ab_rho X φ) (y₀ + s • ξ)‖ with hNdef
  have hr : 0 < c * (s * t) ^ 4 := by positivity
  have hρpos : 0 < ρ := lt_of_lt_of_le hr hρ
  have hsd0 : 0 ≤ sd := Real.sqrt_nonneg _
  have hval : s ^ 2 * concDens X φ (s ^ 2) (y₀ + s • ξ) =
      (s ^ 2 * ((s ^ 2) ^ 2 * (N ^ 2 * sd))) / (2 * ρ * (ρ + (s ^ 2) ^ 2) ^ 2) := by
    simp only [concDens]
    ring
  have hnum : s ^ 2 * ((s ^ 2) ^ 2 * (N ^ 2 * sd)) ≤
      s ^ 2 * ((s ^ 2) ^ 2 * ((K₃ * (C₂ * (s * t) ^ 3)) ^ 2 * K₃)) := by
    gcongr
  have hden : 2 * (c * (s * t) ^ 4) * (c * (s * t) ^ 4 + (s ^ 2) ^ 2) ^ 2 ≤
      2 * ρ * (ρ + (s ^ 2) ^ 2) ^ 2 := by gcongr
  have hden0 : 0 < 2 * (c * (s * t) ^ 4) * (c * (s * t) ^ 4 + (s ^ 2) ^ 2) ^ 2 := by positivity
  rw [hval, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  calc (s ^ 2 * ((s ^ 2) ^ 2 * (N ^ 2 * sd))) / (2 * ρ * (ρ + (s ^ 2) ^ 2) ^ 2)
      ≤ (s ^ 2 * ((s ^ 2) ^ 2 * ((K₃ * (C₂ * (s * t) ^ 3)) ^ 2 * K₃))) /
          (2 * (c * (s * t) ^ 4) * (c * (s * t) ^ 4 + (s ^ 2) ^ 2) ^ 2) :=
        div_le_div₀ (by positivity) hnum hden0 hden
    _ = K₃ ^ 3 * C₂ ^ 2 / (2 * c) * (t ^ 2 / (1 + c * t ^ 4) ^ 2) := by
        have : 0 < 1 + c * t ^ 4 := by positivity
        field_simp
        ring

include hU hX hφs in
lemma co_continuousAt_conc {y : E 2} (hyU : y ∈ U) (hIy : IsImmersionAt X y)
    (hρ : 0 < ab_rho X φ y) (ε : ℝ) : ContinuousAt (concDens X φ ε) y := by
  have hXc : ContDiffAt ℝ ∞ X y := hX.contDiffAt (hU.mem_nhds hyU)
  have hφc : ContDiffAt ℝ ∞ φ y := hφs.contDiffAt (hU.mem_nhds hyU)
  have hρc : ContDiffAt ℝ ∞ (ab_rho X φ) y := by
    have : ab_rho X φ = fun z => (‖X z‖ ^ 2 / 2) ^ 2 + φ z ^ 2 := by
      funext z; simp [ab_rho, ab_a]
    rw [this]
    exact (((hXc.norm_sq ℝ).div_const 2).pow 2).add (hφc.pow 2)
  have hρcont : ContinuousAt (ab_rho X φ) y := hρc.continuousAt
  have hDρ : ContinuousAt (fun z => fderiv ℝ (ab_rho X φ) z) y :=
    (hρc.fderiv_right (m := 0) (by simp)).continuousAt
  have hT : ContinuousAt (fun z => tgrad X (ab_rho X φ) z) y :=
    (co_tg_tendsto hU hyU hX hIy (l := 𝓝 y) (y := id) tendsto_id hDρ.tendsto)
  have hden : 2 * ab_rho X φ y * (ab_rho X φ y + ε ^ 2) ^ 2 ≠ 0 := by positivity
  unfold concDens
  exact ((continuousAt_const.mul (hT.norm.pow 2)).div
    ((continuousAt_const.mul hρcont).mul ((hρcont.add continuousAt_const).pow 2)) hden).mul
    (co_cont_sqrtdet hU hyU hX)

end Pt

/-! ### Rescaling and the main theorem -/

lemma co_rescale (f : E 2 → ℝ) {S : Set (E 2)} (hS : MeasurableSet S) {ε : ℝ} (hε : 0 < ε)
    (y₀ : E 2) :
    ∫ y in S, f y = ∫ ξ : E 2, ε * S.indicator f (y₀ + Real.sqrt ε • ξ) := by
  have hR : 0 < Real.sqrt ε := Real.sqrt_pos.2 hε
  have h1 : ∫ y in S, f y = ∫ z : E 2, S.indicator f (y₀ + z) := by
    rw [← integral_indicator hS]
    exact (integral_add_left_eq_self (μ := volume) (S.indicator f) y₀).symm
  have h2 := Measure.integral_comp_smul (volume : Measure (E 2)) (fun z : E 2 => S.indicator f (y₀ + z))
    (Real.sqrt ε)
  have e : |((Real.sqrt ε) ^ Module.finrank ℝ (E 2))⁻¹| = ε⁻¹ := by
    rw [finrank_euclideanSpace_fin, Real.sq_sqrt hε.le, abs_of_pos (inv_pos.2 hε)]
  rw [e, smul_eq_mul] at h2
  rw [h1, integral_const_mul, h2]
  field_simp

/-- The rescaled integrand `h_ε(ξ) = ε · 1_{B(y₀,δ)} concDens ε (y₀ + √ε ξ)`. -/
def co_h (X : E 2 → Amb 2) (φ : E 2 → ℝ) (y₀ : E 2) (δ : ℝ) (ε : ℝ) (ξ : E 2) : ℝ :=
  ε * (ball y₀ δ).indicator (concDens X φ ε) (y₀ + Real.sqrt ε • ξ)

/-- **Away from `y₀`** the density is `O(ε²)`: if `ρ ≥ c > 0` and `‖∇ρ‖² √det ≤ K` on `S`, then
`concDens ε ≤ ε² K / (2c³)` on `S`. -/
theorem concDens_le_of_rho_ge (X : E 2 → Amb 2) (φ : E 2 → ℝ) {S : Set (E 2)} {c K : ℝ}
    (hc : 0 < c) (hρ : ∀ y ∈ S, c ≤ ab_rho X φ y)
    (hK : ∀ y ∈ S, ‖tgrad X (ab_rho X φ) y‖ ^ 2 * Real.sqrt (metric X y).det ≤ K)
    {ε : ℝ} (hε : 0 < ε) :
    ∀ y ∈ S, concDens X φ ε y ≤ ε ^ 2 * K / (2 * c ^ 3) := by
  intro y hy
  have hρy := hρ y hy
  have hKy := hK y hy
  set N := ‖tgrad X (ab_rho X φ) y‖ ^ 2 * Real.sqrt (metric X y).det with hN
  have hN0 : 0 ≤ N := by positivity
  set ρ := ab_rho X φ y with hρdef
  have hρpos : 0 < ρ := lt_of_lt_of_le hc hρy
  have hval : concDens X φ ε y = ε ^ 2 * N / (2 * ρ * (ρ + ε ^ 2) ^ 2) := by
    simp only [concDens]
    ring
  rw [hval]
  have hcε : c ≤ ρ + ε ^ 2 := by nlinarith [sq_nonneg ε]
  have hden : 2 * c ^ 3 ≤ 2 * ρ * (ρ + ε ^ 2) ^ 2 := by
    calc 2 * c ^ 3 = 2 * c * c ^ 2 := by ring
      _ ≤ 2 * ρ * (ρ + ε ^ 2) ^ 2 :=
        mul_le_mul (by linarith) (pow_le_pow_left₀ hc.le hcε 2) (by positivity) (by positivity)
  exact div_le_div₀ (mul_nonneg (sq_nonneg ε) (hN0.trans hKy))
    (mul_le_mul_of_nonneg_left hKy (by positivity))
    (by positivity) hden

/-- **Local concentration.** For small `δ`, `∫_{B(y₀,δ)} concDens ε → 4π` as `ε → 0⁺`.
(`hIall`, that `X` is an immersion on all of `U`, is the one extra hypothesis, used for the
measurability of the integrand.) -/
theorem tendsto_integral_concDens (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : IsImmersionAt X y₀) (hL : IsLagrangianAt X y₀) (h0 : X y₀ = 0)
    (hφs : ContDiffOn ℝ ∞ φ U)
    (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) (hφ0 : φ y₀ = 0)
    (hIall : ∀ y ∈ U, IsImmersionAt X y) :
    ∃ δ₀ > 0, ∀ δ, 0 < δ → δ ≤ δ₀ →
      Tendsto (fun ε => ∫ y in ball y₀ δ, concDens X φ ε y) (𝓝[>] 0) (𝓝 (4 * Real.pi)) := by
  obtain ⟨K, c, δ₁, hK, hc, hδ₁, hdom⟩ := co_dominate hU hy₀ hX hI hL h0 hφs hφ hφ0
  obtain ⟨c₁, C₁, δ₂, hc₁, hδ₂, hρb⟩ := rho_bounds hU hy₀ hX hI hL h0 hφs hφ hφ0
  obtain ⟨ε₀, hε₀, hballU⟩ := Metric.isOpen_iff.1 hU y₀ hy₀
  refine ⟨min (min δ₁ δ₂) ε₀, lt_min (lt_min hδ₁ hδ₂) hε₀, fun δ hδ hδ₀ => ?_⟩
  have hδ1 : δ ≤ δ₁ := hδ₀.trans ((min_le_left _ _).trans (min_le_left _ _))
  have hδ2 : δ ≤ δ₂ := hδ₀.trans ((min_le_left _ _).trans (min_le_right _ _))
  have hδ3 : δ ≤ ε₀ := hδ₀.trans (min_le_right _ _)
  have hSU : ball y₀ δ ⊆ U := fun y hy => hballU (ball_subset_ball hδ3 hy)
  -- the linear model
  obtain ⟨B, hB⟩ := co_exists_B (fderiv ℝ X y₀) (ze_inj hI)
  have hsq : Real.sqrt (metric X y₀).det = |LinearMap.det (B : E 2 →ₗ[ℝ] E 2)| := by
    have h := co_gram_det (fderiv ℝ X y₀) B hB
    have e1 : metric X y₀ = Matrix.gram ℝ fun i => fderiv ℝ X y₀ (e i) := rfl
    rw [e1, h, Real.sqrt_sq (abs_nonneg _)]
  have hBnorm : ∀ ξ, ‖B ξ‖ = ‖fderiv ℝ X y₀ ξ‖ := fun ξ => by
    have h := hB ξ ξ
    rw [real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq] at h
    exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 h
  have hresc : ∀ ε : ℝ, 0 < ε →
      ∫ y in ball y₀ δ, concDens X φ ε y = ∫ ξ, co_h X φ y₀ δ ε ξ := fun ε hε =>
    co_rescale _ measurableSet_ball hε y₀
  -- measurability
  have hmeas : ∀ᶠ ε in 𝓝[>] (0 : ℝ), AEStronglyMeasurable (co_h X φ y₀ δ ε) volume := by
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hε : 0 < ε := hε
    obtain ⟨R, hRdef⟩ : ∃ R, R = Real.sqrt ε := ⟨_, rfl⟩
    have hR : 0 < R := hRdef ▸ Real.sqrt_pos.2 hε
    have hcR : Continuous fun ξ : E 2 => y₀ + R • ξ := by fun_prop
    set T : Set (E 2) := (fun ξ : E 2 => y₀ + R • ξ) ⁻¹' ball y₀ δ ∩ {ξ | ξ ≠ 0} with hT
    have hTm : MeasurableSet T :=
      ((isOpen_ball.preimage hcR).inter isOpen_ne).measurableSet
    have hcont : ContinuousOn (concDens X φ ε) (ball y₀ δ \ {y₀}) := by
      intro y hy
      have hy1 : ‖y - y₀‖ < δ₂ := lt_of_lt_of_le (mem_ball_iff_norm.1 hy.1) hδ2
      have hyne : 0 < ‖y - y₀‖ := norm_pos_iff.2 (sub_ne_zero.2 hy.2)
      have hρpos : 0 < ab_rho X φ y :=
        lt_of_lt_of_le (by positivity) (hρb y hy1).1
      exact (co_continuousAt_conc hU hX hφs (hSU hy.1) (hIall y (hSU hy.1)) hρpos ε
        ).continuousWithinAt
    have hg : ContinuousOn (fun ξ : E 2 => ε * concDens X φ ε (y₀ + R • ξ)) T := by
      refine continuousOn_const.mul (hcont.comp hcR.continuousOn fun ξ hξ => ⟨hξ.1, ?_⟩)
      intro hy
      have h1 : R • ξ = 0 := by simpa using hy
      rcases smul_eq_zero.1 h1 with h | h
      · exact hR.ne' h
      · exact hξ.2 h
    have heq : co_h X φ y₀ δ ε = T.indicator (fun ξ : E 2 => ε * concDens X φ ε (y₀ + R • ξ)) := by
      funext ξ
      by_cases hξ : ξ = 0
      · subst hξ
        simp [co_h, Set.indicator, co_concDens_zero h0 hφ0]
      · by_cases hm : y₀ + R • ξ ∈ ball y₀ δ
        · rw [Set.indicator_of_mem (show ξ ∈ T from ⟨hm, hξ⟩)]
          simp only [co_h, ← hRdef, Set.indicator_of_mem hm]
        · rw [Set.indicator_of_notMem (show ξ ∉ T from fun h => hm h.1)]
          simp only [co_h, ← hRdef, Set.indicator_of_notMem hm, mul_zero]
    rw [heq]
    exact (aestronglyMeasurable_indicator_iff hTm).2 (hg.aestronglyMeasurable hTm)
  -- domination
  have hbound : ∀ᶠ ε in 𝓝[>] (0 : ℝ), ∀ᵐ ξ ∂(volume : Measure (E 2)),
      ‖co_h X φ y₀ δ ε ξ‖ ≤ K * (‖ξ‖ ^ 2 / (1 + c * ‖ξ‖ ^ 4) ^ 2) := by
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hε : 0 < ε := hε
    have hR : 0 < Real.sqrt ε := Real.sqrt_pos.2 hε
    refine Filter.Eventually.of_forall fun ξ => ?_
    have hb0 : 0 ≤ K * (‖ξ‖ ^ 2 / (1 + c * ‖ξ‖ ^ 4) ^ 2) := by positivity
    unfold co_h
    by_cases hm : y₀ + Real.sqrt ε • ξ ∈ ball y₀ δ
    · rw [Set.indicator_of_mem hm]
      have hlt : Real.sqrt ε * ‖ξ‖ < δ₁ := by
        have h := mem_ball_iff_norm.1 hm
        rw [add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos hR] at h
        linarith
      have h := hdom (Real.sqrt ε) hR ξ hlt
      rwa [Real.sq_sqrt hε.le] at h
    · rw [Set.indicator_of_notMem hm]
      simpa using hb0
  have hint : Integrable (fun ξ : E 2 => K * (‖ξ‖ ^ 2 / (1 + c * ‖ξ‖ ^ 4) ^ 2)) volume :=
    (integrable_majorant hc).const_mul K
  -- pointwise limit
  have hlim : ∀ᵐ ξ ∂(volume : Measure (E 2)), Tendsto (fun ε => co_h X φ y₀ δ ε ξ) (𝓝[>] 0)
      (𝓝 (2 * ‖B ξ‖ ^ 2 / (‖B ξ‖ ^ 4 / 4 + 1) ^ 2 *
        |LinearMap.det (B : E 2 →ₗ[ℝ] E 2)|)) := by
    refine Filter.Eventually.of_forall fun ξ => ?_
    by_cases hξ : ξ = 0
    · subst hξ
      have h1 : ∀ ε : ℝ, co_h X φ y₀ δ ε 0 = 0 := fun ε => by
        simp [co_h, Set.indicator, co_concDens_zero h0 hφ0]
      simp only [h1, map_zero, norm_zero]
      simpa using tendsto_const_nhds
    · have hp := co_pt_limit hU hy₀ hX hI hL h0 hφs hφ hφ0 ξ hξ
      have hsq' : Tendsto Real.sqrt (𝓝[>] (0 : ℝ)) (𝓝[>] 0) := by
        refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
        · have := Real.continuous_sqrt.tendsto (0 : ℝ)
          simpa using this.mono_left nhdsWithin_le_nhds
        · filter_upwards [self_mem_nhdsWithin] with ε hε
          exact Real.sqrt_pos.2 hε
      have hp2 := hp.comp hsq'
      rw [hsq, ← hBnorm] at hp2
      refine hp2.congr' ?_
      filter_upwards [self_mem_nhdsWithin, hsq'.eventually (co_eventually_small (y₀ := y₀) hδ ξ)]
        with ε hε hs
      have hε : 0 < ε := hε
      have hmem : y₀ + Real.sqrt ε • ξ ∈ ball y₀ δ := mem_ball_iff_norm.2 hs.2
      simp only [Function.comp_apply, co_h, Set.indicator_of_mem hmem, Real.sq_sqrt hε.le]
  have hDCT := tendsto_integral_filter_of_dominated_convergence (μ := volume)
    (l := 𝓝[>] (0 : ℝ)) (F := co_h X φ y₀ δ) _ hmeas hbound hint hlim
  rw [integral_modelDens_linear B] at hDCT
  exact hDCT.congr' (by
    filter_upwards [self_mem_nhdsWithin] with ε hε
    exact (hresc ε hε).symm)

/-- info: 'Whitney.tendsto_integral_concDens' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms tendsto_integral_concDens

/-- info: 'Whitney.concDens_le_of_rho_ge' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms concDens_le_of_rho_ge

end Whitney
