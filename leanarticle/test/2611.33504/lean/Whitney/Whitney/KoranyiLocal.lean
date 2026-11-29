import Whitney.Heisenberg
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Complex.Arg

set_option autoImplicit false

/-!
# Korányi spheres: the angle `ϑ` and its gradient (Chen–Warren, Thm 4, local part)

For a Legendrian lift `(X, φ)` of a Lagrangian immersion lying in the Korányi sphere
`(½|X|²)² + φ² = R⁴/4`, the angle `ϑ = arg(½|X|² + iφ)` is smooth, and
`∇ϑ = (2/R²)(cos ϑ · JX − sin ϑ · X)`, `|∇ϑ|² = 4 cos ϑ / R²`, and `∇ϑ = 0 ↔ X = 0`.
-/

open Real Finset
open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {X : EI ι → AmbI ι} {φ : EI ι → ℝ} {R : ℝ}

/-- The angle `ϑ = arg ζ` of the Heisenberg coordinate `ζ = ½|X|² + iφ`. -/
noncomputable def koranyiAngle (X : EI ι → AmbI ι) (φ : EI ι → ℝ) (y : EI ι) : ℝ :=
  Complex.arg (((‖X y‖ ^ 2 / 2 : ℝ) : ℂ) + (φ y : ℂ) * Complex.I)

theorem kl_norm_zeta (hR : 0 < R) (hK : ∀ y, (‖X y‖ ^ 2 / 2) ^ 2 + φ y ^ 2 = R ^ 4 / 4) (y : EI ι) :
    ‖(((‖X y‖ ^ 2 / 2 : ℝ) : ℂ) + (φ y : ℂ) * Complex.I)‖ = R ^ 2 / 2 := by
  have h : ‖(((‖X y‖ ^ 2 / 2 : ℝ) : ℂ) + (φ y : ℂ) * Complex.I)‖ ^ 2 = (R ^ 2 / 2) ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im,
      Complex.ofReal_im, Complex.add_im, Complex.mul_im]
    nlinarith [hK y]
  exact (sq_eq_sq₀ (norm_nonneg _) (by positivity)).1 h

theorem koranyi_polar (hR : 0 < R) (hK : ∀ y, (‖X y‖ ^ 2 / 2) ^ 2 + φ y ^ 2 = R ^ 4 / 4) (y : EI ι) :
    ‖X y‖ ^ 2 = R ^ 2 * Real.cos (koranyiAngle X φ y) ∧
      φ y = R ^ 2 / 2 * Real.sin (koranyiAngle X φ y) := by
  have hn := kl_norm_zeta hR hK y
  have h1 := Complex.norm_mul_cos_arg (((‖X y‖ ^ 2 / 2 : ℝ) : ℂ) + (φ y : ℂ) * Complex.I)
  have h2 := Complex.norm_mul_sin_arg (((‖X y‖ ^ 2 / 2 : ℝ) : ℂ) + (φ y : ℂ) * Complex.I)
  rw [hn] at h1 h2
  simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im,
    Complex.ofReal_im, Complex.add_im, Complex.mul_im] at h1 h2
  change R ^ 2 / 2 * Real.cos (koranyiAngle X φ y) = _ at h1
  change R ^ 2 / 2 * Real.sin (koranyiAngle X φ y) = _ at h2
  constructor
  · linarith
  · linarith

theorem kl_slit (hR : 0 < R) (hK : ∀ y, (‖X y‖ ^ 2 / 2) ^ 2 + φ y ^ 2 = R ^ 4 / 4) (y : EI ι) :
    (((‖X y‖ ^ 2 / 2 : ℝ) : ℂ) + (φ y : ℂ) * Complex.I) ∈ Complex.slitPlane := by
  rw [Complex.mem_slitPlane_iff]
  simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im,
    Complex.ofReal_im, Complex.add_im, Complex.mul_im]
  by_cases h : 0 < ‖X y‖ ^ 2 / 2
  · left; simpa using h
  · right
    have h0 : ‖X y‖ ^ 2 / 2 = 0 := le_antisymm (not_lt.1 h) (by positivity)
    have := hK y
    rw [h0] at this
    intro h'
    simp at h'
    have : φ y = 0 := by simpa using h'
    rw [this] at *
    have : R ^ 4 / 4 > 0 := by positivity
    nlinarith

