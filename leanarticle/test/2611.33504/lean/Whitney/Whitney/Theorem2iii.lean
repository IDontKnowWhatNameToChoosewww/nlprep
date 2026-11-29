import Whitney.Rigidity
import Whitney.Rotation

/-!
# Theorem 2(iii) (Chen–Warren): solitons `z(σ) ψ(τ)` in `ℂ²` have a unitary circle symmetry

`z = a + ib : ℝ → ℂ \ {0}` is a smooth regular curve, `ψ : ℝ → S³ ⊂ ℂ²` a smooth closed Legendrian curve
parametrized by arclength with period `L`. If `F(σ, τ) = z(σ)ψ(τ)` is a soliton `J∇div(JH) = −cF^⊥` for
some `c : ℝ`, then there is a one-parameter group `U δ` of complex-linear isometries of `ℂ²` (a subgroup of
`U(2)`), periodic with period `L` and not trivial, with `U δ (F(σ, τ)) = F(σ, τ + δ)`. In particular the
image of `F` is invariant under this circle subgroup.

No matrix exponential is used: `U δ` takes the unitary frame `(ψ(0), ψ'(0))` to `(ψ(δ), ψ'(δ))`, and the
identity `U δ ψ(τ) = ψ(τ + δ)` is uniqueness for the linear equation `ψ'' = −ψ + η Jψ'`, `η` constant.
-/

open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

/-- **Theorem 2(iii).** -/
theorem soliton_prof_circle_invariant {a b : ℝ → ℝ} {ψ : ℝ → Amb 2} (ha : ContDiff ℝ ∞ a)
    (hb : ContDiff ℝ ∞ b) (hψ : ContDiff ℝ ∞ ψ) (F : IsLegFrame ψ (deriv ψ) 1)
    (hP : ∀ s, a s ^ 2 + b s ^ 2 ≠ 0) (hQ : ∀ s, deriv a s ^ 2 + deriv b s ^ 2 ≠ 0) {c : ℝ}
    (hS : IsShrinkerOn (prof a b ψ) c Set.univ) {L : ℝ} (hL : L ≠ 0)
    (hper : ∀ τ, ψ (τ + L) = ψ τ) :
    ∃ U : ℝ → (Amb 2 ≃ₗᵢ[ℝ] Amb 2),
      (∀ δ v, U δ (J v) = J (U δ v)) ∧
      (∀ δ δ' v, U (δ + δ') v = U δ (U δ' v)) ∧
      (∀ v, U L v = v) ∧
      (∃ δ v, U δ v ≠ v) ∧
      ∀ δ σ τ, U δ (prof a b ψ (pt σ τ)) = prof a b ψ (pt σ (τ + δ)) := by
  have hψ1 : ∀ τ, HasDerivAt (deriv ψ) (-ψ τ + legEta ψ 0 • J (deriv ψ τ)) τ := fun τ => by
    have h := hasDerivAt_of_smooth (smooth_deriv hψ) τ
    have h2 := leg_second_deriv F (hasDerivAt_of_smooth hψ)
      (hasDerivAt_of_smooth (smooth_deriv hψ)) τ
    have h3 : ⟪deriv (deriv ψ) τ, J (deriv ψ τ)⟫ = legEta ψ 0 :=
      legEta_const ha hb hψ F hP hQ hS hL hper τ
    rw [h3, neg_smul, one_smul] at h2
    rw [h2] at h
    exact h
  obtain ⟨U, hJ, hU, -, hgrp, hperU, hnt⟩ :=
    exists_rotation_group (hasDerivAt_of_smooth hψ) hψ1 F
  refine ⟨U, hJ, hgrp, hperU L hper, hnt, fun δ σ τ => ?_⟩
  simp only [prof, pt_zero, pt_one, cv, map_add, map_smul, hJ, hU]

end Whitney
