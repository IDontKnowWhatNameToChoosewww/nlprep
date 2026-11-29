import Whitney.Noncongruence
import Whitney.VossWeyl
import Whitney.Germ
import Whitney.Globalize
import Whitney.Theorem1
import Whitney.Scaling

set_option autoImplicit false

/-!
# Invariance of the shrinker equation under reparametrization and unitary maps

For a smooth immersion `X : ℝᵏ → ℂᵛ` and a smooth `ψ : ℝᵏ → ℝᵏ` with invertible derivative everywhere,
`∇^{X∘ψ}(f∘ψ) = ∇^X f ∘ ψ`, `div_{X∘ψ}(V∘ψ) = div_X V ∘ ψ`, `flowPot (X∘ψ) = flowPot X ∘ ψ`,
`flowVel (X∘ψ) = flowVel X ∘ ψ`, hence `IsShrinkerOn.comp_reparam`. The shrinker equation is also
invariant under linear isometries commuting with `J` (`IsShrinkerOn.comp_unitary`).
The local version (`shrinker_at_of_local_reparam`) globalizes `ψ` (an injective-derivative analogue of
`exists_global_immersion`, `rp_exists_global`, copied from `Whitney/Globalize.lean`) and `X`, and uses the
germ lemmas of `Whitney/Germ.lean`.
-/

open Filter Topology Metric
open scoped ContDiff InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν]

/-! ### A global smooth map with injective derivative everywhere agreeing with `ψ` near `x` -/

theorem rp_inj_of_lower {D : EI ι →L[ℝ] EI ι} {m : ℝ} (hm : 0 < m)
    (h : ∀ v, m * ‖v‖ ≤ ‖D v‖) : Function.Injective D := by
  rw [injective_iff_map_eq_zero]
  intro v hv
  have := h v
  rw [hv, norm_zero] at this
  have : ‖v‖ ≤ 0 := by nlinarith [norm_nonneg v]
  exact norm_le_zero_iff.1 this

theorem rp_exists_global {X : EI ι → EI ι} {U : Set (EI ι)} (hU : IsOpen U) {x : EI ι}
    (hx : x ∈ U) (hX : ContDiffOn ℝ ∞ X U) (hI : Function.Injective (fderiv ℝ X x)) :
    ∃ Y : EI ι → EI ι, ContDiff ℝ ∞ Y ∧ (∀ y, Function.Injective (fderiv ℝ Y y)) ∧ Y =ᶠ[𝓝 x] X := by
  have hXat : ∀ y ∈ U, ContDiffAt ℝ ∞ X y := fun y hy => hX.contDiffAt (hU.mem_nhds hy)
  set A : EI ι →L[ℝ] EI ι := fderiv ℝ X x with hA
  have hAinj : Function.Injective A := hI
  -- lower bound
  obtain ⟨K, hK⟩ := A.antilipschitz_of_injective_of_isClosed_range hAinj
    (by
      show IsClosed ((LinearMap.range (A : EI ι →ₗ[ℝ] EI ι) : Submodule ℝ (EI ι)) : Set (EI ι))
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
  let Aff : EI ι → EI ι := fun y => X x + A (y - x)
  let χ : EI ι → ℝ := fun y => c (r⁻¹ • (y - x))
  let Y : EI ι → EI ι := fun y => Aff y + χ y • (X y - Aff y)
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
      apply rp_inj_of_lower (m := m / 2) (by positivity)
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

theorem rp_bij (D : EI ι →L[ℝ] EI ι) (h : Function.Injective D) : Function.Bijective D :=
  ⟨h, (LinearMap.injective_iff_surjective (f := (D : EI ι →ₗ[ℝ] EI ι))).1 h⟩

/-! ### Reparametrization -/

section Reparam

variable {X : EI ι → AmbI ν} {ψ : EI ι → EI ι}

theorem tgrad_comp_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) {f : EI ι → ℝ}
    (hf : Differentiable ℝ f) (x : EI ι) :
    tgrad (X ∘ ψ) (f ∘ ψ) x = tgrad X f (ψ x) := by
  have hA := nc_isUnit_det_mat_of (fderiv ℝ ψ x : EI ι →ₗ[ℝ] EI ι) (hψi x).1
  have hg := isUnit_det_metric (hI (ψ x))
  have h := nc_trace_change (vw_gradB (fderiv ℝ f (ψ x)) (fderiv ℝ X (ψ x)))
    (fderiv ℝ ψ x : EI ι →ₗ[ℝ] EI ι) (metric X (ψ x)) hA hg
  simp only [vw_gradB, LinearMap.mk₂_apply, smul_smul] at h
  have hpd : ∀ i, pd (f ∘ ψ) i x = fderiv ℝ f (ψ x) (fderiv ℝ ψ x (e i)) := fun i => by
    unfold pd
    rw [fderiv_comp x (hf (ψ x)) (hψ.differentiable (by simp) x)]
    rfl
  unfold tgrad
  rw [nc_metric_reparam hX hψ]
  simp only [nc_dX_comp_reparam hX hψ, hpd]
  exact h

