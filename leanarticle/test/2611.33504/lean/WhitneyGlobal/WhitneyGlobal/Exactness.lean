import WhitneyGlobal.Pointwise
import Whitney.Criterion
import Whitney.Immersion

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# Theorem 3: self-shrinkers are exact; no closed embedded self-shrinkers

For a Lagrangian immersion `F : M → ℂⁿ` of a closed manifold (the compactness is only used for the second
statement), `h = div(JH) = divergenceG g (JHfield)` is a smooth function on `M`, and in the chart at `x`
it equals `flowPot (pic F x)` (`ex_div_chart`).  If `F` is a self-shrinker with constant `c ≠ 0`
(`IsShrinkerM`: the shrinker equation holds in every chart) then Lemma 1 in the chart at `x`
(`Whitney.pd_flowPot_of_shrinker`) gives `dh = 2c · λ₀(F, dF ·)`, so `h/(2c)` is a global primitive of
`F*λ₀` (`shrinker_exact`).  Assuming Gromov's theorem (`GromovClosed`, an explicit hypothesis), there is
no closed embedded self-shrinker (`no_closed_embedded_shrinker`).
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Integral.DivergenceTheorem
  DifferentialGeometry.Integral.Measure

noncomputable section

namespace WhitneyGlobal

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n}

/-- `F : M → ℂⁿ` is a self-shrinker with constant `c`: the shrinker equation holds in every chart. -/
def IsShrinkerM (F : M → Whitney.Amb n) (c : ℝ) : Prop :=
  ∀ α : M, Whitney.IsShrinkerOn (pic F α) c (extChartAt 𝓘(ℝ, Whitney.E n) α).target

/-- `F` is exact: `F*λ₀ = df` for a smooth `f : M → ℝ`. -/
def IsExactM (F : M → Whitney.Amb n) : Prop :=
  ∃ f : M → ℝ, ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ f ∧
    ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) f x v =
        Whitney.lam0 (F x) (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v)

/-- **Gromov's theorem** [M. Gromov, *Pseudo holomorphic curves in symplectic manifolds*, Invent. Math. 82
(1985), 307–347, Corollary 2.3.B₂, p. 330]: `ℂⁿ` contains no closed embedded exact Lagrangian
submanifold.  Not formalized; used as an explicit hypothesis. -/
def GromovClosed (n : ℕ) : Prop :=
  ∀ (M : Type) [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
    [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M]
    [T2Space M] [CompactSpace M] [Nonempty M] (F : M → Whitney.Amb n),
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F →
    (∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) →
    IsLagrangianImm F → Function.Injective F → ¬ IsExactM F

/-- `div V = div(JH)` computed in an arbitrary chart `α`, at a point `x` of its source. -/
theorem ex_div_chart (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (α : M) {x : M} (hx : x ∈ (chartAt (Whitney.E n) α).source) :
    divergenceG (indMetric hF himm) (JHfield hF himm) x =
      Whitney.flowPot (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x) := by
  classical
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) α).map_source hxsrc
  have hopen := isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) α
  refine (voss_weyl_divergence_formula (indMetric hF himm) α (JHfield hF himm) hx).trans ?_
  rw [localDivergence_def]
  obtain ⟨Y, hY, hYi, hYe⟩ := br_global_pic hF himm α hxt
  have hex : ∀ j, ∃ a : Whitney.E n → ℝ, ContDiff ℝ ∞ a ∧
      a =ᶠ[𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) α x)]
        chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) α (JHfield hF himm) j :=
    fun j => br_exists_contDiff_eventuallyEq hopen hxt
      (chartCoeffOnE_contDiffOn (I := 𝓘(ℝ, Whitney.E n)) α _ j)
  choose a ha haeq using hex
  have hN : ∀ᶠ z in 𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) α x),
      z ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target ∧ Y =ᶠ[𝓝 z] pic F α ∧
        ∀ j, a j z = chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) α (JHfield hF himm) j z := by
    filter_upwards [hopen.mem_nhds hxt, hYe.eventuallyEq_nhds,
      Filter.eventually_all.2 fun j => haeq j] with z h1 h2 h3
    exact ⟨h1, h2, h3⟩
  have hV : (fun z => Whitney.J (Whitney.meanCurv (pic F α) z))
      =ᶠ[𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) α x)]
      fun z => ∑ j, a j z • fderiv ℝ Y z (chartModelBasis (Whitney.E n) j) := by
    filter_upwards [hN] with z hz
    obtain ⟨h1, h2, h3⟩ := hz
    rw [pw_JH_chart hF himm hLag α h1]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [h3 j, h2.fderiv_eq]
  have hdiv := Whitney.tdiv_eq_vossWeyl hY hYi (chartModelBasis (Whitney.E n)) ha
    (extChartAt 𝓘(ℝ, Whitney.E n) α x)
  unfold Whitney.flowPot
  rw [Whitney.tdiv_congr hYe.symm hV, hdiv, div_eq_inv_mul, chartDensity_indMetric hF himm α hx]
  have hgy : Whitney.gramB (chartModelBasis (Whitney.E n)) Y (extChartAt 𝓘(ℝ, Whitney.E n) α x) =
      Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x) := by
    unfold Whitney.gramB; rw [hYe.fderiv_eq]
  rw [hgy]
  congr 1
  refine Finset.sum_congr rfl fun j _ => ?_
  have hE : (fun z => chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) α (JHfield hF himm) j z *
          chartDensityOnE (I := 𝓘(ℝ, Whitney.E n)) (indMetric hF himm) α z)
      =ᶠ[𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) α x)]
      fun z => Real.sqrt (Whitney.gramB (chartModelBasis (Whitney.E n)) Y z).det * a j z := by
    filter_upwards [hN] with z hz
    obtain ⟨h1, h2, h3⟩ := hz
    have hgz : Whitney.gramB (chartModelBasis (Whitney.E n)) Y z =
        Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F α) z := by
      unfold Whitney.gramB; rw [h2.fderiv_eq]
    rw [← h3 j, br_dens_eq hF himm α h1, hgz, mul_comm]
  unfold partialDeriv
  rw [hE.fderiv_eq]

