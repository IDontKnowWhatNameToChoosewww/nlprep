import MoonshineMinimal.Assembly
import MoonshineMinimal.HighLevel

/-!
# The named North Star isomorphism

Its body is the actual composition of the named upstream maps and the
coordinate identification. It has no hypothesis parameter and no local
placeholder. The five outstanding declarations are isolated in HighLevel.

This is an incomplete proof scaffold, not a completed proof: the dependency
chain still contains the HighLevel sorry placeholders.
-/

namespace MoonshineMinimal

/-- FedorPopov's ORIGINAL full VOA automorphism group to the independently defined
Monster presentation, with a specified forward map and inverse. -/
noncomputable def northStar : VOA.Aut Vnat ≃* MonsterGroup :=
  assembleNorthStar coordinateIdentification

/-- The forward map: weight-two restriction, inverse coordinate conjugation,
then the specified CFSG-to-Monster presentation map. -/
theorem northStar_apply (h : VOA.Aut Vnat) :
    northStar h =
      cfsgAutOEquivMonster
        (coordinateIdentification.autEquiv.symm
          (fedorPopovAutVnatEquivAutO coordinateIdentification.fedorPopovGeneration h)) := rfl

end MoonshineMinimal
