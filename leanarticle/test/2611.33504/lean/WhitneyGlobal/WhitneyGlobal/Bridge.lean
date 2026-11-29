import Whitney.VossWeyl
import Whitney.Germ
import Whitney.Globalize
import DifferentialGeometry.Analysis.Integration.DivergenceTheorem.Green.Identities
import DifferentialGeometry.Geometry.Metric.Pullback.Immersion
import Mathlib.Geometry.Manifold.Riemannian.Basic
import DifferentialGeometry.Analysis.Integration.DivergenceTheorem.Green.Identities

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# The bridge between the library's Riemannian geometry and Whitney's immersion calculus

For a smooth immersion `F : M → Amb n` of a manifold `M` modelled on `E n`, with the induced metric
`indMetric hF himm = euclideanMetric.pullback F hF himm`, and the chart picture
`pic F α = F ∘ (extChartAt I α).symm` (`I = 𝓘(ℝ, E n)`), we prove, in the chart at `α` and for `x` in
the chart source (`φ = extChartAt I α`, `b = chartModelBasis (E n)`):

1. `contDiffOn_pic`, `isImmersionAt_pic`: the chart picture is smooth and an immersion on the (open) target;
2. `mfderiv_chartBasisVecFiber`: `dF (∂_i) = D(pic) (b i)`;
3. `chartGramMatrix_indMetric`: the library's chart Gram matrix is Whitney's `gramB b (pic F α) (φ x)`;
   `chartDensity_indMetric`: the chart density is `√ det gramB`;
4. `mfderiv_gradFun`: `dF (∇f) = tgrad (pic F α) (f ∘ φ⁻¹) (φ x)`;
5. `laplacian_eq_tdiv_tgrad`: `Δ_g f = tdiv ∘ tgrad (f ∘ φ⁻¹)` at `φ x`;
6. `laplacian_coord_eq_meanCurv`: `Δ_g F_k = meanCurv (pic F α) (φ x) k`.

The Whitney lemmas assume a global smooth immersion; the chart picture is only a local one, so we
transfer through the germ lemmas (`Whitney.Germ`) and `Whitney.exists_global_immersion`.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Integral.DivergenceTheorem
  DifferentialGeometry.Integral.Measure

noncomputable section

namespace WhitneyGlobal

/-! ### The chart frame is pushed forward to the standard basis -/

section Generic

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Module.Finite ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

/-- The derivative of the chart sends the chart frame to the model basis. -/
theorem br_mfderiv_chart_basis (α : M) {x : M} (hx : x ∈ (chartAt H α).source)
    (i : Fin (Module.finrank ℝ E)) :
    mfderiv I 𝓘(ℝ, E) (extChartAt I α) x (chartBasisVecFiber (I := I) α i x) =
      chartModelBasis E i := by
  have hbase : x ∈ (trivializationAt E (TangentSpace I) α).baseSet := by
    rw [trivializationAt_baseSet_eq_chartAt_source]; exact hx
  rw [← TangentBundle.continuousLinearMapAt_trivializationAt (𝕜 := ℝ) (I := I)
    (x₀ := α) (x := x) hx]
  set T : Bundle.Trivialization E (Bundle.TotalSpace.proj (F := E) (E := (TangentSpace I : M → Type _))) :=
    trivializationAt E (TangentSpace I) α
  have heq : chartBasisVecFiber (I := I) α i x = T.symm x (chartModelBasis E i) := by
    rw [chartBasisVecFiber, T.symmL_apply hbase]
  rw [heq]
  have heqsymm : T.symm x (chartModelBasis E i) = T.symmL ℝ x (chartModelBasis E i) :=
    (Bundle.Trivialization.symmL_apply T hbase _).symm
  have h_apply : T.continuousLinearMapAt ℝ x (T.symm x (chartModelBasis E i)) =
      chartModelBasis E i := by
    rw [heqsymm, Bundle.Trivialization.continuousLinearMapAt_symmL T (b := x) hbase]
  exact h_apply

end Generic

/-! ### Setting -/

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M]

/-- The chart picture `F ∘ φ_α⁻¹`. -/
noncomputable def pic (F : M → Whitney.Amb n) (α : M) : Whitney.E n → Whitney.Amb n :=
  F ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm

