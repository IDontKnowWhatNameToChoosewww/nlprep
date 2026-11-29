import WhitneyGlobal.Volume
import Whitney.HeisenbergLocal
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# The regularized logarithm `u_ε = ½ log(|ζ|² + ε²)` (Chen–Warren, Proposition 1(ii), steps 1–3)

For a Lagrangian immersion `F : M → ℂⁿ` with Legendrian height `φ` (`dφ = ⟨JF, dF ·⟩`) put
`ζ = ½|F|² + iφ`, `ρ = |ζ|²`, `ϑ = arg ζ`.

* `contMDiff_uEps`, `integral_lap_uEps`: `u_ε = ½ log(ρ + ε²)` is smooth and `∫ Δu_ε = 0`;
* `contMDiffAt_zArg`: `ϑ` is smooth where `ζ ≠ 0`;
* `lap_uEps_eq`: off the zeros of `ζ`, for `n = 2`,
  `Δu_ε = (ρ/(ρ+ε²)) (2|∇ϑ|² + ⟨JH, dF ∇ϑ⟩) + ε²|∇ρ|²/(2ρ(ρ+ε²)²)`.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Integral.DivergenceTheorem
  DifferentialGeometry.Integral.Measure

noncomputable section

namespace WhitneyGlobal

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ}

local instance zl_measurableSpace : MeasurableSpace M := borel M
local instance zl_borelSpace : BorelSpace M := ⟨rfl⟩

/-- `Re ζ = ½|F|²`. -/
noncomputable def zRe (F : M → Whitney.Amb n) (x : M) : ℝ := ‖F x‖ ^ 2 / 2

/-- `ρ = |ζ|² = (½|F|²)² + φ²`. -/
noncomputable def zRho (F : M → Whitney.Amb n) (φ : M → ℝ) (x : M) : ℝ := zRe F x ^ 2 + φ x ^ 2

/-- `u_ε = ½ log(ρ + ε²)`. -/
noncomputable def uEps (F : M → Whitney.Amb n) (φ : M → ℝ) (ε : ℝ) (x : M) : ℝ :=
  Real.log (zRho F φ x + ε ^ 2) / 2

/-- `ϑ = arg ζ`. -/
noncomputable def zArg (F : M → Whitney.Amb n) (φ : M → ℝ) (x : M) : ℝ :=
  Complex.arg ((zRe F x : ℂ) + (φ x : ℂ) * Complex.I)

/-! ### Smoothness -/

