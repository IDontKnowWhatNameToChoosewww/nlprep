import Whitney.Criterion
import Whitney.Radial

/-!
# Immersions `F(σ, τ) = z(σ) ψ(τ)`

`z = a + ib : ℝ → ℂ` is a planar curve and `ψ = p : ℝ → ℂᴺ` a curve with `|p| = 1`, `|p'|² = v` constant,
`⟨p, Jp'⟩ = 0` (Legendrian) and `p'' = −v p + η J p'` (for `N = 2` every constant-speed Legendrian curve in
`S³` satisfies this, `η` being the derivative of its Legendrian angle). Then

* `g = |z'|² dσ² + v|z|² dτ²` (`metric_prof`), `F` is a Lagrangian immersion where `z, z' ≠ 0`;
* `H = α(σ) p + η(τ) (i z/(v|z|²)) p'`, `α = ((|z|/|z'|) z')'/(|z||z'|) − z/|z|²` (`meanCurv_prof`);
* `div(JH) = −Im(α' z̄')/|z'|² − Im(α z̄)/|z|² − η'(τ)/(v|z|²)` (`flowPot_prof`);
* for `N = 2`, `F` is a soliton with constant `c` at a point iff `∂_σ div(JH) = c Im(z̄ z')` and
  `∂_τ div(JH) = 0` there (`shrinker_prof_iff`).

The first part of the file is the calculus of an immersion with diagonal metric.
-/

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

/-! ### Diagonal metrics -/

section Diagonal

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] {X : EI ι → AmbI ν} {x : EI ι}
  {d : ι → ℝ}

theorem inv_diagonal_of_ne (hd : ∀ i, d i ≠ 0) :
    (Matrix.diagonal d)⁻¹ = Matrix.diagonal fun i => (d i)⁻¹ :=
  Matrix.inv_eq_left_inv (by
    rw [Matrix.diagonal_mul_diagonal, ← Matrix.diagonal_one]
    congr 1
    funext i
    exact inv_mul_cancel₀ (hd i))

theorem tgrad_diag (hX : metric X x = Matrix.diagonal d) (hd : ∀ i, d i ≠ 0) (φ : EI ι → ℝ) :
    tgrad X φ x = ∑ i, ((d i)⁻¹ * pd φ i x) • dX X x i := by
  simp only [tgrad, hX, inv_diagonal_of_ne hd, Matrix.diagonal_apply, ite_mul, zero_mul, ite_smul,
    zero_smul, Finset.sum_ite_eq, Finset.mem_univ, if_true]

theorem proj_diag (hX : metric X x = Matrix.diagonal d) (hd : ∀ i, d i ≠ 0) (v : AmbI ν) :
    proj X x v = ∑ i, ((d i)⁻¹ * ⟪v, dX X x i⟫) • dX X x i := by
  simp only [proj, hX, inv_diagonal_of_ne hd, Matrix.diagonal_apply, ite_mul, zero_mul, ite_smul,
    zero_smul, Finset.sum_ite_eq, Finset.mem_univ, if_true]

theorem tdiv_diag (hX : metric X x = Matrix.diagonal d) (hd : ∀ i, d i ≠ 0) (V : EI ι → AmbI ν) :
    tdiv X V x = ∑ i, (d i)⁻¹ * ⟪fderiv ℝ V x (e i), dX X x i⟫ := by
  simp only [tdiv, hX, inv_diagonal_of_ne hd, Matrix.diagonal_apply, ite_mul, zero_mul,
    Finset.sum_ite_eq, Finset.mem_univ, if_true]

/-- For a diagonal metric `g = diag(dᵢ)`, `H = (Π dⱼ)^{-1/2} ∂ᵢ((Π dⱼ)^{1/2} dᵢ⁻¹ ∂ᵢX)`. -/
theorem meanCurv_diag {d : EI ι → ι → ℝ} (hX : ∀ y, metric X y = Matrix.diagonal (d y))
    (hd : ∀ y i, d y i ≠ 0) (x : EI ι) :
    meanCurv X x = (√(∏ i, d x i))⁻¹ •
      ∑ i, fderiv ℝ (fun y => (√(∏ j, d y j) * (d y i)⁻¹) • dX X y i) x (e i) := by
  have h : ∀ i, (fun y => √(metric X y).det • ∑ j, (metric X y)⁻¹ i j • dX X y j) =
      fun y => (√(∏ j, d y j) * (d y i)⁻¹) • dX X y i := fun i => by
    funext y
    rw [hX y, inv_diagonal_of_ne (hd y), Matrix.det_diagonal]
    simp only [Matrix.diagonal_apply, ite_smul, zero_smul, Finset.sum_ite_eq, Finset.mem_univ,
      if_true, smul_smul]
  simp only [meanCurv, h, hX x, Matrix.det_diagonal]

