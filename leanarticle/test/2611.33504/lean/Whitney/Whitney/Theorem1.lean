import Whitney.Sphere

/-!
# Theorem 1 (Chen–Warren): the Whitney sphere `Sⁿ → ℂⁿ` is a self-shrinker, `c = 2n(n+2)`

`Sⁿ = {(u, s) ∈ ℝⁿ × ℝ : |u|² + s² = 1}` and `W(u, s) = (1 + is)u/(1 + s²)`. The stereographic charts
`φ_σ(y) = (2y/(1+|y|²), σ(|y|²−1)/(|y|²+1))`, `σ = ±1`, cover `Sⁿ` (`φ_σ` misses only `(0, σ)`), and
`W ∘ φ_σ = rad A (B σ)` is a Lagrangian immersion satisfying `J∇div(JH) = −2n(n+2) X^⊥` on all of
`ℝⁿ` (`Sphere.isShrinkerOn`). Since the shrinker equation is a pointwise identity between geometric
quantities, it holds on `Sⁿ`. For `n = 1` this is the shrinking Bernoulli lemniscate.
-/

open Real Finset

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

variable {n : ℕ}

/-- The Whitney immersion `W(u, s) = (1 + is)u/(1 + s²)`. -/
def whitneyMap (u : E n) (s : ℝ) : Amb n := cv (1 / (1 + s ^ 2)) (s / (1 + s ^ 2)) (incl u)

/-- The stereographic chart `φ_σ(y) = (2y/(1+|y|²), σ(|y|²−1)/(|y|²+1))`. -/
def stereo (σ : ℝ) (y : E n) : E n × ℝ :=
  ((2 / (1 + ‖y‖ ^ 2)) • y, σ * (‖y‖ ^ 2 - 1) / (‖y‖ ^ 2 + 1))

theorem stereo_mem_sphere {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    ‖(stereo σ y).1‖ ^ 2 + (stereo σ y).2 ^ 2 = 1 := by
  have h0 : (0 : ℝ) ≤ ‖y‖ ^ 2 := by positivity
  have h1 : 1 + ‖y‖ ^ 2 ≠ 0 := by positivity
  have h2 : ‖y‖ ^ 2 + 1 ≠ 0 := by positivity
  simp only [stereo, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
  rcases hσ with rfl | rfl <;> field_simp <;> ring

/-- Every point of `Sⁿ` other than `(0, σ)` lies in the chart `φ_σ`. -/
theorem stereo_surj {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) {u : E n} {s : ℝ}
    (hus : ‖u‖ ^ 2 + s ^ 2 = 1) (hs : s ≠ σ) : stereo σ ((1 - σ * s)⁻¹ • u) = (u, s) := by
  have hσ2 : σ ^ 2 = 1 := by rcases hσ with rfl | rfl <;> norm_num
  have hd : 1 - σ * s ≠ 0 := by
    intro h
    apply hs
    have : σ * (1 - σ * s) = 0 := by rw [h, mul_zero]
    linear_combination (-σ) * h - s * hσ2
  have ht : ‖(1 - σ * s)⁻¹ • u‖ ^ 2 = (1 + σ * s) / (1 - σ * s) := by
    rw [norm_smul, mul_pow, Real.norm_eq_abs, sq_abs, inv_pow,
      show ‖u‖ ^ 2 = (1 - σ * s) * (1 + σ * s) by linear_combination hus + s ^ 2 * hσ2]
    field_simp
  have h1 : 1 + (1 + σ * s) / (1 - σ * s) ≠ 0 := by
    rw [show 1 + (1 + σ * s) / (1 - σ * s) = 2 / (1 - σ * s) by field_simp; ring]
    exact div_ne_zero two_ne_zero hd
  refine Prod.ext ?_ ?_
  · simp only [stereo, ht, smul_smul]
    convert one_smul ℝ u using 2
    field_simp
    ring
  · simp only [stereo, ht]
    field_simp
    linear_combination (2 * s) * hσ2

/-- In the chart `φ_σ`, the Whitney immersion is the radial immersion `rad A (B σ)`. -/
theorem whitneyMap_stereo {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    whitneyMap (stereo σ y).1 (stereo σ y).2 = rad Sphere.A (Sphere.B σ) y := by
  have h0 : (0 : ℝ) ≤ ‖y‖ ^ 2 := by positivity
  have h1 : 1 + ‖y‖ ^ 2 ≠ 0 := by positivity
  have h2 : ‖y‖ ^ 2 + 1 ≠ 0 := by positivity
  have h3 : 1 + (σ * (‖y‖ ^ 2 - 1) / (‖y‖ ^ 2 + 1)) ^ 2 ≠ 0 := by positivity
  simp only [whitneyMap, stereo, map_smul, cv_smul_vec, smul_cv, rad, Sphere.A, Sphere.B, Sphere.q]
  rcases hσ with rfl | rfl <;> congr 1 <;> field_simp <;> ring

theorem isImmersionAt_of_metric {k N : ℕ} {X : E k → Amb N} {x : E k} {c : ℝ}
    (hX : metric X x = c • 1) (hc : c ≠ 0) : IsImmersionAt X x := by
  refine Fintype.linearIndependent_iff.2 fun g hg i => ?_
  have h := congrArg (fun v => ⟪v, dX X x i⟫) hg
  have hm : ∀ j, ⟪dX X x j, dX X x i⟫ = if j = i then c else 0 := fun j => by
    have := congrFun (congrFun hX j) i
    simp only [metric, Matrix.of_apply, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul,
      mul_ite, mul_one, mul_zero] at this
    exact this
  simp only [sum_inner, real_inner_smul_left, hm, mul_ite, mul_zero, Finset.sum_ite_eq',
    Finset.mem_univ, if_true, inner_zero_left] at h
  exact (mul_eq_zero.1 h).resolve_right hc

/-- **Theorem 1.** For every `n` and both stereographic charts `σ = ±1` (which cover `Sⁿ`), the Whitney
immersion `W ∘ φ_σ` is a Lagrangian immersion and a self-shrinker with constant `2n(n+2)`. -/
theorem whitney_sphere_self_shrinker (n : ℕ) {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) :
    (∀ y : E n, whitneyMap (stereo σ y).1 (stereo σ y).2 = rad Sphere.A (Sphere.B σ) y) ∧
    (∀ y : E n, ‖(stereo σ y).1‖ ^ 2 + (stereo σ y).2 ^ 2 = 1) ∧
    (∀ (u : E n) (s : ℝ), ‖u‖ ^ 2 + s ^ 2 = 1 → s ≠ σ → ∃ y, stereo σ y = (u, s)) ∧
    (∀ y : E n, IsImmersionAt (rad Sphere.A (Sphere.B σ)) y ∧
      IsLagrangianAt (rad Sphere.A (Sphere.B σ)) y) ∧
    IsShrinkerOn (rad (n := n) Sphere.A (Sphere.B σ)) (2 * n * (n + 2)) Set.univ :=
  ⟨whitneyMap_stereo hσ, stereo_mem_sphere hσ,
    fun _ _ hus hs => ⟨_, stereo_surj hσ hus hs⟩,
    fun y => ⟨isImmersionAt_of_metric
      (metric_rad Sphere.hasDerivAt_A (Sphere.hasDerivAt_B σ) (Sphere.conformal hσ) y)
      (by rw [Sphere.L_eq hσ]; exact (Sphere.L_pos _).ne'),
      isLagrangianAt_rad Sphere.hasDerivAt_A (Sphere.hasDerivAt_B σ) y⟩,
    Sphere.isShrinkerOn n hσ⟩

end Whitney
