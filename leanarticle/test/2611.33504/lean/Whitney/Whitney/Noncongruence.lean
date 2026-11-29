import Whitney.TorusNGeom
import Whitney.MeanCurvTrace
import Whitney.Scaling
import Whitney.Rigidity
import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# Noncongruence of the tori `F_{N;1,m}` (Chen–Warren, Theorem 2(ii))

Part A: the mean curvature vector is invariant under linear isometries of the target and under
reparametrization of the source. Part B: pairwise noncongruence statements.
-/

set_option autoImplicit false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

/-! ### Part A1: linear isometries -/

section Isometry

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν]

theorem nc_comp_eq (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (X : EI ι → AmbI ν) :
    (fun y => U (X y)) = (U.toLinearIsometryEquiv rfl) ∘ X := by
  funext y; simp

theorem nc_dX_comp (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (X : EI ι → AmbI ν) (y : EI ι) (j : ι) :
    dX (fun y => U (X y)) y j = U (dX X y j) := by
  rw [dX, nc_comp_eq, LinearIsometryEquiv.comp_fderiv]
  simp [dX]

theorem nc_metric_comp (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (X : EI ι → AmbI ν) (y : EI ι) :
    metric (fun y => U (X y)) y = metric X y := by
  ext i j
  simp [metric, nc_dX_comp, LinearIsometry.inner_map_map]

/-- `H(U ∘ X) = U H(X)` for a linear isometry `U`. -/
theorem meanCurv_comp_linearIsometry (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (X : EI ι → AmbI ν)
    (hX : ∀ y, DifferentiableAt ℝ X y) (x : EI ι) :
    meanCurv (fun y => U (X y)) x = U (meanCurv X x) := by
  have hf : ∀ i, (fun y => √(metric (fun y => U (X y)) y).det •
      ∑ j, (metric (fun y => U (X y)) y)⁻¹ i j • dX (fun y => U (X y)) y j) =
      (U.toLinearIsometryEquiv rfl) ∘ (fun y => √(metric X y).det •
      ∑ j, (metric X y)⁻¹ i j • dX X y j) := by
    intro i; funext y
    simp [nc_metric_comp, nc_dX_comp, map_sum]
  unfold meanCurv
  rw [Finset.sum_congr rfl fun i _ => congrArg (fun f => fderiv ℝ f x (e i)) (hf i)]
  simp only [LinearIsometryEquiv.comp_fderiv, ContinuousLinearMap.comp_apply, nc_metric_comp]
  simp [map_sum]

end Isometry

/-! ### Part A2: linear algebra of a change of basis -/

section LinAlg

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

theorem nc_vec_expand (v : EI ι) : v = ∑ k, v k • e k := by
  ext m
  simp [Finset.sum_apply, Pi.single_apply]

theorem nc_mat (a g : Matrix ι ι ℝ) (ha : IsUnit a.det) (hg : IsUnit g.det) :
    a * (aᵀ * g * a)⁻¹ * aᵀ = g⁻¹ := by
  have hat : IsUnit aᵀ.det := by rwa [Matrix.det_transpose]
  have h : (aᵀ * g * a)⁻¹ = a⁻¹ * (g⁻¹ * aᵀ⁻¹) := by
    rw [Matrix.mul_inv_rev, Matrix.mul_inv_rev]
  rw [h, Matrix.mul_nonsing_inv_cancel_left _ _ ha, Matrix.nonsing_inv_mul_cancel_right _ _ hat]

/-- The matrix `aₖᵢ = (A eᵢ)ₖ` of a linear map. -/
def nc_mat_of (A : EI ι →ₗ[ℝ] EI ι) : Matrix ι ι ℝ := Matrix.of fun k i => A (e i) k

theorem nc_apply_e (A : EI ι →ₗ[ℝ] EI ι) (i : ι) : A (e i) = ∑ k, nc_mat_of A k i • e k :=
  nc_vec_expand _

theorem nc_trace_change {V : Type*} [AddCommGroup V] [Module ℝ V]
    (B : EI ι →ₗ[ℝ] EI ι →ₗ[ℝ] V) (A : EI ι →ₗ[ℝ] EI ι) (g : Matrix ι ι ℝ)
    (hA : IsUnit (nc_mat_of A).det) (hg : IsUnit g.det) :
    ∑ i, ∑ j, ((nc_mat_of A)ᵀ * g * nc_mat_of A)⁻¹ i j • B (A (e i)) (A (e j)) =
      ∑ k, ∑ l, g⁻¹ k l • B (e k) (e l) := by
  set a := nc_mat_of A with ha
  set G := (aᵀ * g * a)⁻¹ with hG
  have key : a * G * aᵀ = g⁻¹ := nc_mat a g hA hg
  have h1 : ∀ i j, B (A (e i)) (A (e j)) = ∑ k, ∑ l, (a k i * a l j) • B (e k) (e l) := by
    intro i j
    rw [nc_apply_e A i, nc_apply_e A j]
    simp only [map_sum, map_smul, LinearMap.sum_apply, LinearMap.smul_apply, Finset.smul_sum,
      smul_smul]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => ?_
    rw [mul_comm]
  simp only [h1, Finset.smul_sum, smul_smul]
  have h2 : ∀ k l, ∑ i, ∑ j, G i j * (a k i * a l j) = g⁻¹ k l := by
    intro k l
    rw [← key]
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_mul]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    refine Finset.sum_congr rfl fun j _ => ?_
    ring
  have h3 : ∑ k, ∑ l, g⁻¹ k l • B (e k) (e l) =
      ∑ k, ∑ l, ∑ i, ∑ j, (G i j * (a k i * a l j)) • B (e k) (e l) := by
    refine Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => ?_
    rw [← h2 k l, Finset.sum_smul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_smul]
  rw [h3]
  calc _ = ∑ i, ∑ k, ∑ j, ∑ l, (G i j * (a k i * a l j)) • B (e k) (e l) :=
        Finset.sum_congr rfl fun i _ => Finset.sum_comm
    _ = ∑ k, ∑ i, ∑ j, ∑ l, (G i j * (a k i * a l j)) • B (e k) (e l) := Finset.sum_comm
    _ = ∑ k, ∑ i, ∑ l, ∑ j, (G i j * (a k i * a l j)) • B (e k) (e l) :=
        Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun i _ => Finset.sum_comm
    _ = _ := Finset.sum_congr rfl fun k _ => Finset.sum_comm

theorem nc_apply_toLp (A : EI ι →ₗ[ℝ] EI ι) (c : ι → ℝ) :
    A (WithLp.toLp 2 c) = WithLp.toLp 2 ((nc_mat_of A).mulVec c) := by
  have h : (WithLp.toLp 2 c : EI ι) = ∑ i, c i • e i := by
    ext m; simp [Finset.sum_apply, Pi.single_apply]
  rw [h]
  simp only [map_sum, map_smul]
  ext m
  simp [Finset.sum_apply, Matrix.mulVec, dotProduct, nc_mat_of, mul_comm]

theorem nc_isUnit_det_mat_of (A : EI ι →ₗ[ℝ] EI ι) (hA : Function.Injective A) :
    IsUnit (nc_mat_of A).det := by
  rw [← Matrix.isUnit_iff_isUnit_det, ← Matrix.mulVec_injective_iff_isUnit]
  intro c d hcd
  have h : A (WithLp.toLp 2 c) = A (WithLp.toLp 2 d) := by
    rw [nc_apply_toLp, nc_apply_toLp, hcd]
  have := hA h
  simpa using this

end LinAlg

/-! ### Part A3: reparametrization -/

section Reparam

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν]
  {X : EI ι → AmbI ν} {ψ : EI ι → EI ι}

theorem nc_diff_fderiv {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] {f : EI ι → F}
    (hX : ContDiff ℝ ∞ f) : Differentiable ℝ (fderiv ℝ f) :=
  (hX.fderiv_right (m := ∞) (by simp)).differentiable (by simp)

theorem nc_fderiv_comp (hX : ContDiff ℝ ∞ X) (hψ : ContDiff ℝ ∞ ψ) (y : EI ι) :
    fderiv ℝ (X ∘ ψ) y = (fderiv ℝ X (ψ y)).comp (fderiv ℝ ψ y) :=
  fderiv_comp y ((hX.differentiable (by simp)) (ψ y)) ((hψ.differentiable (by simp)) y)

theorem nc_dX_comp_reparam (hX : ContDiff ℝ ∞ X) (hψ : ContDiff ℝ ∞ ψ) (y : EI ι) (j : ι) :
    dX (X ∘ ψ) y j = fderiv ℝ X (ψ y) (fderiv ℝ ψ y (e j)) := by
  rw [dX, nc_fderiv_comp hX hψ]; rfl

/-- `D²(X∘ψ)(u, v) = D²X(Dψ u, Dψ v) + DX(D²ψ(u, v))`. -/
theorem nc_hessian_comp (hX : ContDiff ℝ ∞ X) (hψ : ContDiff ℝ ∞ ψ) (y u v : EI ι) :
    fderiv ℝ (fderiv ℝ (X ∘ ψ)) y u v =
      fderiv ℝ (fderiv ℝ X) (ψ y) (fderiv ℝ ψ y u) (fderiv ℝ ψ y v) +
        fderiv ℝ X (ψ y) (fderiv ℝ (fderiv ℝ ψ) y u v) := by
  have hψd : Differentiable ℝ ψ := hψ.differentiable (by simp)
  have h1 : HasFDerivAt (fun y => fderiv ℝ X (ψ y))
      ((fderiv ℝ (fderiv ℝ X) (ψ y)).comp (fderiv ℝ ψ y)) y :=
    ((nc_diff_fderiv hX (ψ y)).hasFDerivAt).comp y (hψd y).hasFDerivAt
  have h2 : HasFDerivAt (fderiv ℝ ψ) (fderiv ℝ (fderiv ℝ ψ) y) y :=
    ((nc_diff_fderiv hψ) y).hasFDerivAt
  have h3 := h1.clm_comp h2
  have h4 : fderiv ℝ (X ∘ ψ) = fun y => (fderiv ℝ X (ψ y)).comp (fderiv ℝ ψ y) :=
    funext (nc_fderiv_comp hX hψ)
  rw [h4, h3.fderiv]
  simp
  abel

theorem nc_dX_expand (hX : ContDiff ℝ ∞ X) (hψ : ContDiff ℝ ∞ ψ) (y : EI ι) (i : ι) :
    dX (X ∘ ψ) y i = ∑ k, nc_mat_of (fderiv ℝ ψ y : EI ι →ₗ[ℝ] EI ι) k i • dX X (ψ y) k := by
  rw [nc_dX_comp_reparam hX hψ]
  have := nc_apply_e (fderiv ℝ ψ y : EI ι →ₗ[ℝ] EI ι) i
  change fderiv ℝ X (ψ y) ((fderiv ℝ ψ y : EI ι →ₗ[ℝ] EI ι) (e i)) = _
  rw [this, map_sum]
  simp only [map_smul]
  rfl

theorem nc_metric_reparam (hX : ContDiff ℝ ∞ X) (hψ : ContDiff ℝ ∞ ψ) (y : EI ι) :
    metric (X ∘ ψ) y = (nc_mat_of (fderiv ℝ ψ y : EI ι →ₗ[ℝ] EI ι))ᵀ * metric X (ψ y) *
      nc_mat_of (fderiv ℝ ψ y : EI ι →ₗ[ℝ] EI ι) := by
  set a := nc_mat_of (fderiv ℝ ψ y : EI ι →ₗ[ℝ] EI ι)
  ext i j
  simp only [metric, Matrix.of_apply, nc_dX_expand hX hψ, sum_inner, inner_sum,
    real_inner_smul_left, real_inner_smul_right, Matrix.mul_apply, Matrix.transpose_apply,
    Finset.sum_mul]
  refine Finset.sum_congr rfl fun l _ => Finset.sum_congr rfl fun k _ => ?_
  ring

theorem nc_fderiv_injective {p : EI ι} (hI : IsImmersionAt X p) : Function.Injective (fderiv ℝ X p) := by
  rw [injective_iff_map_eq_zero]
  intro v hv
  have h : fderiv ℝ X p v = ∑ k, v k • dX X p k := by
    conv_lhs => rw [nc_vec_expand v]
    simp [map_sum, dX]
  rw [h] at hv
  have := Fintype.linearIndependent_iff.1 hI (fun k => v k) hv
  ext m
  simpa using this m

theorem nc_isImmersion_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) (y : EI ι) :
    IsImmersionAt (X ∘ ψ) y := by
  rw [IsImmersionAt, Fintype.linearIndependent_iff]
  intro c hc
  have h : ∑ j, c j • dX (X ∘ ψ) y j =
      fderiv ℝ X (ψ y) (fderiv ℝ ψ y (WithLp.toLp 2 c)) := by
    have : (WithLp.toLp 2 c : EI ι) = ∑ i, c i • e i := by
      ext m; simp [Finset.sum_apply, Pi.single_apply]
    rw [this]
    simp [map_sum, nc_dX_comp_reparam hX hψ]
  rw [h] at hc
  have h1 := (hψi y).1 (nc_fderiv_injective (hI (ψ y)) (hc.trans (map_zero _).symm) |>.trans
    (map_zero (fderiv ℝ ψ y)).symm)
  intro j
  simpa using congrArg (fun w : EI ι => w j) h1

/-- The bilinear map `(s, t) ↦ ⟨v, L s⟩ L t`, of which the projection is the contraction with `g⁻¹`. -/
def nc_projB (L : EI ι →L[ℝ] AmbI ν) (v : AmbI ν) : EI ι →ₗ[ℝ] EI ι →ₗ[ℝ] AmbI ν :=
  LinearMap.mk₂ ℝ (fun s t => ⟪v, L s⟫ • L t)
    (fun m1 m2 n => by simp [inner_add_right, add_smul])
    (fun c m n => by simp [real_inner_smul_right, smul_smul])
    (fun m n1 n2 => by simp [smul_add])
    (fun c m n => by simp [smul_comm c])

/-- The bilinear map `(s, t) ↦ P (Hs s t)`. -/
def nc_hessB (Hs : EI ι →L[ℝ] EI ι →L[ℝ] AmbI ν) (P : AmbI ν →ₗ[ℝ] AmbI ν) :
    EI ι →ₗ[ℝ] EI ι →ₗ[ℝ] AmbI ν :=
  LinearMap.mk₂ ℝ (fun s t => P (Hs s t))
    (fun m1 m2 n => by simp)
    (fun c m n => by simp)
    (fun m n1 n2 => by simp)
    (fun c m n => by simp)

theorem nc_proj_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) (y : EI ι) (v : AmbI ν) :
    proj (X ∘ ψ) y v = proj X (ψ y) v := by
  have hA := nc_isUnit_det_mat_of (fderiv ℝ ψ y : EI ι →ₗ[ℝ] EI ι) (hψi y).1
  have hg := isUnit_det_metric (hI (ψ y))
  have h := nc_trace_change (nc_projB (fderiv ℝ X (ψ y)) v) (fderiv ℝ ψ y : EI ι →ₗ[ℝ] EI ι)
    (metric X (ψ y)) hA hg
  simp only [nc_projB, LinearMap.mk₂_apply] at h
  unfold proj
  rw [nc_metric_reparam hX hψ]
  simp only [nc_dX_comp_reparam hX hψ]
  simp only [smul_smul] at h
  exact h