theorem isImmersionAt_of_diag (hX : metric X x = Matrix.diagonal d) (hd : ∀ i, d i ≠ 0) :
    IsImmersionAt X x := by
  refine Fintype.linearIndependent_iff.2 fun g hg i => ?_
  have h := congrArg (fun v => ⟪v, dX X x i⟫) hg
  have hm : ∀ j, ⟪dX X x j, dX X x i⟫ = if j = i then d j else 0 := fun j => by
    have := congrFun (congrFun hX j) i
    simpa only [metric, Matrix.of_apply, Matrix.diagonal_apply] using this
  simp only [sum_inner, real_inner_smul_left, hm, mul_ite, mul_zero, Finset.sum_ite_eq',
    Finset.mem_univ, if_true, inner_zero_left] at h
  exact (mul_eq_zero.1 h).resolve_right (hd i)

end Diagonal

/-! ### Complex scalars -/

variable {N : ℕ}

theorem inner_self_J (v : Amb N) : ⟪v, J v⟫ = 0 := by
  rw [real_inner_comm, inner_J_self]

/-- `⟨φ u, χ w⟩ = Re(φ̄χ)⟨u, w⟩ + Im(φ̄χ)⟨u, Jw⟩`. -/
theorem inner_cv_cv (a b c d : ℝ) (u w : Amb N) :
    ⟪cv a b u, cv c d w⟫ = (a * c + b * d) * ⟪u, w⟫ + (a * d - b * c) * ⟪u, J w⟫ := by
  have h1 : ⟪J u, w⟫ = -⟪u, J w⟫ := inner_J_left u w
  have h2 : ⟪J u, J w⟫ = ⟪u, w⟫ := inner_J_J u w
  simp only [cv, inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right, h1,
    h2]
  ring

theorem cv_J (a b : ℝ) (v : Amb N) : cv a b (J v) = cv (-b) a v := by
  simp only [cv, J_J, smul_neg, neg_smul]
  abel

/-! ### The frame of a Legendrian curve -/

/-- `p` has unit length, `p1` (its derivative) has `|p1|² = v`, and `⟨p, J p1⟩ = 0`. -/
structure IsLegFrame (p p1 : ℝ → Amb N) (v : ℝ) : Prop where
  norm : ∀ τ, ⟪p τ, p τ⟫ = 1
  speed : ∀ τ, ⟪p1 τ, p1 τ⟫ = v
  orth : ∀ τ, ⟪p τ, p1 τ⟫ = 0
  leg : ∀ τ, ⟪p τ, J (p1 τ)⟫ = 0

namespace IsLegFrame

variable {p p1 : ℝ → Amb N} {v : ℝ}

theorem orth' (F : IsLegFrame p p1 v) (τ : ℝ) : ⟪p1 τ, p τ⟫ = 0 := by
  rw [real_inner_comm, F.orth]

theorem leg' (F : IsLegFrame p p1 v) (τ : ℝ) : ⟪p1 τ, J (p τ)⟫ = 0 := by
  have h := inner_J_left (p1 τ) (p τ)
  rw [real_inner_comm, F.leg] at h
  linarith

end IsLegFrame

/-! ### The immersion `z(σ) ψ(τ)` -/

/-- `F(σ, τ) = z(σ) p(τ)` with `z = a + ib`, in the coordinates `x = (σ, τ)`. -/
def prof (a b : ℝ → ℝ) (p : ℝ → Amb N) (x : E 2) : Amb N := cv (a (x 0)) (b (x 0)) (p (x 1))