theorem contMDiff_zRe (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (zRe F) := pw_contMDiff_half hF

theorem contMDiff_zRho (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (zRho F φ) := by
  have h : ContDiff ℝ ∞ (fun p : ℝ × ℝ => p.1 ^ 2 + p.2 ^ 2) :=
    (contDiff_fst.pow 2).add (contDiff_snd.pow 2)
  exact h.contMDiff.comp ((contMDiff_zRe hF).prodMk_space hφ)

theorem contMDiff_uEps (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {ε : ℝ} (hε : 0 < ε) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (uEps F φ ε) := by
  have hpos : ∀ p : ℝ × ℝ, p.1 ^ 2 + p.2 ^ 2 + ε ^ 2 ≠ 0 := fun p => by positivity
  have h : ContDiff ℝ ∞ (fun p : ℝ × ℝ => Real.log (p.1 ^ 2 + p.2 ^ 2 + ε ^ 2) / 2) :=
    (ContDiff.log (((contDiff_fst.pow 2).add (contDiff_snd.pow 2)).add contDiff_const) hpos).div_const 2
  exact h.contMDiff.comp ((contMDiff_zRe hF).prodMk_space hφ)

theorem integral_lap_uEps [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {ε : ℝ} (hε : 0 < ε) :
    ∫ x, ΔG (indMetric hF himm) ⟨uEps F φ ε, contMDiff_uEps hF hφ hε⟩ x
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) = 0 :=
  laplacian_integral_eq_zero (I := 𝓘(ℝ, Whitney.E n)) (indMetric hF himm)
    (contMDiff_uEps hF hφ hε)

/-- `ζ = ½|F|² + iφ` lies in the slit plane where it is nonzero. -/
theorem zl_slit {x : M} (hx : zRho F φ x ≠ 0) :
    ((zRe F x : ℂ) + (φ x : ℂ) * Complex.I) ∈ Complex.slitPlane := by
  rw [Complex.mem_slitPlane_iff]
  simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im,
    Complex.ofReal_im, Complex.add_im, Complex.mul_im]
  have h0 : 0 ≤ zRe F x := by unfold zRe; positivity
  by_cases h : 0 < zRe F x
  · left; simpa using h
  · right
    have h1 : zRe F x = 0 := le_antisymm (not_lt.1 h) h0
    intro h'
    apply hx
    have : φ x = 0 := by simpa using h'
    unfold zRho; rw [h1, this]; ring

/-- `ϑ = arg ζ` is smooth where `ζ ≠ 0`. -/
theorem contMDiffAt_zArg (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {x : M} (hx : zRho F φ x ≠ 0) :
    ContMDiffAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (zArg F φ) x := by
  have hg : ContDiff ℝ ∞ (fun p : ℝ × ℝ => ((p.1 : ℝ) : ℂ) + (p.2 : ℂ) * Complex.I) :=
    (Complex.ofRealCLM.contDiff.comp contDiff_fst).add
      ((Complex.ofRealCLM.contDiff.comp contDiff_snd).mul contDiff_const)
  have hζ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, ℂ) ∞
      (fun x => ((zRe F x : ℂ) + (φ x : ℂ) * Complex.I)) :=
    hg.contMDiff.comp ((contMDiff_zRe hF).prodMk_space hφ)
  have hlogC : ContDiffAt ℝ ∞ Complex.log ((zRe F x : ℂ) + (φ x : ℂ) * Complex.I) :=
    (Complex.contDiffAt_log (zl_slit hx)).restrict_scalars ℝ
  have hlogIm := (Complex.imCLM.contDiff.contDiffAt (x := _)).comp _ hlogC
  have h := hlogIm.contMDiffAt.comp x (hζ x)
  refine h.congr_of_eventuallyEq (Filter.Eventually.of_forall fun z => ?_)
  simp [zArg, Complex.log_im]

/-! ### Chart formulas -/

/-- `dF(v)` as a vector of `ℂⁿ` (avoids the `TangentSpace` type of `mfderiv`). -/
def zl_dF (F : M → Whitney.Amb n) (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    Whitney.Amb n :=
  mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v

/-- For a function that is smooth at `x`, `df(v) = D(f ∘ φ⁻¹)(φ x)(dφ v)`. -/
theorem zl_mfderiv_chart {f : M → ℝ} (α : M) {x : M}
    (hx : x ∈ (chartAt (Whitney.E n) α).source)
    (hf : ContMDiffAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ f x) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) f x v =
      fderiv ℝ (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm) (extChartAt 𝓘(ℝ, Whitney.E n) α x)
        (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) (extChartAt 𝓘(ℝ, Whitney.E n) α) x v) := by
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt : extChartAt 𝓘(ℝ, Whitney.E n) α x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).map_source hxsrc
  have hψx : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm (extChartAt 𝓘(ℝ, Whitney.E n) α x) = x :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).left_inv hxsrc
  have hψ : ContMDiffAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) ∞
      (extChartAt 𝓘(ℝ, Whitney.E n) α).symm (extChartAt 𝓘(ℝ, Whitney.E n) α x) :=
    (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) α).contMDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) α).mem_nhds hxt)
  have hfψ : ContMDiffAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞
      (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm) (extChartAt 𝓘(ℝ, Whitney.E n) α x) :=
    ContMDiffAt.comp_of_eq hf hψ hψx
  have hpic : DifferentiableAt ℝ (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) α x) :=
    (contMDiffAt_iff_contDiffAt.1 hfψ).differentiableAt (by simp)
  have hcong : f =ᶠ[𝓝 x] (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm) ∘
      (extChartAt 𝓘(ℝ, Whitney.E n) α) := by
    filter_upwards [(isOpen_extChartAt_source (I := 𝓘(ℝ, Whitney.E n)) α).mem_nhds hxsrc]
      with z hz
    change f z = f ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm ((extChartAt 𝓘(ℝ, Whitney.E n) α) z))
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) α).left_inv hz]
  rw [hcong.mfderiv_eq]
  have hφ : MDifferentiableAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n)
      (extChartAt 𝓘(ℝ, Whitney.E n) α) x := mdifferentiableAt_extChartAt hx
  have hchain := mfderiv_comp x (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ, Whitney.E n))
    (I'' := 𝓘(ℝ)) hpic.mdifferentiableAt hφ
  rw [hchain, mfderiv_eq_fderiv]
  rfl

/-- The chart is a submersion onto the model space. -/
theorem zl_exists_tangent (α : M) {x : M} (hx : x ∈ (chartAt (Whitney.E n) α).source)
    (u : Whitney.E n) :
    ∃ v : TangentSpace 𝓘(ℝ, Whitney.E n) x,
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) (extChartAt 𝓘(ℝ, Whitney.E n) α) x v = u := by
  set b := chartModelBasis (Whitney.E n) with hb
  refine ⟨∑ i, b.repr u i • chartBasisVecFiber (I := 𝓘(ℝ, Whitney.E n)) α i x, ?_⟩
  rw [map_sum]
  simp only [map_smul, br_mfderiv_chart_basis α hx]
  exact b.sum_repr u

/-- The height relation `dφ = ⟨JF, dF ·⟩` in a chart. -/
theorem zl_pd_height (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (α : M) {y : Whitney.E n} (hy : y ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target) (i : Fin n) :
    Whitney.pd (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm) i y =
      ⟪Whitney.J (pic F α y), Whitney.dX (pic F α) y i⟫ := by
  have hz : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm y ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).source :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).map_target hy
  have hzc : (extChartAt 𝓘(ℝ, Whitney.E n) α).symm y ∈ (chartAt (Whitney.E n) α).source := by
    rw [← extChartAt_source_eq_chartAt_source (I := 𝓘(ℝ, Whitney.E n))]; exact hz
  have hφy : extChartAt 𝓘(ℝ, Whitney.E n) α ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y) = y :=
    (extChartAt 𝓘(ℝ, Whitney.E n) α).right_inv hy
  obtain ⟨v, hv⟩ := zl_exists_tangent α hzc (Whitney.e i)
  have h1 := zl_mfderiv_chart α hzc (hφ.contMDiffAt) v
  rw [hv, hφy] at h1
  have h2 := pw_mfderiv_F hF α hzc v
  rw [hv, hφy] at h2
  have h3 := hdφ ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y) v
  have h4 : Whitney.pd (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm) i y =
      fderiv ℝ (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) α).symm) y (Whitney.e i) := rfl
  rw [h4, ← h1, h3, h2]
  rfl

