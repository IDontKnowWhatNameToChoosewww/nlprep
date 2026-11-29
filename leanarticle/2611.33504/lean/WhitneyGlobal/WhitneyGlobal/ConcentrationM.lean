import WhitneyGlobal.CrossTerm
import Whitney.Concentration
import DifferentialGeometry.Analysis.Integration.Measure.LocalRestriction
import DifferentialGeometry.Analysis.Integration.Measure.Family.Decomposition
import Mathlib.MeasureTheory.Measure.Haar.OfBasis
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# Concentration on the manifold (Chen–Warren, Proposition 1(ii), step 4)

For a closed Lagrangian immersion `F : M² → ℂ²` with height `φ`, `ζ = ½|F|² + iφ`, `ρ = |ζ|²`,
`concM ε = ε²|∇ρ|²_g/(2ρ(ρ+ε²)²)` (`g` the induced metric). We show `∫_M concM ε → 4π k`, `k` the
number of zeros of `ζ` (`tendsto_integral_concM`).

* `cm_integral_modelHaar`: the library's chart Haar measure (`modelHaar`, for the Borel structure of
  `E 2`) is `c⁻¹` times Lebesgue measure; `cm_sqrt_det_gramB`: `√det gramB = c √det metric`;
* `cm_pointwise`, `cm_chart_integral`: in the chart at `p`, `∫_{φ_p⁻¹(B̄)} concM = ∫_{B̄} concDens`;
* `cm_concM_le`: globally `concM ε ≤ 2ε²|F|²/(ρ+ε²)²` (from `|∇ρ|² ≤ 4ρ|F|²`), so `concM ε` is bounded
  and integrable for `ε > 0`, and is `O(ε²)` away from the zeros;
* `tendsto_integral_concM_two`: pieces at the finitely many zeros plus the remainder.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open Filter MeasureTheory
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Integral.DivergenceTheorem
  DifferentialGeometry.Integral.Measure

noncomputable section

namespace WhitneyGlobal

/-! ### Transport of the model Haar measure to Lebesgue measure -/

section Transport

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

theorem cm_measurableSpace_eq (m : MeasurableSpace E) (hm : @BorelSpace E _ m) : m = borel E :=
  hm.measurable_eq

/-- The identity as a measurable equivalence from the Borel structure to any Borel structure. -/
def cm_meq (m : MeasurableSpace E) (hm : @BorelSpace E _ m) : @MeasurableEquiv E E (borel E) m :=
  @MeasurableEquiv.mk E E (borel E) m (Equiv.refl E)
    (by obtain rfl := cm_measurableSpace_eq m hm; exact measurable_id)
    (by obtain rfl := cm_measurableSpace_eq m hm; exact measurable_id)

theorem cm_map_addHaar {κ : Type*} [Fintype κ] (m : MeasurableSpace E) (hm : @BorelSpace E _ m)
    (b : Module.Basis κ ℝ E) :
    @Measure.map E E (borel E) m id
      (@Module.Basis.addHaar κ E _ _ _ (borel E) (@BorelSpace.mk E _ (borel E) rfl) b) =
        @Module.Basis.addHaar κ E _ _ _ m hm b := by
  obtain rfl := cm_measurableSpace_eq m hm
  exact Measure.map_id

end Transport

/-! ### The model basis and the density in standard coordinates -/

section Density

/-- Reindexing of the model basis by `Fin 2`. -/
def cm_σ : Fin (Module.finrank ℝ (Whitney.E 2)) ≃ Fin 2 :=
  finCongr (finrank_euclideanSpace_fin (𝕜 := ℝ) (n := 2))

/-- The model basis indexed by `Fin 2`. -/
def cm_b : Module.Basis (Fin 2) ℝ (Whitney.E 2) :=
  (chartModelBasis (Whitney.E 2)).reindex cm_σ

/-- `|det|` of the change of basis from the standard basis to the model basis. -/
def cm_c : ℝ := |(Whitney.vw_P cm_b).det|

theorem cm_det_P_ne : (Whitney.vw_P cm_b).det ≠ 0 := by
  have h := congrArg Matrix.det (Whitney.vw_P_mul_Q cm_b)
  rw [Matrix.det_mul, Matrix.det_one] at h
  exact left_ne_zero_of_mul_eq_one h

theorem cm_c_pos : 0 < cm_c := abs_pos.2 cm_det_P_ne

theorem cm_det_gramB (X : Whitney.E 2 → Whitney.Amb 2) (y : Whitney.E 2) :
    (Whitney.gramB (chartModelBasis (Whitney.E 2)) X y).det = cm_c ^ 2 * (Whitney.metric X y).det := by
  have h1 : Whitney.gramB cm_b X y =
      (Whitney.gramB (chartModelBasis (Whitney.E 2)) X y).submatrix cm_σ.symm cm_σ.symm := by
    ext i j
    simp [Whitney.gramB, cm_b]
  have h2 := Matrix.det_submatrix_equiv_self cm_σ.symm
    (Whitney.gramB (chartModelBasis (Whitney.E 2)) X y)
  rw [← h1, Whitney.vw_gramB_eq, Matrix.det_mul, Matrix.det_mul, Matrix.det_transpose] at h2
  rw [← h2, cm_c, sq_abs]
  ring

theorem cm_sqrt_det_gramB (X : Whitney.E 2 → Whitney.Amb 2) (y : Whitney.E 2) :
    Real.sqrt (Whitney.gramB (chartModelBasis (Whitney.E 2)) X y).det =
      cm_c * Real.sqrt (Whitney.metric X y).det := by
  rw [cm_det_gramB, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq cm_c_pos.le]

