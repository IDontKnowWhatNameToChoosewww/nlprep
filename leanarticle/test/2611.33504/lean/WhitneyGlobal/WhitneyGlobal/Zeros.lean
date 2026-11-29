import WhitneyGlobal.Bridge
import Whitney.ZeroDirections

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# Zeros of an immersion on a manifold

For a smooth immersion `F : M → Amb n` (setting of `WhitneyGlobal.Bridge`), read in the chart at a zero `p`:

* `eventually_ne_zero`: zeros of `F` are isolated;
* `finite_zeros`: on a compact manifold there are finitely many zeros;
* `tendsto_infDist_direction_mfld`: the unit vectors `‖F x‖⁻¹ F x` approach the Lagrangian plane
  `dF_p(T_pM)` as `x → p`.

This is the "zeros" step of Theorem 4 of Chen–Warren.
-/

open scoped Manifold ContDiff Topology
open Filter

noncomputable section

namespace WhitneyGlobal

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n}

/-- The chart picture is strictly differentiable at the image of `p`, with injective derivative, and
agrees with `F` along the chart. -/
theorem zs_chart_data (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (p : M) :
    HasStrictFDerivAt (pic F p) (fderiv ℝ (pic F p) (extChartAt 𝓘(ℝ, Whitney.E n) p p))
        (extChartAt 𝓘(ℝ, Whitney.E n) p p) ∧
      Function.Injective (fderiv ℝ (pic F p) (extChartAt 𝓘(ℝ, Whitney.E n) p p)) ∧
      pic F p (extChartAt 𝓘(ℝ, Whitney.E n) p p) = F p ∧
      (∀ᶠ x in 𝓝 p, F x = pic F p (extChartAt 𝓘(ℝ, Whitney.E n) p x)) := by
  have hy : extChartAt 𝓘(ℝ, Whitney.E n) p p ∈ (extChartAt 𝓘(ℝ, Whitney.E n) p).target :=
    (extChartAt 𝓘(ℝ, Whitney.E n) p).map_source (mem_extChartAt_source p)
  have hcd : ContDiffAt ℝ ∞ (pic F p) (extChartAt 𝓘(ℝ, Whitney.E n) p p) :=
    (contDiffOn_pic hF p).contDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) p).mem_nhds hy)
  refine ⟨hcd.hasStrictFDerivAt (by simp), ?_, ?_, ?_⟩
  · exact (Whitney.gl_isImmersionAt_iff _ _).1 (isImmersionAt_pic hF himm p hy)
  · change F ((extChartAt 𝓘(ℝ, Whitney.E n) p).symm (extChartAt 𝓘(ℝ, Whitney.E n) p p)) = F p
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) p).left_inv (mem_extChartAt_source p)]
  · filter_upwards [extChartAt_source_mem_nhds (I := 𝓘(ℝ, Whitney.E n)) p] with z hz
    change F z = F ((extChartAt 𝓘(ℝ, Whitney.E n) p).symm (extChartAt 𝓘(ℝ, Whitney.E n) p z))
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) p).left_inv hz]

/-- The chart at `p` maps punctured neighbourhoods to punctured neighbourhoods. -/
theorem zs_tendsto_chart (p : M) :
    Tendsto (extChartAt 𝓘(ℝ, Whitney.E n) p) (𝓝[≠] p)
      (𝓝[≠] (extChartAt 𝓘(ℝ, Whitney.E n) p p)) := by
  rw [tendsto_nhdsWithin_iff]
  refine ⟨(continuousAt_extChartAt (I := 𝓘(ℝ, Whitney.E n)) p).tendsto.mono_left
    nhdsWithin_le_nhds, ?_⟩
  filter_upwards [nhdsWithin_le_nhds (extChartAt_source_mem_nhds (I := 𝓘(ℝ, Whitney.E n)) p),
    self_mem_nhdsWithin] with z hz hne heq
  exact hne ((extChartAt 𝓘(ℝ, Whitney.E n) p).injOn hz (mem_extChartAt_source p) heq)

