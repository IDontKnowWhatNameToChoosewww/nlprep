import Whitney.Immersion

/-!
# Radial immersions `X(y) = ψ(|y|²) y`

`ℝⁿ ⊂ ℂⁿ` is the real part (`incl`), and a complex number `a + ib` acts on `ℂⁿ` by
`cv a b v = a v + b Jv`. For profile functions `A, B : ℝ → ℝ` (`ψ = A + iB`) the radial field is
`rad A B y = ψ(|y|²) y`. With `t = |y|²` and `ψ' = A' + iB'`:

* `∂ᵢ rad A B = 2yᵢ rad A' B' + ψ(t) eᵢ`;
* `⟨ψ v, φ w⟩ = Re(ψ̄φ) ⟨v, w⟩` and `⟨J ψ v, φ w⟩ = Im(ψ̄φ) ⟨v, w⟩` for real `v, w`;
* `X = rad A B` is Lagrangian, and conformal, `g = |ψ|² I`, when `Re(ψ̄ψ') + t|ψ'|² = 0`.
-/

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

variable {n : ℕ}

/-! ### `ℝⁿ ⊂ ℂⁿ` and complex scalars -/

/-- `v ↦ (v, 0)`, the real part `ℝⁿ ⊂ ℂⁿ`. -/
def inclL : E n →ₗ[ℝ] Amb n where
  toFun v := WithLp.toLp 2 (Sum.elim (fun j => v j) 0)
  map_add' a b := by ext s; cases s <;> simp
  map_smul' c a := by ext s; cases s <;> simp

/-- `v ↦ (v, 0)`, continuous. -/
def incl : E n →L[ℝ] Amb n := LinearMap.toContinuousLinearMap inclL

@[simp] theorem incl_inl (v : E n) (j : Fin n) : incl v (Sum.inl j) = v j := rfl

@[simp] theorem incl_inr (v : E n) (j : Fin n) : incl v (Sum.inr j) = 0 := rfl

theorem inner_incl (v w : E n) : ⟪incl v, incl w⟫ = ⟪v, w⟫ := by
  simp [PiLp.inner_apply, Fintype.sum_sum_type]

theorem inner_incl_J_incl (v w : E n) : ⟪incl v, J (incl w)⟫ = 0 := by
  simp [PiLp.inner_apply, Fintype.sum_sum_type]

/-- The action of `a + ib ∈ ℂ` on `ℂⁿ`. -/
def cv (a b : ℝ) (v : Amb n) : Amb n := a • v + b • J v

theorem J_cv (a b : ℝ) (v : Amb n) : J (cv a b v) = cv (-b) a v := by
  simp only [cv, map_add, map_smul, J_J, smul_neg, neg_smul]
  abel

theorem smul_cv (r a b : ℝ) (v : Amb n) : r • cv a b v = cv (r * a) (r * b) v := by
  simp only [cv, smul_add, smul_smul]

theorem cv_add (a b c d : ℝ) (v : Amb n) : cv a b v + cv c d v = cv (a + c) (b + d) v := by
  simp only [cv, add_smul]
  abel

theorem cv_smul_vec (a b r : ℝ) (v : Amb n) : cv a b (r • v) = r • cv a b v := by
  simp only [cv, map_smul, smul_comm a r, smul_comm b r, smul_add]

theorem cv_add_vec (a b : ℝ) (v w : Amb n) : cv a b (v + w) = cv a b v + cv a b w := by
  simp only [cv, map_add, smul_add]
  abel

theorem cv_sum_vec {ι : Type*} (s : Finset ι) (a b : ℝ) (v : ι → Amb n) :
    cv a b (∑ i ∈ s, v i) = ∑ i ∈ s, cv a b (v i) := by
  simp only [cv, map_sum, Finset.smul_sum, Finset.sum_add_distrib]

/-- `⟨ψ v, φ w⟩ = Re(ψ̄φ)⟨v, w⟩` for real `v, w`. -/
theorem inner_cv_incl (a b c d : ℝ) (v w : E n) :
    ⟪cv a b (incl v), cv c d (incl w)⟫ = (a * c + b * d) * ⟪v, w⟫ := by
  have h1 := inner_incl v w
  have h2 := inner_incl_J_incl v w
  have h3 : ⟪J (incl v), incl w⟫ = 0 := by rw [inner_J_left, h2, neg_zero]
  have h4 : ⟪J (incl v), J (incl w)⟫ = ⟪v, w⟫ := by rw [inner_J_J, h1]
  simp only [cv, inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right, h1,
    h2, h3, h4]
  ring

