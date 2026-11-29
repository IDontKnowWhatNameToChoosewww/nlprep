import MoonshineMinimal.Goal
import VOA.Moonshine.JAnalyticQExpansion

/-!
The graded character is defined from the original VOA's grading and central
charge. The formal dimension series and its analytic sum are supplied by the
VOA repository; no replacement grading or vertex operations are introduced.
-/

namespace MoonshineMinimal

open scoped BigOperators

universe u

/-- The graded character, with the central-charge normalization
`exp(-2πiτ c/24) ∑ₙ dim(Vₙ) qⁿ`. -/
noncomputable def char {M : Type u} [AddCommGroup M] [Module ℂ M]
    (W : VOA.VertexOperatorAlgebra M) (τ : UpperHalfPlane) : ℂ :=
  Complex.exp (-(2 * (Real.pi : ℂ) * Complex.I * (τ : ℂ) * W.centralCharge / 24)) *
    ∑' n : ℕ, (Module.finrank ℂ (W.grading (n : ℤ)) : ℂ) *
      Function.Periodic.qParam 1 (τ : ℂ) ^ n

/-- The original Moonshine VOA's dimension series is the upstream `q · J`. -/
theorem vnat_character_series : VOA.MoonshineCharacter Vnat := by
  unfold VOA.MoonshineCharacter
  ext n
  rw [VOA.coeff_charSeries, VOA.Moonshine.AutMonster.VnatVOA_grading]
  exact VOA.Moonshine.finrank_gradingNat_eq_coeff_JShift n

/-- Convert the upstream convergent dimension-series identity to the normalized
character of a central-charge-24 VOA. -/
theorem char_eq_j_sub_744_of_moonshineCharacter
    {M : Type u} [AddCommGroup M] [Module ℂ M]
    (W : VOA.VertexOperatorAlgebra M) (hc : W.centralCharge = 24)
    (hW : VOA.MoonshineCharacter W) :
    char W = fun τ => VOA.jInvariant τ - 744 := by
  funext τ
  have hs := VOA.Moonshine.hasSum_charSeries_of_moonshineCharacter hW τ
  unfold char
  rw [hs.tsum_eq]
  have hf : -(2 * (Real.pi : ℂ) * Complex.I * (τ : ℂ) * W.centralCharge / 24) =
      -(2 * (Real.pi : ℂ) * Complex.I * (τ : ℂ)) := by
    rw [hc]
    ring
  rw [hf, Complex.exp_neg]
  simp [Function.Periodic.qParam, ← mul_assoc]

/-- The graded character of the original named Moonshine VOA is `j − 744`. -/
theorem vnat_character : char Vnat = fun τ => VOA.jInvariant τ - 744 :=
  char_eq_j_sub_744_of_moonshineCharacter Vnat (by rfl) vnat_character_series

end MoonshineMinimal
