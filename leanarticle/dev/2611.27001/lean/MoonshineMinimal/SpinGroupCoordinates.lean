import MoonshineMinimal.SpinCoordinates
import MoonshineMinimal.LatticeCoordinates
import CFSG.Monster.Spin.Extraspecial
import CFSG.Monster.Griess.Short
import VOA.Moonshine.MonsterGriess.GriessTrilinear
import Mathlib.LinearAlgebra.Matrix.Reindex
import Mathlib.Algebra.Group.Units.Equiv

/-!
Transport the original spin groups by the specified spin-index map. The
matrix-level map reindexes both rows and columns; units retain the reindexed
inverse. The group Q is the original closure of XU and DU in each library.

Its coordinate map composes the two named upstream `spinEquiv` maps with the
explicit sign/codeword/cocode map below. Any choice in these upstream inverse
maps remains attributable to those named upstream definitions. No arbitrary
whole-group equivalence is selected here.

Compile-pending candidate. This does not prove visible-group containment.
-/
namespace MoonshineMinimal.SpinGroupCoordinates

open GolayCoordinates CocycleCoordinates SpinCoordinates LatticeCoordinates

noncomputable section

def spinMatrixEquiv : Matrix CFSG.Monster.Spin.SpinIdx CFSG.Monster.Spin.SpinIdx ℚ ≃ₐ[ℚ]
    Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
      VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ :=
  Matrix.reindexAlgEquiv ℚ ℚ spinIndexEquiv

def spinGLEquiv : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ ≃*
    Matrix.GeneralLinearGroup VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ :=
  Units.mapEquiv spinMatrixEquiv.toRingEquiv.toMulEquiv

@[simp] theorem gl_forward_entry (g : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ)
    (i j : VOA.Moonshine.MonsterGriess.Spin.SpinIdx) :
    (spinGLEquiv g : Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
      VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ) i j =
      (g : Matrix CFSG.Monster.Spin.SpinIdx CFSG.Monster.Spin.SpinIdx ℚ)
        (spinIndexEquiv.symm i) (spinIndexEquiv.symm j) := rfl

@[simp] theorem gl_inverse_entry
    (g : Matrix.GeneralLinearGroup VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ)
    (i j : CFSG.Monster.Spin.SpinIdx) :
    (spinGLEquiv.symm g : Matrix CFSG.Monster.Spin.SpinIdx CFSG.Monster.Spin.SpinIdx ℚ) i j =
      (g : Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
        VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ) (spinIndexEquiv i) (spinIndexEquiv j) := rfl

/-- Preserve the original sign and transport exactly the codeword and cocode. -/
def spinCoordEquiv : CFSG.Monster.Spin.SpinCoord ≃*
    VOA.Moonshine.MonsterGriess.Spin.SpinCoord where
  toFun x := ⟨x.s, codeEquiv x.a, cocodeEquiv x.δ⟩
  invFun x := ⟨x.s, codeEquiv.symm x.a, cocodeEquiv.symm x.δ⟩
  left_inv x := CFSG.Monster.Spin.SpinCoord.ext rfl
    (codeEquiv.symm_apply_apply x.a) (cocodeEquiv.symm_apply_apply x.δ)
  right_inv x := VOA.Moonshine.MonsterGriess.Spin.SpinCoord.ext rfl
    (codeEquiv.apply_symm_apply x.a) (cocodeEquiv.apply_symm_apply x.δ)
  map_mul' x y := by
    apply VOA.Moonshine.MonsterGriess.Spin.SpinCoord.ext
    · change x.s + y.s + CFSG.Monster.Spin.pair y.a x.δ =
        x.s + y.s + VOA.Moonshine.MonsterGriess.Spin.pair
          (codeEquiv y.a) (cocodeEquiv x.δ)
      rw [pair_compatibility]
    · exact codeEquiv.map_add x.a y.a
    · exact cocodeEquiv.map_add x.δ y.δ

@[simp] theorem coord_forward_sign (x : CFSG.Monster.Spin.SpinCoord) :
    (spinCoordEquiv x).s = x.s := rfl

@[simp] theorem coord_forward_code (x : CFSG.Monster.Spin.SpinCoord) :
    (spinCoordEquiv x).a = codeEquiv x.a := rfl

@[simp] theorem coord_forward_cocode (x : CFSG.Monster.Spin.SpinCoord) :
    (spinCoordEquiv x).δ = cocodeEquiv x.δ := rfl

def parkerEquiv : CFSG.Monster.Code.Parker ≃* VOA.Moonshine.MonsterGriess.Code.Parker where
  toFun x := ⟨codeEquiv x.code, x.sign⟩
  invFun x := ⟨codeEquiv.symm x.code, x.sign⟩
  left_inv x := CFSG.Monster.Code.Parker.ext (codeEquiv.symm_apply_apply x.code) rfl
  right_inv x := VOA.Moonshine.MonsterGriess.Code.Parker.ext (codeEquiv.apply_symm_apply x.code) rfl
  map_mul' x y := by
    apply VOA.Moonshine.MonsterGriess.Code.Parker.ext
    · exact codeEquiv.map_add x.code y.code
    · change x.sign + y.sign + CFSG.Monster.Code.θ x.code y.code =
        x.sign + y.sign + VOA.Moonshine.MonsterGriess.Code.θ
          (codeEquiv x.code) (codeEquiv y.code)
      rw [theta_forward]

