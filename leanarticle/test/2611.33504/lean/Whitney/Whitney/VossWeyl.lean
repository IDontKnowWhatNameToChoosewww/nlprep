import Whitney.MeanCurvTrace
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.InnerProductSpace.GramMatrix
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Calculus.FDeriv.Symmetric
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-!
# The Voss–Weyl formula for `tdiv` in an arbitrary basis

For a basis `b` of the parameter space `EI ι` (indexed by any finite type `κ`) the Gram matrix is
`G_b = (⟪D X bᵢ, D X bⱼ⟫)`. We prove, for a smooth immersion `X`:

* `tdiv_eq_basis`: `div V = Σᵢⱼ (G_b⁻¹)ᵢⱼ ⟪D_{bᵢ}V, D_{bⱼ}X⟫`;
* `tgrad_eq_basis`: `∇f = Σⱼ (Σᵢ (G_b⁻¹)ᵢⱼ D_{bᵢ}f) D_{bⱼ}X`;
* `tdiv_eq_vossWeyl`: `div (Σⱼ aⱼ D_{bⱼ}X) = (√det G_b)⁻¹ Σⱼ D_{bⱼ}(√det G_b · aⱼ)`;
* `meanCurv_apply_eq_tdiv_tgrad`: `H_k = div ∇X_k`, i.e. `H = Δ_g X` componentwise.

The change of basis is pointwise linear algebra: `G_b = Pᵀ g P` and `G_b⁻¹ = Q g⁻¹ Qᵀ` with `Q = P⁻¹`.
-/

set_option autoImplicit false

set_option linter.unusedSectionVars false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

section Basis

variable {ι ν κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] [Fintype κ] [DecidableEq κ]
  {X : EI ι → AmbI ν} {x : EI ι}

/-- The Gram matrix of `D X (bᵢ)` in the basis `b`. -/
noncomputable def gramB (b : Module.Basis κ ℝ (EI ι)) (X : EI ι → AmbI ν) (y : EI ι) :
    Matrix κ κ ℝ :=
  Matrix.of fun i j => ⟪fderiv ℝ X y (b i), fderiv ℝ X y (b j)⟫

theorem vw_vec_expand (v : EI ι) : v = ∑ k, v k • e k := by
  ext m
  simp [Finset.sum_apply, Pi.single_apply]

/-- The matrix `Pₖᵢ = (bᵢ)ₖ` of `b` in the standard basis. -/
def vw_P (b : Module.Basis κ ℝ (EI ι)) : Matrix ι κ ℝ := Matrix.of fun k i => b i k

/-- The matrix `Qᵢₖ = b.repr (eₖ) i` of the standard basis in `b`. -/
def vw_Q (b : Module.Basis κ ℝ (EI ι)) : Matrix κ ι ℝ := Matrix.of fun i k => b.repr (e k) i

theorem vw_e_expand (b : Module.Basis κ ℝ (EI ι)) (k : ι) : e k = ∑ i, vw_Q b i k • b i :=
  (b.sum_repr (e k)).symm

theorem vw_P_mul_Q (b : Module.Basis κ ℝ (EI ι)) : vw_P b * vw_Q b = 1 := by
  ext k l
  rw [Matrix.mul_apply, Matrix.one_apply]
  have h := congrArg (fun v : EI ι => v k) (vw_e_expand b l)
  beta_reduce at h
  have h2 : ∑ i, vw_P b k i * vw_Q b i l = (e l : EI ι) k := by
    rw [h]
    simp [vw_P, mul_comm]
  rw [h2]
  simp

theorem vw_Q_mul_P (b : Module.Basis κ ℝ (EI ι)) : vw_Q b * vw_P b = 1 := by
  ext i j
  rw [Matrix.mul_apply, Matrix.one_apply]
  have h2 : b.repr (b j) i = ∑ k, vw_Q b i k * vw_P b k j := by
    conv_lhs => rw [vw_vec_expand (b j)]
    simp only [map_sum, map_smul, Finsupp.coe_finsetSum, Finsupp.coe_smul, Finset.sum_apply,
      Pi.smul_apply, smul_eq_mul]
    exact Finset.sum_congr rfl fun k _ => by simp [vw_Q, vw_P, mul_comm]
  rw [← h2]
  simp [Finsupp.single_apply, eq_comm]