theorem contDiff_koranyiAngle (hX : ContDiff ℝ ∞ X) (hφs : ContDiff ℝ ∞ φ) (hR : 0 < R)
    (hK : ∀ y, (‖X y‖ ^ 2 / 2) ^ 2 + φ y ^ 2 = R ^ 4 / 4) : ContDiff ℝ ∞ (koranyiAngle X φ) := by
  have hu : ContDiff ℝ ∞ fun y => ‖X y‖ ^ 2 / 2 := (hX.norm_sq ℝ).div_const 2
  have hζ : ContDiff ℝ ∞ fun y => (((‖X y‖ ^ 2 / 2 : ℝ) : ℂ) + (φ y : ℂ) * Complex.I) :=
    (Complex.ofRealCLM.contDiff.comp hu).add
      ((Complex.ofRealCLM.contDiff.comp hφs).mul contDiff_const)
  rw [contDiff_iff_contDiffAt]
  intro y
  have hlog : ContDiffAt ℝ ∞ Complex.log
      (((‖X y‖ ^ 2 / 2 : ℝ) : ℂ) + (φ y : ℂ) * Complex.I) :=
    (Complex.contDiffAt_log (kl_slit hR hK y)).restrict_scalars ℝ
  have h := (Complex.imCLM.contDiff.contDiffAt (x := _)).comp y
    (hlog.comp y hζ.contDiffAt)
  refine h.congr_of_eventuallyEq (Filter.Eventually.of_forall fun z => ?_)
  simp [koranyiAngle, Complex.log_im]

