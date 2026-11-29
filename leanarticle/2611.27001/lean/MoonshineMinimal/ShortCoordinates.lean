import MoonshineMinimal.LatticeCoordinates
import CFSG.Monster.Griess.Space
import VOA.Moonshine.MonsterGriess.GriessTrilinear

/-!
Explicit transport of the original short-coordinate indices and rational
`SpaceX` coefficients. The original lexicographic representative specifications
identify the integer vectors; no arbitrary choice of an equivalence is used.

Compile-pending candidate. This does not assert product or action compatibility.
-/
namespace MoonshineMinimal.ShortCoordinates

open GolayCoordinates LatticeCoordinates

/-- Transport the original codeword/cocode pair and its shortness proof. -/
def shortEquiv : CFSG.Monster.Griess.ShortIdx ≃
    VOA.Moonshine.MonsterGriess.ShortIdx where
  toFun c := ⟨(codeEquiv c.1.1, cocodeEquiv c.1.2),
    (isShortCoord_forward c.1.1 c.1.2).mp c.property⟩
  invFun c := ⟨(codeEquiv.symm c.1.1, cocodeEquiv.symm c.1.2), by
    apply (isShortCoord_forward _ _).mpr
    simpa only [codeEquiv.apply_symm_apply, cocodeEquiv.apply_symm_apply] using c.property⟩
  left_inv c := by
    apply Subtype.ext
    exact Prod.ext (codeEquiv.symm_apply_apply c.1.1)
      (cocodeEquiv.symm_apply_apply c.1.2)
  right_inv c := by
    apply Subtype.ext
    exact Prod.ext (codeEquiv.apply_symm_apply c.1.1)
      (cocodeEquiv.apply_symm_apply c.1.2)

@[simp] theorem index_forward_pair (c : CFSG.Monster.Griess.ShortIdx) :
    (shortEquiv c).1 = (codeEquiv c.1.1, cocodeEquiv c.1.2) := rfl

@[simp] theorem index_inverse_pair (c : VOA.Moonshine.MonsterGriess.ShortIdx) :
    (shortEquiv.symm c).1 = (codeEquiv.symm c.1.1, cocodeEquiv.symm c.1.2) := rfl

@[simp] theorem index_forward_word (c : CFSG.Monster.Griess.ShortIdx) :
    ((shortEquiv c).1.1 : Word) = (c.1.1 : Word) := rfl

@[simp] theorem index_inverse_word (c : VOA.Moonshine.MonsterGriess.ShortIdx) :
    ((shortEquiv.symm c).1.1 : Word) = (c.1.1 : Word) := rfl

theorem index_left_inverse (c : CFSG.Monster.Griess.ShortIdx) :
    shortEquiv.symm (shortEquiv c) = c := shortEquiv.symm_apply_apply c

theorem index_right_inverse (c : VOA.Moonshine.MonsterGriess.ShortIdx) :
    shortEquiv (shortEquiv.symm c) = c := shortEquiv.apply_symm_apply c

/-- Read each forward coefficient at the inverse transported index. -/
def xToFedorPopov : CFSG.Monster.Griess.SpaceX →ₗ[ℚ]
    VOA.Moonshine.MonsterGriess.SpaceX where
  toFun x c := x (shortEquiv.symm c)
  map_add' x y := by funext c; rfl
  map_smul' a x := by funext c; rfl

/-- Read each inverse coefficient at the forward transported index. -/
def xToCFSG : VOA.Moonshine.MonsterGriess.SpaceX →ₗ[ℚ]
    CFSG.Monster.Griess.SpaceX where
  toFun x c := x (shortEquiv c)
  map_add' x y := by funext c; rfl
  map_smul' a x := by funext c; rfl

def xEquiv : CFSG.Monster.Griess.SpaceX ≃ₗ[ℚ]
    VOA.Moonshine.MonsterGriess.SpaceX where
  toFun := xToFedorPopov
  invFun := xToCFSG
  left_inv x := by
    funext c
    change x (shortEquiv.symm (shortEquiv c)) = x c
    rw [shortEquiv.symm_apply_apply]
  right_inv x := by
    funext c
    change x (shortEquiv (shortEquiv.symm c)) = x c
    rw [shortEquiv.apply_symm_apply]
  map_add' := xToFedorPopov.map_add
  map_smul' := xToFedorPopov.map_smul

