import CFSG.Monster.Spin.Pairing
import VOA.Moonshine.MonsterGriess.Spin

/-!
Coordinate transports between the original binary Golay code and cocode
carriers. The twelve named generators have identical bit masks. Codewords
retain their original 24 bits, and cocode classes retain their representatives.

This source is a compile-pending candidate. It does not yet identify short
indices, the original lattice maps, or the Griess product.
-/
namespace MoonshineMinimal.GolayCoordinates

abbrev Word := Fin 24 → ZMod 2

/-- Compare the named original generators through their original bit masks. -/
theorem generator_eq (i : Fin 12) :
    CFSG.Monster.Code.B i = VOA.Moonshine.MonsterGriess.Code.B i := by
  rw [CFSG.Monster.Code.B_eq_bvec, VOA.Moonshine.MonsterGriess.Code.B_eq_bvec]
  rfl

/-- Both original Golay submodules are spanned by these same twelve words. -/
theorem code_submodule_eq :
    CFSG.Monster.Code.C = VOA.Moonshine.MonsterGriess.Code.C := by
  have hB : CFSG.Monster.Code.B = VOA.Moonshine.MonsterGriess.Code.B :=
    funext generator_eq
  rw [← CFSG.Monster.Code.span_B, ← VOA.Moonshine.MonsterGriess.Code.span_B, hB]

/-- The forward codeword map retains the original 24 binary coordinates. -/
def codeToFedorPopov : CFSG.Monster.Code.C →ₗ[ZMod 2]
    VOA.Moonshine.MonsterGriess.Code.C where
  toFun a := ⟨(a : Word), by rw [← code_submodule_eq]; exact a.property⟩
  map_add' a b := by apply Subtype.ext; rfl
  map_smul' c a := by apply Subtype.ext; rfl

/-- The inverse codeword map retains the same coordinates. -/
def codeToCFSG : VOA.Moonshine.MonsterGriess.Code.C →ₗ[ZMod 2]
    CFSG.Monster.Code.C where
  toFun a := ⟨(a : Word), by rw [code_submodule_eq]; exact a.property⟩
  map_add' a b := by apply Subtype.ext; rfl
  map_smul' c a := by apply Subtype.ext; rfl

def codeEquiv : CFSG.Monster.Code.C ≃ₗ[ZMod 2]
    VOA.Moonshine.MonsterGriess.Code.C where
  toFun := codeToFedorPopov
  invFun := codeToCFSG
  left_inv a := by apply Subtype.ext; rfl
  right_inv a := by apply Subtype.ext; rfl
  map_add' := codeToFedorPopov.map_add
  map_smul' := codeToFedorPopov.map_smul

@[simp] theorem code_forward_word (a : CFSG.Monster.Code.C) :
    (codeEquiv a : Word) = (a : Word) := rfl

@[simp] theorem code_inverse_word (a : VOA.Moonshine.MonsterGriess.Code.C) :
    (codeEquiv.symm a : Word) = (a : Word) := rfl

@[simp] theorem code_forward_entry (a : CFSG.Monster.Code.C) (i : Fin 24) :
    (codeEquiv a : Word) i = (a : Word) i := rfl

@[simp] theorem code_inverse_entry (a : VOA.Moonshine.MonsterGriess.Code.C) (i : Fin 24) :
    (codeEquiv.symm a : Word) i = (a : Word) i := rfl

/-- The original twelve-coordinate projections have identical formulas. -/
theorem psi_eq (x : Word) :
    CFSG.Monster.Code.ψ x = VOA.Moonshine.MonsterGriess.Code.ψ x := rfl

/-- The distinguished coordinate defining the spin kernel is preserved. -/
theorem mu_forward (a : CFSG.Monster.Code.C) :
    VOA.Moonshine.MonsterGriess.Spin.μ₀ (codeEquiv a) =
      CFSG.Monster.Spin.μ₀ a := by
  change VOA.Moonshine.MonsterGriess.Code.ψ (a : Word) 0 =
    CFSG.Monster.Code.ψ (a : Word) 0
  exact (congrFun (psi_eq (a : Word)) 0).symm