theorem vw_gramB_eq (b : Module.Basis κ ℝ (EI ι)) (X : EI ι → AmbI ν) (x : EI ι) :
    gramB b X x = (vw_P b)ᵀ * metric X x * vw_P b := by
  have hL : ∀ i, fderiv ℝ X x (b i) = ∑ k, vw_P b k i • dX X x k := fun i => by
    conv_lhs => rw [vw_vec_expand (b i)]
    simp [map_sum, dX, vw_P]
  ext i j
  simp only [gramB, Matrix.of_apply, hL, sum_inner, inner_sum, real_inner_smul_left,
    real_inner_smul_right, Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_mul, metric]
  refine Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => ?_
  ring

theorem vw_gramB_inv (b : Module.Basis κ ℝ (EI ι)) (hg : IsUnit (metric X x).det) :
    (gramB b X x)⁻¹ = vw_Q b * (metric X x)⁻¹ * (vw_Q b)ᵀ := by
  apply Matrix.inv_eq_right_inv
  rw [vw_gramB_eq]
  have h1 : (vw_P b)ᵀ * metric X x * vw_P b * (vw_Q b * (metric X x)⁻¹ * (vw_Q b)ᵀ) =
      (vw_P b)ᵀ * (metric X x * (vw_P b * vw_Q b) * (metric X x)⁻¹) * (vw_Q b)ᵀ := by
    simp only [Matrix.mul_assoc]
  rw [h1, vw_P_mul_Q, Matrix.mul_one, Matrix.mul_nonsing_inv _ hg, Matrix.mul_one,
    ← Matrix.transpose_mul, vw_Q_mul_P, Matrix.transpose_one]

theorem vw_sum_comm3 {W : Type*} [AddCommMonoid W] (f : κ → κ → ι → W) :
    ∑ i, ∑ j, ∑ l, f i j l = ∑ l, ∑ i, ∑ j, f i j l :=
  (Finset.sum_congr rfl fun i _ => Finset.sum_comm).trans Finset.sum_comm

theorem vw_sum_comm4 {W : Type*} [AddCommMonoid W] (f : κ → κ → ι → ι → W) :
    ∑ i, ∑ j, ∑ k, ∑ l, f i j k l = ∑ k, ∑ l, ∑ i, ∑ j, f i j k l := by
  calc _ = ∑ i, ∑ k, ∑ j, ∑ l, f i j k l :=
        Finset.sum_congr rfl fun i _ => Finset.sum_comm
    _ = ∑ k, ∑ i, ∑ j, ∑ l, f i j k l := Finset.sum_comm
    _ = ∑ k, ∑ i, ∑ l, ∑ j, f i j k l :=
        Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun i _ => Finset.sum_comm
    _ = _ := Finset.sum_congr rfl fun k _ => Finset.sum_comm

/-- Change of basis for a bilinear contraction: `Σᵢⱼ (G_b⁻¹)ᵢⱼ B(bᵢ, bⱼ) = Σₖₗ g⁻¹ₖₗ B(eₖ, eₗ)`. -/
theorem vw_trace_change {V : Type*} [AddCommGroup V] [Module ℝ V] (b : Module.Basis κ ℝ (EI ι))
    (hg : IsUnit (metric X x).det) (B : EI ι →ₗ[ℝ] EI ι →ₗ[ℝ] V) :
    ∑ i, ∑ j, (gramB b X x)⁻¹ i j • B (b i) (b j) =
      ∑ k, ∑ l, (metric X x)⁻¹ k l • B (e k) (e l) := by
  rw [vw_gramB_inv b hg]
  have h1 : ∀ k l, B (e k) (e l) = ∑ i, ∑ j, (vw_Q b i k * vw_Q b j l) • B (b i) (b j) := by
    intro k l
    rw [vw_e_expand b k, vw_e_expand b l]
    simp only [map_sum, map_smul, LinearMap.sum_apply, LinearMap.smul_apply, Finset.smul_sum,
      smul_smul]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [mul_comm (vw_Q b j l)]
  have h2 : ∀ i j, (vw_Q b * (metric X x)⁻¹ * (vw_Q b)ᵀ) i j =
      ∑ k, ∑ l, (metric X x)⁻¹ k l * (vw_Q b i k * vw_Q b j l) := by
    intro i j
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_mul]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => ?_
    ring
  simp only [h1, h2, Finset.smul_sum, smul_smul, Finset.sum_smul]
  exact vw_sum_comm4 fun i j k l => ((metric X x)⁻¹ k l * (vw_Q b i k * vw_Q b j l)) • B (b i) (b j)