/-- `dF(∇ Re ζ) = (F)^⊤`. -/
theorem zl_dF_grad_a (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (x : M) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x (gradFun (indMetric hF himm) (zRe F) x) =
      Whitney.proj (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) (F x) := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hpd : DifferentiableAt ℝ (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) :=
    ((contDiffOn_pic hF x).contDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x).mem_nhds hxt)).differentiableAt
      (by simp)
  rw [mfderiv_gradFun hF himm x hx (contMDiff_zRe hF)]
  have hYx : pic F x (extChartAt 𝓘(ℝ, Whitney.E n) x x) = F x := by
    change F ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm ((extChartAt 𝓘(ℝ, Whitney.E n) x) x)) = F x
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc]
  have h := Whitney.hl_tgrad_half hpd
  rw [hYx] at h
  exact h

/-- `dF(∇φ) = J F^⊥`. -/
theorem zl_dF_grad_b (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (x : M) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x (gradFun (indMetric hF himm) φ x) =
      Whitney.J (F x - zl_dF F x (gradFun (indMetric hF himm) (zRe F) x)) := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  unfold zl_dF
  rw [mfderiv_gradFun hF himm x hx hφ, zl_dF_grad_a hF himm x]
  have hYx : pic F x (extChartAt 𝓘(ℝ, Whitney.E n) x x) = F x := by
    change F ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm ((extChartAt 𝓘(ℝ, Whitney.E n) x) x)) = F x
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc]
  have h := Whitney.tgrad_height_local hxt
    (fun y hy => isImmersionAt_pic hF himm x hy)
    (fun y hy => isLagrangianAt_pic hF hLag x hy)
    (fun y hy i => zl_pd_height hF hφ hdφ x hy i)
  rw [h]
  unfold Whitney.perp
  rw [hYx]

/-- `dF(∇ρ) = |F|² dF(∇ Re ζ) + 2φ dF(∇φ)`. -/
theorem zl_dF_grad_rho (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (x : M) :
    zl_dF F x (gradFun (indMetric hF himm) (zRho F φ) x) =
      ‖F x‖ ^ 2 • zl_dF F x (gradFun (indMetric hF himm) (zRe F) x) +
        (2 * φ x) • zl_dF F x (gradFun (indMetric hF himm) φ x) := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hψx : (extChartAt 𝓘(ℝ, Whitney.E n) x).symm (extChartAt 𝓘(ℝ, Whitney.E n) x x) = x :=
    (extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc
  have hYx : pic F x (extChartAt 𝓘(ℝ, Whitney.E n) x x) = F x := by
    change F ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm ((extChartAt 𝓘(ℝ, Whitney.E n) x) x)) = F x
    rw [hψx]
  have hb := zl_dF_grad_b hF himm hLag hφ hdφ x
  have ha := zl_dF_grad_a hF himm x
  have hφs : ContDiffOn ℝ ∞ (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x).target :=
    (hφ.comp_contMDiffOn (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) x)).contDiffOn
  have h := Whitney.tgrad_rho hxt (contDiffOn_pic hF x)
    (isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x)
    (fun y hy => isImmersionAt_pic hF himm x hy)
    (fun y hy => isLagrangianAt_pic hF hLag x hy) hφs
    (fun y hy i => zl_pd_height hF hφ hdφ x hy i)
  unfold zl_dF at hb ⊢
  rw [hb, ha, mfderiv_gradFun hF himm x hx (contMDiff_zRho hF hφ)]
  refine h.trans ?_
  simp only [Function.comp_apply, hψx, hYx, Whitney.perp]

/-- `Δφ = ⟨H, JF⟩`. -/
theorem zl_lap_b (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (x : M) :
    ΔG (indMetric hF himm) ⟨φ, hφ⟩ x = ⟪Hg hF himm x, Whitney.J (F x)⟫ := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hYx : pic F x (extChartAt 𝓘(ℝ, Whitney.E n) x x) = F x := by
    change F ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm ((extChartAt 𝓘(ℝ, Whitney.E n) x) x)) = F x
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc]
  rw [laplacian_eq_tdiv_tgrad hF himm x hx hφ]
  have h := Whitney.lap_height_local (isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x) hxt
    (contDiffOn_pic hF x) (fun y hy => isImmersionAt_pic hF himm x hy)
    (fun y hy => isLagrangianAt_pic hF hLag x hy)
    (fun y hy i => zl_pd_height hF hφ hdφ x hy i)
  refine h.trans ?_
  rw [← Hg_eq_meanCurv hF himm x hx, hYx]

