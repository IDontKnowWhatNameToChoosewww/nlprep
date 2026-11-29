import MoonshineMinimal.TrialityIndexCoordinates
import MoonshineMinimal.Coordinates
import MoonshineMinimal.LiftCoordinates
import CFSG.Monster.Griess.TrialityMatrix
import VOA.Moonshine.MonsterGriess.TrialityMatrix
import VOA.Moonshine.MonsterGriess.TrialityFourGroup

/-!
Transport the four original triality-basis families through the same explicit
Griess coordinate map. Octad classes retain their representatives; the original
octRep choices are compared through the named representative independence
theorem. Compile-pending candidate; no endpoint is changed by this module.
-/
namespace MoonshineMinimal.TrialityCoordinates

open GolayCoordinates CocycleCoordinates SpinCoordinates SpinGroupCoordinates
  ShortCoordinates SymmetricCoordinates TrialityIndexCoordinates Coordinates LiftCoordinates

noncomputable section

def ltPairEquiv : CFSG.Monster.Griess.LtPair ≃
    VOA.Moonshine.MonsterGriess.LtPair := Equiv.refl _

def tIndexEquiv : CFSG.Monster.Griess.TIdx ≃ VOA.Moonshine.MonsterGriess.TIdx :=
  (Equiv.refl (Fin 24)).sumCongr
    ((ltPairEquiv.prodCongr (Equiv.refl (Fin 3))).sumCongr
      ((codeZeroEquiv.toEquiv.prodCongr
          ((Equiv.refl (Fin 24)).prodCongr (Equiv.refl (Fin 3)))).sumCongr octIndexEquiv))

@[simp] theorem tIndex_diag (i : Fin 24) :
    tIndexEquiv (.inl i) = .inl i := rfl

@[simp] theorem tIndex_pair (p : CFSG.Monster.Griess.LtPair) (k : Fin 3) :
    tIndexEquiv (.inr (.inl (p, k))) = .inr (.inl (ltPairEquiv p, k)) := rfl

@[simp] theorem tIndex_odd (c : CFSG.Monster.Spin.C₀) (i : Fin 24) (k : Fin 3) :
    tIndexEquiv (.inr (.inr (.inl (c, i, k)))) =
      .inr (.inr (.inl (codeZeroEquiv c, i, k))) := rfl

@[simp] theorem tIndex_oct (d : CFSG.Monster.Griess.OctadWord)
    (v : CFSG.Monster.Octad.EvenQuot (CFSG.Monster.Griess.octSupp d)) :
    tIndexEquiv (.inr (.inr (.inr ⟨d, v⟩))) =
      .inr (.inr (.inr ⟨octadWordEquiv d,
        evenQuotEquiv (CFSG.Monster.Griess.octSupp d) v⟩)) := rfl

theorem basisA_forward (z : CFSG.Monster.Griess.PairIdx) :
    symmetricMatrixEquiv (CFSG.Monster.Griess.basisA z) =
      VOA.Moonshine.MonsterGriess.basisA z := by
  apply Subtype.ext
  ext i j
  rw [forward_entry, CFSG.Monster.Griess.basisA_apply,
    VOA.Moonshine.MonsterGriess.basisA_apply]

theorem rMinus_Q_forward (i j : Fin 24) :
    QEquiv (CFSG.Monster.Griess.rMinus i j) =
      VOA.Moonshine.MonsterGriess.rMinus i j := by
  rw [CFSG.Monster.Griess.rMinus_eq, Q_forward_spinCoord,
    VOA.Moonshine.MonsterGriess.rMinus_eq]
  congr 1

