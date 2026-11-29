import MoonshineMinimal.CocycleCoordinates
import CFSG.Monster.Griess.Short
import VOA.Moonshine.MonsterGriess.Short

/-!
Identity-vector transports between the two original code lattices and their
mod-two quotients. Quotient maps are induced by the explicit lattice map.
This is a compile-pending candidate, not completed Lean verification.
-/
namespace MoonshineMinimal.LatticeCoordinates

open GolayCoordinates

abbrev IntVector := Fin 24 → ℤ
abbrev LatticeCFSG :=
  CFSG.Monster.codeLatticeSubgroup CFSG.Monster.Code.allOnes_mem_C
abbrev LatticeFedorPopov :=
  VOA.Moonshine.MonsterGriess.codeLatticeSubgroup
    VOA.Moonshine.MonsterGriess.Code.allOnes_mem_C
abbrev L2CFSG := CFSG.Monster.SpinLattice.L2
abbrev L2FedorPopov := VOA.Moonshine.MonsterGriess.SpinLattice.L2

/-- The original lattice predicates agree on the unchanged integer vector. -/
theorem lattice_set_eq :
    CFSG.Monster.codeLattice CFSG.Monster.Code.C =
      VOA.Moonshine.MonsterGriess.codeLattice
        VOA.Moonshine.MonsterGriess.Code.C := by
  rw [← code_submodule_eq]
  rfl

theorem lattice_membership (u : IntVector) :
    u ∈ CFSG.Monster.codeLattice CFSG.Monster.Code.C ↔
      u ∈ VOA.Moonshine.MonsterGriess.codeLattice
        VOA.Moonshine.MonsterGriess.Code.C := by
  rw [lattice_set_eq]

/-- The original subgroups have the same carrier in integer coordinates. -/
theorem lattice_subgroup_eq :
    (LatticeCFSG : AddSubgroup IntVector) = LatticeFedorPopov := by
  ext u
  exact lattice_membership u

/-- Both directions retain all twenty-four integer coordinates. -/
def latticeEquiv : LatticeCFSG ≃ₗ[ℤ] LatticeFedorPopov where
  toFun u := ⟨(u : IntVector), (lattice_membership u).mp u.property⟩
  invFun u := ⟨(u : IntVector), (lattice_membership u).mpr u.property⟩
  left_inv u := by apply Subtype.ext; rfl
  right_inv u := by apply Subtype.ext; rfl
  map_add' u v := by apply Subtype.ext; rfl
  map_smul' c u := by apply Subtype.ext; rfl

@[simp] theorem lattice_forward_vector (u : LatticeCFSG) :
    (latticeEquiv u : IntVector) = (u : IntVector) := rfl

@[simp] theorem lattice_inverse_vector (u : LatticeFedorPopov) :
    (latticeEquiv.symm u : IntVector) = (u : IntVector) := rfl

abbrev doubleCFSG : Submodule ℤ LatticeCFSG :=
  LinearMap.range (LinearMap.lsmul ℤ LatticeCFSG (2 : ℤ))
abbrev doubleFedorPopov : Submodule ℤ LatticeFedorPopov :=
  LinearMap.range (LinearMap.lsmul ℤ LatticeFedorPopov (2 : ℤ))

/-- The same map carries precisely the doubles to the doubles. -/
theorem doubles_map :
    doubleCFSG.map (latticeEquiv : LatticeCFSG →ₗ[ℤ] LatticeFedorPopov) =
      doubleFedorPopov := by
  ext w
  constructor
  · intro hw
    obtain ⟨u, hu, h⟩ := Submodule.mem_map.mp hw
    obtain ⟨v, hv⟩ := hu
    refine ⟨latticeEquiv v, ?_⟩
    change (2 : ℤ) • latticeEquiv v = w
    change (2 : ℤ) • v = u at hv
    exact (latticeEquiv.map_smul (2 : ℤ) v).symm.trans
      ((congrArg latticeEquiv hv).trans h)
  · intro hw
    obtain ⟨v, hv⟩ := hw
    refine Submodule.mem_map.mpr
      ⟨(2 : ℤ) • latticeEquiv.symm v, ⟨latticeEquiv.symm v, rfl⟩, ?_⟩
    change latticeEquiv ((2 : ℤ) • latticeEquiv.symm v) = w
    rw [map_smul, latticeEquiv.apply_symm_apply]
    exact hv