/-- `Δρ` in terms of `H`, `F` and the tangential part `P = dF(∇ Re ζ)` of `F`. -/
theorem zl_lap_rho (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (x : M) :
    ΔG (indMetric hF himm) ⟨zRho F φ, contMDiff_zRho hF hφ⟩ x =
      2 * (‖F x‖ ^ 2 / 2) * (n + ⟪Hg hF himm x, F x⟫) +
        2 * ‖zl_dF F x (gradFun (indMetric hF himm) (zRe F) x)‖ ^ 2 +
        2 * φ x * ⟪Hg hF himm x, Whitney.J (F x)⟫ +
        2 * ‖F x - zl_dF F x (gradFun (indMetric hF himm) (zRe F) x)‖ ^ 2 := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hψx : (extChartAt 𝓘(ℝ, Whitney.E n) x).symm (extChartAt 𝓘(ℝ, Whitney.E n) x x) = x :=
    (extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc
  have hYx : pic F x (extChartAt 𝓘(ℝ, Whitney.E n) x x) = F x := by
    change F ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm ((extChartAt 𝓘(ℝ, Whitney.E n) x) x)) = F x
    rw [hψx]
  have hφs : ContDiffOn ℝ ∞ (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x).target :=
    (hφ.comp_contMDiffOn (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) x)).contDiffOn
  rw [laplacian_eq_tdiv_tgrad hF himm x hx (contMDiff_zRho hF hφ)]
  have h := Whitney.lap_rho (isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x) hxt
    (contDiffOn_pic hF x) (fun y hy => isImmersionAt_pic hF himm x hy)
    (fun y hy => isLagrangianAt_pic hF hLag x hy) hφs
    (fun y hy i => zl_pd_height hF hφ hdφ x hy i)
  refine h.trans ?_
  unfold zl_dF
  rw [zl_dF_grad_a hF himm x]
  simp only [Function.comp_apply, hψx, hYx, Whitney.perp, Fintype.card_fin]
  rw [← Hg_eq_meanCurv hF himm x hx]

/-! ### The chain rule -/

