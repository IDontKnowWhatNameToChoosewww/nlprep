import WhitneyGlobal.Angle
import DifferentialGeometry.Analysis.ODE.Flow.CompactSupport
import DifferentialGeometry.Analysis.ODE.Flow.IntegralCurveTransport
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# The flow lines of `∇ϑ/|∇ϑ|²` (Chen–Warren, Theorem 4, flow-line step)

For `0 < δ < π/2` we cut the vector field `∇ϑ/|∇ϑ|²` off with `χ(ϑ)`, where `χ = 1` on `|ϑ| ≤ π/2 - δ`
and `χ = 0` for `|ϑ| ≥ π/2 - δ/2`; the result is smooth with compact support on the compact manifold
`M`, so it has a jointly continuous global flow `Φ`.  In the band `|ϑ| ≤ π/2 - δ` the angle increases at
unit speed, and `F` solves `dF(X) = (-½ tan ϑ + i/2) F` along the flow lines, whence
`F(Φ(t,x)) = √(cos(ϑ x + t)/cos(ϑ x)) e^{it/2} F(x)`.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Analysis.ODE

noncomputable section

namespace WhitneyGlobal

/-- A smooth cutoff in the angle. -/
theorem fl_cutoff {δ : ℝ} (hδ : 0 < δ) (hδ' : δ < Real.pi / 2) :
    ∃ χ : ℝ → ℝ, ContDiff ℝ ∞ χ ∧ (∀ t, 0 ≤ χ t) ∧ (∀ t, χ t ≤ 1) ∧
      (∀ t, |t| ≤ Real.pi / 2 - δ → χ t = 1) ∧ (∀ t, Real.pi / 2 - δ / 2 ≤ |t| → χ t = 0) := by
  let b : ContDiffBump (0 : ℝ) := ⟨Real.pi / 2 - δ, Real.pi / 2 - δ / 2, by linarith, by linarith⟩
  refine ⟨b, b.contDiff, fun t => b.nonneg, fun t => b.le_one, fun t ht => ?_, fun t ht => ?_⟩
  · apply b.one_of_mem_closedBall
    simpa [Metric.mem_closedBall, Real.dist_eq] using ht
  · apply b.zero_of_le_dist
    simp only [b, Real.dist_eq, sub_zero]; exact ht

/-- The scalar factor `χ(t) R² / (4 cos t)` of the cut-off field is smooth. -/
theorem fl_factor_contDiff {δ R : ℝ} (hδ : 0 < δ) {χ : ℝ → ℝ} (hχ : ContDiff ℝ ∞ χ)
    (hχ0 : ∀ t, Real.pi / 2 - δ / 2 ≤ |t| → χ t = 0) :
    ContDiff ℝ ∞ (fun t => χ t * (R ^ 2 / (4 * Real.cos t))) := by
  rw [contDiff_iff_contDiffAt]
  intro t
  by_cases ht : |t| < Real.pi / 2
  · have hc : Real.cos t ≠ 0 := (Real.cos_pos_of_mem_Ioo (abs_lt.1 ht)).ne'
    exact hχ.contDiffAt.mul (contDiffAt_const.div
      (contDiffAt_const.mul Real.contDiff_cos.contDiffAt) (by simpa using hc))
  · have hopen : IsOpen {s : ℝ | Real.pi / 2 - δ / 2 < |s|} :=
      isOpen_lt continuous_const continuous_abs
    have hmem : t ∈ {s : ℝ | Real.pi / 2 - δ / 2 < |s|} := by
      show Real.pi / 2 - δ / 2 < |t|
      linarith [not_lt.1 ht]
    refine (contDiffAt_const (c := (0 : ℝ))).congr_of_eventuallyEq ?_
    filter_upwards [hopen.mem_nhds hmem] with s hs
    simp [hχ0 s (le_of_lt hs)]

/-! ### Real-variable lemmas -/

theorem fl_const_uIcc {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {f : ℝ → E} {t : ℝ}
    (hf : ∀ r ∈ Set.uIcc 0 t, HasDerivAt f 0 r) : ∀ r ∈ Set.uIcc 0 t, f r = f 0 := by
  have hcont : ContinuousOn f (Set.Icc (0 ⊓ t) (0 ⊔ t)) :=
    fun r hr => (hf r hr).continuousAt.continuousWithinAt
  have h := constant_of_has_deriv_right_zero hcont
    (fun r hr => (hf r (Set.Ico_subset_Icc_self hr)).hasDerivWithinAt)
  intro r hr
  have h0 : (0 : ℝ) ∈ Set.uIcc 0 t := Set.left_mem_uIcc
  rw [h r hr, h 0 h0]

/-- An angle `h` with `h' = χ(h)`, `0 ≤ χ ≤ 1`, `χ = 1` on the band, moves at unit speed while in it. -/
theorem fl_band_angle {χ h : ℝ → ℝ} {B t : ℝ} (hd : ∀ r, HasDerivAt h (χ (h r)) r)
    (χ0 : ∀ s, 0 ≤ χ s) (χ1 : ∀ s, χ s ≤ 1) (hband : ∀ s, |s| ≤ B → χ s = 1)
    (h0 : |h 0| ≤ B) (ht : |h 0 + t| ≤ B) :
    ∀ r ∈ Set.uIcc 0 t, |h r| ≤ B ∧ h r = h 0 + r := by
  have hmono : Monotone h := monotone_of_deriv_nonneg (fun r => (hd r).differentiableAt)
    (fun r => by rw [(hd r).deriv]; exact χ0 _)
  have hanti : Antitone (fun r => h r - r) := antitone_of_deriv_nonpos
    (fun r => (hd r).differentiableAt.sub differentiableAt_id)
    (fun r => by
      have e : HasDerivAt (fun r => h r - r) (χ (h r) - 1) r := (hd r).sub (hasDerivAt_id' r)
      rw [e.deriv]
      linarith [χ1 (h r)])
  have hin : ∀ r ∈ Set.uIcc 0 t, |h r| ≤ B := by
    intro r hr
    have hr' := Set.mem_uIcc.1 hr
    rw [abs_le] at h0 ht ⊢
    rcases le_total 0 r with hr0 | hr0
    · have a1 := hmono hr0
      have a2 := hanti hr0
      simp only at a2
      rcases hr' with ⟨_, _⟩ | ⟨_, _⟩ <;> constructor <;> linarith
    · have a1 := hmono hr0
      have a2 := hanti hr0
      simp only at a2
      rcases hr' with ⟨_, _⟩ | ⟨_, _⟩ <;> constructor <;> linarith
  refine fun r hr => ⟨hin r hr, ?_⟩
  have hc := fl_const_uIcc (f := fun r => h r - r) (t := t) (fun r hr' => by
    have this : HasDerivAt (fun r => h r - r) (χ (h r) - 1) r := (hd r).sub (hasDerivAt_id' r)
    rw [hband _ (hin r hr'), sub_self] at this
    exact this) r hr
  have hc' : h r - r = h 0 - 0 := hc
  linarith

/-- The linear ODE `G' = ½ J G - ½ tan(a + r) G`, solved on an interval where `cos(a + r) > 0`. -/
theorem fl_ode {n : ℕ} {a t : ℝ} (hcos : ∀ r ∈ Set.uIcc 0 t, 0 < Real.cos (a + r))
    {G : ℝ → Whitney.Amb n}
    (hG : ∀ r ∈ Set.uIcc 0 t, HasDerivAt G
      ((1 / 2 : ℝ) • Whitney.J (G r) - (Real.sin (a + r) / (2 * Real.cos (a + r))) • G r) r) :
    ∀ r ∈ Set.uIcc 0 t, G r = Real.sqrt (Real.cos (a + r) / Real.cos a) •
      (Real.cos (r / 2) • G 0 + Real.sin (r / 2) • Whitney.J (G 0)) := by
  have hN : ∀ r ∈ Set.uIcc 0 t, HasDerivAt (fun r => (Real.sqrt (Real.cos (a + r)))⁻¹ •
      (Real.cos (r / 2) • G r - Real.sin (r / 2) • Whitney.J (G r))) 0 r := by
    intro r hr
    have hc := hcos r hr
    have hp : HasDerivAt (fun r => Real.sqrt (Real.cos (a + r)))
        (-Real.sin (a + r) * 1 / (2 * Real.sqrt (Real.cos (a + r)))) r := by
      have h1 : HasDerivAt (fun r => Real.cos (a + r)) (-Real.sin (a + r) * 1) r :=
        ((hasDerivAt_id' r).const_add a).cos
      exact h1.sqrt hc.ne'
    have hp0 : 0 < Real.sqrt (Real.cos (a + r)) := Real.sqrt_pos.2 hc
    have hpi := hp.inv hp0.ne'
    have hco : HasDerivAt (fun r => Real.cos (r / 2)) (-Real.sin (r / 2) * (1 / 2)) r :=
      ((hasDerivAt_id' r).div_const 2).cos
    have hsi : HasDerivAt (fun r => Real.sin (r / 2)) (Real.cos (r / 2) * (1 / 2)) r :=
      ((hasDerivAt_id' r).div_const 2).sin
    have hJG : HasDerivAt (fun r => Whitney.J (G r)) (Whitney.J
        ((1 / 2 : ℝ) • Whitney.J (G r) - (Real.sin (a + r) / (2 * Real.cos (a + r))) • G r)) r :=
      (Whitney.J : Whitney.Amb n →L[ℝ] Whitney.Amb n).hasFDerivAt.comp_hasDerivAt r (hG r hr)
    have hA : HasDerivAt (fun y => Real.cos (y / 2) • G y - Real.sin (y / 2) • Whitney.J (G y)) _ r :=
      (hco.smul (hG r hr)).sub (hsi.smul hJG)
    have hN : HasDerivAt (fun y => (Real.sqrt (Real.cos (a + y)))⁻¹ •
        (Real.cos (y / 2) • G y - Real.sin (y / 2) • Whitney.J (G y))) _ r := hpi.smul hA
    refine hN.congr_deriv ?_
    have hPC : Real.cos (a + r) = Real.sqrt (Real.cos (a + r)) ^ 2 := (Real.sq_sqrt hc.le).symm
    simp only [Pi.inv_apply, map_sub, map_smul, Whitney.J_J]
    generalize Real.sqrt (Real.cos (a + r)) = P at hPC hp0 ⊢
    rw [hPC]
    match_scalars <;> field_simp <;> ring
  have hconst := fl_const_uIcc hN
  intro r hr
  have hc0 : 0 < Real.cos a := by simpa using hcos 0 Set.left_mem_uIcc
  have hcr := hcos r hr
  have hE := hconst r hr
  simp only [add_zero, zero_div, Real.cos_zero, Real.sin_zero, one_smul, zero_smul, sub_zero] at hE
  have hPr : 0 < Real.sqrt (Real.cos (a + r)) := Real.sqrt_pos.2 hcr
  have hP0 : 0 < Real.sqrt (Real.cos a) := Real.sqrt_pos.2 hc0
  rw [inv_smul_eq_iff₀ hPr.ne', smul_smul] at hE
  have hGr : G r = Real.cos (r / 2) • (Real.cos (r / 2) • G r - Real.sin (r / 2) • Whitney.J (G r)) +
      Real.sin (r / 2) • Whitney.J (Real.cos (r / 2) • G r - Real.sin (r / 2) • Whitney.J (G r)) := by
    have h1 := Real.cos_sq_add_sin_sq (r / 2)
    simp only [map_sub, map_smul, Whitney.J_J]
    match_scalars <;> first | ring1 | linear_combination h1 | linear_combination (-1 : ℝ) * h1
  rw [hGr, hE, Real.sqrt_div' _ hc0.le]
  simp only [map_smul, smul_add, smul_smul]
  match_scalars <;> field_simp

/-! ### The cut-off field on `M` -/

section Field

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ} {R : ℝ}

theorem fl_hasDerivAt_F (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    {v : (x : M) → TangentSpace 𝓘(ℝ, Whitney.E n) x} {γ : ℝ → M} (hγ : IsMIntegralCurve γ v) (r : ℝ) :
    HasDerivAt (fun r => F (γ r)) (an_dF F (γ r) (v (γ r))) r := by
  have hf' : HasMFDerivAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F (γ r)
      (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F (γ r)) :=
    ((hF.mdifferentiable (by simp)) (γ r)).hasMFDerivAt
  have hc := HasMFDerivAt.comp r (g := F) (f := γ) (hg := hf') (hf := hγ r)
  have h1 : HasFDerivAt (F ∘ γ) ((mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F (γ r)).comp
      ((1 : ℝ →L[ℝ] ℝ).smulRight (v (γ r)))) r := hc.hasFDerivAt
  refine hasDerivAt_iff_hasFDerivAt.mpr (h1.congr_fderiv ?_)
  refine ContinuousLinearMap.ext fun s => ?_
  show mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F (γ r) (s • v (γ r)) =
    s • an_dF F (γ r) (v (γ r))
  exact map_smul _ _ _

theorem fl_hfun_mul {δ R : ℝ} (hR : 0 < R) {χ : ℝ → ℝ}
    (hχ0 : ∀ t, Real.pi / 2 - δ / 2 ≤ |t| → χ t = 0) (hδ : 0 < δ) (t : ℝ) :
    χ t * (R ^ 2 / (4 * Real.cos t)) * (4 * Real.cos t / R ^ 2) = χ t := by
  by_cases hc : Real.cos t = 0
  · have : χ t = 0 := by
      apply hχ0
      by_contra hlt
      push Not at hlt
      have := Real.cos_pos_of_mem_Ioo (abs_lt.1 (show |t| < Real.pi / 2 by linarith))
      linarith
    simp [this]
  · have hR2 : R ^ 2 ≠ 0 := by positivity
    field_simp

variable (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
  (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
  (hLag : IsLagrangianImm F)
  (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
  (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
      ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
  (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4)

include hF himm hLag hφ hdφ hR hK

theorem fl_field_smooth {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a) :
    ContMDiff 𝓘(ℝ, Whitney.E n) (𝓘(ℝ, Whitney.E n).prod 𝓘(ℝ, Whitney.E n)) ∞
      (fun x : M => (⟨x, a (kAngle F φ x) • gradFun (indMetric hF himm) (kAngle F φ) x⟩ :
        TangentBundle 𝓘(ℝ, Whitney.E n) M)) := by
  have hθ := contMDiff_kAngle hF hφ hR hK
  have hf : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (fun x => a (kAngle F φ x)) :=
    ha.contMDiff.comp hθ
  exact hf.smul_section (gradFun_contMDiff_total (indMetric hF himm) hθ)

theorem fl_dθ_vec (a : ℝ → ℝ) (x : M) :
    an_d (kAngle F φ) x (a (kAngle F φ x) • gradFun (indMetric hF himm) (kAngle F φ) x) =
      a (kAngle F φ x) * (4 * Real.cos (kAngle F φ x) / R ^ 2) := by
  have h1 := inner_gradFun (I := 𝓘(ℝ, Whitney.E n)) (indMetric hF himm) (kAngle F φ) x
    (gradFun (indMetric hF himm) (kAngle F φ) x)
  rw [inner_gradFun_kAngle hF himm hLag hφ hdφ hR hK x] at h1
  unfold an_d
  rw [map_smul]
  show a (kAngle F φ x) * _ = _
  congr 1
  exact h1.symm

theorem fl_dF_vec (a : ℝ → ℝ) (x : M) :
    an_dF F x (a (kAngle F φ x) • gradFun (indMetric hF himm) (kAngle F φ) x) =
      (a (kAngle F φ x) * (2 / R ^ 2)) • (Real.cos (kAngle F φ x) • Whitney.J (F x) -
        Real.sin (kAngle F φ x) • F x) := by
  unfold an_dF
  rw [map_smul, mfderiv_gradFun_kAngle hF himm hLag hφ hdφ hR hK x]
  exact (smul_smul (a (kAngle F φ x)) (2 / R ^ 2) (Real.cos (kAngle F φ x) • Whitney.J (F x) - Real.sin (kAngle F φ x) • F x))


/-- For `0 < δ < π/2`, a jointly continuous flow along which `ϑ` grows at unit speed in the band
`|ϑ| ≤ π/2 - δ`, and `F` moves by `F(Φ(t,x)) = √(cos(ϑ x + t)/cos(ϑ x)) · e^{it/2} F(x)` there. -/
theorem exists_band_flow [CompactSpace M] {δ : ℝ} (hδ : 0 < δ) (hδ' : δ < Real.pi / 2) :
    ∃ Φ : ℝ × M → M, Continuous Φ ∧ (∀ x, Φ (0, x) = x) ∧
      ∀ x t, |kAngle F φ x| ≤ Real.pi / 2 - δ → |kAngle F φ x + t| ≤ Real.pi / 2 - δ →
        (∀ s ∈ Set.uIcc 0 t, |kAngle F φ (Φ (s, x))| ≤ Real.pi / 2 - δ) ∧
        kAngle F φ (Φ (t, x)) = kAngle F φ x + t ∧
        F (Φ (t, x)) = Real.sqrt (Real.cos (kAngle F φ x + t) / Real.cos (kAngle F φ x)) •
          (Real.cos (t / 2) • F x + Real.sin (t / 2) • Whitney.J (F x)) := by
  obtain ⟨χ, hχ, χ0, χ1, χb, χz⟩ := fl_cutoff hδ hδ'
  obtain ⟨a, ha⟩ : ∃ a : ℝ → ℝ, ∀ t, a t = χ t * (R ^ 2 / (4 * Real.cos t)) := ⟨_, fun _ => rfl⟩
  have haS : ContDiff ℝ ∞ a := by
    have : a = fun t => χ t * (R ^ 2 / (4 * Real.cos t)) := funext ha
    rw [this]; exact fl_factor_contDiff hδ hχ χz
  have hθ := contMDiff_kAngle hF hφ hR hK
  obtain ⟨v, hvdef⟩ : ∃ v : (x : M) → TangentSpace 𝓘(ℝ, Whitney.E n) x,
      v = fun x => a (kAngle F φ x) • gradFun (indMetric hF himm) (kAngle F φ) x := ⟨_, rfl⟩
  have hv : ContMDiff 𝓘(ℝ, Whitney.E n) (𝓘(ℝ, Whitney.E n).prod 𝓘(ℝ, Whitney.E n)) ∞
      (fun x : M => (⟨x, v x⟩ : TangentBundle 𝓘(ℝ, Whitney.E n) M)) := by
    rw [hvdef]; exact fl_field_smooth hF himm hLag hφ hdφ hR hK haS
  have hsupp : IsCompact (tsupport v) := (isClosed_tsupport _).isCompact
  refine ⟨fun p => curveAt v (exists_globalIntegralCurve_of_compactSupport v hv hsupp) p.2 p.1, ?_,
    fun x => curveAt_zero v _ x, ?_⟩
  · exact (contMDiff_globalFlow_joint_of_compactSupport v hv hsupp).continuous
  generalize exists_globalIntegralCurve_of_compactSupport v hv hsupp = hcomplete
  intro x t hx ht
  beta_reduce
  have hγ : IsMIntegralCurve (curveAt v hcomplete x) v := curveAt_integralCurve v hcomplete x
  have hγ0 : curveAt v hcomplete x 0 = x := curveAt_zero v hcomplete x
  set γ := curveAt v hcomplete x with hγdef
  have hd : ∀ r, HasDerivAt (fun r => kAngle F φ (γ r)) (χ (kAngle F φ (γ r))) r := by
    intro r
    have h1 := hasDerivAt_df_comp_integralCurve (kAngle F φ) hθ v hγ r
    have h2 : mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, ℝ) (kAngle F φ) (γ r) (v (γ r)) =
        χ (kAngle F φ (γ r)) := by
      have h3 := fl_dθ_vec hF himm hLag hφ hdφ hR hK a (γ r)
      have h4 := fl_hfun_mul hR χz hδ (kAngle F φ (γ r))
      rw [← ha] at h4
      rw [hvdef]
      exact h3.trans h4
    exact h1.congr_deriv h2
  have hb := fl_band_angle (χ := χ) (h := fun r => kAngle F φ (γ r)) (B := Real.pi / 2 - δ) (t := t)
    hd χ0 χ1 χb (by show |kAngle F φ (γ 0)| ≤ _; rw [hγ0]; exact hx)
    (by show |kAngle F φ (γ 0) + t| ≤ _; rw [hγ0]; exact ht)
  have hb' : ∀ r ∈ Set.uIcc 0 t, |kAngle F φ (γ r)| ≤ Real.pi / 2 - δ ∧
      kAngle F φ (γ r) = kAngle F φ x + r := by
    intro r hr
    obtain ⟨h1, h2⟩ := hb r hr
    refine ⟨h1, ?_⟩
    have h2' : kAngle F φ (γ r) = kAngle F φ (γ 0) + r := h2
    rw [hγ0] at h2'
    exact h2'
  have hcos : ∀ r ∈ Set.uIcc 0 t, 0 < Real.cos (kAngle F φ x + r) := by
    intro r hr
    obtain ⟨h1, h2⟩ := hb' r hr
    rw [h2] at h1
    exact Real.cos_pos_of_mem_Ioo (abs_lt.1 (lt_of_le_of_lt h1 (by linarith)))
  have hG : ∀ r ∈ Set.uIcc 0 t, HasDerivAt (fun r => F (γ r))
      ((1 / 2 : ℝ) • Whitney.J (F (γ r)) -
        (Real.sin (kAngle F φ x + r) / (2 * Real.cos (kAngle F φ x + r))) • F (γ r)) r := by
    intro r hr
    obtain ⟨h1, h2⟩ := hb' r hr
    refine (fl_hasDerivAt_F hF hγ r).congr_deriv ?_
    have e := fl_dF_vec hF himm hLag hφ hdφ hR hK a (γ r)
    have hca := hcos r hr
    rw [h2] at h1
    have hχ1 : χ (kAngle F φ x + r) = 1 := χb _ h1
    rw [hvdef]
    show an_dF F (γ r) (a (kAngle F φ (γ r)) • gradFun (indMetric hF himm) (kAngle F φ) (γ r)) = _
    rw [e, h2, ha, hχ1]
    have hR2 : R ^ 2 ≠ 0 := by positivity
    match_scalars <;> (field_simp; try ring)
  have key := fl_ode hcos hG t Set.right_mem_uIcc
  simp only [hγ0] at key
  refine ⟨fun s hs => (hb' s hs).1, (hb' t Set.right_mem_uIcc).2, key⟩

end Field

/-- info: 'WhitneyGlobal.exists_band_flow' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exists_band_flow

end WhitneyGlobal
