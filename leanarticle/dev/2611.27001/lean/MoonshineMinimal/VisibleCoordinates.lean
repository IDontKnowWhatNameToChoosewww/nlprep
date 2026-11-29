import MoonshineMinimal.Coordinates
import MoonshineMinimal.SpinGroupCoordinates
import MoonshineMinimal.LatticeOrthogonalCoordinates
import MoonshineMinimal.LiftCoordinates
import CFSG.Monster.Visible.Pair
import VOA.Moonshine.MonsterGriess.VisiblePair
import VOA.Moonshine.MonsterGriess.TrialityFourGroup

/-!
The visible-pair transport uses exactly the spin matrix reindexing and the
unchanged lattice matrices. Its defining predicates are compared through the
original Q subgroup, original phi and original mod-two lattice action.

Compile-pending candidate; no visible containment or NorthStar proof is claimed.
-/
namespace MoonshineMinimal.VisibleCoordinates

open Matrix GolayCoordinates SpinCoordinates ShortCoordinates
  SymmetricCoordinates Coordinates SpinGroupCoordinates LatticeCoordinates
  LatticeOrthogonalCoordinates LiftCoordinates

noncomputable section

theorem dyadic_membership (q : ℚ) :
    q ∈ CFSG.Monster.dyadic ↔ q ∈ VOA.Moonshine.MonsterGriess.dyadic := Iff.rfl

theorem spinMatrix_transpose
    (M : Matrix CFSG.Monster.Spin.SpinIdx CFSG.Monster.Spin.SpinIdx ℚ) :
    spinMatrixEquiv Mᵀ = (spinMatrixEquiv M)ᵀ := rfl

/-- Membership is transported in the original closure subgroup Q. -/
theorem Q_membership (r : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ) :
    r ∈ CFSG.Monster.Spin.Q ↔
      spinGLEquiv r ∈ VOA.Moonshine.MonsterGriess.Spin.Q := by
  constructor
  · intro hr
    rw [← Q_gl_compatibility (⟨r, hr⟩ : CFSG.Monster.Spin.Q)]
    exact (QEquiv (⟨r, hr⟩ : CFSG.Monster.Spin.Q)).property
  · intro hr
    rw [← Q_map] at hr
    obtain ⟨r', hr', he⟩ := Subgroup.mem_map.mp hr
    have h : r' = r := spinGLEquiv.injective he
    exact h ▸ hr'

theorem normalizer_forward (s : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ)
    (hs : CFSG.Monster.Visible.IsDyadicSpinNormalizer s) :
    VOA.Moonshine.MonsterGriess.Visible.IsDyadicSpinNormalizer (spinGLEquiv s) := by
  refine ⟨?_, ?_, (VOA.Moonshine.MonsterGriess.Visible.image_conj_eq_Q_iff _).mpr ?_⟩
  · apply (mem_orthogonalGroup_iff _ _).mpr
    change spinMatrixEquiv (s : Matrix _ _ ℚ) *
      (spinMatrixEquiv (s : Matrix _ _ ℚ))ᵀ = 1
    rw [← spinMatrix_transpose, ← map_mul, hs.mul_transpose, map_one]
  · intro i j
    rw [gl_forward_entry]
    exact (dyadic_membership _).mp (hs.2.1 _ _)
  · intro r
    obtain ⟨r₀, rfl⟩ := spinGLEquiv.surjective r
    rw [← map_inv, ← map_mul, ← map_mul, ← Q_membership, ← Q_membership]
    exact hs.mem_Q_iff r₀

theorem phi_Q_forward (r : CFSG.Monster.Spin.Q) :
    l2Equiv (Multiplicative.toAdd
      (CFSG.Monster.SpinLattice.phi (QuotientGroup.mk r))) =
      Multiplicative.toAdd (VOA.Moonshine.MonsterGriess.SpinLattice.phi
        (QuotientGroup.mk (QEquiv r))) := by
  simpa only [quotient_forward_mk] using phi_forward (QuotientGroup.mk r)