/-- The named quotient equivalence induced by the identity-vector map. -/
def quotientIntEquiv : L2CFSG ≃ₗ[ℤ] L2FedorPopov :=
  Submodule.Quotient.equiv doubleCFSG doubleFedorPopov latticeEquiv doubles_map

/-- Rebundle that exact additive map over the original mod-two scalars. -/
def l2Equiv : L2CFSG ≃ₗ[ZMod 2] L2FedorPopov where
  toFun := quotientIntEquiv
  invFun := quotientIntEquiv.symm
  left_inv := quotientIntEquiv.symm_apply_apply
  right_inv := quotientIntEquiv.apply_symm_apply
  map_add' := quotientIntEquiv.map_add
  map_smul' c x := ZMod.map_smul quotientIntEquiv.toAddMonoidHom c x

@[simp] theorem l2_forward_mk (u : LatticeCFSG) :
    l2Equiv (Submodule.Quotient.mk u) =
      Submodule.Quotient.mk (latticeEquiv u) := rfl

@[simp] theorem l2_inverse_mk (u : LatticeFedorPopov) :
    l2Equiv.symm (Submodule.Quotient.mk u) =
      Submodule.Quotient.mk (latticeEquiv.symm u) := rfl

/-- Original `cls` values retain the same lattice representative. -/
theorem cls_forward (u : IntVector)
    (hu : u ∈ CFSG.Monster.codeLattice CFSG.Monster.Code.C) :
    l2Equiv (CFSG.Monster.SpinLattice.cls u hu) =
      VOA.Moonshine.MonsterGriess.SpinLattice.cls u
        ((lattice_membership u).mp hu) := rfl

/-- Preserve the original `classOf`, including its zero value off the lattice. -/
theorem classOf_forward (u : IntVector) :
    l2Equiv (CFSG.Monster.Code.classOf u) =
      VOA.Moonshine.MonsterGriess.Code.classOf u := by
  by_cases hu : u ∈ CFSG.Monster.codeLattice CFSG.Monster.Code.C
  · have huf := (lattice_membership u).mp hu
    simp only [CFSG.Monster.Code.classOf,
      VOA.Moonshine.MonsterGriess.Code.classOf, dite_eq_left hu, dite_eq_left huf]
    rfl
  · have huf : u ∉ VOA.Moonshine.MonsterGriess.codeLattice
        VOA.Moonshine.MonsterGriess.Code.C :=
      fun h => hu ((lattice_membership u).mpr h)
    simp only [CFSG.Monster.Code.classOf,
      VOA.Moonshine.MonsterGriess.Code.classOf, dite_eq_right hu, dite_eq_right huf, map_zero]

/-- Minimal vectors remain the same original integer vectors. -/
theorem minVecs_eq :
    CFSG.Monster.Code.minVecs = VOA.Moonshine.MonsterGriess.Code.minVecs := by
  ext u
  change (u ∈ CFSG.Monster.codeLattice CFSG.Monster.Code.C ∧ _) ↔
    (u ∈ VOA.Moonshine.MonsterGriess.codeLattice
      VOA.Moonshine.MonsterGriess.Code.C ∧ _)
  rw [lattice_set_eq]
  rfl

/-- The original `lamSum` formulas are identical integer vectors. -/
theorem lamSum_eq (x : Word) :
    CFSG.Monster.SpinLattice.lamSum x =
      VOA.Moonshine.MonsterGriess.SpinLattice.lamSum x := rfl

theorem lamVec_forward (x : Word) :
    l2Equiv (CFSG.Monster.SpinLattice.lamVec x) =
      VOA.Moonshine.MonsterGriess.SpinLattice.lamVec x := by
  rw [CFSG.Monster.SpinLattice.lamVec, cls_forward]
  rfl

