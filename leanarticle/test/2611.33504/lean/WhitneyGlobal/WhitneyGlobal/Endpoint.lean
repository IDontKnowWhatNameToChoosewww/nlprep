import WhitneyGlobal.Flow
import WhitneyGlobal.Zeros
import Mathlib.Analysis.SpecialFunctions.Artanh
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.ODE.ExistUnique

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# The endpoint of the gradient flow lines (Chen–Warren, Theorem 4, endpoint step)

Let `ϑ = kAngle F φ`.  The flow `Ψ` of `(R²/4) ∇ϑ` satisfies `ϑ' = cos ϑ`, hence for `F x ≠ 0`
`sin ϑ (Ψ(t,x)) = tanh (t + artanh (sin ϑ x))` and
`F (Ψ(t,x)) = √(cos ϑ(Ψ(t,x)) / cos ϑ(x)) · e^{i(ϑ(Ψ(t,x)) - ϑ(x))/2} F(x)`
(`exists_grad_flow`).  Every flow line from a point with `F ≠ 0` tends, as `t → -∞`, to a zero of `F`
(`exists_endpoint`); the endpoint is locally constant (`endpoint_locallyConstant`); and
`Y = (1 - i s) F / R` with `s = tan (ϑ/2)` lies in `e^{iπ/4} dF_p(T_pM)` (`epY_mem_rot_range`).
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Analysis.ODE
open Filter

noncomputable section

namespace WhitneyGlobal

/-! ### Real-variable lemmas -/