/-- The zeros of an immersion are isolated. -/
theorem eventually_ne_zero (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    {p : M} (hp : F p = 0) : ∀ᶠ x in 𝓝[≠] p, F x ≠ 0 := by
  obtain ⟨hs, hinj, h0, hag⟩ := zs_chart_data hF himm p
  have h1 := Whitney.eventually_ne_of_injective_fderiv hs hinj
  have h2 := (zs_tendsto_chart (n := n) p).eventually h1
  filter_upwards [h2, nhdsWithin_le_nhds hag] with x hx hxF
  rw [hxF]
  intro h
  exact hx (h.trans (h0.trans hp).symm)

/-- On a compact manifold an immersion has finitely many zeros. -/
theorem finite_zeros [CompactSpace M] (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) :
    {x : M | F x = 0}.Finite := by
  have hclosed : IsClosed {x : M | F x = 0} :=
    isClosed_eq hF.continuous continuous_const
  refine hclosed.isCompact.finite (IsDiscrete.of_nhdsWithin fun x hx => ?_)
  have h := eventually_ne_zero hF himm hx
  refine Filter.le_pure_iff.2 ?_
  show ∀ᶠ z in 𝓝[{x : M | F x = 0}] x, z = x
  filter_upwards [nhdsWithin_le_nhds (eventually_nhdsWithin_iff.1 h), self_mem_nhdsWithin]
    with z hz hzS
  by_contra hne
  exact hz hne hzS

/-- The differential at `p` is the derivative of the chart picture at the image of `p`. -/
theorem zs_mfderiv_eq (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (p : M) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F p =
      fderiv ℝ (pic F p) (extChartAt 𝓘(ℝ, Whitney.E n) p p) := by
  obtain ⟨hs, -, -, hag⟩ := zs_chart_data hF himm p
  have hpic : DifferentiableAt ℝ (pic F p) (extChartAt 𝓘(ℝ, Whitney.E n) p p) :=
    hs.hasFDerivAt.differentiableAt
  have hcong : F =ᶠ[𝓝 p] (pic F p) ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p) := hag
  rw [hcong.mfderiv_eq]
  have hφ : MDifferentiableAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n)
      (extChartAt 𝓘(ℝ, Whitney.E n) p) p :=
    mdifferentiableAt_extChartAt (mem_chart_source _ p)
  have hchain := mfderiv_comp p (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ, Whitney.E n))
    (I'' := 𝓘(ℝ, Whitney.Amb n)) hpic.mdifferentiableAt hφ
  rw [hchain, mfderiv_eq_fderiv, mfderiv_extChartAt_self]
  rfl

/-- Limiting unit directions at a zero `p` lie in `dF_p(T_pM)`. -/
theorem tendsto_infDist_direction_mfld
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    {p : M} (hp : F p = 0) :
    Filter.Tendsto (fun x => Metric.infDist (‖F x‖⁻¹ • F x)
        ((LinearMap.range (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F p).toLinearMap :
          Submodule ℝ (Whitney.Amb n)) : Set (Whitney.Amb n)))
      (𝓝[≠] p) (𝓝 0) := by
  obtain ⟨hs, hinj, h0, hag⟩ := zs_chart_data hF himm p
  have h1 := Whitney.tendsto_infDist_direction hs.hasFDerivAt hinj (h0.trans hp)
  have h2 := h1.comp (zs_tendsto_chart (n := n) p)
  rw [zs_mfderiv_eq hF himm p]
  refine h2.congr' ?_
  filter_upwards [nhdsWithin_le_nhds hag] with x hx
  simp only [Function.comp, hx]
  rfl

/-- info: 'WhitneyGlobal.eventually_ne_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms eventually_ne_zero

/-- info: 'WhitneyGlobal.finite_zeros' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms finite_zeros

/-- info: 'WhitneyGlobal.tendsto_infDist_direction_mfld' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms tendsto_infDist_direction_mfld

end WhitneyGlobal
