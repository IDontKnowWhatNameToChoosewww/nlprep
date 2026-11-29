import MoonshineMinimal.SpinCoordinates
import MoonshineMinimal.ShortCoordinates
import CFSG.Monster.Griess.TrialityBasis.Classes
import VOA.Moonshine.MonsterGriess.TrialityClasses

/-!
Explicit transports of the original triality indices. Binary words and finite
coordinate indices are retained; octad even-subset classes retain their
representatives. The original extraspecial-group labels are compared through
their named coordinate formulas, rather than through chosen group elements.

Compile-pending candidate. This does not yet compare the full triality basis
or assert H5.
-/
namespace MoonshineMinimal.TrialityIndexCoordinates

open GolayCoordinates CocycleCoordinates SpinCoordinates

theorem evenSubsets_eq (d : Finset (Fin 24)) :
    CFSG.Monster.Octad.evenSubsets d =
      VOA.Moonshine.MonsterGriess.Octad.evenSubsets d := by
  ext x
  rfl

/-- Identity on the original even-subset indicator words. -/
def evenSubsetsEquiv (d : Finset (Fin 24)) :
    CFSG.Monster.Octad.evenSubsets d ≃ₗ[ZMod 2]
      VOA.Moonshine.MonsterGriess.Octad.evenSubsets d where
  toFun x := ⟨x.1, by rw [← evenSubsets_eq]; exact x.property⟩
  invFun x := ⟨x.1, by rw [evenSubsets_eq]; exact x.property⟩
  left_inv x := by apply Subtype.ext; rfl
  right_inv x := by apply Subtype.ext; rfl
  map_add' x y := by apply Subtype.ext; rfl
  map_smul' c x := by apply Subtype.ext; rfl

@[simp] theorem evenSubset_forward_word (d : Finset (Fin 24))
    (x : CFSG.Monster.Octad.evenSubsets d) :
    (evenSubsetsEquiv d x : Word) = (x : Word) := rfl

@[simp] theorem evenSubset_inverse_word (d : Finset (Fin 24))
    (x : VOA.Moonshine.MonsterGriess.Octad.evenSubsets d) :
    ((evenSubsetsEquiv d).symm x : Word) = (x : Word) := rfl

theorem complSpan_map (d : Finset (Fin 24)) :
    (CFSG.Monster.Octad.complSpan d).map (evenSubsetsEquiv d).toLinearMap =
      VOA.Moonshine.MonsterGriess.Octad.complSpan d := by
  ext y
  constructor
  · intro hy
    obtain ⟨x, hx, hxy⟩ := Submodule.mem_map.mp hy
    rw [← hxy, VOA.Moonshine.MonsterGriess.Octad.mem_complSpan_iff]
    change (x : Word) = 0 ∨ (x : Word) = CFSG.Monster.Octad.ind d
    exact (CFSG.Monster.Octad.mem_complSpan_iff x).mp hx
  · intro hy
    refine Submodule.mem_map.mpr ⟨(evenSubsetsEquiv d).symm y, ?_,
      (evenSubsetsEquiv d).apply_symm_apply y⟩
    rw [CFSG.Monster.Octad.mem_complSpan_iff]
    change (y : Word) = 0 ∨ (y : Word) = VOA.Moonshine.MonsterGriess.Octad.ind d
    exact (VOA.Moonshine.MonsterGriess.Octad.mem_complSpan_iff y).mp hy