theorem rPlus_Q_forward (i j : Fin 24) :
    QEquiv (CFSG.Monster.Griess.rPlus i j) =
      VOA.Moonshine.MonsterGriess.rPlus i j := by
  rw [CFSG.Monster.Griess.rPlus_eq, Q_forward_spinCoord,
    VOA.Moonshine.MonsterGriess.rPlus_eq]
  congr 1
  apply VOA.Moonshine.MonsterGriess.Spin.SpinCoord.ext
  · rfl
  · exact omega_forward
  · change cocodeEquiv (CFSG.Monster.Spin.thetaD CFSG.Monster.Spin.ΩC +
        CFSG.Monster.Griess.deltaPair i j) = _
    rw [map_add, thetaD_forward, omega_forward, deltaPair_forward]

theorem rOdd_Q_forward (c : CFSG.Monster.Spin.C₀) (i : Fin 24) :
    QEquiv (CFSG.Monster.Griess.rOdd c i) =
      VOA.Moonshine.MonsterGriess.rOdd (codeZeroEquiv c) i := by
  refine (congrArg QEquiv (CFSG.Monster.Griess.rOdd_eq c i)).trans ?_
  refine (Q_forward_spinCoord _).trans ?_
  refine Eq.trans ?_ (VOA.Moonshine.MonsterGriess.rOdd_eq (codeZeroEquiv c) i).symm
  apply congrArg VOA.Moonshine.MonsterGriess.Spin.spinEquiv
  apply VOA.Moonshine.MonsterGriess.Spin.SpinCoord.ext
  · rfl
  · exact aOdd_forward c i
  · refine (cocodeEquiv.map_add _ _).trans ?_
    exact congrArg₂ (fun x y : VOA.Moonshine.MonsterGriess.Spin.Cocode => x + y)
      ((thetaD_forward (CFSG.Monster.Griess.aOdd c i)).trans
        (congrArg VOA.Moonshine.MonsterGriess.Spin.thetaD (aOdd_forward c i)))
      (cocode_forward_mk (Pi.single i 1))

theorem rOct_Q_forward (d : CFSG.Monster.Code.C) (δ : Finset (Fin 24)) :
    QEquiv (CFSG.Monster.Griess.rOct d δ) =
      VOA.Moonshine.MonsterGriess.rOct (codeEquiv d) δ := by
  refine (congrArg QEquiv (CFSG.Monster.Griess.rOct_eq d δ)).trans ?_
  refine (Q_forward_spinCoord _).trans ?_
  refine Eq.trans ?_ (VOA.Moonshine.MonsterGriess.rOct_eq (codeEquiv d) δ).symm
  apply congrArg VOA.Moonshine.MonsterGriess.Spin.spinEquiv
  apply VOA.Moonshine.MonsterGriess.Spin.SpinCoord.ext
  · rfl
  · exact aOct_forward d δ
  · refine (cocodeEquiv.map_add _ _).trans ?_
    exact congrArg₂ (fun x y : VOA.Moonshine.MonsterGriess.Spin.Cocode => x + y)
      ((thetaD_forward (CFSG.Monster.Griess.aOct d δ)).trans
        (congrArg VOA.Moonshine.MonsterGriess.Spin.thetaD (aOct_forward d δ)))
      (cocode_forward_mk (CFSG.Monster.Octad.ind δ))

/-- Compare original chosen representatives through their proved independence. -/
theorem rOctQ_Q_forward (d : CFSG.Monster.Griess.OctadWord)
    (v : CFSG.Monster.Octad.EvenQuot (CFSG.Monster.Griess.octSupp d)) :
    QEquiv (CFSG.Monster.Griess.rOctQ d v) =
      VOA.Moonshine.MonsterGriess.rOctQ (octadWordEquiv d)
        (evenQuotEquiv (CFSG.Monster.Griess.octSupp d) v) := by
  obtain ⟨δ, hδ, he, hv⟩ := CFSG.Monster.Octad.exists_cls_eq v
  have hFv : VOA.Moonshine.MonsterGriess.Octad.cls
      (VOA.Moonshine.MonsterGriess.octSupp (octadWordEquiv d)) δ =
      evenQuotEquiv (CFSG.Monster.Griess.octSupp d) v :=
    (evenQuot_cls_forward (CFSG.Monster.Griess.octSupp d) δ).symm.trans
      (congrArg (evenQuotEquiv (CFSG.Monster.Griess.octSupp d)) hv)
  exact
    (congrArg (fun z : CFSG.Monster.Octad.EvenQuot (CFSG.Monster.Griess.octSupp d) =>
      QEquiv (CFSG.Monster.Griess.rOctQ d z)) hv.symm).trans
    ((congrArg QEquiv (CFSG.Monster.Griess.rOctQ_cls (d := d) hδ he)).trans
    ((rOct_Q_forward d.1 δ).trans
    ((VOA.Moonshine.MonsterGriess.rOctQ_cls (d := octadWordEquiv d) hδ he).symm.trans
      (congrArg (VOA.Moonshine.MonsterGriess.rOctQ (octadWordEquiv d)) hFv))))