/-- `⟨Jψ v, φ w⟩ = Im(ψ̄φ)⟨v, w⟩` for real `v, w`. -/
theorem inner_J_cv_incl (a b c d : ℝ) (v w : E n) :
    ⟪J (cv a b (incl v)), cv c d (incl w)⟫ = (a * d - b * c) * ⟪v, w⟫ := by
  rw [J_cv, inner_cv_incl]
  ring

/-! ### Radial fields -/

/-- `ψ(|y|²) y` with `ψ = A + iB`. -/
def rad (A B : ℝ → ℝ) (y : E n) : Amb n := cv (A (‖y‖ ^ 2)) (B (‖y‖ ^ 2)) (incl y)

/-- `ψ(|y|²) w` for a fixed `w ∈ ℝⁿ`. -/
def radC (A B : ℝ → ℝ) (w : E n) (y : E n) : Amb n := cv (A (‖y‖ ^ 2)) (B (‖y‖ ^ 2)) (incl w)

theorem hasFDerivAt_normSq (y : E n) :
    HasFDerivAt (fun y : E n => ‖y‖ ^ 2) (2 • innerSL ℝ y) y :=
  (hasStrictFDerivAt_norm_sq y).hasFDerivAt

/-- The derivative of a radial scalar function `P(|y|²)`. -/
theorem fderiv_radial_apply {P : ℝ → ℝ} {P' : ℝ} {y : E n} (hP : HasDerivAt P P' (‖y‖ ^ 2))
    (v : E n) : fderiv ℝ (fun y : E n => P (‖y‖ ^ 2)) y v = P' * (2 * ⟪y, v⟫) := by
  have h := hP.comp_hasFDerivAt y (hasFDerivAt_normSq y)
  rw [show (fun y : E n => P (‖y‖ ^ 2)) = P ∘ fun y : E n => ‖y‖ ^ 2 from rfl, h.fderiv]
  simp

