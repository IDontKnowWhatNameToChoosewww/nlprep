import Whitney.Immersion

/-!
# The scaling law

For `r > 0`: `g(rX) = r² g(X)`, `H(rX) = r⁻¹ H(X)`, `div(JH)(rX) = r⁻² div(JH)(X)`,
`J∇div(JH)(rX) = r⁻³ J∇div(JH)(X)` and `(rX)^⊥ = r X^⊥`. Hence if `X` is a self-shrinker with constant
`c`, then `rX` is one with constant `c/r⁴`.
-/

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

variable {k N : ℕ} {X : E k → Amb N} {r : ℝ}

theorem fderiv_smul_fun {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] (r : ℝ)
    (V : E k → F) (y : E k) : fderiv ℝ (fun y => r • V y) y = r • fderiv ℝ V y := by
  rw [show (fun y => r • V y) = r • V from rfl, fderiv_const_smul_field, Pi.smul_apply]

theorem dX_smul (r : ℝ) (X : E k → Amb N) (y : E k) (i : Fin k) :
    dX (fun y => r • X y) y i = r • dX X y i := by
  rw [dX, fderiv_smul_fun]
  rfl

theorem pd_smul (c : ℝ) (φ : E k → ℝ) (i : Fin k) (y : E k) :
    pd (fun y => c * φ y) i y = c * pd φ i y := by
  rw [pd, show (fun y => c * φ y) = fun y => c • φ y from rfl, fderiv_smul_fun]
  rfl

theorem metric_smul (r : ℝ) (X : E k → Amb N) (y : E k) :
    metric (fun y => r • X y) y = r ^ 2 • metric X y := by
  ext i j
  simp only [metric, Matrix.of_apply, dX_smul, real_inner_smul_left, real_inner_smul_right,
    Matrix.smul_apply, smul_eq_mul]
  ring