theorem cm_haar_eq : (chartModelBasis (Whitney.E 2)).addHaar =
    ENNReal.ofReal cm_c⁻¹ • (volume : Measure (Whitney.E 2)) := by
  rw [← Module.Basis.addHaar_reindex (chartModelBasis (Whitney.E 2)) cm_σ]
  change cm_b.addHaar = _
  have : (ENNReal.ofReal cm_c⁻¹ • (volume : Measure (Whitney.E 2))).IsAddHaarMeasure :=
    Measure.IsAddHaarMeasure.smul _ (by simpa using cm_c_pos) ENNReal.ofReal_ne_top
  rw [Module.Basis.addHaar_eq_iff]
  have h := Measure.addHaar_parallelepiped (Whitney.vw_std (Fin 2)) cm_b
  have hv : (Whitney.vw_std (Fin 2)).addHaar = (volume : Measure (Whitney.E 2)) :=
    (EuclideanSpace.basisFun (Fin 2) ℝ).addHaar_eq_volume
  have hd : (Whitney.vw_std (Fin 2)).det cm_b = (Whitney.vw_P cm_b).det := by
    rw [Module.Basis.det_apply]
    congr 1
  rw [hv, hd] at h
  rw [Module.Basis.coe_parallelepiped, Measure.smul_apply, h, smul_eq_mul, ← ENNReal.ofReal_mul (by simpa using cm_c_pos.le)]
  rw [show |(Whitney.vw_P cm_b).det| = cm_c from rfl, inv_mul_cancel₀ cm_c_pos.ne',
    ENNReal.ofReal_one]

theorem cm_integral_modelHaar (h : Whitney.E 2 → ℝ) :
    ∫ y, h y ∂(modelHaar (E := Whitney.E 2)) =
      cm_c⁻¹ * ∫ y, h y ∂(volume : Measure (Whitney.E 2)) := by
  have hmap := cm_map_addHaar (E := Whitney.E 2) (by infer_instance) (by infer_instance)
    (chartModelBasis (Whitney.E 2))
  have e1 : ∫ y, h y ∂(@Measure.map (Whitney.E 2) (Whitney.E 2) (borel _) (by infer_instance)
      (cm_meq (E := Whitney.E 2) (by infer_instance) (by infer_instance))
      (modelHaar (E := Whitney.E 2))) = ∫ y, h y ∂(modelHaar (E := Whitney.E 2)) :=
    integral_map_equiv _ h
  rw [cm_haar_eq] at hmap
  have e2 : ∫ y, h y ∂(modelHaar (E := Whitney.E 2)) =
      ∫ y, h y ∂(ENNReal.ofReal cm_c⁻¹ • (volume : Measure (Whitney.E 2))) := by
    rw [← hmap]
    exact e1.symm
  rw [e2, integral_smul_measure, ENNReal.toReal_ofReal (inv_nonneg.2 cm_c_pos.le), smul_eq_mul]

end Density

/-! ### The concentrating density on `M` -/

section Def

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n}

/-- The concentrating density `ε²|∇ρ|²_g/(2ρ(ρ+ε²)²)` on `M`, `ρ = |ζ|²`, `g` the induced metric. -/
noncomputable def concM (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (φ : M → ℝ) (ε : ℝ) (x : M) : ℝ :=
  ε ^ 2 * (indMetric hF himm).inner x (gradFun (indMetric hF himm) (zRho F φ) x)
      (gradFun (indMetric hF himm) (zRho F φ) x) /
    (2 * zRho F φ x * (zRho F φ x + ε ^ 2) ^ 2)

end Def

section Setting

open Bundle

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E 2) M]
  [IsManifold 𝓘(ℝ, Whitney.E 2) ∞ M] [T2Space M] {F : M → Whitney.Amb 2} {φ : M → ℝ}

local instance cm_measurableSpace : MeasurableSpace M := borel M
local instance cm_borelSpace : BorelSpace M := ⟨rfl⟩

theorem cm_zRho_nonneg (x : M) : 0 ≤ zRho F φ x := by unfold zRho zRe; positivity

theorem cm_N_nonneg (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E 2) x) : 0 ≤ (indMetric hF himm).inner x v v := by
  rw [zl_ind_inner hF himm]; positivity