theorem tdiv_comp_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) {V : EI ι → AmbI ν}
    (hV : Differentiable ℝ V) (x : EI ι) :
    tdiv (X ∘ ψ) (V ∘ ψ) x = tdiv X V (ψ x) := by
  have hA := nc_isUnit_det_mat_of (fderiv ℝ ψ x : EI ι →ₗ[ℝ] EI ι) (hψi x).1
  have hg := isUnit_det_metric (hI (ψ x))
  have h := nc_trace_change (vw_innerB (fderiv ℝ V (ψ x)) (fderiv ℝ X (ψ x)))
    (fderiv ℝ ψ x : EI ι →ₗ[ℝ] EI ι) (metric X (ψ x)) hA hg
  simp only [vw_innerB, LinearMap.mk₂_apply, smul_eq_mul] at h
  have hfd : ∀ i, fderiv ℝ (V ∘ ψ) x (e i) = fderiv ℝ V (ψ x) (fderiv ℝ ψ x (e i)) := fun i => by
    rw [fderiv_comp x (hV (ψ x)) (hψ.differentiable (by simp) x)]
    rfl
  unfold tdiv
  rw [nc_metric_reparam hX hψ]
  simp only [nc_dX_comp_reparam hX hψ, hfd]
  exact h

theorem flowPot_comp_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) :
    flowPot (X ∘ ψ) = flowPot X ∘ ψ := by
  funext x
  have hJH : (fun y => J (meanCurv (X ∘ ψ) y)) = (fun z => J (meanCurv X z)) ∘ ψ :=
    funext fun y => by simp [meanCurv_comp_reparam hX hI hψ hψi]
  have hV : Differentiable ℝ (fun z => J (meanCurv X z)) :=
    (J (ν := ν)).differentiable.comp (differentiable_meanCurv hX hI)
  unfold flowPot
  rw [hJH]
  exact tdiv_comp_reparam hX hI hψ hψi hV x

theorem flowVel_comp_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) (x : EI ι) :
    flowVel (X ∘ ψ) x = flowVel X (ψ x) := by
  unfold flowVel
  rw [flowPot_comp_reparam hX hI hψ hψi,
    tgrad_comp_reparam hX hI hψ hψi (differentiable_flowPot hX hI) x]

