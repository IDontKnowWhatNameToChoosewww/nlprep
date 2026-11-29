import MoonshineMinimal.NorthStar
import MoonshineMinimal.TrialityCoordinates

/-!
Completion gate for the original final endpoint. Compile this only after the
reviewed HighLevel integration patch has been applied. The coordinate identity
regression below deliberately fails against the current five-hole scaffold.
Actual completion requires successful compilation and an exact axiom whitelist
for every printed declaration, including the final northStar dependency chain.
-/

#check MoonshineMinimal.northStar
#check (MoonshineMinimal.northStar :
  VOA.Aut VOA.Moonshine.AutMonster.VnatVOA ≃* MoonshineMinimal.MonsterGroup)
#check (MoonshineMinimal.northStar : MoonshineMinimal.NorthStar)

example : MoonshineMinimal.griessCoordinates =
    MoonshineMinimal.Coordinates.griessEquiv := rfl

example : MoonshineMinimal.coordinateIdentification.linearEquiv =
    MoonshineMinimal.Coordinates.griessEquiv := rfl

example : MoonshineMinimal.conjugate MoonshineMinimal.griessCoordinates
    CFSG.Monster.Griess.tauB = VOA.Moonshine.MonsterGriess.tauB :=
  MoonshineMinimal.TrialityCoordinates.tauB_conjugate

#print axioms MoonshineMinimal.griessCoordinates
#print axioms MoonshineMinimal.griessCoordinates_preserves_product
#print axioms MoonshineMinimal.griessCoordinates_preserves_form
#print axioms MoonshineMinimal.cfsgVisible_maps_to_fedorPopovGmat
#print axioms MoonshineMinimal.cfsgTriality_maps_to_fedorPopovGmat
#print axioms MoonshineMinimal.coordinateIdentification
#print axioms MoonshineMinimal.northStar
#print axioms MoonshineMinimal.northStar_apply
#print axioms MoonshineMinimal.Vnat
#print axioms MoonshineMinimal.NorthStar
