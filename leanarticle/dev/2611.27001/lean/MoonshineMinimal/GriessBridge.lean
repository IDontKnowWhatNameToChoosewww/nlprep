import VOA.Moonshine.MonsterGriess.TrialityFourGroup
import CFSG.Monster.Griess.AutFinite
import CFSG.Monster.Generated.Data

/-!
Coordinate contract and generic assembly proofs for the incomplete scaffold.

This layer imports the two concrete Griess models and their generators. It
does not import the VOA endpoint or the final CFSG recognition endpoint.
Both B_FedorPopov and B_CFSG are rational algebras. Their names abbreviate the
original carriers, with the original gmul and bform specified in the fields.

No concrete GriessIdentification is supplied here. Constructing that value is
the remaining coordinate-comparison task. The helpers below are complete
source candidates deriving the induced full automorphism-group equivalence
and generated-group containment from that concrete data.
-/

namespace MoonshineMinimal

noncomputable section

abbrev B_FedorPopov := VOA.Moonshine.MonsterGriess.SpaceB
abbrev B_CFSG := CFSG.Monster.Griess.SpaceB
abbrev AutB_FedorPopov := VOA.Moonshine.MonsterGriess.AutO
abbrev AutB_CFSG := CFSG.Monster.Griess.AutO
abbrev Gmat_FedorPopov := VOA.Moonshine.MonsterGriess.Generated.Gmat
abbrev Gmat_CFSG := CFSG.Monster.Generated.Gmat
abbrev Lin_FedorPopov := B_FedorPopov ≃ₗ[ℚ] B_FedorPopov
abbrev Lin_CFSG := B_CFSG ≃ₗ[ℚ] B_CFSG

/-- The explicit coordinate conjugation x -> e (g (e.symm x)).
Generic module parameters allow the inverse coordinate map to be used too. -/
def conjugate {B₁ B₂ : Type*} [AddCommGroup B₁] [Module ℚ B₁]
    [AddCommGroup B₂] [Module ℚ B₂] (e : B₁ ≃ₗ[ℚ] B₂)
    (g : B₁ ≃ₗ[ℚ] B₁) : B₂ ≃ₗ[ℚ] B₂ :=
  e.symm.trans (g.trans e)

def conjugateHom (e : B_CFSG ≃ₗ[ℚ] B_FedorPopov) : Lin_CFSG →* Lin_FedorPopov where
  toFun := conjugate e
  map_one' := by
    apply LinearEquiv.ext
    intro x
    change e (e.symm x) = x
    exact e.apply_symm_apply x
  map_mul' g h := by
    apply LinearEquiv.ext
    intro x
    change e (g (h (e.symm x))) = e (g (e.symm (e (h (e.symm x)))))
    rw [e.symm_apply_apply]

/-- The concrete sufficient data: identify the actual algebras, then verify
only one-way containment for the imported visible group and triality. -/
structure GriessIdentification where
  linearEquiv : B_CFSG ≃ₗ[ℚ] B_FedorPopov
  map_product : ∀ x y : B_CFSG,
    linearEquiv (CFSG.Monster.Griess.gmul x y) =
      VOA.Moonshine.MonsterGriess.gmul (linearEquiv x) (linearEquiv y)
  map_form : ∀ x y : B_CFSG,
    VOA.Moonshine.MonsterGriess.bform (linearEquiv x) (linearEquiv y) =
      CFSG.Monster.Griess.bform x y
  visible_maps : ∀ g : Lin_CFSG,
    g ∈ CFSG.Monster.Visible.Gvis → conjugate linearEquiv g ∈ Gmat_FedorPopov
  triality_maps : conjugate linearEquiv CFSG.Monster.Griess.tauB ∈ Gmat_FedorPopov

namespace GriessIdentification

theorem symm_map_product (i : GriessIdentification) (x y : B_FedorPopov) :
    i.linearEquiv.symm (VOA.Moonshine.MonsterGriess.gmul x y) =
      CFSG.Monster.Griess.gmul (i.linearEquiv.symm x) (i.linearEquiv.symm y) := by
  apply i.linearEquiv.injective
  rw [i.linearEquiv.apply_symm_apply, i.map_product,
    i.linearEquiv.apply_symm_apply, i.linearEquiv.apply_symm_apply]

theorem symm_map_form (i : GriessIdentification) (x y : B_FedorPopov) :
    CFSG.Monster.Griess.bform (i.linearEquiv.symm x) (i.linearEquiv.symm y) =
      VOA.Moonshine.MonsterGriess.bform x y := by
  simpa only [i.linearEquiv.apply_symm_apply] using
    (i.map_form (i.linearEquiv.symm x) (i.linearEquiv.symm y)).symm

