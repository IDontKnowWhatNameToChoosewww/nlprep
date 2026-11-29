import Whitney.Smooth
import Mathlib.Topology.Instances.Matrix
import Mathlib.Analysis.Calculus.FDeriv.Symmetric

/-!
# The mean curvature is the trace of the normal Hessian: `Δ_g X = gⁱʲ (∂ᵢ∂ⱼX)^⊥`

Jacobi's formula `d det M = Σ adj(M)ⱼᵢ dMᵢⱼ` (`hasFDerivAt_det`), the derivative of `√det g`, and then
the normality of the divergence-form mean curvature (`meanCurv_normal`) and the identity
`meanCurv_eq_trace_perp`.
-/

open Real Finset
open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

section Jacobi

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- `det` as a continuous multilinear map of the rows. -/
def detCML : ContinuousMultilinearMap ℝ (fun _ : ι => ι → ℝ) ℝ :=
  { (Matrix.detRowAlternating : (ι → ℝ) [⋀^ι]→ₗ[ℝ] ℝ).toMultilinearMap with
    cont := (continuous_id.matrix_det : Continuous fun m : Matrix ι ι ℝ => m.det) }

theorem detCML_apply (m : ι → ι → ℝ) : detCML m = (Matrix.of m).det := rfl

theorem det_updateRow_expand (A : Matrix ι ι ℝ) (i : ι) (u : ι → ℝ) :
    (A.updateRow i u).det = ∑ j, u j * A.adjugate j i := by
  let L := (Matrix.detRowAlternating : (ι → ℝ) [⋀^ι]→ₗ[ℝ] ℝ).toMultilinearMap.toLinearMap A i
  have hL : ∀ w, (A.updateRow i w).det = L w := fun w => rfl
  have hu : u = ∑ j, u j • (Pi.single j 1 : ι → ℝ) := by
    ext k; simp [Finset.sum_apply, Pi.single_apply]
  calc (A.updateRow i u).det = L (∑ j, u j • (Pi.single j 1 : ι → ℝ)) := by rw [← hu]; rfl
    _ = ∑ j, u j * A.adjugate j i := by
      rw [map_sum]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [map_smul, ← hL, Matrix.adjugate_apply, smul_eq_mul]