/-- The candidate primitive `h = div(JH)` is smooth. -/
theorem ex_contMDiff_h (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (divergenceG (indMetric hF himm) (JHfield hF himm)) :=
  divergence_g_contMDiff (I := 𝓘(ℝ, Whitney.E n)) (indMetric hF himm) (JHfield hF himm)

/-- In the chart at `x`, `D(flowPot (pic F x))` is `2c · λ₀(F x, D(pic F x) ·)` (Lemma 1). -/
theorem ex_fderiv_flowPot (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) {c : ℝ} (hS : IsShrinkerM F c) (x : M) (w : Whitney.E n) :
    fderiv ℝ (Whitney.flowPot (pic F x)) (extChartAt 𝓘(ℝ, Whitney.E n) x x) w =
      2 * c * Whitney.lam0 (F x)
        (fderiv ℝ (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) w) := by
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := mem_extChartAt_source x
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hpx : pic F x (extChartAt 𝓘(ℝ, Whitney.E n) x x) = F x := by
    change F ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm ((extChartAt 𝓘(ℝ, Whitney.E n) x) x)) = F x
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc]
  have hpd := fun l => Whitney.pd_flowPot_of_shrinker (isImmersionAt_pic hF himm x hxt)
    (isLagrangianAt_pic hF hLag x hxt) (hS x _ hxt) l
  simp only [hpx] at hpd
  have hlin : ∀ (u : Fin n → Whitney.Amb n),
      Whitney.lam0 (F x) (∑ i, w i • u i) = ∑ i, w i * Whitney.lam0 (F x) (u i) := by
    intro u
    simp only [Whitney.lam0, inner_sum, inner_smul_right, Finset.sum_div, mul_div_assoc]
  conv_lhs => rw [pw_eq_sum_e w]
  conv_rhs => rw [pw_eq_sum_e w]
  simp only [map_sum, map_smul, smul_eq_mul]
  rw [hlin, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [mul_left_comm]
  exact congrArg (w i * ·) (hpd i)

/-- The derivative of `h = div(JH)` of a self-shrinker: `dh = 2c λ₀(F, dF ·)`. -/
theorem ex_mfderiv_h (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) {c : ℝ} (hS : IsShrinkerM F c) (x : M)
    (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) (divergenceG (indMetric hF himm) (JHfield hF himm)) x v =
      2 * c * Whitney.lam0 (F x) (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v) := by
  set h := divergenceG (indMetric hF himm) (JHfield hF himm) with hh
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := mem_extChartAt_source x
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hopen := isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x
  have hsm := ex_contMDiff_h hF himm
  have hev : h =ᶠ[𝓝 x] (Whitney.flowPot (pic F x)) ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x) := by
    filter_upwards [(isOpen_extChartAt_source (I := 𝓘(ℝ, Whitney.E n)) x).mem_nhds hxsrc]
      with z hz
    have hz' : z ∈ (chartAt (Whitney.E n) x).source := by
      rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E n))]; exact hz
    exact ex_div_chart hF himm hLag x hz'
  have hcd : ContDiffOn ℝ ∞ (h ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x).target :=
    (hsm.comp_contMDiffOn (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) x)).contDiffOn
  have hdiff : DifferentiableAt ℝ (Whitney.flowPot (pic F x))
      (extChartAt 𝓘(ℝ, Whitney.E n) x x) := by
    refine ((hcd.contDiffAt (hopen.mem_nhds hxt)).differentiableAt (by simp)).congr_of_eventuallyEq ?_
    filter_upwards [hopen.mem_nhds hxt] with y hy
    have hysrc := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_target hy
    have hy' : (extChartAt 𝓘(ℝ, Whitney.E n) x).symm y ∈ (chartAt (Whitney.E n) x).source := by
      rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E n))]; exact hysrc
    change Whitney.flowPot (pic F x) y = h ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm y)
    rw [hh, ex_div_chart hF himm hLag x hy', (extChartAt 𝓘(ℝ, Whitney.E n) x).right_inv hy]
  have hφ : MDifferentiableAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n)
      (extChartAt 𝓘(ℝ, Whitney.E n) x) x := mdifferentiableAt_extChartAt hx
  rw [hev.mfderiv_eq]
  have hchain := mfderiv_comp x (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ, Whitney.E n))
    (I'' := 𝓘(ℝ)) hdiff.mdifferentiableAt hφ
  rw [hchain, mfderiv_eq_fderiv]
  rw [pw_mfderiv_F hF x hx v]
  exact ex_fderiv_flowPot hF himm hLag hS x _

