import Whitney.Product
import Whitney.Scaling
import Whitney.Theorem1

/-!
# Corollary 1 and Theorem 2(i) (Chen–Warren): products of Whitney spheres

For a finite family of dimensions `n k ≥ 1` and scales `r k > 0`, the product immersion
`(r₁ W_{n₁}, …, r_k W_{n_k})` of `S^{n₁} × ⋯ × S^{n_k}` into `ℂ^{n₁ + ⋯ + n_k}`, read in a product of
stereographic charts (`σ k = ±1` chooses the chart of the `k`-th factor), is a Lagrangian immersion, and it
is a self-shrinker with constant `c` if and only if `2 n_k (n_k + 2) / r_k⁴ = c` for every `k`
(`whitney_product_shrinker_iff`). Since the collapse time of the `k`-th factor is `r_k⁴/(8 n_k (n_k + 2))`,
this says that all factors have the same collapse time.

With `n k = 1` and `r k = 1` this is Theorem 2(i): the product of `n` Bernoulli lemniscates is a
self-shrinker with constant `6` (`lemniscate_torus_shrinker`).
-/

open Real Finset

open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

variable {n : ℕ} {σ r : ℝ}

/-- The Whitney sphere of scale `r` in the stereographic chart `σ`. -/
def sWhit (n : ℕ) (σ r : ℝ) : E n → Amb n := fun y => r • rad Sphere.A (Sphere.B σ) y

theorem contDiff_sWhit (n : ℕ) (σ r : ℝ) : ContDiff ℝ ∞ (sWhit n σ r) := by
  unfold sWhit
  exact (contDiff_const (c := r)).smul (Sphere.contDiff_rad n σ)