/-- Jacobi's formula: `d det M = Σᵢⱼ adj(M)ⱼᵢ dMᵢⱼ`. -/
theorem hasFDerivAt_det {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    {M : F → Matrix ι ι ℝ} {M' : ι → ι → F →L[ℝ] ℝ} {x : F}
    (h : ∀ i j, HasFDerivAt (fun y => M y i j) (M' i j) x) :
    HasFDerivAt (fun y => (M y).det) (∑ i, ∑ j, (M x).adjugate j i • M' i j) x := by
  have hg : ∀ i, HasFDerivAt (fun y => (M y i : ι → ℝ)) (ContinuousLinearMap.pi (M' i)) x :=
    fun i => hasFDerivAt_pi.2 (h i)
  have key := HasFDerivAt.multilinear_comp (f := detCML (ι := ι)) hg
  have key' : HasFDerivAt (fun y => (M y).det) _ x := key
  refine key'.congr_fderiv ?_
  ext v
  simp only [_root_.sum_apply, _root_.smul_apply,
    ContinuousLinearMap.comp_apply, ContinuousMultilinearMap.toContinuousLinearMap_apply, smul_eq_mul]
  refine Finset.sum_congr rfl fun i _ => ?_
  have := det_updateRow_expand (M x) i fun j => M' i j v
  rw [Finset.sum_congr rfl fun j _ => mul_comm ..] at this
  rw [← this]
  rfl

end Jacobi

section Geometry

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] {X : EI ι → AmbI ν} {x : EI ι}

theorem differentiableAt_dX (hX : ContDiff ℝ ∞ X) (i : ι) (x : EI ι) :
    DifferentiableAt ℝ (fun y => dX X y i) x :=
  (contDiff_dX hX i).differentiable (by simp) x

theorem fderiv_dX_eq (hX : ContDiff ℝ ∞ X) (x : EI ι) (j : ι) (v : EI ι) :
    fderiv ℝ (fun y => dX X y j) x v = fderiv ℝ (fderiv ℝ X) x v (e j) := by
  have hD : Differentiable ℝ (fderiv ℝ X) :=
    (hX.fderiv_right (m := ∞) (by simp)).differentiable (by simp)
  have := ((hD x).hasFDerivAt.clm_apply (hasFDerivAt_const (e j) x)).fderiv
  simp only [dX]
  rw [this]
  simp

/-- Symmetry of second derivatives: `∂ₖ∂ᵢX = ∂ᵢ∂ₖX`. -/
theorem fderiv_dX_symm (hX : ContDiff ℝ ∞ X) (x : EI ι) (i k : ι) :
    fderiv ℝ (fun y => dX X y i) x (e k) = fderiv ℝ (fun y => dX X y k) x (e i) := by
  have hs : IsSymmSndFDerivAt ℝ X x :=
    (hX.contDiffAt (x := x) : ContDiffAt ℝ ∞ X x).isSymmSndFDerivAt (by rw [minSmoothness_of_isRCLikeNormedField]; exact WithTop.coe_le_coe.2 le_top)
  rw [fderiv_dX_eq hX, fderiv_dX_eq hX]
  exact (hs (e k) (e i)) ▸ rfl

theorem fderiv_metric_apply (hX : ContDiff ℝ ∞ X) (x : EI ι) (i j : ι) (v : EI ι) :
    fderiv ℝ (fun y => metric X y i j) x v =
      ⟪dX X x i, fderiv ℝ (fun y => dX X y j) x v⟫ +
        ⟪fderiv ℝ (fun y => dX X y i) x v, dX X x j⟫ :=
  fderiv_inner_apply ℝ (differentiableAt_dX hX i x) (differentiableAt_dX hX j x) v

theorem hasFDerivAt_det_metric (hX : ContDiff ℝ ∞ X) (x : EI ι) :
    HasFDerivAt (fun y => (metric X y).det)
      (∑ i, ∑ j, (metric X x).adjugate j i • fderiv ℝ (fun y => metric X y i j) x) x :=
  hasFDerivAt_det fun i j =>
    ((contDiff_metric_apply hX i j).differentiable (by simp) x).hasFDerivAt

theorem inv_metric_comm (x : EI ι) (i j : ι) : (metric X x)⁻¹ i j = (metric X x)⁻¹ j i := by
  have hs : Matrix.transpose (metric X x) = metric X x := by
    ext a b; simp [metric, real_inner_comm]
  have h := congrFun (congrFun (Matrix.transpose_nonsing_inv (metric X x)) i) j
  rw [hs] at h
  simpa [Matrix.transpose_apply] using h.symm

/-- Derivative of `√det g`: `d√G = ½ √G gⁱʲ dgᵢⱼ`. -/
theorem fderiv_sqrt_det_metric (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) (x : EI ι)
    (v : EI ι) :
    fderiv ℝ (fun y => √(metric X y).det) x v =
      (1 / 2) * √(metric X x).det * ∑ i, ∑ j, (metric X x)⁻¹ j i *
        fderiv ℝ (fun y => metric X y i j) x v := by
  have hpos := det_metric_pos hI x
  rw [((hasFDerivAt_det_metric hX x).sqrt hpos.ne').fderiv]
  have hadj : ∀ i j, (metric X x).adjugate j i = (metric X x).det * (metric X x)⁻¹ j i := by
    intro i j
    rw [Matrix.inv_def, Matrix.smul_apply, Ring.inverse_eq_inv', smul_eq_mul, ← mul_assoc,
      mul_inv_cancel₀ hpos.ne', one_mul]
  have hs : √(metric X x).det * √(metric X x).det = (metric X x).det :=
    Real.mul_self_sqrt hpos.le
  have hsp : 0 < √(metric X x).det := Real.sqrt_pos.2 hpos
  simp only [_root_.smul_apply, _root_.sum_apply, smul_eq_mul, hadj]
  have hS : ∑ i : ι, ∑ j : ι, ((metric X x).det * (metric X x)⁻¹ j i) *
      fderiv ℝ (fun y => metric X y i j) x v = (metric X x).det * ∑ i, ∑ j, (metric X x)⁻¹ j i *
      fderiv ℝ (fun y => metric X y i j) x v := by
    simp only [Finset.mul_sum, mul_assoc]
  rw [hS]
  generalize ∑ i, ∑ j, (metric X x)⁻¹ j i * fderiv ℝ (fun y => metric X y i j) x v = S
  generalize √(metric X x).det = s at *
  generalize (metric X x).det = G at *
  rw [← hs]
  field_simp

end Geometry


section Normal

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] {X : EI ι → AmbI ν} {x : EI ι}

/-- The vector field `hᵢ = √G gⁱʲ ∂ⱼX` whose divergence is the mean curvature. -/
def hvec (X : EI ι → AmbI ν) (i : ι) (y : EI ι) : AmbI ν :=
  √(metric X y).det • ∑ j, (metric X y)⁻¹ i j • dX X y j

theorem contDiff_hvec (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) (i : ι) :
    ContDiff ℝ ∞ (hvec X i) :=
  (contDiff_sqrt_det_metric hX hI).smul
    (ContDiff.sum fun j _ => (contDiff_inv_metric_apply hX hI i j).smul (contDiff_dX hX j))

theorem inner_hvec (hI : ∀ y, IsImmersionAt X y) (i k : ι) (y : EI ι) :
    ⟪hvec X i y, dX X y k⟫ = √(metric X y).det * if i = k then 1 else 0 := by
  have h := inv_metric_mul (hI y) i k
  have h2 : ∑ j, (metric X y)⁻¹ i j * ⟪dX X y j, dX X y k⟫ = if i = k then 1 else 0 := by
    rw [← h]; rfl
  rw [hvec, real_inner_smul_left, sum_inner, ← h2]
  congr 1
  exact Finset.sum_congr rfl fun j _ => by rw [real_inner_smul_left]

/-- Differentiating `⟪hᵢ, ∂ₖX⟫ = √G δᵢₖ` and summing over `i`. -/
theorem meanCurv_normal (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) (x : EI ι) (k : ι) :
    ⟪meanCurv X x, dX X x k⟫ = 0 := by
  have hs : DifferentiableAt ℝ (fun y => √(metric X y).det) x :=
    ((contDiff_sqrt_det_metric hX hI).differentiable (by simp)) x
  have hd : ∀ i, DifferentiableAt ℝ (hvec X i) x := fun i =>
    ((contDiff_hvec hX hI i).differentiable (by simp)) x
  -- derivative of each pairing
  have hpair : ∀ i, ⟪fderiv ℝ (hvec X i) x (e i), dX X x k⟫ =
      fderiv ℝ (fun y => √(metric X y).det) x (e i) * (if i = k then 1 else 0) -
        ⟪hvec X i x, fderiv ℝ (fun y => dX X y k) x (e i)⟫ := by
    intro i
    have h1 := fderiv_inner_apply ℝ (hd i) (differentiableAt_dX hX k x) (e i)
    have h2 : (fun y => ⟪hvec X i y, dX X y k⟫) =
        fun y => √(metric X y).det * (if i = k then 1 else 0) :=
      funext fun y => inner_hvec hI i k y
    rw [h2, fderiv_mul_const hs] at h1
    simp only [ContinuousLinearMap.smul_apply, smul_eq_mul] at h1
    linarith
  have hsum : ⟪∑ i, fderiv ℝ (hvec X i) x (e i), dX X x k⟫ = 0 := by
    rw [sum_inner]
    simp only [hpair, Finset.sum_sub_distrib, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq, Finset.sum_ite_eq',
      Finset.mem_univ, if_true]
    rw [fderiv_sqrt_det_metric hX hI x (e k)]
    -- remaining: ½ √G Σ gʲⁱ ∂ₖgᵢⱼ = Σᵢ ⟪hᵢ, ∂ᵢ∂ₖX⟫
    set s := √(metric X x).det
    set A : ι → ι → ℝ := fun i j => ⟪dX X x j, fderiv ℝ (fun y => dX X y i) x (e k)⟫ with hA
    have hL : ∑ i, ∑ j, (metric X x)⁻¹ j i * fderiv ℝ (fun y => metric X y i j) x (e k) =
        2 * ∑ i, ∑ j, (metric X x)⁻¹ i j * A i j := by
      simp only [fderiv_metric_apply hX x _ _ (e k), mul_add, Finset.sum_add_distrib]
      have e1 : ∑ i, ∑ j, (metric X x)⁻¹ j i *
          ⟪dX X x i, fderiv ℝ (fun y => dX X y j) x (e k)⟫ = ∑ i, ∑ j, (metric X x)⁻¹ i j * A i j := by
        rw [Finset.sum_comm]
      have e2 : ∑ i, ∑ j, (metric X x)⁻¹ j i *
          ⟪fderiv ℝ (fun y => dX X y i) x (e k), dX X x j⟫ = ∑ i, ∑ j, (metric X x)⁻¹ i j * A i j := by
        refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
        rw [inv_metric_comm x j i, real_inner_comm]
      rw [e1, e2]; ring
    have hR : ∑ i, ⟪hvec X i x, fderiv ℝ (fun y => dX X y k) x (e i)⟫ =
        s * ∑ i, ∑ j, (metric X x)⁻¹ i j * A i j := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [hvec, real_inner_smul_left, sum_inner, Finset.mul_sum, fderiv_dX_symm hX x k i]
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [real_inner_smul_left]
    rw [hL, hR]; ring
  have hmc : meanCurv X x = (√(metric X x).det)⁻¹ • ∑ i, fderiv ℝ (hvec X i) x (e i) := rfl
  rw [hmc, real_inner_smul_left, hsum, mul_zero]

end Normal


section Trace

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] {X : EI ι → AmbI ν} {x : EI ι}

theorem proj_add (v w : AmbI ν) : proj X x (v + w) = proj X x v + proj X x w := by
  simp only [proj, inner_add_left, mul_add, add_smul, Finset.sum_add_distrib]

theorem proj_smul (c : ℝ) (v : AmbI ν) : proj X x (c • v) = c • proj X x v := by
  simp only [proj, real_inner_smul_left, Finset.smul_sum, smul_smul]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  congr 1; ring

/-- `perp` as a linear map. -/
def perpL (X : EI ι → AmbI ν) (x : EI ι) : AmbI ν →ₗ[ℝ] AmbI ν where
  toFun := perp X x
  map_add' v w := by simp only [perp, proj_add]; abel
  map_smul' c v := by simp only [perp, proj_smul, smul_sub, RingHom.id_apply]

theorem perpL_apply (v : AmbI ν) : perpL X x v = perp X x v := rfl

/-- A vector in the span of the `∂ⱼX` orthogonal to all of them vanishes. -/
theorem eq_zero_of_mem_span_normal {u : AmbI ν}
    (hu : u ∈ Submodule.span ℝ (Set.range (dX X x))) (h : ∀ l, ⟪u, dX X x l⟫ = 0) : u = 0 := by
  obtain ⟨c, rfl⟩ := (Submodule.mem_span_range_iff_exists_fun ℝ).1 hu
  refine (inner_self_eq_zero (𝕜 := ℝ)).1 ?_
  rw [sum_inner]
  refine Finset.sum_eq_zero fun j _ => ?_
  rw [real_inner_smul_left, real_inner_comm, h j, mul_zero]

theorem sum_dX_mem (a : ι → ℝ) :
    ∑ j, a j • dX X x j ∈ Submodule.span ℝ (Set.range (dX X x)) :=
  Submodule.sum_mem _ fun j _ => Submodule.smul_mem _ _ (Submodule.subset_span ⟨j, rfl⟩)

theorem proj_mem_span (v : AmbI ν) : proj X x v ∈ Submodule.span ℝ (Set.range (dX X x)) :=
  Submodule.sum_mem _ fun i _ => sum_dX_mem _

/-- `perp` kills tangent vectors. -/
theorem perp_eq_zero_of_mem_span (hI : IsImmersionAt X x) {u : AmbI ν}
    (hu : u ∈ Submodule.span ℝ (Set.range (dX X x))) : perp X x u = 0 :=
  eq_zero_of_mem_span_normal (Submodule.sub_mem _ hu (proj_mem_span u)) fun l => by
    show ⟪u - proj X x u, dX X x l⟫ = 0
    rw [inner_sub_left, inner_proj_dX hI, sub_self]

/-- `perp` fixes normal vectors. -/
theorem perp_of_normal {v : AmbI ν} (h : ∀ k, ⟪v, dX X x k⟫ = 0) : perp X x v = v := by
  simp [perp, proj, h]

/-- The mean curvature is its tangential error plus `gⁱʲ ∂ᵢ∂ⱼX`. -/
theorem meanCurv_eq_add_tangent (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) (x : EI ι) :
    ∃ T ∈ Submodule.span ℝ (Set.range (dX X x)), meanCurv X x =
      ∑ i, ∑ j, (metric X x)⁻¹ i j • fderiv ℝ (fun y => dX X y j) x (e i) + T := by
  have hs0 : √(metric X x).det ≠ 0 := (Real.sqrt_pos.2 (det_metric_pos hI x)).ne'
  have hs : DifferentiableAt ℝ (fun y => √(metric X y).det) x :=
    ((contDiff_sqrt_det_metric hX hI).differentiable (by simp)) x
  have hg : ∀ i j, DifferentiableAt ℝ (fun y => (metric X y)⁻¹ i j) x := fun i j =>
    ((contDiff_inv_metric_apply hX hI i j).differentiable (by simp)) x
  have key : ∀ i, fderiv ℝ (hvec X i) x (e i) =
      √(metric X x).det • ∑ j, (metric X x)⁻¹ i j • fderiv ℝ (fun y => dX X y j) x (e i) +
      (√(metric X x).det • ∑ j, fderiv ℝ (fun y => (metric X y)⁻¹ i j) x (e i) • dX X x j +
        fderiv ℝ (fun y => √(metric X y).det) x (e i) •
          ∑ j, (metric X x)⁻¹ i j • dX X x j) := by
    intro i
    have hw := HasFDerivAt.fun_sum (u := Finset.univ)
      (fun j _ => (hg i j).hasFDerivAt.smul (differentiableAt_dX hX j x).hasFDerivAt)
    have hh : HasFDerivAt (hvec X i) _ x := hs.hasFDerivAt.smul hw
    rw [hh.fderiv]
    simp only [_root_.sum_apply, _root_.add_apply, _root_.smul_apply,
      ContinuousLinearMap.smulRight_apply, smul_add, Finset.smul_sum, Finset.sum_add_distrib]
    abel
  refine ⟨(√(metric X x).det)⁻¹ • ∑ i, (√(metric X x).det •
      ∑ j, fderiv ℝ (fun y => (metric X y)⁻¹ i j) x (e i) • dX X x j +
      fderiv ℝ (fun y => √(metric X y).det) x (e i) • ∑ j, (metric X x)⁻¹ i j • dX X x j), ?_, ?_⟩
  · refine Submodule.smul_mem _ _ (Submodule.sum_mem _ fun i _ => Submodule.add_mem _ ?_ ?_)
    · exact Submodule.smul_mem _ _ (sum_dX_mem _)
    · exact Submodule.smul_mem _ _ (sum_dX_mem _)
  · have hmc : meanCurv X x = (√(metric X x).det)⁻¹ • ∑ i, fderiv ℝ (hvec X i) x (e i) := rfl
    rw [hmc]
    simp only [key, Finset.sum_add_distrib, smul_add, ← Finset.smul_sum, smul_smul,
      inv_mul_cancel₀ hs0, one_smul]

/-- The divergence-form mean curvature is the trace of the normal Hessian: `Δ_g X = gⁱʲ (∂ᵢ∂ⱼX)^⊥`. -/
theorem meanCurv_eq_trace_perp (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y) (x : EI ι) :
    meanCurv X x =
      ∑ i, ∑ j, (metric X x)⁻¹ i j • perp X x (fderiv ℝ (fun y => dX X y j) x (e i)) := by
  obtain ⟨T, hT, hmc⟩ := meanCurv_eq_add_tangent hX hI x
  have hn : perp X x (meanCurv X x) = meanCurv X x := perp_of_normal (meanCurv_normal hX hI x)
  have hA : perp X x (∑ i, ∑ j, (metric X x)⁻¹ i j • fderiv ℝ (fun y => dX X y j) x (e i)) =
      ∑ i, ∑ j, (metric X x)⁻¹ i j • perp X x (fderiv ℝ (fun y => dX X y j) x (e i)) := by
    change perpL X x _ = _
    simp only [map_sum, map_smul]
    rfl
  calc meanCurv X x = perp X x (meanCurv X x) := hn.symm
    _ = _ := by
      rw [hmc]
      change perpL X x _ = _
      rw [map_add, perpL_apply, perpL_apply, perp_eq_zero_of_mem_span (hI x) hT, add_zero]
      exact hA

/-- The same with second derivatives written as `D²X(eᵢ, eⱼ)`. -/
theorem meanCurv_eq_trace_perp_hessian (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (x : EI ι) :
    meanCurv X x =
      ∑ i, ∑ j, (metric X x)⁻¹ i j • perp X x (fderiv ℝ (fderiv ℝ X) x (e i) (e j)) := by
  rw [meanCurv_eq_trace_perp hX hI x]
  simp only [fderiv_dX_eq hX]

end Trace

end Whitney
