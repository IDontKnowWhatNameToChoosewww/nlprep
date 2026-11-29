import WhitneyGlobal.Bridge
import Whitney.Heisenberg
import Whitney.Criterion

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# Pointwise identities for a Lagrangian immersion

For a smooth immersion `F : M → ℂⁿ` of a manifold modelled on `E n` with the induced metric `g`, and
`H = Δ_g F` (`Hg`):

* `Hg_eq_meanCurv`: `H` is Whitney's mean curvature of the chart picture;
* `isLagrangianAt_pic`: the chart picture of a Lagrangian immersion is Lagrangian;
* `laplacian_half_normSq`: `Δ_g (½|F|²) = n + ⟨H, F⟩`;
* `inner_Hg_mfderiv`: `H` is normal;
* `JHfield`: the tangent field `V = Σ_k (JH)_k ∇F_k` with `dF V = JH` (`mfderiv_JHfield`) and
  `div V = div(JH) = flowPot` (`divergence_JHfield`).
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Integral.DivergenceTheorem
  DifferentialGeometry.Integral.Measure

noncomputable section

namespace WhitneyGlobal

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n}

/-- The Lagrangian condition: `⟨J dF(v), dF(w)⟩ = 0`. -/
def IsLagrangianImm (F : M → Whitney.Amb n) : Prop :=
  ∀ (x : M) (v w : TangentSpace 𝓘(ℝ, Whitney.E n) x),
    ⟪Whitney.J (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x w⟫ = 0

/-- The mean curvature vector `H = Δ_g F`, coordinatewise. -/
def Hg (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (x : M) : Whitney.Amb n :=
  ∑ k, ΔG (indMetric hF himm) ⟨fun p => F p k, contMDiff_coord hF k⟩ x •
    (EuclideanSpace.single k 1 : Whitney.Amb n)

theorem Hg_apply (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (x : M) (k : Fin n ⊕ Fin n) :
    Hg hF himm x k = ΔG (indMetric hF himm) ⟨fun p => F p k, contMDiff_coord hF k⟩ x := by
  cases k <;> simp [Hg, Pi.single_apply, Fintype.sum_sum_type]

theorem Hg_eq_meanCurv (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {x : M} (hx : x ∈ (chartAt (Whitney.E n) α).source) :
    Hg hF himm x = Whitney.meanCurv (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x) := by
  ext k
  rw [Hg_apply, laplacian_coord_eq_meanCurv hF himm α hx k]

theorem contMDiff_Hg (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ (Hg hF himm) := by
  unfold Hg
  refine contMDiff_finsetSum fun k _ => ?_
  exact (Δ_g_contMDiff (indMetric hF himm) ⟨fun p => F p k, contMDiff_coord hF k⟩).smul
    contMDiff_const

/-! ### Chart pictures -/

/-- The derivative of `F` in terms of the chart picture. -/
theorem pw_mfderiv_F (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F) (α : M) {x : M}
    (hx : x ∈ (chartAt (Whitney.E n) α).source) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v =
      fderiv ℝ (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x)
        (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) (extChartAt 𝓘(ℝ, Whitney.E n) α) x v) := by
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
  rfl

/-- Every vector of `E n` is the image under the chart of some tangent vector, and `D pic` of it is
`dF` of that vector. -/
theorem pw_fderiv_pic_range (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F) (α : M)
    {x : M} (hx : x ∈ (chartAt (Whitney.E n) α).source) (u : Whitney.E n) :
    ∃ v : TangentSpace 𝓘(ℝ, Whitney.E n) x,
      fderiv ℝ (pic F α) (extChartAt 𝓘(ℝ, Whitney.E n) α x) u =
        mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v := by
  set b := chartModelBasis (Whitney.E n) with hb
  refine ⟨∑ i, b.repr u i • chartBasisVecFiber (I := 𝓘(ℝ, Whitney.E n)) α i x, ?_⟩
  rw [map_sum]
  simp only [map_smul, mfderiv_chartBasisVecFiber hF α hx]
  conv_lhs => rw [← b.sum_repr u]
  simp only [map_sum, map_smul, hb]
  rfl

theorem isLagrangianAt_pic (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hLag : IsLagrangianImm F) (α : M) {y : Whitney.E n}
    (hy : y ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target) :
    Whitney.IsLagrangianAt (pic F α) y := by
  have hxsrc : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm y ∈
      (extChartAt 𝓘(ℝ, Whitney.E n) α).source :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).map_target hy
  have hx : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm y ∈ (chartAt (Whitney.E n) α).source := by
    rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E n))]; exact hxsrc
  have hφ : extChartAt 𝓘(ℝ, Whitney.E n) α ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y) = y :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).right_inv hy
  intro i j
  obtain ⟨v, hv⟩ := pw_fderiv_pic_range hF α hx (Whitney.e i)
  obtain ⟨w, hw⟩ := pw_fderiv_pic_range hF α hx (Whitney.e j)
  rw [hφ] at hv hw
  have h1 : Whitney.dX (pic F α) y i = _ := hv
  have h2 : Whitney.dX (pic F α) y j = _ := hw
  rw [h1, h2]
  exact hLag _ v w