/-- The Euclidean metric on an inner product space.  This is a verbatim copy of
`DifferentialGeometry.euclideanMetric` (`Geometry/Metric/Euclidean.lean`), whose module is not
precompiled in this environment; the two are definitionally equal. -/
noncomputable def br_euclideanMetric (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V] : SmoothRiemannianMetric 𝓘(ℝ, V) V where
  inner := (riemannianMetricVectorSpace V).inner
  symm := (riemannianMetricVectorSpace V).symm
  pos := (riemannianMetricVectorSpace V).pos
  isVonNBounded := (riemannianMetricVectorSpace V).isVonNBounded
  contMDiff := (riemannianMetricVectorSpace V).contMDiff.of_le le_top

theorem br_euclideanMetric_inner (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V] (x v w : V) :
    (br_euclideanMetric V).inner x v w = inner ℝ v w := rfl

/-- The metric induced by an immersion `F : M → Amb n`. -/
noncomputable def indMetric {F : M → Whitney.Amb n}
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) :
    SmoothRiemannianMetric 𝓘(ℝ, Whitney.E n) M :=
  SmoothRiemannianMetric.pullback (br_euclideanMetric (Whitney.Amb n)) F hF himm

variable {F : M → Whitney.Amb n}

/-- 1a. The chart picture is smooth on the target of the chart. -/
theorem contDiffOn_pic (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F) (α : M) :
    ContDiffOn ℝ ∞ (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α).target :=
  (hF.comp_contMDiffOn (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) α)).contDiffOn

/-- 2. The chart frame is the image of the model basis under the derivative of the chart picture:
`dF (∂_i) = D(F ∘ φ⁻¹) (b i)`. -/
theorem mfderiv_chartBasisVecFiber
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F) (α : M) {x : M}
    (hx : x ∈ (chartAt (Whitney.E n) α).source) (i : Fin (Module.finrank ℝ (Whitney.E n))) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x
        (chartBasisVecFiber (I := 𝓘(ℝ, Whitney.E n)) α i x) =
      fderiv ℝ (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x)
        (chartModelBasis (Whitney.E n) i) := by
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hpic : DifferentiableAt ℝ (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x) :=
    ((contDiffOn_pic hF α).contDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) α).mem_nhds
        ((extChartAt 𝓘(ℝ, Whitney.E n) α).map_source hxsrc))).differentiableAt (by simp)
  have hcong : F =ᶠ[𝓝 x] (pic F α) ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α) := by
    filter_upwards [(isOpen_extChartAt_source (I := 𝓘(ℝ, Whitney.E n)) α).mem_nhds hxsrc]
      with z hz
    change F z = F ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm ((extChartAt 𝓘(ℝ, Whitney.E n) α) z))
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) α).left_inv hz]
  rw [hcong.mfderiv_eq]
  have hφ : MDifferentiableAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n)
      (extChartAt 𝓘(ℝ, Whitney.E n) α) x := mdifferentiableAt_extChartAt hx
  have hchain := mfderiv_comp x (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ, Whitney.E n))
    (I'' := 𝓘(ℝ, Whitney.Amb n)) hpic.mdifferentiableAt hφ
  rw [hchain, mfderiv_eq_fderiv]
  change fderiv ℝ (pic F α) _ (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n)
    (extChartAt 𝓘(ℝ, Whitney.E n) α) x _) = _
  rw [br_mfderiv_chart_basis α hx]