theorem IsShrinkerOn.comp_reparam {c : ℝ} {U : Set (EI ι)} (h : IsShrinkerOn X c U)
    (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) :
    IsShrinkerOn (X ∘ ψ) c (ψ ⁻¹' U) := by
  intro x hx
  rw [flowVel_comp_reparam hX hI hψ hψi, h (ψ x) hx, nc_perp_reparam hX hI hψ hψi]
  rfl

end Reparam

/-! ### Unitary invariance -/

section Unitary

variable {X : EI ι → AmbI ν}

theorem rp_fderiv_U (Uu : AmbI ν →ₗᵢ[ℝ] AmbI ν) (V : EI ι → AmbI ν) (x w : EI ι) :
    fderiv ℝ (fun y => Uu (V y)) x w = Uu (fderiv ℝ V x w) := by
  rw [nc_comp_eq, LinearIsometryEquiv.comp_fderiv]
  simp

theorem rp_proj_U (Uu : AmbI ν →ₗᵢ[ℝ] AmbI ν) (X : EI ι → AmbI ν) (y : EI ι) (v : AmbI ν) :
    proj (fun y => Uu (X y)) y (Uu v) = Uu (proj X y v) := by
  simp [proj, nc_metric_comp, nc_dX_comp, LinearIsometry.inner_map_map, map_sum, map_smul]

theorem rp_perp_U (Uu : AmbI ν →ₗᵢ[ℝ] AmbI ν) (X : EI ι → AmbI ν) (y : EI ι) (v : AmbI ν) :
    perp (fun y => Uu (X y)) y (Uu v) = Uu (perp X y v) := by
  simp [perp, rp_proj_U]

theorem rp_tgrad_U (Uu : AmbI ν →ₗᵢ[ℝ] AmbI ν) (X : EI ι → AmbI ν) (f : EI ι → ℝ) (y : EI ι) :
    tgrad (fun y => Uu (X y)) f y = Uu (tgrad X f y) := by
  simp [tgrad, nc_metric_comp, nc_dX_comp, map_sum, map_smul]

theorem rp_tdiv_U (Uu : AmbI ν →ₗᵢ[ℝ] AmbI ν) (X V : EI ι → AmbI ν) (y : EI ι) :
    tdiv (fun y => Uu (X y)) (fun y => Uu (V y)) y = tdiv X V y := by
  simp [tdiv, nc_metric_comp, nc_dX_comp, rp_fderiv_U, LinearIsometry.inner_map_map]

theorem rp_flowPot_U (Uu : AmbI ν →ₗᵢ[ℝ] AmbI ν) (hJ : ∀ v, Uu (J v) = J (Uu v))
    (hX : ContDiff ℝ ∞ X) : flowPot (fun y => Uu (X y)) = flowPot X := by
  funext x
  have hJH : (fun y => J (meanCurv (fun y => Uu (X y)) y)) =
      fun y => Uu (J (meanCurv X y)) := funext fun y => by
    rw [meanCurv_comp_linearIsometry Uu X (fun y => (hX.differentiable (by simp)) y) y, hJ]
  unfold flowPot
  rw [hJH]
  exact rp_tdiv_U Uu X _ x

theorem rp_flowVel_U (Uu : AmbI ν →ₗᵢ[ℝ] AmbI ν) (hJ : ∀ v, Uu (J v) = J (Uu v))
    (hX : ContDiff ℝ ∞ X) (x : EI ι) :
    flowVel (fun y => Uu (X y)) x = Uu (flowVel X x) := by
  unfold flowVel
  rw [rp_flowPot_U Uu hJ hX, rp_tgrad_U, hJ]

/-- Unitary invariance (`Uu` a linear isometry commuting with `J`). -/
theorem IsShrinkerOn.comp_unitary {c : ℝ} {U : Set (EI ι)} (h : IsShrinkerOn X c U)
    (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) (Uu : AmbI ν →ₗᵢ[ℝ] AmbI ν)
    (hJ : ∀ v, Uu (J v) = J (Uu v)) : IsShrinkerOn (fun y => Uu (X y)) c U := by
  intro x hx
  rw [rp_flowVel_U Uu hJ hX, h x hx, rp_perp_U, map_smul]

end Unitary

/-! ### Local version -/

/-- Local version: if `Y = X ∘ ψ` near `x`, with `X` smooth on a neighbourhood of `ψ x` and an immersion at
`ψ x` satisfying the shrinker equation there, and `ψ` smooth near `x` with invertible derivative at `x`,
then `Y` satisfies the shrinker equation at `x`. -/
theorem shrinker_at_of_local_reparam {X Y : EI ι → AmbI ν} {ψ : EI ι → EI ι} {c : ℝ} {x : EI ι}
    {U V : Set (EI ι)} (hU : IsOpen U) (hxU : x ∈ U) (hψU : ContDiffOn ℝ ∞ ψ U)
    (hψi : Function.Bijective (fderiv ℝ ψ x))
    (hV : IsOpen V) (hψxV : ψ x ∈ V) (hXV : ContDiffOn ℝ ∞ X V) (hXI : IsImmersionAt X (ψ x))
    (hsh : flowVel X (ψ x) = -c • perp X (ψ x) (X (ψ x)))
    (hY : Y =ᶠ[𝓝 x] X ∘ ψ) :
    flowVel Y x = -c • perp Y x (Y x) := by
  obtain ⟨ψt, hψt, hψti, hψe⟩ := rp_exists_global hU hxU hψU hψi.1
  obtain ⟨Xt, hXt, hXtI, hXe⟩ := exists_global_immersion hV hψxV hXV hXI
  have hψtb : ∀ y, Function.Bijective (fderiv ℝ ψt y) := fun y => rp_bij _ (hψti y)
  have hpsi : ψt x = ψ x := hψe.eq_of_nhds
  have hXe' : Xt =ᶠ[𝓝 (ψt x)] X := by rw [hpsi]; exact hXe
  have hcomp : Xt ∘ ψt =ᶠ[𝓝 x] X ∘ ψ := by
    have h1 : ∀ᶠ y in 𝓝 x, Xt (ψt y) = X (ψt y) :=
      Filter.Tendsto.eventually (hψt.continuous.continuousAt : Tendsto ψt (𝓝 x) (𝓝 (ψt x))) hXe'
    filter_upwards [h1, hψe] with y h1 h2
    simp only [Function.comp]
    rw [h1, h2]
  have hY' : Y =ᶠ[𝓝 x] Xt ∘ ψt := hY.trans hcomp.symm
  have hv : flowVel Y x = flowVel X (ψ x) := by
    rw [flowVel_congr hY', flowVel_comp_reparam hXt hXtI hψt hψtb, flowVel_congr hXe', hpsi]
  have hp : perp Y x (Y x) = perp X (ψ x) (X (ψ x)) := by
    rw [perp_congr hY', hY'.eq_of_nhds, nc_perp_reparam hXt hXtI hψt hψtb]
    simp only [Function.comp_apply]
    rw [perp_congr hXe', hXe'.eq_of_nhds, hpsi]
  rw [hv, hp]
  exact hsh

end Whitney

/-- info: 'Whitney.tgrad_comp_reparam' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.tgrad_comp_reparam

/-- info: 'Whitney.tdiv_comp_reparam' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.tdiv_comp_reparam

/-- info: 'Whitney.IsShrinkerOn.comp_reparam' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.IsShrinkerOn.comp_reparam

/-- info: 'Whitney.IsShrinkerOn.comp_unitary' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.IsShrinkerOn.comp_unitary

/-- info: 'Whitney.shrinker_at_of_local_reparam' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.shrinker_at_of_local_reparam