theorem conjugate_mem (i : GriessIdentification) {g : Lin_CFSG}
    (hg : g ∈ AutB_CFSG) : conjugate i.linearEquiv g ∈ AutB_FedorPopov := by
  obtain ⟨hp, hf⟩ := CFSG.Monster.Griess.mem_AutO.mp hg
  apply VOA.Moonshine.MonsterGriess.mem_AutO.mpr
  constructor
  · intro x y
    change i.linearEquiv (g (i.linearEquiv.symm
      (VOA.Moonshine.MonsterGriess.gmul x y))) =
        VOA.Moonshine.MonsterGriess.gmul
          (i.linearEquiv (g (i.linearEquiv.symm x)))
          (i.linearEquiv (g (i.linearEquiv.symm y)))
    rw [i.symm_map_product, hp, i.map_product]
  · intro x y
    change VOA.Moonshine.MonsterGriess.bform
      (i.linearEquiv (g (i.linearEquiv.symm x)))
      (i.linearEquiv (g (i.linearEquiv.symm y))) =
        VOA.Moonshine.MonsterGriess.bform x y
    rw [i.map_form, hf, i.symm_map_form]

theorem conjugate_symm_mem (i : GriessIdentification) {g : Lin_FedorPopov}
    (hg : g ∈ AutB_FedorPopov) : conjugate i.linearEquiv.symm g ∈ AutB_CFSG := by
  obtain ⟨hp, hf⟩ := VOA.Moonshine.MonsterGriess.mem_AutO.mp hg
  apply CFSG.Monster.Griess.mem_AutO.mpr
  constructor
  · intro x y
    change i.linearEquiv.symm (g (i.linearEquiv
      (CFSG.Monster.Griess.gmul x y))) =
        CFSG.Monster.Griess.gmul
          (i.linearEquiv.symm (g (i.linearEquiv x)))
          (i.linearEquiv.symm (g (i.linearEquiv y)))
    rw [i.map_product, hp, i.symm_map_product]
  · intro x y
    change CFSG.Monster.Griess.bform
      (i.linearEquiv.symm (g (i.linearEquiv x)))
      (i.linearEquiv.symm (g (i.linearEquiv y))) =
        CFSG.Monster.Griess.bform x y
    rw [i.symm_map_form, hf, i.map_form]

/-- The full automorphism-group equivalence is coordinate conjugation.
Both maps are explicitly defined; this helper adds no inverse-choice step. -/
def autEquiv (i : GriessIdentification) : AutB_CFSG ≃* AutB_FedorPopov where
  toFun g := ⟨conjugate i.linearEquiv g, i.conjugate_mem g.2⟩
  invFun g := ⟨conjugate i.linearEquiv.symm g, i.conjugate_symm_mem g.2⟩
  left_inv g := by
    apply Subtype.ext
    apply LinearEquiv.ext
    intro x
    change i.linearEquiv.symm
      (i.linearEquiv ((g : Lin_CFSG) (i.linearEquiv.symm (i.linearEquiv x))))
        = (g : Lin_CFSG) x
    rw [i.linearEquiv.symm_apply_apply, i.linearEquiv.symm_apply_apply]
  right_inv g := by
    apply Subtype.ext
    apply LinearEquiv.ext
    intro x
    change i.linearEquiv
      (i.linearEquiv.symm ((g : Lin_FedorPopov) (i.linearEquiv (i.linearEquiv.symm x))))
        = (g : Lin_FedorPopov) x
    rw [i.linearEquiv.apply_symm_apply, i.linearEquiv.apply_symm_apply]
  map_mul' g h := by
    apply Subtype.ext
    change conjugate i.linearEquiv ((g : Lin_CFSG) * (h : Lin_CFSG)) =
      conjugate i.linearEquiv (g : Lin_CFSG) * conjugate i.linearEquiv (h : Lin_CFSG)
    exact (conjugateHom i.linearEquiv).map_mul (g : Lin_CFSG) (h : Lin_CFSG)

/-- Expose how every transported group element acts on every coordinate. -/
theorem autEquiv_apply (i : GriessIdentification) (g : AutB_CFSG) (x : B_FedorPopov) :
    (i.autEquiv g : Lin_FedorPopov) x =
      i.linearEquiv ((g : Lin_CFSG) (i.linearEquiv.symm x)) := rfl

/-- Generator containment propagates to the whole generated subgroup.
Use the public generation-data equation instead of a sealed-body unfolding. -/
theorem conjugate_mem_generated (i : GriessIdentification) {g : Lin_CFSG}
    (hg : g ∈ Gmat_CFSG) : conjugate i.linearEquiv g ∈ Gmat_FedorPopov := by
  change g ∈ CFSG.Monster.Generated.Gmat at hg
  rw [CFSG.Monster.Generated.generated_rational_group_data.1] at hg
  induction hg using Subgroup.closure_induction with
  | mem g hg =>
    rcases hg with hg | hg
    · exact i.visible_maps g hg
    · have he : g = CFSG.Monster.Griess.tauB := Set.mem_singleton_iff.mp hg
      subst g
      exact i.triality_maps
  | one =>
    change (conjugateHom i.linearEquiv) 1 ∈ Gmat_FedorPopov
    rw [map_one]
    exact Gmat_FedorPopov.one_mem
  | mul g h _ _ hg hh =>
    change (conjugateHom i.linearEquiv) (g * h) ∈ Gmat_FedorPopov
    rw [map_mul]
    exact Gmat_FedorPopov.mul_mem hg hh
  | inv g _ hg =>
    change (conjugateHom i.linearEquiv) g⁻¹ ∈ Gmat_FedorPopov
    rw [map_inv]
    exact Gmat_FedorPopov.inv_mem hg

end GriessIdentification

end

end MoonshineMinimal
