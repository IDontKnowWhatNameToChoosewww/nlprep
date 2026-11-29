import WhitneyFlow.Compare
import WhitneyFlow.SphereMap
import CWFlow.Flow.LocalParam

/-!
# The flow of the Whitney sphere

On the manifold `Sⁿ` (`n ≥ 1`):

* `isLagImmersion_Wsph`, `isShrinker_Wsph`: the Whitney immersion `Wsph : Sⁿ → ℂⁿ` is a Lagrangian immersion and
  a self-shrinker with constant `2n(n+2)`, in every chart of the manifold (Theorem 1 of Chen–Warren, *The
  Whitney sphere and tori as self-shrinkers*, as a statement on `Sⁿ`);
* `whitney_sphere_flow`: for `r₀ > 0` and `0 < T < r₀⁴/(8n(n+2))`, with `ρ(t) = (r₀⁴ − 8n(n+2)t)^{1/4}`:
  there are diffeomorphisms `χ t` of `Sⁿ`, `χ 0 = id`, such that `t ↦ ρ(t) Wsph ∘ χ t` solves
  `∂ₜF = J∇div(JH)` on `[0, T]`; and every solution on `[0, T]` starting at `r₀ Wsph` has image `ρ(t) W(Sⁿ)`
  at time `t`. This is the statement for which the paper cites Claim 3.3 and Theorem 3.4 of Chen–Warren,
  *A geometric flow towards Hamiltonian stationary submanifolds*; both are proved in `../CWFlow`.
-/

open Whitney Set

open scoped ContDiff Manifold InnerProductSpace RealInnerProductSpace

noncomputable section

namespace WhitneyFlow

variable {n : ℕ}

instance : IsManifold (𝓡 n) ∞ (Sn n) := IsManifold.of_le (n := ω) le_top