theorem cm_concM_nonneg (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (ε : ℝ) (x : M) : 0 ≤ concM hF himm φ ε x := by
  unfold concM
  have h1 := cm_N_nonneg hF himm x (gradFun (indMetric hF himm) (zRho F φ) x)
  have h2 := cm_zRho_nonneg (F := F) (φ := φ) x
  positivity

/-- `|∇ρ|² ≤ 4ρ|F|²`. -/
theorem cm_N_le (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E 2) x),
      mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x v⟫) (x : M) :
    (indMetric hF himm).inner x (gradFun (indMetric hF himm) (zRho F φ) x)
        (gradFun (indMetric hF himm) (zRho F φ) x) ≤ 4 * zRho F φ x * ‖F x‖ ^ 2 := by
  rw [zl_ind_inner hF himm, zl_dF_grad_rho hF himm hLag hφ hdφ x]
  have hAB := ct_AB hF himm hLag hφ hdφ x
  set A := zl_dF F x (gradFun (indMetric hF himm) (zRe F) x) with hA
  set B := zl_dF F x (gradFun (indMetric hF himm) φ x) with hB
  have h1 : ‖‖F x‖ ^ 2 • A + (2 * φ x) • B‖ ≤ ‖F x‖ ^ 2 * ‖A‖ + |2 * φ x| * ‖B‖ := by
    refine (norm_add_le _ _).trans ?_
    rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg (by positivity :
      0 ≤ ‖F x‖ ^ 2)]
  have h0 : 0 ≤ ‖‖F x‖ ^ 2 • A + (2 * φ x) • B‖ := norm_nonneg _
  have hy : |2 * φ x| ^ 2 = 4 * φ x ^ 2 := by rw [sq_abs]; ring
  have hρ : zRho F φ x = ‖F x‖ ^ 4 / 4 + φ x ^ 2 := by unfold zRho zRe; ring
  have h2 : ‖‖F x‖ ^ 2 • A + (2 * φ x) • B‖ ^ 2 ≤
      (‖F x‖ ^ 2 * ‖A‖ + |2 * φ x| * ‖B‖) ^ 2 := pow_le_pow_left₀ h0 h1 2
  have h3 : (‖F x‖ ^ 2 * ‖A‖ + |2 * φ x| * ‖B‖) ^ 2 ≤
      ((‖F x‖ ^ 2) ^ 2 + |2 * φ x| ^ 2) * (‖A‖ ^ 2 + ‖B‖ ^ 2) := by
    nlinarith [sq_nonneg (‖F x‖ ^ 2 * ‖B‖ - |2 * φ x| * ‖A‖)]
  rw [hAB, hy] at h3
  refine h2.trans (h3.trans (le_of_eq ?_))
  rw [hρ]; ring

/-- `concM ε ≤ 2ε²|F|²/(ρ+ε²)²`. -/
theorem cm_concM_le (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E 2) x),
      mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x v⟫)
    {ε : ℝ} (hε : 0 < ε) (x : M) :
    concM hF himm φ ε x ≤ 2 * ε ^ 2 * ‖F x‖ ^ 2 / (zRho F φ x + ε ^ 2) ^ 2 := by
  have hρ0 := cm_zRho_nonneg (F := F) (φ := φ) x
  have hpos : 0 < (zRho F φ x + ε ^ 2) ^ 2 := by positivity
  by_cases hρ : zRho F φ x = 0
  · unfold concM
    rw [hρ]; simp only [mul_zero, zero_mul, div_zero]
    positivity
  · have hρp : 0 < zRho F φ x := lt_of_le_of_ne hρ0 (Ne.symm hρ)
    unfold concM
    rw [div_le_div_iff₀ (by positivity) hpos]
    have hN := cm_N_le hF himm hLag hφ hdφ x
    have hk : 0 ≤ ε ^ 2 * (zRho F φ x + ε ^ 2) ^ 2 := by positivity
    nlinarith [mul_le_mul_of_nonneg_left hN hk]

theorem cm_contMDiff_N (g : SmoothRiemannianMetric 𝓘(ℝ, Whitney.E 2) M) {f : M → ℝ}
    (hf : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ f) :
    ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ (fun x => g.inner x (gradFun g f x) (gradFun g f x)) := by
  have hgr := gradFun_contMDiff_total (I := 𝓘(ℝ, Whitney.E 2)) g hf
  have ht : ContMDiff 𝓘(ℝ, Whitney.E 2) (𝓘(ℝ, Whitney.E 2).prod 𝓘(ℝ)) ∞
      (fun x ↦ TotalSpace.mk' ℝ (E := fun _ : M ↦ ℝ) x
        (g.inner x (gradFun g f x) (gradFun g f x))) :=
    ContMDiff.clm_bundle_apply₂ (E₁ := TangentSpace 𝓘(ℝ, Whitney.E 2))
      (E₂ := TangentSpace 𝓘(ℝ, Whitney.E 2)) (E₃ := fun _ : M ↦ ℝ) (b := id)
      (ψ := fun x ↦ g.inner x) (v := fun x ↦ gradFun g f x) (w := fun x ↦ gradFun g f x)
      g.contMDiff hgr hgr
  intro x
  exact (contMDiffAt_totalSpace.mp (ht x)).2

theorem cm_measurable_concM (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ) (ε : ℝ) :
    Measurable (concM hF himm φ ε) := by
  have hρ := (contMDiff_zRho hF hφ).continuous.measurable
  have hN := (cm_contMDiff_N (indMetric hF himm) (contMDiff_zRho hF hφ)).continuous.measurable
  unfold concM
  exact (measurable_const.mul hN).div (((measurable_const.mul hρ).mul
    ((hρ.add measurable_const).pow_const 2)))

end Setting

/-! ### The chart integral -/

section Chart

open Bundle

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E 2) M]
  [IsManifold 𝓘(ℝ, Whitney.E 2) ∞ M] [T2Space M] {F : M → Whitney.Amb 2} {φ : M → ℝ}

local instance cm_measurableSpace' : MeasurableSpace M := borel M
local instance cm_borelSpace' : BorelSpace M := ⟨rfl⟩

