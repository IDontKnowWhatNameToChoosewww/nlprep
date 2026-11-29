import Whitney.Noncongruence
import Whitney.TorusNGeom

/-!
# The tori `F_{N;m₁,m₂}` are not congruent to products of planar curves (Chen–Warren, Theorem 2(ii))

The Gaussian curvature of an immersed surface through the Gauss equation,
`K = (⟨II₀₀, II₁₁⟩ − |II₀₁|²)/det g` (`gaussExt`), is invariant under linear isometries and translations of
the target and under reparametrization of the source. For a product of planar curves it vanishes
(`gaussExt_prodCurve`) while for the tori it is `cos σ / P` (`gaussExt_torusN`); hence the tori are not
congruent to a product of planar curves, even after reparametrization
(`torusN_not_congruent_prodCurve`).
-/

set_option autoImplicit false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

/-- The second fundamental form `II(eᵢ, eⱼ) = (D²X(eᵢ, eⱼ))^⊥`. -/
noncomputable def sff {ν : Type*} [Fintype ν] (X : E 2 → AmbI ν) (x : E 2) (i j : Fin 2) : AmbI ν :=
  perp X x (fderiv ℝ (fderiv ℝ X) x (e i) (e j))

/-- Gaussian curvature through the Gauss equation. -/
noncomputable def gaussExt {ν : Type*} [Fintype ν] (X : E 2 → AmbI ν) (x : E 2) : ℝ :=
  (⟪sff X x 0 0, sff X x 1 1⟫ - ‖sff X x 0 1‖ ^ 2) / (metric X x).det

/-! ### Isometry invariance -/

section Isometry

variable {ν : Type*} [Fintype ν]

theorem pc_hessSymm {X : E 2 → AmbI ν} (hX : ContDiff ℝ ∞ X) (x u v : E 2) :
    fderiv ℝ (fderiv ℝ X) x u v = fderiv ℝ (fderiv ℝ X) x v u :=
  ((hX.contDiffAt (x := x) : ContDiffAt ℝ ∞ X x).isSymmSndFDerivAt
    (by rw [minSmoothness_of_isRCLikeNormedField]; exact WithTop.coe_le_coe.2 le_top)) u v

