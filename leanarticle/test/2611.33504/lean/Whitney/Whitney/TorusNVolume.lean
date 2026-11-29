import Whitney.TorusNGeom
import Whitney.Rigidity
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
# Proposition 1(i) on the Chen–Warren tori: `n Vol(F) = c ∫ φ²`

For `F_{N;m₁,m₂}` the induced metric is `diag(P²/D, m₁m₂D)`, so `det g = P² m₁ m₂` and the area
element `√det g = P √(m₁m₂)` is constant. Over the parameter square `[0,2π]²` the area is
`4π² P √(m₁m₂)`, and with `φ = P sin σ`, `c = 4/(N(N+1)) = 4/P²`, `n = 2`, both sides of
`n Vol = c ∫ φ²` equal `8π² P √(m₁m₂)`. The point `pt σ τ` is that of `Whitney.Rigidity`.
-/

set_option autoImplicit false

open Real Finset Matrix

noncomputable section

namespace Whitney

open TorusN

theorem det_metric_torusN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (x : E 2) : (metric (torusN N m₁ m₂) x).det = PN N ^ 2 * (m₁ * m₂) := by
  have hD := tn_D_ne hN (x 0)
  rw [metric_torusN hN hm₁ hm₂, Matrix.det_diagonal, Fin.prod_univ_two]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one]
  field_simp

theorem tv_sqrt_det {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (x : E 2) : √(metric (torusN N m₁ m₂) x).det = PN N * √(m₁ * m₂) := by
  rw [det_metric_torusN hN hm₁ hm₂, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (tn_P_pos hN).le]

theorem tv_int_sin_sq : ∫ σ in (0)..(2 * π), Real.sin σ ^ 2 = π := by
  rw [integral_sin_sq]
  simp

/-- The area of `F_{N;m₁,m₂}` over the parameter square: `4π² P √(m₁m₂)`. -/
theorem area_torusN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    ∫ σ in (0)..(2 * π), ∫ τ in (0)..(2 * π), √(metric (torusN N m₁ m₂) (pt σ τ)).det =
      4 * π ^ 2 * PN N * √(m₁ * m₂) := by
  simp only [tv_sqrt_det hN hm₁ hm₂, intervalIntegral.integral_const, smul_eq_mul]
  ring

/-- **Proposition 1(i)** on the tori: `n Vol = c ∫ φ²` with `n = 2`, `c = 4/(N(N+1))`. -/
theorem volume_identity_torusN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    2 * ∫ σ in (0)..(2 * π), ∫ τ in (0)..(2 * π), √(metric (torusN N m₁ m₂) (pt σ τ)).det =
      4 / (N * (N + 1)) * ∫ σ in (0)..(2 * π), ∫ τ in (0)..(2 * π),
        heightN N (pt σ τ) ^ 2 * √(metric (torusN N m₁ m₂) (pt σ τ)).det := by
  rw [area_torusN hN hm₁ hm₂]
  have hP := tn_P_pos hN
  have h2 := tn_P_sq N
  have hi : ∀ σ : ℝ, ∫ τ in (0)..(2 * π),
      heightN N (pt σ τ) ^ 2 * √(metric (torusN N m₁ m₂) (pt σ τ)).det =
      2 * π * (PN N ^ 2 * √(m₁ * m₂) * PN N) * Real.sin σ ^ 2 := fun σ => by
    simp only [tv_sqrt_det hN hm₁ hm₂, heightN, pt_zero, intervalIntegral.integral_const,
      smul_eq_mul]
    ring
  simp only [hi]
  rw [intervalIntegral.integral_const_mul, tv_int_sin_sq]
  have hN0 : (N : ℝ) * (N + 1) ≠ 0 := by positivity
  rw [← h2]
  field_simp

/-- info: 'Whitney.det_metric_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms det_metric_torusN

/-- info: 'Whitney.area_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms area_torusN

/-- info: 'Whitney.volume_identity_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms volume_identity_torusN

end Whitney