/-- The chain rule for the Laplacian with `Φ` differentiable only along the values of `f`
(`Whitney.lap_comp` asks for all of `ℝ`). -/
theorem zl_lap_comp {ι : Type*} [Fintype ι] [DecidableEq ι] {X : Whitney.EI ι → Whitney.AmbI ι}
    {x : Whitney.EI ι} {U : Set (Whitney.EI ι)}
    (hU : IsOpen U) (hx : x ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : ∀ y ∈ U, Whitney.IsImmersionAt X y) {f : Whitney.EI ι → ℝ} (hf : ContDiffOn ℝ ∞ f U)
    {Φ Φ' : ℝ → ℝ} {Φ'' : ℝ}
    (hΦ : ∀ y ∈ U, HasDerivAt Φ (Φ' (f y)) (f y)) (hΦ' : HasDerivAt Φ' Φ'' (f x)) :
    Whitney.tdiv X (fun y => Whitney.tgrad X (fun y' => Φ (f y')) y) x =
      Φ' (f x) * Whitney.tdiv X (fun y => Whitney.tgrad X f y) x +
        Φ'' * ‖Whitney.tgrad X f x‖ ^ 2 := by
  have hfc : ContDiffAt ℝ ∞ f x := hf.contDiffAt (hU.mem_nhds hx)
  have hfd : DifferentiableAt ℝ f x := hfc.differentiableAt (by simp)
  have hev : (fun y => Whitney.tgrad X (fun y' => Φ (f y')) y) =ᶠ[nhds x]
      fun y => Φ' (f y) • Whitney.tgrad X f y := by
    filter_upwards [hU.mem_nhds hx] with y hy
    exact Whitney.hl_tgrad_comp
      ((hf.contDiffAt (hU.mem_nhds hy)).differentiableAt (by simp)) (hΦ y hy)
  have ha : DifferentiableAt ℝ (fun y => Φ' (f y)) x := hΦ'.differentiableAt.comp x hfd
  have hV := Whitney.hl_diff_tgrad_local hU hx hX hI hfc
  rw [Whitney.tdiv_congr (Filter.EventuallyEq.refl _ X) hev, Whitney.tdiv_smul ha hV]
  congr 1
  rw [Whitney.hl_normSq_tgrad (hI x hx), Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [Whitney.hl_pd_comp (Φ := Φ') hfd hΦ' i, Whitney.inner_tgrad_dX (hI x hx)]
  ring

theorem zl_hasDerivAt_Φ {ε t : ℝ} (hε : 0 < ε) (ht : 0 ≤ t) :
    HasDerivAt (fun s : ℝ => Real.log (s + ε ^ 2) / 2) ((2 * (t + ε ^ 2))⁻¹) t := by
  have hpos : t + ε ^ 2 ≠ 0 := by positivity
  have h := (((hasDerivAt_id' t).add_const (ε ^ 2)).log hpos).div_const 2
  refine h.congr_deriv ?_
  field_simp

theorem zl_hasDerivAt_Φ' {ε t : ℝ} (hε : 0 < ε) (ht : 0 ≤ t) :
    HasDerivAt (fun s : ℝ => (2 * (s + ε ^ 2))⁻¹) (-2 / (2 * (t + ε ^ 2)) ^ 2) t := by
  have hpos : 2 * (t + ε ^ 2) ≠ 0 := by positivity
  have hc : HasDerivAt (fun s : ℝ => 2 * (s + ε ^ 2)) (2 * 1) t :=
    ((hasDerivAt_id' t).add_const (ε ^ 2)).const_mul 2
  refine (hc.inv hpos).congr_deriv ?_
  ring

/-- `Δu_ε = Δρ/(2(ρ+ε²)) − |∇ρ|²/(2(ρ+ε²)²)`. -/
theorem zl_lap_uEps_chain (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {ε : ℝ} (hε : 0 < ε) (x : M) :
    ΔG (indMetric hF himm) ⟨uEps F φ ε, contMDiff_uEps hF hφ hε⟩ x =
      (2 * (zRho F φ x + ε ^ 2))⁻¹ *
          ΔG (indMetric hF himm) ⟨zRho F φ, contMDiff_zRho hF hφ⟩ x +
        (-2 / (2 * (zRho F φ x + ε ^ 2)) ^ 2) *
          ‖zl_dF F x (gradFun (indMetric hF himm) (zRho F φ) x)‖ ^ 2 := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hψx : (extChartAt 𝓘(ℝ, Whitney.E n) x).symm (extChartAt 𝓘(ℝ, Whitney.E n) x x) = x :=
    (extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc
  have hfs : ContDiffOn ℝ ∞ (zRho F φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x).target :=
    ((contMDiff_zRho hF hφ).comp_contMDiffOn
      (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) x)).contDiffOn
  have hnn : ∀ z : M, 0 ≤ zRho F φ z := fun z => by unfold zRho; positivity
  have hfy : (zRho F φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm) (extChartAt 𝓘(ℝ, Whitney.E n) x x) =
      zRho F φ x := by
    simp only [Function.comp_apply, hψx]
  have h := zl_lap_comp (isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x) hxt
    (contDiffOn_pic hF x) (fun y hy => isImmersionAt_pic hF himm x hy) hfs
    (Φ := fun s : ℝ => Real.log (s + ε ^ 2) / 2) (Φ' := fun s : ℝ => (2 * (s + ε ^ 2))⁻¹)
    (Φ'' := -2 / (2 * (zRho F φ x + ε ^ 2)) ^ 2)
    (fun y _ => zl_hasDerivAt_Φ hε (hnn _))
    (by rw [hfy]; exact zl_hasDerivAt_Φ' hε (hnn x))
  rw [laplacian_eq_tdiv_tgrad hF himm x hx (contMDiff_uEps hF hφ hε),
    laplacian_eq_tdiv_tgrad hF himm x hx (contMDiff_zRho hF hφ)]
  unfold zl_dF
  rw [mfderiv_gradFun hF himm x hx (contMDiff_zRho hF hφ)]
  simp only [hfy] at h
  exact h

/-! ### The angle `ϑ` -/

/-- The derivative of `arg(a + ib)`: `d arg = (a db − b da)/(a² + b²)`. -/
theorem zl_fderiv_arg {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {a b : E → ℝ} {y : E}
    (ha : DifferentiableAt ℝ a y) (hb : DifferentiableAt ℝ b y)
    (hz : ((a y : ℂ) + (b y : ℂ) * Complex.I) ∈ Complex.slitPlane) (u : E) :
    fderiv ℝ (fun y' => Complex.arg ((a y' : ℂ) + (b y' : ℂ) * Complex.I)) y u =
      (a y * fderiv ℝ b y u - b y * fderiv ℝ a y u) / (a y ^ 2 + b y ^ 2) := by
  have hz' : ((a y : ℂ) + Complex.I • (b y : ℂ)) ∈ Complex.slitPlane := by
    have : ((a y : ℂ) + Complex.I • (b y : ℂ)) = (a y : ℂ) + (b y : ℂ) * Complex.I := by
      simp [mul_comm]
    rw [this]; exact hz
  have h1 : HasFDerivAt (fun y' => (a y' : ℂ)) (Complex.ofRealCLM.comp (fderiv ℝ a y)) y :=
    Complex.ofRealCLM.hasFDerivAt.comp y ha.hasFDerivAt
  have h2 : HasFDerivAt (fun y' => (b y' : ℂ)) (Complex.ofRealCLM.comp (fderiv ℝ b y)) y :=
    Complex.ofRealCLM.hasFDerivAt.comp y hb.hasFDerivAt
  have h3 : HasFDerivAt (fun y' => (a y' : ℂ) + Complex.I • (b y' : ℂ))
      (Complex.ofRealCLM.comp (fderiv ℝ a y) +
        Complex.I • Complex.ofRealCLM.comp (fderiv ℝ b y)) y := h1.add (h2.const_smul Complex.I)
  have hlog : HasFDerivAt Complex.log
      ((ContinuousLinearMap.smulRight (1 : ℂ →L[ℂ] ℂ)
        ((a y : ℂ) + Complex.I • (b y : ℂ))⁻¹).restrictScalars ℝ)
      ((a y : ℂ) + Complex.I • (b y : ℂ)) :=
    ((Complex.hasStrictDerivAt_log hz').hasDerivAt.hasFDerivAt).restrictScalars ℝ
  have h4 := Complex.imCLM.hasFDerivAt.comp y (hlog.comp y h3)
  have hfun : (fun y' => Complex.arg ((a y' : ℂ) + (b y' : ℂ) * Complex.I)) =
      Complex.imCLM ∘ (Complex.log ∘ fun y' => (a y' : ℂ) + Complex.I • (b y' : ℂ)) := by
    funext y'
    simp [Complex.log_im, mul_comm]
  have hne : (a y) ^ 2 + (b y) ^ 2 ≠ 0 := by
    intro h0
    have h5 : a y = 0 := by nlinarith [sq_nonneg (a y), sq_nonneg (b y)]
    have h6 : b y = 0 := by nlinarith [sq_nonneg (a y), sq_nonneg (b y)]
    have := Complex.slitPlane_ne_zero hz
    apply this
    simp [h5, h6]
  rw [hfun, h4.fderiv]
  simp only [ContinuousLinearMap.comp_apply, add_apply,
    smul_apply, ContinuousLinearMap.coe_restrictScalars',
    ContinuousLinearMap.smulRight_apply, Complex.ofRealCLM_apply, Complex.imCLM_apply,
    one_apply_eq_self, smul_eq_mul]
  rw [Complex.inv_def]
  simp [Complex.normSq_apply, Complex.mul_im, Complex.mul_re]
  field_simp
  ring

/-- `dθ(v)` as a real number. -/
def zl_d (θ : M → ℝ) (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) : ℝ :=
  mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) θ x v

/-- `dϑ(v) = (Re ζ · dφ(v) − φ · d Re ζ(v))/ρ`. -/
theorem zl_mfderiv_zArg (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {x : M} (hx : zRho F φ x ≠ 0)
    (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    zl_d (zArg F φ) x v = (zRe F x * zl_d φ x v - φ x * zl_d (zRe F) x v) / zRho F φ x := by
  unfold zl_d
  have hxc := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hxc
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hψx : (extChartAt 𝓘(ℝ, Whitney.E n) x).symm (extChartAt 𝓘(ℝ, Whitney.E n) x x) = x :=
    (extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc
  rw [zl_mfderiv_chart x hxc (contMDiffAt_zArg hF hφ hx) v,
    zl_mfderiv_chart x hxc hφ.contMDiffAt v,
    zl_mfderiv_chart x hxc (contMDiff_zRe hF).contMDiffAt v]
  have hda : DifferentiableAt ℝ (zRe F ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x x) :=
    (((contMDiff_zRe hF).comp_contMDiffOn
      (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) x)).contDiffOn.contDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x).mem_nhds hxt)).differentiableAt
      (by simp)
  have hdb : DifferentiableAt ℝ (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x x) :=
    ((hφ.comp_contMDiffOn
      (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) x)).contDiffOn.contDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x).mem_nhds hxt)).differentiableAt
      (by simp)
  have e1 : (zRe F ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm) (extChartAt 𝓘(ℝ, Whitney.E n) x x) =
      zRe F x := by simp only [Function.comp_apply, hψx]
  have e2 : (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm) (extChartAt 𝓘(ℝ, Whitney.E n) x x) =
      φ x := by simp only [Function.comp_apply, hψx]
  have key := zl_fderiv_arg hda hdb (by rw [e1, e2]; exact zl_slit hx)
    (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) (extChartAt 𝓘(ℝ, Whitney.E n) x) x v)
  rw [e1, e2] at key
  exact key

/-- `dF(∇ϑ) = ρ⁻¹ (Re ζ · dF(∇φ) − φ · dF(∇ Re ζ))`. -/
theorem zl_dF_grad_zArg (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {x : M} (hx : zRho F φ x ≠ 0) :
    zl_dF F x (gradFun (indMetric hF himm) (zArg F φ) x) =
      (zRho F φ x)⁻¹ • (zRe F x • zl_dF F x (gradFun (indMetric hF himm) φ x) -
        φ x • zl_dF F x (gradFun (indMetric hF himm) (zRe F) x)) := by
  set g := indMetric hF himm with hg
  have hw : ∀ v : TangentSpace 𝓘(ℝ, Whitney.E n) x,
      g.inner x ((zRho F φ x)⁻¹ • (zRe F x • gradFun g φ x - φ x • gradFun g (zRe F) x)) v =
        zl_d (zArg F φ) x v := by
    intro v
    have h := zl_mfderiv_zArg hF hφ hx v
    have i1 : g.inner x (gradFun g φ x) v = zl_d φ x v := inner_gradFun g φ x v
    have i2 : g.inner x (gradFun g (zRe F) x) v = zl_d (zRe F) x v := inner_gradFun g _ x v
    rw [h]
    simp only [map_smul, map_sub, sub_apply, smul_apply, i1, i2, smul_eq_mul]
    ring
  have hgr : gradFun g (zArg F φ) x =
      (zRho F φ x)⁻¹ • (zRe F x • gradFun g φ x - φ x • gradFun g (zRe F) x) := by
    set w := gradFun g (zArg F φ) x -
      (zRho F φ x)⁻¹ • (zRe F x • gradFun g φ x - φ x • gradFun g (zRe F) x) with hwdef
    have hzero : ∀ v : TangentSpace 𝓘(ℝ, Whitney.E n) x, g.inner x w v = 0 := by
      intro v
      have i3 : g.inner x (gradFun g (zArg F φ) x) v = zl_d (zArg F φ) x v :=
        inner_gradFun g _ x v
      rw [hwdef, map_sub, sub_apply, i3, hw v, sub_self]
    by_contra hne
    have hne' : w ≠ 0 := fun h0 => hne (sub_eq_zero.1 h0)
    have hpos := g.pos x w hne'
    rw [hzero w] at hpos
    exact lt_irrefl _ hpos
  unfold zl_dF
  rw [hgr]
  simp only [map_smul, map_sub]
  rfl

theorem zl_ind_inner (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    (indMetric hF himm).inner x v v = ‖zl_dF F x v‖ ^ 2 := by
  rw [← real_inner_self_eq_norm_sq]
  rfl

/-- `F^⊥ ⟂ F^⊤`. -/
theorem zl_orth (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (x : M) :
    ⟪F x - zl_dF F x (gradFun (indMetric hF himm) (zRe F) x),
      zl_dF F x (gradFun (indMetric hF himm) (zRe F) x)⟫ = 0 := by
  have hx := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hx
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hYx : pic F x (extChartAt 𝓘(ℝ, Whitney.E n) x x) = F x := by
    change F ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm ((extChartAt 𝓘(ℝ, Whitney.E n) x) x)) = F x
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc]
  have hI := isImmersionAt_pic hF himm x hxt
  have ha : zl_dF F x (gradFun (indMetric hF himm) (zRe F) x) =
      Whitney.proj (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) (F x) := zl_dF_grad_a hF himm x
  rw [ha, ← hYx]
  refine Whitney.hz_inner_proj_zero (fun k => ?_) _
  rw [inner_sub_left, Whitney.inner_proj_dX hI, sub_self]

/-- `‖α u + β v‖² = α²‖u‖² + β²‖v‖² + 2αβ⟨u, v⟩`. -/
theorem zl_norm_comb {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] (u v : V)
    (α β : ℝ) :
    ‖α • u + β • v‖ ^ 2 = α ^ 2 * ‖u‖ ^ 2 + β ^ 2 * ‖v‖ ^ 2 + 2 * α * β * ⟪u, v⟫ := by
  rw [norm_add_sq_real, norm_smul, norm_smul, real_inner_smul_left, real_inner_smul_right]
  simp only [mul_pow, Real.norm_eq_abs, sq_abs]
  ring

theorem zl_alg {s b p q c wA wB e : ℝ} (hρ : (s / 2) ^ 2 + b ^ 2 ≠ 0) (he : 0 < e)
    (hρ0 : 0 < (s / 2) ^ 2 + b ^ 2) (hpq : p + q = s) :
    (2 * ((s / 2) ^ 2 + b ^ 2 + e))⁻¹ * (2 * (s / 2) * (2 + wB) + 2 * p + 2 * b * (-wA) + 2 * q) +
      (-2 / (2 * ((s / 2) ^ 2 + b ^ 2 + e)) ^ 2) *
        (s ^ 2 * p + (2 * b) ^ 2 * q + 2 * s * (2 * b) * c) =
    ((s / 2) ^ 2 + b ^ 2) / ((s / 2) ^ 2 + b ^ 2 + e) *
        (2 * ((-(b / ((s / 2) ^ 2 + b ^ 2))) ^ 2 * p +
            (s / 2 / ((s / 2) ^ 2 + b ^ 2)) ^ 2 * q +
            2 * (-(b / ((s / 2) ^ 2 + b ^ 2))) * (s / 2 / ((s / 2) ^ 2 + b ^ 2)) * c) +
          ((-(b / ((s / 2) ^ 2 + b ^ 2))) * wA + (s / 2 / ((s / 2) ^ 2 + b ^ 2)) * wB)) +
      e * (s ^ 2 * p + (2 * b) ^ 2 * q + 2 * s * (2 * b) * c) /
        (2 * ((s / 2) ^ 2 + b ^ 2) * ((s / 2) ^ 2 + b ^ 2 + e) ^ 2) := by
  obtain ⟨R, hR⟩ : ∃ R : ℝ, R = (s / 2) ^ 2 + b ^ 2 := ⟨_, rfl⟩
  rw [← hR] at hρ hρ0 ⊢
  have h1 : R + e ≠ 0 := (add_pos hρ0 he).ne'
  have h2 : 2 * (R + e) ≠ 0 := by positivity
  field_simp
  subst hpq
  subst hR
  ring

/-- **The log-zeta identity, `n = 2`, regularized.** Off the zeros of `ζ`,
`Δu_ε = (ρ/(ρ+ε²)) (2|∇ϑ|² + ⟨JH, dF ∇ϑ⟩) + ε²|∇ρ|²/(2ρ(ρ+ε²)²)` (`∇θ = −JH`). -/
theorem lap_uEps_eq (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hn : n = 2) {ε : ℝ} (hε : 0 < ε) {x : M} (hx : zRho F φ x ≠ 0) :
    ΔG (indMetric hF himm) ⟨uEps F φ ε, contMDiff_uEps hF hφ hε⟩ x =
      zRho F φ x / (zRho F φ x + ε ^ 2) *
          (2 * (indMetric hF himm).inner x (gradFun (indMetric hF himm) (zArg F φ) x)
              (gradFun (indMetric hF himm) (zArg F φ) x) +
            ⟪Whitney.J (Hg hF himm x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x
              (gradFun (indMetric hF himm) (zArg F φ) x)⟫) +
        ε ^ 2 * (indMetric hF himm).inner x (gradFun (indMetric hF himm) (zRho F φ) x)
            (gradFun (indMetric hF himm) (zRho F φ) x) /
          (2 * zRho F φ x * (zRho F φ x + ε ^ 2) ^ 2) := by
  have hnR : (n : ℝ) = 2 := by exact_mod_cast hn
  have hρ0 : 0 < zRho F φ x := lt_of_le_of_ne (by unfold zRho zRe; positivity) (Ne.symm hx)
  have e5 : ⟪Whitney.J (Hg hF himm x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x
      (gradFun (indMetric hF himm) (zArg F φ) x)⟫ =
      ⟪Whitney.J (Hg hF himm x), zl_dF F x (gradFun (indMetric hF himm) (zArg F φ) x)⟫ := rfl
  rw [e5, zl_lap_uEps_chain hF himm hφ hε x, zl_lap_rho hF himm hLag hφ hdφ x,
    zl_ind_inner hF himm x (gradFun (indMetric hF himm) (zArg F φ) x),
    zl_ind_inner hF himm x (gradFun (indMetric hF himm) (zRho F φ) x),
    zl_dF_grad_rho hF himm hLag hφ hdφ x, zl_dF_grad_zArg hF himm hφ hx]
  have hB0 := zl_dF_grad_b hF himm hLag hφ hdφ x
  have horth := zl_orth hF himm x
  have hHA := inner_Hg_mfderiv hF himm x (gradFun (indMetric hF himm) (zRe F) x)
  have hHB := inner_Hg_mfderiv hF himm x (gradFun (indMetric hF himm) φ x)
  set A := zl_dF F x (gradFun (indMetric hF himm) (zRe F) x) with hAdef
  set B := zl_dF F x (gradFun (indMetric hF himm) φ x) with hBdef
  set H := Hg hF himm x with hHdef
  have hB : B = Whitney.J (F x - A) := hB0
  have hHA' : ⟪H, A⟫ = 0 := hHA
  have hHB' : ⟪H, B⟫ = 0 := hHB
  have hJB : Whitney.J B = -(F x - A) := by rw [hB, Whitney.J_J]
  have hJF : Whitney.J (F x) = Whitney.J A + B := by rw [hB, map_sub]; abel
  have e1 : ⟪H, F x⟫ = ⟪Whitney.J H, B⟫ := by
    have h := Whitney.inner_J_left H B
    have h2 : ⟪H, F x⟫ = ⟪H, A⟫ - ⟪H, Whitney.J B⟫ := by
      rw [← inner_sub_right, hJB]; congr 1; abel
    linarith
  have e2 : ⟪H, Whitney.J (F x)⟫ = -⟪Whitney.J H, A⟫ := by
    have h := Whitney.inner_J_left H A
    rw [hJF, inner_add_right, hHB']
    linarith
  have e3 : ‖F x - A‖ ^ 2 = ‖B‖ ^ 2 := by
    rw [hB]; exact (Whitney.hz_norm_J _).symm
  have e4 : ‖A‖ ^ 2 + ‖B‖ ^ 2 = ‖F x‖ ^ 2 := by
    have h := norm_add_sq_real A (F x - A)
    rw [add_sub_cancel, real_inner_comm, horth, e3] at h
    linarith
  have hθ : (zRho F φ x)⁻¹ • (zRe F x • B - φ x • A) =
      (-(φ x / zRho F φ x)) • A + (zRe F x / zRho F φ x) • B := by module
  rw [hθ, zl_norm_comb, zl_norm_comb, inner_add_right, real_inner_smul_right,
    real_inner_smul_right, e1, e2, e3]
  have hz : zRho F φ x = (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 := rfl
  have hr : zRe F x = ‖F x‖ ^ 2 / 2 := rfl
  have key := zl_alg (s := ‖F x‖ ^ 2) (b := φ x) (p := ‖A‖ ^ 2) (q := ‖B‖ ^ 2) (c := ⟪A, B⟫)
    (wA := ⟪Whitney.J H, A⟫) (wB := ⟪Whitney.J H, B⟫) (e := ε ^ 2)
    (by rw [← hz]; exact hx) (by positivity) (by rw [← hz]; exact hρ0) e4
  rw [hnR]
  rw [hz, hr] at *
  linear_combination key

/-- info: 'WhitneyGlobal.contMDiff_uEps' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms contMDiff_uEps

/-- info: 'WhitneyGlobal.integral_lap_uEps' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms integral_lap_uEps

/-- info: 'WhitneyGlobal.contMDiffAt_zArg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms contMDiffAt_zArg

/-- info: 'WhitneyGlobal.lap_uEps_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms lap_uEps_eq

end WhitneyGlobal