/-- The bilinear map `(u, w) ↦ ⟪A u, L w⟫`. -/
def vw_innerB (A : EI ι →L[ℝ] AmbI ν) (L : EI ι →L[ℝ] AmbI ν) : EI ι →ₗ[ℝ] EI ι →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ (fun u w => ⟪A u, L w⟫)
    (fun m1 m2 n => by simp [inner_add_left])
    (fun c m n => by simp [real_inner_smul_left])
    (fun m n1 n2 => by simp [inner_add_right])
    (fun c m n => by simp [real_inner_smul_right])

/-- `tdiv` in an arbitrary basis: `div V = Σᵢⱼ (G_b⁻¹)ᵢⱼ ⟨D_{bᵢ}V, D_{bⱼ}X⟩`. -/
theorem tdiv_eq_basis (hI : ∀ y, IsImmersionAt X y) (b : Module.Basis κ ℝ (EI ι))
    (V : EI ι → AmbI ν) (x : EI ι) :
    tdiv X V x = ∑ i, ∑ j, (gramB b X x)⁻¹ i j * ⟪fderiv ℝ V x (b i), fderiv ℝ X x (b j)⟫ := by
  have h := vw_trace_change (X := X) (x := x) b (isUnit_det_metric (hI x))
    (vw_innerB (fderiv ℝ V x) (fderiv ℝ X x))
  simp only [vw_innerB, LinearMap.mk₂_apply, smul_eq_mul] at h
  rw [h]
  rfl

/-- The bilinear map `(u, w) ↦ (φ u) • L w`. -/
def vw_gradB (φ : EI ι →L[ℝ] ℝ) (L : EI ι →L[ℝ] AmbI ν) : EI ι →ₗ[ℝ] EI ι →ₗ[ℝ] AmbI ν :=
  LinearMap.mk₂ ℝ (fun u w => φ u • L w)
    (fun m1 m2 n => by simp [add_smul])
    (fun c m n => by simp [smul_smul])
    (fun m n1 n2 => by simp [smul_add])
    (fun c m n => by simp [smul_comm c])

/-- The gradient in the basis `b`: `∇f = Σⱼ (Σᵢ (G_b⁻¹)ᵢⱼ D_{bᵢ}f) D_{bⱼ}X`. -/
theorem tgrad_eq_basis (hI : ∀ y, IsImmersionAt X y) (b : Module.Basis κ ℝ (EI ι)) (f : EI ι → ℝ)
    (x : EI ι) :
    tgrad X f x = ∑ j, (∑ i, (gramB b X x)⁻¹ i j * fderiv ℝ f x (b i)) • fderiv ℝ X x (b j) := by
  have h := vw_trace_change (X := X) (x := x) b (isUnit_det_metric (hI x))
    (vw_gradB (fderiv ℝ f x) (fderiv ℝ X x))
  simp only [vw_gradB, LinearMap.mk₂_apply, smul_smul] at h
  have h2 : ∑ j, (∑ i, (gramB b X x)⁻¹ i j * fderiv ℝ f x (b i)) • fderiv ℝ X x (b j) =
      ∑ i, ∑ j, ((gramB b X x)⁻¹ i j * fderiv ℝ f x (b i)) • fderiv ℝ X x (b j) := by
    simp only [Finset.sum_smul]
    exact Finset.sum_comm
  rw [h2, h]
  rfl