/-- In the chart at `p`: `concM · chartDensity = c · concDens` (the `√det` of the model basis
is `c` times the `√det` of the standard one). -/
theorem cm_pointwise (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ) (p : M) {y : Whitney.E 2}
    (hy : y ∈ (extChartAt 𝓘(ℝ, Whitney.E 2) p).target) (ε : ℝ) :
    concM hF himm φ ε ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) *
        chartDensity (indMetric hF himm) p ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) =
      cm_c * Whitney.concDens (pic F p) (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm) ε y := by
  have hxsrc := (extChartAt 𝓘(ℝ, Whitney.E 2) p).map_target hy
  have hx : (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y ∈ (chartAt (Whitney.E 2) p).source := by
    rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E 2))]; exact hxsrc
  have hφy : extChartAt 𝓘(ℝ, Whitney.E 2) p ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) = y :=
    (extChartAt 𝓘(ℝ, Whitney.E 2) p).right_inv hy
  have hgrad := mfderiv_gradFun hF himm p hx (contMDiff_zRho hF hφ)
  rw [hφy] at hgrad
  have hN : (indMetric hF himm).inner ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y)
      (gradFun (indMetric hF himm) (zRho F φ) ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y))
      (gradFun (indMetric hF himm) (zRho F φ) ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y)) =
      ‖Whitney.tgrad (pic F p) (Whitney.ab_rho (pic F p)
        (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm)) y‖ ^ 2 := by
    rw [zl_ind_inner hF himm]
    unfold zl_dF
    rw [hgrad]
    rfl
  have hd := chartDensity_indMetric hF himm p hx
  rw [hφy, cm_sqrt_det_gramB] at hd
  have hρ : zRho F φ ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) =
      Whitney.ab_rho (pic F p) (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm) y := rfl
  unfold concM Whitney.concDens
  rw [hN, hρ, hd]
  ring

/-- **The chart integral.** For a closed ball inside the chart target, the integral of `concM` over
the image of the ball under the chart inverse is the Lebesgue integral of `concDens` over the ball. -/
theorem cm_chart_integral [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ) (p : M) {δ : ℝ}
    (hδ : Metric.closedBall (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ ⊆
      (extChartAt 𝓘(ℝ, Whitney.E 2) p).target) (ε : ℝ) :
    ∫ x in (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm '' Metric.closedBall
        (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ, concM hF himm φ ε x
      ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E 2)) (M := M) (indMetric hF himm)) =
    ∫ y in Metric.closedBall (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ,
      Whitney.concDens (pic F p) (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm) ε y := by
  set B := Metric.closedBall (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ with hB
  set K := (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm '' B with hKdef
  set T := (extChartAt 𝓘(ℝ, Whitney.E 2) p).target with hT
  set f := concM hF himm φ ε with hf
  have hBmeas : MeasurableSet B := Metric.isClosed_closedBall.measurableSet
  have hK : IsCompact K :=
    (isCompact_closedBall _ _).image_of_continuousOn
      ((continuousOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E 2)) p).mono hδ)
  have hKsrc : K ⊆ (chartAt (Whitney.E 2) p).source := by
    rintro _ ⟨y, hy, rfl⟩
    rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E 2))]
    exact (extChartAt 𝓘(ℝ, Whitney.E 2) p).map_target (hδ hy)
  have hKmeas : MeasurableSet K := hK.isClosed.measurableSet
  have hrestr := riemannianVolumeMeasure_restrict_eq_chartLocalMeasure_restrict
    (I := 𝓘(ℝ, Whitney.E 2)) (indMetric hF himm) p hK hKsrc
  have hfm : Measurable f := cm_measurable_concM hF himm hφ ε
  have hind : ∀ y ∈ T, K.indicator f ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) =
      B.indicator (fun y => f ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y)) y := by
    intro y hy
    by_cases hyB : y ∈ B
    · rw [Set.indicator_of_mem hyB, Set.indicator_of_mem (Set.mem_image_of_mem _ hyB)]
    · rw [Set.indicator_of_notMem hyB, Set.indicator_of_notMem]
      rintro ⟨y', hy', hyy⟩
      exact hyB (by
        have := (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm.injOn (hδ hy') hy hyy
        rwa [← this])
  have hzero : ∀ y ∉ T, B.indicator (fun y => chartDensity (indMetric hF himm) p
      ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) *
        f ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y)) y = 0 := fun y hy =>
    Set.indicator_of_notMem (fun hyB => hy (hδ hyB)) _
  calc ∫ x in K, f x ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E 2)) (M := M)
        (indMetric hF himm))
      = ∫ x in K, f x ∂(chartLocalMeasure (I := 𝓘(ℝ, Whitney.E 2)) (indMetric hF himm) p) := by
        rw [hrestr]
    _ = ∫ x, K.indicator f x ∂(chartLocalMeasure (I := 𝓘(ℝ, Whitney.E 2)) (indMetric hF himm) p) :=
        (integral_indicator hKmeas).symm
    _ = ∫ y in T, chartDensity (indMetric hF himm) p ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) *
          K.indicator f ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) ∂(modelHaar (E := Whitney.E 2)) :=
        integral_chartLocalMeasure (indMetric hF himm) p _ (hfm.indicator hKmeas)
    _ = ∫ y in T, B.indicator (fun y => chartDensity (indMetric hF himm) p
          ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) *
            f ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y)) y ∂(modelHaar (E := Whitney.E 2)) := by
        refine setIntegral_congr_fun (measurableSet_extChartAt_target (I := 𝓘(ℝ, Whitney.E 2)) p)
          (fun y hy => ?_)
        rw [hind y hy]
        by_cases hyB : y ∈ B
        · simp [Set.indicator_of_mem hyB]
        · simp [Set.indicator_of_notMem hyB]
    _ = ∫ y, B.indicator (fun y => chartDensity (indMetric hF himm) p
          ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) *
            f ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y)) y ∂(modelHaar (E := Whitney.E 2)) :=
        setIntegral_eq_integral_of_forall_compl_eq_zero hzero
    _ = cm_c⁻¹ * ∫ y, B.indicator (fun y => chartDensity (indMetric hF himm) p
          ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) *
            f ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y)) y ∂(volume : Measure (Whitney.E 2)) :=
        cm_integral_modelHaar _
    _ = cm_c⁻¹ * ∫ y in B, chartDensity (indMetric hF himm) p
          ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) *
            f ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm y) ∂(volume : Measure (Whitney.E 2)) := by
        rw [integral_indicator hBmeas]
    _ = cm_c⁻¹ * ∫ y in B, cm_c * Whitney.concDens (pic F p)
          (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm) ε y := by
        congr 1
        refine setIntegral_congr_fun hBmeas (fun y hy => ?_)
        rw [mul_comm]
        exact cm_pointwise hF himm hφ p (hδ hy) ε
    _ = ∫ y in B, Whitney.concDens (pic F p) (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm) ε y := by
        rw [integral_const_mul, ← mul_assoc, inv_mul_cancel₀ cm_c_pos.ne', one_mul]

end Chart

/-! ### Neighbourhoods of the zeros -/

section Nbhd

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E 2) M]
  [IsManifold 𝓘(ℝ, Whitney.E 2) ∞ M] [T2Space M] {F : M → Whitney.Amb 2} {φ : M → ℝ}

