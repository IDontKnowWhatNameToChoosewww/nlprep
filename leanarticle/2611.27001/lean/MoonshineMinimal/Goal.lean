import VOA.Moonshine.AutVnat
import MoonshineMinimal.MonsterGroup

/-!
The fixed North Star TYPE. This file states the object we intend to construct;
it does not claim that the missing concrete coordinate bridge already exists.
Import and elaboration status is recorded in the measured acceptance artifacts.

Lean_VOA pin: 013a799ca834a8a6b3afa8129e3e522025b3f45c.

`Vnat` is the original named VOA, including its original vertex operations,
vacuum, conformal vector and grading. `VOA.Aut` means all invertible complex
linear maps preserving every vertex mode and fixing vacuum/conformal vector.
`MonsterGroup` is the independently defined explicit Monster presentation.

The named `northStar : NorthStar` is assembled in NorthStar.lean; its five
remaining coordinate placeholders are isolated in HighLevel.lean.
The type is a MulEquiv itself, not the proposition that the type is inhabited.
-/

namespace MoonshineMinimal

/-- FedorPopov's original concrete Moonshine VOA. -/
noncomputable abbrev Vnat := VOA.Moonshine.AutMonster.VnatVOA

/-- Construct an actual group isomorphism with a forward map and inverse. -/
abbrev NorthStar : Type := VOA.Aut Vnat ≃* MonsterGroup

end MoonshineMinimal
