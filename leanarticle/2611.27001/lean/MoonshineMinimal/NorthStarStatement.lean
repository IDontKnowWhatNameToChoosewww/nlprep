import MoonshineMinimal.Character
import MoonshineMinimal.NorthStar

namespace MoonshineMinimal

/-- Both conclusions for the same original VOA, retaining the actual group
isomorphism and its inverse as data. -/
structure NorthStarStatement where
  character_eq : char Vnat = fun τ => VOA.jInvariant τ - 744
  autEquiv : VOA.Aut Vnat ≃* MonsterGroup

/-- The character identity and the specified group isomorphism, retained as
data for direct use of its forward map and inverse. -/
noncomputable def northStarData : NorthStarStatement where
  character_eq := vnat_character
  autEquiv := northStar

theorem northStarData_autEquiv : northStarData.autEquiv = northStar := rfl

/-- The constructed group isomorphism, including its forward map and inverse. -/
noncomputable def monsterAutEquiv : VOA.Aut Vnat ≃* MonsterGroup := northStar

/-- The final theorem for the same original VOA: its graded character is
`j − 744`, and its automorphism group is isomorphic to the independent Monster
presentation. -/
theorem moonshineConjecture :
    ∃ e : VOA.Aut Vnat ≃* MonsterGroup,
      char Vnat = fun τ => VOA.jInvariant τ - 744 := by
  exact ⟨monsterAutEquiv, vnat_character⟩

end MoonshineMinimal