theorem inv_metric_smul (hr : r ≠ 0) (X : E k → Amb N) (y : E k) :
    (metric (fun y => r • X y) y)⁻¹ = (r ^ 2)⁻¹ • (metric X y)⁻¹ := by
  rw [metric_smul]
  by_cases h : IsUnit (metric X y).det
  · exact Matrix.inv_eq_left_inv (by rw [Matrix.smul_mul, Matrix.mul_smul,
      Matrix.nonsing_inv_mul _ h, smul_smul, inv_mul_cancel₀ (pow_ne_zero 2 hr), one_smul])
  · have h' : ¬IsUnit (r ^ 2 • metric X y).det := by
      rw [Matrix.det_smul, isUnit_iff_ne_zero, mul_ne_zero_iff, not_and_or]
      right
      rwa [isUnit_iff_ne_zero] at h
    rw [Matrix.nonsing_inv_apply_not_isUnit _ h', Matrix.nonsing_inv_apply_not_isUnit _ h, smul_zero]

theorem sqrt_det_metric_smul (hr : 0 < r) (X : E k → Amb N) (y : E k) :
    √(metric (fun y => r • X y) y).det = r ^ k * √(metric X y).det := by
  rw [metric_smul, Matrix.det_smul, Fintype.card_fin, Real.sqrt_mul (by positivity),
    ← pow_mul, mul_comm 2 k, pow_mul, Real.sqrt_sq (pow_nonneg hr.le k)]

theorem meanCurv_smul (hr : 0 < r) (x : E k) :
    meanCurv (fun y => r • X y) x = r⁻¹ • meanCurv X x := by
  have hfun : ∀ i, (fun y => √(metric (fun y => r • X y) y).det •
      ∑ j, (metric (fun y => r • X y) y)⁻¹ i j • dX (fun y => r • X y) y j) =
      fun y => (r ^ k * (r ^ 2)⁻¹ * r) • (√(metric X y).det • ∑ j, (metric X y)⁻¹ i j • dX X y j) :=
    fun i => by
      funext y
      rw [sqrt_det_metric_smul hr, inv_metric_smul hr.ne']
      simp only [dX_smul, Matrix.smul_apply, smul_eq_mul, Finset.smul_sum, smul_smul]
      refine Finset.sum_congr rfl fun j _ => ?_
      congr 1
      ring
  unfold meanCurv
  rw [Finset.sum_congr rfl fun i _ => congrArg (fun f => fderiv ℝ f x (e i)) (hfun i)]
  simp only [fderiv_smul_fun, ContinuousLinearMap.smul_apply]
  rw [← Finset.smul_sum, smul_smul, sqrt_det_metric_smul hr, smul_smul]
  congr 1
  have hk : r ^ k ≠ 0 := pow_ne_zero k hr.ne'
  by_cases hd : √(metric X x).det = 0
  · simp [hd]
  · field_simp

theorem tgrad_smul (hr : r ≠ 0) (φ : E k → ℝ) (y : E k) :
    tgrad (fun y => r • X y) φ y = r⁻¹ • tgrad X φ y := by
  simp only [tgrad, inv_metric_smul hr, dX_smul, Matrix.smul_apply, smul_eq_mul, Finset.smul_sum,
    smul_smul]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  congr 1
  field_simp

theorem tgrad_const_mul (c : ℝ) (φ : E k → ℝ) (y : E k) :
    tgrad X (fun y => c * φ y) y = c • tgrad X φ y := by
  simp only [tgrad, pd_smul, Finset.smul_sum, smul_smul]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  congr 1
  ring

theorem proj_smul_immersion (hr : r ≠ 0) (y : E k) (v : Amb N) :
    proj (fun y => r • X y) y v = proj X y v := by
  simp only [proj, inv_metric_smul hr, dX_smul, Matrix.smul_apply, smul_eq_mul,
    real_inner_smul_right, smul_smul]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  congr 1
  field_simp

theorem perp_smul_immersion (hr : r ≠ 0) (y : E k) :
    perp (fun y => r • X y) y (r • X y) = r • perp X y (X y) := by
  have hp : proj X y (r • X y) = r • proj X y (X y) := by
    simp only [proj, real_inner_smul_left, Finset.smul_sum, smul_smul]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    congr 1
    ring
  rw [perp, perp, proj_smul_immersion hr, hp, smul_sub]

theorem flowPot_smul (hr : 0 < r) :
    flowPot (fun y => r • X y) = fun y => (r ^ 2)⁻¹ * flowPot X y := by
  funext y
  have hJH : (fun z => J (meanCurv (fun y => r • X y) z)) = fun z => r⁻¹ • J (meanCurv X z) := by
    funext z
    rw [meanCurv_smul hr, map_smul]
  simp only [flowPot, tdiv, hJH, fderiv_smul_fun, inv_metric_smul hr.ne', dX_smul,
    ContinuousLinearMap.smul_apply, Matrix.smul_apply, smul_eq_mul, real_inner_smul_left,
    real_inner_smul_right, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  field_simp

theorem flowVel_smul (hr : 0 < r) (y : E k) :
    flowVel (fun y => r • X y) y = (r ^ 3)⁻¹ • flowVel X y := by
  rw [flowVel, flowVel, flowPot_smul hr, tgrad_smul hr.ne', tgrad_const_mul, smul_smul, map_smul]
  congr 1
  field_simp

/-- **Scaling law.** If `X` is a self-shrinker with constant `c` on `U`, then `rX` is one with
constant `c/r⁴`. -/
theorem IsShrinkerOn.smul {c : ℝ} {U : Set (E k)} (h : IsShrinkerOn X c U) (hr : 0 < r) :
    IsShrinkerOn (fun y => r • X y) (c / r ^ 4) U := by
  intro x hx
  rw [flowVel_smul hr, h x hx, perp_smul_immersion hr.ne', smul_smul, smul_smul]
  congr 1
  field_simp

end Whitney
