-- Diagnostic commands only: no axioms, theorem assumptions, or sorry placeholders.
import MoonshineMinimal.Diagnostics.SpinInstancesExplicit

noncomputable section

namespace VOA.Moonshine.MonsterGriess.Spin
open VOA.Moonshine.MonsterGriess.Code Subgroup
open scoped commutatorElement

local instance : AddCommGroup C := MoonshineMinimal.Diagnostics.codeGroupExplicit
local instance : AddCommGroup C₀ := MoonshineMinimal.Diagnostics.code0GroupExplicit

local instance : Semiring (ZMod 2) :=
  MoonshineMinimal.Diagnostics.codePairDivisionRingExplicit.toSemiring
local instance : AddCommMonoid (C × Cocode) :=
  MoonshineMinimal.Diagnostics.codePairGroupExplicit.toAddCommMonoid
local instance : Module (ZMod 2) (C × Cocode) :=
  MoonshineMinimal.Diagnostics.codePairModuleChosen

#check @C
#check @C₀
#check @Pi.module
#check @Pi.Function.module
#check @Submodule.addCommGroup
#check @Module.Free.of_divisionRing
#check @Submodule.Quotient.mk
#synth Module (ZMod 2) (Fin 24 → ZMod 2)
#synth AddCommGroup C
#synth AddCommGroup Cocode
#synth AddCommGroup (C × Cocode)
#synth Module (ZMod 2) (C × Cocode)
#synth Module.Free (ZMod 2) (C × Cocode)
#synth Module.Projective (ZMod 2) (C × Cocode)
#synth AddCommGroup C₀
#synth Group Q

end VOA.Moonshine.MonsterGriess.Spin
