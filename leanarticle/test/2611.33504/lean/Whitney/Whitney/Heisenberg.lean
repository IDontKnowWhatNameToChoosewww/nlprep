import Whitney.MeanCurvTrace
import Whitney.Criterion

/-!
# Pointwise identities for Legendrian lifts (Chen–Warren, §2.5)

For an immersion `X` and a vector field `V` along `X`: `div(V^⊤) = div V + ⟨H, V⟩` (`tdiv_proj`).
With `V = X` and `V = JX` this gives, for a Lagrangian immersion with Legendrian height `φ`
(`dφ = ⟨JX, dX⟩`):
`∇(½|X|²) = X^⊤`, `∇φ = (JX)^⊤ = J(X^⊥)`, `Δ(½|X|²) = n + ⟨H, X⟩`, `Δφ = ⟨H, JX⟩`,
`|∇(½|X|²)|² + |∇φ|² = |X|²`, and for a shrinker `d(div(JH) − cφ) = 0`.
-/

open Real Finset
open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

section General

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] {X : EI ι → AmbI ν} {x : EI ι}

/-- A vector orthogonal to all `∂ₖX` is orthogonal to every tangential projection. -/
theorem hz_inner_proj_zero {u : AmbI ν} (h : ∀ k, ⟪u, dX X x k⟫ = 0) (w : AmbI ν) :
    ⟪u, proj X x w⟫ = 0 := by
  simp only [proj, inner_sum, real_inner_smul_right, h, mul_zero, Finset.sum_const_zero]

theorem hz_contDiff_proj (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) {V : EI ι → AmbI ν}
    (hV : ContDiff ℝ ∞ V) : ContDiff ℝ ∞ fun y => proj X y (V y) := by
  unfold proj
  refine ContDiff.sum fun i _ => ContDiff.sum fun j _ => ?_
  exact ((contDiff_inv_metric_apply hX hI i j).mul (hV.inner ℝ (contDiff_dX hX i))).smul
    (contDiff_dX hX j)

/-- Differentiating `⟨N, ∂ₖX⟩ = 0`: `⟨∂ᵢN, ∂ₖX⟩ = −⟨N, ∂ᵢ∂ₖX⟩`. -/
theorem hz_inner_deriv (hX : ContDiff ℝ ∞ X) {N : EI ι → AmbI ν} (hN : DifferentiableAt ℝ N x)
    (h0 : ∀ y k, ⟪N y, dX X y k⟫ = 0) (i k : ι) :
    ⟪fderiv ℝ N x (e i), dX X x k⟫ = -⟪N x, fderiv ℝ (fun y => dX X y k) x (e i)⟫ := by
  have h1 := fderiv_inner_apply ℝ hN (differentiableAt_dX hX k x) (e i)
  have h2 : (fun y => ⟪N y, dX X y k⟫) = fun _ => (0 : ℝ) := funext fun y => h0 y k
  rw [h2, fderiv_const_apply] at h1
  simp only [Pi.zero_apply, ContinuousLinearMap.zero_apply] at h1
  linarith

/-- The divergence of the tangential part of a vector field: `div(V^⊤) = Σ⟨D_iV, ∂_jX⟩gⁱʲ + ⟨H, V⟩`. -/
theorem tdiv_proj (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) {V : EI ι → AmbI ν}
    (hV : ContDiff ℝ ∞ V) (x : EI ι) :
    tdiv X (fun y => proj X y (V y)) x = tdiv X V x + ⟪meanCurv X x, V x⟫ := by
  have hP := hz_contDiff_proj hX hI hV
  have hPd : DifferentiableAt ℝ (fun y => proj X y (V y)) x := (hP.differentiable (by simp)) x
  have hVd : DifferentiableAt ℝ V x := (hV.differentiable (by simp)) x
  have hNd : DifferentiableAt ℝ (fun y => V y - proj X y (V y)) x := hVd.sub hPd
  have h0 : ∀ y k, ⟪V y - proj X y (V y), dX X y k⟫ = 0 := fun y k => by
    rw [inner_sub_left, inner_proj_dX (hI y), sub_self]
  have hd : fderiv ℝ (fun y => V y - proj X y (V y)) x =
      fderiv ℝ V x - fderiv ℝ (fun y => proj X y (V y)) x :=
    (hVd.hasFDerivAt.sub hPd.hasFDerivAt).fderiv
  have hder : ∀ i k, ⟪fderiv ℝ (fun y => proj X y (V y)) x (e i), dX X x k⟫ =
      ⟪fderiv ℝ V x (e i), dX X x k⟫ +
        ⟪V x - proj X x (V x), fderiv ℝ (fun y => dX X y k) x (e i)⟫ := by
    intro i k
    have h := hz_inner_deriv hX hNd h0 i k
    rw [hd] at h
    simp only [ContinuousLinearMap.sub_apply, inner_sub_left] at h
    simp only [inner_sub_left]
    linarith
  have hN0 : ∀ k, ⟪V x - proj X x (V x), dX X x k⟫ = 0 := h0 x
  have hN : ⟪V x - proj X x (V x), meanCurv X x⟫ = ∑ i, ∑ j, (metric X x)⁻¹ i j *
      ⟪V x - proj X x (V x), fderiv ℝ (fun y => dX X y j) x (e i)⟫ := by
    rw [meanCurv_eq_trace_perp hX hI x]
    simp only [inner_sum, real_inner_smul_right, perp, inner_sub_right,
      hz_inner_proj_zero hN0, sub_zero]
  have hHP : ⟪proj X x (V x), meanCurv X x⟫ = 0 := by
    rw [real_inner_comm]
    exact hz_inner_proj_zero (meanCurv_normal hX hI x) _
  have hHV : ⟪meanCurv X x, V x⟫ = ∑ i, ∑ j, (metric X x)⁻¹ i j *
      ⟪V x - proj X x (V x), fderiv ℝ (fun y => dX X y j) x (e i)⟫ := by
    rw [real_inner_comm]
    calc ⟪V x, meanCurv X x⟫ = ⟪(V x - proj X x (V x)) + proj X x (V x), meanCurv X x⟫ := by
          rw [sub_add_cancel]
      _ = _ := by rw [inner_add_left, hHP, add_zero, hN]
  rw [hHV]
  unfold tdiv
  simp only [hder, mul_add, Finset.sum_add_distrib]