/-- `H` is normal to the chart picture, in the chart frame. -/
theorem pw_meanCurv_normal (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (α : M) {y : Whitney.E n} (hy : y ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target) (k : Fin n) :
    ⟪Whitney.meanCurv (pic F α) y, Whitney.dX (pic F α) y k⟫ = 0 := by
  obtain ⟨Y, hY, hYi, hYe⟩ := br_global_pic hF himm α hy
  have h1 := congrFun (Whitney.dX_congr hYe) k
  rw [← h1, ← Whitney.meanCurv_congr hYe]
  exact Whitney.meanCurv_normal hY hYi y k

theorem pw_eq_sum_e (u : Whitney.E n) : u = ∑ i, u i • (Whitney.e i : Whitney.E n) := by
  ext j
  simp [Finset.sum_apply, Pi.single_apply]

/-- `H` is normal: `⟨H, dF v⟩ = 0`. -/
theorem inner_Hg_mfderiv (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    ⟪Hg hF himm x, mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫ = 0 := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  rw [pw_mfderiv_F hF x hx v, Hg_eq_meanCurv hF himm x hx]
  generalize (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) (extChartAt 𝓘(ℝ, Whitney.E n) x) x v
    : Whitney.E n) = u
  conv_lhs => rw [pw_eq_sum_e u]
  rw [map_sum, inner_sum]
  refine Finset.sum_eq_zero fun i _ => ?_
  rw [map_smul, inner_smul_right]
  have := pw_meanCurv_normal hF himm x hxt i
  have h2 : fderiv ℝ (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) (Whitney.e i) =
      Whitney.dX (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) i := rfl
  rw [h2, this, mul_zero]

/-- `Δ_g(½|F|²) = n + ⟨H, F⟩`. -/
theorem pw_contMDiff_half (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (fun p => ‖F p‖ ^ 2 / 2) := by
  have h : ContDiff ℝ ∞ (fun v : Whitney.Amb n => ‖v‖ ^ 2 / 2) :=
    (contDiff_norm_sq ℝ).div_const 2
  exact h.contMDiff.comp hF

theorem laplacian_half_normSq (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (x : M) :
    ΔG (indMetric hF himm) ⟨fun p => ‖F p‖ ^ 2 / 2, pw_contMDiff_half hF⟩ x =
      n + ⟪Hg hF himm x, F x⟫ := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  rw [laplacian_eq_tdiv_tgrad hF himm x hx (pw_contMDiff_half hF)]
  obtain ⟨Y, hY, hYi, hYe⟩ := br_global_pic hF himm x hxt
  have hfe : ((fun p => ‖F p‖ ^ 2 / 2) ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm)
      =ᶠ[𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) x x)] fun z => ‖Y z‖ ^ 2 / 2 :=
    hYe.symm.fun_comp fun v : Whitney.Amb n => ‖v‖ ^ 2 / 2
  rw [Whitney.tdiv_congr hYe.symm (Whitney.eventuallyEq_tgrad hYe.symm hfe),
    Whitney.lap_half_normSq hY hYi, Whitney.meanCurv_congr hYe, ← Hg_eq_meanCurv hF himm x hx]
  have hYx : Y (extChartAt 𝓘(ℝ, Whitney.E n) x x) = F x := by
    have := hYe.eq_of_nhds
    rw [this]
    change F ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm ((extChartAt 𝓘(ℝ, Whitney.E n) x) x)) = F x
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc]
  rw [hYx]
  simp