/-- The named quotient map induced by the unchanged indicator word. -/
def evenQuotEquiv (d : Finset (Fin 24)) :
    CFSG.Monster.Octad.EvenQuot d ≃ₗ[ZMod 2]
      VOA.Moonshine.MonsterGriess.Octad.EvenQuot d :=
  let e : CFSG.Monster.Octad.evenSubsets d ≃ₗ[ZMod 2]
      VOA.Moonshine.MonsterGriess.Octad.evenSubsets d := evenSubsetsEquiv d
  let Fval : CFSG.Monster.Octad.evenSubsets d → VOA.Moonshine.MonsterGriess.Octad.EvenQuot d :=
    fun a => VOA.Moonshine.MonsterGriess.Octad.mk d (e a)
  let Gval : VOA.Moonshine.MonsterGriess.Octad.evenSubsets d → CFSG.Monster.Octad.EvenQuot d :=
    fun b => CFSG.Monster.Octad.mk d (e.symm b)
  have hfr (a b : CFSG.Monster.Octad.evenSubsets d)
      (hab : CFSG.Monster.Octad.mk d a = CFSG.Monster.Octad.mk d b) : Fval a = Fval b := by
    refine (VOA.Moonshine.MonsterGriess.Octad.mk_eq_mk_iff (e a) (e b)).mpr ?_
    rcases (CFSG.Monster.Octad.mk_eq_mk_iff a b).mp hab with h | h
    · exact Or.inl ((evenSubset_forward_word d a).trans
        (h.trans (evenSubset_forward_word d b).symm))
    · exact Or.inr ((evenSubset_forward_word d a).trans
        (h.trans (congrArg₂ (fun x y : Word => x + y)
          (evenSubset_forward_word d b).symm
          (rfl : CFSG.Monster.Octad.ind d = VOA.Moonshine.MonsterGriess.Octad.ind d))))
  have hgr (a b : VOA.Moonshine.MonsterGriess.Octad.evenSubsets d)
      (hab : VOA.Moonshine.MonsterGriess.Octad.mk d a = VOA.Moonshine.MonsterGriess.Octad.mk d b) :
      Gval a = Gval b := by
    refine (CFSG.Monster.Octad.mk_eq_mk_iff (e.symm a) (e.symm b)).mpr ?_
    rcases (VOA.Moonshine.MonsterGriess.Octad.mk_eq_mk_iff a b).mp hab with h | h
    · exact Or.inl ((evenSubset_inverse_word d a).trans
        (h.trans (evenSubset_inverse_word d b).symm))
    · exact Or.inr ((evenSubset_inverse_word d a).trans
        (h.trans (congrArg₂ (fun x y : Word => x + y)
          (evenSubset_inverse_word d b).symm
          (rfl : VOA.Moonshine.MonsterGriess.Octad.ind d = CFSG.Monster.Octad.ind d))))
  let f : CFSG.Monster.Octad.EvenQuot d → VOA.Moonshine.MonsterGriess.Octad.EvenQuot d :=
    fun x => Quotient.liftOn
      (α := CFSG.Monster.Octad.evenSubsets d)
      (β := VOA.Moonshine.MonsterGriess.Octad.EvenQuot d) x Fval
      (fun a b hab => hfr a b (Quotient.sound hab))
  let g : VOA.Moonshine.MonsterGriess.Octad.EvenQuot d → CFSG.Monster.Octad.EvenQuot d :=
    fun y => Quotient.liftOn
      (α := VOA.Moonshine.MonsterGriess.Octad.evenSubsets d)
      (β := CFSG.Monster.Octad.EvenQuot d) y Gval
      (fun a b hab => hgr a b (Quotient.sound hab))
  have hF (a : CFSG.Monster.Octad.evenSubsets d) :
      f (CFSG.Monster.Octad.mk d a) = VOA.Moonshine.MonsterGriess.Octad.mk d (e a) :=
    Quotient.lift_mk Fval (fun u v huv => hfr u v (Quotient.sound huv)) a
  have hG (b : VOA.Moonshine.MonsterGriess.Octad.evenSubsets d) :
      g (VOA.Moonshine.MonsterGriess.Octad.mk d b) = CFSG.Monster.Octad.mk d (e.symm b) :=
    Quotient.lift_mk Gval (fun u v huv => hgr u v (Quotient.sound huv)) b
  { toFun := f
    invFun := g
    map_add' := by
      intro x y
      obtain ⟨a, ha⟩ := CFSG.Monster.Octad.mk_surjective d x
      obtain ⟨b, hb⟩ := CFSG.Monster.Octad.mk_surjective d y
      exact
        (congrArg f
          (congrArg₂ (fun u v : CFSG.Monster.Octad.EvenQuot d => u + v)
            ha.symm hb.symm)).trans
        ((congrArg f ((CFSG.Monster.Octad.mk d).map_add a b).symm).trans
        ((hF (@Add.add (CFSG.Monster.Octad.evenSubsets d)
          (CFSG.Monster.Octad.evenSubsets d).add a b)).trans
        ((congrArg (VOA.Moonshine.MonsterGriess.Octad.mk d) (e.map_add a b)).trans
        (((VOA.Moonshine.MonsterGriess.Octad.mk d).map_add (e a) (e b)).trans
          (congrArg₂ (fun u v : VOA.Moonshine.MonsterGriess.Octad.EvenQuot d => u + v)
            ((hF a).symm.trans (congrArg f ha))
            ((hF b).symm.trans (congrArg f hb)))))))
    map_smul' := by
      intro c x
      obtain ⟨a, ha⟩ := CFSG.Monster.Octad.mk_surjective d x
      exact
        (congrArg f
          (congrArg (fun z : CFSG.Monster.Octad.EvenQuot d => c • z) ha.symm)).trans
        ((congrArg f ((CFSG.Monster.Octad.mk d).map_smul c a).symm).trans
        ((hF (@SMul.smul (ZMod 2) (CFSG.Monster.Octad.evenSubsets d)
          (CFSG.Monster.Octad.evenSubsets d).smul c a)).trans
        ((congrArg (VOA.Moonshine.MonsterGriess.Octad.mk d) (e.map_smul c a)).trans
        (((VOA.Moonshine.MonsterGriess.Octad.mk d).map_smul c (e a)).trans
          (congrArg (fun z : VOA.Moonshine.MonsterGriess.Octad.EvenQuot d => c • z)
            ((hF a).symm.trans (congrArg f ha)))))))
    left_inv := by
      intro x
      obtain ⟨a, ha⟩ := CFSG.Monster.Octad.mk_surjective d x
      exact
        (congrArg (fun z : CFSG.Monster.Octad.EvenQuot d => g (f z)) ha.symm).trans
        ((congrArg g (hF a)).trans
        ((hG (e a)).trans
        ((congrArg (CFSG.Monster.Octad.mk d) (e.symm_apply_apply a)).trans ha)))
    right_inv := by
      intro y
      obtain ⟨b, hb⟩ := VOA.Moonshine.MonsterGriess.Octad.mk_surjective d y
      exact
        (congrArg (fun z : VOA.Moonshine.MonsterGriess.Octad.EvenQuot d => f (g z)) hb.symm).trans
        ((congrArg f (hG b)).trans
        ((hF (e.symm b)).trans
        ((congrArg (VOA.Moonshine.MonsterGriess.Octad.mk d) (e.apply_symm_apply b)).trans hb))) }

