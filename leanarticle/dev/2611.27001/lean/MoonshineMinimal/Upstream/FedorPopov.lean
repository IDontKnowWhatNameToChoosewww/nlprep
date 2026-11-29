import VOA.Moonshine.MoonshineLRCommutantFinal

/-!
Endpoint assembly at Lean_VOA commit
013a799ca834a8a6b3afa8129e3e522025b3f45c.

One upstream entry supplies both the closed commutant theorem and the
conditional AutVnat-to-local-AutO equivalence. Its transitive closure remains
substantial: 980 local VOA files at this pin, excluding Mathlib's closure.
-/

namespace MoonshineMinimal

open VOA.Moonshine.AutMonster VOA.Moonshine.MonsterGriess
  VOA.Moonshine.MonsterAction

/-- The inclusion of the liftable subgroup becomes an explicit equivalence
once the generation theorem ensures that every rational Griess automorphism
lifts. The inverse changes only the subtype membership proof. -/
noncomputable def liftableEquivAutO
    (hP : VOA.Moonshine.MonsterGriess.Generated.Gmat =
      VOA.Moonshine.MonsterGriess.AutO) :
    liftableSubgroup ≃* AutO where
  toFun g := g.1
  invFun g :=
    ⟨g, mem_liftableSubgroup.mpr
      (VOA.Moonshine.ConwayNorton.isVnatLiftable_of_mem_gmat g
        (by rw [hP]; exact g.2))⟩
  left_inv g := Subtype.ext rfl
  right_inv g := rfl
  map_mul' g h := rfl

/-- The named upstream restriction/lift equivalence followed by the explicit
subtype equivalence. No selection of an arbitrary whole isomorphism occurs. -/
noncomputable def fedorPopovAutVnatEquivAutO
    (hP : VOA.Moonshine.MonsterGriess.Generated.Gmat =
      VOA.Moonshine.MonsterGriess.AutO) :
    VOA.Moonshine.AutMonster.AutVnat ≃*
      VOA.Moonshine.MonsterGriess.AutO :=
  VOA.Moonshine.ConwayNorton.M8.autVnat_mulEquiv_liftable.trans
    (liftableEquivAutO hP)

/-- The forward map is the fixed upstream weight-two restriction map.
Its values do not depend on which proof of generation is supplied. -/
theorem fedorPopovAutVnatEquivAutO_apply
    (hP : Generated.Gmat = AutO) (h : AutVnat) :
    fedorPopovAutVnatEquivAutO hP h =
      (VOA.Moonshine.ConwayNorton.M8.autVnat_mulEquiv_liftable h : AutO) := rfl

/-- Action semantics: this equivalence records the actual rational action of
the VOA automorphism on its weight-two Griess subspace. -/
theorem fedorPopovAutVnatEquivAutO_apply_griessNat
    (hP : Generated.Gmat = AutO) (h : AutVnat) (u : SpaceB) :
    h (VOA.Moonshine.GriessDictionary.griessNat u : VOA.Moonshine.Vnat) =
      VOA.Moonshine.GriessDictionary.griessNat
        ((fedorPopovAutVnatEquivAutO hP h : SpaceB ≃ₗ[ℚ] SpaceB) u) := by
  let g := VOA.Moonshine.ConwayNorton.M8.autVnat_mulEquiv_liftable h
  have hlift : monsterLift g = h := by
    rw [← VOA.Moonshine.ConwayNorton.M8.autVnat_mulEquiv_liftable_symm_apply]
    exact VOA.Moonshine.ConwayNorton.M8.autVnat_mulEquiv_liftable.symm_apply_apply h
  change h (VOA.Moonshine.GriessDictionary.griessNat u : VOA.Moonshine.Vnat) =
    VOA.Moonshine.GriessDictionary.griessNat
      (((g : AutO) : SpaceB ≃ₗ[ℚ] SpaceB) u)
  rw [← hlift]
  exact monsterLift_apply_griessNat g u

end MoonshineMinimal
