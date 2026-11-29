import MoonshineMinimal.Goal
import MoonshineMinimal.GriessBridge
import MoonshineMinimal.Upstream.FedorPopov
import MoonshineMinimal.Upstream.CFSG

/-!
High-level assembly for the incomplete proof scaffold. All deep recognition, rationality,
commutant and VOA lifting results are imported through the named endpoints.

Once a concrete `coordinateIdentification : GriessIdentification` has been
proved, the CLOSED North Star will be defined as
`northStar := assembleNorthStar coordinateIdentification`.
The concrete coordinate data has explicit placeholders in HighLevel.lean.
The assembly below produces an actual MulEquiv from its precise remaining data.
-/

namespace MoonshineMinimal

noncomputable section

/-- Transfer CFSG's proved generation theorem to the original FedorPopov model.
The only required action comparison is one-way generator containment. -/
theorem GriessIdentification.fedorPopovGeneration (i : GriessIdentification) :
    Gmat_FedorPopov = AutB_FedorPopov := by
  refine le_antisymm VOA.Moonshine.MonsterGriess.Generated.Gmat_le_AutO ?_
  intro a ha
  let aF : AutB_FedorPopov := ⟨a, ha⟩
  let aC : AutB_CFSG := i.autEquiv.symm aF
  have hk : (aC : Lin_CFSG) ∈ Gmat_CFSG := by
    change (aC : Lin_CFSG) ∈ CFSG.Monster.Generated.Gmat
    rw [CFSG.YGroups.Y443.Gmat_eq_AutO_of_stroth]
    exact aC.2
  have hi := i.conjugate_mem_generated hk
  change (i.autEquiv aC : Lin_FedorPopov) ∈ Gmat_FedorPopov at hi
  have he : i.autEquiv aC = aF := i.autEquiv.apply_symm_apply aF
  rw [he] at hi
  exact hi

/-- Three specified maps compose to give an actual group isomorphism.
The forward map is VOA restriction, inverse coordinate conjugation, and the
fixed CFSG-to-Monster presentation map, in that order. -/
def assembleNorthStar (i : GriessIdentification) : NorthStar :=
  ((fedorPopovAutVnatEquivAutO i.fedorPopovGeneration).trans i.autEquiv.symm).trans
    cfsgAutOEquivMonster

/-- A transparent formula for the produced isomorphism, not merely existence. -/
theorem assembleNorthStar_apply (i : GriessIdentification) (h : VOA.Aut Vnat) :
    assembleNorthStar i h =
      cfsgAutOEquivMonster
        (i.autEquiv.symm (fedorPopovAutVnatEquivAutO i.fedorPopovGeneration h)) := rfl

end

end MoonshineMinimal