theorem nc_perp_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) (y : EI ι) (v : AmbI ν) :
    perp (X ∘ ψ) y v = perp X (ψ y) v := by
  simp only [perp, nc_proj_reparam hX hI hψ hψi]

/-- `H(X ∘ ψ) = H(X) ∘ ψ` for a smooth map `ψ` with invertible derivative everywhere. -/
theorem meanCurv_comp_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) (x : EI ι) :
    meanCurv (X ∘ ψ) x = meanCurv X (ψ x) := by
  have hY : ContDiff ℝ ∞ (X ∘ ψ) := hX.comp hψ
  have hIY := nc_isImmersion_reparam hX hI hψ hψi
  have hA := nc_isUnit_det_mat_of (fderiv ℝ ψ x : EI ι →ₗ[ℝ] EI ι) (hψi x).1
  have hg := isUnit_det_metric (hI (ψ x))
  rw [meanCurv_eq_trace_perp_hessian hY hIY, meanCurv_eq_trace_perp_hessian hX hI,
    nc_metric_reparam hX hψ]
  have hT : ∀ u : EI ι, perp X (ψ x) (fderiv ℝ X (ψ x) u) = 0 := fun u => by
    refine perp_eq_zero_of_mem_span (hI (ψ x)) ?_
    have : fderiv ℝ X (ψ x) u = ∑ k, u k • dX X (ψ x) k := by
      conv_lhs => rw [nc_vec_expand u]
      simp [map_sum, dX]
    rw [this]
    exact sum_dX_mem _
  have h := nc_trace_change (nc_hessB (fderiv ℝ (fderiv ℝ X) (ψ x)) (perpL X (ψ x)))
    (fderiv ℝ ψ x : EI ι →ₗ[ℝ] EI ι) (metric X (ψ x)) hA hg
  simp only [nc_hessB, LinearMap.mk₂_apply, perpL_apply] at h
  rw [← h]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [nc_perp_reparam hX hI hψ hψi, nc_hessian_comp hX hψ]
  have : perp X (ψ x) (fderiv ℝ X (ψ x) (fderiv ℝ (fderiv ℝ ψ) x (e i) (e j))) = 0 := hT _
  have hadd : ∀ a b : AmbI ν, perp X (ψ x) (a + b) = perp X (ψ x) a + perp X (ψ x) b :=
    fun a b => (perpL X (ψ x)).map_add a b
  rw [hadd, this, add_zero]
  rfl

