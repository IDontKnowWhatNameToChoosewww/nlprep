import MoonshineMinimal.NorthStarStatement

#check MoonshineMinimal.moonshineConjecture
#check MoonshineMinimal.monsterAutEquiv

example : MoonshineMinimal.char VOA.Moonshine.AutMonster.VnatVOA =
    fun τ => VOA.jInvariant τ - 744 := by
  obtain ⟨e, character_eq⟩ := MoonshineMinimal.moonshineConjecture
  exact character_eq

noncomputable example : VOA.Aut VOA.Moonshine.AutMonster.VnatVOA ≃* MoonshineMinimal.MonsterGroup :=
  MoonshineMinimal.monsterAutEquiv

example : MoonshineMinimal.northStarData.autEquiv = MoonshineMinimal.northStar :=
  MoonshineMinimal.northStarData_autEquiv

example : ∃ e : VOA.Aut VOA.Moonshine.AutMonster.VnatVOA ≃* MoonshineMinimal.MonsterGroup,
    MoonshineMinimal.char VOA.Moonshine.AutMonster.VnatVOA = fun τ => VOA.jInvariant τ - 744 :=
  MoonshineMinimal.moonshineConjecture

#print axioms MoonshineMinimal.char
#print axioms MoonshineMinimal.vnat_character_series
#print axioms MoonshineMinimal.char_eq_j_sub_744_of_moonshineCharacter
#print axioms MoonshineMinimal.vnat_character
#print axioms MoonshineMinimal.NorthStarStatement
#print axioms MoonshineMinimal.northStarData
#print axioms MoonshineMinimal.northStarData_autEquiv
#print axioms MoonshineMinimal.moonshineConjecture
#print axioms MoonshineMinimal.monsterAutEquiv
#print axioms MoonshineMinimal.northStar