/-- 1b. The chart picture is an immersion on the target of the chart. -/
theorem isImmersionAt_pic (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {y : Whitney.E n} (hy : y ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target) :
    Whitney.IsImmersionAt (pic F α) y := by
  rw [Whitney.gl_isImmersionAt_iff]
  obtain ⟨x, hxsrc, rfl⟩ : ∃ x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source,
      extChartAt 𝓘(ℝ, Whitney.E n) α x = y :=
    ⟨_, (extChartAt 𝓘(ℝ, Whitney.E n) α).map_target hy,
      (extChartAt 𝓘(ℝ, Whitney.E n) α).right_inv hy⟩
  have hx : x ∈ (chartAt (Whitney.E n) α).source := by
    rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E n))]; exact hxsrc
  have hbase : x ∈ (trivializationAt (Whitney.E n) (TangentSpace 𝓘(ℝ, Whitney.E n)) α).baseSet := by
    rw [trivializationAt_baseSet_eq_chartAt_source]; exact hx
  rw [injective_iff_map_eq_zero]
  intro v hv
  set b := chartModelBasis (Whitney.E n) with hb
  have hv' : v = ∑ i, b.repr v i • b i := (b.sum_repr v).symm
  have hsum : mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x
      (∑ i, b.repr v i • chartBasisVecFiber (I := 𝓘(ℝ, Whitney.E n)) α i x) = 0 := by
    have hexp : fderiv ℝ (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x) v =
        ∑ i, b.repr v i • fderiv ℝ (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x) (b i) := by
      conv_lhs => rw [hv']
      simp only [map_sum, map_smul]
    rw [map_sum]
    simp only [map_smul, mfderiv_chartBasisVecFiber hF α hx]
    exact hexp.symm.trans hv
  have h0 := himm x (hsum.trans (map_zero _).symm)
  have hli := chartBasisFamily_linearIndependent (I := 𝓘(ℝ, Whitney.E n)) α hbase
  have hc := Fintype.linearIndependent_iff.1 hli _ h0
  have : b.repr v = 0 := by ext i; simpa using hc i
  simpa using this

/-- 3. The chart Gram matrix of the induced metric is the Gram matrix of `D(pic)` in the model basis. -/
theorem chartGramMatrix_indMetric
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {x : M} (hx : x ∈ (chartAt (Whitney.E n) α).source) :
    chartGramMatrix (indMetric hF himm) α x =
      Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F α)
        (extChartAt 𝓘(ℝ, Whitney.E n) α x) := by
  ext i j
  simp only [chartGramMatrix_apply, Whitney.gramB, Matrix.of_apply, indMetric,
    SmoothRiemannianMetric.pullback_inner]
  rw [mfderiv_chartBasisVecFiber hF α hx, mfderiv_chartBasisVecFiber hF α hx]
  rfl

/-- 3'. The chart density of the induced metric is `√ det gramB`. -/
theorem chartDensity_indMetric
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {x : M} (hx : x ∈ (chartAt (Whitney.E n) α).source) :
    chartDensity (indMetric hF himm) α x =
      Real.sqrt (Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F α)
        (extChartAt 𝓘(ℝ, Whitney.E n) α x)).det := by
  unfold chartDensity
  rw [chartGramMatrix_indMetric hF himm α hx]

/-- A global smooth immersion agreeing with the chart picture near a point of the target. -/
theorem br_global_pic
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {y : Whitney.E n} (hy : y ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target) :
    ∃ Y : Whitney.E n → Whitney.Amb n, ContDiff ℝ ∞ Y ∧ (∀ z, Whitney.IsImmersionAt Y z) ∧
      Y =ᶠ[𝓝 y] pic F α :=
  Whitney.exists_global_immersion (isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) α) hy
    (contDiffOn_pic hF α) (isImmersionAt_pic hF himm α hy)

/-- `tgrad` of the chart picture in the model basis, on the target of the chart. -/
theorem br_tgrad_eq_basis
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {y : Whitney.E n} (hy : y ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target)
    (u : Whitney.E n → ℝ) :
    Whitney.tgrad (pic F α) u y =
      ∑ j, (∑ i, (Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F α) y)⁻¹ i j *
          fderiv ℝ u y (chartModelBasis (Whitney.E n) i)) •
        fderiv ℝ (pic F α) y (chartModelBasis (Whitney.E n) j) := by
  obtain ⟨Y, hY, hYi, hYe⟩ := br_global_pic hF himm α hy
  rw [Whitney.tgrad_congr hYe.symm (Filter.EventuallyEq.refl _ u),
    Whitney.tgrad_eq_basis hYi (chartModelBasis (Whitney.E n)) u y]
  have hd : fderiv ℝ Y y = fderiv ℝ (pic F α) y := hYe.fderiv_eq
  have hg : Whitney.gramB (chartModelBasis (Whitney.E n)) Y y =
      Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F α) y := by
    unfold Whitney.gramB; rw [hd]
  rw [hg, hd]