/-- The chart expression `rad A (B σ)` of the Whitney sphere, in the terms of `CWFlow`. -/
theorem rad_cwflow (n : ℕ) {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    Function.Injective (fderiv ℝ (rad (n := n) Sphere.A (Sphere.B σ)) y) ∧
      (∀ a b, ⟪(J : Amb n →L[ℝ] Amb n) (fderiv ℝ (rad Sphere.A (Sphere.B σ)) y a),
        fderiv ℝ (rad Sphere.A (Sphere.B σ)) y b⟫ = 0) ∧
      CWFlow.flowVel (J : Amb n →L[ℝ] Amb n) (rad Sphere.A (Sphere.B σ)) y =
        -(2 * (n : ℝ) * (n + 2)) •
          CWFlow.perpOf (fderiv ℝ (rad (n := n) Sphere.A (Sphere.B σ)) y)
            (rad Sphere.A (Sphere.B σ) y) := by
  have h := whitney_sphere_self_shrinker n hσ
  have hI : ∀ y : E n, IsImmersionAt (rad Sphere.A (Sphere.B σ)) y := fun y => (h.2.2.2.1 y).1
  have hX := Sphere.contDiff_rad n σ
  refine ⟨injective_fderiv (hI y), lagrangian_fderiv (h.2.2.2.1 y).2, ?_⟩
  rw [flowVel_eq hX hI y, perpOf_eq_perp (hI y)]
  exact h.2.2.2.2 y (mem_univ _)

theorem isLagImmersion_and_isShrinker_Wsph (n : ℕ) :
    CWFlow.IsLagImmersion (E n) (J : Amb n →L[ℝ] Amb n) (Wsph (n := n)) ∧
      CWFlow.IsShrinker (E n) (J : Amb n →L[ℝ] Amb n) (Wsph (n := n)) (2 * (n : ℝ) * (n + 2)) := by
  refine CWFlow.isLagImmersion_and_isShrinker_of_param contMDiff_Wsph fun p => ?_
  obtain ⟨σ, hσ, y, hy⟩ := exists_stereoPt_cover p
  exact ⟨univ, stereoPt σ hσ, rad Sphere.A (Sphere.B σ), y, isOpen_univ, mem_univ _, hy,
    (contMDiff_stereoPt hσ).contMDiffOn, fun y _ => Wsph_stereoPt hσ y,
    (Sphere.contDiff_rad n σ).contDiffOn, fun y _ => (rad_cwflow n hσ y).1,
    fun y _ => (rad_cwflow n hσ y).2.1, fun y _ => (rad_cwflow n hσ y).2.2⟩

/-- **Theorem 1 on `Sⁿ`**: the Whitney immersion is a Lagrangian immersion of the manifold `Sⁿ`. -/
theorem isLagImmersion_Wsph (n : ℕ) :
    CWFlow.IsLagImmersion (E n) (J : Amb n →L[ℝ] Amb n) (Wsph (n := n)) :=
  (isLagImmersion_and_isShrinker_Wsph n).1

/-- **Theorem 1 on `Sⁿ`**: the Whitney immersion is a self-shrinker with constant `2n(n+2)`. -/
theorem isShrinker_Wsph (n : ℕ) :
    CWFlow.IsShrinker (E n) (J : Amb n →L[ℝ] Amb n) (Wsph (n := n)) (2 * (n : ℝ) * (n + 2)) :=
  (isLagImmersion_and_isShrinker_Wsph n).2

/-- **The flow of the Whitney sphere.** For `0 < T < r₀⁴/(8n(n+2))` the homothetically shrinking family
`ρ(t) Wsph ∘ χ t`, `ρ(t) = (r₀⁴ − 8n(n+2)t)^{1/4}`, solves `∂ₜF = J∇div(JH)` on `[0, T]`, and every solution
starting at `r₀ Wsph` has image `ρ(t) W(Sⁿ)` at time `t`. -/
theorem whitney_sphere_flow (n : ℕ) [NeZero n] {r₀ T : ℝ} (hr₀ : 0 < r₀) (hT : 0 < T)
    (hTc : 8 * (n : ℝ) * (n + 2) * T < r₀ ^ 4) :
    (∃ χ : ℝ → (Sn n ≃ₘ⟮𝓡 n, 𝓡 n⟯ Sn n), (∀ p, χ 0 p = p) ∧
      CWFlow.IsFlow (E n) (J : Amb n →L[ℝ] Amb n) T
        (fun t p => CWFlow.shrinkRadius (2 * (n : ℝ) * (n + 2)) r₀ t • Wsph (χ t p))) ∧
    ∀ Φ : ℝ → Sn n → Amb n, CWFlow.IsFlow (E n) (J : Amb n →L[ℝ] Amb n) T Φ →
      (Φ 0 = fun p => r₀ • Wsph p) → ∀ t ∈ Icc (0 : ℝ) T,
        range (Φ t) =
          (fun v => CWFlow.shrinkRadius (2 * (n : ℝ) * (n + 2)) r₀ t • v) '' range (Wsph (n := n)) := by
  haveI : NeZero (Module.finrank ℝ (E n)) := ⟨by simpa using NeZero.ne n⟩
  have hTc' : 4 * (2 * (n : ℝ) * (n + 2)) * T < r₀ ^ 4 := by
    have e : 4 * (2 * (n : ℝ) * (n + 2)) * T = 8 * (n : ℝ) * (n + 2) * T := by ring
    rw [e]
    exact hTc
  have hdim : Module.finrank ℝ (Amb n) = 2 * Module.finrank ℝ (E n) := by
    simp [two_mul]
  refine ⟨CWFlow.exists_homothetic_flow (isLagImmersion_Wsph n) (isShrinker_Wsph n) hr₀ hT hTc',
    fun Φ hΦ h0 t ht => ?_⟩
  exact CWFlow.range_flow_of_shrinker (fun u v => inner_J_J u v) (fun v => J_J v) hdim
    (isLagImmersion_Wsph n) (isShrinker_Wsph n) hr₀ hT hTc' hΦ h0 ht

/-- info: 'WhitneyFlow.whitney_sphere_flow' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms whitney_sphere_flow

end WhitneyFlow