/-! ### The tangent field `V = Σ_k (JH)_k ∇F_k` -/

theorem pw_contMDiff_JHk (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (k : Fin n ⊕ Fin n) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (fun p => Whitney.J (Hg hF himm p) k) := by
  have h : ContDiff ℝ ∞ (fun v : Whitney.Amb n => Whitney.J v k) :=
    (EuclideanSpace.proj k : Whitney.Amb n →L[ℝ] ℝ).contDiff.comp
      (Whitney.J (ν := Fin n)).contDiff
  exact h.contMDiff.comp (contMDiff_Hg hF himm)

/-- The tangent field `V = Σ_k (JH)_k ∇F_k` (a smooth section). -/
def JHfield (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) :
    Cₛ^∞⟮𝓘(ℝ, Whitney.E n); Whitney.E n, (TangentSpace 𝓘(ℝ, Whitney.E n) : M → Type _)⟯ :=
  ∑ k, smoothSmul (I := 𝓘(ℝ, Whitney.E n)) (fun p => Whitney.J (Hg hF himm p) k)
    (pw_contMDiff_JHk hF himm k)
    (gradG (indMetric hF himm) ⟨fun p => F p k, contMDiff_coord hF k⟩)

theorem pw_sum_apply {ι : Type*}
    (s : Finset ι)
    (t : ι → Cₛ^∞⟮𝓘(ℝ, Whitney.E n); Whitney.E n, (TangentSpace 𝓘(ℝ, Whitney.E n) : M → Type _)⟯)
    (x : M) : (∑ i ∈ s, t i) x = ∑ i ∈ s, t i x := by
  classical
  induction s using Finset.induction_on with
  | empty => rw [Finset.sum_empty, Finset.sum_empty, ContMDiffSection.coe_zero]; rfl
  | insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha, ContMDiffSection.coe_add]
    change (t a) x + (∑ i ∈ s, t i) x = (t a) x + ∑ i ∈ s, t i x
    rw [ih]