/-- The original `lamCode` formulas also retain every integer coordinate. -/
theorem lamCode_eq (x : Word) :
    CFSG.Monster.SpinLattice.lamCode x =
      VOA.Moonshine.MonsterGriess.SpinLattice.lamCode x := rfl

theorem lamCodeCls_forward (a : CFSG.Monster.Code.C) :
    l2Equiv (CFSG.Monster.SpinLattice.lamCodeCls a.property) =
      VOA.Moonshine.MonsterGriess.SpinLattice.lamCodeCls
        (codeEquiv a).property := by
  rw [CFSG.Monster.SpinLattice.lamCodeCls, cls_forward]
  rfl

/-- Quotient induction compares the original cocode-to-lattice maps. -/
theorem lamCocode_forward (δ : CFSG.Monster.Spin.Cocode) :
    l2Equiv (CFSG.Monster.SpinLattice.lamCocode δ) =
      VOA.Moonshine.MonsterGriess.SpinLattice.lamCocode (cocodeEquiv δ) := by
  induction δ using Submodule.Quotient.induction_on with
  | H x =>
    exact (congrArg l2Equiv (CFSG.Monster.SpinLattice.lamCocode_mk x)).trans
      ((lamVec_forward x).trans
        (((congrArg VOA.Moonshine.MonsterGriess.SpinLattice.lamCocode
          (cocode_forward_mk x)).trans
          (VOA.Moonshine.MonsterGriess.SpinLattice.lamCocode_mk x)).symm))

theorem lamX_forward (a : CFSG.Monster.Code.C) :
    l2Equiv (CFSG.Monster.SpinLattice.lamX a) =
      VOA.Moonshine.MonsterGriess.SpinLattice.lamX (codeEquiv a) :=
  lamCodeCls_forward a

/-- Use the original cocycle's uniqueness-certified transport. -/
theorem lamT_forward (a : CFSG.Monster.Code.C) :
    l2Equiv (CFSG.Monster.SpinLattice.lamT a) =
      VOA.Moonshine.MonsterGriess.SpinLattice.lamT (codeEquiv a) := by
  rw [CFSG.Monster.SpinLattice.lamT, map_add, lamX_forward, lamCocode_forward,
    CocycleCoordinates.thetaD_forward]
  rfl

/-- Compare values of CFSG's bundled map and FedorPopov's original function. -/
theorem phi0_forward (a : CFSG.Monster.Code.C) (δ : CFSG.Monster.Spin.Cocode) :
    l2Equiv (CFSG.Monster.SpinLattice.phi0 (a, δ)) =
      VOA.Moonshine.MonsterGriess.SpinLattice.phi0 (codeEquiv a, cocodeEquiv δ) := by
  rw [CFSG.Monster.SpinLattice.phi0_apply, map_add, lamT_forward,
    lamCocode_forward, VOA.Moonshine.MonsterGriess.SpinLattice.phi0_apply]

/-- Transport the same minimal-vector witness in both original predicates. -/
theorem isShortCoord_forward (a : CFSG.Monster.Code.C)
    (δ : CFSG.Monster.Spin.Cocode) :
    CFSG.Monster.Griess.IsShortCoord (a, δ) ↔
      VOA.Moonshine.MonsterGriess.IsShortCoord (codeEquiv a, cocodeEquiv δ) := by
  constructor
  · rintro ⟨u, hu, hcl⟩
    refine ⟨u, ?_, ?_⟩
    · rw [← minVecs_eq]
      exact hu
    · calc
        VOA.Moonshine.MonsterGriess.Code.classOf u =
            l2Equiv (CFSG.Monster.Code.classOf u) := (classOf_forward u).symm
        _ = l2Equiv (CFSG.Monster.SpinLattice.phi0 (a, δ)) := congrArg l2Equiv hcl
        _ = VOA.Moonshine.MonsterGriess.SpinLattice.phi0
              (codeEquiv a, cocodeEquiv δ) := phi0_forward a δ
  · rintro ⟨u, hu, hcl⟩
    refine ⟨u, ?_, ?_⟩
    · rw [minVecs_eq]
      exact hu
    · apply l2Equiv.injective
      rw [classOf_forward, phi0_forward]
      exact hcl

end MoonshineMinimal.LatticeCoordinates