end Reparam

/-! ### Part B0: smoothness of `torusN` -/

section Smooth

open TorusN

theorem nc_contDiff_zN {N : ℕ} (hN : 0 < N) : ContDiff ℝ ∞ (zN N) := by
  have hE : ContDiff ℝ ∞ (fun σ : ℝ => Complex.exp ((σ : ℂ) * Complex.I)) :=
    Complex.contDiff_exp.comp (Complex.ofRealCLM.contDiff.mul contDiff_const)
  have hu : ContDiff ℝ ∞ (fun σ : ℝ => ((√((N : ℝ) + 1) : ℝ) : ℂ) +
      ((√(N : ℝ) : ℝ) : ℂ) * Complex.exp ((σ : ℂ) * Complex.I)) :=
    contDiff_const.add (contDiff_const.mul hE)
  have hw : ContDiff ℝ ∞ (fun σ : ℝ => ((√(N : ℝ) : ℝ) : ℂ) +
      ((√((N : ℝ) + 1) : ℝ) : ℂ) * Complex.exp ((σ : ℂ) * Complex.I)) :=
    contDiff_const.add (contDiff_const.mul hE)
  have := (hu.pow (N + 1)).mul ((hw.pow N).inv fun σ => pow_ne_zero _ (tn_w_ne hN σ))
  have e : zN N = fun σ => (tn_u N σ) ^ (N + 1) * ((tn_w N σ) ^ N)⁻¹ :=
    funext fun σ => div_eq_mul_inv _ _
  rw [e]
  exact this