/-- The image of the closed ball of radius `δ` about `φ_p p` under the chart inverse. -/
def cmK (p : M) (δ : ℝ) : Set M :=
  (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm '' Metric.closedBall (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ

theorem cm_mem_cmK (p : M) {δ : ℝ} (hδ : 0 ≤ δ) : p ∈ cmK p δ :=
  ⟨extChartAt 𝓘(ℝ, Whitney.E 2) p p, Metric.mem_closedBall_self hδ,
    (extChartAt 𝓘(ℝ, Whitney.E 2) p).left_inv (mem_extChartAt_source p)⟩

theorem cm_cmK_mem_nhds (p : M) {δ : ℝ} (hδ : 0 < δ) : cmK p δ ∈ 𝓝 p := by
  have h1 : (chartAt (Whitney.E 2) p).source ∩ (extChartAt 𝓘(ℝ, Whitney.E 2) p) ⁻¹'
      Metric.ball (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ ∈ 𝓝 p :=
    Filter.inter_mem (chart_source_mem_nhds _ p)
      ((continuousAt_extChartAt (I := 𝓘(ℝ, Whitney.E 2)) p).preimage_mem_nhds
        (Metric.ball_mem_nhds _ hδ))
  refine Filter.mem_of_superset h1 ?_
  rintro x ⟨hx, hxb⟩
  have hxs : x ∈ (extChartAt 𝓘(ℝ, Whitney.E 2) p).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  exact ⟨extChartAt 𝓘(ℝ, Whitney.E 2) p x, Metric.ball_subset_closedBall hxb,
    (extChartAt 𝓘(ℝ, Whitney.E 2) p).left_inv hxs⟩

theorem cm_cmK_small (p : M) {W : Set M} (hW : W ∈ 𝓝 p) :
    ∀ᶠ δ in 𝓝[>] (0 : ℝ), cmK p δ ⊆ W := by
  have hc := continuousAt_extChartAt_symm (I := 𝓘(ℝ, Whitney.E 2)) p
  have hW' : (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm ⁻¹' W ∈ 𝓝 (extChartAt 𝓘(ℝ, Whitney.E 2) p p) :=
    hc.preimage_mem_nhds (by
      rw [(extChartAt 𝓘(ℝ, Whitney.E 2) p).left_inv (mem_extChartAt_source p)]; exact hW)
  obtain ⟨r, hr, hrW⟩ := Metric.mem_nhds_iff.1 hW'
  filter_upwards [Ioo_mem_nhdsGT hr] with δ hδ
  rintro _ ⟨y, hy, rfl⟩
  exact hrW (Metric.closedBall_subset_ball hδ.2 hy)

theorem cm_closedBall_subset_target (p : M) :
    ∀ᶠ δ in 𝓝[>] (0 : ℝ), Metric.closedBall (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ ⊆
      (extChartAt 𝓘(ℝ, Whitney.E 2) p).target := by
  obtain ⟨r, hr, hrT⟩ := Metric.isOpen_iff.1
    (isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E 2)) p) _
    ((extChartAt 𝓘(ℝ, Whitney.E 2) p).map_source (mem_extChartAt_source p))
  filter_upwards [Ioo_mem_nhdsGT hr] with δ hδ
  exact (Metric.closedBall_subset_ball hδ.2).trans hrT

theorem cm_cmK_disjoint {p q : M} (hpq : p ≠ q) :
    ∀ᶠ δ in 𝓝[>] (0 : ℝ), Disjoint (cmK p δ) (cmK q δ) := by
  obtain ⟨U, V, hU, hV, hpU, hqV, hUV⟩ := t2_separation hpq
  filter_upwards [cm_cmK_small p (hU.mem_nhds hpU), cm_cmK_small q (hV.mem_nhds hqV)]
    with δ h1 h2
  exact hUV.mono h1 h2

theorem cm_isCompact_cmK (p : M) {δ : ℝ}
    (hδ : Metric.closedBall (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ ⊆
      (extChartAt 𝓘(ℝ, Whitney.E 2) p).target) : IsCompact (cmK p δ) :=
  (isCompact_closedBall _ _).image_of_continuousOn
    ((continuousOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E 2)) p).mono hδ)

end Nbhd

/-! ### Local limits, the region away from the zeros -/

section Local

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E 2) M]
  [IsManifold 𝓘(ℝ, Whitney.E 2) ∞ M] [T2Space M] {F : M → Whitney.Amb 2} {φ : M → ℝ}