/-- 4. The differential of the Riemannian gradient is Whitney's tangential gradient. -/
theorem mfderiv_gradFun
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {x : M} (hx : x ∈ (chartAt (Whitney.E n) α).source)
    {f : M → ℝ} (hf : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ f) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x
        (gradFun (indMetric hF himm) f x) =
      Whitney.tgrad (pic F α) (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm)
        (extChartAt 𝓘(ℝ, Whitney.E n) α x) := by
  have hbase : x ∈ (trivializationAt (Whitney.E n) (TangentSpace 𝓘(ℝ, Whitney.E n)) α).baseSet := by
    rw [trivializationAt_baseSet_eq_chartAt_source]; exact hx
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt : extChartAt 𝓘(ℝ, Whitney.E n) α x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).map_source hxsrc
  have hx_int : extChartAt 𝓘(ℝ, Whitney.E n) α x ∈
      interior (extChartAt 𝓘(ℝ, Whitney.E n) α).target := by
    rw [(isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) α).interior_eq]; exact hxt
  rw [← gradChartLocal_eq_gradFun (indMetric hF himm) α
    (hf.mdifferentiable (by simp) x) hbase hx_int]
  unfold gradChartLocal
  rw [map_sum, br_tgrad_eq_basis hF himm α hxt]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [map_smul, mfderiv_chartBasisVecFiber hF α hx]
  congr 1
  unfold gradChartCoeff chartInvGramMatrix
  rw [chartGramMatrix_indMetric hF himm α hx]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [Whitney.vw_inv_gramB_comm]
  rfl

/-! ### The Laplacian -/

/-- A function that is `C^∞` on an open set agrees near a point of it with a globally smooth function. -/
theorem br_exists_contDiff_eventuallyEq {U : Set (Whitney.E n)} (hU : IsOpen U)
    {y : Whitney.E n} (hy : y ∈ U) {f : Whitney.E n → ℝ} (hf : ContDiffOn ℝ ∞ f U) :
    ∃ g : Whitney.E n → ℝ, ContDiff ℝ ∞ g ∧ g =ᶠ[𝓝 y] f := by
  obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 hU y hy
  let c : ContDiffBump y := ⟨ε / 4, ε / 2, by positivity, by linarith⟩
  refine ⟨fun z => c z * f z, ?_, ?_⟩
  · rw [contDiff_iff_contDiffAt]
    intro z
    by_cases hz : z ∈ Metric.closedBall y (ε / 2)
    · have hzU : z ∈ U := hball (Metric.closedBall_subset_ball (by linarith) hz)
      exact c.contDiffAt.mul (hf.contDiffAt (hU.mem_nhds hzU))
    · have h1 : ∀ᶠ w in 𝓝 z, w ∉ Metric.closedBall y (ε / 2) :=
        (Metric.isClosed_closedBall.isOpen_compl).mem_nhds hz
      refine (contDiffAt_const (c := (0 : ℝ))).congr_of_eventuallyEq ?_
      filter_upwards [h1] with w hw
      have hc : c w = 0 := c.zero_of_le_dist (by
        have := not_le.1 (by simpa [Metric.mem_closedBall] using hw)
        exact this.le)
      simp [hc]
  · filter_upwards [c.eventuallyEq_one] with z hz
    simp [hz]

/-- The chart coefficients of the gradient field are the `gradChartCoeff`. -/
theorem br_chartCoeff_gradG (g : SmoothRiemannianMetric 𝓘(ℝ, Whitney.E n) M) (f : M → ℝ)
    (hf : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ f) (α : M) {w : M}
    (hw : w ∈ (chartAt (Whitney.E n) α).source) (i : Fin (Module.finrank ℝ (Whitney.E n))) :
    chartCoeff (I := 𝓘(ℝ, Whitney.E n)) α (gradG g ⟨f, hf⟩) i w = gradChartCoeff g α f i w := by
  have hbase : w ∈ (trivializationAt (Whitney.E n) (TangentSpace 𝓘(ℝ, Whitney.E n)) α).baseSet := by
    rw [trivializationAt_baseSet_eq_chartAt_source]; exact hw
  have hwsrc : w ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hw
  have hint : extChartAt 𝓘(ℝ, Whitney.E n) α w ∈ interior (extChartAt 𝓘(ℝ, Whitney.E n) α).target := by
    rw [(isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) α).interior_eq]
    exact (extChartAt 𝓘(ℝ, Whitney.E n) α).map_source hwsrc
  have h := chartBasisFamily_repr_gradFun g α (hf.mdifferentiable (by simp) w) hbase hint i
  rw [← h]
  simp only [chartCoeff_def, chartBasisFamily, Module.Basis.map_repr]
  rfl