theorem pc_dX_aff (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (a : AmbI ν) (X : E 2 → AmbI ν) (y : E 2) (j : Fin 2) :
    dX (fun y => a + U (X y)) y j = U (dX X y j) := by
  have h : fderiv ℝ (fun y => a + U (X y)) y = fderiv ℝ (fun y => U (X y)) y :=
    fderiv_const_add a
  show fderiv ℝ (fun y => a + U (X y)) y (e j) = _
  rw [h]
  exact nc_dX_comp U X y j

theorem pc_metric_aff (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (a : AmbI ν) (X : E 2 → AmbI ν) (y : E 2) :
    metric (fun y => a + U (X y)) y = metric X y := by
  ext i j
  simp [metric, pc_dX_aff, LinearIsometry.inner_map_map]

theorem pc_perp_aff (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (a : AmbI ν) (X : E 2 → AmbI ν) (y : E 2)
    (v : AmbI ν) : perp (fun y => a + U (X y)) y (U v) = U (perp X y v) := by
  unfold perp proj
  simp [pc_metric_aff, pc_dX_aff, map_sum, map_smul, LinearIsometry.inner_map_map]

theorem pc_contDiff_aff (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (a : AmbI ν) {X : E 2 → AmbI ν}
    (hX : ContDiff ℝ ∞ X) : ContDiff ℝ ∞ (fun y => a + U (X y)) :=
  contDiff_const.add (U.toContinuousLinearMap.contDiff.comp hX)

theorem pc_hess_aff (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (a : AmbI ν) {X : E 2 → AmbI ν}
    (hX : ContDiff ℝ ∞ X) (x : E 2) (i j : Fin 2) :
    fderiv ℝ (fderiv ℝ (fun y => a + U (X y))) x (e i) (e j) = U (fderiv ℝ (fderiv ℝ X) x (e i) (e j)) := by
  rw [← fderiv_dX_eq (pc_contDiff_aff U a hX), ← fderiv_dX_eq hX]
  have h : (fun y => dX (fun y => a + U (X y)) y j) =
      (U.toLinearIsometryEquiv rfl) ∘ (fun y => dX X y j) := by
    funext y; simp [pc_dX_aff]
  rw [h, LinearIsometryEquiv.comp_fderiv]
  simp

theorem gaussExt_comp_isometry (U : AmbI ν →ₗᵢ[ℝ] AmbI ν) (a : AmbI ν) {X : E 2 → AmbI ν}
    (hX : ContDiff ℝ ∞ X) (x : E 2) : gaussExt (fun y => a + U (X y)) x = gaussExt X x := by
  have hs : ∀ i j, sff (fun y => a + U (X y)) x i j = U (sff X x i j) := fun i j => by
    unfold sff; rw [pc_hess_aff U a hX, pc_perp_aff]
  unfold gaussExt
  rw [hs, hs, hs, LinearIsometry.inner_map_map, LinearIsometry.norm_map, pc_metric_aff]

end Isometry

/-! ### Reparametrization invariance -/

section Reparam

variable {ν : Type*} [Fintype ν] {X : E 2 → AmbI ν} {ψ : E 2 → E 2}

theorem pc_hess_expand (H : E 2 →L[ℝ] E 2 →L[ℝ] AmbI ν) (u v : E 2) :
    H u v = ∑ k, ∑ l, (u k * v l) • H (e k) (e l) := by
  conv_lhs => rw [nc_vec_expand u, nc_vec_expand v]
  simp only [map_sum, map_smul, ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply,
    smul_smul, Finset.smul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => ?_
  rw [mul_comm]

theorem pc_perp_sum (p : E 2) (f : Fin 2 → AmbI ν) :
    perp X p (∑ k, f k) = ∑ k, perp X p (f k) := map_sum (perpL X p) f _

theorem pc_perp_smul (p : E 2) (c : ℝ) (v : AmbI ν) : perp X p (c • v) = c • perp X p v :=
  (perpL X p).map_smul c v

/-- `II(X∘ψ)(i, j) = Σ aₖᵢ aₗⱼ II(X)(k, l)` with `a = Dψ`. -/
theorem pc_sff_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) (x : E 2) (i j : Fin 2) :
    sff (X ∘ ψ) x i j = ∑ k, ∑ l,
      (nc_mat_of (fderiv ℝ ψ x : E 2 →ₗ[ℝ] E 2) k i * nc_mat_of (fderiv ℝ ψ x : E 2 →ₗ[ℝ] E 2) l j) •
        sff X (ψ x) k l := by
  have hT : ∀ u : E 2, perp X (ψ x) (fderiv ℝ X (ψ x) u) = 0 := fun u => by
    refine perp_eq_zero_of_mem_span (hI (ψ x)) ?_
    have : fderiv ℝ X (ψ x) u = ∑ k, u k • dX X (ψ x) k := by
      conv_lhs => rw [nc_vec_expand u]
      simp [map_sum, dX]
    rw [this]
    exact sum_dX_mem _
  unfold sff
  rw [nc_perp_reparam hX hI hψ hψi, nc_hessian_comp hX hψ]
  have hadd : ∀ a b : AmbI ν, perp X (ψ x) (a + b) = perp X (ψ x) a + perp X (ψ x) b :=
    fun a b => (perpL X (ψ x)).map_add a b
  rw [hadd, hT, add_zero, pc_hess_expand, pc_perp_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [pc_perp_sum]
  refine Finset.sum_congr rfl fun l _ => ?_
  rw [pc_perp_smul]
  rfl

/-- The coefficients `Σ aₖᵢ aₗⱼ σₖₗ` for a symmetric `σ`. -/
def pc_s {V : Type*} [AddCommGroup V] [Module ℝ V] (M : Fin 2 → Fin 2 → ℝ) (u v w : V) (i j : Fin 2) : V :=
  (M 0 i * M 0 j) • u + (M 0 i * M 1 j + M 1 i * M 0 j) • v + (M 1 i * M 1 j) • w

theorem pc_det_alg {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] (M : Fin 2 → Fin 2 → ℝ)
    (u v w : V) :
    ⟪pc_s M u v w 0 0, pc_s M u v w 1 1⟫ - ‖pc_s M u v w 0 1‖ ^ 2 =
      (M 0 0 * M 1 1 - M 0 1 * M 1 0) ^ 2 * (⟪u, w⟫ - ‖v‖ ^ 2) := by
  have h1 : ⟪v, u⟫ = ⟪u, v⟫ := real_inner_comm _ _
  have h2 : ⟪w, u⟫ = ⟪u, w⟫ := real_inner_comm _ _
  have h3 : ⟪w, v⟫ = ⟪v, w⟫ := real_inner_comm _ _
  simp only [pc_s, ← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
    real_inner_smul_left, real_inner_smul_right, h1, h2, h3]
  ring

theorem pc_sff_reparam' (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) (x : E 2) (i j : Fin 2) :
    sff (X ∘ ψ) x i j = pc_s (nc_mat_of (fderiv ℝ ψ x : E 2 →ₗ[ℝ] E 2)) (sff X (ψ x) 0 0)
      (sff X (ψ x) 0 1) (sff X (ψ x) 1 1) i j := by
  rw [pc_sff_reparam hX hI hψ hψi]
  have hs : sff X (ψ x) 1 0 = sff X (ψ x) 0 1 := by
    unfold sff; rw [pc_hessSymm hX]
  simp only [Fin.sum_univ_two, pc_s, hs]
  module

theorem gaussExt_comp_reparam (hX : ContDiff ℝ ∞ X) (hI : ∀ y, IsImmersionAt X y)
    (hψ : ContDiff ℝ ∞ ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) (x : E 2) :
    gaussExt (X ∘ ψ) x = gaussExt X (ψ x) := by
  have hA := nc_isUnit_det_mat_of (fderiv ℝ ψ x : E 2 →ₗ[ℝ] E 2) (hψi x).1
  set a := nc_mat_of (fderiv ℝ ψ x : E 2 →ₗ[ℝ] E 2) with ha
  have hd : a.det ≠ 0 := hA.ne_zero
  have hdet : (metric (X ∘ ψ) x).det = a.det ^ 2 * (metric X (ψ x)).det := by
    rw [nc_metric_reparam hX hψ, Matrix.det_mul, Matrix.det_mul, Matrix.det_transpose]; ring
  have hnum := pc_det_alg a (sff X (ψ x) 0 0) (sff X (ψ x) 0 1) (sff X (ψ x) 1 1)
  have hda : a.det = a 0 0 * a 1 1 - a 0 1 * a 1 0 := Matrix.det_fin_two a
  unfold gaussExt
  rw [hdet, pc_sff_reparam' hX hI hψ hψi, pc_sff_reparam' hX hI hψ hψi,
    pc_sff_reparam' hX hI hψ hψi, hnum, ← hda]
  rw [mul_div_mul_left _ _ (pow_ne_zero 2 hd)]

end Reparam

/-! ### Products of planar curves -/

section Product

/-- The product `(γ₁(σ), γ₂(τ))` of two planar curves, in `ℂ²`. -/
noncomputable def prodCurve (γ₁ γ₂ : ℝ → ℂ) (y : E 2) : Amb 2 :=
  WithLp.toLp 2 (Sum.elim ![(γ₁ (y 0)).re, (γ₂ (y 1)).re] ![(γ₁ (y 0)).im, (γ₂ (y 1)).im])

/-- `z ↦ (z, 0)`. -/
def pcI0 : ℂ →ₗ[ℝ] Amb 2 where
  toFun z := WithLp.toLp 2 (Sum.elim ![z.re, 0] ![z.im, 0])
  map_add' a b := by ext s; rcases s with k | k <;> fin_cases k <;> simp
  map_smul' c a := by ext s; rcases s with k | k <;> fin_cases k <;> simp

/-- `z ↦ (0, z)`. -/
def pcI1 : ℂ →ₗ[ℝ] Amb 2 where
  toFun z := WithLp.toLp 2 (Sum.elim ![0, z.re] ![0, z.im])
  map_add' a b := by ext s; rcases s with k | k <;> fin_cases k <;> simp
  map_smul' c a := by ext s; rcases s with k | k <;> fin_cases k <;> simp

theorem pc_prod_eq (γ₁ γ₂ : ℝ → ℂ) :
    prodCurve γ₁ γ₂ = fun y => pcI0 (γ₁ (y 0)) + pcI1 (γ₂ (y 1)) := by
  funext y
  ext s
  rcases s with k | k <;> fin_cases k <;> simp [prodCurve, pcI0, pcI1]

theorem pc_inner00 (z w : ℂ) : ⟪pcI0 z, pcI0 w⟫ = z.re * w.re + z.im * w.im := by
  simp [pcI0, PiLp.inner_apply, Fintype.sum_sum_type, Fin.sum_univ_two]; ring

theorem pc_inner11 (z w : ℂ) : ⟪pcI1 z, pcI1 w⟫ = z.re * w.re + z.im * w.im := by
  simp [pcI1, PiLp.inner_apply, Fintype.sum_sum_type, Fin.sum_univ_two]; ring

theorem pc_inner01 (z w : ℂ) : ⟪pcI0 z, pcI1 w⟫ = 0 := by
  simp [pcI0, pcI1, PiLp.inner_apply, Fintype.sum_sum_type, Fin.sum_univ_two]

theorem pc_inner10 (z w : ℂ) : ⟪pcI1 z, pcI0 w⟫ = 0 := by
  rw [real_inner_comm, pc_inner01]

/-- A function of one coordinate. -/
theorem pc_coord_fderiv {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] (g : ℝ → V) (g' : V)
    (i j : Fin 2) (x : E 2) (hg : HasDerivAt g g' (x i)) :
    HasFDerivAt (fun y : E 2 => g (y i)) ((EuclideanSpace.proj i : E 2 →L[ℝ] ℝ).smulRight g') x ∧
    fderiv ℝ (fun y : E 2 => g (y i)) x (e j) = if j = i then g' else 0 := by
  have h : HasFDerivAt (fun y : E 2 => g (y i))
      ((EuclideanSpace.proj i : E 2 →L[ℝ] ℝ).smulRight g') x := by
    have h1 := hg.hasFDerivAt.comp x (EuclideanSpace.proj i : E 2 →L[ℝ] ℝ).hasFDerivAt
    refine h1.congr_fderiv ?_
    ext u
    simp
  refine ⟨h, ?_⟩
  rw [h.fderiv]
  by_cases hji : j = i
  · subst hji; simp
  · simp [hji, EuclideanSpace.single_apply]

theorem pc_hasDerivAt_I0 {f : ℝ → ℂ} {f' : ℂ} {t : ℝ} (h : HasDerivAt f f' t) :
    HasDerivAt (fun t => pcI0 (f t)) (pcI0 f') t :=
  (LinearMap.toContinuousLinearMap pcI0).hasFDerivAt.comp_hasDerivAt t h

theorem pc_hasDerivAt_I1 {f : ℝ → ℂ} {f' : ℂ} {t : ℝ} (h : HasDerivAt f f' t) :
    HasDerivAt (fun t => pcI1 (f t)) (pcI1 f') t :=
  (LinearMap.toContinuousLinearMap pcI1).hasFDerivAt.comp_hasDerivAt t h

theorem pc_contDiff_prod {γ₁ γ₂ : ℝ → ℂ} (h₁ : ContDiff ℝ ∞ γ₁) (h₂ : ContDiff ℝ ∞ γ₂) :
    ContDiff ℝ ∞ (prodCurve γ₁ γ₂) := by
  have h0 : ContDiff ℝ ∞ (fun y : E 2 => y 0) :=
    (EuclideanSpace.proj (0 : Fin 2) : E 2 →L[ℝ] ℝ).contDiff
  have h1 : ContDiff ℝ ∞ (fun y : E 2 => y 1) :=
    (EuclideanSpace.proj (1 : Fin 2) : E 2 →L[ℝ] ℝ).contDiff
  rw [pc_prod_eq]
  exact ((LinearMap.toContinuousLinearMap pcI0).contDiff.comp (h₁.comp h0)).add
    ((LinearMap.toContinuousLinearMap pcI1).contDiff.comp (h₂.comp h1))

theorem pc_dX_prod {γ₁ γ₂ : ℝ → ℂ} (h₁ : ContDiff ℝ ∞ γ₁) (h₂ : ContDiff ℝ ∞ γ₂) (y : E 2) :
    dX (prodCurve γ₁ γ₂) y 0 = pcI0 (deriv γ₁ (y 0)) ∧
    dX (prodCurve γ₁ γ₂) y 1 = pcI1 (deriv γ₂ (y 1)) := by
  have d1 : HasDerivAt γ₁ (deriv γ₁ (y 0)) (y 0) :=
    ((h₁.differentiable (by simp)) _).hasDerivAt
  have d2 : HasDerivAt γ₂ (deriv γ₂ (y 1)) (y 1) :=
    ((h₂.differentiable (by simp)) _).hasDerivAt
  obtain ⟨hA, hA'⟩ := pc_coord_fderiv (fun t => pcI0 (γ₁ t)) _ 0 0 y (pc_hasDerivAt_I0 d1)
  obtain ⟨hB, hB'⟩ := pc_coord_fderiv (fun t => pcI1 (γ₂ t)) _ 1 0 y (pc_hasDerivAt_I1 d2)
  obtain ⟨-, hA1⟩ := pc_coord_fderiv (fun t => pcI0 (γ₁ t)) _ 0 1 y (pc_hasDerivAt_I0 d1)
  obtain ⟨-, hB1⟩ := pc_coord_fderiv (fun t => pcI1 (γ₂ t)) _ 1 1 y (pc_hasDerivAt_I1 d2)
  have hsum : fderiv ℝ (prodCurve γ₁ γ₂) y =
      fderiv ℝ (fun y : E 2 => pcI0 (γ₁ (y 0))) y + fderiv ℝ (fun y : E 2 => pcI1 (γ₂ (y 1))) y := by
    rw [pc_prod_eq]
    exact fderiv_add hA.differentiableAt hB.differentiableAt
  refine ⟨?_, ?_⟩
  · show fderiv ℝ (prodCurve γ₁ γ₂) y (e 0) = _
    rw [hsum]
    simp only [ContinuousLinearMap.add_apply, hA', hB']
    simp
  · show fderiv ℝ (prodCurve γ₁ γ₂) y (e 1) = _
    rw [hsum]
    simp only [ContinuousLinearMap.add_apply, hA1, hB1]
    simp

theorem pc_hess_prod {γ₁ γ₂ : ℝ → ℂ} (h₁ : ContDiff ℝ ∞ γ₁) (h₂ : ContDiff ℝ ∞ γ₂) (y : E 2) :
    fderiv ℝ (fderiv ℝ (prodCurve γ₁ γ₂)) y (e 0) (e 0) = pcI0 (deriv (deriv γ₁) (y 0)) ∧
    fderiv ℝ (fderiv ℝ (prodCurve γ₁ γ₂)) y (e 0) (e 1) = 0 ∧
    fderiv ℝ (fderiv ℝ (prodCurve γ₁ γ₂)) y (e 1) (e 1) = pcI1 (deriv (deriv γ₂) (y 1)) := by
  have hX := pc_contDiff_prod h₁ h₂
  have d1 : HasDerivAt (deriv γ₁) (deriv (deriv γ₁) (y 0)) (y 0) :=
    ((((contDiff_infty_iff_deriv.1 h₁).2).differentiable (by simp)) _).hasDerivAt
  have d2 : HasDerivAt (deriv γ₂) (deriv (deriv γ₂) (y 1)) (y 1) :=
    ((((contDiff_infty_iff_deriv.1 h₂).2).differentiable (by simp)) _).hasDerivAt
  have f0 : (fun y => dX (prodCurve γ₁ γ₂) y 0) = fun y : E 2 => pcI0 (deriv γ₁ (y 0)) :=
    funext fun y => (pc_dX_prod h₁ h₂ y).1
  have f1 : (fun y => dX (prodCurve γ₁ γ₂) y 1) = fun y : E 2 => pcI1 (deriv γ₂ (y 1)) :=
    funext fun y => (pc_dX_prod h₁ h₂ y).2
  have k0 := (pc_coord_fderiv (fun t => pcI0 (deriv γ₁ t)) _ 0 0 y (pc_hasDerivAt_I0 d1)).2
  have k1 := (pc_coord_fderiv (fun t => pcI1 (deriv γ₂ t)) _ 1 0 y (pc_hasDerivAt_I1 d2)).2
  have k0' := (pc_coord_fderiv (fun t => pcI0 (deriv γ₁ t)) _ 0 1 y (pc_hasDerivAt_I0 d1)).2
  have k1' := (pc_coord_fderiv (fun t => pcI1 (deriv γ₂ t)) _ 1 1 y (pc_hasDerivAt_I1 d2)).2
  refine ⟨?_, ?_, ?_⟩
  · rw [← fderiv_dX_eq hX, f0]; simpa using k0
  · rw [← fderiv_dX_eq hX, f1]; simpa using k1
  · rw [← fderiv_dX_eq hX, f1]; simpa using k1'

theorem gaussExt_prodCurve {γ₁ γ₂ : ℝ → ℂ} (h₁ : ContDiff ℝ ∞ γ₁) (h₂ : ContDiff ℝ ∞ γ₂)
    (hr₁ : ∀ s, deriv γ₁ s ≠ 0) (hr₂ : ∀ s, deriv γ₂ s ≠ 0) (y : E 2) :
    gaussExt (prodCurve γ₁ γ₂) y = 0 := by
  obtain ⟨e0, e1⟩ := pc_dX_prod h₁ h₂ y
  obtain ⟨H00, H01, H11⟩ := pc_hess_prod h₁ h₂ y
  set w1 := deriv γ₁ (y 0) with hw1
  set w2 := deriv γ₂ (y 1) with hw2
  have n1 : 0 < w1.re * w1.re + w1.im * w1.im := by
    have := Complex.normSq_pos.2 (hr₁ (y 0))
    rwa [Complex.normSq_apply] at this
  have n2 : 0 < w2.re * w2.re + w2.im * w2.im := by
    have := Complex.normSq_pos.2 (hr₂ (y 1))
    rwa [Complex.normSq_apply] at this
  have hm : metric (prodCurve γ₁ γ₂) y =
      Matrix.diagonal ![w1.re * w1.re + w1.im * w1.im, w2.re * w2.re + w2.im * w2.im] := by
    have h00 : ⟪dX (prodCurve γ₁ γ₂) y 0, dX (prodCurve γ₁ γ₂) y 0⟫ =
        w1.re * w1.re + w1.im * w1.im := by rw [e0, pc_inner00]
    have h01 : ⟪dX (prodCurve γ₁ γ₂) y 0, dX (prodCurve γ₁ γ₂) y 1⟫ = 0 := by
      rw [e0, e1, pc_inner01]
    have h10 : ⟪dX (prodCurve γ₁ γ₂) y 1, dX (prodCurve γ₁ γ₂) y 0⟫ = 0 := by
      rw [e0, e1, pc_inner10]
    have h11 : ⟪dX (prodCurve γ₁ γ₂) y 1, dX (prodCurve γ₁ γ₂) y 1⟫ =
        w2.re * w2.re + w2.im * w2.im := by rw [e1, pc_inner11]
    ext i j
    fin_cases i <;> fin_cases j
    · simpa [metric] using h00
    · simpa [metric] using h01
    · simpa [metric] using h10
    · simpa [metric] using h11
  have hd : ∀ i, (![w1.re * w1.re + w1.im * w1.im, w2.re * w2.re + w2.im * w2.im] : Fin 2 → ℝ) i ≠ 0 := by
    intro i; fin_cases i
    · exact n1.ne'
    · exact n2.ne'
  have hp := proj_diag hm hd
  have s00 : ∃ s, sff (prodCurve γ₁ γ₂) y 0 0 = pcI0 s := by
    refine ⟨deriv (deriv γ₁) (y 0) - ((w1.re * w1.re + w1.im * w1.im)⁻¹ *
      ((deriv (deriv γ₁) (y 0)).re * w1.re + (deriv (deriv γ₁) (y 0)).im * w1.im)) • w1, ?_⟩
    unfold sff
    rw [H00, perp, hp, Fin.sum_univ_two, e0, e1, pc_inner00, pc_inner01]
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one, mul_zero, zero_smul, add_zero]
    rw [map_sub, map_smul]
  have s11 : ∃ s, sff (prodCurve γ₁ γ₂) y 1 1 = pcI1 s := by
    refine ⟨deriv (deriv γ₂) (y 1) - ((w2.re * w2.re + w2.im * w2.im)⁻¹ *
      ((deriv (deriv γ₂) (y 1)).re * w2.re + (deriv (deriv γ₂) (y 1)).im * w2.im)) • w2, ?_⟩
    unfold sff
    rw [H11, perp, hp, Fin.sum_univ_two, e0, e1, pc_inner11, pc_inner10]
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one, mul_zero, zero_smul, zero_add]
    rw [map_sub, map_smul]
  have s01 : sff (prodCurve γ₁ γ₂) y 0 1 = 0 := by
    unfold sff
    rw [H01]
    exact (perpL (prodCurve γ₁ γ₂) y).map_zero
  obtain ⟨t0, ht0⟩ := s00
  obtain ⟨t1, ht1⟩ := s11
  unfold gaussExt
  rw [ht0, ht1, s01, pc_inner01]
  simp

end Product

/-! ### Gaussian curvature of `z(σ)ψ(τ)` -/

section Prof

variable {a b a1 b1 a2 b2 : ℝ → ℝ} {p p1 p2 : ℝ → Amb 2} {v η : ℝ}

/-- The vector `α q + β Jq + γ r + δ Jr`. -/
def pcF (q r : Amb 2) (α β γ δ : ℝ) : Amb 2 := cv α β q + cv γ δ r

theorem pc_inner_F (F : IsLegFrame p p1 v) (τ α β γ δ α' β' γ' δ' : ℝ) :
    ⟪pcF (p τ) (p1 τ) α β γ δ, pcF (p τ) (p1 τ) α' β' γ' δ'⟫ =
      (α * α' + β * β') + v * (γ * γ' + δ * δ') := by
  simp only [pcF, inner_add_left, inner_add_right, inner_cv_cv, F.norm, F.speed, F.orth, F.orth',
    F.leg, F.leg', inner_self_J]
  ring

theorem pc_perp_prof (F : IsLegFrame p p1 v) (ha : ∀ s, HasDerivAt a (a1 s) s)
    (hb : ∀ s, HasDerivAt b (b1 s) s) (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (x : E 2) (hv : v ≠ 0)
    (hR : a (x 0) ^ 2 + b (x 0) ^ 2 ≠ 0) (hQ : a1 (x 0) ^ 2 + b1 (x 0) ^ 2 ≠ 0)
    (α β γ δ : ℝ) :
    perp (prof a b p) x (pcF (p (x 1)) (p1 (x 1)) α β γ δ) =
      pcF (p (x 1)) (p1 (x 1))
        (α - ((a1 (x 0) ^ 2 + b1 (x 0) ^ 2)⁻¹ * (α * a1 (x 0) + β * b1 (x 0))) * a1 (x 0))
        (β - ((a1 (x 0) ^ 2 + b1 (x 0) ^ 2)⁻¹ * (α * a1 (x 0) + β * b1 (x 0))) * b1 (x 0))
        (γ - ((v * (a (x 0) ^ 2 + b (x 0) ^ 2))⁻¹ * (v * (γ * a (x 0) + δ * b (x 0)))) * a (x 0))
        (δ - ((v * (a (x 0) ^ 2 + b (x 0) ^ 2))⁻¹ * (v * (γ * a (x 0) + δ * b (x 0)))) * b (x 0)) := by
  have hm := metric_prof F ha hb hp x
  have hd : ∀ i, (![a1 (x 0) ^ 2 + b1 (x 0) ^ 2, v * (a (x 0) ^ 2 + b (x 0) ^ 2)] : Fin 2 → ℝ) i ≠ 0 := by
    intro i; fin_cases i
    · simpa using hQ
    · simpa using mul_ne_zero hv hR
  have e0 : cv (a1 (x 0)) (b1 (x 0)) (p (x 1)) = pcF (p (x 1)) (p1 (x 1)) (a1 (x 0)) (b1 (x 0)) 0 0 := by
    simp [pcF, cv]
  have e1 : cv (a (x 0)) (b (x 0)) (p1 (x 1)) = pcF (p (x 1)) (p1 (x 1)) 0 0 (a (x 0)) (b (x 0)) := by
    simp [pcF, cv]
  have i0 : ⟪pcF (p (x 1)) (p1 (x 1)) α β γ δ, pcF (p (x 1)) (p1 (x 1)) (a1 (x 0)) (b1 (x 0)) 0 0⟫ =
      α * a1 (x 0) + β * b1 (x 0) := by rw [pc_inner_F F]; ring
  have i1 : ⟪pcF (p (x 1)) (p1 (x 1)) α β γ δ, pcF (p (x 1)) (p1 (x 1)) 0 0 (a (x 0)) (b (x 0))⟫ =
      v * (γ * a (x 0) + δ * b (x 0)) := by rw [pc_inner_F F]; ring
  unfold perp
  rw [proj_diag hm hd, Fin.sum_univ_two, dX_prof_zero ha hb hp, dX_prof_one ha hb hp, e0, e1, i0, i1]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one]
  unfold pcF cv
  module

theorem pc_gaussExt_prof (F : IsLegFrame p p1 v) (hv : v ≠ 0)
    (ha : ∀ s, HasDerivAt a (a1 s) s) (hb : ∀ s, HasDerivAt b (b1 s) s)
    (ha1 : ∀ s, HasDerivAt a1 (a2 s) s) (hb1 : ∀ s, HasDerivAt b1 (b2 s) s)
    (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (hp1 : ∀ τ, HasDerivAt p1 (p2 τ) τ)
    (hη : ∀ τ, p2 τ = (-v) • p τ + η • J (p1 τ)) (hX : ContDiff ℝ ∞ (prof a b p)) (x : E 2)
    (hR : a (x 0) ^ 2 + b (x 0) ^ 2 ≠ 0) (hQ : a1 (x 0) ^ 2 + b1 (x 0) ^ 2 ≠ 0) :
    gaussExt (prof a b p) x =
      ((a1 (x 0) * b2 (x 0) - b1 (x 0) * a2 (x 0)) * (a (x 0) * b1 (x 0) - b (x 0) * a1 (x 0)) *
          (a (x 0) ^ 2 + b (x 0) ^ 2) -
        (a (x 0) * b1 (x 0) - b (x 0) * a1 (x 0)) ^ 2 * (a1 (x 0) ^ 2 + b1 (x 0) ^ 2)) /
      ((a1 (x 0) ^ 2 + b1 (x 0) ^ 2) ^ 2 * (a (x 0) ^ 2 + b (x 0) ^ 2) ^ 2) := by
  have f0 : (fun y => dX (prof a b p) y 0) = prof a1 b1 p :=
    funext fun y => dX_prof_zero ha hb hp y
  have f1 : (fun y => dX (prof a b p) y 1) = prof a b p1 :=
    funext fun y => dX_prof_one ha hb hp y
  have D00 : fderiv ℝ (fderiv ℝ (prof a b p)) x (e 0) (e 0) = cv (a2 (x 0)) (b2 (x 0)) (p (x 1)) := by
    rw [← fderiv_dX_eq hX, f0, fderiv_prof_apply (x := x) (ha1 _) (hb1 _) (hp _), e_zero_zero,
      e_zero_one]
    simp
  have D01 : fderiv ℝ (fderiv ℝ (prof a b p)) x (e 0) (e 1) =
      cv (a1 (x 0)) (b1 (x 0)) (p1 (x 1)) := by
    rw [← fderiv_dX_eq hX, f1, fderiv_prof_apply (x := x) (ha _) (hb _) (hp1 _), e_zero_zero,
      e_zero_one]
    simp
  have D11 : fderiv ℝ (fderiv ℝ (prof a b p)) x (e 1) (e 1) = cv (a (x 0)) (b (x 0)) (p2 (x 1)) := by
    rw [← fderiv_dX_eq hX, f1, fderiv_prof_apply (x := x) (ha _) (hb _) (hp1 _), e_one_zero,
      e_one_one]
    simp
  have c00 : cv (a2 (x 0)) (b2 (x 0)) (p (x 1)) =
      pcF (p (x 1)) (p1 (x 1)) (a2 (x 0)) (b2 (x 0)) 0 0 := by simp [pcF, cv]
  have c01 : cv (a1 (x 0)) (b1 (x 0)) (p1 (x 1)) =
      pcF (p (x 1)) (p1 (x 1)) 0 0 (a1 (x 0)) (b1 (x 0)) := by simp [pcF, cv]
  have c11 : cv (a (x 0)) (b (x 0)) (p2 (x 1)) = pcF (p (x 1)) (p1 (x 1)) (-v * a (x 0))
      (-v * b (x 0)) (-η * b (x 0)) (η * a (x 0)) := by
    rw [hη]
    simp only [pcF, cv, map_add, map_smul, J_J]
    module
  have hm := metric_prof F ha hb hp x
  unfold gaussExt sff
  rw [D00, D01, D11, c00, c01, c11, pc_perp_prof F ha hb hp x hv hR hQ,
    pc_perp_prof F ha hb hp x hv hR hQ, pc_perp_prof F ha hb hp x hv hR hQ,
    ← real_inner_self_eq_norm_sq, pc_inner_F F, pc_inner_F F, hm, Matrix.det_diagonal,
    Fin.prod_univ_two]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one]
  have hv' := hv
  field_simp
  ring

end Prof

/-! ### The tori -/

section Torus

open TorusN

theorem pc_S_alg (s c P D : ℝ) (hD : D ≠ 0) (hsc : s ^ 2 + c ^ 2 = 1) :
    (-(P / D * s)) * ((-(P / D * s)) * (P / D * c) + (P / D * c) * (-(P / D * s)) +
        ((2 * P ^ 2 * s / D ^ 2) * c - (P / D) * s)) -
      (P / D * c) * ((-(P / D * s)) * (-(P / D * s)) - (P / D * c) * (P / D * c) +
        ((2 * P ^ 2 * s / D ^ 2) * (-s) - (P / D) * c)) =
      P ^ 3 * c / D ^ 3 + P ^ 2 / D ^ 2 := by
  field_simp
  linear_combination (P^3*c + P^2 * D) * hsc

theorem tn_qd_re (N : ℕ) (σ : ℝ) : (tnqd N σ).re =
    (2 * PN N ^ 2 * Real.sin σ / DN N σ ^ 2) * (-Real.sin σ) - (PN N / DN N σ) * Real.cos σ := by
  simp only [tnqd, Complex.sub_re, Complex.mul_re, Complex.mul_im, Complex.ofReal_re,
    Complex.ofReal_im, Complex.I_re, Complex.I_im, tn_E_re, tn_E_im]
  ring

theorem tn_qd_im (N : ℕ) (σ : ℝ) : (tnqd N σ).im =
    (2 * PN N ^ 2 * Real.sin σ / DN N σ ^ 2) * Real.cos σ - (PN N / DN N σ) * Real.sin σ := by
  simp only [tnqd, Complex.sub_im, Complex.mul_re, Complex.mul_im, Complex.ofReal_re,
    Complex.ofReal_im, Complex.I_re, Complex.I_im, tn_E_re, tn_E_im]
  ring

theorem pc_S {N : ℕ} (hN : 0 < N) (σ : ℝ) :
    tna1 N σ * tnb2 N σ - tnb1 N σ * tna2 N σ =
      PN N ^ 3 * Real.cos σ / DN N σ ^ 2 + PN N ^ 2 / DN N σ := by
  have hD := tn_D_ne hN σ
  have key : ∀ z q d : ℂ, (z * q).re * (z * (q ^ 2 + d)).im - (z * q).im * (z * (q ^ 2 + d)).re =
      (z.re ^ 2 + z.im ^ 2) * (q.re * (q.re * q.im + q.im * q.re + d.im) -
        q.im * (q.re * q.re - q.im * q.im + d.re)) := by
    intro z q d
    simp only [Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im, sq]
    ring
  unfold tna1 tnb2 tnb1 tna2
  rw [key]
  have h1 := tn_a_sq_add_b_sq hN σ
  unfold tna tnb at h1
  rw [h1, tn_q_re, tn_q_im, tn_qd_re, tn_qd_im,
    pc_S_alg (Real.sin σ) (Real.cos σ) (PN N) (DN N σ) hD (Real.sin_sq_add_cos_sq σ)]
  field_simp

theorem gaussExt_torusN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2) :
    gaussExt (torusN N m₁ m₂) x = Real.cos (x 0) / PN N := by
  have F := Torus.isLegFrame_psi hm₁ hm₂
  have hD := tn_D_ne hN (x 0)
  have hP := (tn_P_pos hN).ne'
  have h := pc_gaussExt_prof (a := tna N) (b := tnb N) (a1 := tna1 N) (b1 := tnb1 N)
    (a2 := tna2 N) (b2 := tnb2 N) (p := Torus.psi m₁ m₂) (p1 := Torus.psi1 m₁ m₂)
    (p2 := Torus.psi2 m₁ m₂) (v := m₁ * m₂) (η := m₁ - m₂) F (mul_pos hm₁ hm₂).ne'
    (tn_hasDerivAt_a hN) (tn_hasDerivAt_b hN) (tn_hasDerivAt_a1 hN) (tn_hasDerivAt_b1 hN)
    (Torus.hasDerivAt_psi m₁ m₂) (Torus.hasDerivAt_psi1 m₁ m₂)
    (fun τ => Torus.psi2_eq m₁ m₂ τ) (nc_contDiff_torusN hN m₁ m₂) x (tn_a_sq_ne hN _)
    (tn_a1_sq_ne hN _)
  rw [torusN_eq, h, pc_S hN, tn_a_mul_b1_sub hN, tn_a1_sq_add_b1_sq hN, tn_a_sq_add_b_sq hN]
  have hP2 := tn_P_sq N
  field_simp
  ring

theorem torusN_not_congruent_prodCurve {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁)
    (hm₂ : 0 < m₂) :
    ¬ ∃ (U : Amb 2 →ₗᵢ[ℝ] Amb 2) (a : Amb 2) (ψ : E 2 → E 2) (γ₁ γ₂ : ℝ → ℂ),
      ContDiff ℝ ∞ ψ ∧ (∀ y, Function.Bijective (fderiv ℝ ψ y)) ∧ Function.Surjective ψ ∧
      ContDiff ℝ ∞ γ₁ ∧ ContDiff ℝ ∞ γ₂ ∧ (∀ s, deriv γ₁ s ≠ 0) ∧ (∀ s, deriv γ₂ s ≠ 0) ∧
      ∀ y, torusN N m₁ m₂ (ψ y) = a + U (prodCurve γ₁ γ₂ y) := by
  rintro ⟨U, a, ψ, γ₁, γ₂, hψ, hψi, hs, h₁, h₂, hr₁, hr₂, h⟩
  obtain ⟨y, hy⟩ := hs (pt 0 0)
  have hfun : (torusN N m₁ m₂ ∘ ψ) = fun y => a + U (prodCurve γ₁ γ₂ y) := funext h
  have e1 := gaussExt_comp_reparam (nc_contDiff_torusN hN m₁ m₂)
    (fun x => ((torusN_self_shrinker hN hm₁ hm₂).1 x).1) hψ hψi y
  rw [hfun, gaussExt_comp_isometry U a (pc_contDiff_prod h₁ h₂), gaussExt_prodCurve h₁ h₂ hr₁ hr₂,
    hy, gaussExt_torusN hN hm₁ hm₂, pt_zero, Real.cos_zero] at e1
  have hP := tn_P_pos hN
  have : (1 : ℝ) / PN N ≠ 0 := by positivity
  exact this e1.symm

end Torus

/-- info: 'Whitney.gaussExt_comp_isometry' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms gaussExt_comp_isometry

/-- info: 'Whitney.gaussExt_comp_reparam' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms gaussExt_comp_reparam

/-- info: 'Whitney.gaussExt_prodCurve' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms gaussExt_prodCurve

/-- info: 'Whitney.gaussExt_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms gaussExt_torusN

/-- info: 'Whitney.torusN_not_congruent_prodCurve' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_not_congruent_prodCurve

end Whitney