theorem hasFDerivAt_radC {A B : ℝ → ℝ} {A' B' : ℝ} {y : E n} (hA : HasDerivAt A A' (‖y‖ ^ 2))
    (hB : HasDerivAt B B' (‖y‖ ^ 2)) (w : E n) :
    HasFDerivAt (radC A B w)
      ((A' • (2 • innerSL ℝ y)).smulRight (incl w) +
        (B' • (2 • innerSL ℝ y)).smulRight (J (incl w))) y := by
  have hAt := hA.comp_hasFDerivAt y (hasFDerivAt_normSq y)
  have hBt := hB.comp_hasFDerivAt y (hasFDerivAt_normSq y)
  have h := (hAt.fun_smul (hasFDerivAt_const (incl w) y)).fun_add
    (hBt.fun_smul (hasFDerivAt_const (J (incl w)) y))
  simp only [smul_zero, zero_add] at h
  exact h

theorem fderiv_radC_apply {A B : ℝ → ℝ} {A' B' : ℝ} {y : E n} (hA : HasDerivAt A A' (‖y‖ ^ 2))
    (hB : HasDerivAt B B' (‖y‖ ^ 2)) (w v : E n) :
    fderiv ℝ (radC A B w) y v = (2 * ⟪y, v⟫) • cv A' B' (incl w) := by
  rw [(hasFDerivAt_radC hA hB w).fderiv]
  simp only [_root_.add_apply, ContinuousLinearMap.smulRight_apply,
    _root_.smul_apply, innerSL_apply_apply, smul_eq_mul, cv, smul_add, smul_smul]
  ring_nf

theorem hasFDerivAt_rad {A B : ℝ → ℝ} {A' B' : ℝ} {y : E n} (hA : HasDerivAt A A' (‖y‖ ^ 2))
    (hB : HasDerivAt B B' (‖y‖ ^ 2)) :
    HasFDerivAt (rad A B)
      ((A (‖y‖ ^ 2) • incl + (A' • (2 • innerSL ℝ y)).smulRight (incl y)) +
        (B (‖y‖ ^ 2) • (J.comp incl) + (B' • (2 • innerSL ℝ y)).smulRight (J (incl y)))) y := by
  have hAt := hA.comp_hasFDerivAt y (hasFDerivAt_normSq y)
  have hBt := hB.comp_hasFDerivAt y (hasFDerivAt_normSq y)
  exact (hAt.fun_smul incl.hasFDerivAt).fun_add (hBt.fun_smul (J.comp incl).hasFDerivAt)

/-- `D(ψ(|y|²) y)v = 2⟨y, v⟩ ψ'(|y|²) y + ψ(|y|²) v`. -/
theorem fderiv_rad_apply {A B : ℝ → ℝ} {A' B' : ℝ} {y : E n} (hA : HasDerivAt A A' (‖y‖ ^ 2))
    (hB : HasDerivAt B B' (‖y‖ ^ 2)) (v : E n) :
    fderiv ℝ (rad A B) y v =
      (2 * ⟪y, v⟫) • cv A' B' (incl y) + cv (A (‖y‖ ^ 2)) (B (‖y‖ ^ 2)) (incl v) := by
  rw [(hasFDerivAt_rad hA hB).fderiv]
  simp only [_root_.add_apply, ContinuousLinearMap.smulRight_apply,
    _root_.smul_apply, ContinuousLinearMap.comp_apply, innerSL_apply_apply,
    smul_eq_mul, cv, smul_add, smul_smul]
  module

theorem inner_e (y : E n) (i : Fin n) : ⟪y, e i⟫ = y i := by
  simp [EuclideanSpace.inner_single_right]

theorem inner_e_left (y : E n) (i : Fin n) : ⟪e i, y⟫ = y i := by
  rw [real_inner_comm, inner_e]

theorem e_apply (i j : Fin n) : (e i : E n) j = if i = j then 1 else 0 := by
  simp [eq_comm]

/-! ### The induced geometry of a radial immersion -/

variable {A B A' B' : ℝ → ℝ}

theorem dX_rad (hA : ∀ t, HasDerivAt A (A' t) t) (hB : ∀ t, HasDerivAt B (B' t) t) (y : E n)
    (i : Fin n) :
    dX (rad A B) y i =
      (2 * y i) • cv (A' (‖y‖ ^ 2)) (B' (‖y‖ ^ 2)) (incl y) +
        cv (A (‖y‖ ^ 2)) (B (‖y‖ ^ 2)) (incl (e i)) := by
  rw [dX, fderiv_rad_apply (hA _) (hB _), inner_e]

/-- Radial immersions are Lagrangian. -/
theorem isLagrangianAt_rad (hA : ∀ t, HasDerivAt A (A' t) t) (hB : ∀ t, HasDerivAt B (B' t) t)
    (y : E n) : IsLagrangianAt (rad A B) y := by
  intro i j
  rw [dX_rad hA hB, dX_rad hA hB]
  simp only [map_add, map_smul, inner_add_left, inner_add_right, real_inner_smul_left,
    real_inner_smul_right, inner_J_cv_incl, inner_e, inner_e_left]
  ring

/-- Under `Re(ψ̄ψ') + t|ψ'|² = 0`, the radial immersion is conformal: `g = |ψ|² I`. -/
theorem metric_rad (hA : ∀ t, HasDerivAt A (A' t) t) (hB : ∀ t, HasDerivAt B (B' t) t)
    (hconf : ∀ t, A t * A' t + B t * B' t + t * (A' t ^ 2 + B' t ^ 2) = 0) (y : E n) :
    metric (rad A B) y = (A (‖y‖ ^ 2) ^ 2 + B (‖y‖ ^ 2) ^ 2) • (1 : Matrix (Fin n) (Fin n) ℝ) := by
  have hc := hconf (‖y‖ ^ 2)
  have hyy : ⟪y, y⟫ = ‖y‖ ^ 2 := real_inner_self_eq_norm_sq y
  ext i j
  simp only [metric, Matrix.of_apply, dX_rad hA hB, inner_add_left, inner_add_right,
    real_inner_smul_left, real_inner_smul_right, inner_cv_incl, inner_e, inner_e_left, hyy,
    e_apply, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul]
  split_ifs <;> linear_combination (4 * y i * y j) * hc

/-! ### Conformal immersions -/

section Conformal

variable {k N : ℕ} {X : E k → Amb N} {x : E k} {c : ℝ}

theorem inv_smul_one (hc : c ≠ 0) : (c • (1 : Matrix (Fin k) (Fin k) ℝ))⁻¹ = c⁻¹ • 1 :=
  Matrix.inv_eq_left_inv (by rw [Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, smul_smul,
    inv_mul_cancel₀ hc, one_smul])

theorem sum_smul_one_smul (c : ℝ) (v : Fin k → Amb N) (i : Fin k) :
    ∑ j, (c • (1 : Matrix (Fin k) (Fin k) ℝ)) i j • v j = c • v i := by
  simp [Matrix.smul_apply, Matrix.one_apply, ite_smul]

theorem tgrad_conformal (hX : metric X x = c • 1) (hc : c ≠ 0) (φ : E k → ℝ) :
    tgrad X φ x = ∑ i, (c⁻¹ * pd φ i x) • dX X x i := by
  simp only [tgrad, hX, inv_smul_one hc, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul, mul_ite,
    mul_one, mul_zero, ite_mul, zero_mul, ite_smul, zero_smul, Finset.sum_ite_eq, Finset.mem_univ,
    if_true]

theorem proj_conformal (hX : metric X x = c • 1) (hc : c ≠ 0) (v : Amb N) :
    proj X x v = ∑ i, (c⁻¹ * ⟪v, dX X x i⟫) • dX X x i := by
  simp only [proj, hX, inv_smul_one hc, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul, mul_ite,
    mul_one, mul_zero, ite_mul, zero_mul, ite_smul, zero_smul, Finset.sum_ite_eq, Finset.mem_univ,
    if_true]

theorem tdiv_conformal (hX : metric X x = c • 1) (hc : c ≠ 0) (V : E k → Amb N) :
    tdiv X V x = c⁻¹ * ∑ i, ⟪fderiv ℝ V x (e i), dX X x i⟫ := by
  simp only [tdiv, hX, inv_smul_one hc, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul, mul_ite,
    mul_one, mul_zero, ite_mul, zero_mul, Finset.sum_ite_eq, Finset.mem_univ, if_true,
    Finset.mul_sum]

/-- For a conformal immersion, `g = c I`, `H = c^{-k/2} ∂ᵢ(c^{k/2 - 1} ∂ᵢX)`. -/
theorem meanCurv_conformal {cf : E k → ℝ} (hX : ∀ y, metric X y = cf y • 1) (hc : ∀ y, cf y ≠ 0)
    (x : E k) :
    meanCurv X x = (√(cf x ^ k))⁻¹ •
      ∑ i, fderiv ℝ (fun y => (√(cf y ^ k) * (cf y)⁻¹) • dX X y i) x (e i) := by
  have h : ∀ i, (fun y => √(metric X y).det • ∑ j, (metric X y)⁻¹ i j • dX X y j) =
      fun y => (√(cf y ^ k) * (cf y)⁻¹) • dX X y i := fun i => by
    funext y
    rw [hX y, inv_smul_one (hc y), sum_smul_one_smul, smul_smul, Matrix.det_smul, Matrix.det_one,
      mul_one, Fintype.card_fin]
  simp only [meanCurv, h, hX x, Matrix.det_smul, Matrix.det_one, mul_one, Fintype.card_fin]

end Conformal

/-! ### Mean curvature and the flow of a radial immersion -/

theorem sum_sq_coord (x : E n) : ∑ i, x i ^ 2 = ‖x‖ ^ 2 := by
  rw [EuclideanSpace.norm_eq, Real.sq_sqrt (Finset.sum_nonneg fun i _ => by positivity)]
  simp [Real.norm_eq_abs, sq_abs]

theorem sum_coord_smul_e (x : E n) : ∑ i, x i • (e i : E n) = x := by
  conv_rhs => rw [← (EuclideanSpace.basisFun (Fin n) ℝ).sum_repr x]
  simp

theorem sum_coord_cv (p q : ℝ) (x : E n) (s : ℝ) :
    ∑ i, (s * x i) • cv p q (incl (e i)) = cv (s * p) (s * q) (incl x) := by
  have h : ∑ i, (s * x i) • cv p q (incl (e i)) = s • cv p q (incl (∑ i, x i • (e i : E n))) := by
    rw [map_sum, cv_sum_vec, Finset.smul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [map_smul, cv_smul_vec, smul_smul]
  rw [h, sum_coord_smul_e, smul_cv]

theorem sum_cv (s : Finset (Fin n)) (a b : Fin n → ℝ) (v : Amb n) :
    ∑ i ∈ s, cv (a i) (b i) v = cv (∑ i ∈ s, a i) (∑ i ∈ s, b i) v := by
  simp only [cv, Finset.sum_add_distrib, Finset.sum_smul]

variable {A B A1 B1 A2 B2 : ℝ → ℝ}

/-- `Σᵢ s xᵢ ∂ᵢX = s (ψ + 2tψ') x` for `X = rad A B`. -/
theorem sum_coord_smul_dX (hA : ∀ t, HasDerivAt A (A1 t) t) (hB : ∀ t, HasDerivAt B (B1 t) t)
    (x : E n) (s : ℝ) :
    ∑ i, (s * x i) • dX (rad A B) x i =
      cv (s * (A (‖x‖ ^ 2) + 2 * ‖x‖ ^ 2 * A1 (‖x‖ ^ 2)))
        (s * (B (‖x‖ ^ 2) + 2 * ‖x‖ ^ 2 * B1 (‖x‖ ^ 2))) (incl x) := by
  simp only [dX_rad hA hB, smul_add, Finset.sum_add_distrib, smul_smul, sum_coord_cv]
  rw [← Finset.sum_smul]
  have h : ∑ i, s * x i * (2 * x i) = 2 * s * ‖x‖ ^ 2 := by
    rw [← sum_sq_coord, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [h, smul_cv, cv_add]
  congr 1 <;> ring

theorem pd_radial {P P1 : ℝ → ℝ} (hP : ∀ t, HasDerivAt P (P1 t) t) (x : E n) (i : Fin n) :
    pd (fun y : E n => P (‖y‖ ^ 2)) i x = P1 (‖x‖ ^ 2) * (2 * x i) := by
  rw [pd, fderiv_radial_apply (hP _), inner_e]

theorem inner_rad_dX (hA : ∀ t, HasDerivAt A (A1 t) t) (hB : ∀ t, HasDerivAt B (B1 t) t)
    (x : E n) (i : Fin n) :
    ⟪rad A B x, dX (rad A B) x i⟫ =
      (A (‖x‖ ^ 2) ^ 2 + B (‖x‖ ^ 2) ^ 2 +
        2 * ‖x‖ ^ 2 * (A (‖x‖ ^ 2) * A1 (‖x‖ ^ 2) + B (‖x‖ ^ 2) * B1 (‖x‖ ^ 2))) * x i := by
  rw [dX_rad hA hB, rad, inner_add_right, real_inner_smul_right, inner_cv_incl, inner_cv_incl,
    real_inner_self_eq_norm_sq, inner_e]
  ring

/-- The mean curvature of a conformal radial immersion: `H = K(|y|²) y`, where
`K = L^{-n/2}((2n+2)aψ' + 4t(aψ')' + 2(aψ)')`, `L = |ψ|²`, `a = L^{n/2-1}`. -/
theorem meanCurv_rad (hA : ∀ t, HasDerivAt A (A1 t) t) (hB : ∀ t, HasDerivAt B (B1 t) t)
    (hA1 : ∀ t, HasDerivAt A1 (A2 t) t) (hB1 : ∀ t, HasDerivAt B1 (B2 t) t)
    (hconf : ∀ t, A t * A1 t + B t * B1 t + t * (A1 t ^ 2 + B1 t ^ 2) = 0)
    (hL : ∀ t, A t ^ 2 + B t ^ 2 ≠ 0) {a a1 : ℝ → ℝ} (ha : ∀ t, HasDerivAt a (a1 t) t)
    (haL : ∀ t, a t = √((A t ^ 2 + B t ^ 2) ^ n) * (A t ^ 2 + B t ^ 2)⁻¹) {K1 K2 : ℝ → ℝ}
    (hK1 : ∀ t, K1 t = (√((A t ^ 2 + B t ^ 2) ^ n))⁻¹ * ((2 * n + 2) * (a t * A1 t) +
      4 * t * (a1 t * A1 t + a t * A2 t) + 2 * (a1 t * A t + a t * A1 t)))
    (hK2 : ∀ t, K2 t = (√((A t ^ 2 + B t ^ 2) ^ n))⁻¹ * ((2 * n + 2) * (a t * B1 t) +
      4 * t * (a1 t * B1 t + a t * B2 t) + 2 * (a1 t * B t + a t * B1 t)))
    (x : E n) : meanCurv (rad A B) x = rad K1 K2 x := by
  set L : ℝ → ℝ := fun t => A t ^ 2 + B t ^ 2 with hLdef
  rw [meanCurv_conformal (cf := fun y => L (‖y‖ ^ 2)) (metric_rad hA hB hconf) (fun y => hL _)]
  set α : ℝ → ℝ := fun t => a t * A1 t
  set β : ℝ → ℝ := fun t => a t * B1 t
  set γ : ℝ → ℝ := fun t => a t * A t
  set δ : ℝ → ℝ := fun t => a t * B t
  have hα : ∀ t, HasDerivAt α (a1 t * A1 t + a t * A2 t) t := fun t => (ha t).mul (hA1 t)
  have hβ : ∀ t, HasDerivAt β (a1 t * B1 t + a t * B2 t) t := fun t => (ha t).mul (hB1 t)
  have hγ : ∀ t, HasDerivAt γ (a1 t * A t + a t * A1 t) t := fun t => (ha t).mul (hA t)
  have hδ : ∀ t, HasDerivAt δ (a1 t * B t + a t * B1 t) t := fun t => (ha t).mul (hB t)
  have hG : ∀ i : Fin n, (fun y => (√(L (‖y‖ ^ 2) ^ n) * (L (‖y‖ ^ 2))⁻¹) • dX (rad A B) y i) =
      fun y => (2 * y i) • rad α β y + radC γ δ (e i) y := fun i => by
    funext y
    rw [← haL, dX_rad hA hB]
    simp only [rad, radC, cv, α, β, γ, δ, smul_add, smul_smul]
    module
  have hterm : ∀ i : Fin n, fderiv ℝ (fun y => (2 * y i) • rad α β y + radC γ δ (e i) y) x (e i) =
      ((2 * x i) * (2 * x i)) • cv (a1 (‖x‖ ^ 2) * A1 (‖x‖ ^ 2) + a (‖x‖ ^ 2) * A2 (‖x‖ ^ 2))
          (a1 (‖x‖ ^ 2) * B1 (‖x‖ ^ 2) + a (‖x‖ ^ 2) * B2 (‖x‖ ^ 2)) (incl x) +
        (2 * x i) • cv (α (‖x‖ ^ 2)) (β (‖x‖ ^ 2)) (incl (e i)) +
        (2 : ℝ) • cv (α (‖x‖ ^ 2)) (β (‖x‖ ^ 2)) (incl x) +
        (2 * x i) • cv (a1 (‖x‖ ^ 2) * A (‖x‖ ^ 2) + a (‖x‖ ^ 2) * A1 (‖x‖ ^ 2))
          (a1 (‖x‖ ^ 2) * B (‖x‖ ^ 2) + a (‖x‖ ^ 2) * B1 (‖x‖ ^ 2)) (incl (e i)) := fun i => by
    have hc : HasFDerivAt (fun y : E n => 2 * y i)
        ((2 : ℝ) • (EuclideanSpace.proj i : E n →L[ℝ] ℝ)) x :=
      (EuclideanSpace.proj i : E n →L[ℝ] ℝ).hasFDerivAt.const_mul 2
    have hr := ((hasFDerivAt_rad (y := x) (hα _) (hβ _)).differentiableAt).hasFDerivAt
    have hrc := ((hasFDerivAt_radC (y := x) (hγ _) (hδ _) (e i)).differentiableAt).hasFDerivAt
    rw [((hc.fun_smul hr).fun_add hrc).fderiv]
    simp only [_root_.add_apply, _root_.smul_apply, ContinuousLinearMap.smulRight_apply,
      PiLp.proj_apply, smul_eq_mul]
    rw [fderiv_rad_apply (hα _) (hβ _), fderiv_radC_apply (hγ _) (hδ _), inner_e, e_apply, if_pos rfl]
    simp only [rad, smul_add, smul_smul]
    abel_nf
    module
  rw [Finset.sum_congr rfl fun i _ => by rw [hG i, hterm i]]
  simp only [Finset.sum_add_distrib, ← Finset.sum_smul, sum_coord_cv, Finset.sum_const,
    Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hsq : ∑ i, 2 * x i * (2 * x i) = 4 * ‖x‖ ^ 2 := by
    rw [← sum_sq_coord, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hsq, rad, hK1, hK2]
  simp only [α, β, smul_cv, cv_add, Nat.cast_ofNat]
  congr 1 <;> ring

/-- If `H = K(|y|²) y`, then `div(JH) = P(|y|²)` with
`P = L⁻¹(4t²⟨M', ψ'⟩ + 2t⟨M', ψ⟩ + 2t⟨M, ψ'⟩ + n⟨M, ψ⟩)`, `M = iK`, `⟨u, v⟩ = Re(ūv)`. -/
theorem flowPot_rad (hA : ∀ t, HasDerivAt A (A1 t) t) (hB : ∀ t, HasDerivAt B (B1 t) t)
    (hconf : ∀ t, A t * A1 t + B t * B1 t + t * (A1 t ^ 2 + B1 t ^ 2) = 0)
    (hL : ∀ t, A t ^ 2 + B t ^ 2 ≠ 0) {K1 K2 K1' K2' : ℝ → ℝ}
    (hH : ∀ y : E n, meanCurv (rad A B) y = rad K1 K2 y)
    (hK1 : ∀ t, HasDerivAt K1 (K1' t) t) (hK2 : ∀ t, HasDerivAt K2 (K2' t) t) {P : ℝ → ℝ}
    (hP : ∀ t, P t = (A t ^ 2 + B t ^ 2)⁻¹ *
      (4 * t ^ 2 * (-K2' t * A1 t + K1' t * B1 t) + 2 * t * (-K2' t * A t + K1' t * B t) +
        2 * t * (-K2 t * A1 t + K1 t * B1 t) + n * (-K2 t * A t + K1 t * B t))) :
    flowPot (rad (n := n) A B) = fun y => P (‖y‖ ^ 2) := by
  funext x
  have hJH : (fun y : E n => J (meanCurv (rad A B) y)) = rad (n := n) (fun t => -K2 t) K1 := by
    funext y
    rw [hH, rad, J_cv, rad]
  have hM : ∀ t, HasDerivAt (fun t => -K2 t) (-K2' t) t := fun t => (hK2 t).neg
  rw [flowPot, hJH, tdiv_conformal (metric_rad hA hB hconf x) (hL _), hP]
  congr 1
  have hyy : ⟪x, x⟫ = ‖x‖ ^ 2 := real_inner_self_eq_norm_sq x
  calc ∑ i, ⟪fderiv ℝ (rad (fun t => -K2 t) K1) x (e i), dX (rad A B) x i⟫
      = ∑ i, ((4 * ‖x‖ ^ 2 * (-K2' (‖x‖ ^ 2) * A1 (‖x‖ ^ 2) + K1' (‖x‖ ^ 2) * B1 (‖x‖ ^ 2)) +
          2 * (-K2' (‖x‖ ^ 2) * A (‖x‖ ^ 2) + K1' (‖x‖ ^ 2) * B (‖x‖ ^ 2)) +
          2 * (-K2 (‖x‖ ^ 2) * A1 (‖x‖ ^ 2) + K1 (‖x‖ ^ 2) * B1 (‖x‖ ^ 2))) * x i ^ 2 +
          (-K2 (‖x‖ ^ 2) * A (‖x‖ ^ 2) + K1 (‖x‖ ^ 2) * B (‖x‖ ^ 2))) :=
        Finset.sum_congr rfl fun i _ => by
          rw [fderiv_rad_apply (hM _) (hK1 _), dX_rad hA hB]
          simp only [inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right,
            inner_cv_incl, inner_e, inner_e_left, e_apply, if_true, hyy]
          ring
    _ = _ := by
        rw [Finset.sum_add_distrib, ← Finset.mul_sum, sum_sq_coord]
        simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        ring

/-- `J∇div(JH) = 2L⁻¹P'(|y|²) J(ψ + 2tψ') y` when `div(JH) = P(|y|²)`. -/
theorem flowVel_rad (hA : ∀ t, HasDerivAt A (A1 t) t) (hB : ∀ t, HasDerivAt B (B1 t) t)
    (hconf : ∀ t, A t * A1 t + B t * B1 t + t * (A1 t ^ 2 + B1 t ^ 2) = 0)
    (hL : ∀ t, A t ^ 2 + B t ^ 2 ≠ 0) {P P1 : ℝ → ℝ}
    (hP : flowPot (rad (n := n) A B) = fun y => P (‖y‖ ^ 2)) (hP1 : ∀ t, HasDerivAt P (P1 t) t) (x : E n) :
    flowVel (rad A B) x =
      J (cv ((A (‖x‖ ^ 2) ^ 2 + B (‖x‖ ^ 2) ^ 2)⁻¹ * P1 (‖x‖ ^ 2) * 2 *
          (A (‖x‖ ^ 2) + 2 * ‖x‖ ^ 2 * A1 (‖x‖ ^ 2)))
        ((A (‖x‖ ^ 2) ^ 2 + B (‖x‖ ^ 2) ^ 2)⁻¹ * P1 (‖x‖ ^ 2) * 2 *
          (B (‖x‖ ^ 2) + 2 * ‖x‖ ^ 2 * B1 (‖x‖ ^ 2))) (incl x)) := by
  rw [flowVel, tgrad_conformal (metric_rad hA hB hconf x) (hL _), hP, ← sum_coord_smul_dX hA hB]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [pd_radial hP1]
  congr 1
  ring

/-- `X^⊥ = ψ y − L⁻¹(L + 2t Re(ψ̄ψ'))(ψ + 2tψ') y`. -/
theorem perp_rad (hA : ∀ t, HasDerivAt A (A1 t) t) (hB : ∀ t, HasDerivAt B (B1 t) t)
    (hconf : ∀ t, A t * A1 t + B t * B1 t + t * (A1 t ^ 2 + B1 t ^ 2) = 0)
    (hL : ∀ t, A t ^ 2 + B t ^ 2 ≠ 0) (x : E n) :
    perp (rad A B) x (rad A B x) = rad A B x -
      cv ((A (‖x‖ ^ 2) ^ 2 + B (‖x‖ ^ 2) ^ 2)⁻¹ * (A (‖x‖ ^ 2) ^ 2 + B (‖x‖ ^ 2) ^ 2 +
          2 * ‖x‖ ^ 2 * (A (‖x‖ ^ 2) * A1 (‖x‖ ^ 2) + B (‖x‖ ^ 2) * B1 (‖x‖ ^ 2))) *
          (A (‖x‖ ^ 2) + 2 * ‖x‖ ^ 2 * A1 (‖x‖ ^ 2)))
        ((A (‖x‖ ^ 2) ^ 2 + B (‖x‖ ^ 2) ^ 2)⁻¹ * (A (‖x‖ ^ 2) ^ 2 + B (‖x‖ ^ 2) ^ 2 +
          2 * ‖x‖ ^ 2 * (A (‖x‖ ^ 2) * A1 (‖x‖ ^ 2) + B (‖x‖ ^ 2) * B1 (‖x‖ ^ 2))) *
          (B (‖x‖ ^ 2) + 2 * ‖x‖ ^ 2 * B1 (‖x‖ ^ 2))) (incl x) := by
  rw [perp, proj_conformal (metric_rad hA hB hconf x) (hL _), ← sum_coord_smul_dX hA hB]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [inner_rad_dX hA hB]
  congr 1
  ring

/-- **Radial shrinkers.** A conformal radial immersion `X = ψ(|y|²) y` is a self-shrinker with
constant `c` as soon as its profile satisfies the two scalar identities below (the real and
imaginary parts of `J∇div(JH) = −cX^⊥`). -/
theorem isShrinkerOn_rad (hA : ∀ t, HasDerivAt A (A1 t) t) (hB : ∀ t, HasDerivAt B (B1 t) t)
    (hconf : ∀ t, A t * A1 t + B t * B1 t + t * (A1 t ^ 2 + B1 t ^ 2) = 0)
    (hL : ∀ t, A t ^ 2 + B t ^ 2 ≠ 0) {P P1 : ℝ → ℝ}
    (hP : flowPot (rad (n := n) A B) = fun y => P (‖y‖ ^ 2)) (hP1 : ∀ t, HasDerivAt P (P1 t) t) (c : ℝ)
    (hid1 : ∀ t, 0 ≤ t → -((A t ^ 2 + B t ^ 2)⁻¹ * P1 t * 2 * (B t + 2 * t * B1 t)) =
      -c * (A t - (A t ^ 2 + B t ^ 2)⁻¹ * (A t ^ 2 + B t ^ 2 + 2 * t * (A t * A1 t + B t * B1 t)) *
        (A t + 2 * t * A1 t)))
    (hid2 : ∀ t, 0 ≤ t → (A t ^ 2 + B t ^ 2)⁻¹ * P1 t * 2 * (A t + 2 * t * A1 t) =
      -c * (B t - (A t ^ 2 + B t ^ 2)⁻¹ * (A t ^ 2 + B t ^ 2 + 2 * t * (A t * A1 t + B t * B1 t)) *
        (B t + 2 * t * B1 t))) :
    IsShrinkerOn (rad (n := n) A B) c Set.univ := by
  intro x _
  have ht : 0 ≤ ‖x‖ ^ 2 := by positivity
  have hsub : ∀ (a b c d : ℝ), cv a b (incl x) - cv c d (incl x) = cv (a - c) (b - d) (incl x) :=
    fun a b c d => by simp only [cv, sub_smul]; abel
  rw [flowVel_rad hA hB hconf hL hP hP1, perp_rad hA hB hconf hL, J_cv, rad, hsub, smul_cv,
    hid1 _ ht, hid2 _ ht]

end Whitney
