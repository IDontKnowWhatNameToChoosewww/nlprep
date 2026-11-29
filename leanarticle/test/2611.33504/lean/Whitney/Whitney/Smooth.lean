import Whitney.Sphere

/-!
# Smoothness of the geometric quantities of an immersion

If `X : ℝᵏ → ℂᴺ` is smooth then `dX`, the metric, its determinant, mean curvature vector and the flow
potential are smooth (the latter ones where `X` is an immersion), and the Whitney sphere chart is smooth.
-/

open Real Finset
open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] {X : EI ι → AmbI ν}

/-- If all entries of a matrix-valued map are smooth, so is its determinant. -/
theorem contDiff_det_of_entries {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    {M : F → Matrix ι ι ℝ} (h : ∀ i j, ContDiff ℝ ∞ fun y => M y i j) :
    ContDiff ℝ ∞ fun y => (M y).det := by
  simp_rw [Matrix.det_apply]
  refine ContDiff.sum fun σ _ => ?_
  simp_rw [Units.smul_def, zsmul_eq_mul]
  exact contDiff_const.mul (contDiff_prod fun i _ => h _ _)

theorem contDiff_dX (hX : ContDiff ℝ ∞ X) (i : ι) : ContDiff ℝ ∞ fun y => dX X y i :=
  (hX.fderiv_right (by simp)).clm_apply contDiff_const

theorem contDiff_metric_apply (hX : ContDiff ℝ ∞ X) (i j : ι) :
    ContDiff ℝ ∞ fun y => metric X y i j :=
  (contDiff_dX hX i).inner ℝ (contDiff_dX hX j)

theorem contDiff_det_metric (hX : ContDiff ℝ ∞ X) : ContDiff ℝ ∞ fun y => (metric X y).det :=
  contDiff_det_of_entries (contDiff_metric_apply hX)

theorem det_metric_pos (hI : ∀ y, IsImmersionAt X y) (y : EI ι) : 0 < (metric X y).det :=
  (posDef_metric (hI y)).det_pos

theorem contDiff_sqrt_det_metric (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) :
    ContDiff ℝ ∞ fun y => √(metric X y).det :=
  (contDiff_det_metric hX).sqrt fun y => (det_metric_pos hI y).ne'

theorem contDiff_inv_metric_apply (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) (i j : ι) :
    ContDiff ℝ ∞ fun y => (metric X y)⁻¹ i j := by
  simp_rw [Matrix.inv_def, Matrix.smul_apply, Matrix.adjugate_apply, smul_eq_mul]
  have hd : ContDiff ℝ ∞ fun y => (metric X y).det := contDiff_det_metric hX
  have h1 : ContDiff ℝ ∞ fun y => Ring.inverse (metric X y).det := by
    simp_rw [Ring.inverse_eq_inv']
    exact hd.inv fun y => (det_metric_pos hI y).ne'
  refine h1.mul (contDiff_det_of_entries fun a b => ?_)
  by_cases hab : a = j
  · simp [Matrix.updateRow_apply, hab]
    exact contDiff_const
  · simp [Matrix.updateRow_apply, hab]
    exact contDiff_metric_apply hX a b

theorem contDiff_meanCurv (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) :
    ContDiff ℝ ∞ (meanCurv X) := by
  unfold meanCurv
  refine ContDiff.smul ((contDiff_sqrt_det_metric hX hI).inv fun y =>
    (Real.sqrt_pos.2 (det_metric_pos hI y)).ne') ?_
  refine ContDiff.sum fun i _ => ?_
  have hg : ContDiff ℝ ∞ fun y => √(metric X y).det • ∑ j, (metric X y)⁻¹ i j • dX X y j :=
    (contDiff_sqrt_det_metric hX hI).smul
      (ContDiff.sum fun j _ => (contDiff_inv_metric_apply hX hI i j).smul (contDiff_dX hX j))
  exact (hg.fderiv_right (by simp)).clm_apply contDiff_const

theorem contDiff_flowPot (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) :
    ContDiff ℝ ∞ (flowPot X) := by
  unfold flowPot tdiv
  have hV : ContDiff ℝ ∞ fun y => J (meanCurv X y) :=
    (J (ν := ν)).contDiff.comp (contDiff_meanCurv hX hI)
  refine ContDiff.sum fun i _ => ContDiff.sum fun j _ => ?_
  exact (contDiff_inv_metric_apply hX hI i j).mul
    (((hV.fderiv_right (by simp)).clm_apply contDiff_const).inner ℝ (contDiff_dX hX j))

theorem differentiable_meanCurv (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) :
    Differentiable ℝ (meanCurv X) :=
  (contDiff_meanCurv hX hI).differentiable (by simp)

theorem differentiable_flowPot (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) :
    Differentiable ℝ (flowPot X) :=
  (contDiff_flowPot hX hI).differentiable (by simp)

namespace Sphere

theorem contDiff_q : ContDiff ℝ ∞ q := by
  unfold q; fun_prop

theorem contDiff_A : ContDiff ℝ ∞ A := by
  have : ContDiff ℝ ∞ fun t : ℝ => (1 + t) / q t ^ 1 :=
    (contDiff_const.add contDiff_id).div (contDiff_q.pow 1) fun t => pow_ne_zero _ (q_ne t)
  exact this

theorem contDiff_B (σ : ℝ) : ContDiff ℝ ∞ (B σ) := by
  have : ContDiff ℝ ∞ fun t : ℝ => σ * (t - 1) / q t ^ 1 :=
    (contDiff_const.mul (contDiff_id.sub contDiff_const)).div (contDiff_q.pow 1)
      fun t => pow_ne_zero _ (q_ne t)
  exact this

theorem contDiff_rad (n : ℕ) (σ : ℝ) : ContDiff ℝ ∞ (rad (n := n) A (B σ)) := by
  have hn : ContDiff ℝ ∞ fun y : E n => ‖y‖ ^ 2 := contDiff_norm_sq ℝ
  unfold rad cv
  exact ((contDiff_A.comp hn).smul (incl (n := n)).contDiff).add
    ((((contDiff_B σ).comp hn).smul (J.contDiff.comp (incl (n := n)).contDiff)))

end Sphere

end Whitney