/-- On the target, the chart coefficients of the gradient field are `Σₖ (G⁻¹)ⱼₖ ∂ₖ f̃`. -/
theorem br_coeff_eq
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {z : Whitney.E n} (hz : z ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target)
    (f : M → ℝ) (hf : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ f)
    (j : Fin (Module.finrank ℝ (Whitney.E n))) :
    chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) α (gradG (indMetric hF himm) ⟨f, hf⟩) j z =
      ∑ k, (Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F α) z)⁻¹ j k *
        fderiv ℝ (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm) z (chartModelBasis (Whitney.E n) k) := by
  have hw : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm z ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).map_target hz
  have hwc : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm z ∈ (chartAt (Whitney.E n) α).source := by
    rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E n))]; exact hw
  have hφw : extChartAt 𝓘(ℝ, Whitney.E n) α ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm z) = z :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).right_inv hz
  show chartCoeff (I := 𝓘(ℝ, Whitney.E n)) α _ j ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm z) = _
  rw [br_chartCoeff_gradG _ f hf α hwc j]
  unfold gradChartCoeff chartInvGramMatrix
  rw [chartGramMatrix_indMetric hF himm α hwc, hφw]
  rfl

theorem br_dens_eq
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {z : Whitney.E n} (hz : z ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target) :
    chartDensityOnE (I := 𝓘(ℝ, Whitney.E n)) (indMetric hF himm) α z =
      Real.sqrt (Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F α) z).det := by
  have hw : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm z ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).map_target hz
  have hwc : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm z ∈ (chartAt (Whitney.E n) α).source := by
    rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E n))]; exact hw
  have hφw : extChartAt 𝓘(ℝ, Whitney.E n) α ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm z) = z :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).right_inv hz
  show chartDensity (indMetric hF himm) α _ = _
  rw [chartDensity_indMetric hF himm α hwc, hφw]