theorem hz_pd_half (hX : ContDiff ℝ ∞ X) (i : ι) (y : EI ι) :
    pd (fun y => ‖X y‖ ^ 2 / 2) i y = ⟪X y, dX X y i⟫ := by
  have h := ((hX.differentiable (by simp) y).hasFDerivAt.norm_sq).const_mul (1 / 2 : ℝ)
  have e : (fun y => ‖X y‖ ^ 2 / 2) = fun y => (1 / 2 : ℝ) * ‖X y‖ ^ 2 :=
    funext fun _ => by ring
  unfold pd
  rw [e, h.fderiv]
  simp [dX]

theorem tgrad_half_normSq (hX : ContDiff ℝ ∞ X) (x : EI ι) :
    tgrad X (fun y => ‖X y‖ ^ 2 / 2) x = proj X x (X x) := by
  simp only [tgrad, proj, hz_pd_half hX]

theorem hz_tdiv_self (hI : ∀ y, IsImmersionAt X y) (x : EI ι) :
    tdiv X X x = (Fintype.card ι : ℝ) := by
  have h1 : ∀ i, ∑ j, (metric X x)⁻¹ i j * ⟪fderiv ℝ X x (e i), dX X x j⟫ = 1 := fun i => by
    have h := inv_metric_mul (hI x) i i
    rw [if_pos rfl] at h
    rw [← h]
    refine Finset.sum_congr rfl fun j _ => ?_
    congr 1
    exact real_inner_comm _ _
  unfold tdiv
  simp only [h1]
  simp

theorem lap_half_normSq (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) (x : EI ι) :
    tdiv X (fun y => tgrad X (fun y' => ‖X y'‖ ^ 2 / 2) y) x =
      (Fintype.card ι : ℝ) + ⟪meanCurv X x, X x⟫ := by
  have hf : (fun y => tgrad X (fun y' => ‖X y'‖ ^ 2 / 2) y) = fun y => proj X y (X y) :=
    funext fun y => tgrad_half_normSq hX y
  rw [hf, tdiv_proj hX hI hX x, hz_tdiv_self hI x]

theorem hz_tgrad_height {φ : EI ι → ℝ} (hφ : ∀ y i, pd φ i y = ⟪J (X y), dX X y i⟫) (x : EI ι) :
    tgrad X φ x = proj X x (J (X x)) := by
  simp only [tgrad, proj, hφ]

theorem hz_tdiv_JX (hX : ContDiff ℝ ∞ X) (hL : ∀ y, IsLagrangianAt X y) (x : EI ι) :
    tdiv X (fun y => J (X y)) x = 0 := by
  have hXd : DifferentiableAt ℝ X x := hX.differentiable (by simp) x
  have hd : fderiv ℝ (fun y => J (X y)) x = (J (ν := ν)).comp (fderiv ℝ X x) :=
    ((J (ν := ν)).hasFDerivAt.comp x hXd.hasFDerivAt).fderiv
  have hL' : ∀ i j, ⟪J (dX X x i), dX X x j⟫ = 0 := hL x
  unfold tdiv
  rw [hd]
  simp only [ContinuousLinearMap.comp_apply]
  refine Finset.sum_eq_zero fun i _ => Finset.sum_eq_zero fun j _ => ?_
  have : ⟪J (fderiv ℝ X x (e i)), dX X x j⟫ = 0 := hL' i j
  rw [this, mul_zero]