theorem cm_zero_facts {p : M} (hp : zRho F φ p = 0) : F p = 0 ∧ φ p = 0 := by
  have hz0 : zRe F p = 0 := by
    have : zRe F p ^ 2 = 0 := by
      unfold zRho at hp; nlinarith [sq_nonneg (zRe F p), sq_nonneg (φ p)]
    exact pow_eq_zero_iff (two_ne_zero) |>.1 this
  have hφp : φ p = 0 := by
    have : φ p ^ 2 = 0 := by
      unfold zRho at hp; nlinarith [sq_nonneg (zRe F p), sq_nonneg (φ p)]
    exact pow_eq_zero_iff (two_ne_zero) |>.1 this
  have hFp : F p = 0 := by
    have : ‖F p‖ ^ 2 = 0 := by unfold zRe at hz0; linarith
    exact norm_eq_zero.1 (pow_eq_zero_iff (two_ne_zero) |>.1 this)
  exact ⟨hFp, hφp⟩

/-- At a zero `p`, the local concentration limit in the chart at `p`. -/
theorem cm_local_limit (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E 2) x),
      mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x v⟫)
    {p : M} (hp : zRho F φ p = 0) :
    ∃ δ₀ > 0, ∀ δ, 0 < δ → δ ≤ δ₀ →
      Tendsto (fun ε : ℝ => ∫ y in Metric.ball (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ,
        Whitney.concDens (pic F p) (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm) ε y)
        (𝓝[>] 0) (𝓝 (4 * Real.pi)) := by
  obtain ⟨hFp, hφp⟩ := cm_zero_facts hp
  have hpsrc : p ∈ (extChartAt 𝓘(ℝ, Whitney.E 2) p).source := mem_extChartAt_source p
  have hy₀ : extChartAt 𝓘(ℝ, Whitney.E 2) p p ∈ (extChartAt 𝓘(ℝ, Whitney.E 2) p).target :=
    (extChartAt 𝓘(ℝ, Whitney.E 2) p).map_source hpsrc
  have hU := isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E 2)) p
  have hX := contDiffOn_pic hF p
  have hI := isImmersionAt_pic hF himm p hy₀
  have hL := isLagrangianAt_pic hF hLag p hy₀
  have hXp : pic F p (extChartAt 𝓘(ℝ, Whitney.E 2) p p) = 0 := by
    change F ((extChartAt 𝓘(ℝ, Whitney.E 2) p).symm (extChartAt 𝓘(ℝ, Whitney.E 2) p p)) = 0
    rw [(extChartAt 𝓘(ℝ, Whitney.E 2) p).left_inv hpsrc]; exact hFp
  have hφs : ContDiffOn ℝ ∞ (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm)
      (extChartAt 𝓘(ℝ, Whitney.E 2) p).target :=
    (hφ.comp_contMDiffOn (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E 2)) p)).contDiffOn
  have hφh : ∀ y ∈ (extChartAt 𝓘(ℝ, Whitney.E 2) p).target, ∀ i,
      Whitney.pd (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm) i y =
        ⟪Whitney.J (pic F p y), Whitney.dX (pic F p) y i⟫ :=
    fun y hy i => zl_pd_height hF hφ hdφ p hy i
  have hφ0 : (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm)
      (extChartAt 𝓘(ℝ, Whitney.E 2) p p) = 0 := by
    simp only [Function.comp_apply, (extChartAt 𝓘(ℝ, Whitney.E 2) p).left_inv hpsrc]
    exact hφp
  exact Whitney.tendsto_integral_concDens hU hy₀ hX hI hL hXp hφs hφh hφ0
    (fun y hy => isImmersionAt_pic hF himm p hy)

theorem cm_lower [CompactSpace M] (hρ : Continuous (zRho F φ)) (Tf : Finset M) (δ : ℝ)
    (hT : ∀ x, zRho F φ x = 0 → x ∈ Tf) (hK : ∀ p ∈ Tf, cmK p δ ∈ 𝓝 p) :
    ∃ c > 0, ∀ x ∈ (⋃ p ∈ Tf, cmK p δ)ᶜ, c ≤ zRho F φ x := by
  set S := (⋃ p ∈ Tf, cmK p δ)ᶜ with hS
  have hpos : ∀ x ∈ closure S, 0 < zRho F φ x := by
    intro x hx
    by_contra hneg
    have hz : zRho F φ x = 0 := le_antisymm (not_lt.1 hneg) (cm_zRho_nonneg x)
    have hxT := hT x hz
    have hU : (⋃ p ∈ Tf, cmK p δ) ∈ 𝓝 x :=
      Filter.mem_of_superset (hK x hxT) (Set.subset_biUnion_of_mem (u := fun p => cmK p δ) hxT)
    obtain ⟨y, hy1, hy2⟩ := mem_closure_iff_nhds.1 hx _ hU
    exact hy2 hy1
  obtain ⟨c, hc, hcle⟩ := isClosed_closure.isCompact.exists_forall_le' hρ.continuousOn hpos
  exact ⟨c, hc, fun x hx => hcle x (subset_closure hx)⟩