theorem metric_sWhit (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    metric (sWhit n σ r) y = (r ^ 2 * Sphere.L (‖y‖ ^ 2)) • (1 : Matrix (Fin n) (Fin n) ℝ) := by
  unfold sWhit
  rw [metric_smul, metric_rad Sphere.hasDerivAt_A (Sphere.hasDerivAt_B σ) (Sphere.conformal hσ),
    Sphere.L_eq hσ, smul_smul]

theorem isImmersionAt_sWhit (hσ : σ = 1 ∨ σ = -1) (hr : r ≠ 0) (y : E n) :
    IsImmersionAt (sWhit n σ r) y :=
  isImmersionAt_of_metric (metric_sWhit hσ y)
    (mul_ne_zero (pow_ne_zero 2 hr) (Sphere.L_pos _).ne')

theorem isLagrangianAt_sWhit (y : E n) : IsLagrangianAt (sWhit n σ r) y := by
  intro i j
  have h := isLagrangianAt_rad Sphere.hasDerivAt_A (Sphere.hasDerivAt_B σ) y i j
  unfold sWhit
  rw [dX_smul, dX_smul, map_smul, real_inner_smul_left, real_inner_smul_right, h, mul_zero,
    mul_zero]

theorem isShrinkerOn_sWhit (hσ : σ = 1 ∨ σ = -1) (hr : 0 < r) :
    IsShrinkerOn (sWhit n σ r) (2 * n * (n + 2) / r ^ 4) Set.univ :=
  (Sphere.isShrinkerOn n hσ).smul hr

/-- On the equator `|y| = 1` of the chart the position vector of the Whitney sphere is normal. -/
theorem perp_rad_of_norm_eq_one (hσ : σ = 1 ∨ σ = -1) {y : E n} (hy : ‖y‖ ^ 2 = 1) :
    perp (rad Sphere.A (Sphere.B σ)) y (rad Sphere.A (Sphere.B σ) y) = incl y := by
  have hL : ∀ t, Sphere.A t ^ 2 + Sphere.B σ t ^ 2 ≠ 0 := fun t => by
    rw [Sphere.L_eq hσ]
    exact (Sphere.L_pos t).ne'
  have hA : Sphere.A 1 = 1 := by norm_num [Sphere.A, Sphere.q]
  have hB : Sphere.B σ 1 = 0 := by norm_num [Sphere.B, Sphere.q]
  have hA1 : Sphere.A1 1 = -1 / 2 := by norm_num [Sphere.A1, Sphere.q]
  rw [perp_rad Sphere.hasDerivAt_A (Sphere.hasDerivAt_B σ) (Sphere.conformal hσ) hL, rad, hy, hA,
    hB, hA1]
  simp [cv]
  norm_num

theorem exists_perp_sWhit_ne_zero (hσ : σ = 1 ∨ σ = -1) (hr : r ≠ 0) (hn : 0 < n) :
    ∃ y, perp (sWhit n σ r) y (sWhit n σ r y) ≠ 0 := by
  refine ⟨e (⟨0, hn⟩ : Fin n), ?_⟩
  have hy : ‖(e (⟨0, hn⟩ : Fin n) : E n)‖ ^ 2 = 1 := by simp
  have h := perp_smul_immersion (X := rad Sphere.A (Sphere.B σ)) hr (e (⟨0, hn⟩ : Fin n))
  have h2 : perp (sWhit n σ r) (e (⟨0, hn⟩ : Fin n)) (sWhit n σ r (e (⟨0, hn⟩ : Fin n))) =
      r • incl (e (⟨0, hn⟩ : Fin n) : E n) := by
    rw [← perp_rad_of_norm_eq_one hσ hy]
    exact h
  rw [h2]
  intro h0
  have h3 : ⟪incl (e (⟨0, hn⟩ : Fin n) : E n), incl (e (⟨0, hn⟩ : Fin n) : E n)⟫ = 1 := by
    rw [inner_incl, real_inner_self_eq_norm_sq, hy]
  rcases smul_eq_zero.1 h0 with h4 | h4
  · exact hr h4
  · rw [h4, inner_zero_left] at h3
    exact zero_ne_one h3

variable {κ : Type*} [Fintype κ] [DecidableEq κ]

/-- The product of scaled Whitney spheres is a Lagrangian immersion. -/
theorem whitney_product_lagrangian_immersion (n : κ → ℕ) (σ r : κ → ℝ)
    (hσ : ∀ k, σ k = 1 ∨ σ k = -1) (hr : ∀ k, 0 < r k) (x : EI (Σ k, Fin (n k))) :
    IsImmersionAt (prodImm fun k => sWhit (n k) (σ k) (r k)) x ∧
      IsLagrangianAt (prodImm fun k => sWhit (n k) (σ k) (r k)) x :=
  ⟨isImmersionAt_prodImm (fun k => contDiff_sWhit _ _ _)
      fun k => isImmersionAt_sWhit (hσ k) (hr k).ne' _,
    isLagrangianAt_prodImm (fun k => contDiff_sWhit _ _ _) fun k => isLagrangianAt_sWhit _⟩

/-- **Corollary 1.** The product of the Whitney spheres `r_k W_{n_k}` is a self-shrinker with constant
`c` iff `2 n_k (n_k + 2) / r_k⁴ = c` for every `k`, i.e. iff all factors have the same collapse time. -/
theorem whitney_product_shrinker_iff (n : κ → ℕ) (hn : ∀ k, 0 < n k) (σ r : κ → ℝ)
    (hσ : ∀ k, σ k = 1 ∨ σ k = -1) (hr : ∀ k, 0 < r k) (c : ℝ) :
    IsShrinkerOn (prodImm fun k => sWhit (n k) (σ k) (r k)) c Set.univ ↔
      ∀ k, 2 * (n k : ℝ) * (n k + 2) / r k ^ 4 = c :=
  isShrinkerOn_prodImm_iff (fun k => contDiff_sWhit _ _ _)
    (fun k y => isImmersionAt_sWhit (hσ k) (hr k).ne' y)
    (fun k => isShrinkerOn_sWhit (hσ k) (hr k))
    fun k => exists_perp_sWhit_ne_zero (hσ k) (hr k).ne' (hn k)

/-- **Theorem 2(i).** The product of Bernoulli lemniscates (`n k = 1`, unit scale) is a self-shrinker
with constant `6`, for any number of factors. -/
theorem lemniscate_torus_shrinker (σ : κ → ℝ) (hσ : ∀ k, σ k = 1 ∨ σ k = -1) :
    IsShrinkerOn (prodImm fun k : κ => sWhit 1 (σ k) 1) 6 Set.univ :=
  (whitney_product_shrinker_iff (fun _ => 1) (fun _ => one_pos) σ (fun _ => 1) hσ
    (fun _ => one_pos) 6).2 fun _ => by norm_num

end Whitney
