import Whitney.Sphere
import Whitney.Heisenberg

/-!
# The Legendrian height of the Whitney sphere

In the stereographic chart (`t = ‖y‖²`, `ψ = A + iB`) the Legendrian height is
`φ_W = 2 f_W = Φ(t)`, `Φ(t) = σ(t²−1)/(2(1+t²))`, with `Φ'(t) = t Im(ψ̄ψ')`, i.e.
`∂ᵢφ_W = ⟨JW, ∂ᵢW⟩`.  The Heisenberg lift `ζ = ½|W|² + iφ_W` lies on the Korányi sphere
`|ζ| = ½`, and `div(JH) = 2n(n+2) φ_W`.
-/

open Real Finset

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

namespace Sphere

variable {n : ℕ} {σ : ℝ}

/-- The Legendrian height `φ_W = 2 f_W` of the Whitney sphere in the stereographic chart. -/
def height (σ : ℝ) (y : E n) : ℝ := σ * (‖y‖ ^ 4 - 1) / (2 * (1 + ‖y‖ ^ 4))

/-- The profile `Φ(t) = σ(t²−1)/(2(1+t²))`. -/
def shPhi (σ t : ℝ) : ℝ := σ * (t ^ 2 - 1) / (2 * (1 + t ^ 2))

theorem sh_height_eq (σ : ℝ) : height (n := n) σ = fun y => shPhi σ (‖y‖ ^ 2) := by
  funext y
  simp only [height, shPhi]
  rw [show ‖y‖ ^ 4 = (‖y‖ ^ 2) ^ 2 by ring]

theorem sh_hasDerivAt_Phi (σ t : ℝ) : HasDerivAt (shPhi σ) (2 * σ * t / (1 + t ^ 2) ^ 2) t := by
  have h1 : HasDerivAt (fun t : ℝ => σ * (t ^ 2 - 1)) (σ * (2 * t)) t :=
    (((hasDerivAt_pow 2 t).sub_const 1).const_mul σ).congr_deriv (by norm_num)
  have h2 : HasDerivAt (fun t : ℝ => 2 * (1 + t ^ 2)) (2 * (2 * t)) t :=
    (((hasDerivAt_pow 2 t).const_add 1).const_mul 2).congr_deriv (by norm_num)
  have hne : 2 * (1 + t ^ 2) ≠ 0 := by positivity
  refine (h1.div h2 hne).congr_deriv ?_
  have : (1 + t ^ 2) ≠ 0 := by positivity
  field_simp
  ring

theorem pd_height (hσ : σ = 1 ∨ σ = -1) (y : E n) (i : Fin n) :
    pd (height σ) i y = ⟪J (rad A (B σ) y), dX (rad A (B σ)) y i⟫ := by
  rw [sh_height_eq, pd_radial (sh_hasDerivAt_Phi σ), dX_rad hasDerivAt_A (hasDerivAt_B σ), rad,
    J_cv, inner_add_right, real_inner_smul_right, inner_cv_incl, inner_cv_incl,
    real_inner_self_eq_norm_sq, inner_e]
  have : (1 + (‖y‖ ^ 2) ^ 2) ≠ 0 := by positivity
  have hq : q (‖y‖ ^ 2) ≠ 0 := q_ne _
  simp only [A, A1, B, B1, q] at *
  field_simp
  ring

theorem half_normSq_rad (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    ‖rad A (B σ) y‖ ^ 2 / 2 = ‖y‖ ^ 2 / (1 + ‖y‖ ^ 4) := by
  have h : ‖rad A (B σ) y‖ ^ 2 = (A (‖y‖ ^ 2) * A (‖y‖ ^ 2) + B σ (‖y‖ ^ 2) * B σ (‖y‖ ^ 2)) *
      ‖y‖ ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, rad, inner_cv_incl, real_inner_self_eq_norm_sq]
  have hL := L_eq hσ (‖y‖ ^ 2)
  have : (1 + (‖y‖ ^ 2) ^ 2) ≠ 0 := by positivity
  rw [h, show A (‖y‖ ^ 2) * A (‖y‖ ^ 2) + B σ (‖y‖ ^ 2) * B σ (‖y‖ ^ 2) =
    A (‖y‖ ^ 2) ^ 2 + B σ (‖y‖ ^ 2) ^ 2 by ring, hL, L, q, show ‖y‖ ^ 4 = (‖y‖ ^ 2) ^ 2 by ring]
  field_simp

/-- The Heisenberg lift of the Whitney sphere lies on the Korányi sphere `|ζ| = 1/2`. -/
theorem koranyi (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    (‖rad A (B σ) y‖ ^ 2 / 2) ^ 2 + height σ y ^ 2 = 1 / 4 := by
  rw [half_normSq_rad hσ, sh_height_eq]
  have : (1 + (‖y‖ ^ 2) ^ 2) ≠ 0 := by positivity
  simp only [shPhi]
  rw [show ‖y‖ ^ 4 = (‖y‖ ^ 2) ^ 2 by ring]
  rcases hσ with rfl | rfl <;> field_simp <;> ring

/-- `div(JH) = c φ_W` with `c = 2n(n+2)`. -/
theorem flowPot_eq_height (hσ : σ = 1 ∨ σ = -1) :
    flowPot (rad (n := n) A (B σ)) = fun y => (2 * n * (n + 2) : ℝ) * height σ y := by
  have hL : ∀ t, A t ^ 2 + B σ t ^ 2 ≠ 0 := fun t => by rw [L_eq hσ]; exact (L_pos t).ne'
  have hH : ∀ y : E n, meanCurv (rad A (B σ)) y = rad (K1 n) (K2 σ n) y :=
    meanCurv_rad hasDerivAt_A (hasDerivAt_B σ) hasDerivAt_A1 (hasDerivAt_B1 σ) (conformal hσ)
      hL (hasDerivAt_a n) (haL n hσ) (hK1 n hσ) (hK2 n hσ)
  have hPot := flowPot_rad hasDerivAt_A (hasDerivAt_B σ) (conformal hσ) hL hH (hasDerivAt_K1 n)
    (hasDerivAt_K2 n σ) (hP n hσ)
  rw [hPot]
  funext y
  rw [sh_height_eq]
  have : q (‖y‖ ^ 2) ≠ 0 := q_ne _
  simp only [P, shPhi, q] at *
  field_simp

end Sphere

end Whitney

/-- info: 'Whitney.Sphere.pd_height' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.Sphere.pd_height

/-- info: 'Whitney.Sphere.half_normSq_rad' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.Sphere.half_normSq_rad

/-- info: 'Whitney.Sphere.koranyi' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.Sphere.koranyi

/-- info: 'Whitney.Sphere.flowPot_eq_height' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.Sphere.flowPot_eq_height
