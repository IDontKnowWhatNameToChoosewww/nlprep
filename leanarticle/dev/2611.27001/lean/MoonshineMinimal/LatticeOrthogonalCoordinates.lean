import MoonshineMinimal.LatticeCoordinates
import CFSG.Monster.ScalarKernel
import VOA.Moonshine.MonsterGriess.ScalarKernel

/-!
The original lattice orthogonal groups, transported by unchanged rational
matrices. This is a compile-pending precursor to the visible-pair comparison.
It does not establish H4 or replace either original visible group.
-/
namespace MoonshineMinimal.LatticeOrthogonalCoordinates

open Matrix LatticeCoordinates

theorem ratVec_eq (u : IntVector) :
    CFSG.Monster.ScalarKernel.ratVec u =
      VOA.Moonshine.MonsterGriess.ScalarKernel.ratVec u := rfl

theorem latticeQ_eq :
    CFSG.Monster.ScalarKernel.latticeQ =
      VOA.Moonshine.MonsterGriess.ScalarKernel.latticeQ := by
  unfold CFSG.Monster.ScalarKernel.latticeQ
    VOA.Moonshine.MonsterGriess.ScalarKernel.latticeQ
  rw [lattice_set_eq]
  rfl

theorem latticeO_membership (g : (Matrix (Fin 24) (Fin 24) ℚ)ˣ) :
    g ∈ CFSG.Monster.ScalarKernel.latticeO ↔
      g ∈ VOA.Moonshine.MonsterGriess.ScalarKernel.latticeO := by
  change ((g : Matrix (Fin 24) (Fin 24) ℚ) ∈ orthogonalGroup (Fin 24) ℚ ∧
      (fun x => x ᵥ* (g : Matrix (Fin 24) (Fin 24) ℚ)) ''
        CFSG.Monster.ScalarKernel.latticeQ = CFSG.Monster.ScalarKernel.latticeQ) ↔
    ((g : Matrix (Fin 24) (Fin 24) ℚ) ∈ orthogonalGroup (Fin 24) ℚ ∧
      (fun x => x ᵥ* (g : Matrix (Fin 24) (Fin 24) ℚ)) ''
        VOA.Moonshine.MonsterGriess.ScalarKernel.latticeQ =
          VOA.Moonshine.MonsterGriess.ScalarKernel.latticeQ)
  rw [latticeQ_eq]

/-- Both directions retain the original unit of rational matrices. -/
def latticeOEquiv : CFSG.Monster.ScalarKernel.latticeO ≃*
    VOA.Moonshine.MonsterGriess.ScalarKernel.latticeO where
  toFun g := ⟨g.1, (latticeO_membership g.1).mp g.property⟩
  invFun g := ⟨g.1, (latticeO_membership g.1).mpr g.property⟩
  left_inv g := by apply Subtype.ext; rfl
  right_inv g := by apply Subtype.ext; rfl
  map_mul' g k := by apply Subtype.ext; rfl

@[simp] theorem forward_mat (g : CFSG.Monster.ScalarKernel.latticeO) :
    VOA.Moonshine.MonsterGriess.ScalarKernel.mat (latticeOEquiv g) =
      CFSG.Monster.ScalarKernel.mat g := rfl

@[simp] theorem inverse_mat (g : VOA.Moonshine.MonsterGriess.ScalarKernel.latticeO) :
    CFSG.Monster.ScalarKernel.mat (latticeOEquiv.symm g) =
      VOA.Moonshine.MonsterGriess.ScalarKernel.mat g := rfl

theorem latVec_eq (g : Matrix (Fin 24) (Fin 24) ℚ) (u : IntVector) :
    CFSG.Monster.ScalarKernel.latVec g u =
      VOA.Moonshine.MonsterGriess.ScalarKernel.latVec g u := rfl

/-- Compare the original integer-lattice actions on every representative. -/
theorem latHom_forward (g : CFSG.Monster.ScalarKernel.latticeO)
    (u : LatticeCFSG) :
    latticeEquiv (CFSG.Monster.ScalarKernel.latHom g u) =
      VOA.Moonshine.MonsterGriess.ScalarKernel.latHom
        (latticeOEquiv g) (latticeEquiv u) := by
  apply Subtype.ext
  change CFSG.Monster.ScalarKernel.latVec
      (CFSG.Monster.ScalarKernel.mat g) (u : IntVector) =
    VOA.Moonshine.MonsterGriess.ScalarKernel.latVec
      (CFSG.Monster.ScalarKernel.mat g) (u : IntVector)
  exact latVec_eq _ _

/-- The original mod-two actions commute with the same quotient transport. -/
theorem modTwoEnd_forward (g : CFSG.Monster.ScalarKernel.latticeO)
    (x : L2CFSG) :
    l2Equiv (CFSG.Monster.ScalarKernel.modTwoEnd g x) =
      VOA.Moonshine.MonsterGriess.ScalarKernel.modTwoEnd
        (latticeOEquiv g) (l2Equiv x) := by
  induction x using Submodule.Quotient.induction_on with
  | H u =>
    simp only [CFSG.Monster.ScalarKernel.modTwoEnd_mk,
      l2_forward_mk, VOA.Moonshine.MonsterGriess.ScalarKernel.modTwoEnd_mk,
      latHom_forward]

end MoonshineMinimal.LatticeOrthogonalCoordinates