theorem mu_inverse (a : VOA.Moonshine.MonsterGriess.Code.C) :
    CFSG.Monster.Spin.μ₀ (codeEquiv.symm a) =
      VOA.Moonshine.MonsterGriess.Spin.μ₀ a := by
  change CFSG.Monster.Code.ψ (a : Word) 0 =
    VOA.Moonshine.MonsterGriess.Code.ψ (a : Word) 0
  exact congrFun (psi_eq (a : Word)) 0

/-- Restrict the same codeword transport to the original kernels of μ₀. -/
def codeZeroEquiv : CFSG.Monster.Spin.C₀ ≃ₗ[ZMod 2]
    VOA.Moonshine.MonsterGriess.Spin.C₀ where
  toFun a := ⟨codeEquiv (a : CFSG.Monster.Code.C), by
    apply VOA.Moonshine.MonsterGriess.Spin.mem_C₀.mpr
    rw [mu_forward]
    exact CFSG.Monster.Spin.mem_C₀.mp a.property⟩
  invFun a := ⟨codeEquiv.symm (a : VOA.Moonshine.MonsterGriess.Code.C), by
    apply CFSG.Monster.Spin.mem_C₀.mpr
    rw [mu_inverse]
    exact VOA.Moonshine.MonsterGriess.Spin.mem_C₀.mp a.property⟩
  left_inv a := by apply Subtype.ext; exact codeEquiv.symm_apply_apply _
  right_inv a := by apply Subtype.ext; exact codeEquiv.apply_symm_apply _
  map_add' a b := by apply Subtype.ext; exact codeEquiv.map_add _ _
  map_smul' c a := by apply Subtype.ext; exact codeEquiv.map_smul _ _

@[simp] theorem codeZero_forward_word (a : CFSG.Monster.Spin.C₀) :
    ((codeZeroEquiv a : VOA.Moonshine.MonsterGriess.Code.C) : Word) =
      ((a : CFSG.Monster.Code.C) : Word) := rfl

@[simp] theorem codeZero_inverse_word (a : VOA.Moonshine.MonsterGriess.Spin.C₀) :
    ((codeZeroEquiv.symm a : CFSG.Monster.Code.C) : Word) =
      ((a : VOA.Moonshine.MonsterGriess.Code.C) : Word) := rfl

/-- The named quotient transport induced by the identity on binary words. -/
def cocodeEquiv : CFSG.Monster.Spin.Cocode ≃ₗ[ZMod 2]
    VOA.Moonshine.MonsterGriess.Spin.Cocode :=
  Submodule.Quotient.equiv CFSG.Monster.Code.C VOA.Moonshine.MonsterGriess.Code.C
    (LinearEquiv.refl (ZMod 2) Word) (by
      change CFSG.Monster.Code.C.map LinearMap.id = VOA.Moonshine.MonsterGriess.Code.C
      rw [Submodule.map_id, code_submodule_eq])

@[simp] theorem cocode_forward_mk (x : Word) :
    cocodeEquiv (Submodule.Quotient.mk x) = Submodule.Quotient.mk x := rfl

@[simp] theorem cocode_inverse_mk (x : Word) :
    cocodeEquiv.symm (Submodule.Quotient.mk x) = Submodule.Quotient.mk x := rfl

/-- The original pairings agree on the unchanged words and quotient classes. -/
theorem pair_compatibility (a : CFSG.Monster.Code.C) (δ : CFSG.Monster.Spin.Cocode) :
    VOA.Moonshine.MonsterGriess.Spin.pair (codeEquiv a) (cocodeEquiv δ) =
      CFSG.Monster.Spin.pair a δ := by
  induction δ using Submodule.Quotient.induction_on with
  | H x =>
    rw [cocode_forward_mk, VOA.Moonshine.MonsterGriess.Spin.pair_mk,
      CFSG.Monster.Spin.pair_mk]
    rfl

end MoonshineMinimal.GolayCoordinates
