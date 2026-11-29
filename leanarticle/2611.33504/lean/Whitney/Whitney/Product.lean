import Whitney.Smooth
import Whitney.Criterion

/-!
# Products of immersions

The flow splits over Cartesian products: for a finite family of immersions `X k : ℝ^{ι k} → ℂ^{ν k}`
the product `prodImm X : ℝ^{Σ ι} → ℂ^{Σ ν}`, `x ↦ ∑ k, emb k (X k (res k x))`, has block diagonal metric,
and its mean curvature, flow potential, flow velocity and normal part are the sums of those of the
factors. Hence a product of self-shrinkers with a common constant is a self-shrinker, and (when every
factor has a nonzero normal part somewhere) conversely the constants must agree.
-/

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

section Single

variable {ι' ν' : Type*} [Fintype ι'] [DecidableEq ι'] [Fintype ν']

/-- The vector field `√det g • gⁱʲ ∂ⱼX` (index `i = a`) whose divergence defines the mean curvature. -/
def hfn (Y : EI ι' → AmbI ν') (a : ι') (z : EI ι') : AmbI ν' :=
  √(metric Y z).det • ∑ b, (metric Y z)⁻¹ a b • dX Y z b

theorem meanCurv_eq_hfn (Y : EI ι' → AmbI ν') (z : EI ι') :
    meanCurv Y z = (√(metric Y z).det)⁻¹ • ∑ a, fderiv ℝ (hfn Y a) z (e a) := rfl

theorem contDiff_hfn {Y : EI ι' → AmbI ν'} (hY : ContDiff ℝ ∞ Y) (hI : ∀ y, IsImmersionAt Y y)
    (a : ι') : ContDiff ℝ ∞ (hfn Y a) :=
  (contDiff_sqrt_det_metric hY hI).smul
    (ContDiff.sum fun b _ => (contDiff_inv_metric_apply hY hI a b).smul (contDiff_dX hY b))

end Single

variable {κ : Type*} [Fintype κ] [DecidableEq κ] {ι ν : κ → Type*}
  [∀ k, Fintype (ι k)] [∀ k, DecidableEq (ι k)] [∀ k, Fintype (ν k)] [∀ k, DecidableEq (ν k)]

/-! ### Restriction and inclusion of factors -/

/-- The restriction `ℝ^{Σ ι} → ℝ^{ι k}` to the `k`-th factor, as a linear map. -/
def resL (k : κ) : EI (Σ k, ι k) →ₗ[ℝ] EI (ι k) where
  toFun x := WithLp.toLp 2 fun i => x ⟨k, i⟩
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- The restriction `ℝ^{Σ ι} → ℝ^{ι k}` to the `k`-th factor: `(res k x) i = x ⟨k, i⟩`. -/
def res (k : κ) : EI (Σ k, ι k) →L[ℝ] EI (ι k) := LinearMap.toContinuousLinearMap (resL k)

@[simp] theorem res_apply (k : κ) (x : EI (Σ k, ι k)) (i : ι k) : res k x i = x ⟨k, i⟩ := rfl

/-- The coordinates of the `k`-th factor of `ℂ^{Σ ν}`, as a linear map. -/
def retL (k : κ) : AmbI (Σ k, ν k) →ₗ[ℝ] AmbI (ν k) where
  toFun u := WithLp.toLp 2 (Sum.elim (fun j => u (Sum.inl ⟨k, j⟩)) fun j => u (Sum.inr ⟨k, j⟩))
  map_add' _ _ := by ext s; cases s <;> rfl
  map_smul' _ _ := by ext s; cases s <;> rfl

/-- The projection `ℂ^{Σ ν} → ℂ^{ν k}` onto the `k`-th factor (the adjoint of `emb k`). -/
def ret (k : κ) : AmbI (Σ k, ν k) →L[ℝ] AmbI (ν k) := LinearMap.toContinuousLinearMap (retL k)

@[simp] theorem ret_inl (k : κ) (u : AmbI (Σ k, ν k)) (j : ν k) :
    ret k u (Sum.inl j) = u (Sum.inl ⟨k, j⟩) := rfl

@[simp] theorem ret_inr (k : κ) (u : AmbI (Σ k, ν k)) (j : ν k) :
    ret k u (Sum.inr j) = u (Sum.inr ⟨k, j⟩) := rfl

/-- The inclusion `ℂ^{ν k} ⊂ ℂ^{Σ ν}` of the `k`-th factor. -/
def emb (k : κ) : AmbI (ν k) →L[ℝ] AmbI (Σ k, ν k) :=
  (∑ j, (EuclideanSpace.proj (Sum.inl j : ν k ⊕ ν k)).smulRight
      (EuclideanSpace.single (Sum.inl (⟨k, j⟩ : Σ k, ν k)) (1 : ℝ))) +
    ∑ j, (EuclideanSpace.proj (Sum.inr j : ν k ⊕ ν k)).smulRight
      (EuclideanSpace.single (Sum.inr (⟨k, j⟩ : Σ k, ν k)) (1 : ℝ))

theorem emb_apply (k : κ) (v : AmbI (ν k)) :
    emb k v = ∑ j, v (Sum.inl j) • EuclideanSpace.single (Sum.inl (⟨k, j⟩ : Σ k, ν k)) (1 : ℝ) +
      ∑ j, v (Sum.inr j) • EuclideanSpace.single (Sum.inr (⟨k, j⟩ : Σ k, ν k)) (1 : ℝ) := by
  simp [emb]

theorem emb_inl_same (k : κ) (v : AmbI (ν k)) (j : ν k) :
    emb k v (Sum.inl ⟨k, j⟩) = v (Sum.inl j) := by
  simp [emb_apply, Pi.single_apply]

theorem emb_inr_same (k : κ) (v : AmbI (ν k)) (j : ν k) :
    emb k v (Sum.inr ⟨k, j⟩) = v (Sum.inr j) := by
  simp [emb_apply, Pi.single_apply]

theorem emb_inl_ne {k l : κ} (h : l ≠ k) (v : AmbI (ν k)) (j : ν l) :
    emb k v (Sum.inl ⟨l, j⟩) = 0 := by
  simp [emb_apply, Pi.single_apply, h.symm]

theorem emb_inr_ne {k l : κ} (h : l ≠ k) (v : AmbI (ν k)) (j : ν l) :
    emb k v (Sum.inr ⟨l, j⟩) = 0 := by
  simp [emb_apply, Pi.single_apply, h.symm]

theorem ret_emb_same (k : κ) (v : AmbI (ν k)) : ret k (emb k v) = v := by
  ext s
  cases s <;> simp [emb_inl_same, emb_inr_same]

theorem ret_emb_ne {k l : κ} (h : k ≠ l) (v : AmbI (ν l)) : ret k (emb l v) = 0 := by
  ext s
  cases s <;> simp [emb_inl_ne h, emb_inr_ne h]

theorem inner_emb_left (k : κ) (v : AmbI (ν k)) (u : AmbI (Σ k, ν k)) :
    ⟪emb k v, u⟫ = ⟪v, ret k u⟫ := by
  rw [emb_apply, inner_add_left]
  simp only [sum_inner, real_inner_smul_left, EuclideanSpace.inner_single_left, conj_trivial,
    one_mul]
  simp only [PiLp.inner_apply, Fintype.sum_sum_type, ret_inl, ret_inr, RCLike.inner_apply,
    conj_trivial]
  congr 1 <;> exact Finset.sum_congr rfl fun j _ => by ring

theorem inner_emb_emb_same (k : κ) (v w : AmbI (ν k)) : ⟪emb k v, emb k w⟫ = ⟪v, w⟫ := by
  rw [inner_emb_left, ret_emb_same]

theorem inner_emb_emb_ne {k l : κ} (h : k ≠ l) (v : AmbI (ν k)) (w : AmbI (ν l)) :
    ⟪emb k v, emb l w⟫ = 0 := by
  rw [inner_emb_left, ret_emb_ne h, inner_zero_right]

theorem J_emb (k : κ) (v : AmbI (ν k)) : J (emb k v) = emb k (J v) := by
  ext s
  rcases s with ⟨l, j⟩ | ⟨l, j⟩
  · by_cases h : l = k
    · subst h; simp [emb_inl_same, emb_inr_same]
    · simp [emb_inl_ne h, emb_inr_ne h]
  · by_cases h : l = k
    · subst h; simp [emb_inl_same, emb_inr_same]
    · simp [emb_inl_ne h, emb_inr_ne h]

theorem ret_sum_emb (l : κ) (v : ∀ k, AmbI (ν k)) : ret l (∑ k, emb k (v k)) = v l := by
  rw [map_sum, Finset.sum_eq_single l]
  · exact ret_emb_same l _
  · intro k _ hk; exact ret_emb_ne hk.symm _
  · simp

/-- The inclusions of the factors are jointly injective. -/
theorem sum_emb_eq_iff (v w : ∀ k, AmbI (ν k)) :
    ∑ k, emb k (v k) = ∑ k, emb k (w k) ↔ ∀ k, v k = w k := by
  refine ⟨fun h l => ?_, fun h => Finset.sum_congr rfl fun k _ => by rw [h k]⟩
  rw [← ret_sum_emb l v, h, ret_sum_emb]

theorem res_single_same (k : κ) (i : ι k) : res k (e (⟨k, i⟩ : Σ k, ι k)) = e i := by
  ext j
  simp [Pi.single_apply]

theorem res_single_ne {k l : κ} (h : l ≠ k) (i : ι k) : res l (e (⟨k, i⟩ : Σ k, ι k)) = 0 := by
  ext j
  simp [Pi.single_apply, h]

/-! ### Block matrices -/

theorem det_blockDiagonal' (M : ∀ k, Matrix (ι k) (ι k) ℝ) :
    (blockDiagonal' M).det = ∏ k, (M k).det := by
  letI : LinearOrder κ := LinearOrder.lift' (Fintype.equivFin κ) (Equiv.injective _)
  rw [(blockTriangular_blockDiagonal' M).det_fintype]
  refine Finset.prod_congr rfl fun k _ => ?_
  rw [← Matrix.det_reindex_self (Equiv.sigmaSubtype k)]
  congr 1
  ext i j
  simp [Matrix.reindex_apply, Matrix.toSquareBlock_def, Equiv.sigmaSubtype]

theorem inv_blockDiagonal' (M : ∀ k, Matrix (ι k) (ι k) ℝ) (h : ∀ k, IsUnit (M k).det) :
    (blockDiagonal' M)⁻¹ = blockDiagonal' fun k => (M k)⁻¹ := by
  refine Matrix.inv_eq_left_inv ?_
  have h1 : (fun k => (M k)⁻¹ * M k) = 1 := funext fun k => Matrix.nonsing_inv_mul _ (h k)
  rw [← blockDiagonal'_mul, h1, blockDiagonal'_one]

theorem sum_blockDiag_smul {M : Type*} [AddCommMonoid M] [Module ℝ M]
    (B : ∀ k, Matrix (ι k) (ι k) ℝ) (W : (Σ k, ι k) → M) (k : κ) (a : ι k) :
    ∑ j, blockDiagonal' B ⟨k, a⟩ j • W j = ∑ b, B k a b • W ⟨k, b⟩ := by
  rw [Fintype.sum_sigma, Finset.sum_eq_single k]
  · simp
  · intro l _ hl
    exact Finset.sum_eq_zero fun b _ => by rw [blockDiagonal'_apply_ne B a b hl.symm, zero_smul]
  · simp

theorem sum_blockDiag_mul_smul {M : Type*} [AddCommMonoid M] [Module ℝ M]
    (B : ∀ k, Matrix (ι k) (ι k) ℝ) (c : ℝ) (W : (Σ k, ι k) → M) (k : κ) (a : ι k) :
    ∑ j, (blockDiagonal' B ⟨k, a⟩ j * c) • W j = ∑ b, (B k a b * c) • W ⟨k, b⟩ := by
  rw [Fintype.sum_sigma, Finset.sum_eq_single k]
  · simp
  · intro l _ hl
    exact Finset.sum_eq_zero fun b _ => by
      rw [blockDiagonal'_apply_ne B a b hl.symm, zero_mul, zero_smul]
  · simp

theorem sum_blockDiag_mul (B : ∀ k, Matrix (ι k) (ι k) ℝ) (f : (Σ k, ι k) → ℝ) (k : κ) (a : ι k) :
    ∑ j, blockDiagonal' B ⟨k, a⟩ j * f j = ∑ b, B k a b * f ⟨k, b⟩ := by
  simpa only [smul_eq_mul] using sum_blockDiag_smul B f k a

/-! ### The product immersion -/

/-- The product of a family of immersions: `x ↦ ∑ k, emb k (X k (res k x))`. -/
def prodImm (X : ∀ k, EI (ι k) → AmbI (ν k)) (x : EI (Σ k, ι k)) : AmbI (Σ k, ν k) :=
  ∑ k, emb k (X k (res k x))

variable {X : ∀ k, EI (ι k) → AmbI (ν k)} {x : EI (Σ k, ι k)}

theorem fderiv_sum_res {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    (G : ∀ k, EI (ι k) → F) (hG : ∀ m, DifferentiableAt ℝ (G m) (res m x)) (k : κ) (a : ι k) :
    fderiv ℝ (fun y => ∑ m, G m (res m y)) x (e (⟨k, a⟩ : Σ k, ι k)) =
      fderiv ℝ (G k) (res k x) (e a) := by
  have h : ∀ m ∈ (Finset.univ : Finset κ), HasFDerivAt (fun y => G m (res m y))
      ((fderiv ℝ (G m) (res m x)).comp (res m)) x := fun m _ =>
    (hG m).hasFDerivAt.comp x (res m).hasFDerivAt
  rw [(HasFDerivAt.fun_sum h).fderiv, ContinuousLinearMap.sum_apply, Finset.sum_eq_single k]
  · simp [res_single_same]
  · intro m _ hm; simp [res_single_ne hm]
  · simp

theorem fderiv_sum_emb (F : ∀ k, EI (ι k) → AmbI (ν k))
    (hF : ∀ m, DifferentiableAt ℝ (F m) (res m x)) (k : κ) (a : ι k) :
    fderiv ℝ (fun y => ∑ m, emb m (F m (res m y))) x (e (⟨k, a⟩ : Σ k, ι k)) =
      emb k (fderiv ℝ (F k) (res k x) (e a)) := by
  rw [fderiv_sum_res (fun m z => emb m (F m z))
    (fun m => (emb m).differentiableAt.comp _ (hF m)) k a]
  have h := ((emb k).hasFDerivAt.comp (res k x) (hF k).hasFDerivAt).fderiv
  exact congrArg (fun L => L (e a)) h

theorem contDiff_res (l : κ) : ContDiff ℝ ∞ (res (ι := ι) l : EI (Σ k, ι k) → EI (ι l)) :=
  (res (ι := ι) l).contDiff

theorem diffAt_of_contDiff (hX : ∀ k, ContDiff ℝ ∞ (X k)) (m : κ) (z : EI (ι m)) :
    DifferentiableAt ℝ (X m) z :=
  (hX m).differentiable (by simp) z

theorem dX_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) (x : EI (Σ k, ι k)) (k : κ) (i : ι k) :
    dX (prodImm X) x ⟨k, i⟩ = emb k (dX (X k) (res k x) i) :=
  fderiv_sum_emb X (fun m => diffAt_of_contDiff hX m _) k i

theorem metric_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) (x : EI (Σ k, ι k)) :
    metric (prodImm X) x = blockDiagonal' fun k => metric (X k) (res k x) := by
  ext p q
  obtain ⟨k, a⟩ := p
  obtain ⟨l, b⟩ := q
  by_cases h : k = l
  · subst h
    simp only [metric, Matrix.of_apply, dX_prodImm hX, inner_emb_emb_same,
      blockDiagonal'_apply_eq]
  · simp only [metric, Matrix.of_apply, dX_prodImm hX, inner_emb_emb_ne h,
      blockDiagonal'_apply_ne _ _ _ h]

theorem inv_metric_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k))
    (hI : ∀ k, IsImmersionAt (X k) (res k x)) :
    (metric (prodImm X) x)⁻¹ = blockDiagonal' fun k => (metric (X k) (res k x))⁻¹ := by
  rw [metric_prodImm hX, inv_blockDiagonal']
  exact fun k => isUnit_det_metric (hI k)

theorem det_metric_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) (x : EI (Σ k, ι k)) :
    (metric (prodImm X) x).det = ∏ k, (metric (X k) (res k x)).det := by
  rw [metric_prodImm hX, det_blockDiagonal']

theorem sqrt_det_metric_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k))
    (hI : ∀ k, IsImmersionAt (X k) (res k x)) :
    √(metric (prodImm X) x).det = ∏ k, √(metric (X k) (res k x)).det := by
  rw [det_metric_prodImm hX, Real.sqrt_prod _ fun k _ => (posDef_metric (hI k)).det_pos.le]

/-- The product of immersions is an immersion. -/
theorem isImmersionAt_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k))
    (hI : ∀ k, IsImmersionAt (X k) (res k x)) : IsImmersionAt (prodImm X) x := by
  unfold IsImmersionAt
  refine Fintype.linearIndependent_iff.2 fun g hg => ?_
  have h1 : ∑ p, g p • dX (prodImm X) x p = ∑ k, emb k (∑ i, g ⟨k, i⟩ • dX (X k) (res k x) i) := by
    rw [Fintype.sum_sigma]
    refine Finset.sum_congr rfl fun k _ => ?_
    simp [dX_prodImm hX, map_sum, map_smul]
  rw [h1] at hg
  have h2 : ∑ k, emb k (∑ i, g ⟨k, i⟩ • dX (X k) (res k x) i) = ∑ k, emb k (0 : AmbI (ν k)) := by
    rw [hg]; simp
  have h3 := (sum_emb_eq_iff _ _).1 h2
  rintro ⟨k, i⟩
  exact Fintype.linearIndependent_iff.1 (hI k) (fun i => g ⟨k, i⟩) (h3 k) i

theorem isLagrangianAt_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k))
    (hL : ∀ k, IsLagrangianAt (X k) (res k x)) : IsLagrangianAt (prodImm X) x := by
  rintro ⟨k, a⟩ ⟨l, b⟩
  by_cases h : k = l
  · subst h
    simp only [dX_prodImm hX, J_emb, inner_emb_emb_same]
    exact hL k a b
  · simp only [dX_prodImm hX, J_emb, inner_emb_emb_ne h]

theorem contDiff_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) : ContDiff ℝ ∞ (prodImm X) := by
  unfold prodImm
  exact ContDiff.sum fun k _ => (emb k).contDiff.comp ((hX k).comp (res k).contDiff)

/-! ### Mean curvature -/

theorem hfn_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) (hI : ∀ k y, IsImmersionAt (X k) y)
    (y : EI (Σ k, ι k)) (k : κ) (a : ι k) :
    hfn (prodImm X) ⟨k, a⟩ y = (∏ l ∈ Finset.univ.erase k, √(metric (X l) (res l y)).det) •
      emb k (hfn (X k) a (res k y)) := by
  have hIy : ∀ l, IsImmersionAt (X l) (res l y) := fun l => hI l _
  unfold hfn
  rw [sqrt_det_metric_prodImm hX hIy, inv_metric_prodImm hX hIy,
    sum_blockDiag_smul (fun l => (metric (X l) (res l y))⁻¹) (dX (prodImm X) y) k a]
  have h1 : ∑ b, (metric (X k) (res k y))⁻¹ a b • dX (prodImm X) y ⟨k, b⟩ =
      emb k (∑ b, (metric (X k) (res k y))⁻¹ a b • dX (X k) (res k y) b) := by
    simp [dX_prodImm hX, map_sum, map_smul]
  rw [h1, ← Finset.mul_prod_erase Finset.univ (fun l => √(metric (X l) (res l y)).det)
    (Finset.mem_univ k), map_smul, smul_smul, mul_comm]

theorem fderiv_hfn_prod (hX : ∀ k, ContDiff ℝ ∞ (X k)) (hI : ∀ k y, IsImmersionAt (X k) y)
    (x : EI (Σ k, ι k)) (k : κ) (a : ι k) :
    fderiv ℝ (hfn (prodImm X) ⟨k, a⟩) x (e (⟨k, a⟩ : Σ k, ι k)) =
      (∏ l ∈ Finset.univ.erase k, √(metric (X l) (res l x)).det) •
        emb k (fderiv ℝ (hfn (X k) a) (res k x) (e a)) := by
  obtain ⟨A, hA⟩ : ∃ A : EI (Σ k, ι k) → ℝ,
      ∀ y, A y = ∏ l ∈ Finset.univ.erase k, √(metric (X l) (res l y)).det := ⟨_, fun _ => rfl⟩
  rw [← hA x]
  have hfun : hfn (prodImm X) ⟨k, a⟩ = fun y => A y • emb k (hfn (X k) a (res k y)) :=
    funext fun y => by rw [hA, hfn_prodImm hX hI]
  have hAc : ContDiff ℝ ∞ A := by
    have : A = fun y => ∏ l ∈ Finset.univ.erase k, √(metric (X l) (res l y)).det := funext hA
    rw [this]
    refine contDiff_prod fun l _ => ?_
    exact (contDiff_sqrt_det_metric (hX l) (hI l)).comp (contDiff_res l)
  have hAd : DifferentiableAt ℝ A x := hAc.differentiable (by simp) x
  have hhk : DifferentiableAt ℝ (hfn (X k) a) (res k x) :=
    (contDiff_hfn (hX k) (hI k) a).differentiable (by simp) _
  have hB : HasFDerivAt (fun y => emb k (hfn (X k) a (res k y)))
      ((emb k).comp ((fderiv ℝ (hfn (X k) a) (res k x)).comp (res k))) x :=
    (emb k).hasFDerivAt.comp x (hhk.hasFDerivAt.comp x (res k).hasFDerivAt)
  have hA0 : fderiv ℝ A x (e (⟨k, a⟩ : Σ k, ι k)) = 0 := by
    have hL : HasDerivAt (fun t : ℝ => x + t • e (⟨k, a⟩ : Σ k, ι k)) (e (⟨k, a⟩ : Σ k, ι k)) 0 := by
      simpa using ((hasDerivAt_id (0 : ℝ)).smul_const (e (⟨k, a⟩ : Σ k, ι k))).const_add x
    have hc : (A ∘ fun t : ℝ => x + t • e (⟨k, a⟩ : Σ k, ι k)) = fun _ => A x := by
      funext t
      simp only [Function.comp, hA]
      refine Finset.prod_congr rfl fun l hl => ?_
      rw [map_add, map_smul, res_single_ne (Finset.ne_of_mem_erase hl), smul_zero, add_zero]
    have h1 := hAd.hasFDerivAt.comp_hasDerivAt_of_eq (0 : ℝ) hL (by simp)
    have h2 : HasDerivAt (A ∘ fun t : ℝ => x + t • e (⟨k, a⟩ : Σ k, ι k)) 0 0 := by
      rw [hc]; exact hasDerivAt_const _ _
    exact h1.unique h2
  rw [hfun, fderiv_fun_smul hAd hB.differentiableAt, hB.fderiv]
  simp [hA0, res_single_same]

theorem meanCurv_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) (hI : ∀ k y, IsImmersionAt (X k) y)
    (x : EI (Σ k, ι k)) :
    meanCurv (prodImm X) x = ∑ k, emb k (meanCurv (X k) (res k x)) := by
  have hIx : ∀ k, IsImmersionAt (X k) (res k x) := fun k => hI k _
  have hs : ∀ k, 0 < √(metric (X k) (res k x)).det :=
    fun k => Real.sqrt_pos.2 (det_metric_pos (hI k) _)
  rw [meanCurv_eq_hfn, Fintype.sum_sigma]
  simp_rw [fderiv_hfn_prod hX hI x]
  rw [sqrt_det_metric_prodImm hX hIx, Finset.smul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  have hA : 0 < ∏ l ∈ Finset.univ.erase k, √(metric (X l) (res l x)).det :=
    Finset.prod_pos fun l _ => hs l
  rw [meanCurv_eq_hfn, ← Finset.mul_prod_erase Finset.univ
    (fun l => √(metric (X l) (res l x)).det) (Finset.mem_univ k), ← Finset.smul_sum, ← map_sum,
    map_smul, smul_smul]
  congr 1
  have := (hs k).ne'
  have := hA.ne'
  field_simp

/-! ### Flow potential and velocity -/

theorem flowPot_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) (hI : ∀ k y, IsImmersionAt (X k) y)
    (x : EI (Σ k, ι k)) : flowPot (prodImm X) x = ∑ k, flowPot (X k) (res k x) := by
  have hIx : ∀ k, IsImmersionAt (X k) (res k x) := fun k => hI k _
  have hV : (fun y => J (meanCurv (prodImm X) y)) =
      fun y => ∑ m, emb m (J (meanCurv (X m) (res m y))) := by
    funext y
    rw [meanCurv_prodImm hX hI, map_sum]
    exact Finset.sum_congr rfl fun m _ => J_emb m _
  have hd : ∀ m, DifferentiableAt ℝ (fun z => J (meanCurv (X m) z)) (res m x) := fun m =>
    (J (ν := ν m)).differentiableAt.comp _ (differentiable_meanCurv (hX m) (hI m) _)
  rw [flowPot, tdiv, hV, Fintype.sum_sigma]
  refine Finset.sum_congr rfl fun k _ => ?_
  unfold flowPot tdiv
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [fderiv_sum_emb (fun m z => J (meanCurv (X m) z)) hd k a, inv_metric_prodImm hX hIx,
    sum_blockDiag_mul (fun l => (metric (X l) (res l x))⁻¹) _ k a]
  simp only [dX_prodImm hX, inner_emb_emb_same]

theorem tgrad_prodImm_flowPot (hX : ∀ k, ContDiff ℝ ∞ (X k))
    (hI : ∀ k y, IsImmersionAt (X k) y) (x : EI (Σ k, ι k)) :
    tgrad (prodImm X) (flowPot (prodImm X)) x =
      ∑ k, emb k (tgrad (X k) (flowPot (X k)) (res k x)) := by
  have hIx : ∀ k, IsImmersionAt (X k) (res k x) := fun k => hI k _
  have hφ : flowPot (prodImm X) = fun y => ∑ m, flowPot (X m) (res m y) :=
    funext (flowPot_prodImm hX hI)
  have hpd : ∀ (k : κ) (a : ι k), pd (flowPot (prodImm X)) ⟨k, a⟩ x =
      pd (flowPot (X k)) a (res k x) := fun k a => by
    rw [pd, hφ, fderiv_sum_res (fun m z => flowPot (X m) z)
      (fun m => differentiable_flowPot (hX m) (hI m) _) k a]
    rfl
  unfold tgrad
  rw [Fintype.sum_sigma]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [map_sum]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [hpd, inv_metric_prodImm hX hIx, sum_blockDiag_mul_smul
    (fun l => (metric (X l) (res l x))⁻¹) _ (dX (prodImm X) x) k a]
  simp [dX_prodImm hX, map_sum, map_smul]

theorem flowVel_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) (hI : ∀ k y, IsImmersionAt (X k) y)
    (x : EI (Σ k, ι k)) :
    flowVel (prodImm X) x = ∑ k, emb k (flowVel (X k) (res k x)) := by
  rw [flowVel, tgrad_prodImm_flowPot hX hI, map_sum]
  exact Finset.sum_congr rfl fun k _ => J_emb k _

