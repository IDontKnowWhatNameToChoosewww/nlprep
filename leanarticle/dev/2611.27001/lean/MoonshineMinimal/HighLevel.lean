import MoonshineMinimal.GriessBridge
import MoonshineMinimal.ProductCoordinates
import MoonshineMinimal.VisibleCoordinates
import MoonshineMinimal.TrialityCoordinates

/-!
# The five concrete high-level bridge interfaces

One declaration supplies the explicit coordinate data; four certify its
original product, form, visible-action and triality meanings. All four use
the SAME specified coordinate map from Coordinates.griessEquiv.

The imported CFSG generation theorem, the upstream VOA lift/rationality
results, and the final North Star composition have no local placeholders.
Measured compilation and transitive axiom status are recorded separately by
the NorthStarCompletionAudit gate and its saved verification receipt.
-/

namespace MoonshineMinimal

noncomputable section

/-- H1: construct the coordinate identification between the ORIGINAL rational
Griess spaces. Implement through Golay/cocode, spin, and short coordinates. -/
def griessCoordinates : B_CFSG ≃ₗ[ℚ] B_FedorPopov := by
  exact Coordinates.griessEquiv

/-- H2: the chosen coordinate map preserves the ORIGINAL Griess products. -/
theorem griessCoordinates_preserves_product (x y : B_CFSG) :
    griessCoordinates (CFSG.Monster.Griess.gmul x y) =
      VOA.Moonshine.MonsterGriess.gmul (griessCoordinates x) (griessCoordinates y) := by
  exact ProductCoordinates.product_forward x y

/-- H3: the same coordinate map preserves the ORIGINAL bilinear forms. -/
theorem griessCoordinates_preserves_form (x y : B_CFSG) :
    VOA.Moonshine.MonsterGriess.bform (griessCoordinates x) (griessCoordinates y) =
      CFSG.Monster.Griess.bform x y := by
  exact Coordinates.bform_forward x y

/-- H4: all imported visible actions, after this coordinate conjugation,
belong to FedorPopov's generated subgroup. One-way containment is sufficient. -/
theorem cfsgVisible_maps_to_fedorPopovGmat (g : Lin_CFSG)
    (hg : g ∈ CFSG.Monster.Visible.Gvis) :
    conjugate griessCoordinates g ∈ Gmat_FedorPopov := by
  exact VisibleCoordinates.Gvis_forward_mem_Gmat g hg

/-- H5: the imported triality, after the same coordinate conjugation,
belongs to FedorPopov's generated subgroup. -/
theorem cfsgTriality_maps_to_fedorPopovGmat :
    conjugate griessCoordinates CFSG.Monster.Griess.tauB ∈ Gmat_FedorPopov := by
  exact TrialityCoordinates.tauB_conjugate_mem_Gmat

/-- Assemble precisely the five named obligations into the concrete contract.
There is no additional placeholder in this construction. -/
def coordinateIdentification : GriessIdentification where
  linearEquiv := griessCoordinates
  map_product := griessCoordinates_preserves_product
  map_form := griessCoordinates_preserves_form
  visible_maps := cfsgVisible_maps_to_fedorPopovGmat
  triality_maps := cfsgTriality_maps_to_fedorPopovGmat

end

end MoonshineMinimal