/-- **Theorem 3.** A self-shrinker (`c ≠ 0`) is exact, with primitive `div(JH)/(2c)`. -/
theorem shrinker_exact (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) {c : ℝ} (hc : c ≠ 0) (hS : IsShrinkerM F c) : IsExactM F := by
  refine ⟨fun x => (2 * c)⁻¹ * divergenceG (indMetric hF himm) (JHfield hF himm) x,
    contMDiff_const.mul (ex_contMDiff_h hF himm), fun x v => ?_⟩
  have hd : MDifferentiableAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ)
      (divergenceG (indMetric hF himm) (JHfield hF himm)) x :=
    ((ex_contMDiff_h hF himm) x).mdifferentiableAt (by simp)
  have hg : DifferentiableAt ℝ (fun t : ℝ => (2 * c)⁻¹ * t)
      (divergenceG (indMetric hF himm) (JHfield hF himm) x) :=
    (differentiableAt_id.const_mul _)
  have hfd : fderiv ℝ (fun t : ℝ => (2 * c)⁻¹ * t)
      (divergenceG (indMetric hF himm) (JHfield hF himm) x) =
      (2 * c)⁻¹ • ContinuousLinearMap.id ℝ ℝ :=
    ((hasFDerivAt_id _).const_mul ((2 * c)⁻¹)).fderiv
  have hchain := mfderiv_comp x (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ)) (I'' := 𝓘(ℝ))
    hg.mdifferentiableAt hd
  change mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ)
    ((fun t : ℝ => (2 * c)⁻¹ * t) ∘ divergenceG (indMetric hF himm) (JHfield hF himm)) x v = _
  rw [hchain, mfderiv_eq_fderiv, hfd]
  have h2 := ex_mfderiv_h hF himm hLag hS x v
  change (2 * c)⁻¹ • (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ)
    (divergenceG (indMetric hF himm) (JHfield hF himm)) x v) = _
  rw [h2]
  exact inv_mul_cancel_left₀ (mul_ne_zero two_ne_zero hc) _

/-- **Theorem 3, second sentence** (assuming Gromov's theorem): there is no closed embedded
self-shrinker. -/
theorem no_closed_embedded_shrinker (hGromov : GromovClosed n) {M : Type}
    [TopologicalSpace M] [ChartedSpace (Whitney.E n) M] [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M]
    [T2Space M] [CompactSpace M] [Nonempty M] {F : M → Whitney.Amb n}
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hinj : Function.Injective F) {c : ℝ} (hc : c ≠ 0)
    (hS : IsShrinkerM F c) : False :=
  hGromov M F hF himm hLag hinj (shrinker_exact hF himm hLag hc hS)

/-- info: 'WhitneyGlobal.shrinker_exact' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms shrinker_exact

/-- info: 'WhitneyGlobal.no_closed_embedded_shrinker' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms no_closed_embedded_shrinker

end WhitneyGlobal