/-! ### The normal part -/

theorem inner_sum_emb (v : ∀ k, AmbI (ν k)) (k : κ) (u : AmbI (ν k)) :
    ⟪∑ m, emb m (v m), emb k u⟫ = ⟪v k, u⟫ := by
  rw [real_inner_comm, inner_emb_left, ret_sum_emb, real_inner_comm]

theorem proj_prodImm_sum (hX : ∀ k, ContDiff ℝ ∞ (X k)) (hI : ∀ k y, IsImmersionAt (X k) y)
    (x : EI (Σ k, ι k)) (v : ∀ k, AmbI (ν k)) :
    proj (prodImm X) x (∑ m, emb m (v m)) = ∑ k, emb k (proj (X k) (res k x) (v k)) := by
  have hIx : ∀ k, IsImmersionAt (X k) (res k x) := fun k => hI k _
  unfold proj
  rw [Fintype.sum_sigma]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [map_sum]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [dX_prodImm hX, inner_sum_emb, inv_metric_prodImm hX hIx,
    sum_blockDiag_mul_smul (fun l => (metric (X l) (res l x))⁻¹) _ (dX (prodImm X) x) k a]
  simp [dX_prodImm hX, map_sum, map_smul]

theorem perp_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) (hI : ∀ k y, IsImmersionAt (X k) y)
    (x : EI (Σ k, ι k)) :
    perp (prodImm X) x (prodImm X x) =
      ∑ k, emb k (perp (X k) (res k x) (X k (res k x))) := by
  have h : prodImm X x = ∑ k, emb k (X k (res k x)) := rfl
  unfold perp
  rw [h, proj_prodImm_sum hX hI, ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun k _ => (map_sub _ _ _).symm

/-! ### Self-shrinkers -/

theorem isShrinkerOn_prodImm (hX : ∀ k, ContDiff ℝ ∞ (X k)) (hI : ∀ k y, IsImmersionAt (X k) y)
    {c : ℝ} (h : ∀ k, IsShrinkerOn (X k) c Set.univ) : IsShrinkerOn (prodImm X) c Set.univ := by
  intro x _
  rw [flowVel_prodImm hX hI, perp_prodImm hX hI, Finset.smul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [h k _ (Set.mem_univ _), map_smul]

theorem exists_res_eq (k : κ) (y : EI (ι k)) : ∃ x : EI (Σ k, ι k), res k x = y :=
  ⟨∑ i, y i • e (⟨k, i⟩ : Σ k, ι k), by
    ext j
    simp [Pi.single_apply]⟩

theorem isShrinkerOn_prodImm_iff (hX : ∀ k, ContDiff ℝ ∞ (X k))
    (hI : ∀ k y, IsImmersionAt (X k) y) {c : κ → ℝ} {c' : ℝ}
    (hS : ∀ k, IsShrinkerOn (X k) (c k) Set.univ)
    (hne : ∀ k, ∃ y, perp (X k) y (X k y) ≠ 0) :
    IsShrinkerOn (prodImm X) c' Set.univ ↔ ∀ k, c k = c' := by
  refine ⟨fun hP k => ?_, fun h => isShrinkerOn_prodImm hX hI fun k => ?_⟩
  · obtain ⟨y, hy⟩ := hne k
    obtain ⟨x, hx⟩ := exists_res_eq k y
    have h := hP x (Set.mem_univ _)
    rw [flowVel_prodImm hX hI, perp_prodImm hX hI, Finset.smul_sum] at h
    simp only [← map_smul] at h
    have h2 := (sum_emb_eq_iff _ _).1 h k
    rw [hx, hS k y (Set.mem_univ _)] at h2
    have h3 : c k • perp (X k) y (X k y) = c' • perp (X k) y (X k y) := by
      simpa [neg_smul] using h2
    exact smul_left_injective ℝ hy h3
  · have := hS k
    rwa [h k] at this

end Whitney
