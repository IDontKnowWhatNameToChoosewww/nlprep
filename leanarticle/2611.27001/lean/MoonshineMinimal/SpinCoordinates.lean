import MoonshineMinimal.CocycleCoordinates
import CFSG.Monster.Griess.Space
import VOA.Moonshine.MonsterGriess.Algebra

/-!
Explicit transport of the original spin indices and the matrix-valued `SpaceW`
summands. Each row retains its binary sign and its 24-bit kernel codeword;
the 24 column indices remain unchanged. Finite-sum reindexing preserves the
original W contribution to the Griess bilinear forms.

Compile-pending candidate. This module does not assert containment of visible
actions, triality compatibility, or preservation of the full Griess product.
-/
namespace MoonshineMinimal.SpinCoordinates

open scoped Matrix

open GolayCoordinates

def spinIndexEquiv : CFSG.Monster.Spin.SpinIdx ≃
    VOA.Moonshine.MonsterGriess.Spin.SpinIdx where
  toFun j := (j.1, codeZeroEquiv j.2)
  invFun j := (j.1, codeZeroEquiv.symm j.2)
  left_inv j := Prod.ext rfl (codeZeroEquiv.symm_apply_apply j.2)
  right_inv j := Prod.ext rfl (codeZeroEquiv.apply_symm_apply j.2)

@[simp] theorem index_forward_sign (j : CFSG.Monster.Spin.SpinIdx) :
    (spinIndexEquiv j).1 = j.1 := rfl

@[simp] theorem index_inverse_sign (j : VOA.Moonshine.MonsterGriess.Spin.SpinIdx) :
    (spinIndexEquiv.symm j).1 = j.1 := rfl

@[simp] theorem index_forward_word (j : CFSG.Monster.Spin.SpinIdx) :
    (((spinIndexEquiv j).2 : VOA.Moonshine.MonsterGriess.Code.C) : Word) =
      ((j.2 : CFSG.Monster.Code.C) : Word) := rfl

@[simp] theorem index_inverse_word (j : VOA.Moonshine.MonsterGriess.Spin.SpinIdx) :
    (((spinIndexEquiv.symm j).2 : CFSG.Monster.Code.C) : Word) =
      ((j.2 : VOA.Moonshine.MonsterGriess.Code.C) : Word) := rfl

/-- The forward map reads each old row at the inverse index transport. -/
def wToFedorPopov : CFSG.Monster.Griess.SpaceW →ₗ[ℚ]
    VOA.Moonshine.MonsterGriess.SpaceW where
  toFun A := Matrix.of fun j i => A (spinIndexEquiv.symm j) i
  map_add' A B := by ext j i; rfl
  map_smul' c A := by ext j i; rfl

/-- The inverse map reads each new row at the forward index transport. -/
def wToCFSG : VOA.Moonshine.MonsterGriess.SpaceW →ₗ[ℚ]
    CFSG.Monster.Griess.SpaceW where
  toFun A := Matrix.of fun j i => A (spinIndexEquiv j) i
  map_add' A B := by ext j i; rfl
  map_smul' c A := by ext j i; rfl

def wEquiv : CFSG.Monster.Griess.SpaceW ≃ₗ[ℚ]
    VOA.Moonshine.MonsterGriess.SpaceW where
  toFun := wToFedorPopov
  invFun := wToCFSG
  left_inv A := by
    ext j i
    change A (spinIndexEquiv.symm (spinIndexEquiv j)) i = A j i
    rw [spinIndexEquiv.symm_apply_apply]
  right_inv A := by
    ext j i
    change A (spinIndexEquiv (spinIndexEquiv.symm j)) i = A j i
    rw [spinIndexEquiv.apply_symm_apply]
  map_add' := wToFedorPopov.map_add
  map_smul' := wToFedorPopov.map_smul

@[simp] theorem w_forward_entry (A : CFSG.Monster.Griess.SpaceW)
    (j : VOA.Moonshine.MonsterGriess.Spin.SpinIdx) (i : Fin 24) :
    wEquiv A j i = A (spinIndexEquiv.symm j) i := rfl

@[simp] theorem w_inverse_entry (A : VOA.Moonshine.MonsterGriess.SpaceW)
    (j : CFSG.Monster.Spin.SpinIdx) (i : Fin 24) :
    wEquiv.symm A j i = A (spinIndexEquiv j) i := rfl

theorem w_forward_at_index (A : CFSG.Monster.Griess.SpaceW)
    (j : CFSG.Monster.Spin.SpinIdx) (i : Fin 24) :
    wEquiv A (spinIndexEquiv j) i = A j i := by
  rw [w_forward_entry, spinIndexEquiv.symm_apply_apply]