theorem cm_concM_le_of (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E 2) x),
      mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x v⟫)
    {ε : ℝ} (hε : 0 < ε) {c R : ℝ} (hc : 0 ≤ c) (x : M) (hR : ‖F x‖ ≤ R)
    (hρ : c ≤ zRho F φ x) :
    concM hF himm φ ε x ≤ 2 * ε ^ 2 * R ^ 2 / (c + ε ^ 2) ^ 2 := by
  refine (cm_concM_le hF himm hLag hφ hdφ hε x).trans ?_
  have h1 : ‖F x‖ ^ 2 ≤ R ^ 2 := pow_le_pow_left₀ (norm_nonneg _) hR 2
  have h2 : (c + ε ^ 2) ^ 2 ≤ (zRho F φ x + ε ^ 2) ^ 2 :=
    pow_le_pow_left₀ (by positivity) (by linarith) 2
  have h3 : 0 < (c + ε ^ 2) ^ 2 := by positivity
  calc 2 * ε ^ 2 * ‖F x‖ ^ 2 / (zRho F φ x + ε ^ 2) ^ 2
      ≤ 2 * ε ^ 2 * ‖F x‖ ^ 2 / (c + ε ^ 2) ^ 2 :=
        div_le_div_of_nonneg_left (by positivity) h3 h2
    _ ≤ 2 * ε ^ 2 * R ^ 2 / (c + ε ^ 2) ^ 2 := by gcongr

end Local

theorem cm_closedBall_ae_eq_ball (y : Whitney.E 2) (δ : ℝ) :
    (Metric.closedBall y δ : Set (Whitney.E 2)) =ᵐ[volume] Metric.ball y δ :=
  (ae_eq_of_subset_of_measure_ge Metric.ball_subset_closedBall
    (by rw [Measure.addHaar_closedBall_eq_addHaar_ball])
    measurableSet_ball.nullMeasurableSet measure_closedBall_lt_top.ne).symm


/-! ### The concentration limit -/

section Main

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E 2) M]
  [IsManifold 𝓘(ℝ, Whitney.E 2) ∞ M] [T2Space M] {F : M → Whitney.Amb 2} {φ : M → ℝ}

local instance cm_measurableSpace'' : MeasurableSpace M := borel M
local instance cm_borelSpace'' : BorelSpace M := ⟨rfl⟩