variable {a b a1 b1 a2 b2 : ℝ → ℝ} {p p1 p2 : ℝ → Amb N} {v : ℝ} {x : E 2}

theorem hasFDerivAt_prof {a' b' : ℝ} {p' : Amb N} (ha : HasDerivAt a a' (x 0))
    (hb : HasDerivAt b b' (x 0)) (hp : HasDerivAt p p' (x 1)) :
    ∃ L : E 2 →L[ℝ] Amb N, HasFDerivAt (prof a b p) L x ∧
      ∀ u : E 2, L u = u 0 • cv a' b' (p (x 1)) + u 1 • cv (a (x 0)) (b (x 0)) p' := by
  have h0 : HasFDerivAt (fun y : E 2 => y 0) (EuclideanSpace.proj 0 : E 2 →L[ℝ] ℝ) x :=
    (EuclideanSpace.proj (0 : Fin 2) : E 2 →L[ℝ] ℝ).hasFDerivAt
  have h1 : HasFDerivAt (fun y : E 2 => y 1) (EuclideanSpace.proj 1 : E 2 →L[ℝ] ℝ) x :=
    (EuclideanSpace.proj (1 : Fin 2) : E 2 →L[ℝ] ℝ).hasFDerivAt
  have hA := ha.comp_hasFDerivAt x h0
  have hB := hb.comp_hasFDerivAt x h0
  have hP : HasFDerivAt (fun y : E 2 => p (y 1))
      ((EuclideanSpace.proj 1 : E 2 →L[ℝ] ℝ).smulRight p') x := by
    have h := hp.hasFDerivAt.comp x h1
    refine h.congr_fderiv ?_
    ext u
    simp
  have hJP : HasFDerivAt (fun y : E 2 => J (p (y 1)))
      (J.comp ((EuclideanSpace.proj 1 : E 2 →L[ℝ] ℝ).smulRight p')) x :=
    J.hasFDerivAt.comp x hP
  refine ⟨_, (hA.fun_smul hP).fun_add (hB.fun_smul hJP), fun u => ?_⟩
  simp only [_root_.add_apply, _root_.smul_apply, ContinuousLinearMap.smulRight_apply,
    ContinuousLinearMap.comp_apply, PiLp.proj_apply, smul_eq_mul, cv, map_smul, smul_add,
    smul_smul, Function.comp_apply]
  module

theorem differentiableAt_prof {a' b' : ℝ} {p' : Amb N} (ha : HasDerivAt a a' (x 0))
    (hb : HasDerivAt b b' (x 0)) (hp : HasDerivAt p p' (x 1)) :
    DifferentiableAt ℝ (prof a b p) x := by
  obtain ⟨L, hL, -⟩ := hasFDerivAt_prof ha hb hp
  exact hL.differentiableAt

/-- `D(z p)u = u₀ z' p + u₁ z p'`. -/
theorem fderiv_prof_apply {a' b' : ℝ} {p' : Amb N} (ha : HasDerivAt a a' (x 0))
    (hb : HasDerivAt b b' (x 0)) (hp : HasDerivAt p p' (x 1)) (u : E 2) :
    fderiv ℝ (prof a b p) x u = u 0 • cv a' b' (p (x 1)) + u 1 • cv (a (x 0)) (b (x 0)) p' := by
  obtain ⟨L, hL, hLu⟩ := hasFDerivAt_prof ha hb hp
  rw [hL.fderiv, hLu]

theorem e_zero_zero : (e (0 : Fin 2) : E 2) 0 = 1 := by simp

theorem e_zero_one : (e (0 : Fin 2) : E 2) 1 = 0 := by simp

theorem e_one_zero : (e (1 : Fin 2) : E 2) 0 = 0 := by simp

theorem e_one_one : (e (1 : Fin 2) : E 2) 1 = 1 := by simp

theorem dX_prof_zero (ha : ∀ s, HasDerivAt a (a1 s) s) (hb : ∀ s, HasDerivAt b (b1 s) s)
    (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (x : E 2) :
    dX (prof a b p) x 0 = cv (a1 (x 0)) (b1 (x 0)) (p (x 1)) := by
  rw [dX, fderiv_prof_apply (ha _) (hb _) (hp _), e_zero_zero, e_zero_one, one_smul, zero_smul,
    add_zero]

theorem dX_prof_one (ha : ∀ s, HasDerivAt a (a1 s) s) (hb : ∀ s, HasDerivAt b (b1 s) s)
    (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (x : E 2) :
    dX (prof a b p) x 1 = cv (a (x 0)) (b (x 0)) (p1 (x 1)) := by
  rw [dX, fderiv_prof_apply (ha _) (hb _) (hp _), e_one_zero, e_one_one, one_smul, zero_smul,
    zero_add]

/-- `g = |z'|² dσ² + v|z|² dτ²`. -/
theorem metric_prof (F : IsLegFrame p p1 v) (ha : ∀ s, HasDerivAt a (a1 s) s)
    (hb : ∀ s, HasDerivAt b (b1 s) s) (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (x : E 2) :
    metric (prof a b p) x = Matrix.diagonal
      ![a1 (x 0) ^ 2 + b1 (x 0) ^ 2, v * (a (x 0) ^ 2 + b (x 0) ^ 2)] := by
  have h00 : ⟪dX (prof a b p) x 0, dX (prof a b p) x 0⟫ = a1 (x 0) ^ 2 + b1 (x 0) ^ 2 := by
    rw [dX_prof_zero ha hb hp, inner_cv_cv, F.norm, inner_self_J]
    ring
  have h01 : ⟪dX (prof a b p) x 0, dX (prof a b p) x 1⟫ = 0 := by
    rw [dX_prof_zero ha hb hp, dX_prof_one ha hb hp, inner_cv_cv, F.orth, F.leg]
    ring
  have h10 : ⟪dX (prof a b p) x 1, dX (prof a b p) x 0⟫ = 0 := by
    rw [real_inner_comm, h01]
  have h11 : ⟪dX (prof a b p) x 1, dX (prof a b p) x 1⟫ = v * (a (x 0) ^ 2 + b (x 0) ^ 2) := by
    rw [dX_prof_one ha hb hp, inner_cv_cv, F.speed, inner_self_J]
    ring
  ext i j
  fin_cases i <;> fin_cases j
  · simpa [metric] using h00
  · simpa [metric] using h01
  · simpa [metric] using h10
  · simpa [metric] using h11

/-- `z ψ` is Lagrangian. -/
theorem isLagrangianAt_prof (F : IsLegFrame p p1 v) (ha : ∀ s, HasDerivAt a (a1 s) s)
    (hb : ∀ s, HasDerivAt b (b1 s) s) (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (x : E 2) :
    IsLagrangianAt (prof a b p) x := by
  have h00 : ⟪J (dX (prof a b p) x 0), dX (prof a b p) x 0⟫ = 0 := inner_J_self _
  have h11 : ⟪J (dX (prof a b p) x 1), dX (prof a b p) x 1⟫ = 0 := inner_J_self _
  have h01 : ⟪J (dX (prof a b p) x 0), dX (prof a b p) x 1⟫ = 0 := by
    rw [dX_prof_zero ha hb hp, dX_prof_one ha hb hp, J_cv, inner_cv_cv, F.orth, F.leg]
    ring
  have h10 : ⟪J (dX (prof a b p) x 1), dX (prof a b p) x 0⟫ = 0 := by
    rw [inner_J_left, real_inner_comm, h01, neg_zero]
  intro i j
  fin_cases i <;> fin_cases j
  · exact h00
  · exact h01
  · exact h10
  · exact h11

theorem isImmersionAt_prof (F : IsLegFrame p p1 v) (hv : v ≠ 0)
    (ha : ∀ s, HasDerivAt a (a1 s) s) (hb : ∀ s, HasDerivAt b (b1 s) s)
    (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (x : E 2) (hP : a (x 0) ^ 2 + b (x 0) ^ 2 ≠ 0)
    (hQ : a1 (x 0) ^ 2 + b1 (x 0) ^ 2 ≠ 0) : IsImmersionAt (prof a b p) x := by
  refine isImmersionAt_of_diag (metric_prof F ha hb hp x) fun i => ?_
  fin_cases i
  · simpa using hQ
  · simpa using mul_ne_zero hv hP

/-! ### Mean curvature and the potential -/

variable {w w1 m m1 η η' : ℝ → ℝ}

/-- `H = α p + η (i z/(v|z|²)) p'` with `α = (m z')'/w − z/|z|²`, `w = |z||z'|`, `m = |z|/|z'|`. -/
theorem meanCurv_prof (F : IsLegFrame p p1 v) (hv : 0 < v)
    (ha : ∀ s, HasDerivAt a (a1 s) s) (hb : ∀ s, HasDerivAt b (b1 s) s)
    (ha1 : ∀ s, HasDerivAt a1 (a2 s) s) (hb1 : ∀ s, HasDerivAt b1 (b2 s) s)
    (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (hp1 : ∀ τ, HasDerivAt p1 (p2 τ) τ)
    (hp2 : ∀ τ, p2 τ = (-v) • p τ + η τ • J (p1 τ))
    (hw : ∀ s, HasDerivAt w (w1 s) s) (hw0 : ∀ s, 0 < w s)
    (hwPQ : ∀ s, w s ^ 2 = (a s ^ 2 + b s ^ 2) * (a1 s ^ 2 + b1 s ^ 2))
    (hm : ∀ s, HasDerivAt m (m1 s) s) (hmw : ∀ s, m s * (a1 s ^ 2 + b1 s ^ 2) = w s)
    (x : E 2) :
    meanCurv (prof a b p) x =
      cv ((w (x 0))⁻¹ * (m1 (x 0) * a1 (x 0) + m (x 0) * a2 (x 0)) -
          a (x 0) / (a (x 0) ^ 2 + b (x 0) ^ 2))
        ((w (x 0))⁻¹ * (m1 (x 0) * b1 (x 0) + m (x 0) * b2 (x 0)) -
          b (x 0) / (a (x 0) ^ 2 + b (x 0) ^ 2)) (p (x 1)) +
      η (x 1) • cv (-b (x 0) / (v * (a (x 0) ^ 2 + b (x 0) ^ 2)))
        (a (x 0) / (v * (a (x 0) ^ 2 + b (x 0) ^ 2))) (p1 (x 1)) := by
  have hPQ : ∀ s, (a s ^ 2 + b s ^ 2) * (a1 s ^ 2 + b1 s ^ 2) ≠ 0 := fun s => by
    rw [← hwPQ]
    exact pow_ne_zero 2 (hw0 s).ne'
  have hP : ∀ s, a s ^ 2 + b s ^ 2 ≠ 0 := fun s => (mul_ne_zero_iff.1 (hPQ s)).1
  have hQ : ∀ s, a1 s ^ 2 + b1 s ^ 2 ≠ 0 := fun s => (mul_ne_zero_iff.1 (hPQ s)).2
  have hsv : √v ≠ 0 := (Real.sqrt_pos.2 hv).ne'
  have hsq : ∀ s, √((a1 s ^ 2 + b1 s ^ 2) * (v * (a s ^ 2 + b s ^ 2))) = √v * w s := fun s => by
    rw [show (a1 s ^ 2 + b1 s ^ 2) * (v * (a s ^ 2 + b s ^ 2)) = v * w s ^ 2 by rw [hwPQ]; ring,
      Real.sqrt_mul hv.le, Real.sqrt_sq (hw0 s).le]
  set d : E 2 → Fin 2 → ℝ := fun y =>
    ![a1 (y 0) ^ 2 + b1 (y 0) ^ 2, v * (a (y 0) ^ 2 + b (y 0) ^ 2)] with hd
  have hdne : ∀ y i, d y i ≠ 0 := fun y i => by
    fin_cases i
    · simpa [hd] using hQ (y 0)
    · simpa [hd] using mul_ne_zero hv.ne' (hP (y 0))
  rw [meanCurv_diag (d := d) (fun y => metric_prof F ha hb hp y) hdne x]
  have hG0 : (fun y : E 2 => (√v * w (y 0) * (a1 (y 0) ^ 2 + b1 (y 0) ^ 2)⁻¹) •
      dX (prof a b p) y 0) = prof (fun s => √v * (m s * a1 s)) (fun s => √v * (m s * b1 s)) p := by
    funext y
    have h1 := hQ (y 0)
    have h2 := hmw (y 0)
    simp only [dX_prof_zero ha hb hp, prof, smul_cv]
    rw [← h2]
    congr 1 <;> field_simp
  have hG1 : (fun y : E 2 => (√v * w (y 0) * (v * (a (y 0) ^ 2 + b (y 0) ^ 2))⁻¹) •
      dX (prof a b p) y 1) = prof (fun s => √v * (w s / (v * (a s ^ 2 + b s ^ 2))) * a s)
        (fun s => √v * (w s / (v * (a s ^ 2 + b s ^ 2))) * b s) p1 := by
    funext y
    have h1 := hP (y 0)
    simp only [dX_prof_one ha hb hp, prof, smul_cv]
    congr 1 <;> field_simp
  have hk : ∀ s, HasDerivAt (fun s => v * (a s ^ 2 + b s ^ 2))
      (v * (2 * a s ^ 1 * a1 s + 2 * b s ^ 1 * b1 s)) s := fun s =>
    (((ha s).pow 2).add ((hb s).pow 2)).const_mul v
  have hC : ∀ s, HasDerivAt (fun s => √v * (w s / (v * (a s ^ 2 + b s ^ 2))) * a s)
      (deriv (fun s => √v * (w s / (v * (a s ^ 2 + b s ^ 2))) * a s) s) s := fun s =>
    ((((hw s).div (hk s) (mul_ne_zero hv.ne' (hP s))).const_mul (√v)).mul
      (ha s)).differentiableAt.hasDerivAt
  have hD : ∀ s, HasDerivAt (fun s => √v * (w s / (v * (a s ^ 2 + b s ^ 2))) * b s)
      (deriv (fun s => √v * (w s / (v * (a s ^ 2 + b s ^ 2))) * b s) s) s := fun s =>
    ((((hw s).div (hk s) (mul_ne_zero hv.ne' (hP s))).const_mul (√v)).mul
      (hb s)).differentiableAt.hasDerivAt
  have hA : ∀ s, HasDerivAt (fun s => √v * (m s * a1 s)) (√v * (m1 s * a1 s + m s * a2 s)) s :=
    fun s => ((hm s).mul (ha1 s)).const_mul (√v)
  have hB : ∀ s, HasDerivAt (fun s => √v * (m s * b1 s)) (√v * (m1 s * b1 s + m s * b2 s)) s :=
    fun s => ((hm s).mul (hb1 s)).const_mul (√v)
  have hP0 := hP (x 0)
  have hw0' := (hw0 (x 0)).ne'
  have hv' := hv.ne'
  simp only [Fin.sum_univ_two, Fin.prod_univ_two, hd, Matrix.cons_val_zero, Matrix.cons_val_one,
    hsq]
  rw [hG0, hG1, fderiv_prof_apply (hA _) (hB _) (hp _), fderiv_prof_apply (hC _) (hD _) (hp1 _), e_zero_zero,
    e_zero_one, e_one_zero, e_one_one, hp2]
  simp only [cv, map_add, map_smul, map_neg, J_J, smul_add, smul_smul, smul_neg, neg_smul, one_smul,
    zero_smul, add_zero, zero_add]
  match_scalars <;> field_simp <;> ring

/-- `div(JH) = −Im(α' z̄')/|z'|² − Im(α z̄)/|z|² − η'/(v|z|²)`, given `H = α p + η (iz/(v|z|²)) p'`. -/
theorem flowPot_prof (F : IsLegFrame p p1 v) (hv : v ≠ 0)
    (ha : ∀ s, HasDerivAt a (a1 s) s) (hb : ∀ s, HasDerivAt b (b1 s) s)
    (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (hp1 : ∀ τ, HasDerivAt p1 (p2 τ) τ)
    (hp2 : ∀ τ, p2 τ = (-v) • p τ + η τ • J (p1 τ))
    (hP : ∀ s, a s ^ 2 + b s ^ 2 ≠ 0) (hQ : ∀ s, a1 s ^ 2 + b1 s ^ 2 ≠ 0)
    {α1 α2 α1' α2' : ℝ → ℝ}
    (hH : ∀ y : E 2, meanCurv (prof a b p) y = cv (α1 (y 0)) (α2 (y 0)) (p (y 1)) +
      η (y 1) • cv (-b (y 0) / (v * (a (y 0) ^ 2 + b (y 0) ^ 2)))
        (a (y 0) / (v * (a (y 0) ^ 2 + b (y 0) ^ 2))) (p1 (y 1)))
    (hα1 : ∀ s, HasDerivAt α1 (α1' s) s) (hα2 : ∀ s, HasDerivAt α2 (α2' s) s)
    (hη : ∀ τ, HasDerivAt η (η' τ) τ) (x : E 2) :
    flowPot (prof a b p) x =
      (α1' (x 0) * b1 (x 0) - α2' (x 0) * a1 (x 0)) / (a1 (x 0) ^ 2 + b1 (x 0) ^ 2) +
        (α1 (x 0) * b (x 0) - α2 (x 0) * a (x 0)) / (a (x 0) ^ 2 + b (x 0) ^ 2) -
        η' (x 1) / (v * (a (x 0) ^ 2 + b (x 0) ^ 2)) := by
  have hJH : (fun y => J (meanCurv (prof a b p) y)) =
      prof (fun s => -α2 s) α1 p +
        prof (fun s => -(a s / (v * (a s ^ 2 + b s ^ 2)))) (fun s => -b s / (v * (a s ^ 2 + b s ^ 2)))
          (fun τ => η τ • p1 τ) := by
    funext y
    rw [hH, map_add, map_smul, J_cv, J_cv]
    simp only [Pi.add_apply, prof, cv_smul_vec]
  have hk : ∀ s, HasDerivAt (fun s => v * (a s ^ 2 + b s ^ 2))
      (v * (2 * a s ^ 1 * a1 s + 2 * b s ^ 1 * b1 s)) s := fun s =>
    (((ha s).pow 2).add ((hb s).pow 2)).const_mul v
  have hC : ∀ s, HasDerivAt (fun s => -(a s / (v * (a s ^ 2 + b s ^ 2))))
      (deriv (fun s => -(a s / (v * (a s ^ 2 + b s ^ 2)))) s) s := fun s =>
    ((ha s).div (hk s) (mul_ne_zero hv (hP s))).neg.differentiableAt.hasDerivAt
  have hD : ∀ s, HasDerivAt (fun s => -b s / (v * (a s ^ 2 + b s ^ 2)))
      (deriv (fun s => -b s / (v * (a s ^ 2 + b s ^ 2))) s) s := fun s =>
    (((hb s).neg).div (hk s) (mul_ne_zero hv (hP s))).differentiableAt.hasDerivAt
  have hE : ∀ τ, HasDerivAt (fun τ => η τ • p1 τ) (η τ • p2 τ + η' τ • p1 τ) τ := fun τ =>
    (hη τ).smul (hp1 τ)
  have hN : ∀ s, HasDerivAt (fun s => -α2 s) (-α2' s) s := fun s => (hα2 s).neg
  have hd1 := differentiableAt_prof (x := x) (hN _) (hα1 _) (hp _)
  have hd2 := differentiableAt_prof (x := x) (hC _) (hD _) (hE _)
  have hdne : ∀ i,
      (![a1 (x 0) ^ 2 + b1 (x 0) ^ 2, v * (a (x 0) ^ 2 + b (x 0) ^ 2)] : Fin 2 → ℝ) i ≠ 0 :=
    fun i => by
      fin_cases i
      · simpa using hQ (x 0)
      · simpa using mul_ne_zero hv (hP (x 0))
  have hP0 := hP (x 0)
  have hQ0 := hQ (x 0)
  rw [flowPot, hJH, tdiv_diag (metric_prof F ha hb hp x) hdne]
  simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, fderiv_add hd1 hd2,
    _root_.add_apply, fderiv_prof_apply (hN _) (hα1 _) (hp _),
    fderiv_prof_apply (hC _) (hD _) (hE _), e_zero_zero, e_zero_one, e_one_zero, e_one_one,
    dX_prof_zero ha hb hp, dX_prof_one ha hb hp, hp2, one_smul, zero_smul, add_zero, zero_add,
    cv_add_vec, cv_smul_vec, cv_J, inner_add_left, real_inner_smul_left, inner_cv_cv, F.norm,
    F.speed, F.orth, F.orth', F.leg, F.leg', inner_self_J, mul_zero, mul_one]
  field_simp
  ring

/-! ### The soliton equation for `z ψ` in `ℂ²` -/

theorem pd_comp_coord {G : ℝ → ℝ} {G' : ℝ} (i j : Fin 2) (hG : HasDerivAt G G' (x i)) :
    pd (fun y : E 2 => G (y i)) j x = if j = i then G' else 0 := by
  have h : HasFDerivAt (fun y : E 2 => G (y i)) (G' • (EuclideanSpace.proj i : E 2 →L[ℝ] ℝ)) x :=
    hG.comp_hasFDerivAt x (EuclideanSpace.proj i : E 2 →L[ℝ] ℝ).hasFDerivAt
  rw [pd, h.fderiv]
  simp [eq_comm]

/-- For `F = z ψ` in `ℂ²`: `J∇div(JH) = −cF^⊥` at a point iff `∂_σ div(JH) = c Im(z̄z')` and
`∂_τ div(JH) = 0` there. -/
theorem shrinker_prof_iff {p p1 : ℝ → Amb 2} (F : IsLegFrame p p1 v) (hv : v ≠ 0)
    (ha : ∀ s, HasDerivAt a (a1 s) s) (hb : ∀ s, HasDerivAt b (b1 s) s)
    (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (x : E 2) (hP : a (x 0) ^ 2 + b (x 0) ^ 2 ≠ 0)
    (hQ : a1 (x 0) ^ 2 + b1 (x 0) ^ 2 ≠ 0) (c : ℝ) :
    flowVel (prof a b p) x = -c • perp (prof a b p) x (prof a b p x) ↔
      pd (flowPot (prof a b p)) 0 x = c * (a (x 0) * b1 (x 0) - b (x 0) * a1 (x 0)) ∧
        pd (flowPot (prof a b p)) 1 x = 0 := by
  rw [shrinker_iff (isImmersionAt_prof F hv ha hb hp x hP hQ) (isLagrangianAt_prof F ha hb hp x),
    Fin.forall_fin_two]
  have h0 : lam0 (prof a b p x) (dX (prof a b p) x 0) =
      (a (x 0) * b1 (x 0) - b (x 0) * a1 (x 0)) / 2 := by
    rw [lam0, dX_prof_zero ha hb hp, prof, J_cv, inner_cv_cv, F.norm, inner_self_J]
    ring
  have h1 : lam0 (prof a b p x) (dX (prof a b p) x 1) = 0 := by
    rw [lam0, dX_prof_one ha hb hp, prof, J_cv, inner_cv_cv, F.orth, F.leg]
    ring
  rw [h0, h1]
  constructor <;> rintro ⟨h, h'⟩ <;> refine ⟨?_, ?_⟩ <;> first | (rw [h]; ring) | (rw [h']; ring)

/-- If `div(JH) = G(σ)` with `G' = c Im(z̄z')`, then `z ψ` is a soliton with constant `c`. -/
theorem isShrinkerOn_prof {p p1 : ℝ → Amb 2} (F : IsLegFrame p p1 v) (hv : v ≠ 0)
    (ha : ∀ s, HasDerivAt a (a1 s) s) (hb : ∀ s, HasDerivAt b (b1 s) s)
    (hp : ∀ τ, HasDerivAt p (p1 τ) τ) (hP : ∀ s, a s ^ 2 + b s ^ 2 ≠ 0)
    (hQ : ∀ s, a1 s ^ 2 + b1 s ^ 2 ≠ 0) {G : ℝ → ℝ} {c : ℝ}
    (hpot : flowPot (prof a b p) = fun y => G (y 0))
    (hG : ∀ s, HasDerivAt G (c * (a s * b1 s - b s * a1 s)) s) :
    IsShrinkerOn (prof a b p) c Set.univ := by
  intro x _
  rw [shrinker_prof_iff F hv ha hb hp x (hP _) (hQ _), hpot, pd_comp_coord 0 0 (hG _),
    pd_comp_coord 0 1 (hG _)]
  simp

end Whitney
