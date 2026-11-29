import CFSG.Monster.Griess.Space
import VOA.Moonshine.MonsterGriess.Algebra

/-!
The symmetric-matrix summands of the two original Griess spaces.
The maps retain each rational matrix entry. No other summand is identified.
-/
namespace MoonshineMinimal.SymmetricCoordinates

/-- The forward map changes only the proof that the matrix is symmetric. -/
def toFedorPopov : CFSG.Monster.Griess.symMat →ₗ[ℚ]
    VOA.Moonshine.MonsterGriess.symMat where
  toFun A := ⟨(A : Matrix (Fin 24) (Fin 24) ℚ),
    VOA.Moonshine.MonsterGriess.mem_symMat.mpr
      (CFSG.Monster.Griess.mem_symMat.mp A.property)⟩
  map_add' A B := by
    apply Subtype.ext
    rfl
  map_smul' c A := by
    apply Subtype.ext
    rfl

/-- The inverse map likewise retains the original rational matrix. -/
def toCFSG : VOA.Moonshine.MonsterGriess.symMat →ₗ[ℚ]
    CFSG.Monster.Griess.symMat where
  toFun A := ⟨(A : Matrix (Fin 24) (Fin 24) ℚ),
    CFSG.Monster.Griess.mem_symMat.mpr
      (VOA.Moonshine.MonsterGriess.mem_symMat.mp A.property)⟩
  map_add' A B := by
    apply Subtype.ext
    rfl
  map_smul' c A := by
    apply Subtype.ext
    rfl

/-- An explicit linear equivalence of the original symmetric-matrix carriers. -/
def symmetricMatrixEquiv : CFSG.Monster.Griess.symMat ≃ₗ[ℚ]
    VOA.Moonshine.MonsterGriess.symMat where
  toFun := toFedorPopov
  invFun := toCFSG
  left_inv A := by
    apply Subtype.ext
    rfl
  right_inv A := by
    apply Subtype.ext
    rfl
  map_add' := toFedorPopov.map_add
  map_smul' := toFedorPopov.map_smul

@[simp] theorem forward_matrix (A : CFSG.Monster.Griess.symMat) :
    (symmetricMatrixEquiv A : Matrix (Fin 24) (Fin 24) ℚ) =
      (A : Matrix (Fin 24) (Fin 24) ℚ) := rfl

@[simp] theorem inverse_matrix (A : VOA.Moonshine.MonsterGriess.symMat) :
    (symmetricMatrixEquiv.symm A : Matrix (Fin 24) (Fin 24) ℚ) =
      (A : Matrix (Fin 24) (Fin 24) ℚ) := rfl

@[simp] theorem left_inverse (A : CFSG.Monster.Griess.symMat) :
    symmetricMatrixEquiv.symm (symmetricMatrixEquiv A) = A :=
  symmetricMatrixEquiv.symm_apply_apply A

@[simp] theorem right_inverse (A : VOA.Moonshine.MonsterGriess.symMat) :
    symmetricMatrixEquiv (symmetricMatrixEquiv.symm A) = A :=
  symmetricMatrixEquiv.apply_symm_apply A

@[simp] theorem forward_entry (A : CFSG.Monster.Griess.symMat) (i j : Fin 24) :
    (symmetricMatrixEquiv A : Matrix (Fin 24) (Fin 24) ℚ) i j =
      (A : Matrix (Fin 24) (Fin 24) ℚ) i j := rfl

@[simp] theorem inverse_entry (A : VOA.Moonshine.MonsterGriess.symMat) (i j : Fin 24) :
    (symmetricMatrixEquiv.symm A : Matrix (Fin 24) (Fin 24) ℚ) i j =
      (A : Matrix (Fin 24) (Fin 24) ℚ) i j := rfl

/-- The first-summand inclusion in CFSG's original `SpaceB`. -/
def embedCFSG : CFSG.Monster.Griess.symMat →ₗ[ℚ]
    CFSG.Monster.Griess.SpaceB where
  toFun A := (A, 0, 0)
  map_add' A B := by
    apply Prod.ext
    · rfl
    · apply Prod.ext
      · change (0 : CFSG.Monster.Griess.SpaceX) = 0 + 0
        exact (zero_add 0).symm
      · change (0 : CFSG.Monster.Griess.SpaceW) = 0 + 0
        exact (zero_add 0).symm
  map_smul' c A := by
    apply Prod.ext
    · rfl
    · apply Prod.ext
      · change (0 : CFSG.Monster.Griess.SpaceX) = c • 0
        exact (smul_zero c).symm
      · change (0 : CFSG.Monster.Griess.SpaceW) = c • 0
        exact (smul_zero c).symm

