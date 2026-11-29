-- Isolate the standard subtype group structures; no assumptions or placeholders.
import VOA.Moonshine.MonsterGriess.SpinGroupQ
import Mathlib.GroupTheory.Frattini
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Group.Subgroup.Pointwise
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

noncomputable section
namespace MoonshineMinimal.Diagnostics
open VOA.Moonshine.MonsterGriess.Code VOA.Moonshine.MonsterGriess.Spin Subgroup

#synth AddCommGroup (Fin 24 → ZMod 2)
#check @Submodule.module

@[instance_reducible] def codeGroupExplicit : AddCommGroup C :=
  Submodule.addCommGroup (R := ZMod 2) (M := Fin 24 → ZMod 2)
    (module_M := Pi.Function.module (Fin 24) (ZMod 2) (ZMod 2)) C

@[instance_reducible] def codeGroupViaSubgroup : AddCommGroup C :=
  inferInstanceAs (AddCommGroup C.toAddSubgroup)

local instance : AddCommGroup C := codeGroupExplicit

@[instance_reducible] def code0GroupExplicit : AddCommGroup C₀ :=
  Submodule.addCommGroup (R := ZMod 2) (M := C)
    (module_M := Submodule.module C) C₀

local instance : AddCommGroup C₀ := code0GroupExplicit

-- Capture the successful original module BEFORE changing local parent choices.
-- These are exported data helpers, not additional algebraic assumptions.
@[instance_reducible] def codePairModuleOriginal :
    Module (ZMod 2) (C × Cocode) := inferInstance

@[instance_reducible] def codePairDivisionRingExplicit : DivisionRing (ZMod 2) :=
  (inferInstance : Field (ZMod 2)).toDivisionRing

@[instance_reducible] def codePairGroupExplicit : AddCommGroup (C × Cocode) :=
  inferInstance

-- Reuse precisely the original scalar action and all six original laws,
-- while assigning the hidden parents expected by of_divisionRing.
@[instance_reducible] def codePairModuleChosen :
    @Module (ZMod 2) (C × Cocode)
      codePairDivisionRingExplicit.toSemiring
      codePairGroupExplicit.toAddCommMonoid where
  smul := codePairModuleOriginal.toDistribMulAction.toMulAction.toSMul.smul
  one_smul := codePairModuleOriginal.toDistribMulAction.toMulAction.one_smul
  mul_smul := codePairModuleOriginal.toDistribMulAction.toMulAction.mul_smul
  smul_zero := codePairModuleOriginal.toDistribMulAction.smul_zero
  smul_add := codePairModuleOriginal.toDistribMulAction.smul_add
  add_smul := codePairModuleOriginal.add_smul
  zero_smul := codePairModuleOriginal.zero_smul

-- Definitional identity certifies that rebundling does not replace the action.
theorem codePairModuleChosen_smul (r : ZMod 2) (v : C × Cocode) :
    @SMul.smul (ZMod 2) (C × Cocode)
      codePairModuleChosen.toDistribMulAction.toMulAction.toSMul r v =
    @SMul.smul (ZMod 2) (C × Cocode)
      codePairModuleOriginal.toDistribMulAction.toMulAction.toSMul r v := rfl

-- A consumer can install these same exported data values after importing this module.
local instance : Semiring (ZMod 2) := codePairDivisionRingExplicit.toSemiring
local instance : AddCommMonoid (C × Cocode) := codePairGroupExplicit.toAddCommMonoid
local instance : Module (ZMod 2) (C × Cocode) := codePairModuleChosen

-- Fully applied named theorem: no search for its hidden Module argument.
#check @Module.Free.of_divisionRing (ZMod 2) (C × Cocode)
  codePairDivisionRingExplicit codePairGroupExplicit codePairModuleChosen

#synth AddCommGroup C
#synth AddCommGroup (C × Cocode)
#synth Field (ZMod 2)
#synth Module (ZMod 2) (C × Cocode)
#check Module.Free.of_divisionRing (ZMod 2) (C × Cocode)
#synth Module.Free (ZMod 2) (C × Cocode)
#synth Module.Projective (ZMod 2) (C × Cocode)
#synth AddCommGroup C₀
#synth Group (Multiplicative (C × Cocode))

end MoonshineMinimal.Diagnostics

#print axioms MoonshineMinimal.Diagnostics.codePairModuleOriginal
#print axioms MoonshineMinimal.Diagnostics.codePairDivisionRingExplicit
#print axioms MoonshineMinimal.Diagnostics.codePairGroupExplicit
#print axioms MoonshineMinimal.Diagnostics.codePairModuleChosen
#print axioms MoonshineMinimal.Diagnostics.codePairModuleChosen_smul