theorem w_inverse_at_index (A : VOA.Moonshine.MonsterGriess.SpaceW)
    (j : VOA.Moonshine.MonsterGriess.Spin.SpinIdx) (i : Fin 24) :
    wEquiv.symm A (spinIndexEquiv.symm j) i = A j i := by
  rw [w_inverse_entry, spinIndexEquiv.apply_symm_apply]

theorem w_left_inverse (A : CFSG.Monster.Griess.SpaceW) :
    wEquiv.symm (wEquiv A) = A := wEquiv.symm_apply_apply A

theorem w_right_inverse (A : VOA.Moonshine.MonsterGriess.SpaceW) :
    wEquiv (wEquiv.symm A) = A := wEquiv.apply_symm_apply A

/-- Reindex precisely the rows; each original column is unchanged. -/
theorem w_dot_compatibility (A B : CFSG.Monster.Griess.SpaceW) :
    (∑ j, ∑ i, wEquiv A j i * wEquiv B j i) =
      ∑ j, ∑ i, A j i * B j i := by
  change (∑ j, ∑ i, A (spinIndexEquiv.symm j) i * B (spinIndexEquiv.symm j) i) = _
  exact spinIndexEquiv.symm.sum_comp (fun j => ∑ i, A j i * B j i)

theorem cfsg_bform_w (A B : CFSG.Monster.Griess.SpaceW) :
    CFSG.Monster.Griess.bform (0, 0, A) (0, 0, B) =
      ∑ j, ∑ i, A j i * B j i := by
  rw [CFSG.Monster.Griess.bform_apply]
  change Matrix.trace ((0 : Matrix (Fin 24) (Fin 24) ℚ) * 0) +
    (∑ c, (0 : CFSG.Monster.Griess.SpaceX) c * (0 : CFSG.Monster.Griess.SpaceX) c) +
    (∑ j, ∑ i, A j i * B j i) = _
  simp only [Matrix.zero_mul, Matrix.trace_zero, Pi.zero_apply, mul_zero,
    Finset.sum_const_zero, zero_add]

theorem fedorPopov_bform_w (A B : VOA.Moonshine.MonsterGriess.SpaceW) :
    VOA.Moonshine.MonsterGriess.bform (0, 0, A) (0, 0, B) =
      ∑ j, ∑ i, A j i * B j i := by
  rw [VOA.Moonshine.MonsterGriess.bform_apply]
  change Matrix.trace ((0 : Matrix (Fin 24) (Fin 24) ℚ) * 0) +
    (∑ c, (0 : VOA.Moonshine.MonsterGriess.SpaceX) c *
      (0 : VOA.Moonshine.MonsterGriess.SpaceX) c) +
    (∑ j, ∑ i, A j i * B j i) = _
  simp only [Matrix.zero_mul, Matrix.trace_zero, Pi.zero_apply, mul_zero,
    Finset.sum_const_zero, zero_add]

theorem bform_w_compatibility (A B : CFSG.Monster.Griess.SpaceW) :
    VOA.Moonshine.MonsterGriess.bform (0, 0, wEquiv A) (0, 0, wEquiv B) =
      CFSG.Monster.Griess.bform (0, 0, A) (0, 0, B) := by
  rw [fedorPopov_bform_w, cfsg_bform_w, w_dot_compatibility]

theorem omega_forward :
    codeEquiv CFSG.Monster.Spin.ΩC = VOA.Moonshine.MonsterGriess.Spin.ΩC := by
  apply Subtype.ext
  rfl

/-- The original projection uses the same codeword, μ₀ value, and all-one word. -/
theorem pi_forward (a : CFSG.Monster.Code.C) :
    codeZeroEquiv (CFSG.Monster.Spin.π₀ a) =
      VOA.Moonshine.MonsterGriess.Spin.π₀ (codeEquiv a) := by
  apply Subtype.ext
  apply Subtype.ext
  change (a : Word) + CFSG.Monster.Spin.μ₀ a • CFSG.Monster.Code.Ω =
    (a : Word) + VOA.Moonshine.MonsterGriess.Spin.μ₀ (codeEquiv a) •
      VOA.Moonshine.MonsterGriess.Code.Ω
  rw [mu_forward] <;> rfl

theorem shift_forward (a : CFSG.Monster.Code.C) (c : CFSG.Monster.Spin.C₀) :
    codeZeroEquiv (CFSG.Monster.Spin.shift a c) =
      VOA.Moonshine.MonsterGriess.Spin.shift (codeEquiv a) (codeZeroEquiv c) := by
  change codeZeroEquiv (CFSG.Monster.Spin.π₀ ((c : CFSG.Monster.Code.C) + a)) =
    VOA.Moonshine.MonsterGriess.Spin.π₀
      (codeEquiv (c : CFSG.Monster.Code.C) + codeEquiv a)
  rw [pi_forward, map_add]