/-- The original general unit constructor commutes with index reindexing. -/
theorem toGL_forward (x : CFSG.Monster.Spin.SpinCoord) :
    spinGLEquiv (CFSG.Monster.Spin.toGL x) =
      VOA.Moonshine.MonsterGriess.Spin.toGL (spinCoordEquiv x) := by
  apply Units.ext
  ext i j
  obtain ⟨k, rfl⟩ := spinIndexEquiv.surjective i
  obtain ⟨l, rfl⟩ := spinIndexEquiv.surjective j
  simp only [gl_forward_entry, spinIndexEquiv.symm_apply_apply,
    CFSG.Monster.Spin.coe_toGL, VOA.Moonshine.MonsterGriess.Spin.coe_toGL]
  exact (qmat_forward_entry x.s x.a x.δ k l).symm

theorem XU_forward (x : CFSG.Monster.Code.Parker) :
    spinGLEquiv (CFSG.Monster.Spin.XU x) =
      VOA.Moonshine.MonsterGriess.Spin.XU (parkerEquiv x) := by
  rw [CFSG.Monster.Spin.XU_eq_toGL, toGL_forward,
    VOA.Moonshine.MonsterGriess.Spin.XU_eq_toGL]
  congr 1
  apply VOA.Moonshine.MonsterGriess.Spin.SpinCoord.ext
  · rfl
  · rfl
  · exact thetaD_forward x.code

theorem DU_forward (δ : CFSG.Monster.Spin.Cocode) :
    spinGLEquiv (CFSG.Monster.Spin.DU δ) =
      VOA.Moonshine.MonsterGriess.Spin.DU (cocodeEquiv δ) := by
  rw [CFSG.Monster.Spin.DU_eq_toGL, toGL_forward,
    VOA.Moonshine.MonsterGriess.Spin.DU_eq_toGL]
  all_goals
    change VOA.Moonshine.MonsterGriess.Spin.toGL ⟨0, codeEquiv 0, cocodeEquiv δ⟩ =
      VOA.Moonshine.MonsterGriess.Spin.toGL ⟨0, 0, cocodeEquiv δ⟩
    rw [map_zero]

theorem TU_forward (a : CFSG.Monster.Code.C) :
    spinGLEquiv (CFSG.Monster.Spin.TU a) =
      VOA.Moonshine.MonsterGriess.Spin.TU (codeEquiv a) := by
  rw [CFSG.Monster.Spin.TU_eq_toGL, toGL_forward,
    VOA.Moonshine.MonsterGriess.Spin.TU_eq_toGL]
  all_goals
    change VOA.Moonshine.MonsterGriess.Spin.toGL ⟨0, codeEquiv a, cocodeEquiv 0⟩ =
      VOA.Moonshine.MonsterGriess.Spin.toGL ⟨0, codeEquiv a, 0⟩
    rw [map_zero]

/-- Assemble the named original Q-coordinate maps through the explicit transport. -/
def QEquiv : CFSG.Monster.Spin.Q ≃* VOA.Moonshine.MonsterGriess.Spin.Q :=
  (CFSG.Monster.Spin.spinEquiv.symm.trans spinCoordEquiv).trans
    VOA.Moonshine.MonsterGriess.Spin.spinEquiv

theorem Q_forward_spinCoord (x : CFSG.Monster.Spin.SpinCoord) :
    QEquiv (CFSG.Monster.Spin.spinEquiv x) =
      VOA.Moonshine.MonsterGriess.Spin.spinEquiv (spinCoordEquiv x) := by
  change VOA.Moonshine.MonsterGriess.Spin.spinEquiv
      (spinCoordEquiv (CFSG.Monster.Spin.spinEquiv.symm (CFSG.Monster.Spin.spinEquiv x))) = _
  rw [CFSG.Monster.Spin.spinEquiv.symm_apply_apply]

theorem Q_coordinate_forward (r : CFSG.Monster.Spin.Q) :
    VOA.Moonshine.MonsterGriess.Spin.spinEquiv.symm (QEquiv r) =
      spinCoordEquiv (CFSG.Monster.Spin.spinEquiv.symm r) :=
  VOA.Moonshine.MonsterGriess.Spin.spinEquiv.symm_apply_apply _