theorem compatible_forward
    (s : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ)
    (g : CFSG.Monster.ScalarKernel.latticeO)
    (hs : CFSG.Monster.Visible.IsCompatible s g) :
    VOA.Moonshine.MonsterGriess.Visible.IsCompatible
      (spinGLEquiv s) (latticeOEquiv g) := by
  intro r r' he
  let rc := QEquiv.symm r
  let rc' := QEquiv.symm r'
  have hr : QEquiv rc = r := QEquiv.apply_symm_apply r
  have hr' : QEquiv rc' = r' := QEquiv.apply_symm_apply r'
  have hrgl : spinGLEquiv (rc : Matrix.GeneralLinearGroup
      CFSG.Monster.Spin.SpinIdx ℚ) = r :=
    (Q_gl_compatibility rc).symm.trans (congrArg Subtype.val hr)
  have hrgl' : spinGLEquiv (rc' : Matrix.GeneralLinearGroup
      CFSG.Monster.Spin.SpinIdx ℚ) = r' :=
    (Q_gl_compatibility rc').symm.trans (congrArg Subtype.val hr')
  have hec : (rc' : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ) =
      s⁻¹ * rc * s := by
    apply spinGLEquiv.injective
    rw [hrgl', map_mul, map_mul, map_inv, hrgl]
    exact he
  calc
    Multiplicative.toAdd (VOA.Moonshine.MonsterGriess.SpinLattice.phi
        (QuotientGroup.mk r')) =
      Multiplicative.toAdd (VOA.Moonshine.MonsterGriess.SpinLattice.phi
        (QuotientGroup.mk (QEquiv rc'))) :=
      congrArg (fun t => Multiplicative.toAdd
        (VOA.Moonshine.MonsterGriess.SpinLattice.phi (QuotientGroup.mk t))) hr'.symm
    _ = l2Equiv (Multiplicative.toAdd
        (CFSG.Monster.SpinLattice.phi (QuotientGroup.mk rc'))) := (phi_Q_forward rc').symm
    _ = l2Equiv (CFSG.Monster.ScalarKernel.modTwoEnd g (Multiplicative.toAdd
        (CFSG.Monster.SpinLattice.phi (QuotientGroup.mk rc)))) :=
      congrArg l2Equiv (hs rc rc' hec)
    _ = VOA.Moonshine.MonsterGriess.ScalarKernel.modTwoEnd (latticeOEquiv g)
        (l2Equiv (Multiplicative.toAdd
          (CFSG.Monster.SpinLattice.phi (QuotientGroup.mk rc)))) := modTwoEnd_forward g _
    _ = VOA.Moonshine.MonsterGriess.ScalarKernel.modTwoEnd (latticeOEquiv g)
        (Multiplicative.toAdd (VOA.Moonshine.MonsterGriess.SpinLattice.phi
          (QuotientGroup.mk (QEquiv rc)))) :=
      congrArg (VOA.Moonshine.MonsterGriess.ScalarKernel.modTwoEnd (latticeOEquiv g))
        (phi_Q_forward rc)
    _ = VOA.Moonshine.MonsterGriess.ScalarKernel.modTwoEnd (latticeOEquiv g)
        (Multiplicative.toAdd (VOA.Moonshine.MonsterGriess.SpinLattice.phi
          (QuotientGroup.mk r))) :=
      congrArg (fun t => VOA.Moonshine.MonsterGriess.ScalarKernel.modTwoEnd
        (latticeOEquiv g) (Multiplicative.toAdd
          (VOA.Moonshine.MonsterGriess.SpinLattice.phi (QuotientGroup.mk t)))) hr

/-- The forward visible-pair map retains both explicitly specified components. -/
def PvisForward : CFSG.Monster.Visible.Pvis →*
    VOA.Moonshine.MonsterGriess.Visible.Pvis where
  toFun p := ⟨(spinGLEquiv p.1.1, latticeOEquiv p.1.2),
    normalizer_forward p.1.1 p.2.1, compatible_forward p.1.1 p.1.2 p.2.2⟩
  map_one' := by apply Subtype.ext; exact Prod.ext spinGLEquiv.map_one latticeOEquiv.map_one
  map_mul' p q := by
    apply Subtype.ext
    exact Prod.ext (spinGLEquiv.map_mul p.1.1 q.1.1) (latticeOEquiv.map_mul p.1.2 q.1.2)

@[simp] theorem pair_forward_spin (p : CFSG.Monster.Visible.Pvis) :
    (PvisForward p).1.1 = spinGLEquiv p.1.1 := rfl

@[simp] theorem pair_forward_lattice (p : CFSG.Monster.Visible.Pvis) :
    (PvisForward p).1.2 = latticeOEquiv p.1.2 := rfl

theorem conjQ_forward (p : CFSG.Monster.Visible.Pvis) (r : CFSG.Monster.Spin.Q) :
    QEquiv (CFSG.Monster.Visible.conjQ p r) =
      VOA.Moonshine.MonsterGriess.Visible.conjQ (PvisForward p) (QEquiv r) := by
  let pF : VOA.Moonshine.MonsterGriess.Visible.Pvis := PvisForward p
  have hs : spinGLEquiv p.1.1 = pF.1.1 := (pair_forward_spin p).symm
  have hr : spinGLEquiv (r : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ) =
      (QEquiv r : Matrix.GeneralLinearGroup VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ) :=
    (Q_gl_compatibility r).symm
  have hi : spinGLEquiv p.1.1⁻¹ = pF.1.1⁻¹ :=
    (spinGLEquiv.map_inv p.1.1).trans
      (congrArg (fun g : Matrix.GeneralLinearGroup
        VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ => g⁻¹) hs)
  have hm : spinGLEquiv (p.1.1⁻¹ *
      (r : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ)) =
      pF.1.1⁻¹ * (QEquiv r : Matrix.GeneralLinearGroup
        VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ) :=
    (spinGLEquiv.map_mul p.1.1⁻¹
      (r : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ)).trans
      (congrArg₂ (fun a b : Matrix.GeneralLinearGroup
        VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ => a * b) hi hr)
  have hc : spinGLEquiv (p.1.1⁻¹ *
      (r : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ) * p.1.1) =
      pF.1.1⁻¹ * (QEquiv r : Matrix.GeneralLinearGroup
        VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ) * pF.1.1 :=
    (spinGLEquiv.map_mul (p.1.1⁻¹ *
      (r : Matrix.GeneralLinearGroup CFSG.Monster.Spin.SpinIdx ℚ)) p.1.1).trans
      (congrArg₂ (fun a b : Matrix.GeneralLinearGroup
        VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ => a * b) hm hs)
  apply Subtype.ext
  exact (Q_gl_compatibility (CFSG.Monster.Visible.conjQ p r)).trans
    ((congrArg spinGLEquiv (CFSG.Monster.Visible.coe_conjQ p r)).trans
      (hc.trans (VOA.Moonshine.MonsterGriess.Visible.coe_conjQ pF (QEquiv r)).symm))

theorem thetaA_forward (g : Matrix (Fin 24) (Fin 24) ℚ)
    (A : CFSG.Monster.Griess.symMat) :
    symmetricMatrixEquiv (CFSG.Monster.Visible.thetaA g A) =
      VOA.Moonshine.MonsterGriess.Visible.thetaA g (symmetricMatrixEquiv A) := by
  apply Subtype.ext
  rfl

/-- General matrix multiplication on spin rows commutes with the same row map. -/
theorem spinMatrix_w_forward
    (s : Matrix CFSG.Monster.Spin.SpinIdx CFSG.Monster.Spin.SpinIdx ℚ)
    (N : CFSG.Monster.Griess.SpaceW) :
    spinMatrixEquiv s * wEquiv N = wEquiv (s * N) := by
  have hs : spinMatrixEquiv s = Matrix.reindex spinIndexEquiv spinIndexEquiv s :=
    congrArg (fun f :
        Matrix CFSG.Monster.Spin.SpinIdx CFSG.Monster.Spin.SpinIdx ℚ →
          Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
            VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ => f s)
      (Matrix.coe_reindexAlgEquiv ℚ ℚ spinIndexEquiv)
  apply Matrix.ext
  intro i j
  have hsEntry (k : VOA.Moonshine.MonsterGriess.Spin.SpinIdx) :
      spinMatrixEquiv s i k = s (spinIndexEquiv.symm i) (spinIndexEquiv.symm k) :=
    (congrArg (fun M : Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
        VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ => M i k) hs).trans
      (congrArg (fun M : Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
          VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ => M i k)
        (Matrix.reindex_apply spinIndexEquiv spinIndexEquiv s))
  calc
    (spinMatrixEquiv s * wEquiv N) i j =
        ∑ k : VOA.Moonshine.MonsterGriess.Spin.SpinIdx,
          spinMatrixEquiv s i k * wEquiv N k j := Matrix.mul_apply
    _ = ∑ k : VOA.Moonshine.MonsterGriess.Spin.SpinIdx,
        s (spinIndexEquiv.symm i) (spinIndexEquiv.symm k) *
          N (spinIndexEquiv.symm k) j := by
      apply Finset.sum_congr rfl
      intro k _
      exact congrArg₂ (fun a b : ℚ => a * b) (hsEntry k) (w_forward_entry N k j)
    _ = ∑ k : CFSG.Monster.Spin.SpinIdx,
        s (spinIndexEquiv.symm i) k * N k j :=
      spinIndexEquiv.symm.sum_comp
        (fun k : CFSG.Monster.Spin.SpinIdx => s (spinIndexEquiv.symm i) k * N k j)
    _ = (s * N) (spinIndexEquiv.symm i) j := Matrix.mul_apply.symm
    _ = wEquiv (s * N) i j := (w_forward_entry (s * N) i j).symm


theorem thetaW_forward
    (s : Matrix CFSG.Monster.Spin.SpinIdx CFSG.Monster.Spin.SpinIdx ℚ)
    (g : Matrix (Fin 24) (Fin 24) ℚ) (N : CFSG.Monster.Griess.SpaceW) :
    wEquiv (CFSG.Monster.Visible.thetaW s g N) =
      VOA.Moonshine.MonsterGriess.Visible.thetaW (spinMatrixEquiv s) g (wEquiv N) := by
  rw [CFSG.Monster.Visible.thetaW_apply, VOA.Moonshine.MonsterGriess.Visible.thetaW_apply,
    w_right_mul, ← spinMatrix_w_forward, spinMatrix_transpose]

theorem thetaX_forward (p : CFSG.Monster.Visible.Pvis)
    (x : CFSG.Monster.Griess.SpaceX) :
    xEquiv (CFSG.Monster.Visible.thetaX p x) =
      VOA.Moonshine.MonsterGriess.Visible.thetaX (PvisForward p) (xEquiv x) := by
  let pF : VOA.Moonshine.MonsterGriess.Visible.Pvis := PvisForward p
  let f : CFSG.Monster.Griess.SpaceX →ₗ[ℚ] VOA.Moonshine.MonsterGriess.SpaceX :=
    xEquiv.toLinearMap.comp (CFSG.Monster.Visible.thetaX p)
  let g : CFSG.Monster.Griess.SpaceX →ₗ[ℚ] VOA.Moonshine.MonsterGriess.SpaceX :=
    (VOA.Moonshine.MonsterGriess.Visible.thetaX pF).comp xEquiv.toLinearMap
  have hb : ∀ c : CFSG.Monster.Griess.ShortIdx,
      f ((Pi.basisFun ℚ CFSG.Monster.Griess.ShortIdx) c) =
        g ((Pi.basisFun ℚ CFSG.Monster.Griess.ShortIdx) c) := by
    intro c
    change xEquiv (CFSG.Monster.Visible.thetaX p
        ((Pi.basisFun ℚ CFSG.Monster.Griess.ShortIdx) c)) =
      VOA.Moonshine.MonsterGriess.Visible.thetaX pF
        (xEquiv ((Pi.basisFun ℚ CFSG.Monster.Griess.ShortIdx) c))
    rw [Pi.basisFun_apply]
    have hrep : QEquiv (CFSG.Monster.Griess.rep c.1) =
        VOA.Moonshine.MonsterGriess.rep (shortEquiv c).1 :=
      (rep_forward c.1.1 c.1.2).trans
        (congrArg VOA.Moonshine.MonsterGriess.rep (index_forward_pair c)).symm
    have hQ : QEquiv (CFSG.Monster.Visible.conjQ p (CFSG.Monster.Griess.rep c.1)) =
        VOA.Moonshine.MonsterGriess.Visible.conjQ pF
          (VOA.Moonshine.MonsterGriess.rep (shortEquiv c).1) :=
      (conjQ_forward p (CFSG.Monster.Griess.rep c.1)).trans
        (congrArg (VOA.Moonshine.MonsterGriess.Visible.conjQ pF) hrep)
    exact (congrArg xEquiv (CFSG.Monster.Visible.thetaX_single p c)).trans
      ((xLift_forward (CFSG.Monster.Visible.conjQ p (CFSG.Monster.Griess.rep c.1))).trans
        ((congrArg VOA.Moonshine.MonsterGriess.Xlift hQ).trans
          ((VOA.Moonshine.MonsterGriess.Visible.thetaX_single pF (shortEquiv c)).symm.trans
            (congrArg (VOA.Moonshine.MonsterGriess.Visible.thetaX pF)
              (x_single_forward c)).symm)))
  have h : f = g :=
    (Pi.basisFun ℚ CFSG.Monster.Griess.ShortIdx).ext
      (R₁ := ℚ) (σ := RingHom.id ℚ) (f₁ := f) (f₂ := g) hb
  exact LinearMap.congr_fun h x

/-- All three original visible action formulas commute with the same H1 map. -/
theorem theta_forward (p : CFSG.Monster.Visible.Pvis)
    (u : CFSG.Monster.Griess.SpaceB) :
    griessEquiv (CFSG.Monster.Visible.theta p u) =
      VOA.Moonshine.MonsterGriess.Visible.theta (PvisForward p) (griessEquiv u) := by
  let pF : VOA.Moonshine.MonsterGriess.Visible.Pvis := PvisForward p
  let vF : VOA.Moonshine.MonsterGriess.SpaceB :=
    (symmetricMatrixEquiv u.1, xEquiv u.2.1, wEquiv u.2.2)
  have hg : VOA.Moonshine.MonsterGriess.ScalarKernel.mat pF.1.2 =
      CFSG.Monster.ScalarKernel.mat p.1.2 :=
    (congrArg VOA.Moonshine.MonsterGriess.ScalarKernel.mat
      (pair_forward_lattice p)).trans (forward_mat p.1.2)
  have hs : (pF.1.1 : Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
      VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ) =
      spinMatrixEquiv (p.1.1 : Matrix CFSG.Monster.Spin.SpinIdx
        CFSG.Monster.Spin.SpinIdx ℚ) := by
    exact (congrArg (fun g : Matrix.GeneralLinearGroup
      VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ =>
        (g : Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
          VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ))
      (pair_forward_spin p)).trans
      (Units.coe_mapEquiv spinMatrixEquiv.toRingEquiv.toMulEquiv p.1.1)
  have hA : symmetricMatrixEquiv
      (CFSG.Monster.Visible.thetaA (CFSG.Monster.ScalarKernel.mat p.1.2) u.1) =
      VOA.Moonshine.MonsterGriess.Visible.thetaA
        (VOA.Moonshine.MonsterGriess.ScalarKernel.mat pF.1.2) vF.1 :=
    (thetaA_forward (CFSG.Monster.ScalarKernel.mat p.1.2) u.1).trans
      (congrArg (fun g : Matrix (Fin 24) (Fin 24) ℚ =>
        VOA.Moonshine.MonsterGriess.Visible.thetaA g (symmetricMatrixEquiv u.1)) hg.symm)
  have hX : xEquiv (CFSG.Monster.Visible.thetaX p u.2.1) =
      VOA.Moonshine.MonsterGriess.Visible.thetaX pF vF.2.1 :=
    thetaX_forward p u.2.1
  have hW : wEquiv (CFSG.Monster.Visible.thetaW
      (p.1.1 : Matrix CFSG.Monster.Spin.SpinIdx CFSG.Monster.Spin.SpinIdx ℚ)
      (CFSG.Monster.ScalarKernel.mat p.1.2) u.2.2) =
      VOA.Moonshine.MonsterGriess.Visible.thetaW
        (pF.1.1 : Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
          VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ)
        (VOA.Moonshine.MonsterGriess.ScalarKernel.mat pF.1.2) vF.2.2 :=
    (thetaW_forward
      (p.1.1 : Matrix CFSG.Monster.Spin.SpinIdx CFSG.Monster.Spin.SpinIdx ℚ)
      (CFSG.Monster.ScalarKernel.mat p.1.2) u.2.2).trans
      (congrArg₂ (fun (s : Matrix VOA.Moonshine.MonsterGriess.Spin.SpinIdx
        VOA.Moonshine.MonsterGriess.Spin.SpinIdx ℚ)
        (g : Matrix (Fin 24) (Fin 24) ℚ) =>
          VOA.Moonshine.MonsterGriess.Visible.thetaW s g (wEquiv u.2.2)) hs.symm hg.symm)
  exact (congrArg griessEquiv (CFSG.Monster.Visible.theta_apply p u)).trans
    ((forward_apply _).trans
      ((Prod.ext hA (Prod.ext hX hW)).trans
        ((VOA.Moonshine.MonsterGriess.Visible.theta_apply pF vF).symm.trans
          (congrArg (VOA.Moonshine.MonsterGriess.Visible.theta pF)
            (forward_apply u)).symm)))

theorem thetaEquiv_forward (p : CFSG.Monster.Visible.Pvis)
    (u : CFSG.Monster.Griess.SpaceB) :
    griessEquiv (CFSG.Monster.Visible.thetaEquiv p u) =
      VOA.Moonshine.MonsterGriess.Visible.thetaEquiv (PvisForward p) (griessEquiv u) :=
  theta_forward p u

theorem thetaEquiv_conjugate (p : CFSG.Monster.Visible.Pvis) :
    griessEquiv.symm.trans ((CFSG.Monster.Visible.thetaEquiv p).trans griessEquiv) =
      VOA.Moonshine.MonsterGriess.Visible.thetaEquiv (PvisForward p) := by
  apply LinearEquiv.ext
  intro v
  exact (thetaEquiv_forward p (griessEquiv.symm v)).trans
    (congrArg (VOA.Moonshine.MonsterGriess.Visible.thetaEquiv (PvisForward p))
      (griessEquiv.apply_symm_apply v))

/-- One-way containment in the original FedorPopov visible group uses this same map. -/
theorem Gvis_forward
    (g : CFSG.Monster.Griess.SpaceB ≃ₗ[ℚ] CFSG.Monster.Griess.SpaceB)
    (hg : g ∈ CFSG.Monster.Visible.Gvis) :
    griessEquiv.symm.trans (g.trans griessEquiv) ∈
      VOA.Moonshine.MonsterGriess.Visible.Gvis := by
  obtain ⟨p, rfl⟩ := CFSG.Monster.Visible.mem_Gvis.mp hg
  rw [thetaEquiv_conjugate]
  exact VOA.Moonshine.MonsterGriess.Visible.mem_Gvis.mpr ⟨PvisForward p, rfl⟩

/-- Use the original generated-group inclusion on the transported visible action. -/
theorem Gvis_forward_mem_Gmat
    (g : CFSG.Monster.Griess.SpaceB ≃ₗ[ℚ] CFSG.Monster.Griess.SpaceB)
    (hg : g ∈ CFSG.Monster.Visible.Gvis) :
    griessEquiv.symm.trans (g.trans griessEquiv) ∈
      VOA.Moonshine.MonsterGriess.Generated.Gmat :=
  VOA.Moonshine.MonsterGriess.Generated.Hmat_le_Gmat (Gvis_forward g hg)

end

end MoonshineMinimal.VisibleCoordinates