/-- The first-summand inclusion in FedorPopov's original `SpaceB`. -/
def embedFedorPopov : VOA.Moonshine.MonsterGriess.symMat →ₗ[ℚ]
    VOA.Moonshine.MonsterGriess.SpaceB where
  toFun A := (A, 0, 0)
  map_add' A B := by
    apply Prod.ext
    · rfl
    · apply Prod.ext
      · change (0 : VOA.Moonshine.MonsterGriess.SpaceX) = 0 + 0
        exact (zero_add 0).symm
      · change (0 : VOA.Moonshine.MonsterGriess.SpaceW) = 0 + 0
        exact (zero_add 0).symm
  map_smul' c A := by
    apply Prod.ext
    · rfl
    · apply Prod.ext
      · change (0 : VOA.Moonshine.MonsterGriess.SpaceX) = c • 0
        exact (smul_zero c).symm
      · change (0 : VOA.Moonshine.MonsterGriess.SpaceW) = c • 0
        exact (smul_zero c).symm

@[simp] theorem embedCFSG_apply (A : CFSG.Monster.Griess.symMat) :
    embedCFSG A = (A, 0, 0) := rfl

@[simp] theorem embedFedorPopov_apply (A : VOA.Moonshine.MonsterGriess.symMat) :
    embedFedorPopov A = (A, 0, 0) := rfl

theorem embedCFSG_injective : Function.Injective embedCFSG := by
  intro A B h
  exact congrArg Prod.fst h

theorem embedFedorPopov_injective : Function.Injective embedFedorPopov := by
  intro A B h
  exact congrArg Prod.fst h

/-- On the CFSG matrix summand, the original form is the original trace form. -/
theorem cfsg_bform_trace (A B : CFSG.Monster.Griess.symMat) :
    CFSG.Monster.Griess.bform (embedCFSG A) (embedCFSG B) =
      Matrix.trace ((A : Matrix (Fin 24) (Fin 24) ℚ) *
        (B : Matrix (Fin 24) (Fin 24) ℚ)) := by
  rw [CFSG.Monster.Griess.bform_apply]
  change Matrix.trace ((A : Matrix (Fin 24) (Fin 24) ℚ) *
      (B : Matrix (Fin 24) (Fin 24) ℚ)) +
    (∑ c, (0 : CFSG.Monster.Griess.SpaceX) c * (0 : CFSG.Monster.Griess.SpaceX) c) +
    (∑ j, ∑ i, (0 : CFSG.Monster.Griess.SpaceW) j i *
      (0 : CFSG.Monster.Griess.SpaceW) j i) = _
  simp only [Pi.zero_apply, Matrix.zero_apply, mul_zero, Finset.sum_const_zero, add_zero]

/-- On FedorPopov's matrix summand, the original form is the same trace form. -/
theorem fedorPopov_bform_trace (A B : VOA.Moonshine.MonsterGriess.symMat) :
    VOA.Moonshine.MonsterGriess.bform (embedFedorPopov A) (embedFedorPopov B) =
      Matrix.trace ((A : Matrix (Fin 24) (Fin 24) ℚ) *
        (B : Matrix (Fin 24) (Fin 24) ℚ)) := by
  rw [VOA.Moonshine.MonsterGriess.bform_apply]
  change Matrix.trace ((A : Matrix (Fin 24) (Fin 24) ℚ) *
      (B : Matrix (Fin 24) (Fin 24) ℚ)) +
    (∑ c, (0 : VOA.Moonshine.MonsterGriess.SpaceX) c *
      (0 : VOA.Moonshine.MonsterGriess.SpaceX) c) +
    (∑ j, ∑ i, (0 : VOA.Moonshine.MonsterGriess.SpaceW) j i *
      (0 : VOA.Moonshine.MonsterGriess.SpaceW) j i) = _
  simp only [Pi.zero_apply, Matrix.zero_apply, mul_zero, Finset.sum_const_zero, add_zero]

/-- Compatibility of the two original forms on the identified matrix summands. -/
theorem bform_compatibility (A B : CFSG.Monster.Griess.symMat) :
    VOA.Moonshine.MonsterGriess.bform
      (embedFedorPopov (symmetricMatrixEquiv A)) (embedFedorPopov (symmetricMatrixEquiv B)) =
      CFSG.Monster.Griess.bform (embedCFSG A) (embedCFSG B) :=
  (fedorPopov_bform_trace (symmetricMatrixEquiv A) (symmetricMatrixEquiv B)).trans
    (cfsg_bform_trace A B).symm

end MoonshineMinimal.SymmetricCoordinates