/-- **Concentration** (`n = 2`). `∫_M concM_ε → 4π k`, `k` the number of zeros of `ζ`. -/
theorem tendsto_integral_concM_two [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E 2) x),
      mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x v⟫) :
    Tendsto (fun ε : ℝ => ∫ x, concM hF himm φ ε x
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E 2)) (M := M) (indMetric hF himm)))
      (𝓝[>] 0) (𝓝 (4 * Real.pi * Nat.card {x : M // zRho F φ x = 0})) := by
  classical
  set V := riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E 2)) (M := M) (indMetric hF himm) with hV
  have : IsFiniteMeasure V := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace _
  -- the zeros
  have hZfin : {x : M | zRho F φ x = 0}.Finite :=
    (finite_zeros hF himm).subset fun x hx => (cm_zero_facts (φ := φ) hx).1
  set Tf := hZfin.toFinset with hTf
  have hmemT : ∀ x, x ∈ Tf ↔ zRho F φ x = 0 := fun x => by simp [Tf]
  -- the local radii
  have hloc : ∀ p ∈ Tf, ∃ δ₀ > 0, ∀ δ, 0 < δ → δ ≤ δ₀ →
      Tendsto (fun ε : ℝ => ∫ y in Metric.ball (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ,
        Whitney.concDens (pic F p) (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E 2) p).symm) ε y)
        (𝓝[>] 0) (𝓝 (4 * Real.pi)) :=
    fun p hp => cm_local_limit hF himm hLag hφ hdφ ((hmemT p).1 hp)
  choose! δ₀ hδ₀pos hδ₀ using hloc
  have hev : ∀ᶠ δ in 𝓝[>] (0 : ℝ), 0 < δ ∧ (∀ p ∈ Tf, δ ≤ δ₀ p) ∧
      (∀ p ∈ Tf, Metric.closedBall (extChartAt 𝓘(ℝ, Whitney.E 2) p p) δ ⊆
        (extChartAt 𝓘(ℝ, Whitney.E 2) p).target) ∧
      (∀ p ∈ Tf, ∀ q ∈ Tf, p ≠ q → Disjoint (cmK p δ) (cmK q δ)) := by
    refine (show ∀ᶠ δ in 𝓝[>] (0 : ℝ), 0 < δ from eventually_mem_nhdsWithin).and ?_
    refine Filter.Eventually.and ?_ (Filter.Eventually.and ?_ ?_)
    · rw [Filter.eventually_all_finset]
      intro p hp
      filter_upwards [Ioo_mem_nhdsGT (hδ₀pos p hp)] with δ hδ using hδ.2.le
    · rw [Filter.eventually_all_finset]
      intro p _
      exact cm_closedBall_subset_target p
    · rw [Filter.eventually_all_finset]
      intro p _
      rw [Filter.eventually_all_finset]
      intro q _
      by_cases hpq : p = q
      · exact Filter.Eventually.of_forall fun δ h => absurd hpq h
      · filter_upwards [cm_cmK_disjoint hpq] with δ hδ _ using hδ
  obtain ⟨δ, hδpos, hδle, hδT, hδdisj⟩ := hev.exists
  have hδpos' : 0 < δ := hδpos
  -- the pieces
  have hKc : ∀ p ∈ Tf, IsCompact (cmK p δ) := fun p hp => cm_isCompact_cmK p (hδT p hp)
  have hKm : ∀ p ∈ Tf, MeasurableSet (cmK p δ) := fun p hp => (hKc p hp).isClosed.measurableSet
  have hUm : MeasurableSet (⋃ p ∈ Tf, cmK p δ) := Finset.measurableSet_biUnion _ hKm
  obtain ⟨c, hc, hcS⟩ := cm_lower (contMDiff_zRho hF hφ).continuous Tf δ
    (fun x hx => (hmemT x).2 hx) (fun p _ => cm_cmK_mem_nhds p hδpos')
  obtain ⟨R, hR⟩ := isCompact_univ.exists_bound_of_continuousOn hF.continuous.continuousOn
  have hfm : ∀ ε, Measurable (concM hF himm φ ε) := cm_measurable_concM hF himm hφ
  have hint : ∀ ε : ℝ, 0 < ε → Integrable (concM hF himm φ ε) V := by
    intro ε hε
    refine Integrable.of_bound (hfm ε).aestronglyMeasurable (2 * ε ^ 2 * R ^ 2 / (0 + ε ^ 2) ^ 2)
      (Filter.Eventually.of_forall fun x => ?_)
    rw [Real.norm_of_nonneg (cm_concM_nonneg hF himm ε x)]
    exact cm_concM_le_of hF himm hLag hφ hdφ hε le_rfl x (hR x (Set.mem_univ x))
      (cm_zRho_nonneg x)
  -- decomposition
  have hdec : ∀ ε : ℝ, 0 < ε → ∫ x, concM hF himm φ ε x ∂V =
      ∑ p ∈ Tf, ∫ x in cmK p δ, concM hF himm φ ε x ∂V +
        ∫ x in (⋃ p ∈ Tf, cmK p δ)ᶜ, concM hF himm φ ε x ∂V := by
    intro ε hε
    rw [← integral_biUnion_finset Tf hKm (fun p hp q hq hpq => hδdisj p hp q hq hpq)
      (fun p _ => (hint ε hε).integrableOn), integral_add_compl hUm (hint ε hε)]
  -- each piece
  have hpiece : ∀ p ∈ Tf, Tendsto (fun ε : ℝ => ∫ x in cmK p δ, concM hF himm φ ε x ∂V)
      (𝓝[>] 0) (𝓝 (4 * Real.pi)) := by
    intro p hp
    refine (hδ₀ p hp δ hδpos' (hδle p hp)).congr fun ε => ?_
    rw [← setIntegral_congr_set (cm_closedBall_ae_eq_ball _ δ)]
    exact (cm_chart_integral hF himm hφ p (hδT p hp) ε).symm
  -- the rest
  have hrest : Tendsto (fun ε : ℝ => ∫ x in (⋃ p ∈ Tf, cmK p δ)ᶜ, concM hF himm φ ε x ∂V)
      (𝓝[>] 0) (𝓝 0) := by
    have ha : Tendsto (fun ε : ℝ => (2 * R ^ 2 / c ^ 2 * V.real (⋃ p ∈ Tf, cmK p δ)ᶜ) * ε ^ 2)
        (𝓝[>] 0) (𝓝 0) := by
      have : Continuous fun ε : ℝ => (2 * R ^ 2 / c ^ 2 * V.real (⋃ p ∈ Tf, cmK p δ)ᶜ) * ε ^ 2 := by
        fun_prop
      simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
    refine squeeze_zero_norm' ?_ ha
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hε' : 0 < ε := hε
    have hb := norm_setIntegral_le_of_norm_le_const (μ := V)
      (f := concM hF himm φ ε) (s := (⋃ p ∈ Tf, cmK p δ)ᶜ)
      (C := 2 * ε ^ 2 * R ^ 2 / c ^ 2) (measure_lt_top _ _) (fun x hx => by
        rw [Real.norm_of_nonneg (cm_concM_nonneg hF himm ε x)]
        refine (cm_concM_le_of hF himm hLag hφ hdφ hε' hc.le x (hR x (Set.mem_univ x))
          (hcS x hx)).trans ?_
        refine div_le_div_of_nonneg_left (by positivity) (by positivity) ?_
        nlinarith [sq_nonneg ε, sq_nonneg (ε ^ 2), hc])
    refine hb.trans (le_of_eq ?_)
    ring
  have hsum := (tendsto_finsetSum Tf hpiece).add hrest
  have hcard : Nat.card {x : M // zRho F φ x = 0} = Tf.card := by
    rw [hTf, ← Set.ncard_eq_toFinset_card _ hZfin, ← Nat.card_coe_set_eq]
    rfl
  rw [hcard]
  have hlim : ∑ p ∈ Tf, (4 * Real.pi) + 0 = 4 * Real.pi * Tf.card := by
    simp [Finset.sum_const, mul_comm]
  rw [hlim] at hsum
  refine hsum.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  exact (hdec ε hε).symm

end Main

section Final

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ}

local instance cm_measurableSpace3 : MeasurableSpace M := borel M
local instance cm_borelSpace3 : BorelSpace M := ⟨rfl⟩

/-- **Concentration** (Chen–Warren, Proposition 1(ii), step 4). On a closed Lagrangian surface
(`n = 2`) with height `φ`, `∫_M ε²|∇ρ|²_g/(2ρ(ρ+ε²)²) → 4π k` as `ε → 0⁺`, where `ρ = |ζ|²`,
`ζ = ½|F|² + iφ`, and `k` is the number of zeros of `ζ`. -/
theorem tendsto_integral_concM [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hn : n = 2) :
    Tendsto (fun ε : ℝ => ∫ x, concM hF himm φ ε x
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)))
      (𝓝[>] 0) (𝓝 (4 * Real.pi * Nat.card {x : M // zRho F φ x = 0})) := by
  subst hn
  exact tendsto_integral_concM_two hF himm hLag hφ hdφ

end Final

/-- info: 'WhitneyGlobal.tendsto_integral_concM' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms tendsto_integral_concM

/-- info: 'WhitneyGlobal.cm_chart_integral' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms cm_chart_integral

end WhitneyGlobal
