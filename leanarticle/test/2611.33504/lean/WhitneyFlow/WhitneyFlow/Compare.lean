import Whitney.MeanCurvTrace
import CWFlow.Scalar.Invariance

/-!
# The coordinate calculus of `Whitney` and the basis-free calculus of `CWFlow` agree

For `X : ℝ^ι → ℂ^ν` smooth and an immersion, with `L = DX(x)`:

* `perpOf_eq_perp`: `CWFlow.perpOf L v = Whitney.perp X x v`;
* `meanCurv_eq`: `CWFlow.meanCurv X = Whitney.meanCurv X`. `CWFlow` defines `H = tr_g (D²X)^⊥`, `Whitney`
  defines `H = (det g)^{-1/2} ∂ᵢ(√det g gⁱʲ ∂ⱼX)`; the identity is `Whitney.meanCurv_eq_trace_perp`;
* `flowPot_eq`, `flowVel_eq`: the potential `div(JH)` and the velocity `J∇div(JH)` agree.

The traces of `CWFlow` are taken in an unspecified basis of the domain (`Module.finBasis`); by
`CWFlow.sum_frame_eq` they can be computed in the frame `(eᵢ, dxᵢ)`, where `g⁻¹ dxᵢ = Σⱼ gⁱʲ eⱼ`.
-/

open Whitney Finset

open scoped ContDiff InnerProductSpace RealInnerProductSpace

noncomputable section

namespace WhitneyFlow

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] {X : EI ι → AmbI ν} {x : EI ι}

theorem sum_coord_smul_e' (v : EI ι) : ∑ i, v i • (e i : EI ι) = v := by
  conv_rhs => rw [← (EuclideanSpace.basisFun ι ℝ).sum_repr v]
  simp