@[simp] theorem x_forward_entry (x : CFSG.Monster.Griess.SpaceX)
    (c : VOA.Moonshine.MonsterGriess.ShortIdx) :
    xEquiv x c = x (shortEquiv.symm c) := rfl

@[simp] theorem x_inverse_entry (x : VOA.Moonshine.MonsterGriess.SpaceX)
    (c : CFSG.Monster.Griess.ShortIdx) :
    xEquiv.symm x c = x (shortEquiv c) := rfl

theorem x_forward_at_index (x : CFSG.Monster.Griess.SpaceX)
    (c : CFSG.Monster.Griess.ShortIdx) :
    xEquiv x (shortEquiv c) = x c := by
  rw [x_forward_entry, shortEquiv.symm_apply_apply]

theorem x_inverse_at_index (x : VOA.Moonshine.MonsterGriess.SpaceX)
    (c : VOA.Moonshine.MonsterGriess.ShortIdx) :
    xEquiv.symm x (shortEquiv.symm c) = x c := by
  rw [x_inverse_entry, shortEquiv.apply_symm_apply]

theorem x_left_inverse (x : CFSG.Monster.Griess.SpaceX) :
    xEquiv.symm (xEquiv x) = x := xEquiv.symm_apply_apply x

theorem x_right_inverse (x : VOA.Moonshine.MonsterGriess.SpaceX) :
    xEquiv (xEquiv.symm x) = x := xEquiv.apply_symm_apply x

/-- The original short-coordinate contribution is preserved by reindexing. -/
theorem x_dot_compatibility (x y : CFSG.Monster.Griess.SpaceX) :
    (∑ c, xEquiv x c * xEquiv y c) = ∑ c, x c * y c := by
  change (∑ c, x (shortEquiv.symm c) * y (shortEquiv.symm c)) = _
  exact shortEquiv.symm.sum_comp (fun c => x c * y c)

/-- Identify the original integer vector through its existing unique specification. -/
theorem uvec_forward (c : CFSG.Monster.Griess.ShortIdx) :
    VOA.Moonshine.MonsterGriess.uvec (shortEquiv c) =
      CFSG.Monster.Griess.uvec c := by
  have h := VOA.Moonshine.MonsterGriess.uvec_spec (shortEquiv c)
  apply CFSG.Monster.Griess.eq_uvec
  · rw [minVecs_eq]
    exact h.1
  · change CFSG.Monster.Code.classOf
        (VOA.Moonshine.MonsterGriess.uvec (shortEquiv c)) =
      CFSG.Monster.SpinLattice.phi0 (c.1.1, c.1.2)
    apply l2Equiv.injective
    rw [classOf_forward, phi0_forward]
    exact h.2.1
  · exact h.2.2

theorem uvec_inverse (c : VOA.Moonshine.MonsterGriess.ShortIdx) :
    CFSG.Monster.Griess.uvec (shortEquiv.symm c) =
      VOA.Moonshine.MonsterGriess.uvec c := by
  simpa only [shortEquiv.apply_symm_apply] using (uvec_forward (shortEquiv.symm c)).symm

theorem uvec_forward_entry (c : CFSG.Monster.Griess.ShortIdx) (i : Fin 24) :
    VOA.Moonshine.MonsterGriess.uvec (shortEquiv c) i =
      CFSG.Monster.Griess.uvec c i := congrFun (uvec_forward c) i

theorem uvec_inverse_entry (c : VOA.Moonshine.MonsterGriess.ShortIdx) (i : Fin 24) :
    CFSG.Monster.Griess.uvec (shortEquiv.symm c) i =
      VOA.Moonshine.MonsterGriess.uvec c i := congrFun (uvec_inverse c) i

end MoonshineMinimal.ShortCoordinates
