import MoonshineMinimal.SymmetricCoordinates
import MoonshineMinimal.ShortCoordinates
import MoonshineMinimal.SpinCoordinates
import Mathlib.LinearAlgebra.Prod

/-!
The complete explicit coordinate equivalence of the two original rational
Griess carriers. Each component uses its specified transport and inverse.
The original bilinear forms agree on arbitrary inputs under this same map.

Compile-pending candidate for H1 and H3. Product and generator-action
compatibility are not established by this module.
-/
namespace MoonshineMinimal.Coordinates

/-- Assemble the three specified maps using the original right-nested product. -/
def griessEquiv : CFSG.Monster.Griess.SpaceB ≃ₗ[ℚ]
    VOA.Moonshine.MonsterGriess.SpaceB :=
  SymmetricCoordinates.symmetricMatrixEquiv.prodCongr
    (ShortCoordinates.xEquiv.prodCongr SpinCoordinates.wEquiv)

@[simp] theorem forward_apply (u : CFSG.Monster.Griess.SpaceB) :
    griessEquiv u =
      (SymmetricCoordinates.symmetricMatrixEquiv u.1,
        ShortCoordinates.xEquiv u.2.1, SpinCoordinates.wEquiv u.2.2) := rfl

@[simp] theorem inverse_apply (u : VOA.Moonshine.MonsterGriess.SpaceB) :
    griessEquiv.symm u =
      (SymmetricCoordinates.symmetricMatrixEquiv.symm u.1,
        ShortCoordinates.xEquiv.symm u.2.1, SpinCoordinates.wEquiv.symm u.2.2) := rfl

@[simp] theorem forward_symmetric (u : CFSG.Monster.Griess.SpaceB) :
    (griessEquiv u).1 = SymmetricCoordinates.symmetricMatrixEquiv u.1 := rfl

@[simp] theorem inverse_symmetric (u : VOA.Moonshine.MonsterGriess.SpaceB) :
    (griessEquiv.symm u).1 = SymmetricCoordinates.symmetricMatrixEquiv.symm u.1 := rfl

@[simp] theorem forward_x (u : CFSG.Monster.Griess.SpaceB) :
    (griessEquiv u).2.1 = ShortCoordinates.xEquiv u.2.1 := rfl

@[simp] theorem inverse_x (u : VOA.Moonshine.MonsterGriess.SpaceB) :
    (griessEquiv.symm u).2.1 = ShortCoordinates.xEquiv.symm u.2.1 := rfl

@[simp] theorem forward_w (u : CFSG.Monster.Griess.SpaceB) :
    (griessEquiv u).2.2 = SpinCoordinates.wEquiv u.2.2 := rfl

@[simp] theorem inverse_w (u : VOA.Moonshine.MonsterGriess.SpaceB) :
    (griessEquiv.symm u).2.2 = SpinCoordinates.wEquiv.symm u.2.2 := rfl

/-- Every matrix entry remains unchanged. -/
@[simp] theorem forward_matrix_entry (u : CFSG.Monster.Griess.SpaceB) (i j : Fin 24) :
    ((griessEquiv u).1 : Matrix (Fin 24) (Fin 24) ℚ) i j =
      (u.1 : Matrix (Fin 24) (Fin 24) ℚ) i j := rfl

@[simp] theorem inverse_matrix_entry (u : VOA.Moonshine.MonsterGriess.SpaceB)
    (i j : Fin 24) :
    ((griessEquiv.symm u).1 : Matrix (Fin 24) (Fin 24) ℚ) i j =
      (u.1 : Matrix (Fin 24) (Fin 24) ℚ) i j := rfl

/-- The short coefficient is read at the specified inverse index transport. -/
@[simp] theorem forward_x_entry (u : CFSG.Monster.Griess.SpaceB)
    (c : VOA.Moonshine.MonsterGriess.ShortIdx) :
    (griessEquiv u).2.1 c = u.2.1 (ShortCoordinates.shortEquiv.symm c) := rfl

@[simp] theorem inverse_x_entry (u : VOA.Moonshine.MonsterGriess.SpaceB)
    (c : CFSG.Monster.Griess.ShortIdx) :
    (griessEquiv.symm u).2.1 c = u.2.1 (ShortCoordinates.shortEquiv c) := rfl

/-- Spin rows use the specified inverse index; the column remains unchanged. -/
@[simp] theorem forward_w_entry (u : CFSG.Monster.Griess.SpaceB)
    (j : VOA.Moonshine.MonsterGriess.Spin.SpinIdx) (i : Fin 24) :
    (griessEquiv u).2.2 j i = u.2.2 (SpinCoordinates.spinIndexEquiv.symm j) i := rfl

@[simp] theorem inverse_w_entry (u : VOA.Moonshine.MonsterGriess.SpaceB)
    (j : CFSG.Monster.Spin.SpinIdx) (i : Fin 24) :
    (griessEquiv.symm u).2.2 j i = u.2.2 (SpinCoordinates.spinIndexEquiv j) i := rfl

theorem left_inverse (u : CFSG.Monster.Griess.SpaceB) :
    griessEquiv.symm (griessEquiv u) = u := griessEquiv.symm_apply_apply u

theorem right_inverse (u : VOA.Moonshine.MonsterGriess.SpaceB) :
    griessEquiv (griessEquiv.symm u) = u := griessEquiv.apply_symm_apply u

/-- The same concrete map preserves both original forms for arbitrary inputs. -/
theorem bform_forward (u v : CFSG.Monster.Griess.SpaceB) :
    VOA.Moonshine.MonsterGriess.bform (griessEquiv u) (griessEquiv v) =
      CFSG.Monster.Griess.bform u v := by
  rw [VOA.Moonshine.MonsterGriess.bform_apply, CFSG.Monster.Griess.bform_apply]
  change Matrix.trace ((u.1 : Matrix (Fin 24) (Fin 24) ℚ) *
      (v.1 : Matrix (Fin 24) (Fin 24) ℚ)) +
    (∑ c, ShortCoordinates.xEquiv u.2.1 c * ShortCoordinates.xEquiv v.2.1 c) +
    (∑ j, ∑ i, SpinCoordinates.wEquiv u.2.2 j i * SpinCoordinates.wEquiv v.2.2 j i) = _
  rw [ShortCoordinates.x_dot_compatibility, SpinCoordinates.w_dot_compatibility]

theorem bform_inverse (u v : VOA.Moonshine.MonsterGriess.SpaceB) :
    CFSG.Monster.Griess.bform (griessEquiv.symm u) (griessEquiv.symm v) =
      VOA.Moonshine.MonsterGriess.bform u v := by
  have h := bform_forward (griessEquiv.symm u) (griessEquiv.symm v)
  rw [griessEquiv.apply_symm_apply, griessEquiv.apply_symm_apply] at h
  exact h.symm

end MoonshineMinimal.Coordinates