theorem nc_contDiff_psi (m₁ m₂ : ℝ) : ContDiff ℝ ∞ (Torus.psi m₁ m₂) := by
  unfold Torus.psi cv
  fun_prop

theorem nc_contDiff_torusN {N : ℕ} (hN : 0 < N) (m₁ m₂ : ℝ) : ContDiff ℝ ∞ (torusN N m₁ m₂) := by
  have h0 : ContDiff ℝ ∞ (fun y : E 2 => y 0) := (EuclideanSpace.proj (0 : Fin 2) : E 2 →L[ℝ] ℝ).contDiff
  have h1 : ContDiff ℝ ∞ (fun y : E 2 => y 1) := (EuclideanSpace.proj (1 : Fin 2) : E 2 →L[ℝ] ℝ).contDiff
  have hz : ContDiff ℝ ∞ (fun y : E 2 => zN N (y 0)) := (nc_contDiff_zN hN).comp h0
  have ha : ContDiff ℝ ∞ (fun y : E 2 => (zN N (y 0)).re) := Complex.reCLM.contDiff.comp hz
  have hb : ContDiff ℝ ∞ (fun y : E 2 => (zN N (y 0)).im) := Complex.imCLM.contDiff.comp hz
  have hp : ContDiff ℝ ∞ (fun y : E 2 => Torus.psi m₁ m₂ (y 1)) := (nc_contDiff_psi m₁ m₂).comp h1
  have hJ : ContDiff ℝ ∞ (fun y : E 2 => J (Torus.psi m₁ m₂ (y 1))) := (J (ν := Fin 2)).contDiff.comp hp
  unfold torusN prof cv
  exact (ha.smul hp).add (hb.smul hJ)

