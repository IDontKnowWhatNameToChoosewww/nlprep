import Whitney.Criterion

/-!
# Theorem 3 (Chen–Warren): self-shrinkers are exact

For a shrinker centred at the origin this is `pd_flowPot_of_shrinker` / `shrinker_iff`:
`X*λ₀ = d(div(JH)/2c)`. For a shrinker centred at `x₀`, `J∇div(JH) = −c (X − x₀)^⊥`, the same argument
gives `d div(JH) = 2c X*λ₀ − c d⟨Jx₀, X⟩`, so `X*λ₀ = d(div(JH)/2c + ½⟨Jx₀, X⟩)` (`shrinker_centred_iff`).

The second half of Theorem 3 (no closed embedded self-shrinkers) is exactness combined with Gromov's theorem
that `ℂⁿ` contains no closed embedded exact Lagrangian submanifold; Gromov's theorem is not formalized.
-/

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {X : EI ι → AmbI ι} {x : EI ι}

theorem perp_smul (c : ℝ) (v : AmbI ι) : perp X x (c • v) = c • perp X x v := by
  have hl : proj X x (c • v) = c • proj X x v := by
    rw [proj_eq_lift, proj_eq_lift, ← lift_smul]
    congr 1
    funext i
    rw [real_inner_smul_left]
  rw [perp, perp, hl, smul_sub]

/-- **Theorem 3, centred at `x₀`.** A Lagrangian immersion satisfies `J∇div(JH) = −c (X − x₀)^⊥` at a
point iff `∂ₗ div(JH) = 2c λ₀(∂ₗX) − c ∂ₗ⟨Jx₀, X⟩` there; so for `c ≠ 0` the one-form `X*λ₀` is
`d(div(JH)/2c + ½⟨Jx₀, X⟩)`. -/
theorem shrinker_centred_iff (hX : IsImmersionAt X x) (hL : IsLagrangianAt X x) (c : ℝ)
    (x₀ : AmbI ι) :
    flowVel X x = -c • perp X x (X x - x₀) ↔
      ∀ l, pd (flowPot X) l x = 2 * c * lam0 (X x) (dX X x l) - c * ⟪J x₀, dX X x l⟫ := by
  rw [← perp_smul, soliton_iff hX hL]
  refine forall_congr' fun l => ?_
  rw [map_smul, map_sub, real_inner_smul_left, inner_sub_left, lam0]
  constructor <;> intro h <;> rw [h] <;> ring

end Whitney