theorem injective_fderiv (hI : IsImmersionAt X x) : Function.Injective (fderiv ℝ X x) := by
  rw [injective_iff_map_eq_zero]
  intro v hv
  have hsum : ∑ i, v i • dX X x i = 0 := by
    have h : fderiv ℝ X x (∑ i, v i • (e i : EI ι)) = 0 := by rw [sum_coord_smul_e']; exact hv
    have h' : ∑ i, v i • fderiv ℝ X x (e i) = 0 := by simpa only [map_sum, map_smul] using h
    exact h'
  have h := Fintype.linearIndependent_iff.1 hI _ hsum
  ext i
  simpa using h i

theorem lagrangian_fderiv (hL : IsLagrangianAt X x) (a b : EI ι) :
    ⟪J (fderiv ℝ X x a), fderiv ℝ X x b⟫ = 0 := by
  have hL' : ∀ i j, ⟪J (fderiv ℝ X x (e i)), fderiv ℝ X x (e j)⟫ = 0 := hL
  rw [← sum_coord_smul_e' a, ← sum_coord_smul_e' b]
  simp only [map_sum, map_smul, sum_inner, inner_sum, real_inner_smul_left, real_inner_smul_right,
    hL', mul_zero, Finset.sum_const_zero]

/-- `g⁻¹ dxᵢ = Σⱼ gⁱʲ eⱼ`. -/
theorem ginvOf_proj (hI : IsImmersionAt X x) (i : ι) :
    CWFlow.ginvOf (fderiv ℝ X x) (EuclideanSpace.proj i : EI ι →L[ℝ] ℝ) =
      ∑ j, (metric X x)⁻¹ i j • (e j : EI ι) := by
  have hL := injective_fderiv hI
  apply CWFlow.gOf_injective hL
  rw [CWFlow.gOf_ginvOf hL]
  refine ContinuousLinearMap.ext fun v => ?_
  have hk : ∀ k : ι, (EuclideanSpace.proj i : EI ι →L[ℝ] ℝ) (e k) =
      CWFlow.gOf (fderiv ℝ X x) (∑ j, (metric X x)⁻¹ i j • (e j : EI ι)) (e k) := fun k => by
    have h := inv_metric_mul hI i k
    rw [CWFlow.gOf_apply]
    simp only [map_sum, map_smul, sum_inner, real_inner_smul_left]
    have h2 : ∑ j, (metric X x)⁻¹ i j * ⟪fderiv ℝ X x (e j), fderiv ℝ X x (e k)⟫ =
        if i = k then 1 else 0 := h
    rw [h2]
    simp [eq_comm]
  have hv := sum_coord_smul_e' v
  calc (EuclideanSpace.proj i : EI ι →L[ℝ] ℝ) v
      = (EuclideanSpace.proj i : EI ι →L[ℝ] ℝ) (∑ k, v k • (e k : EI ι)) := by rw [hv]
    _ = ∑ k, v k • CWFlow.gOf (fderiv ℝ X x) (∑ j, (metric X x)⁻¹ i j • (e j : EI ι)) (e k) := by
        simp only [map_sum, map_smul, hk]
    _ = CWFlow.gOf (fderiv ℝ X x) (∑ j, (metric X x)⁻¹ i j • (e j : EI ι))
          (∑ k, v k • (e k : EI ι)) := by simp only [map_sum, map_smul]
    _ = _ := by rw [hv]

/-- `g⁻¹ ξ = Σᵢⱼ gⁱʲ ξ(eᵢ) eⱼ`. -/
theorem ginvOf_eq (hI : IsImmersionAt X x) (ξ : EI ι →L[ℝ] ℝ) :
    CWFlow.ginvOf (fderiv ℝ X x) ξ = ∑ i, ∑ j, ((metric X x)⁻¹ i j * ξ (e i)) • (e j : EI ι) := by
  have hξ : ξ = ∑ i, ξ (e i) • (EuclideanSpace.proj i : EI ι →L[ℝ] ℝ) := by
    refine ContinuousLinearMap.ext fun v => ?_
    conv_lhs => rw [← sum_coord_smul_e' v]
    simp only [map_sum, map_smul, ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply,
      PiLp.proj_apply, smul_eq_mul]
    exact Finset.sum_congr rfl fun i _ => mul_comm _ _
  conv_lhs => rw [hξ]
  simp only [map_sum, map_smul, ginvOf_proj hI, Finset.smul_sum, smul_smul]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by rw [mul_comm]

/-- The normal part. -/
theorem perpOf_eq_perp (hI : IsImmersionAt X x) (v : AmbI ν) :
    CWFlow.perpOf (fderiv ℝ X x) v = perp X x v := by
  rw [CWFlow.perpOf, ginvOf_eq hI]
  simp only [map_sum, map_smul, ContinuousLinearMap.comp_apply, innerSL_apply_apply, perp, proj]
  rfl

/-- A trace of `CWFlow`, in the frame `(eᵢ, dxᵢ)`. -/
theorem trOf_eq_sum {W : Type*} [AddCommGroup W] [Module ℝ W] (hI : IsImmersionAt X x)
    (B : EI ι →ₗ[ℝ] EI ι →ₗ[ℝ] W) :
    CWFlow.trOf (fderiv ℝ X x) (fun a c => B a c) =
      ∑ i, ∑ j, (metric X x)⁻¹ i j • B (e i) (e j) := by
  have h := CWFlow.sum_frame_eq (fun i : ι => (e i : EI ι))
    (fun i : ι => (EuclideanSpace.proj i : EI ι →L[ℝ] ℝ))
    (fun v => by simpa using sum_coord_smul_e' v) B
    (CWFlow.ginvOf (fderiv ℝ X x) : (EI ι →L[ℝ] ℝ) →ₗ[ℝ] EI ι)
  rw [CWFlow.trOf]
  refine h.symm.trans (Finset.sum_congr rfl fun i _ => ?_)
  have h2 : (CWFlow.ginvOf (fderiv ℝ X x) : (EI ι →L[ℝ] ℝ) →ₗ[ℝ] EI ι)
      (EuclideanSpace.proj i : EI ι →L[ℝ] ℝ) = ∑ j, (metric X x)⁻¹ i j • (e j : EI ι) :=
    ginvOf_proj hI i
  rw [h2, map_sum]
  exact Finset.sum_congr rfl fun j _ => by rw [map_smul]

theorem fderiv_dX (hX : ContDiff ℝ ∞ X) (x : EI ι) (i j : ι) :
    fderiv ℝ (fun y => dX X y j) x (e i) = fderiv ℝ (fderiv ℝ X) x (e i) (e j) := by
  have hd : DifferentiableAt ℝ (fderiv ℝ X) x :=
    (hX.fderiv_right (m := ∞) (by simp)).differentiable (by simp) x
  have h := (hd.hasFDerivAt.clm_apply (hasFDerivAt_const (e j : EI ι) x)).fderiv
  rw [show (fun y => dX X y j) = fun y => fderiv ℝ X y (e j) from rfl, h]
  simp

variable (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
include hX hI

/-- **The two mean curvatures agree.** -/
theorem meanCurv_eq (x : EI ι) : CWFlow.meanCurv X x = Whitney.meanCurv X x := by
  rw [meanCurv_eq_trace_perp hX hI x, CWFlow.meanCurv, CWFlow.HOf]
  have hB : ∀ a c, CWFlow.perpOf (fderiv ℝ X x) (fderiv ℝ (fderiv ℝ X) x a c) =
      ((fderiv ℝ (fderiv ℝ X) x : EI ι →L[ℝ] EI ι →L[ℝ] AmbI ν).toLinearMap₁₂.compr₂
        (CWFlow.perpLin (fderiv ℝ X x))) a c := fun a c => rfl
  simp only [hB]
  rw [trOf_eq_sum (hI x)]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [fderiv_dX hX, ← perpOf_eq_perp (hI x)]
  rfl

/-- **The two potentials `div(JH)` agree.** -/
theorem flowPot_eq (x : EI ι) :
    CWFlow.flowPot (J : AmbI ν →L[ℝ] AmbI ν) X x = Whitney.flowPot X x := by
  have hH : (fun z => (J : AmbI ν →L[ℝ] AmbI ν) (CWFlow.meanCurv X z)) =
      fun z => J (Whitney.meanCurv X z) := funext fun z => by rw [meanCurv_eq hX hI z]
  rw [CWFlow.flowPot, hH]
  have h := trOf_eq_sum (hI x) (LinearMap.mk₂ ℝ
    (fun a c : EI ι => ⟪fderiv ℝ (fun z => (J : AmbI ν →L[ℝ] AmbI ν) (Whitney.meanCurv X z)) x a,
      fderiv ℝ X x c⟫)
    (fun a a' c => by simp only [map_add, inner_add_left])
    (fun r a c => by simp only [map_smul, real_inner_smul_left, smul_eq_mul])
    (fun a c c' => by simp only [map_add, inner_add_right])
    (fun r a c => by simp only [map_smul, real_inner_smul_right, smul_eq_mul]))
  simp only [LinearMap.mk₂_apply] at h
  rw [h]
  rfl

/-- **The two velocities `J∇div(JH)` agree.** -/
theorem flowVel_eq (x : EI ι) :
    CWFlow.flowVel (J : AmbI ν →L[ℝ] AmbI ν) X x = Whitney.flowVel X x := by
  have hP : CWFlow.flowPot (J : AmbI ν →L[ℝ] AmbI ν) X = Whitney.flowPot X :=
    funext (flowPot_eq hX hI)
  rw [CWFlow.flowVel, hP, ginvOf_eq (hI x), Whitney.flowVel, tgrad]
  simp only [map_sum, map_smul]
  rfl

end WhitneyFlow