theorem lap_height (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) (hL : ∀ y, IsLagrangianAt X y)
    {φ : EI ι → ℝ} (hφ : ∀ y i, pd φ i y = ⟪J (X y), dX X y i⟫) (x : EI ι) :
    tdiv X (fun y => tgrad X φ y) x = ⟪meanCurv X x, J (X x)⟫ := by
  have hf : (fun y => tgrad X φ y) = fun y => proj X y (J (X y)) :=
    funext fun y => hz_tgrad_height hφ y
  have hJ : ContDiff ℝ ∞ fun y => J (X y) := (J (ν := ν)).contDiff.comp hX
  rw [hf, tdiv_proj hX hI hJ x, hz_tdiv_JX hX hL x, zero_add]

/-- Pointwise: for a shrinker with constant `c`, `d(div(JH) − cφ) = 0`. -/
theorem pd_flowPot_sub_height (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hL : ∀ y, IsLagrangianAt X y) {c : ℝ}
    (hS : ∀ y, flowVel X y = -c • perp X y (X y)) {φ : EI ι → ℝ}
    (hφ : ∀ y i, pd φ i y = ⟪J (X y), dX X y i⟫) (hφd : DifferentiableAt ℝ φ x) (i : ι) :
    pd (fun y => flowPot X y - c * φ y) i x = 0 := by
  have hd1 : DifferentiableAt ℝ (flowPot X) x := differentiable_flowPot hX hI x
  have hd : fderiv ℝ (fun y => flowPot X y - c * φ y) x =
      fderiv ℝ (flowPot X) x - c • fderiv ℝ φ x :=
    (hd1.hasFDerivAt.sub (hφd.hasFDerivAt.const_mul c)).fderiv
  have h : pd (fun y => flowPot X y - c * φ y) i x = pd (flowPot X) i x - c * pd φ i x := by
    unfold pd
    rw [hd]
    simp
  rw [h, pd_flowPot_of_shrinker (hI x) (hL x) (hS x) i, hφ x i, lam0]
  ring

end General

section Half

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {X : EI ι → AmbI ι} {x : EI ι}

theorem hz_proj_J (hI : ∀ y, IsImmersionAt X y) (hL : ∀ y, IsLagrangianAt X y) (v : AmbI ι) :
    proj X x (J v) = J (perp X x v) := by
  have h := congrArg J (J_proj_J (hI x) (hL x) v)
  rw [J_J, map_neg] at h
  exact neg_inj.1 h

theorem tgrad_height (hL : ∀ y, IsLagrangianAt X y) (hI : ∀ y, IsImmersionAt X y) {φ : EI ι → ℝ}
    (hφ : ∀ y i, pd φ i y = ⟪J (X y), dX X y i⟫) (x : EI ι) :
    tgrad X φ x = J (perp X x (X x)) := by
  rw [hz_tgrad_height hφ, hz_proj_J hI hL]

omit [DecidableEq ι] in
theorem hz_norm_J (w : AmbI ι) : ‖J w‖ ^ 2 = ‖w‖ ^ 2 := by
  rw [← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq, inner_J_J]

theorem normSq_tgrad_add (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hL : ∀ y, IsLagrangianAt X y) {φ : EI ι → ℝ}
    (hφ : ∀ y i, pd φ i y = ⟪J (X y), dX X y i⟫) (x : EI ι) :
    ‖tgrad X (fun y => ‖X y‖ ^ 2 / 2) x‖ ^ 2 + ‖tgrad X φ x‖ ^ 2 = ‖X x‖ ^ 2 := by
  rw [tgrad_half_normSq hX, tgrad_height hL hI hφ, hz_norm_J]
  have hn0 : ∀ k, ⟪perp X x (X x), dX X x k⟫ = 0 := fun k => by
    rw [perp, inner_sub_left, inner_proj_dX (hI x), sub_self]
  have hperp : ⟪proj X x (X x), perp X x (X x)⟫ = 0 := by
    rw [real_inner_comm]
    exact hz_inner_proj_zero hn0 _
  have h := norm_add_sq_real (proj X x (X x)) (perp X x (X x))
  have h2 : proj X x (X x) + perp X x (X x) = X x := by unfold perp; abel
  rw [hperp, h2] at h
  linarith

end Half

/-- info: 'Whitney.tdiv_proj' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms tdiv_proj
/-- info: 'Whitney.tgrad_half_normSq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms tgrad_half_normSq
/-- info: 'Whitney.tgrad_height' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms tgrad_height
/-- info: 'Whitney.lap_half_normSq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms lap_half_normSq
/-- info: 'Whitney.lap_height' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms lap_height
/-- info: 'Whitney.normSq_tgrad_add' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms normSq_tgrad_add
/-- info: 'Whitney.pd_flowPot_sub_height' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms pd_flowPot_sub_height

end Whitney
