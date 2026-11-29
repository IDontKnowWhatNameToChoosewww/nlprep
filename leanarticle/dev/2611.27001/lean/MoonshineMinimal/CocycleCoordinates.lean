import MoonshineMinimal.GolayCoordinates
import VOA.Moonshine.MonsterGriess.CodeCocycle

/-!
Transport the original Parker-loop cocycle and its original cocode class.
The maps are the unchanged-word maps from `GolayCoordinates`. In particular,
the two classical choices defining `thetaD` are compared by the named
pairing characterization and uniqueness theorem, not by unfolding choice.

Compile-pending source candidate; no short-index or Griess-product theorem
is asserted here.
-/
namespace MoonshineMinimal.CocycleCoordinates

open GolayCoordinates

theorem weight_form_eq (x : Word) :
    CFSG.Monster.Code.P x = VOA.Moonshine.MonsterGriess.Code.P x := rfl

theorem overlap_form_eq (x y : Word) :
    CFSG.Monster.Code.K x y = VOA.Moonshine.MonsterGriess.Code.K x y := rfl

theorem triple_form_eq (x y z : Word) :
    CFSG.Monster.Code.A x y z = VOA.Moonshine.MonsterGriess.Code.A x y z := rfl

/-- The original coefficients use the same ordered named bit-mask generators. -/
theorem beta_eq (i j : Fin 12) :
    CFSG.Monster.Code.β i j = VOA.Moonshine.MonsterGriess.Code.β i j := by
  simp only [CFSG.Monster.Code.β, VOA.Moonshine.MonsterGriess.Code.β,
    generator_eq, weight_form_eq, overlap_form_eq]

theorem theta_coordinates_eq (μ ν : Fin 12 → ZMod 2) :
    CFSG.Monster.Code.θc μ ν = VOA.Moonshine.MonsterGriess.Code.θc μ ν := by
  simp only [CFSG.Monster.Code.θc, VOA.Moonshine.MonsterGriess.Code.θc,
    beta_eq, generator_eq, triple_form_eq]

/-- The original basis representations agree through the original ψ formulas. -/
theorem repr_forward (a : CFSG.Monster.Code.C) :
    (VOA.Moonshine.MonsterGriess.Code.basisC.repr (codeEquiv a) : Fin 12 → ZMod 2) =
      (CFSG.Monster.Code.basisC.repr a : Fin 12 → ZMod 2) := by
  funext i
  rw [VOA.Moonshine.MonsterGriess.Code.repr_apply, CFSG.Monster.Code.repr_apply]
  change VOA.Moonshine.MonsterGriess.Code.ψ (a : Word) i =
    CFSG.Monster.Code.ψ (a : Word) i
  exact (congrFun (psi_eq (a : Word)) i).symm

theorem theta_forward (a b : CFSG.Monster.Code.C) :
    VOA.Moonshine.MonsterGriess.Code.θ (codeEquiv a) (codeEquiv b) =
      CFSG.Monster.Code.θ a b := by
  rw [VOA.Moonshine.MonsterGriess.Code.θ, CFSG.Monster.Code.θ,
    repr_forward, repr_forward]
  exact (theta_coordinates_eq _ _).symm

/-- Expose compatibility of the original linear cocycle evaluations. -/
theorem thetaL_forward (a b : CFSG.Monster.Code.C) :
    VOA.Moonshine.MonsterGriess.Spin.θL (codeEquiv a) (codeEquiv b) =
      CFSG.Monster.Spin.θL a b := by
  change VOA.Moonshine.MonsterGriess.Code.θ (codeEquiv a) (codeEquiv b) =
    CFSG.Monster.Code.θ a b
  exact theta_forward a b

/-- Pairing uniqueness identifies the two original classical choices. -/
theorem thetaD_forward (a : CFSG.Monster.Code.C) :
    cocodeEquiv (CFSG.Monster.Spin.thetaD a) =
      VOA.Moonshine.MonsterGriess.Spin.thetaD (codeEquiv a) := by
  apply VOA.Moonshine.MonsterGriess.Spin.thetaD_unique
  intro u
  let v : CFSG.Monster.Code.C := codeEquiv.symm u
  have hv : codeEquiv v = u := codeEquiv.apply_symm_apply u
  rw [← hv, pair_compatibility, CFSG.Monster.Spin.pair_thetaD, theta_forward]

theorem thetaD_inverse (a : VOA.Moonshine.MonsterGriess.Code.C) :
    cocodeEquiv.symm (VOA.Moonshine.MonsterGriess.Spin.thetaD a) =
      CFSG.Monster.Spin.thetaD (codeEquiv.symm a) := by
  apply cocodeEquiv.injective
  rw [cocodeEquiv.apply_symm_apply, thetaD_forward, codeEquiv.apply_symm_apply]

end MoonshineMinimal.CocycleCoordinates