end Basis

section Calculus

variable {ι ν κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] [Fintype κ] [DecidableEq κ]
  {X : EI ι → AmbI ν} {x : EI ι}

theorem vw_diff_fderiv (hX : ContDiff ℝ ∞ X) : Differentiable ℝ (fderiv ℝ X) :=
  (hX.fderiv_right (m := ∞) (by simp)).differentiable (by simp)

theorem vw_contDiff_L (hX : ContDiff ℝ ∞ X) (w : EI ι) :
    ContDiff ℝ ∞ (fun y => fderiv ℝ X y w) :=
  (hX.fderiv_right (m := ∞) (by simp)).clm_apply contDiff_const

theorem vw_fderiv_L (hX : ContDiff ℝ ∞ X) (x v w : EI ι) :
    fderiv ℝ (fun y => fderiv ℝ X y w) x v = fderiv ℝ (fderiv ℝ X) x v w := by
  have := ((vw_diff_fderiv hX x).hasFDerivAt.clm_apply (hasFDerivAt_const w x)).fderiv
  rw [this]
  simp

/-- Symmetry of the second derivative of `X`. -/
theorem vw_D2_symm (hX : ContDiff ℝ ∞ X) (x u w : EI ι) :
    fderiv ℝ (fderiv ℝ X) x u w = fderiv ℝ (fderiv ℝ X) x w u := by
  have hs : IsSymmSndFDerivAt ℝ X x :=
    (hX.contDiffAt (x := x) : ContDiffAt ℝ ∞ X x).isSymmSndFDerivAt
      (by rw [minSmoothness_of_isRCLikeNormedField]; exact WithTop.coe_le_coe.2 le_top)
  exact hs u w

theorem vw_contDiff_gramB (hX : ContDiff ℝ ∞ X) (b : Module.Basis κ ℝ (EI ι)) (i j : κ) :
    ContDiff ℝ ∞ fun y => gramB b X y i j :=
  (vw_contDiff_L hX (b i)).inner ℝ (vw_contDiff_L hX (b j))

theorem vw_fderiv_gramB (hX : ContDiff ℝ ∞ X) (b : Module.Basis κ ℝ (EI ι)) (x : EI ι) (i j : κ)
    (v : EI ι) :
    fderiv ℝ (fun y => gramB b X y i j) x v =
      ⟪fderiv ℝ X x (b i), fderiv ℝ (fderiv ℝ X) x v (b j)⟫ +
        ⟪fderiv ℝ (fderiv ℝ X) x v (b i), fderiv ℝ X x (b j)⟫ := by
  have h := fderiv_inner_apply ℝ (((vw_contDiff_L hX (b i)).differentiable (by simp)) x)
    (((vw_contDiff_L hX (b j)).differentiable (by simp)) x) v
  rw [vw_fderiv_L hX, vw_fderiv_L hX] at h
  exact h

theorem vw_fderiv_injective {p : EI ι} (hI : IsImmersionAt X p) : Function.Injective (fderiv ℝ X p) := by
  rw [injective_iff_map_eq_zero]
  intro v hv
  have h : fderiv ℝ X p v = ∑ k, v k • dX X p k := by
    conv_lhs => rw [vw_vec_expand v]
    simp [map_sum, dX]
  rw [h] at hv
  have := Fintype.linearIndependent_iff.1 hI (fun k => v k) hv
  ext m
  simpa using this m

theorem vw_det_gramB_pos (hI : ∀ y, IsImmersionAt X y) (b : Module.Basis κ ℝ (EI ι)) (y : EI ι) :
    0 < (gramB b X y).det := by
  have hli : LinearIndependent ℝ (fun i => fderiv ℝ X y (b i)) :=
    b.linearIndependent.map' (fderiv ℝ X y : EI ι →ₗ[ℝ] AmbI ν)
      (LinearMap.ker_eq_bot.2 (vw_fderiv_injective (hI y)))
  exact (posDef_gram_of_linearIndependent hli).det_pos