theorem qPerm_forward (a : CFSG.Monster.Code.C) (δ : CFSG.Monster.Spin.Cocode)
    (j : CFSG.Monster.Spin.SpinIdx) :
    spinIndexEquiv (CFSG.Monster.Spin.qPerm a δ j) =
      VOA.Moonshine.MonsterGriess.Spin.qPerm (codeEquiv a) (cocodeEquiv δ)
        (spinIndexEquiv j) := by
  apply Prod.ext
  · change j.1 + CFSG.Monster.Spin.pair CFSG.Monster.Spin.ΩC δ =
      j.1 + VOA.Moonshine.MonsterGriess.Spin.pair
        VOA.Moonshine.MonsterGriess.Spin.ΩC (cocodeEquiv δ)
    rw [← omega_forward, pair_compatibility]
  · exact shift_forward a j.2

theorem qSign_forward (s : ZMod 2) (a : CFSG.Monster.Code.C)
    (δ : CFSG.Monster.Spin.Cocode) (j : CFSG.Monster.Spin.SpinIdx) :
    VOA.Moonshine.MonsterGriess.Spin.qSign s (codeEquiv a) (cocodeEquiv δ)
        (spinIndexEquiv j) = CFSG.Monster.Spin.qSign s a δ j := by
  change s + j.1 * VOA.Moonshine.MonsterGriess.Spin.μ₀ (codeEquiv a) +
    VOA.Moonshine.MonsterGriess.Spin.pair
      (VOA.Moonshine.MonsterGriess.Spin.shift (codeEquiv a) (codeZeroEquiv j.2) :
        VOA.Moonshine.MonsterGriess.Code.C) (cocodeEquiv δ) =
    s + j.1 * CFSG.Monster.Spin.μ₀ a +
      CFSG.Monster.Spin.pair (CFSG.Monster.Spin.shift a j.2 : CFSG.Monster.Code.C) δ
  rw [← shift_forward]
  change s + j.1 * VOA.Moonshine.MonsterGriess.Spin.μ₀ (codeEquiv a) +
    VOA.Moonshine.MonsterGriess.Spin.pair
      (codeEquiv (CFSG.Monster.Spin.shift a j.2 : CFSG.Monster.Code.C)) (cocodeEquiv δ) =
    s + j.1 * CFSG.Monster.Spin.μ₀ a +
      CFSG.Monster.Spin.pair (CFSG.Monster.Spin.shift a j.2 : CFSG.Monster.Code.C) δ
  rw [mu_forward, pair_compatibility]

/-- Entrywise compatibility of the original signed permutation matrices. -/
theorem qmat_forward_entry (s : ZMod 2) (a : CFSG.Monster.Code.C)
    (δ : CFSG.Monster.Spin.Cocode) (i j : CFSG.Monster.Spin.SpinIdx) :
    VOA.Moonshine.MonsterGriess.Spin.qmatR ℚ s (codeEquiv a) (cocodeEquiv δ)
        (spinIndexEquiv i) (spinIndexEquiv j) =
      CFSG.Monster.Spin.qmatR ℚ s a δ i j := by
  change (if spinIndexEquiv j =
      VOA.Moonshine.MonsterGriess.Spin.qPerm (codeEquiv a) (cocodeEquiv δ)
        (spinIndexEquiv i) then
      VOA.Moonshine.MonsterGriess.Spin.sgnR ℚ
        (VOA.Moonshine.MonsterGriess.Spin.qSign s (codeEquiv a) (cocodeEquiv δ)
          (spinIndexEquiv i)) else 0) =
    if j = CFSG.Monster.Spin.qPerm a δ i then
      CFSG.Monster.Spin.sgnR ℚ (CFSG.Monster.Spin.qSign s a δ i) else 0
  rw [← qPerm_forward, qSign_forward]
  simp only [spinIndexEquiv.injective.eq_iff] <;> rfl

/-- Matrix multiplication on the unchanged column indices commutes with transport. -/
theorem w_right_mul (A : CFSG.Monster.Griess.SpaceW)
    (M : Matrix (Fin 24) (Fin 24) ℚ) :
    wEquiv (A * M) = wEquiv A * M := by
  ext j i
  simp only [w_forward_entry, Matrix.mul_apply]

/-- The original 24×24 Gram matrix is unchanged by row reindexing. -/
theorem w_gram (A B : CFSG.Monster.Griess.SpaceW) :
    (wEquiv A)ᵀ * wEquiv B = Aᵀ * B := by
  ext i k
  simp only [Matrix.mul_apply, Matrix.transpose_apply, w_forward_entry]
  exact spinIndexEquiv.symm.sum_comp (fun j => A j i * B j k)

end MoonshineMinimal.SpinCoordinates