@[simp] theorem evenQuot_forward_mk (d : Finset (Fin 24))
    (x : CFSG.Monster.Octad.evenSubsets d) :
    evenQuotEquiv d (CFSG.Monster.Octad.mk d x) =
      VOA.Moonshine.MonsterGriess.Octad.mk d (evenSubsetsEquiv d x) := rfl

@[simp] theorem evenQuot_inverse_mk (d : Finset (Fin 24))
    (x : VOA.Moonshine.MonsterGriess.Octad.evenSubsets d) :
    (evenQuotEquiv d).symm (VOA.Moonshine.MonsterGriess.Octad.mk d x) =
      CFSG.Monster.Octad.mk d ((evenSubsetsEquiv d).symm x) := rfl

/-- Includes the original zero branch for invalid representatives. -/
theorem evenQuot_cls_forward (d δ : Finset (Fin 24)) :
    evenQuotEquiv d (CFSG.Monster.Octad.cls d δ) =
      VOA.Moonshine.MonsterGriess.Octad.cls d δ := by
  unfold CFSG.Monster.Octad.cls VOA.Moonshine.MonsterGriess.Octad.cls
  by_cases h : δ ⊆ d ∧ Even δ.card
  · rw [dif_pos h, dif_pos h, evenQuot_forward_mk]
    congr 1
  · rw [dif_neg h, dif_neg h, map_zero]

