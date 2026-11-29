import WhitneyGlobal.Pointwise

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# Proposition 1(i): `n Vol(F) = c ∫ φ²`

For a closed Lagrangian immersion `F : M → ℂⁿ` whose Legendrian height `φ` (`dφ = ⟨JF, dF ·⟩`) is
normalized by `div(JH) = c φ`, we prove `n · Vol(F) = c ∫_M φ² dV`.  No global Lagrangian angle is used:
`∫ Δ(½|F|²) = 0` and `Δ(½|F|²) = n + ⟨H, F⟩` give `n Vol = -∫ ⟨H, F⟩`, and `⟨H, F⟩ = dφ(V)` for the tangent
field `V = Σ_k (JH)_k ∇F_k` of `Pointwise.lean` (`dF V = JH`, `div V = div(JH) = cφ`), so the divergence
theorem gives `∫ ⟨H, F⟩ = -c ∫ φ²`.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Integral.DivergenceTheorem
  DifferentialGeometry.Integral.Measure

noncomputable section

namespace WhitneyGlobal

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n}

local instance vl_measurableSpace : MeasurableSpace M := borel M
local instance vl_borelSpace : BorelSpace M := ⟨rfl⟩

/-- `∫ ⟨H, F⟩ = -n Vol`. -/
theorem vl_integral_inner_H_F [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) :
    (n : ℝ) * (riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M)
        (indMetric hF himm) Set.univ).toReal +
      ∫ x, ⟪Hg hF himm x, F x⟫
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) = 0 := by
  have := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace
    (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)
  have h0 := laplacian_integral_eq_zero (I := 𝓘(ℝ, Whitney.E n)) (indMetric hF himm)
    (pw_contMDiff_half hF)
  simp only [laplacian_half_normSq hF himm] at h0
  have hcont : Continuous fun x => ⟪Hg hF himm x, F x⟫ :=
    ((contMDiff_Hg hF himm).continuous).inner hF.continuous
  have hint : MeasureTheory.Integrable (fun x => ⟪Hg hF himm x, F x⟫)
      (riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) :=
    hcont.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  rw [MeasureTheory.integral_add (MeasureTheory.integrable_const _) hint] at h0
  rw [← h0]
  simp [MeasureTheory.integral_const, MeasureTheory.measureReal_def]
  ring

/-- **Proposition 1(i)**: `n Vol(F) = c ∫ φ²` for a closed Lagrangian immersion whose Legendrian height is
normalized by `div(JH) = c φ` (the paper's normalization `Δθ = −cφ`, equation (legendrian-shrinker)). -/
theorem volume_identity [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) {φ : M → ℝ} (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    {c : ℝ}
    (hnorm : ∀ x, Whitney.flowPot (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) = c * φ x) :
    (n : ℝ) * (riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M)
        (indMetric hF himm) Set.univ).toReal =
      c * ∫ x, φ x ^ 2
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) := by
  have h1 := vl_integral_inner_H_F hF himm
  have hX : HasCompactSupport (JHfield hF himm) := HasCompactSupport.of_compactSpace _
  have h2 := integral_tangentSectionAction_eq_neg_integral_smul_divergence
    (I := 𝓘(ℝ, Whitney.E n)) (indMetric hF himm) hφ (JHfield hF himm) hX
  have hact : ∀ x, tangentSectionAction (I := 𝓘(ℝ, Whitney.E n)) (JHfield hF himm) φ x =
      ⟪Hg hF himm x, F x⟫ := by
    intro x
    change mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x (JHfield hF himm x) = _
    rw [hdφ, mfderiv_JHfield hF himm hLag, Whitney.inner_J_J, real_inner_comm]
  have hdiv : ∀ x, φ x * divergenceG (indMetric hF himm) (JHfield hF himm) x =
      c * φ x ^ 2 := by
    intro x
    rw [divergence_JHfield hF himm hLag, hnorm]
    ring
  simp only [hact, hdiv] at h2
  rw [MeasureTheory.integral_const_mul] at h2
  linarith

/-- info: 'WhitneyGlobal.volume_identity' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms volume_identity

end WhitneyGlobal