end Smooth

/-! ### Part B1: tori with different `N` -/

section DiffN

open TorusN

theorem nc_St (N : ℕ) : (√((N : ℝ) + 1) + √(N : ℝ)) * (√((N : ℝ) + 1) - √(N : ℝ)) = 1 := by
  linear_combination tn_r_sq N - tn_n_sq N

theorem nc_S_lt {N N' : ℕ} (h : N < N') :
    √((N : ℝ) + 1) + √(N : ℝ) < √((N' : ℝ) + 1) + √(N' : ℝ) := by
  have h' : (N : ℝ) < N' := by exact_mod_cast h
  exact add_lt_add (Real.sqrt_lt_sqrt (by positivity) (by linarith))
    (Real.sqrt_lt_sqrt (by positivity) h')

/-- Tori with different `N` are not related by linear isometries, dilations and reparametrizations
(the radius ratio `(√(N+1)+√N)²` is invariant and injective in `N`). -/
theorem torusN_not_similar {N N' : ℕ} (hN : 0 < N) (hN' : 0 < N') (hNN : N ≠ N') {m₁ m₂ m₁' m₂' : ℝ}
    (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (hm₁' : 0 < m₁') (hm₂' : 0 < m₂') :
    ¬ ∃ (r : ℝ) (U : Amb 2 →ₗᵢ[ℝ] Amb 2) (ψ : E 2 → E 2), 0 < r ∧ Function.Surjective ψ ∧
      ∀ y, torusN N m₁ m₂ (ψ y) = r • U (torusN N' m₁' m₂' y) := by
  rintro ⟨r, U, ψ, hr, hs, h⟩
  have hn : ∀ y, ‖torusN N m₁ m₂ (ψ y)‖ = r * ‖torusN N' m₁' m₂' y‖ := fun y => by
    rw [h y, norm_smul, LinearIsometry.norm_map, Real.norm_of_nonneg hr.le]
  obtain ⟨y0, hy0⟩ := hs (pt 0 0)
  obtain ⟨y1, hy1⟩ := hs (pt π 0)
  have a1 := hn y0
  rw [hy0, norm_torusN_of_zero hN hm₁ hm₂ _ (pt_zero 0 0)] at a1
  have a2 := hn (pt 0 0)
  rw [norm_torusN_of_zero hN' hm₁' hm₂' _ (pt_zero 0 0)] at a2
  have a3 := hn y1
  rw [hy1, norm_torusN_of_pi hN hm₁ hm₂ _ (pt_zero π 0)] at a3
  have a4 := hn (pt π 0)
  rw [norm_torusN_of_pi hN' hm₁' hm₂' _ (pt_zero π 0)] at a4
  have b1 := norm_torusN_le hN' hm₁' hm₂' y0
  have b2 := norm_torusN_le hN hm₁ hm₂ (ψ (pt 0 0))
  have b3 := le_norm_torusN hN' hm₁' hm₂' y1
  have b4 := le_norm_torusN hN hm₁ hm₂ (ψ (pt π 0))
  have c1 : √((N : ℝ) + 1) + √(N : ℝ) = r * (√((N' : ℝ) + 1) + √(N' : ℝ)) := by
    refine le_antisymm ?_ ?_
    · rw [a1]; exact mul_le_mul_of_nonneg_left b1 hr.le
    · rw [← a2]; exact b2
  have c2 : √((N : ℝ) + 1) - √(N : ℝ) = r * (√((N' : ℝ) + 1) - √(N' : ℝ)) := by
    refine le_antisymm ?_ ?_
    · rw [← a4]; exact b4
    · rw [a3]; exact mul_le_mul_of_nonneg_left b3 hr.le
  have e1 := nc_St N
  have e2 := nc_St N'
  have hSp : 0 < √((N : ℝ) + 1) + √(N : ℝ) := by positivity
  have hSp' : 0 < √((N' : ℝ) + 1) + √(N' : ℝ) := by positivity
  have hlt := @nc_S_lt N N'
  have hlt' := @nc_S_lt N' N
  set S := √((N : ℝ) + 1) + √(N : ℝ) with hS
  set T := √((N : ℝ) + 1) - √(N : ℝ) with hT
  set S' := √((N' : ℝ) + 1) + √(N' : ℝ) with hS'
  set T' := √((N' : ℝ) + 1) - √(N' : ℝ) with hT'
  have h3 : S * T' = T * S' := by rw [c1, c2]; ring
  have h4 : (S - S') * (S + S') = 0 := by
    linear_combination (-S ^ 2) * e2 + (S * S') * h3 + S' ^ 2 * e1
  rcases mul_eq_zero.1 h4 with h5 | h5
  · rcases lt_or_gt_of_ne hNN with h6 | h6
    · linarith [hlt h6]
    · linarith [hlt' h6]
  · linarith

end DiffN

/-! ### Part B2: unequal weights -/

section Weights

open TorusN

theorem nc_H_rel {N N' : ℕ} (hN : 0 < N) (hN' : 0 < N') {m₁ m₂ m₁' m₂' : ℝ}
    (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) {r : ℝ} (hr : 0 < r) (U : Amb 2 →ₗᵢ[ℝ] Amb 2)
    {ψ : E 2 → E 2} (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y))
    (h : ∀ y, torusN N m₁ m₂ (ψ y) = r • U (torusN N' m₁' m₂' y)) (y : E 2) :
    meanCurv (torusN N m₁ m₂) (ψ y) = r⁻¹ • U (meanCurv (torusN N' m₁' m₂') y) := by
  rw [← meanCurv_comp_reparam (nc_contDiff_torusN hN m₁ m₂)
    (fun x => ((torusN_self_shrinker hN hm₁ hm₂).1 x).1) hψ hψi y]
  have : (torusN N m₁ m₂ ∘ ψ) = fun y => r • U (torusN N' m₁' m₂' y) := funext h
  rw [this, meanCurv_smul (X := fun y => U (torusN N' m₁' m₂' y)) hr,
    meanCurv_comp_linearIsometry U _
      (fun y => ((nc_contDiff_torusN hN' m₁' m₂').differentiable (by simp)) y)]

theorem nc_exists_max {f : ℝ → ℝ} (hc : Continuous f) (hp : Function.Periodic f (2 * π)) :
    ∃ σ, ∀ τ, f τ ≤ f σ := by
  obtain ⟨σ, -, hσ⟩ := isCompact_Icc.exists_isMaxOn
    (Set.nonempty_Icc.2 (by positivity : (0 : ℝ) ≤ 2 * π)) hc.continuousOn
  refine ⟨σ, fun τ => ?_⟩
  obtain ⟨y, hy, hτ⟩ := hp.exists_mem_Ico₀ (by positivity) τ
  rw [hτ]
  exact hσ (Set.Ico_subset_Icc_self hy)

theorem nc_H_ne {N : ℕ} (hN : 0 < N) {m : ℝ} (hm : 0 < m) (hm1 : m ≠ 1) (x : E 2) :
    meanCurv (torusN N 1 m) x ≠ 0 := by
  intro h0
  have h1 := norm_meanCurv_torusN_sq hN one_pos hm x
  rw [h0, norm_zero] at h1
  have hD := tn_D_pos hN (x 0)
  have hP := tn_P_pos hN
  have h2 : 0 ≤ (2 * DN N (x 0) - (2 * N + 1)) ^ 2 / (PN N ^ 2 * DN N (x 0)) := by positivity
  have h3 : 0 < (1 - m) ^ 2 / (1 * m * DN N (x 0)) := by
    have : (1 - m) ≠ 0 := sub_ne_zero.2 (Ne.symm hm1)
    positivity
  rw [zero_pow (by norm_num)] at h1
  linarith

/-- An unequal-weight torus is not similar to the equal-weight torus with the same `N`
(`H` vanishes somewhere on the latter and nowhere on the former). -/
theorem torusN_not_similar_equal_weight {N : ℕ} (hN : 0 < N) {m : ℝ} (hm : 0 < m) (hm1 : m ≠ 1) :
    ¬ ∃ (r : ℝ) (U : Amb 2 →ₗᵢ[ℝ] Amb 2) (ψ : E 2 → E 2), 0 < r ∧ ContDiff ℝ ∞ ψ ∧
      (∀ y, Function.Bijective (fderiv ℝ ψ y)) ∧
        ∀ y, torusN N 1 m (ψ y) = r • U (torusN N 1 1 y) := by
  rintro ⟨r, U, ψ, hr, hψ, hψi, h⟩
  have hP := tn_P_pos hN
  have hsq := tn_P_sq N
  have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast hN
  have hA : (2 * (N : ℝ) + 1) ≤ 4 * PN N := by
    by_contra hc
    push_neg at hc
    nlinarith
  have hle : (2 * (N : ℝ) + 1) / (4 * PN N) ≤ 1 := by
    rw [div_le_one (by positivity)]; exact hA
  have hcos : Real.cos (Real.arccos (-((2 * (N : ℝ) + 1) / (4 * PN N)))) =
      -((2 * (N : ℝ) + 1) / (4 * PN N)) :=
    Real.cos_arccos (by
      have : 0 ≤ (2 * (N : ℝ) + 1) / (4 * PN N) := by positivity
      linarith) (by
      have : 0 ≤ (2 * (N : ℝ) + 1) / (4 * PN N) := by positivity
      linarith)
  set σ := Real.arccos (-((2 * (N : ℝ) + 1) / (4 * PN N))) with hσ
  have hD : DN N σ = (2 * (N : ℝ) + 1) / 2 := by
    rw [tn_D_eq, hcos, tnA]
    field_simp
    ring
  have H0 : meanCurv (torusN N 1 1) (pt σ 0) = 0 := by
    have h1 := norm_meanCurv_torusN_sq hN one_pos one_pos (pt σ 0)
    rw [pt_zero, hD] at h1
    have h2 : ‖meanCurv (torusN N 1 1) (pt σ 0)‖ ^ 2 = 0 := by
      have h3 : 2 * ((2 * (N : ℝ) + 1) / 2) - (2 * (N : ℝ) + 1) = 0 := by ring
      rw [h1, h3]; simp
    exact norm_eq_zero.1 (pow_eq_zero_iff (by norm_num) |>.1 h2)
  have := nc_H_rel hN hN one_pos hm hr U hψ hψi h (pt σ 0)
  exact nc_H_ne hN hm hm1 _ (by rw [this, H0, map_zero, smul_zero])

end Weights

/-! ### Part B3: pairwise noncongruence -/

section Pairwise

open TorusN

/-- `|H|²` of `F_{N;1,m}` as a function of `σ`. -/
def nc_hf (N : ℕ) (m σ : ℝ) : ℝ :=
  (2 * DN N σ - (2 * N + 1)) ^ 2 / (PN N ^ 2 * DN N σ) + (1 - m) ^ 2 / (1 * m * DN N σ)

theorem nc_hf_cont {N : ℕ} (hN : 0 < N) {m : ℝ} (hm : 0 < m) : Continuous (nc_hf N m) := by
  have hD : Continuous (DN N) := by
    unfold DN; fun_prop
  unfold nc_hf
  refine Continuous.add (Continuous.div (by fun_prop) (by fun_prop) fun σ => ?_)
    (Continuous.div (by fun_prop) (by fun_prop) fun σ => ?_)
  · have := tn_D_pos hN σ; have := tn_P_pos hN; positivity
  · have := tn_D_pos hN σ; positivity

theorem nc_hf_periodic (N : ℕ) (m : ℝ) : Function.Periodic (nc_hf N m) (2 * π) := by
  intro σ
  simp [nc_hf, DN, Real.cos_add_two_pi]

/-- **Pairwise noncongruence of `F_{N;1,m}`**: for `1 ≤ m < m'`, no linear isometry and reparametrization
relates `F_{N;1,m}` and `F_{N;1,m'}` (`max |H|²` strictly increases with `m`). -/
theorem torusN_noncongruent {N : ℕ} (hN : 0 < N) {m m' : ℝ} (hm : 1 ≤ m) (hmm : m < m') :
    ¬ ∃ (U : Amb 2 →ₗᵢ[ℝ] Amb 2) (ψ : E 2 → E 2), ContDiff ℝ ∞ ψ ∧
      (∀ y, Function.Bijective (fderiv ℝ ψ y)) ∧
        ∀ y, torusN N 1 m (ψ y) = U (torusN N 1 m' y) := by
  rintro ⟨U, ψ, hψ, hψi, h⟩
  have hm0 : 0 < m := by linarith
  have hm0' : 0 < m' := by linarith
  have h' : ∀ y, torusN N 1 m (ψ y) = (1 : ℝ) • U (torusN N 1 m' y) := fun y => by
    rw [one_smul, h]
  have key : ∀ y : E 2, nc_hf N m (ψ y 0) = nc_hf N m' (y 0) := fun y => by
    have e := nc_H_rel hN hN one_pos hm0 one_pos U hψ hψi h' y
    have e1 := norm_meanCurv_torusN_sq hN one_pos hm0 (ψ y)
    have e2 := norm_meanCurv_torusN_sq hN one_pos hm0' y
    rw [e, inv_one, one_smul, LinearIsometry.norm_map] at e1
    exact e1.symm.trans e2
  obtain ⟨σ, hσ⟩ := nc_exists_max (nc_hf_cont hN hm0) (nc_hf_periodic N m)
  have hD := tn_D_pos hN σ
  have hmm1 : 1 < m * m' := by nlinarith
  have hineq : (1 - m) ^ 2 * m' < (1 - m') ^ 2 * m := by
    nlinarith [mul_pos (sub_pos.2 hmm) (sub_pos.2 hmm1)]
  have hlt : nc_hf N m σ < nc_hf N m' σ := by
    unfold nc_hf
    refine add_lt_add_of_le_of_lt le_rfl ?_
    rw [div_lt_div_iff₀ (by positivity) (by positivity)]
    nlinarith [mul_lt_mul_of_pos_right hineq hD]
  have := key (pt σ 0)
  rw [pt_zero] at this
  have h2 := hσ (ψ (pt σ 0) 0)
  linarith

end Pairwise

/-- info: 'Whitney.meanCurv_comp_linearIsometry' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms meanCurv_comp_linearIsometry

/-- info: 'Whitney.meanCurv_comp_reparam' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms meanCurv_comp_reparam

/-- info: 'Whitney.nc_contDiff_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms nc_contDiff_torusN

/-- info: 'Whitney.torusN_not_similar' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_not_similar

/-- info: 'Whitney.torusN_not_similar_equal_weight' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_not_similar_equal_weight

/-- info: 'Whitney.torusN_noncongruent' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_noncongruent

end Whitney