theorem tensor_E_forward (η : ZMod 2) (c : CFSG.Monster.Spin.C₀)
    (v : Fin 24 → ℚ) :
    wEquiv (CFSG.Monster.Griess.tensor (CFSG.Monster.Spin.E η c) v) =
      VOA.Moonshine.MonsterGriess.tensor
        (VOA.Moonshine.MonsterGriess.Spin.E η (codeZeroEquiv c)) v := by
  classical
  ext j i
  obtain ⟨k, rfl⟩ := spinIndexEquiv.surjective j
  rw [w_forward_at_index]
  change CFSG.Monster.Spin.E η c k * v i =
    VOA.Moonshine.MonsterGriess.Spin.E η (codeZeroEquiv c) (spinIndexEquiv k) * v i
  simp only [CFSG.Monster.Spin.E, VOA.Moonshine.MonsterGriess.Spin.E,
    Pi.single_apply]
  change (if k = (η, c) then 1 else 0) * v i =
    (if spinIndexEquiv k = spinIndexEquiv (η, c) then 1 else 0) * v i
  by_cases h : k = (η, c)
  · have h' : spinIndexEquiv k = spinIndexEquiv (η, c) :=
      congrArg spinIndexEquiv h
    simp only [if_pos h, if_pos h']
  · have h' : spinIndexEquiv k ≠ spinIndexEquiv (η, c) :=
      fun he => h (spinIndexEquiv.injective he)
    simp only [if_neg h, if_neg h']

/-- All four original basis families use the same previously specified map. -/
theorem tbasis_forward (x : CFSG.Monster.Griess.TIdx) :
    griessEquiv (CFSG.Monster.Griess.tbasis x) =
      VOA.Moonshine.MonsterGriess.tbasis (tIndexEquiv x) := by
  rcases x with i | (p | (q | o))
  · rw [tIndex_diag, CFSG.Monster.Griess.tbasis_diag,
      VOA.Moonshine.MonsterGriess.tbasis_diag, forward_apply]
    simp only [basisA_forward, map_zero]
  · rcases p with ⟨p, k⟩
    fin_cases k
    · change griessEquiv (CFSG.Monster.Griess.tbasis
          (.inr (.inl (p, (0 : Fin 3))))) =
        VOA.Moonshine.MonsterGriess.tbasis
          (.inr (.inl (ltPairEquiv p, (0 : Fin 3))))
      rw [CFSG.Monster.Griess.tbasis_pair_zero,
        VOA.Moonshine.MonsterGriess.tbasis_pair_zero, forward_apply]
      simp only [basisA_forward, map_zero]
      rfl
    · change griessEquiv (CFSG.Monster.Griess.tbasis
          (.inr (.inl (p, (1 : Fin 3))))) =
        VOA.Moonshine.MonsterGriess.tbasis
          (.inr (.inl (ltPairEquiv p, (1 : Fin 3))))
      rw [CFSG.Monster.Griess.tbasis_pair_one,
        VOA.Moonshine.MonsterGriess.tbasis_pair_one, forward_apply]
      simp only [map_zero, map_sub, xLift_forward, rMinus_Q_forward, rPlus_Q_forward]
      rfl
    · change griessEquiv (CFSG.Monster.Griess.tbasis
          (.inr (.inl (p, (2 : Fin 3))))) =
        VOA.Moonshine.MonsterGriess.tbasis
          (.inr (.inl (ltPairEquiv p, (2 : Fin 3))))
      rw [CFSG.Monster.Griess.tbasis_pair_two,
        VOA.Moonshine.MonsterGriess.tbasis_pair_two, forward_apply]
      simp only [map_zero, map_add, xLift_forward, rMinus_Q_forward, rPlus_Q_forward]
      rfl
  · rcases q with ⟨c, i, k⟩
    fin_cases k
    · change griessEquiv (CFSG.Monster.Griess.tbasis
          (.inr (.inr (.inl (c, i, (0 : Fin 3)))))) =
        VOA.Moonshine.MonsterGriess.tbasis
          (.inr (.inr (.inl (codeZeroEquiv c, i, (0 : Fin 3)))))
      rw [CFSG.Monster.Griess.tbasis_odd_zero,
        VOA.Moonshine.MonsterGriess.tbasis_odd_zero, forward_apply]
      simp only [map_zero, xLift_forward, rOdd_Q_forward]
    · change griessEquiv (CFSG.Monster.Griess.tbasis
          (.inr (.inr (.inl (c, i, (1 : Fin 3)))))) =
        VOA.Moonshine.MonsterGriess.tbasis
          (.inr (.inr (.inl (codeZeroEquiv c, i, (1 : Fin 3)))))
      rw [CFSG.Monster.Griess.tbasis_odd_one,
        VOA.Moonshine.MonsterGriess.tbasis_odd_one, forward_apply]
      simp only [map_zero, map_smul, tensor_E_forward] <;> rfl
    · change griessEquiv (CFSG.Monster.Griess.tbasis
          (.inr (.inr (.inl (c, i, (2 : Fin 3)))))) =
        VOA.Moonshine.MonsterGriess.tbasis
          (.inr (.inr (.inl (codeZeroEquiv c, i, (2 : Fin 3)))))
      rw [CFSG.Monster.Griess.tbasis_odd_two,
        VOA.Moonshine.MonsterGriess.tbasis_odd_two, forward_apply]
      simp only [map_zero, map_smul, tensor_E_forward] <;> rfl
  · rcases o with ⟨d, v⟩
    rw [tIndex_oct, CFSG.Monster.Griess.tbasis_oct,
      VOA.Moonshine.MonsterGriess.tbasis_oct, forward_apply]
    simp only [map_zero, xLift_forward, rOctQ_Q_forward]

/-- Compare Fourier/sign coefficients using common legal representatives. -/
theorem octHD_forward (d : CFSG.Monster.Griess.OctadWord)
    (v w : CFSG.Monster.Octad.EvenQuot (CFSG.Monster.Griess.octSupp d)) :
    VOA.Moonshine.MonsterGriess.octHD (octadWordEquiv d)
        (evenQuotEquiv (CFSG.Monster.Griess.octSupp d) v)
        (evenQuotEquiv (CFSG.Monster.Griess.octSupp d) w) =
      CFSG.Monster.Griess.octHD d v w := by
  obtain ⟨δ, hδ, hδe, hv⟩ := CFSG.Monster.Octad.exists_cls_eq v
  obtain ⟨ε, hε, hεe, hw⟩ := CFSG.Monster.Octad.exists_cls_eq w
  have hvF : VOA.Moonshine.MonsterGriess.Octad.cls
      (VOA.Moonshine.MonsterGriess.octSupp (octadWordEquiv d)) δ =
      evenQuotEquiv (CFSG.Monster.Griess.octSupp d) v :=
    (evenQuot_cls_forward (CFSG.Monster.Griess.octSupp d) δ).symm.trans
      (congrArg (evenQuotEquiv (CFSG.Monster.Griess.octSupp d)) hv)
  have hwF : VOA.Moonshine.MonsterGriess.Octad.cls
      (VOA.Moonshine.MonsterGriess.octSupp (octadWordEquiv d)) ε =
      evenQuotEquiv (CFSG.Monster.Griess.octSupp d) w :=
    (evenQuot_cls_forward (CFSG.Monster.Griess.octSupp d) ε).symm.trans
      (congrArg (evenQuotEquiv (CFSG.Monster.Griess.octSupp d)) hw)
  exact
    (congrArg₂ (VOA.Moonshine.MonsterGriess.octHD (octadWordEquiv d)) hvF hwF).symm.trans
    ((VOA.Moonshine.MonsterGriess.octHD_cls (octadWordEquiv d) hδ hδe hε hεe).trans
    ((CFSG.Monster.Griess.octHD_cls d hδ hδe hε hεe).symm.trans
      (congrArg₂ (CFSG.Monster.Griess.octHD d) hv hw)))

/-- On the original basis, the transported action has the original orientation. -/
theorem tauB_tbasis_forward (x : CFSG.Monster.Griess.TIdx) :
    griessEquiv (CFSG.Monster.Griess.tauB (CFSG.Monster.Griess.tbasis x)) =
      VOA.Moonshine.MonsterGriess.tauB (griessEquiv (CFSG.Monster.Griess.tbasis x)) := by
  rw [tbasis_forward]
  rcases x with i | (p | (q | o))
  · rw [CFSG.Monster.Griess.tauB_diag, tbasis_forward, tIndex_diag,
      VOA.Moonshine.MonsterGriess.tauB_diag]
  · rcases p with ⟨p, k⟩
    rw [CFSG.Monster.Griess.tauB_pair, tbasis_forward, tIndex_pair, tIndex_pair,
      VOA.Moonshine.MonsterGriess.tauB_pair]
  · rcases q with ⟨c, i, k⟩
    rw [CFSG.Monster.Griess.tauB_odd, tbasis_forward, tIndex_odd, tIndex_odd,
      VOA.Moonshine.MonsterGriess.tauB_odd]
  · rcases o with ⟨d, v⟩
    let q : CFSG.Monster.Octad.EvenQuot (CFSG.Monster.Griess.octSupp d) ≃ₗ[ZMod 2]
        VOA.Moonshine.MonsterGriess.Octad.EvenQuot
          (VOA.Moonshine.MonsterGriess.octSupp (octadWordEquiv d)) :=
      evenQuotEquiv (CFSG.Monster.Griess.octSupp d)
    have hIdx : VOA.Moonshine.MonsterGriess.tbasis
        (tIndexEquiv (.inr (.inr (.inr ⟨d, v⟩)))) =
        VOA.Moonshine.MonsterGriess.tbasis (.inr (.inr (.inr ⟨octadWordEquiv d, q v⟩))) :=
      congrArg VOA.Moonshine.MonsterGriess.tbasis (tIndex_oct d v)
    calc
      griessEquiv (CFSG.Monster.Griess.tauB
          (CFSG.Monster.Griess.tbasis (.inr (.inr (.inr ⟨d, v⟩))))) =
          ∑ w : CFSG.Monster.Octad.EvenQuot (CFSG.Monster.Griess.octSupp d),
            griessEquiv (CFSG.Monster.Griess.octHD d v w •
              CFSG.Monster.Griess.tbasis (.inr (.inr (.inr ⟨d, w⟩)))) :=
        (congrArg griessEquiv (CFSG.Monster.Griess.tauB_oct d v)).trans
          (map_sum griessEquiv _ Finset.univ)
      _ = ∑ w : CFSG.Monster.Octad.EvenQuot (CFSG.Monster.Griess.octSupp d),
          VOA.Moonshine.MonsterGriess.octHD (octadWordEquiv d) (q v) (q w) •
            VOA.Moonshine.MonsterGriess.tbasis (.inr (.inr (.inr ⟨octadWordEquiv d, q w⟩))) := by
        apply Finset.sum_congr rfl
        intro w _
        have hB : griessEquiv
            (CFSG.Monster.Griess.tbasis (.inr (.inr (.inr ⟨d, w⟩)))) =
            VOA.Moonshine.MonsterGriess.tbasis (.inr (.inr (.inr ⟨octadWordEquiv d, q w⟩))) :=
          (tbasis_forward _).trans
            (congrArg VOA.Moonshine.MonsterGriess.tbasis (tIndex_oct d w))
        exact (griessEquiv.map_smul _ _).trans
          (congrArg₂ (fun (scalar : ℚ) (vec : VOA.Moonshine.MonsterGriess.SpaceB) => scalar • vec)
            (octHD_forward d v w).symm hB)
      _ = ∑ w : VOA.Moonshine.MonsterGriess.Octad.EvenQuot
          (VOA.Moonshine.MonsterGriess.octSupp (octadWordEquiv d)),
          VOA.Moonshine.MonsterGriess.octHD (octadWordEquiv d) (q v) w •
            VOA.Moonshine.MonsterGriess.tbasis (.inr (.inr (.inr ⟨octadWordEquiv d, w⟩))) :=
        q.toEquiv.sum_comp
          (fun w : VOA.Moonshine.MonsterGriess.Octad.EvenQuot
              (VOA.Moonshine.MonsterGriess.octSupp (octadWordEquiv d)) =>
            VOA.Moonshine.MonsterGriess.octHD (octadWordEquiv d) (q v) w •
              VOA.Moonshine.MonsterGriess.tbasis
                (.inr (.inr (.inr ⟨octadWordEquiv d, w⟩))))
      _ = VOA.Moonshine.MonsterGriess.tauB
          (VOA.Moonshine.MonsterGriess.tbasis (tIndexEquiv (.inr (.inr (.inr ⟨d, v⟩))))) :=
        (VOA.Moonshine.MonsterGriess.tauB_oct (octadWordEquiv d) (q v)).symm.trans
          (congrArg VOA.Moonshine.MonsterGriess.tauB hIdx).symm

/-- This is the same concrete Griess map as the coordinate/product/form layer. -/
theorem tauB_forward (u : CFSG.Monster.Griess.SpaceB) :
    griessEquiv (CFSG.Monster.Griess.tauB u) =
      VOA.Moonshine.MonsterGriess.tauB (griessEquiv u) := by
  have h : griessEquiv.toLinearMap.comp CFSG.Monster.Griess.tauB.toLinearMap =
      VOA.Moonshine.MonsterGriess.tauB.toLinearMap.comp griessEquiv.toLinearMap := by
    apply CFSG.Monster.Griess.tbasis.ext
    exact tauB_tbasis_forward
  exact LinearMap.congr_fun h u

/-- Forward conjugation is the named FedorPopov tauB, rather than its inverse. -/
theorem tauB_conjugate :
    griessEquiv.symm.trans (CFSG.Monster.Griess.tauB.trans griessEquiv) =
      VOA.Moonshine.MonsterGriess.tauB := by
  apply LinearEquiv.ext
  intro v
  exact (tauB_forward (griessEquiv.symm v)).trans
    (congrArg VOA.Moonshine.MonsterGriess.tauB (griessEquiv.apply_symm_apply v))

/-- Use membership of the original named generator in the original closure. -/
theorem tauB_conjugate_mem_Gmat :
    griessEquiv.symm.trans (CFSG.Monster.Griess.tauB.trans griessEquiv) ∈
      VOA.Moonshine.MonsterGriess.Generated.Gmat := by
  rw [tauB_conjugate]
  exact VOA.Moonshine.MonsterGriess.Generated.tauB_mem_Gmat

end

end MoonshineMinimal.TrialityCoordinates