theorem JHfield_apply (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (x : M) :
    JHfield hF himm x = ∑ k, Whitney.J (Hg hF himm x) k •
      gradFun (indMetric hF himm) (fun p => F p k) x := by
  unfold JHfield
  rw [pw_sum_apply]
  rfl

/-- `tgrad` of a coordinate is the projection of the coordinate vector. -/
theorem pw_tgrad_coord {X : Whitney.E n → Whitney.Amb n} {y : Whitney.E n}
    (hX : DifferentiableAt ℝ X y) (k : Fin n ⊕ Fin n) :
    Whitney.tgrad X (fun z => X z k) y =
      Whitney.proj X y (EuclideanSpace.single k 1 : Whitney.Amb n) := by
  have hpd : ∀ i, Whitney.pd (fun z => X z k) i y =
      ⟪(EuclideanSpace.single k 1 : Whitney.Amb n), Whitney.dX X y i⟫ := fun i => by
    rw [Whitney.pd, Whitney.vw_fderiv_coord hX, EuclideanSpace.inner_single_left]
    simp [Whitney.dX]
  simp only [Whitney.tgrad, Whitney.proj, hpd]

/-- `proj` as a linear map. -/
def pw_projL (X : Whitney.E n → Whitney.Amb n) (y : Whitney.E n) :
    Whitney.Amb n →ₗ[ℝ] Whitney.Amb n where
  toFun := Whitney.proj X y
  map_add' := Whitney.proj_add
  map_smul' c v := by simpa using Whitney.proj_smul c v

theorem pw_eq_sum_single (u : Whitney.Amb n) :
    u = ∑ k, u k • (EuclideanSpace.single k 1 : Whitney.Amb n) := by
  ext j
  cases j <;> simp [Pi.single_apply, Fintype.sum_sum_type]

/-- `JH` is tangent to a Lagrangian chart picture. -/
theorem pw_proj_JH (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (α : M) {y : Whitney.E n}
    (hy : y ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target) :
    Whitney.proj (pic F α) y (Whitney.J (Whitney.meanCurv (pic F α) y)) =
      Whitney.J (Whitney.meanCurv (pic F α) y) := by
  have hproj : Whitney.proj (pic F α) y (Whitney.meanCurv (pic F α) y) = 0 := by
    unfold Whitney.proj
    refine Finset.sum_eq_zero fun i _ => Finset.sum_eq_zero fun j _ => ?_
    rw [pw_meanCurv_normal hF himm α hy i, mul_zero, zero_smul]
  have h := Whitney.J_proj_J (isImmersionAt_pic hF himm α hy) (isLagrangianAt_pic hF hLag α hy)
    (Whitney.meanCurv (pic F α) y)
  rw [Whitney.perp, hproj, sub_zero] at h
  have h2 := congrArg (Whitney.J (ν := Fin n)) h
  rw [Whitney.J_J, map_neg] at h2
  exact neg_injective h2

/-- `dF(V) = JH`. -/
theorem mfderiv_JHfield (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (x : M) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x (JHfield hF himm x) =
      Whitney.J (Hg hF himm x) := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hpic : DifferentiableAt ℝ (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) :=
    ((contDiffOn_pic hF x).contDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x).mem_nhds hxt)).differentiableAt
      (by simp)
  have hH := Hg_eq_meanCurv hF himm x hx
  rw [JHfield_apply, map_sum]
  have hterm : ∀ k : Fin n ⊕ Fin n,
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x
        (Whitney.J (Hg hF himm x) k • gradFun (indMetric hF himm) (fun p => F p k) x) =
      Whitney.J (Hg hF himm x) k •
        Whitney.proj (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x)
          (EuclideanSpace.single k 1 : Whitney.Amb n) := by
    intro k
    rw [map_smul, mfderiv_gradFun hF himm x hx (contMDiff_coord hF k)]
    exact congrArg _ (pw_tgrad_coord hpic k)
  have hsum : ∑ k, Whitney.J (Hg hF himm x) k •
        Whitney.proj (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x)
          (EuclideanSpace.single k 1 : Whitney.Amb n) =
      pw_projL (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x)
        (∑ k, Whitney.J (Hg hF himm x) k • (EuclideanSpace.single k 1 : Whitney.Amb n)) := by
    rw [map_sum]
    exact Finset.sum_congr rfl fun k _ => by rw [map_smul]; rfl
  have key : (∑ k, Whitney.J (Hg hF himm x) k •
        Whitney.proj (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x)
          (EuclideanSpace.single k 1 : Whitney.Amb n) : Whitney.Amb n) =
      Whitney.J (Hg hF himm x) := by
    rw [hsum, ← pw_eq_sum_single (Whitney.J (Hg hF himm x))]
    change Whitney.proj (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) (Whitney.J (Hg hF himm x)) = _
    rw [hH]
    exact pw_proj_JH hF himm hLag x hxt
  exact (Finset.sum_congr rfl fun k _ => hterm k).trans key

/-- On the target, `J ∘ meanCurv` of the chart picture is `Σ_j a_j D_{b_j}(pic)` with `a_j` the chart
coefficients of `V`. -/
theorem pw_JH_chart (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (α : M) {z : Whitney.E n}
    (hz : z ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target) :
    Whitney.J (Whitney.meanCurv (pic F α) z) =
      ∑ j, chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) α (JHfield hF himm) j z •
        fderiv ℝ (pic F α) z (chartModelBasis (Whitney.E n) j) := by
  have hw : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm z ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).map_target hz
  have hwc : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm z ∈ (chartAt (Whitney.E n) α).source := by
    rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E n))]; exact hw
  have hφ : extChartAt 𝓘(ℝ, Whitney.E n) α ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm z) = z :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).right_inv hz
  have hbase : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm z ∈
      (trivializationAt (Whitney.E n) (TangentSpace 𝓘(ℝ, Whitney.E n)) α).baseSet := by
    rw [trivializationAt_baseSet_eq_chartAt_source]; exact hwc
  have h1 := mfderiv_JHfield hF himm hLag ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm z)
  have h2 : Hg hF himm ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm z) =
      Whitney.meanCurv (pic F α) z := by
    rw [Hg_eq_meanCurv hF himm α hwc, hφ]
  rw [← h2, ← h1]
  have h3 := chartCoeff_recompose (I := 𝓘(ℝ, Whitney.E n)) α (JHfield hF himm) hbase
  rw [h3, map_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [map_smul, mfderiv_chartBasisVecFiber hF α hwc j, hφ]
  rfl

/-- `div V = div(JH)`, computed in the chart at `x`. -/
theorem divergence_JHfield (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (x : M) :
    divergenceG (indMetric hF himm) (JHfield hF himm) x =
      Whitney.flowPot (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) := by
  classical
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hopen := isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x
  refine (voss_weyl_divergence_formula (indMetric hF himm) x (JHfield hF himm) hx).trans ?_
  rw [localDivergence_def]
  obtain ⟨Y, hY, hYi, hYe⟩ := br_global_pic hF himm x hxt
  have hex : ∀ j, ∃ a : Whitney.E n → ℝ, ContDiff ℝ ∞ a ∧
      a =ᶠ[𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) x x)]
        chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) x (JHfield hF himm) j :=
    fun j => br_exists_contDiff_eventuallyEq hopen hxt
      (chartCoeffOnE_contDiffOn (I := 𝓘(ℝ, Whitney.E n)) x _ j)
  choose a ha haeq using hex
  have hN : ∀ᶠ z in 𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) x x),
      z ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).target ∧ Y =ᶠ[𝓝 z] pic F x ∧
        ∀ j, a j z = chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) x (JHfield hF himm) j z := by
    filter_upwards [hopen.mem_nhds hxt, hYe.eventuallyEq_nhds,
      Filter.eventually_all.2 fun j => haeq j] with z h1 h2 h3
    exact ⟨h1, h2, h3⟩
  have hV : (fun z => Whitney.J (Whitney.meanCurv (pic F x) z))
      =ᶠ[𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) x x)]
      fun z => ∑ j, a j z • fderiv ℝ Y z (chartModelBasis (Whitney.E n) j) := by
    filter_upwards [hN] with z hz
    obtain ⟨h1, h2, h3⟩ := hz
    rw [pw_JH_chart hF himm hLag x h1]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [h3 j, h2.fderiv_eq]
  have hdiv := Whitney.tdiv_eq_vossWeyl hY hYi (chartModelBasis (Whitney.E n)) ha
    (extChartAt 𝓘(ℝ, Whitney.E n) x x)
  unfold Whitney.flowPot
  rw [Whitney.tdiv_congr hYe.symm hV, hdiv, div_eq_inv_mul, chartDensity_indMetric hF himm x hx]
  have hgy : Whitney.gramB (chartModelBasis (Whitney.E n)) Y (extChartAt 𝓘(ℝ, Whitney.E n) x x) =
      Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) := by
    unfold Whitney.gramB; rw [hYe.fderiv_eq]
  rw [hgy]
  congr 1
  refine Finset.sum_congr rfl fun j _ => ?_
  have hE : (fun z => chartCoeffOnE (I := 𝓘(ℝ, Whitney.E n)) x (JHfield hF himm) j z *
          chartDensityOnE (I := 𝓘(ℝ, Whitney.E n)) (indMetric hF himm) x z)
      =ᶠ[𝓝 (extChartAt 𝓘(ℝ, Whitney.E n) x x)]
      fun z => Real.sqrt (Whitney.gramB (chartModelBasis (Whitney.E n)) Y z).det * a j z := by
    filter_upwards [hN] with z hz
    obtain ⟨h1, h2, h3⟩ := hz
    have hgz : Whitney.gramB (chartModelBasis (Whitney.E n)) Y z =
        Whitney.gramB (chartModelBasis (Whitney.E n)) (pic F x) z := by
      unfold Whitney.gramB; rw [h2.fderiv_eq]
    rw [← h3 j, br_dens_eq hF himm x h1, hgz, mul_comm]
  unfold partialDeriv
  rw [hE.fderiv_eq]

/-- info: 'WhitneyGlobal.Hg_eq_meanCurv' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Hg_eq_meanCurv

/-- info: 'WhitneyGlobal.contMDiff_Hg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms contMDiff_Hg

/-- info: 'WhitneyGlobal.isLagrangianAt_pic' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms isLagrangianAt_pic

/-- info: 'WhitneyGlobal.laplacian_half_normSq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms laplacian_half_normSq

/-- info: 'WhitneyGlobal.inner_Hg_mfderiv' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms inner_Hg_mfderiv

/-- info: 'WhitneyGlobal.mfderiv_JHfield' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms mfderiv_JHfield

/-- info: 'WhitneyGlobal.divergence_JHfield' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms divergence_JHfield

end WhitneyGlobal