/-- 5. The Laplace–Beltrami operator of the induced metric is `tdiv ∘ tgrad` in the chart picture. -/
theorem laplacian_eq_tdiv_tgrad
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {x : M} (hx : x ∈ (chartAt (Whitney.E n) α).source)
    {f : M → ℝ} (hf : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ f) :
    ΔG (indMetric hF himm) ⟨f, hf⟩ x =
      Whitney.tdiv (pic F α)
        (fun y => Whitney.tgrad (pic F α) (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm) y)
        (extChartAt 𝓘(ℝ, Whitney.E n) α x) := by
  classical
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt : extChartAt 𝓘(ℝ, Whitney.E n) α x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).map_source hxsrc
  have hopen := isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) α
  refine (voss_weyl_divergence_formula (indMetric hF himm) α
    (gradG (indMetric hF himm) ⟨f, hf⟩) hx).trans ?_
  rw [localDivergence_def]
  obtain ⟨Y, hY, hYi, hYe⟩ := br_global_pic hF himm α hxt
  have hex : ∀ j, ∃ a : Whitney.E n → ℝ, ContDiff ℝ ∞ a ∧
      a =ᶠ[𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) α x)]
        chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) α (gradG (indMetric hF himm) ⟨f, hf⟩) j :=
    fun j => br_exists_contDiff_eventuallyEq hopen hxt
      (chartCoeffOnE_contDiffOn (I := 𝓘(ℝ, Whitney.E n)) α _ j)
  choose a ha haeq using hex
  have hN : ∀ᶠ z in 𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) α x),
      z ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target ∧ Y =ᶠ[𝓝 z] pic F α ∧
        ∀ j, a j z = chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) α
          (gradG (indMetric hF himm) ⟨f, hf⟩) j z := by
    filter_upwards [hopen.mem_nhds hxt, hYe.eventuallyEq_nhds,
      Filter.eventually_all.2 fun j => haeq j] with z h1 h2 h3
    exact ⟨h1, h2, h3⟩
  have hV : (fun z => Whitney.tgrad (pic F α) (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm) z)
      =ᶠ[𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) α x)]
      fun z => ∑ j, a j z • fderiv ℝ Y z (chartModelBasis (Whitney.E n) j) := by
    filter_upwards [hN] with z hz
    obtain ⟨h1, h2, h3⟩ := hz
    rw [br_tgrad_eq_basis hF himm α h1]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [h3 j, br_coeff_eq hF himm α h1 f hf j, h2.fderiv_eq]
    congr 1
    exact Finset.sum_congr rfl fun k _ => by rw [Whitney.vw_inv_gramB_comm]
  have hdiv := Whitney.tdiv_eq_vossWeyl hY hYi (chartModelBasis (Whitney.E n)) ha
    (extChartAt 𝓘(ℝ, Whitney.E n) α x)
  rw [Whitney.tdiv_congr hYe.symm hV, hdiv, div_eq_inv_mul, chartDensity_indMetric hF himm α hx]
  have hgy : Whitney.gramB (chartModelBasis (Whitney.E n)) Y (extChartAt 𝓘(ℝ, Whitney.E n) α x) =
      Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x) := by
    unfold Whitney.gramB; rw [hYe.fderiv_eq]
  rw [hgy]
  congr 1
  refine Finset.sum_congr rfl fun j _ => ?_
  have hE : (fun z => chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) α
        (gradG (indMetric hF himm) ⟨f, hf⟩) j z *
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

/-- Smoothness of a coordinate of `F`. -/
theorem contMDiff_coord (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (k : Fin n ⊕ Fin n) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (fun p => F p k) :=
  ((EuclideanSpace.proj k : Whitney.Amb n →L[ℝ] ℝ).contDiff.contMDiff).comp hF

/-- 6. `H = Δ_g F`: the Laplacian of a coordinate of `F` is the corresponding coordinate of
Whitney's mean curvature vector of the chart picture. -/
theorem laplacian_coord_eq_meanCurv
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {x : M} (hx : x ∈ (chartAt (Whitney.E n) α).source) (k : Fin n ⊕ Fin n) :
    ΔG (indMetric hF himm) ⟨fun p => F p k, contMDiff_coord hF k⟩ x =
      Whitney.meanCurv (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x) k := by
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt : extChartAt 𝓘(ℝ, Whitney.E n) α x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).map_source hxsrc
  obtain ⟨Y, hY, hYi, hYe⟩ := br_global_pic hF himm α hxt
  rw [laplacian_eq_tdiv_tgrad hF himm α hx (contMDiff_coord hF k),
    Whitney.meanCurv_congr hYe.symm,
    Whitney.meanCurv_apply_eq_tdiv_tgrad hY hYi _ k]
  exact Whitney.tdiv_congr hYe.symm
    (Whitney.eventuallyEq_tgrad hYe.symm (hYe.symm.fun_comp fun v : Whitney.Amb n => v k))

/-- info: 'WhitneyGlobal.contDiffOn_pic' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms contDiffOn_pic

/-- info: 'WhitneyGlobal.isImmersionAt_pic' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms isImmersionAt_pic

/-- info: 'WhitneyGlobal.mfderiv_chartBasisVecFiber' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms mfderiv_chartBasisVecFiber

/-- info: 'WhitneyGlobal.chartGramMatrix_indMetric' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms chartGramMatrix_indMetric

/-- info: 'WhitneyGlobal.chartDensity_indMetric' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms chartDensity_indMetric

/-- info: 'WhitneyGlobal.mfderiv_gradFun' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms mfderiv_gradFun

/-- info: 'WhitneyGlobal.laplacian_eq_tdiv_tgrad' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms laplacian_eq_tdiv_tgrad

/-- info: 'WhitneyGlobal.laplacian_coord_eq_meanCurv' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms laplacian_coord_eq_meanCurv

end WhitneyGlobal