/-- The Q-coordinate map is exactly the restriction of the matrix GL map. -/
theorem Q_gl_compatibility (r : CFSG.Monster.Spin.Q) :
    (QEquiv r : Matrix.GeneralLinearGroup VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ) =
      spinGLEquiv (r : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ) := by
  obtain ⟨x, rfl⟩ := CFSG.Monster.Spin.spinEquiv.surjective r
  rw [Q_forward_spinCoord, CFSG.Monster.Spin.coe_spinEquiv]
  change VOA.Moonshine.MonsterGriess.Spin.toGL (spinCoordEquiv x) =
    spinGLEquiv (CFSG.Monster.Spin.toGL x)
  exact (toGL_forward x).symm

/-- Transport the original closure subgroup, not a replacement group. -/
theorem Q_map : CFSG.Monster.Spin.Q.map spinGLEquiv.toMonoidHom =
    VOA.Moonshine.MonsterGriess.Spin.Q := by
  ext g
  constructor
  · intro hg
    obtain ⟨h, hh, rfl⟩ := Subgroup.mem_map.mp hg
    change spinGLEquiv h ∈ VOA.Moonshine.MonsterGriess.Spin.Q
    exact (Q_gl_compatibility (⟨h, hh⟩ : CFSG.Monster.Spin.Q)) ▸
      (QEquiv (⟨h, hh⟩ : CFSG.Monster.Spin.Q)).property
  · intro hg
    let r : CFSG.Monster.Spin.Q := QEquiv.symm ⟨g, hg⟩
    refine Subgroup.mem_map.mpr ⟨r, r.property, ?_⟩
    change spinGLEquiv (r : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ) = g
    rw [← Q_gl_compatibility]
    change ((QEquiv (QEquiv.symm ⟨g, hg⟩) : VOA.Moonshine.MonsterGriess.Spin.Q) :
      Matrix.GeneralLinearGroup VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ) = g
    rw [QEquiv.apply_symm_apply]

theorem coordOf_forward (r : CFSG.Monster.Spin.Q) :
    VOA.Moonshine.MonsterGriess.coordOf (QEquiv r) =
      (codeEquiv (CFSG.Monster.Griess.coordOf r).1,
        cocodeEquiv (CFSG.Monster.Griess.coordOf r).2) := by
  rw [VOA.Moonshine.MonsterGriess.coordOf, CFSG.Monster.Griess.coordOf,
    Q_coordinate_forward] <;> rfl

theorem centralCoord_forward (r : CFSG.Monster.Spin.Q) :
    VOA.Moonshine.MonsterGriess.centralCoord (QEquiv r) =
      CFSG.Monster.Griess.centralCoord r := by
  rw [VOA.Moonshine.MonsterGriess.centralCoord, CFSG.Monster.Griess.centralCoord,
    Q_coordinate_forward] <;> rfl

theorem rep_forward (a : CFSG.Monster.Code.C) (δ : CFSG.Monster.Spin.Cocode) :
    QEquiv (CFSG.Monster.Griess.rep (a, δ)) =
      VOA.Moonshine.MonsterGriess.rep (codeEquiv a, cocodeEquiv δ) :=
  Q_forward_spinCoord ⟨0, a, δ⟩

def quotientEquiv : (CFSG.Monster.Spin.Q ⧸ Subgroup.center CFSG.Monster.Spin.Q) ≃*
    (VOA.Moonshine.MonsterGriess.Spin.Q ⧸
      Subgroup.center VOA.Moonshine.MonsterGriess.Spin.Q) :=
  QuotientGroup.congr _ _ QEquiv (Subgroup.map_center_eq QEquiv)

@[simp] theorem quotient_forward_mk (r : CFSG.Monster.Spin.Q) :
    quotientEquiv (QuotientGroup.mk r) = QuotientGroup.mk (QEquiv r) := rfl

/-- Compare the two original phi maps on every original quotient class. -/
theorem phi_forward (c : CFSG.Monster.Spin.Q ⧸ Subgroup.center CFSG.Monster.Spin.Q) :
    l2Equiv (Multiplicative.toAdd (CFSG.Monster.SpinLattice.phi c)) =
      Multiplicative.toAdd (VOA.Moonshine.MonsterGriess.SpinLattice.phi (quotientEquiv c)) := by
  refine QuotientGroup.induction_on
    (s := Subgroup.center CFSG.Monster.Spin.Q) c ?_
  intro r
  exact (congrArg l2Equiv (CFSG.Monster.Griess.toAdd_phi_mk r)).trans
    ((phi0_forward (CFSG.Monster.Griess.coordOf r).1
        (CFSG.Monster.Griess.coordOf r).2).trans
      ((congrArg VOA.Moonshine.MonsterGriess.SpinLattice.phi0
          (coordOf_forward r)).symm.trans
        ((VOA.Moonshine.MonsterGriess.toAdd_phi_mk (QEquiv r)).symm.trans
          (congrArg (fun z : VOA.Moonshine.MonsterGriess.Spin.Q ⧸
              Subgroup.center VOA.Moonshine.MonsterGriess.Spin.Q =>
            Multiplicative.toAdd (VOA.Moonshine.MonsterGriess.SpinLattice.phi z))
            (quotient_forward_mk r)).symm)))

end

end MoonshineMinimal.SpinGroupCoordinates