theorem ep_hasDerivAt_tanh (x : ℝ) : HasDerivAt Real.tanh (1 - Real.tanh x ^ 2) x := by
  have h : Real.tanh = fun x => Real.sinh x / Real.cosh x := funext Real.tanh_eq_sinh_div_cosh
  rw [h]
  have hc := Real.cosh_pos x
  refine ((Real.hasDerivAt_sinh x).div (Real.hasDerivAt_cosh x) hc.ne').congr_deriv ?_
  have h2 := Real.cosh_sq x
  beta_reduce
  field_simp

/-- `u' = 1 - u²` with `u = sin h` and `h' = cos h` forces `u = tanh (t + artanh u₀)`. -/
theorem ep_sin_eq_tanh {h : ℝ → ℝ} (hd : ∀ t, HasDerivAt h (Real.cos (h t)) t)
    (h0 : |Real.sin (h 0)| < 1) (t : ℝ) :
    Real.sin (h t) = Real.tanh (t + Real.artanh (Real.sin (h 0))) := by
  have hv : ∀ _t : ℝ, LipschitzOnWith 2 (fun y : ℝ => 1 - y ^ 2) (Set.Icc (-1 : ℝ) 1) := by
    intro _
    refine LipschitzOnWith.of_dist_le_mul fun x hx y hy => ?_
    rw [Real.dist_eq, Real.dist_eq]
    have e : (1 - x ^ 2) - (1 - y ^ 2) = -((x + y) * (x - y)) := by ring
    rw [e, abs_neg, abs_mul]
    have : |x + y| ≤ 2 := abs_le.2 ⟨by linarith [hx.1, hy.1], by linarith [hx.2, hy.2]⟩
    simp only [NNReal.coe_ofNat]
    exact mul_le_mul_of_nonneg_right this (abs_nonneg _)
  have hf : ∀ t, HasDerivAt (fun t => Real.sin (h t))
      ((fun (_ : ℝ) (y : ℝ) => 1 - y ^ 2) t (Real.sin (h t))) t ∧
      Real.sin (h t) ∈ (fun _ : ℝ => Set.Icc (-1 : ℝ) 1) t := by
    intro t
    refine ⟨((hd t).sin).congr_deriv ?_, Real.neg_one_le_sin _, Real.sin_le_one _⟩
    have := Real.sin_sq_add_cos_sq (h t)
    simp only
    nlinarith
  set a := Real.artanh (Real.sin (h 0)) with ha
  have hg : ∀ t, HasDerivAt (fun t => Real.tanh (t + a))
      ((fun (_ : ℝ) (y : ℝ) => 1 - y ^ 2) t (Real.tanh (t + a))) t ∧
      Real.tanh (t + a) ∈ (fun _ : ℝ => Set.Icc (-1 : ℝ) 1) t := by
    intro t
    exact ⟨(ep_hasDerivAt_tanh (t + a)).comp_add_const t a,
      (Real.neg_one_lt_tanh _).le, (Real.tanh_lt_one _).le⟩
  have heq : Real.sin (h 0) = Real.tanh (0 + a) := by
    rw [zero_add, ha, Real.tanh_artanh]
    exact abs_lt.1 h0
  have := ODE_solution_unique_univ (v := fun _ y => 1 - y ^ 2) (s := fun _ => Set.Icc (-1 : ℝ) 1)
    (K := 2) (t₀ := 0) hv hf hg heq
  exact congrFun this t

theorem ep_tendsto_tanh : Tendsto Real.tanh atBot (𝓝 (-1)) := by
  have h1 : Tendsto (fun x : ℝ => Real.exp (2 * x)) atBot (𝓝 0) :=
    Real.tendsto_exp_atBot.comp (tendsto_id.const_mul_atBot (by norm_num : (0 : ℝ) < 2))
  have h2 : Tendsto (fun y : ℝ => (y - 1) / (y + 1)) (𝓝 0) (𝓝 (-1)) := by
    have : ContinuousAt (fun y : ℝ => (y - 1) / (y + 1)) 0 :=
      (continuousAt_id.sub continuousAt_const).div (continuousAt_id.add continuousAt_const)
        (by norm_num)
    simpa using this.tendsto
  refine (h2.comp h1).congr fun x => ?_
  simp only [Function.comp]
  rw [Real.tanh_eq]
  have e : Real.exp (2 * x) = Real.exp x * Real.exp x := by rw [← Real.exp_add]; ring_nf
  have hx := Real.exp_pos x
  rw [e, Real.exp_neg]
  field_simp

theorem ep_monotone_tanh : Monotone Real.tanh := by
  refine monotone_of_deriv_nonneg (fun x => (ep_hasDerivAt_tanh x).differentiableAt) fun x => ?_
  rw [(ep_hasDerivAt_tanh x).deriv]
  linarith [Real.tanh_sq_lt_one x]

/-! ### Rotations `e^{iα}` of `ℂⁿ` -/

/-- `rot α v = e^{iα} v = cos α · v + sin α · J v`. -/
def rot {n : ℕ} (α : ℝ) (v : Whitney.Amb n) : Whitney.Amb n :=
  Real.cos α • v + Real.sin α • Whitney.J v

theorem rot_rot {n : ℕ} (α β : ℝ) (v : Whitney.Amb n) : rot α (rot β v) = rot (α + β) v := by
  simp only [rot, map_add, map_smul, Whitney.J_J, Real.cos_add, Real.sin_add]
  match_scalars <;> ring

theorem rot_zero {n : ℕ} (v : Whitney.Amb n) : rot 0 v = v := by simp [rot]

theorem rot_smul {n : ℕ} (α r : ℝ) (v : Whitney.Amb n) : rot α (r • v) = r • rot α v := by
  simp only [rot, map_smul]
  module

theorem rot_add {n : ℕ} (α : ℝ) (v w : Whitney.Amb n) : rot α (v + w) = rot α v + rot α w := by
  simp only [rot, map_add]
  module

theorem norm_rot {n : ℕ} (α : ℝ) (v : Whitney.Amb n) : ‖rot α v‖ = ‖v‖ := by
  have hz : ⟪v, Whitney.J v⟫ = 0 := by rw [real_inner_comm]; exact Whitney.inner_J_self v
  have hJ : ‖Whitney.J v‖ ^ 2 = ‖v‖ ^ 2 := Whitney.hz_norm_J v
  have hcs := Real.cos_sq_add_sin_sq α
  have h : ‖rot α v‖ ^ 2 = ‖v‖ ^ 2 := by
    rw [rot, norm_add_sq_real, norm_smul, norm_smul, real_inner_smul_left, real_inner_smul_right, hz]
    have e1 : (‖Real.cos α‖ * ‖v‖) ^ 2 = Real.cos α ^ 2 * ‖v‖ ^ 2 := by
      rw [mul_pow, Real.norm_eq_abs, sq_abs]
    have e2 : (‖Real.sin α‖ * ‖Whitney.J v‖) ^ 2 = Real.sin α ^ 2 * ‖v‖ ^ 2 := by
      rw [mul_pow, hJ, Real.norm_eq_abs, sq_abs]
    rw [e1, e2]
    simp only [mul_zero]
    linear_combination (‖v‖ ^ 2) * hcs
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 h

theorem continuous_rot {n : ℕ} (v : Whitney.Amb n) : Continuous (fun α : ℝ => rot α v) := by
  unfold rot
  fun_prop

/-- `rot α` as a linear map. -/
def rotL {n : ℕ} (α : ℝ) : Whitney.Amb n →ₗ[ℝ] Whitney.Amb n where
  toFun := rot α
  map_add' := rot_add α
  map_smul' := fun r v => by simpa using rot_smul α r v

theorem rotL_apply {n : ℕ} (α : ℝ) (v : Whitney.Amb n) : rotL α v = rot α v := rfl

/-- The linear ODE `G' = ½ (cos h · J G - sin h · G)` along `h' = cos h`, `cos h > 0`. -/
theorem ep_ode_F {n : ℕ} {h : ℝ → ℝ} {G : ℝ → Whitney.Amb n}
    (hh : ∀ r, HasDerivAt h (Real.cos (h r)) r) (hcos : ∀ r, 0 < Real.cos (h r))
    (hG : ∀ r, HasDerivAt G ((1 / 2 : ℝ) • (Real.cos (h r) • Whitney.J (G r) -
      Real.sin (h r) • G r)) r) (t : ℝ) :
    G t = Real.sqrt (Real.cos (h t) / Real.cos (h 0)) • rot ((h t - h 0) / 2) (G 0) := by
  have hN : ∀ r, HasDerivAt (fun r => (Real.sqrt (Real.cos (h r)))⁻¹ •
      (Real.cos ((h r - h 0) / 2) • G r - Real.sin ((h r - h 0) / 2) • Whitney.J (G r))) 0 r := by
    intro r
    have hc := hcos r
    have hp : HasDerivAt (fun r => Real.sqrt (Real.cos (h r)))
        (-Real.sin (h r) * Real.cos (h r) / (2 * Real.sqrt (Real.cos (h r)))) r :=
      ((hh r).cos).sqrt hc.ne'
    have hp0 : 0 < Real.sqrt (Real.cos (h r)) := Real.sqrt_pos.2 hc
    have hpi := hp.inv hp0.ne'
    have hθ : HasDerivAt (fun r => (h r - h 0) / 2) (Real.cos (h r) / 2) r :=
      ((hh r).sub_const (h 0)).div_const 2
    have hco := hθ.cos
    have hsi := hθ.sin
    have hJG : HasDerivAt (fun r => Whitney.J (G r)) (Whitney.J ((1 / 2 : ℝ) •
        (Real.cos (h r) • Whitney.J (G r) - Real.sin (h r) • G r))) r :=
      (Whitney.J : Whitney.Amb n →L[ℝ] Whitney.Amb n).hasFDerivAt.comp_hasDerivAt r (hG r)
    have hA := (hco.smul (hG r)).sub (hsi.smul hJG)
    have hN := hpi.smul hA
    refine hN.congr_deriv ?_
    have hPC : Real.cos (h r) = Real.sqrt (Real.cos (h r)) ^ 2 := (Real.sq_sqrt hc.le).symm
    simp only [Pi.inv_apply, Pi.smul_apply', Pi.sub_apply, map_sub, map_smul, Whitney.J_J]
    generalize Real.sqrt (Real.cos (h r)) = P at hPC hp0 ⊢
    rw [hPC]
    match_scalars <;> field_simp <;> ring
  have hdiff : Differentiable ℝ (fun r => (Real.sqrt (Real.cos (h r)))⁻¹ •
      (Real.cos ((h r - h 0) / 2) • G r - Real.sin ((h r - h 0) / 2) • Whitney.J (G r))) :=
    fun r => (hN r).differentiableAt
  have hE := is_const_of_deriv_eq_zero hdiff (fun r => (hN r).deriv) t 0
  simp only [sub_self, zero_div, Real.cos_zero, Real.sin_zero, one_smul, zero_smul, sub_zero] at hE
  have hc0 : 0 < Real.cos (h 0) := hcos 0
  have hct : 0 < Real.cos (h t) := hcos t
  have hPt : 0 < Real.sqrt (Real.cos (h t)) := Real.sqrt_pos.2 hct
  have hP0 : 0 < Real.sqrt (Real.cos (h 0)) := Real.sqrt_pos.2 hc0
  rw [inv_smul_eq_iff₀ hPt.ne', smul_smul] at hE
  have hGr : G t = Real.cos ((h t - h 0) / 2) • (Real.cos ((h t - h 0) / 2) • G t -
        Real.sin ((h t - h 0) / 2) • Whitney.J (G t)) +
      Real.sin ((h t - h 0) / 2) • Whitney.J (Real.cos ((h t - h 0) / 2) • G t -
        Real.sin ((h t - h 0) / 2) • Whitney.J (G t)) := by
    have h1 := Real.cos_sq_add_sin_sq ((h t - h 0) / 2)
    simp only [map_sub, map_smul, Whitney.J_J]
    match_scalars <;> first | ring1 | linear_combination h1 | linear_combination (-1 : ℝ) * h1
  rw [hGr, hE, Real.sqrt_div' _ hc0.le]
  simp only [rot, map_smul, smul_add, smul_smul]
  match_scalars <;> field_simp

/-! ### The gradient flow -/

section Field

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M]

/-- The vector field `(R²/4) ∇ϑ`. -/
def ep_v (F : M → Whitney.Amb n) (φ : M → ℝ) (R : ℝ)
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) :
    (x : M) → TangentSpace 𝓘(ℝ, Whitney.E n) x :=
  fun x => (R ^ 2 / 4) • gradFun (indMetric hF himm) (kAngle F φ) x

/-- The properties of the flow of `(R²/4) ∇ϑ` proved in `exists_grad_flow`. -/
def ep_IsFlow (F : M → Whitney.Amb n) (φ : M → ℝ) (Ψ : ℝ × M → M) : Prop :=
  Continuous Ψ ∧ (∀ x, Ψ (0, x) = x) ∧
    (∀ x t, F x ≠ 0 → Real.sin (kAngle F φ (Ψ (t, x))) =
      Real.tanh (t + Real.artanh (Real.sin (kAngle F φ x)))) ∧
    (∀ x t, F x ≠ 0 → F (Ψ (t, x)) =
      Real.sqrt (Real.cos (kAngle F φ (Ψ (t, x))) / Real.cos (kAngle F φ x)) •
        rot ((kAngle F φ (Ψ (t, x)) - kAngle F φ x) / 2) (F x))

/-- `S = tan (ϑ/2)`. -/
def epS (F : M → Whitney.Amb n) (φ : M → ℝ) (x : M) : ℝ := Real.tan (kAngle F φ x / 2)

/-- `Y = (1 - i S) F / R`. -/
def epY (F : M → Whitney.Amb n) (φ : M → ℝ) (R : ℝ) (x : M) : Whitney.Amb n :=
  R⁻¹ • (F x - epS F φ x • Whitney.J (F x))

variable {F : M → Whitney.Amb n} {φ : M → ℝ} {R : ℝ}

section Light

variable (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4)

include hR hK

theorem ep_abs_sin_lt {y : M} (hy : F y ≠ 0) : |Real.sin (kAngle F φ y)| < 1 := by
  have hc : 0 < Real.cos (kAngle F φ y) :=
    lt_of_le_of_ne (Real.cos_nonneg_of_mem_Icc (kAngle_mem_Icc hR hK y))
      (fun h => hy ((cos_kAngle_eq_zero_iff hR hK y).1 h.symm))
  have := Real.sin_sq_add_cos_sq (kAngle F φ y)
  rw [← sq_lt_one_iff_abs_lt_one]
  nlinarith

theorem ep_cos_pos {y : M} (hy : |Real.sin (kAngle F φ y)| < 1) : 0 < Real.cos (kAngle F φ y) := by
  refine lt_of_le_of_ne (Real.cos_nonneg_of_mem_Icc (kAngle_mem_Icc hR hK y)) fun h => ?_
  have := Real.sin_sq_add_cos_sq (kAngle F φ y)
  rw [← h] at this
  have h2 := (sq_lt_one_iff_abs_lt_one _).2 hy
  nlinarith

/-- Properties of a flow line from a point with `F ≠ 0`. -/
theorem ep_line {Ψ : ℝ × M → M} (hΨ : ep_IsFlow F φ Ψ) {q : M} (hq : F q ≠ 0) :
    (∀ t, F (Ψ (t, q)) ≠ 0) ∧
    Filter.Tendsto (fun t => Real.sin (kAngle F φ (Ψ (t, q)))) atBot (𝓝 (-1)) ∧
    Filter.Tendsto (fun t => kAngle F φ (Ψ (t, q))) atBot (𝓝 (-(Real.pi / 2))) ∧
    Filter.Tendsto (fun t => F (Ψ (t, q))) atBot (𝓝 0) ∧
    Monotone (fun t => Real.sin (kAngle F φ (Ψ (t, q)))) := by
  have hsin : ∀ t, Real.sin (kAngle F φ (Ψ (t, q))) =
      Real.tanh (t + Real.artanh (Real.sin (kAngle F φ q))) := fun t => hΨ.2.2.1 q t hq
  have hne : ∀ t, F (Ψ (t, q)) ≠ 0 := by
    intro t hF0
    have h1 : |Real.sin (kAngle F φ (Ψ (t, q)))| < 1 := by rw [hsin t]; exact Real.abs_tanh_lt_one _
    have h2 := ep_cos_pos hR hK h1
    rw [(cos_kAngle_eq_zero_iff hR hK _).2 hF0] at h2
    exact lt_irrefl _ h2
  have hs : Filter.Tendsto (fun t => Real.sin (kAngle F φ (Ψ (t, q)))) atBot (𝓝 (-1)) := by
    have h := ep_tendsto_tanh.comp
      (tendsto_atBot_add_const_right atBot (Real.artanh (Real.sin (kAngle F φ q))) tendsto_id)
    exact h.congr fun t => (hsin t).symm
  have hang : Filter.Tendsto (fun t => kAngle F φ (Ψ (t, q))) atBot (𝓝 (-(Real.pi / 2))) := by
    have h := (Real.continuous_arcsin.tendsto (-1)).comp hs
    rw [Real.arcsin_neg_one] at h
    refine h.congr fun t => ?_
    have := kAngle_mem_Icc hR hK (Ψ (t, q))
    exact Real.arcsin_sin this.1 this.2
  refine ⟨hne, hs, hang, ?_, ?_⟩
  · have hc : Filter.Tendsto (fun t => Real.cos (kAngle F φ (Ψ (t, q)))) atBot (𝓝 0) := by
      have h := (Real.continuous_cos.tendsto _).comp hang
      rw [Real.cos_neg, Real.cos_pi_div_two] at h
      exact h
    have hn : Filter.Tendsto (fun t => ‖F (Ψ (t, q))‖) atBot (𝓝 0) := by
      have hc' : Filter.Tendsto (fun t => R ^ 2 * Real.cos (kAngle F φ (Ψ (t, q)))) atBot (𝓝 0) := by
        simpa using hc.const_mul (R ^ 2)
      have h := (Real.continuous_sqrt.tendsto 0).comp hc'
      rw [Real.sqrt_zero] at h
      refine h.congr fun t => ?_
      simp only [Function.comp]
      rw [← (kAngle_polar hR hK (Ψ (t, q))).1, Real.sqrt_sq (norm_nonneg _)]
    exact tendsto_zero_iff_norm_tendsto_zero.2 hn
  · intro s t hst
    show Real.sin (kAngle F φ (Ψ (s, q))) ≤ Real.sin (kAngle F φ (Ψ (t, q)))
    rw [hsin s, hsin t]
    exact ep_monotone_tanh (by linarith)

end Light

variable (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
  (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
  (hLag : IsLagrangianImm F)
  (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
  (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
      ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
  (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4)

include hF himm hLag hφ hdφ hR hK

theorem ep_v_smooth :
    ContMDiff 𝓘(ℝ, Whitney.E n) (𝓘(ℝ, Whitney.E n).prod 𝓘(ℝ, Whitney.E n)) ∞
      (fun x : M => (⟨x, ep_v F φ R hF himm x⟩ : TangentBundle 𝓘(ℝ, Whitney.E n) M)) :=
  fl_field_smooth hF himm hLag hφ hdφ hR hK (a := fun _ => R ^ 2 / 4) contDiff_const

theorem ep_curve {γ : ℝ → M} (hγ : IsMIntegralCurve γ (ep_v F φ R hF himm)) :
    (∀ r, HasDerivAt (fun r => kAngle F φ (γ r)) (Real.cos (kAngle F φ (γ r))) r) ∧
    (∀ r, HasDerivAt (fun r => F (γ r)) ((1 / 2 : ℝ) • (Real.cos (kAngle F φ (γ r)) •
      Whitney.J (F (γ r)) - Real.sin (kAngle F φ (γ r)) • F (γ r))) r) := by
  have hθ := contMDiff_kAngle hF hφ hR hK
  have hR2 : R ^ 2 ≠ 0 := by positivity
  constructor
  · intro r
    have h1 := hasDerivAt_df_comp_integralCurve (kAngle F φ) hθ (ep_v F φ R hF himm) hγ r
    have h3 := fl_dθ_vec hF himm hLag hφ hdφ hR hK (fun _ => R ^ 2 / 4) (γ r)
    refine h1.congr_deriv ?_
    have h4 : mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, ℝ) (kAngle F φ) (γ r)
        (ep_v F φ R hF himm (γ r)) =
        R ^ 2 / 4 * (4 * Real.cos (kAngle F φ (γ r)) / R ^ 2) := h3
    rw [h4]
    calc R ^ 2 / 4 * (4 * Real.cos (kAngle F φ (γ r)) / R ^ 2)
        = Real.cos (kAngle F φ (γ r)) * (R ^ 2 / R ^ 2) := by ring
      _ = Real.cos (kAngle F φ (γ r)) := by rw [div_self hR2, mul_one]
  · intro r
    refine (fl_hasDerivAt_F hF hγ r).congr_deriv ?_
    have e := fl_dF_vec hF himm hLag hφ hdφ hR hK (fun _ => R ^ 2 / 4) (γ r)
    have e' : an_dF F (γ r) (ep_v F φ R hF himm (γ r)) =
        (R ^ 2 / 4 * (2 / R ^ 2)) • (Real.cos (kAngle F φ (γ r)) • Whitney.J (F (γ r)) -
          Real.sin (kAngle F φ (γ r)) • F (γ r)) := e
    rw [e']
    have : R ^ 2 / 4 * (2 / R ^ 2) = 1 / 2 := by field_simp; ring
    rw [this]

/-- The gradient flow of `(R²/4) ϑ`: jointly continuous, along which `ϑ' = cos ϑ`.  (The first two
clauses hold for all `x`; the last two, which involve `artanh (sin ϑ x)`, only where `F x ≠ 0`, since
`artanh (±1)` is junk in Mathlib.) -/
theorem exists_grad_flow [CompactSpace M] :
    ∃ Ψ : ℝ × M → M, Continuous Ψ ∧ (∀ x, Ψ (0, x) = x) ∧
      (∀ x t, F x ≠ 0 → Real.sin (kAngle F φ (Ψ (t, x))) =
        Real.tanh (t + Real.artanh (Real.sin (kAngle F φ x)))) ∧
      (∀ x t, F x ≠ 0 → F (Ψ (t, x)) =
        Real.sqrt (Real.cos (kAngle F φ (Ψ (t, x))) / Real.cos (kAngle F φ x)) •
          rot ((kAngle F φ (Ψ (t, x)) - kAngle F φ x) / 2) (F x)) := by
  have hv := ep_v_smooth hF himm hLag hφ hdφ hR hK
  have hsupp : IsCompact (tsupport (ep_v F φ R hF himm)) := (isClosed_tsupport _).isCompact
  refine ⟨fun p => curveAt (ep_v F φ R hF himm)
    (exists_globalIntegralCurve_of_compactSupport _ hv hsupp) p.2 p.1, ?_,
    fun x => curveAt_zero _ _ x, ?_⟩
  · exact (contMDiff_globalFlow_joint_of_compactSupport _ hv hsupp).continuous
  generalize exists_globalIntegralCurve_of_compactSupport _ hv hsupp = hcomplete
  have key : ∀ x, F x ≠ 0 →
      (∀ t, Real.sin (kAngle F φ (curveAt (ep_v F φ R hF himm) hcomplete x t)) =
        Real.tanh (t + Real.artanh (Real.sin (kAngle F φ x)))) ∧
      (∀ t, F (curveAt (ep_v F φ R hF himm) hcomplete x t) =
        Real.sqrt (Real.cos (kAngle F φ (curveAt (ep_v F φ R hF himm) hcomplete x t)) /
          Real.cos (kAngle F φ x)) •
          rot ((kAngle F φ (curveAt (ep_v F φ R hF himm) hcomplete x t) - kAngle F φ x) / 2)
            (F x)) := by
    intro x hx
    have hγ := curveAt_integralCurve (ep_v F φ R hF himm) hcomplete x
    have hγ0 := curveAt_zero (ep_v F φ R hF himm) hcomplete x
    obtain ⟨hh, hG⟩ := ep_curve hF himm hLag hφ hdφ hR hK hγ
    generalize curveAt (ep_v F φ R hF himm) hcomplete x = γ at hγ hγ0 hh hG ⊢
    have hs0 : |Real.sin (kAngle F φ x)| < 1 := ep_abs_sin_lt hR hK hx
    have hsin : ∀ t, Real.sin (kAngle F φ (γ t)) =
        Real.tanh (t + Real.artanh (Real.sin (kAngle F φ x))) := by
      intro t
      have h0 : |Real.sin ((fun r => kAngle F φ (γ r)) 0)| < 1 := by
        simp only [hγ0]; exact hs0
      have := ep_sin_eq_tanh (h := fun r => kAngle F φ (γ r)) hh h0 t
      simp only [hγ0] at this
      exact this
    have hcos : ∀ t, 0 < Real.cos (kAngle F φ (γ t)) := fun t =>
      ep_cos_pos hR hK (by rw [hsin t]; exact Real.abs_tanh_lt_one _)
    refine ⟨hsin, fun t => ?_⟩
    have := ep_ode_F (h := fun r => kAngle F φ (γ r)) (G := fun r => F (γ r)) hh hcos hG t
    simp only [hγ0] at this
    exact this
  exact ⟨fun x t hx => (key x hx).1 t, fun x t hx => (key x hx).2 t⟩

/-! ### Endpoints -/

/-- Pairwise disjoint open neighbourhoods `B z` of the (finitely many) zeros of `F`, and a level `c > -1`
such that `sin ϑ < c` forces a point into some `B z`. -/
theorem ep_sep [CompactSpace M] :
    ∃ (B : M → Set M) (c : ℝ), -1 < c ∧ (∀ z, F z = 0 → z ∈ B z ∧ IsOpen (B z)) ∧
      {z : M | F z = 0}.PairwiseDisjoint B ∧
      ∀ x, Real.sin (kAngle F φ x) < c → ∃ z, F z = 0 ∧ x ∈ B z := by
  obtain ⟨U, hU, hdisj⟩ := (finite_zeros hF himm).t2_separation
  have hopen : IsOpen (⋃ z ∈ {z : M | F z = 0}, U z) := isOpen_biUnion fun z _ => (hU z).2
  have hKc : IsCompact (⋃ z ∈ {z : M | F z = 0}, U z)ᶜ := hopen.isClosed_compl.isCompact
  have hsin : Continuous fun x => Real.sin (kAngle F φ x) :=
    Real.continuous_sin.comp (contMDiff_kAngle hF hφ hR hK).continuous
  have hxK : ∀ x, (∀ z, F z = 0 → x ∉ U z) → x ∈ (⋃ z ∈ {z : M | F z = 0}, U z)ᶜ := by
    intro x hx hmem
    obtain ⟨z, hz⟩ := Set.mem_iUnion.1 hmem
    obtain ⟨hz1, hz2⟩ := Set.mem_iUnion.1 hz
    exact hx z hz1 hz2
  refine ⟨U, ?_⟩
  by_cases hne : ((⋃ z ∈ {z : M | F z = 0}, U z)ᶜ).Nonempty
  · obtain ⟨x₀, hx₀, hmin⟩ := hKc.exists_isMinOn hne hsin.continuousOn
    refine ⟨Real.sin (kAngle F φ x₀), ?_, fun z _ => hU z, hdisj, fun x hx => ?_⟩
    · have hF0 : F x₀ ≠ 0 := fun h => hx₀ (Set.mem_biUnion (x := x₀) h (hU x₀).1)
      exact (abs_lt.1 (ep_abs_sin_lt hR hK hF0)).1
    · by_contra hcon
      push Not at hcon
      have hle : Real.sin (kAngle F φ x₀) ≤ Real.sin (kAngle F φ x) := hmin (hxK x hcon)
      exact absurd hle (not_le.2 hx)
  · refine ⟨0, by norm_num, fun z _ => hU z, hdisj, fun x _ => ?_⟩
    by_contra hcon
    push Not at hcon
    exact hne ⟨x, hxK x hcon⟩

/-- A flow line trapped near a zero `z₀` as `t → -∞` converges to `z₀`. -/
theorem ep_trap [CompactSpace M] {Ψ : ℝ × M → M} (hΨ : ep_IsFlow F φ Ψ) {q : M} (hq : F q ≠ 0)
    {B : M → Set M} (hBo : ∀ z, F z = 0 → z ∈ B z ∧ IsOpen (B z))
    (hdisj : {z : M | F z = 0}.PairwiseDisjoint B) {z₀ : M} (hz₀ : F z₀ = 0) {T : ℝ}
    (hT : ∀ t ≤ T, Ψ (t, q) ∈ B z₀) :
    Filter.Tendsto (fun t => Ψ (t, q)) atBot (𝓝 z₀) := by
  obtain ⟨-, -, -, hFt, -⟩ := ep_line hR hK hΨ hq
  refine tendsto_nhds_of_unique_mapClusterPt fun z hz => ?_
  have hFz : F z = 0 := by
    have h1 : MapClusterPt (F z) atBot (F ∘ fun t => Ψ (t, q)) :=
      hz.continuousAt_comp hF.continuous.continuousAt
    exact eq_of_nhds_neBot (h1.clusterPt.mono hFt)
  have hcl : z ∈ closure (B z₀) := by
    have h1 : ClusterPt z (Filter.principal (B z₀)) := hz.clusterPt.mono (by
      rw [Filter.le_principal_iff, Filter.mem_map]
      exact Filter.eventually_atBot.2 ⟨T, hT⟩)
    exact mem_closure_iff_clusterPt.2 h1
  by_contra hne
  have hdz : Disjoint (B z) (B z₀) := hdisj (show z ∈ {z | F z = 0} from hFz)
    (show z₀ ∈ {z | F z = 0} from hz₀) hne
  obtain ⟨w, hw1, hw2⟩ := mem_closure_iff.1 hcl (B z) (hBo z hFz).2 (hBo z hFz).1
  exact Set.disjoint_left.1 hdz hw1 hw2

/-- If `sin ϑ < c` on `Ψ((-∞, T], q)` and `Ψ(T, q) ∈ B z₀`, the flow line converges to `z₀`. -/
theorem ep_tendsto_of_low [CompactSpace M] {Ψ : ℝ × M → M} (hΨ : ep_IsFlow F φ Ψ) {q : M}
    (hq : F q ≠ 0) {B : M → Set M} (hBo : ∀ z, F z = 0 → z ∈ B z ∧ IsOpen (B z))
    (hdisj : {z : M | F z = 0}.PairwiseDisjoint B) {c : ℝ}
    (hcov : ∀ x, Real.sin (kAngle F φ x) < c → ∃ z, F z = 0 ∧ x ∈ B z) {z₀ : M} (hz₀ : F z₀ = 0)
    {T : ℝ} (hlow : ∀ t ≤ T, Real.sin (kAngle F φ (Ψ (t, q))) < c) (hTB : Ψ (T, q) ∈ B z₀) :
    Filter.Tendsto (fun t => Ψ (t, q)) atBot (𝓝 z₀) := by
  refine ep_trap hF himm hLag hφ hdφ hR hK hΨ hq hBo hdisj hz₀ (T := T) ?_
  have hcont : Continuous fun t : ℝ => Ψ (t, q) := hΨ.1.comp (continuous_id.prodMk continuous_const)
  have hconn : IsPreconnected ((fun t : ℝ => Ψ (t, q)) '' Set.Iic T) :=
    isPreconnected_Iic.image _ hcont.continuousOn
  set v : Set M := ⋃ z ∈ {z : M | F z = 0} \ {z₀}, B z with hv
  have hvo : IsOpen v := isOpen_biUnion fun z hz => (hBo z hz.1).2
  have hdv : Disjoint (B z₀) v := by
    rw [hv, Set.disjoint_iUnion₂_right]
    intro z hz
    exact hdisj (show z₀ ∈ {z | F z = 0} from hz₀) hz.1 (Ne.symm hz.2)
  have hsub : (fun t : ℝ => Ψ (t, q)) '' Set.Iic T ⊆ B z₀ ∪ v := by
    rintro _ ⟨t, ht, rfl⟩
    obtain ⟨z, hz, hmem⟩ := hcov _ (hlow t ht)
    by_cases hzz : z = z₀
    · subst hzz; exact Or.inl hmem
    · exact Or.inr (Set.mem_biUnion (x := z) ⟨hz, hzz⟩ hmem)
  have := hconn.subset_left_of_subset_union (hBo z₀ hz₀).2 hvo hdv hsub ⟨Ψ (T, q), ⟨T, (le_rfl : T ≤ T), rfl⟩, hTB⟩
  exact fun t ht => this ⟨t, ht, rfl⟩

/-- Every flow line from a point with `F ≠ 0` tends, as `t → −∞`, to a zero of `F`. -/
theorem exists_endpoint [CompactSpace M] {Ψ : ℝ × M → M} (hΨ : ep_IsFlow F φ Ψ) {q : M}
    (hq : F q ≠ 0) :
    ∃ p, F p = 0 ∧ Filter.Tendsto (fun t => Ψ (t, q)) atBot (𝓝 p) := by
  obtain ⟨B, c, hc, hBo, hdisj, hcov⟩ := ep_sep hF himm hLag hφ hdφ hR hK
  obtain ⟨-, hs, -, -, -⟩ := ep_line hR hK hΨ hq
  obtain ⟨T, hT⟩ := Filter.eventually_atBot.1 (hs.eventually (gt_mem_nhds hc))
  obtain ⟨z, hz, hzB⟩ := hcov _ (hT T le_rfl)
  exact ⟨z, hz, ep_tendsto_of_low hF himm hLag hφ hdφ hR hK hΨ hq hBo hdisj hcov hz hT hzB⟩

/-- The endpoint is locally constant on `{F ≠ 0}`. -/
theorem endpoint_locallyConstant [CompactSpace M] {Ψ : ℝ × M → M} (hΨ : ep_IsFlow F φ Ψ)
    {q₀ p₀ : M} (hq₀ : F q₀ ≠ 0)
    (hp₀ : Filter.Tendsto (fun t => Ψ (t, q₀)) atBot (𝓝 p₀)) :
    ∀ᶠ q in 𝓝 q₀, Filter.Tendsto (fun t => Ψ (t, q)) atBot (𝓝 p₀) := by
  obtain ⟨B, c, hc, hBo, hdisj, hcov⟩ := ep_sep hF himm hLag hφ hdφ hR hK
  obtain ⟨-, hs, -, hFt, -⟩ := ep_line hR hK hΨ hq₀
  have hFp : F p₀ = 0 := tendsto_nhds_unique ((hF.continuous.tendsto p₀).comp hp₀) hFt
  obtain ⟨T, hT⟩ := Filter.eventually_atBot.1 ((hs.eventually (gt_mem_nhds hc)).and
    (hp₀.eventually ((hBo p₀ hFp).2.mem_nhds (hBo p₀ hFp).1)))
  obtain ⟨hT1, hT2⟩ := hT T le_rfl
  have hΨT : Continuous fun q => Ψ (T, q) := hΨ.1.comp (continuous_const.prodMk continuous_id)
  have hθc := (contMDiff_kAngle hF hφ hR hK).continuous
  have e1 : ∀ᶠ q in 𝓝 q₀, F q ≠ 0 := hF.continuous.continuousAt.eventually_ne hq₀
  have e2 : ∀ᶠ q in 𝓝 q₀, Real.sin (kAngle F φ (Ψ (T, q))) < c :=
    ((Real.continuous_sin.comp (hθc.comp hΨT)).tendsto q₀).eventually (eventually_lt_nhds hT1)
  have e3 : ∀ᶠ q in 𝓝 q₀, Ψ (T, q) ∈ B p₀ :=
    (hΨT.tendsto q₀).eventually ((hBo p₀ hFp).2.mem_nhds hT2)
  filter_upwards [e1, e2, e3] with q hq hq2 hq3
  refine ep_tendsto_of_low hF himm hLag hφ hdφ hR hK hΨ hq hBo hdisj hcov hFp (T := T)
    (fun t ht => ?_) hq3
  obtain ⟨-, -, -, -, hmono⟩ := ep_line hR hK hΨ hq
  exact lt_of_le_of_lt (hmono ht) hq2

/-! ### Planarity -/

/-- `Y(q) ∈ e^{iπ/4} dF_p(T_pM)` for the endpoint `p` of the flow line through `q`. -/
theorem epY_mem_rot_range [CompactSpace M] {Ψ : ℝ × M → M} (hΨ : ep_IsFlow F φ Ψ) {q p : M}
    (hq : F q ≠ 0) (hp : Filter.Tendsto (fun t => Ψ (t, q)) atBot (𝓝 p)) :
    epY F φ R q ∈ (LinearMap.range
      (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F p).toLinearMap).map
        (rotL (Real.pi / 4)) := by
  obtain ⟨hne, -, hang, hFt, -⟩ := ep_line hR hK hΨ hq
  have hFp : F p = 0 := tendsto_nhds_unique ((hF.continuous.tendsto p).comp hp) hFt
  set Lsub : Submodule ℝ (Whitney.Amb n) :=
    LinearMap.range (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F p).toLinearMap with hLsub
  have hLc : IsClosed (Lsub : Set (Whitney.Amb n)) := Submodule.closed_of_finiteDimensional _
  have hdir := tendsto_infDist_direction_mfld hF himm hFp
  have hpne : Filter.Tendsto (fun t => Ψ (t, q)) atBot (𝓝[≠] p) :=
    tendsto_nhdsWithin_iff.2 ⟨hp, Filter.Eventually.of_forall fun t (h : Ψ (t, q) = p) =>
      hne t (by rw [h]; exact hFp)⟩
  have H1 := hdir.comp hpne
  have hnq : ‖F q‖ ≠ 0 := norm_ne_zero_iff.2 hq
  set w : Whitney.Amb n := ‖F q‖⁻¹ • F q with hw
  have hcq : 0 < Real.cos (kAngle F φ q) := ep_cos_pos hR hK (ep_abs_sin_lt hR hK hq)
  have hu : ∀ t, ‖F (Ψ (t, q))‖⁻¹ • F (Ψ (t, q)) =
      rot ((kAngle F φ (Ψ (t, q)) - kAngle F φ q) / 2) w := by
    intro t
    have hcg : 0 < Real.cos (kAngle F φ (Ψ (t, q))) := ep_cos_pos hR hK (ep_abs_sin_lt hR hK (hne t))
    have hsq : 0 < Real.sqrt (Real.cos (kAngle F φ (Ψ (t, q))) / Real.cos (kAngle F φ q)) :=
      Real.sqrt_pos.2 (div_pos hcg hcq)
    have hF4 := hΨ.2.2.2 q t hq
    rw [hF4, norm_smul, norm_rot, Real.norm_eq_abs, abs_of_pos hsq, hw, rot_smul, smul_smul]
    congr 1
    field_simp
  set Δ : ℝ := (-(Real.pi / 2) - kAngle F φ q) / 2 with hΔ
  have hΔt : Filter.Tendsto (fun t => (kAngle F φ (Ψ (t, q)) - kAngle F φ q) / 2) atBot (𝓝 Δ) :=
    (hang.sub_const (kAngle F φ q)).div_const 2
  have hut : Filter.Tendsto (fun t => rot ((kAngle F φ (Ψ (t, q)) - kAngle F φ q) / 2) w) atBot
      (𝓝 (rot Δ w)) :=
    ((continuous_rot w).tendsto Δ).comp hΔt
  have H2 := ((Metric.continuous_infDist_pt (Lsub : Set (Whitney.Amb n))).tendsto _).comp hut
  have H1' : Filter.Tendsto (fun t => Metric.infDist
      (rot ((kAngle F φ (Ψ (t, q)) - kAngle F φ q) / 2) w) (Lsub : Set (Whitney.Amb n)))
      atBot (𝓝 0) := H1.congr fun t => by simp only [Function.comp, hu t]; try rfl
  have h0 : Metric.infDist (rot Δ w) (Lsub : Set (Whitney.Amb n)) = 0 := tendsto_nhds_unique H2 H1'
  have hmem : rot Δ w ∈ Lsub := by
    have := (Metric.mem_closure_iff_infDist_zero (⟨0, Lsub.zero_mem⟩ : (Lsub : Set (Whitney.Amb n)).Nonempty)).2 h0
    rw [hLc.closure_eq] at this
    exact this
  have hc2 : 0 < Real.cos (kAngle F φ q / 2) := by
    have := kAngle_mem_Icc hR hK q
    refine Real.cos_pos_of_mem_Ioo ⟨?_, ?_⟩ <;> linarith [this.1, this.2, Real.pi_pos]
  have hR0 : R ≠ 0 := hR.ne'
  refine Submodule.mem_map.2 ⟨((R * Real.cos (kAngle F φ q / 2))⁻¹ * ‖F q‖) • rot Δ w,
    Submodule.smul_mem _ _ hmem, ?_⟩
  have heq : Real.pi / 4 + Δ = -(kAngle F φ q / 2) := by rw [hΔ]; ring
  rw [rotL_apply, rot_smul, rot_rot, heq, hw, rot_smul, smul_smul]
  have e1 : (R * Real.cos (kAngle F φ q / 2))⁻¹ * ‖F q‖ * ‖F q‖⁻¹ =
      (R * Real.cos (kAngle F φ q / 2))⁻¹ := by field_simp
  rw [e1]
  unfold epY epS rot
  rw [Real.tan_eq_sin_div_cos, Real.cos_neg, Real.sin_neg]
  match_scalars <;> field_simp

/-- The flow of `exists_grad_flow`, packaged as `ep_IsFlow`. -/
theorem exists_isFlow [CompactSpace M] : ∃ Ψ : ℝ × M → M, ep_IsFlow F φ Ψ :=
  exists_grad_flow hF himm hLag hφ hdφ hR hK

end Field

/-- info: 'WhitneyGlobal.exists_grad_flow' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exists_grad_flow

/-- info: 'WhitneyGlobal.exists_endpoint' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exists_endpoint

/-- info: 'WhitneyGlobal.endpoint_locallyConstant' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms endpoint_locallyConstant

/-- info: 'WhitneyGlobal.epY_mem_rot_range' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms epY_mem_rot_range

end WhitneyGlobal