theorem vw_inv_gramB_comm (b : Module.Basis κ ℝ (EI ι)) (x : EI ι) (i j : κ) :
    (gramB b X x)⁻¹ i j = (gramB b X x)⁻¹ j i := by
  have hs : Matrix.transpose (gramB b X x) = gramB b X x := by
    ext a c; simp [gramB, real_inner_comm]
  have h := congrFun (congrFun (Matrix.transpose_nonsing_inv (gramB b X x)) i) j
  rw [hs] at h
  simpa [Matrix.transpose_apply] using h.symm

theorem vw_hasFDerivAt_det (hX : ContDiff ℝ ∞ X) (b : Module.Basis κ ℝ (EI ι)) (x : EI ι) :
    HasFDerivAt (fun y => (gramB b X y).det)
      (∑ i, ∑ j, (gramB b X x).adjugate j i • fderiv ℝ (fun y => gramB b X y i j) x) x :=
  hasFDerivAt_det fun i j =>
    ((vw_contDiff_gramB hX b i j).differentiable (by simp) x).hasFDerivAt

theorem vw_differentiableAt_sqrt (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (b : Module.Basis κ ℝ (EI ι)) (x : EI ι) :
    DifferentiableAt ℝ (fun y => √(gramB b X y).det) x :=
  ((vw_hasFDerivAt_det hX b x).sqrt (vw_det_gramB_pos hI b x).ne').differentiableAt

/-- Derivative of `√det G_b`: `d√G = ½ √G Gⁱʲ dGᵢⱼ`. -/
theorem vw_fderiv_sqrt (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (b : Module.Basis κ ℝ (EI ι)) (x v : EI ι) :
    fderiv ℝ (fun y => √(gramB b X y).det) x v =
      (1 / 2) * √(gramB b X x).det * ∑ i, ∑ j, (gramB b X x)⁻¹ j i *
        fderiv ℝ (fun y => gramB b X y i j) x v := by
  have hpos := vw_det_gramB_pos hI b x
  rw [((vw_hasFDerivAt_det hX b x).sqrt hpos.ne').fderiv]
  have hadj : ∀ i j, (gramB b X x).adjugate j i = (gramB b X x).det * (gramB b X x)⁻¹ j i := by
    intro i j
    rw [Matrix.inv_def, Matrix.smul_apply, Ring.inverse_eq_inv', smul_eq_mul, ← mul_assoc,
      mul_inv_cancel₀ hpos.ne', one_mul]
  have hs : √(gramB b X x).det * √(gramB b X x).det = (gramB b X x).det :=
    Real.mul_self_sqrt hpos.le
  have hsp : 0 < √(gramB b X x).det := Real.sqrt_pos.2 hpos
  simp only [_root_.smul_apply, _root_.sum_apply, smul_eq_mul, hadj]
  have hS : ∑ i : κ, ∑ j : κ, ((gramB b X x).det * (gramB b X x)⁻¹ j i) *
      fderiv ℝ (fun y => gramB b X y i j) x v = (gramB b X x).det * ∑ i, ∑ j, (gramB b X x)⁻¹ j i *
      fderiv ℝ (fun y => gramB b X y i j) x v := by
    simp only [Finset.mul_sum, mul_assoc]
  rw [hS]
  generalize ∑ i, ∑ j, (gramB b X x)⁻¹ j i * fderiv ℝ (fun y => gramB b X y i j) x v = S
  generalize √(gramB b X x).det = s at *
  generalize (gramB b X x).det = G at *
  rw [← hs]
  field_simp

/-- `D_v √det G_b = √det G_b · Σᵢⱼ (G_b⁻¹)ᵢⱼ ⟨D²X(v, bᵢ), D_{bⱼ}X⟩`. -/
theorem vw_fderiv_sqrt_hessian (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (b : Module.Basis κ ℝ (EI ι)) (x v : EI ι) :
    fderiv ℝ (fun y => √(gramB b X y).det) x v =
      √(gramB b X x).det * ∑ i, ∑ j, (gramB b X x)⁻¹ i j *
        ⟪fderiv ℝ (fderiv ℝ X) x v (b i), fderiv ℝ X x (b j)⟫ := by
  rw [vw_fderiv_sqrt hX hI b x v]
  simp only [vw_fderiv_gramB hX b x _ _ v, mul_add, Finset.sum_add_distrib]
  set S := ∑ i, ∑ j, (gramB b X x)⁻¹ i j * ⟪fderiv ℝ (fderiv ℝ X) x v (b i), fderiv ℝ X x (b j)⟫
    with hS
  have e1 : ∑ i, ∑ j, (gramB b X x)⁻¹ j i *
      ⟪fderiv ℝ X x (b i), fderiv ℝ (fderiv ℝ X) x v (b j)⟫ = S := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [real_inner_comm]
  have e2 : ∑ i, ∑ j, (gramB b X x)⁻¹ j i *
      ⟪fderiv ℝ (fderiv ℝ X) x v (b i), fderiv ℝ X x (b j)⟫ = S := by
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [vw_inv_gramB_comm b x j i]
  rw [e1, e2]; ring

theorem vw_fderiv_V (hX : ContDiff ℝ ∞ X) (b : Module.Basis κ ℝ (EI ι)) {a : κ → EI ι → ℝ}
    (ha : ∀ j, ContDiff ℝ ∞ (a j)) (x u : EI ι) :
    fderiv ℝ (fun y => ∑ j, a j y • fderiv ℝ X y (b j)) x u =
      ∑ j, (fderiv ℝ (a j) x u • fderiv ℝ X x (b j) +
        a j x • fderiv ℝ (fderiv ℝ X) x u (b j)) := by
  have hw : HasFDerivAt (fun y => ∑ j, a j y • fderiv ℝ X y (b j)) _ x := HasFDerivAt.fun_sum (u := Finset.univ)
    (fun j _ => ((ha j).differentiable (by simp) x).hasFDerivAt.smul
      (((vw_contDiff_L hX (b j)).differentiable (by simp)) x).hasFDerivAt)
  rw [hw.fderiv]
  simp only [_root_.sum_apply, _root_.add_apply, _root_.smul_apply,
    ContinuousLinearMap.smulRight_apply, vw_fderiv_L hX]
  exact Finset.sum_congr rfl fun j _ => add_comm _ _

end Calculus

section VossWeyl

variable {ι ν κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] [Fintype κ] [DecidableEq κ]
  {X : EI ι → AmbI ν}

/-- **Voss–Weyl** in the basis `b`: for `V = Σⱼ aⱼ D_{bⱼ}X` with smooth coefficients,
`div V = (√det G_b)⁻¹ Σⱼ D_{bⱼ}(√det G_b · aⱼ)`. -/
theorem tdiv_eq_vossWeyl (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (b : Module.Basis κ ℝ (EI ι)) {a : κ → EI ι → ℝ} (ha : ∀ j, ContDiff ℝ ∞ (a j)) (x : EI ι) :
    tdiv X (fun y => ∑ j, a j y • fderiv ℝ X y (b j)) x =
      (√(gramB b X x).det)⁻¹ * ∑ j, fderiv ℝ (fun y => √(gramB b X y).det * a j y) x (b j) := by
  have hs := vw_differentiableAt_sqrt hX hI b x
  have hsp : 0 < √(gramB b X x).det := Real.sqrt_pos.2 (vw_det_gramB_pos hI b x)
  set G := gramB b X x with hG
  set s := √G.det with hsdef
  set T : κ → ℝ := fun l => ∑ i, ∑ j, G⁻¹ i j *
    ⟪fderiv ℝ (fderiv ℝ X) x (b l) (b i), fderiv ℝ X x (b j)⟫ with hT
  set c : κ → κ → ℝ := fun i l => fderiv ℝ (a l) x (b i) with hc
  -- the left-hand side
  have key : ∀ i l, ∑ j, G⁻¹ i j * ⟪fderiv ℝ X x (b l), fderiv ℝ X x (b j)⟫ =
      if i = l then 1 else 0 := by
    intro i l
    have h := congrFun (congrFun (Matrix.nonsing_inv_mul G
      ((isUnit_iff_ne_zero).2 (vw_det_gramB_pos hI b x).ne')) i) l
    rw [Matrix.mul_apply, Matrix.one_apply] at h
    rw [← h]
    exact Finset.sum_congr rfl fun j _ => by simp only [hG, gramB, Matrix.of_apply]; rw [real_inner_comm]
  have hL : ∀ i j, ⟪fderiv ℝ (fun y => ∑ j, a j y • fderiv ℝ X y (b j)) x (b i),
      fderiv ℝ X x (b j)⟫ = ∑ l, c i l * ⟪fderiv ℝ X x (b l), fderiv ℝ X x (b j)⟫ +
        ∑ l, a l x * ⟪fderiv ℝ (fderiv ℝ X) x (b i) (b l), fderiv ℝ X x (b j)⟫ := by
    intro i j
    rw [vw_fderiv_V hX b ha x (b i), sum_inner, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun l _ => ?_
    rw [inner_add_left, real_inner_smul_left, real_inner_smul_left]
  have hP1 : ∑ i, ∑ j, G⁻¹ i j * ∑ l, c i l * ⟪fderiv ℝ X x (b l), fderiv ℝ X x (b j)⟫ =
      ∑ l, c l l := by
    have h1 : ∀ i, ∑ j, G⁻¹ i j * ∑ l, c i l * ⟪fderiv ℝ X x (b l), fderiv ℝ X x (b j)⟫ =
        ∑ l, c i l * (if i = l then 1 else 0) := by
      intro i
      simp only [← key i, Finset.mul_sum]
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun l _ => Finset.sum_congr rfl fun j _ => by ring
    simp only [h1, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq, Finset.mem_univ, if_true]
  have hP2 : ∑ i, ∑ j, G⁻¹ i j * ∑ l, a l x *
      ⟪fderiv ℝ (fderiv ℝ X) x (b i) (b l), fderiv ℝ X x (b j)⟫ = ∑ l, a l x * T l := by
    have e : ∀ i j l, G⁻¹ i j * (a l x * ⟪fderiv ℝ (fderiv ℝ X) x (b i) (b l), fderiv ℝ X x (b j)⟫) =
        a l x * (G⁻¹ i j * ⟪fderiv ℝ (fderiv ℝ X) x (b l) (b i), fderiv ℝ X x (b j)⟫) :=
      fun i j l => by rw [vw_D2_symm hX x (b i) (b l)]; ring
    simp only [hT, Finset.mul_sum, e]
    exact vw_sum_comm3 fun i j l =>
      a l x * (G⁻¹ i j * ⟪fderiv ℝ (fderiv ℝ X) x (b l) (b i), fderiv ℝ X x (b j)⟫)
  have hR : ∀ j, fderiv ℝ (fun y => √(gramB b X y).det * a j y) x (b j) =
      s * c j j + a j x * (s * T j) := by
    intro j
    rw [fderiv_fun_mul hs ((ha j).differentiable (by simp) x)]
    simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply, smul_eq_mul,
      vw_fderiv_sqrt_hessian hX hI b x (b j)]
    first | rfl | ring
  have hfin : ∀ j, s⁻¹ * (s * c j j + a j x * (s * T j)) = c j j + a j x * T j := fun j => by
    field_simp
  rw [tdiv_eq_basis hI b]
  simp only [hL, mul_add, Finset.sum_add_distrib]
  rw [hP1, hP2, Finset.mul_sum]
  simp only [hR, hfin, Finset.sum_add_distrib]

/-- The standard basis of `EI ι`, as a `Module.Basis`. -/
def vw_std (ι : Type*) [Fintype ι] [DecidableEq ι] : Module.Basis ι ℝ (EI ι) :=
  (EuclideanSpace.basisFun ι ℝ).toBasis

theorem vw_std_apply (i : ι) : vw_std ι i = e i := by
  simp [vw_std]

theorem vw_gramB_std (X : EI ι → AmbI ν) (y : EI ι) : gramB (vw_std ι) X y = metric X y := by
  ext i j
  simp [gramB, metric, dX, vw_std_apply]

/-- Taking a coordinate commutes with `fderiv`. -/
theorem vw_fderiv_coord {F : EI ι → AmbI ν} {x : EI ι} (hF : DifferentiableAt ℝ F x) (k : ν ⊕ ν)
    (v : EI ι) : fderiv ℝ (fun y => F y k) x v = fderiv ℝ F x v k := by
  have h := ((EuclideanSpace.proj k : AmbI ν →L[ℝ] ℝ).hasFDerivAt.comp x hF.hasFDerivAt).fderiv
  have h2 : (fun y => F y k) = (EuclideanSpace.proj k : AmbI ν →L[ℝ] ℝ) ∘ F := rfl
  rw [h2, h]
  rfl

/-- `H = Δ_g X` componentwise: `H_k = div ∇X_k`. -/
theorem meanCurv_apply_eq_tdiv_tgrad (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (x : EI ι) (k : ν ⊕ ν) :
    meanCurv X x k = tdiv X (fun y => tgrad X (fun z => X z k) y) x := by
  have hXd : Differentiable ℝ X := hX.differentiable (by simp)
  have hpd : ∀ i y, pd (fun z => X z k) i y = dX X y i k := fun i y => by
    rw [pd, vw_fderiv_coord (hXd y)]; rfl
  have hdX : ∀ i, ContDiff ℝ ∞ (fun y => dX X y i k) := fun i =>
    (EuclideanSpace.proj k : AmbI ν →L[ℝ] ℝ).contDiff.comp (contDiff_dX hX i)
  set a : ι → EI ι → ℝ := fun j y => ∑ i, (metric X y)⁻¹ i j * dX X y i k with ha_def
  have ha : ∀ j, ContDiff ℝ ∞ (a j) := fun j =>
    ContDiff.sum fun i _ => (contDiff_inv_metric_apply hX hI i j).mul (hdX i)
  have hV : (fun y => tgrad X (fun z => X z k) y) =
      fun y => ∑ j, a j y • fderiv ℝ X y (vw_std ι j) := by
    funext y
    simp only [tgrad, hpd, vw_std_apply, ha_def, Finset.sum_smul, smul_smul]
    rw [Finset.sum_comm]
    rfl
  rw [hV, tdiv_eq_vossWeyl hX hI (vw_std ι) ha x]
  simp only [vw_gramB_std]
  have hmc : meanCurv X x = (√(metric X x).det)⁻¹ • ∑ i, fderiv ℝ (hvec X i) x (e i) := rfl
  have hd : ∀ i, DifferentiableAt ℝ (hvec X i) x := fun i =>
    ((contDiff_hvec hX hI i).differentiable (by simp)) x
  rw [hmc]
  simp only [PiLp.smul_apply, smul_eq_mul, WithLp.ofLp_sum, Finset.sum_apply]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  have hfun : (fun y => hvec X i y k) = fun y => √(metric X y).det * a i y := by
    funext y
    simp only [hvec, ha_def, PiLp.smul_apply, smul_eq_mul, WithLp.ofLp_sum, Finset.sum_apply]
    congr 1
    exact Finset.sum_congr rfl fun j _ => by rw [inv_metric_comm y j i]
  rw [vw_std_apply, ← vw_fderiv_coord (hd i), hfun]

end VossWeyl


/-- info: 'Whitney.tdiv_eq_basis' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms tdiv_eq_basis

/-- info: 'Whitney.tdiv_eq_vossWeyl' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms tdiv_eq_vossWeyl

/-- info: 'Whitney.tgrad_eq_basis' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms tgrad_eq_basis

/-- info: 'Whitney.meanCurv_apply_eq_tdiv_tgrad' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms meanCurv_apply_eq_tdiv_tgrad

end Whitney