theorem kl_tgrad_of_pd {f g h : EI ι → ℝ} {a b : ℝ} (x : EI ι)
    (hpd : ∀ i, pd f i x = a * pd g i x + b * pd h i x) :
    tgrad X f x = a • tgrad X g x + b • tgrad X h x := by
  simp only [tgrad, hpd, Finset.smul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [smul_smul, smul_smul, ← add_smul]
  congr 1
  ring

theorem kl_pd_comp {θ : EI ι → ℝ} {G : ℝ → ℝ} {G' : ℝ} {x : EI ι} (i : ι)
    (hG : HasDerivAt G G' (θ x)) (hθ : DifferentiableAt ℝ θ x) :
    pd (fun y => G (θ y)) i x = G' * pd θ i x := by
  have h := hG.comp_hasFDerivAt x hθ.hasFDerivAt
  unfold pd
  have h' : fderiv ℝ (fun y => G (θ y)) x = G' • fderiv ℝ θ x := h.fderiv
  rw [h']
  simp

theorem kl_J_X_formula (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hL : ∀ y, IsLagrangianAt X y)
    (hφs : ContDiff ℝ ∞ φ) (hφ : ∀ y i, pd φ i y = ⟪J (X y), dX X y i⟫) (hR : 0 < R)
    (hK : ∀ y, (‖X y‖ ^ 2 / 2) ^ 2 + φ y ^ 2 = R ^ 4 / 4) (x : EI ι) :
    X x = -(R ^ 2 / 2 * Real.sin (koranyiAngle X φ x)) • tgrad X (koranyiAngle X φ) x
      - (R ^ 2 / 2 * Real.cos (koranyiAngle X φ x)) • J (tgrad X (koranyiAngle X φ) x) := by
  have hθ := contDiff_koranyiAngle hX hφs hR hK
  have hθd : DifferentiableAt ℝ (koranyiAngle X φ) x := hθ.differentiable (by simp) x
  have hp := fun y => koranyi_polar hR hK y
  have hu : (fun y => ‖X y‖ ^ 2 / 2) = fun y =>
      (fun t => R ^ 2 / 2 * Real.cos t) (koranyiAngle X φ y) :=
    funext fun y => by simp only; linarith [(hp y).1]
  have hf : φ = fun y => (fun t => R ^ 2 / 2 * Real.sin t) (koranyiAngle X φ y) :=
    funext fun y => (hp y).2
  have hGu : HasDerivAt (fun t => R ^ 2 / 2 * Real.cos t)
      (R ^ 2 / 2 * -Real.sin (koranyiAngle X φ x)) (koranyiAngle X φ x) :=
    (Real.hasDerivAt_cos _).const_mul _
  have hGf : HasDerivAt (fun t => R ^ 2 / 2 * Real.sin t)
      (R ^ 2 / 2 * Real.cos (koranyiAngle X φ x)) (koranyiAngle X φ x) :=
    (Real.hasDerivAt_sin _).const_mul _
  have h1 := kl_tgrad_of_pd (X := X) (f := fun y => ‖X y‖ ^ 2 / 2) (g := koranyiAngle X φ)
    (h := koranyiAngle X φ) (a := R ^ 2 / 2 * -Real.sin (koranyiAngle X φ x)) (b := 0) x
    (fun i => by
      rw [hu, kl_pd_comp i hGu hθd]; ring)
  have h2 := kl_tgrad_of_pd (X := X) (f := φ) (g := koranyiAngle X φ)
    (h := koranyiAngle X φ) (a := R ^ 2 / 2 * Real.cos (koranyiAngle X φ x)) (b := 0) x
    (fun i => by
      conv_lhs => rw [hf]
      rw [kl_pd_comp i hGf hθd]; ring)
  rw [tgrad_half_normSq hX, zero_smul, add_zero] at h1
  rw [tgrad_height hL hI hφ, zero_smul, add_zero] at h2
  have h3 : perp X x (X x) = -(R ^ 2 / 2 * Real.cos (koranyiAngle X φ x)) •
      J (tgrad X (koranyiAngle X φ) x) := by
    have := congrArg J h2
    rw [J_J, map_smul] at this
    rw [neg_smul, ← this, neg_neg]
  have h4 : X x = proj X x (X x) + perp X x (X x) := by unfold perp; abel
  rw [h4, h1, h3]
  module

theorem tgrad_koranyiAngle (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hL : ∀ y, IsLagrangianAt X y)
    (hφs : ContDiff ℝ ∞ φ) (hφ : ∀ y i, pd φ i y = ⟪J (X y), dX X y i⟫) (hR : 0 < R)
    (hK : ∀ y, (‖X y‖ ^ 2 / 2) ^ 2 + φ y ^ 2 = R ^ 4 / 4) (x : EI ι) :
    tgrad X (koranyiAngle X φ) x = (2 / R ^ 2) • (Real.cos (koranyiAngle X φ x) • J (X x) -
      Real.sin (koranyiAngle X φ x) • X x) := by
  have hX' := kl_J_X_formula hX hI hL hφs hφ hR hK x
  set V := tgrad X (koranyiAngle X φ) x
  set c := Real.cos (koranyiAngle X φ x)
  set s := Real.sin (koranyiAngle X φ x)
  have hcs : c ^ 2 + s ^ 2 = 1 := by simp [c, s]
  have hR2 : R ^ 2 ≠ 0 := by positivity
  have h5 : c • J (X x) - s • X x = ((R ^ 2 / 2) * (c ^ 2 + s ^ 2)) • V := by
    rw [hX']
    simp only [map_sub, map_smul, J_J]
    module
  rw [h5, hcs, smul_smul]
  have : 2 / R ^ 2 * (R ^ 2 / 2 * 1) = 1 := by field_simp
  rw [this, one_smul]

theorem norm_tgrad_koranyiAngle_sq (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hL : ∀ y, IsLagrangianAt X y)
    (hφs : ContDiff ℝ ∞ φ) (hφ : ∀ y i, pd φ i y = ⟪J (X y), dX X y i⟫) (hR : 0 < R)
    (hK : ∀ y, (‖X y‖ ^ 2 / 2) ^ 2 + φ y ^ 2 = R ^ 4 / 4) (x : EI ι) :
    ‖tgrad X (koranyiAngle X φ) x‖ ^ 2 = 4 * Real.cos (koranyiAngle X φ x) / R ^ 2 := by
  rw [tgrad_koranyiAngle hX hI hL hφs hφ hR hK x]
  set c := Real.cos (koranyiAngle X φ x)
  set s := Real.sin (koranyiAngle X φ x)
  have hcs : c ^ 2 + s ^ 2 = 1 := by simp [c, s]
  have hpol : ‖X x‖ ^ 2 = R ^ 2 * c := (koranyi_polar hR hK x).1
  have hz : ⟪J (X x), X x⟫ = 0 := inner_J_self _
  have hn : ‖c • J (X x) - s • X x‖ ^ 2 = ‖X x‖ ^ 2 := by
    rw [norm_sub_sq_real, norm_smul, norm_smul, real_inner_smul_left, real_inner_smul_right, hz]
    have hJ : ‖J (X x)‖ ^ 2 = ‖X x‖ ^ 2 := hz_norm_J _
    have e1 : (‖c‖ * ‖J (X x)‖) ^ 2 = c ^ 2 * ‖X x‖ ^ 2 := by
      rw [mul_pow, hJ, Real.norm_eq_abs, sq_abs]
    have e2 : (‖s‖ * ‖X x‖) ^ 2 = s ^ 2 * ‖X x‖ ^ 2 := by
      rw [mul_pow, Real.norm_eq_abs, sq_abs]
    rw [e1, e2]
    simp only [mul_zero]
    linear_combination (‖X x‖ ^ 2) * hcs
  rw [norm_smul, mul_pow, hn, hpol, Real.norm_eq_abs, sq_abs]
  field_simp
  ring

theorem tgrad_koranyiAngle_eq_zero_iff (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hL : ∀ y, IsLagrangianAt X y)
    (hφs : ContDiff ℝ ∞ φ) (hφ : ∀ y i, pd φ i y = ⟪J (X y), dX X y i⟫) (hR : 0 < R)
    (hK : ∀ y, (‖X y‖ ^ 2 / 2) ^ 2 + φ y ^ 2 = R ^ 4 / 4) (x : EI ι) :
    tgrad X (koranyiAngle X φ) x = 0 ↔ X x = 0 := by
  constructor
  · intro h
    rw [kl_J_X_formula hX hI hL hφs hφ hR hK x, h]
    simp
  · intro h
    rw [tgrad_koranyiAngle hX hI hL hφs hφ hR hK x, h]
    simp

/-- info: 'Whitney.koranyi_polar' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms koranyi_polar
/-- info: 'Whitney.contDiff_koranyiAngle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms contDiff_koranyiAngle
/-- info: 'Whitney.tgrad_koranyiAngle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms tgrad_koranyiAngle
/-- info: 'Whitney.norm_tgrad_koranyiAngle_sq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms norm_tgrad_koranyiAngle_sq
/-- info: 'Whitney.tgrad_koranyiAngle_eq_zero_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms tgrad_koranyiAngle_eq_zero_iff

end Whitney