/-- The octad codeword keeps exactly its original 24 bits. -/
def octadWordEquiv : CFSG.Monster.Griess.OctadWord ≃
    VOA.Moonshine.MonsterGriess.OctadWord where
  toFun d := ⟨codeEquiv d.1, d.property⟩
  invFun d := ⟨codeEquiv.symm d.1, d.property⟩
  left_inv d := by apply Subtype.ext; exact codeEquiv.symm_apply_apply d.1
  right_inv d := by apply Subtype.ext; exact codeEquiv.apply_symm_apply d.1

@[simp] theorem octad_forward_word (d : CFSG.Monster.Griess.OctadWord) :
    ((octadWordEquiv d).1 : Word) = (d.1 : Word) := rfl

@[simp] theorem octad_inverse_word (d : VOA.Moonshine.MonsterGriess.OctadWord) :
    ((octadWordEquiv.symm d).1 : Word) = (d.1 : Word) := rfl

@[simp] theorem octSupp_forward (d : CFSG.Monster.Griess.OctadWord) :
    VOA.Moonshine.MonsterGriess.octSupp (octadWordEquiv d) =
      CFSG.Monster.Griess.octSupp d := rfl

/-- Preserve the octad word and use the explicit original quotient map. -/
def octIndexEquiv : CFSG.Monster.Griess.OctIdx ≃
    VOA.Moonshine.MonsterGriess.OctIdx :=
  Equiv.sigmaCongr octadWordEquiv (fun d =>
    (evenQuotEquiv (CFSG.Monster.Griess.octSupp d)).toEquiv)

@[simp] theorem octIndex_forward (d : CFSG.Monster.Griess.OctadWord)
    (v : CFSG.Monster.Octad.EvenQuot (CFSG.Monster.Griess.octSupp d)) :
    octIndexEquiv ⟨d, v⟩ =
      ⟨octadWordEquiv d, evenQuotEquiv (CFSG.Monster.Griess.octSupp d) v⟩ := rfl

/-- The original pair of codeword and cocode coordinates. -/
def labelPairEquiv : (CFSG.Monster.Code.C × CFSG.Monster.Spin.Cocode) ≃ₗ[ZMod 2]
    (VOA.Moonshine.MonsterGriess.Code.C × VOA.Moonshine.MonsterGriess.Spin.Cocode) :=
  codeEquiv.prodCongr cocodeEquiv

theorem deltaPair_forward (i j : Fin 24) :
    cocodeEquiv (CFSG.Monster.Griess.deltaPair i j) =
      VOA.Moonshine.MonsterGriess.deltaPair i j := rfl

theorem mOdd_forward (c : CFSG.Monster.Spin.C₀) (i : Fin 24) :
    VOA.Moonshine.MonsterGriess.mOdd (codeZeroEquiv c) i =
      CFSG.Monster.Griess.mOdd c i := rfl

theorem aOdd_forward (c : CFSG.Monster.Spin.C₀) (i : Fin 24) :
    codeEquiv (CFSG.Monster.Griess.aOdd c i) =
      VOA.Moonshine.MonsterGriess.aOdd (codeZeroEquiv c) i := by
  simp only [CFSG.Monster.Griess.aOdd, VOA.Moonshine.MonsterGriess.aOdd,
    map_add, map_smul, omega_forward, mOdd_forward] <;> rfl

theorem aOct_forward (d : CFSG.Monster.Code.C) (δ : Finset (Fin 24)) :
    codeEquiv (CFSG.Monster.Griess.aOct d δ) =
      VOA.Moonshine.MonsterGriess.aOct (codeEquiv d) δ := by
  simp only [CFSG.Monster.Griess.aOct, VOA.Moonshine.MonsterGriess.aOct,
    map_add, map_smul, omega_forward] <;> rfl

theorem coord_rMinus_forward (i j : Fin 24) :
    labelPairEquiv (CFSG.Monster.Griess.coordOf (CFSG.Monster.Griess.rMinus i j)) =
      VOA.Moonshine.MonsterGriess.coordOf
        (VOA.Moonshine.MonsterGriess.rMinus i j) := by
  rw [CFSG.Monster.Griess.coordOf_rMinus, VOA.Moonshine.MonsterGriess.coordOf_rMinus]
  apply Prod.ext
  · exact codeEquiv.map_zero
  · exact deltaPair_forward i j

theorem coord_rPlus_forward (i j : Fin 24) :
    labelPairEquiv (CFSG.Monster.Griess.coordOf (CFSG.Monster.Griess.rPlus i j)) =
      VOA.Moonshine.MonsterGriess.coordOf
        (VOA.Moonshine.MonsterGriess.rPlus i j) := by
  rw [CFSG.Monster.Griess.coordOf_rPlus, VOA.Moonshine.MonsterGriess.coordOf_rPlus]
  apply Prod.ext
  · exact omega_forward
  · change cocodeEquiv (CFSG.Monster.Spin.thetaD CFSG.Monster.Spin.ΩC +
      CFSG.Monster.Griess.deltaPair i j) = _
    rw [map_add, thetaD_forward, omega_forward, deltaPair_forward]

theorem coord_rOdd_forward (c : CFSG.Monster.Spin.C₀) (i : Fin 24) :
    labelPairEquiv (CFSG.Monster.Griess.coordOf (CFSG.Monster.Griess.rOdd c i)) =
      VOA.Moonshine.MonsterGriess.coordOf
        (VOA.Moonshine.MonsterGriess.rOdd (codeZeroEquiv c) i) := by
  refine (congrArg labelPairEquiv (CFSG.Monster.Griess.coordOf_rOdd c i)).trans ?_
  refine Eq.trans ?_
    (VOA.Moonshine.MonsterGriess.coordOf_rOdd (codeZeroEquiv c) i).symm
  apply Prod.ext
  · exact aOdd_forward c i
  · refine (cocodeEquiv.map_add _ _).trans ?_
    exact congrArg₂ (fun x y : VOA.Moonshine.MonsterGriess.Spin.Cocode => x + y)
      ((thetaD_forward (CFSG.Monster.Griess.aOdd c i)).trans
        (congrArg VOA.Moonshine.MonsterGriess.Spin.thetaD (aOdd_forward c i)))
      (cocode_forward_mk (Pi.single i 1))

theorem coord_rOct_forward (d : CFSG.Monster.Code.C) (δ : Finset (Fin 24)) :
    labelPairEquiv (CFSG.Monster.Griess.coordOf (CFSG.Monster.Griess.rOct d δ)) =
      VOA.Moonshine.MonsterGriess.coordOf
        (VOA.Moonshine.MonsterGriess.rOct (codeEquiv d) δ) := by
  refine (congrArg labelPairEquiv (CFSG.Monster.Griess.coordOf_rOct d δ)).trans ?_
  refine Eq.trans ?_ (VOA.Moonshine.MonsterGriess.coordOf_rOct (codeEquiv d) δ).symm
  apply Prod.ext
  · exact aOct_forward d δ
  · refine (cocodeEquiv.map_add _ _).trans ?_
    exact congrArg₂ (fun x y : VOA.Moonshine.MonsterGriess.Spin.Cocode => x + y)
      ((thetaD_forward (CFSG.Monster.Griess.aOct d δ)).trans
        (congrArg VOA.Moonshine.MonsterGriess.Spin.thetaD (aOct_forward d δ)))
      (cocode_forward_mk (CFSG.Monster.Octad.ind δ))

end MoonshineMinimal.TrialityIndexCoordinates
