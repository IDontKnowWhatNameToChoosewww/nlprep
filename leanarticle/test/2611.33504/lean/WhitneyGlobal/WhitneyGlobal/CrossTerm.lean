import WhitneyGlobal.ZetaLaplacian
import WhitneyGlobal.Zeros
import Whitney.AngleBound
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# The cross term (Chen–Warren, Proposition 1(ii), step 5)

For a closed Lagrangian immersion with height normalized by `div(JH) = cφ`,
`∫ ⟨JH, dF ∇ϑ⟩ = -c ∫ φ ϑ`, `ϑ = arg ζ`, `ζ = ½|F|² + iφ`.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open Filter
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Integral.DivergenceTheorem
  DifferentialGeometry.Integral.Measure

noncomputable section

namespace WhitneyGlobal

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ}

local instance ct_measurableSpace : MeasurableSpace M := borel M
local instance ct_borelSpace : BorelSpace M := ⟨rfl⟩

/-- `ϑ_ε = arg(ζ + ε)`. -/
def ctArg (F : M → Whitney.Amb n) (φ : M → ℝ) (ε : ℝ) (x : M) : ℝ :=
  Complex.arg (((zRe F x + ε : ℝ) : ℂ) + (φ x : ℂ) * Complex.I)

theorem ct_slit {a b : ℝ} (h : 0 < a) :
    ((a : ℂ) + (b : ℂ) * Complex.I) ∈ Complex.slitPlane := by
  rw [Complex.mem_slitPlane_iff]; left; simpa using h

/-- `arg(a + ib)` is smooth where `a + ib` lies in the slit plane. -/
theorem ct_contMDiffAt_arg {a b : M → ℝ} (ha : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ a)
    (hb : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ b) {x : M}
    (hx : ((a x : ℂ) + (b x : ℂ) * Complex.I) ∈ Complex.slitPlane) :
    ContMDiffAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞
      (fun y => Complex.arg ((a y : ℂ) + (b y : ℂ) * Complex.I)) x := by
  have hg : ContDiff ℝ ∞ (fun p : ℝ × ℝ => ((p.1 : ℝ) : ℂ) + (p.2 : ℂ) * Complex.I) :=
    (Complex.ofRealCLM.contDiff.comp contDiff_fst).add
      ((Complex.ofRealCLM.contDiff.comp contDiff_snd).mul contDiff_const)
  have hζ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, ℂ) ∞
      (fun x => ((a x : ℂ) + (b x : ℂ) * Complex.I)) :=
    hg.contMDiff.comp (ha.prodMk_space hb)
  have hlogC : ContDiffAt ℝ ∞ Complex.log ((a x : ℂ) + (b x : ℂ) * Complex.I) :=
    (Complex.contDiffAt_log hx).restrict_scalars ℝ
  have hlogIm := (Complex.imCLM.contDiff.contDiffAt (x := _)).comp _ hlogC
  have h := hlogIm.contMDiffAt.comp x (hζ x)
  refine h.congr_of_eventuallyEq (Filter.Eventually.of_forall fun z => ?_)
  simp [Complex.log_im]

theorem contMDiff_ctArg (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {ε : ℝ} (hε : 0 < ε) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (ctArg F φ ε) := by
  intro x
  have h0 : 0 < zRe F x + ε := by
    have : 0 ≤ zRe F x := by unfold zRe; positivity
    linarith
  exact ct_contMDiffAt_arg ((contMDiff_zRe hF).add contMDiff_const) hφ (ct_slit h0)

theorem ctArg_zero : ctArg F φ 0 = zArg F φ := by
  funext x; simp [ctArg, zArg]

theorem abs_ctArg_le (ε : ℝ) (x : M) : |ctArg F φ ε x| ≤ Real.pi := Complex.abs_arg_le_pi _

/-- `ϑ_ε → ϑ` pointwise as `ε → 0⁺`. -/
theorem tendsto_ctArg (x : M) :
    Tendsto (fun ε => ctArg F φ ε x) (𝓝[>] 0) (𝓝 (zArg F φ x)) := by
  by_cases hx : zRho F φ x = 0
  · have h0 : zRe F x = 0 := by
      unfold zRho at hx; nlinarith [sq_nonneg (zRe F x), sq_nonneg (φ x)]
    have h1 : φ x = 0 := by
      unfold zRho at hx; nlinarith [sq_nonneg (zRe F x), sq_nonneg (φ x)]
    have hz : zArg F φ x = 0 := by simp [zArg, h0, h1]
    rw [hz]
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hε' : (0 : ℝ) < ε := hε
    simp only [ctArg, h0, h1]
    simp [Complex.arg_ofReal_of_nonneg hε'.le]
  · have hc : ContinuousAt (fun ε : ℝ => Complex.arg (((zRe F x + ε : ℝ) : ℂ) +
        (φ x : ℂ) * Complex.I)) 0 := by
      have h1 : ContinuousAt (fun ε : ℝ => (((zRe F x + ε : ℝ) : ℂ) +
          (φ x : ℂ) * Complex.I)) 0 := by fun_prop
      have h2 := Complex.continuousAt_arg (x := (((zRe F x + 0 : ℝ) : ℂ) +
          (φ x : ℂ) * Complex.I)) (by simpa using zl_slit hx)
      exact h2.comp (f := fun ε : ℝ => (((zRe F x + ε : ℝ) : ℂ) +
          (φ x : ℂ) * Complex.I)) h1
    have := hc.tendsto.mono_left (nhdsWithin_le_nhds (s := Set.Ioi (0 : ℝ)))
    simpa [ctArg, zArg] using this

/-- `d arg(a + ib)(v) = (a db(v) − b da(v))/(a² + b²)`. -/
theorem ct_mfderiv_arg {a b : M → ℝ} (ha : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ a)
    (hb : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ b) {x : M}
    (hx : ((a x : ℂ) + (b x : ℂ) * Complex.I) ∈ Complex.slitPlane)
    (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    zl_d (fun y => Complex.arg ((a y : ℂ) + (b y : ℂ) * Complex.I)) x v =
      (a x * zl_d b x v - b x * zl_d a x v) / (a x ^ 2 + b x ^ 2) := by
  unfold zl_d
  have hxc := mem_chart_source (Whitney.E n) x
  have hxsrc : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x).source := by
    rw [extChartAt_source_eq_chartAt_source]; exact hxc
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x).map_source hxsrc
  have hψx : (extChartAt 𝓘(ℝ, Whitney.E n) x).symm (extChartAt 𝓘(ℝ, Whitney.E n) x x) = x :=
    (extChartAt 𝓘(ℝ, Whitney.E n) x).left_inv hxsrc
  rw [zl_mfderiv_chart x hxc (ct_contMDiffAt_arg ha hb hx) v,
    zl_mfderiv_chart x hxc hb.contMDiffAt v,
    zl_mfderiv_chart x hxc ha.contMDiffAt v]
  have hda : DifferentiableAt ℝ (a ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x x) :=
    ((ha.comp_contMDiffOn
      (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) x)).contDiffOn.contDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x).mem_nhds hxt)).differentiableAt
      (by simp)
  have hdb : DifferentiableAt ℝ (b ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x x) :=
    ((hb.comp_contMDiffOn
      (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) x)).contDiffOn.contDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x).mem_nhds hxt)).differentiableAt
      (by simp)
  have e1 : (a ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm) (extChartAt 𝓘(ℝ, Whitney.E n) x x) =
      a x := by simp only [Function.comp_apply, hψx]
  have e2 : (b ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x).symm) (extChartAt 𝓘(ℝ, Whitney.E n) x x) =
      b x := by simp only [Function.comp_apply, hψx]
  have key := zl_fderiv_arg hda hdb (by rw [e1, e2]; exact hx)
    (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) (extChartAt 𝓘(ℝ, Whitney.E n) x) x v)
  rw [e1, e2] at key
  exact key

/-- `dF(∇ arg(a + ib)) = (a² + b²)⁻¹ (a dF(∇b) − b dF(∇a))`. -/
theorem ct_dF_grad_arg (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    {a b : M → ℝ} (ha : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ a)
    (hb : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ b) {x : M}
    (hx : ((a x : ℂ) + (b x : ℂ) * Complex.I) ∈ Complex.slitPlane) :
    zl_dF F x (gradFun (indMetric hF himm)
        (fun y => Complex.arg ((a y : ℂ) + (b y : ℂ) * Complex.I)) x) =
      (a x ^ 2 + b x ^ 2)⁻¹ • (a x • zl_dF F x (gradFun (indMetric hF himm) b x) -
        b x • zl_dF F x (gradFun (indMetric hF himm) a x)) := by
  set g := indMetric hF himm with hg
  have hw : ∀ v : TangentSpace 𝓘(ℝ, Whitney.E n) x,
      g.inner x ((a x ^ 2 + b x ^ 2)⁻¹ • (a x • gradFun g b x - b x • gradFun g a x)) v =
        zl_d (fun y => Complex.arg ((a y : ℂ) + (b y : ℂ) * Complex.I)) x v := by
    intro v
    have h := ct_mfderiv_arg ha hb hx v
    have i1 : g.inner x (gradFun g b x) v = zl_d b x v := inner_gradFun g b x v
    have i2 : g.inner x (gradFun g a x) v = zl_d a x v := inner_gradFun g a x v
    rw [h]
    simp only [map_smul, map_sub, sub_apply, smul_apply, i1, i2, smul_eq_mul]
    ring
  have hgr : gradFun g (fun y => Complex.arg ((a y : ℂ) + (b y : ℂ) * Complex.I)) x =
      (a x ^ 2 + b x ^ 2)⁻¹ • (a x • gradFun g b x - b x • gradFun g a x) := by
    set w := gradFun g (fun y => Complex.arg ((a y : ℂ) + (b y : ℂ) * Complex.I)) x -
      (a x ^ 2 + b x ^ 2)⁻¹ • (a x • gradFun g b x - b x • gradFun g a x) with hwdef
    have hzero : ∀ v : TangentSpace 𝓘(ℝ, Whitney.E n) x, g.inner x w v = 0 := by
      intro v
      have i3 : g.inner x (gradFun g
          (fun y => Complex.arg ((a y : ℂ) + (b y : ℂ) * Complex.I)) x) v =
          zl_d (fun y => Complex.arg ((a y : ℂ) + (b y : ℂ) * Complex.I)) x v :=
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

/-- The gradient of `f + ε` is the gradient of `f`. -/
theorem ct_gradFun_add_const (g : SmoothRiemannianMetric 𝓘(ℝ, Whitney.E n) M) {f : M → ℝ}
    (hf : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ f) (ε : ℝ) (x : M) :
    gradFun g (fun y => f y + ε) x = gradFun g f x := by
  have h : mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) (fun y => f y + ε) x =
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) f x := by
    have h1 := (hf.mdifferentiableAt (by simp) : MDifferentiableAt _ _ f x).hasMFDerivAt
    have h2 := (h1.add (hasMFDerivAt_const (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ, ℝ)) ε x)).mfderiv
    change mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) (f + fun _ => ε) x = _
    rw [h2]
    ext v
    exact add_zero _
  rw [gradFun_def, gradFun_def, h]

/-- `dF(∇ϑ_ε) = ρ_ε⁻¹ ((a + ε) dF(∇φ) − φ dF(∇a))`, `ρ_ε = (a+ε)² + φ²`. -/
theorem ct_dF_grad_ctArg (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {ε : ℝ} (hε : 0 < ε) (x : M) :
    zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x) =
      ((zRe F x + ε) ^ 2 + φ x ^ 2)⁻¹ • ((zRe F x + ε) • zl_dF F x (gradFun (indMetric hF himm) φ x) -
        φ x • zl_dF F x (gradFun (indMetric hF himm) (zRe F) x)) := by
  have h0 : 0 < zRe F x + ε := by
    have : 0 ≤ zRe F x := by unfold zRe; positivity
    linarith
  have h := ct_dF_grad_arg hF himm (a := fun y => zRe F y + ε) (b := φ)
    ((contMDiff_zRe hF).add contMDiff_const) hφ (x := x) (ct_slit h0)
  rw [ct_gradFun_add_const _ (contMDiff_zRe hF)] at h
  exact h

/-! ### The integration by parts for `ϑ_ε` -/

theorem ct_inner_eq (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (f : M → ℝ) (x : M) :
    ⟪Whitney.J (Hg hF himm x), zl_dF F x (gradFun (indMetric hF himm) f x)⟫ =
      tangentSectionAction (I := 𝓘(ℝ, Whitney.E n)) (JHfield hF himm) f x := by
  rw [tangentSectionAction_def,
    ← inner_gradFun_right (indMetric hF himm) f x (JHfield hF himm x)]
  have : (indMetric hF himm).inner x (JHfield hF himm x) (gradFun (indMetric hF himm) f x) =
      ⟪zl_dF F x (JHfield hF himm x), zl_dF F x (gradFun (indMetric hF himm) f x)⟫ := rfl
  have h3 : zl_dF F x (JHfield hF himm x) = Whitney.J (Hg hF himm x) :=
    mfderiv_JHfield hF himm hLag x
  rw [this, h3]

/-- For each `ε > 0`: `∫ ⟨JH, dF ∇ϑ_ε⟩ = −c ∫ φ ϑ_ε`. -/
theorem ct_ibp [CompactSpace M] (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {c : ℝ}
    (hnorm : ∀ x, Whitney.flowPot (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) = c * φ x)
    {ε : ℝ} (hε : 0 < ε) :
    ∫ x, ⟪Whitney.J (Hg hF himm x), zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)⟫
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) =
      -c * ∫ x, φ x * ctArg F φ ε x
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) := by
  have hX : HasCompactSupport (JHfield hF himm) := HasCompactSupport.of_compactSpace _
  have h2 := integral_tangentSectionAction_eq_neg_integral_smul_divergence
    (I := 𝓘(ℝ, Whitney.E n)) (indMetric hF himm) (contMDiff_ctArg hF hφ hε)
    (JHfield hF himm) hX
  have e1 : (fun x => ⟪Whitney.J (Hg hF himm x),
      zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)⟫) =
      tangentSectionAction (I := 𝓘(ℝ, Whitney.E n)) (JHfield hF himm) (ctArg F φ ε) :=
    funext fun x => ct_inner_eq hF himm hLag _ x
  have e2 : ∀ x, ctArg F φ ε x * divergenceG (indMetric hF himm) (JHfield hF himm) x =
      c * (φ x * ctArg F φ ε x) := by
    intro x
    rw [divergence_JHfield hF himm hLag, hnorm]
    ring
  rw [e1, h2]
  simp only [e2]
  rw [MeasureTheory.integral_const_mul]
  ring

/-! ### Pointwise convergence of the integrand -/

theorem ct_tendsto_grad (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) {x : M} (hx : zRho F φ x ≠ 0) :
    Tendsto (fun ε => zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)) (𝓝[>] 0)
      (𝓝 (zl_dF F x (gradFun (indMetric hF himm) (zArg F φ) x))) := by
  rw [zl_dF_grad_zArg hF himm hφ hx]
  set A := zl_dF F x (gradFun (indMetric hF himm) (zRe F) x)
  set B := zl_dF F x (gradFun (indMetric hF himm) φ x)
  have hρ : (zRe F x + 0) ^ 2 + φ x ^ 2 ≠ 0 := by simpa [zRho] using hx
  have hc : ContinuousAt (fun ε : ℝ => (((zRe F x + ε) ^ 2 + φ x ^ 2)⁻¹) •
      ((zRe F x + ε) • B - φ x • A)) 0 := by
    refine ContinuousAt.smul (ContinuousAt.inv₀
      (by fun_prop : ContinuousAt (fun ε : ℝ => (zRe F x + ε) ^ 2 + φ x ^ 2) 0) hρ)
      (by fun_prop)
  have ht := hc.tendsto.mono_left (nhdsWithin_le_nhds (s := Set.Ioi (0 : ℝ)))
  have e : (zRho F φ x)⁻¹ • (zRe F x • B - φ x • A) =
      (((zRe F x + 0) ^ 2 + φ x ^ 2)⁻¹) • ((zRe F x + 0) • B - φ x • A) := by
    simp [zRho]
  rw [e]
  refine ht.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  exact (ct_dF_grad_ctArg hF himm hφ (show (0 : ℝ) < ε from hε) x).symm

/-! ### Finite sets are null -/

local instance ct_measurableSpaceE : MeasurableSpace (Whitney.E n) := borel _
local instance ct_borelSpaceE : BorelSpace (Whitney.E n) := ⟨rfl⟩

theorem ct_measure_singleton [CompactSpace M] (hn : 1 ≤ n)
    (g : SmoothRiemannianMetric 𝓘(ℝ, Whitney.E n) M) (x : M) :
    riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) g {x} = 0 := by
  have hx : x ∈ (chartAt (Whitney.E n) x).source := mem_chart_source _ x
  have h := riemannianVolumeMeasure_restrict_eq_chartLocalMeasure_restrict
    (I := 𝓘(ℝ, Whitney.E n)) g x isCompact_singleton (Set.singleton_subset_iff.2 hx)
  have h1 : riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) g {x} =
      chartLocalMeasure (I := 𝓘(ℝ, Whitney.E n)) g x {x} := by
    have := congrArg (fun μ : MeasureTheory.Measure M => μ {x}) h
    simpa [MeasureTheory.Measure.restrict_apply (measurableSet_singleton x)] using this
  rw [h1]
  have hF : Measurable (({x} : Set M).indicator (fun _ => (1 : ENNReal))) :=
    measurable_const.indicator (measurableSet_singleton x)
  have h2 := chartLocalMeasure_lintegral (I := 𝓘(ℝ, Whitney.E n)) g x hF
  rw [MeasureTheory.lintegral_indicator_const (measurableSet_singleton x), one_mul] at h2
  rw [h2]
  have : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  have : Nontrivial (Whitney.E n) := inferInstance
  have hnull : (modelHaar (E := Whitney.E n)) {extChartAt 𝓘(ℝ, Whitney.E n) x x} = 0 :=
    MeasureTheory.measure_singleton _
  have hne : ∀ᵐ y ∂(modelHaar (E := Whitney.E n)), y ≠ extChartAt 𝓘(ℝ, Whitney.E n) x x := by
    rw [MeasureTheory.ae_iff]
    simpa using hnull
  have hae : ∀ᵐ y ∂((modelHaar (E := Whitney.E n)).restrict
      (extChartAt 𝓘(ℝ, Whitney.E n) x).target),
      ENNReal.ofReal (chartDensity g x ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm y)) *
        ({x} : Set M).indicator (fun _ => (1 : ENNReal))
          ((extChartAt 𝓘(ℝ, Whitney.E n) x).symm y) = 0 := by
    rw [MeasureTheory.ae_restrict_iff' (measurableSet_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x)]
    filter_upwards [hne] with y hy hyT
    have hm : (extChartAt 𝓘(ℝ, Whitney.E n) x).symm y ∉ ({x} : Set M) := by
      intro hm
      apply hy
      rw [Set.mem_singleton_iff] at hm
      exact ((extChartAt 𝓘(ℝ, Whitney.E n) x).right_inv hyT).symm.trans (by rw [hm])
    rw [Set.indicator_of_notMem hm, mul_zero]
  rw [MeasureTheory.lintegral_congr_ae hae, MeasureTheory.lintegral_zero]

theorem ct_measure_finite [CompactSpace M] (hn : 1 ≤ n)
    (g : SmoothRiemannianMetric 𝓘(ℝ, Whitney.E n) M) {s : Set M} (hs : s.Finite) :
    riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) g s = 0 := by
  rw [← Set.biUnion_of_singleton s]
  exact (MeasureTheory.measure_biUnion_null_iff hs.countable).2
    fun x _ => ct_measure_singleton hn g x

theorem ct_ae_ne [CompactSpace M] (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hn : 1 ≤ n) :
    ∀ᵐ x ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)),
      zRho F φ x ≠ 0 := by
  rw [MeasureTheory.ae_iff]
  refine MeasureTheory.measure_mono_null (t := {x : M | F x = 0}) ?_
    (ct_measure_finite hn _ (finite_zeros hF himm))
  intro x hx
  have hx' : zRho F φ x = 0 := by simpa using hx
  have h0 : zRe F x = 0 := by
    unfold zRho at hx'; nlinarith [sq_nonneg (zRe F x), sq_nonneg (φ x)]
  have : ‖F x‖ ^ 2 = 0 := by unfold zRe at h0; linarith
  simpa using this


/-! ### Uniform bounds on `dF ∇ϑ_ε` -/

/-- `|dF ∇ Re ζ|² + |dF ∇φ|² = |F|²`. -/
theorem ct_AB (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫) (x : M) :
    ‖zl_dF F x (gradFun (indMetric hF himm) (zRe F) x)‖ ^ 2 +
      ‖zl_dF F x (gradFun (indMetric hF himm) φ x)‖ ^ 2 = ‖F x‖ ^ 2 := by
  have hB0 := zl_dF_grad_b hF himm hLag hφ hdφ x
  have horth := zl_orth hF himm x
  set A := zl_dF F x (gradFun (indMetric hF himm) (zRe F) x) with hAdef
  set B := zl_dF F x (gradFun (indMetric hF himm) φ x) with hBdef
  have hB : B = Whitney.J (F x - A) := hB0
  have e3 : ‖F x - A‖ ^ 2 = ‖B‖ ^ 2 := by
    rw [hB]; exact (Whitney.hz_norm_J _).symm
  have h := norm_add_sq_real A (F x - A)
  rw [add_sub_cancel, real_inner_comm, horth, e3] at h
  linarith

/-- The estimate valid at every point where `ζ ≠ 0`: `|dF ∇ϑ_ε|² ρ ≤ |F|²`. -/
theorem ct_bound_global (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    {ε : ℝ} (hε : 0 < ε) {x : M} (hx : zRho F φ x ≠ 0) :
    ‖zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)‖ ^ 2 * zRho F φ x ≤ ‖F x‖ ^ 2 := by
  rw [ct_dF_grad_ctArg hF himm hφ hε x]
  have hAB := ct_AB hF himm hLag hφ hdφ x
  set A := zl_dF F x (gradFun (indMetric hF himm) (zRe F) x) with hAdef
  set B := zl_dF F x (gradFun (indMetric hF himm) φ x) with hBdef
  have ha0 : 0 ≤ zRe F x := by unfold zRe; positivity
  have hρ0 : 0 < zRho F φ x := lt_of_le_of_ne (by unfold zRho; positivity) (Ne.symm hx)
  set α := zRe F x + ε with hα
  set β := φ x with hβ
  have hαpos : 0 < α := by rw [hα]; linarith
  have hR : zRho F φ x ≤ α ^ 2 + β ^ 2 := by
    unfold zRho; rw [hα]; nlinarith [sq_nonneg β]
  have hRpos : 0 < α ^ 2 + β ^ 2 := lt_of_lt_of_le hρ0 hR
  set R := α ^ 2 + β ^ 2 with hRdef
  set s := ‖α • B - β • A‖ with hsdef
  have hs : s ≤ |α| * ‖B‖ + |β| * ‖A‖ :=
    (norm_sub_le _ _).trans (by rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs])
  have hs0 : 0 ≤ s := norm_nonneg _
  have hs2 : s ^ 2 ≤ ‖F x‖ ^ 2 * R := by
    rw [← hAB]
    have hR' : R = |α| ^ 2 + |β| ^ 2 := by rw [hRdef, sq_abs, sq_abs]
    rw [hR']
    calc s ^ 2 ≤ (|α| * ‖B‖ + |β| * ‖A‖) ^ 2 := pow_le_pow_left₀ hs0 hs 2
      _ ≤ _ := by nlinarith [sq_nonneg (|α| * ‖A‖ - |β| * ‖B‖)]
  rw [norm_smul, Real.norm_of_nonneg (inv_nonneg.2 hRpos.le)]
  have h1 : (R⁻¹ * s) ^ 2 * R = s ^ 2 / R := by field_simp
  have h2 : s ^ 2 / R ≤ ‖F x‖ ^ 2 := by rw [div_le_iff₀ hRpos]; exact hs2
  calc (R⁻¹ * s) ^ 2 * zRho F φ x ≤ (R⁻¹ * s) ^ 2 * R :=
        mul_le_mul_of_nonneg_left hR (sq_nonneg _)
    _ = s ^ 2 / R := h1
    _ ≤ _ := h2

/-- The differential of the chart picture is uniformly injective near a point. -/
theorem ct_lower {X : Whitney.E n → Whitney.Amb n} {U : Set (Whitney.E n)} {y₀ : Whitney.E n}
    (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U) (hI : Whitney.IsImmersionAt X y₀) :
    ∃ m δ : ℝ, 0 < m ∧ 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ → ∀ u, m * ‖u‖ ≤ ‖fderiv ℝ X y u‖ := by
  obtain ⟨m, hm, hlow⟩ := Whitney.zd_lower (Whitney.ze_inj hI)
  obtain ⟨C, ε, hC, hε, hT⟩ := Whitney.ze_taylor hU hX hy₀
  refine ⟨m / 2, min ε (m / (2 * (C + 1))), by positivity, by positivity, fun y hy u => ?_⟩
  have hyε : ‖y - y₀‖ ≤ ε := (lt_min_iff.1 hy).1.le
  have hyd : ‖y - y₀‖ < m / (2 * (C + 1)) := (lt_min_iff.1 hy).2
  obtain ⟨-, hD, -⟩ := hT y hyε
  have h1 := hlow u
  have hr0 : 0 ≤ ‖y - y₀‖ := norm_nonneg _
  have h3 : (C + 1) * ‖y - y₀‖ < m / 2 := by
    rw [lt_div_iff₀ (by norm_num)]
    rw [lt_div_iff₀ (by positivity)] at hyd
    nlinarith
  have h4 : ‖(fderiv ℝ X y - fderiv ℝ X y₀) u‖ ≤ (m / 2) * ‖u‖ := by
    refine ((fderiv ℝ X y - fderiv ℝ X y₀).le_opNorm u).trans ?_
    refine mul_le_mul_of_nonneg_right (hD.trans ?_) (norm_nonneg _)
    nlinarith
  have h5 : ‖fderiv ℝ X y₀ u‖ ≤ ‖fderiv ℝ X y u‖ + ‖(fderiv ℝ X y - fderiv ℝ X y₀) u‖ := by
    have := norm_sub_le (fderiv ℝ X y u) ((fderiv ℝ X y - fderiv ℝ X y₀) u)
    simpa using this
  nlinarith [norm_nonneg u]

/-- `|dF ∇f| ≤ |D(f ∘ ψ⁻¹)| / m` when `D(pic)` is `m`-injective. -/
theorem ct_grad_le (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    {f : M → ℝ} (hf : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ f) (p : M) {x : M}
    (hx : x ∈ (chartAt (Whitney.E n) p).source) {m : ℝ} (hm : 0 < m)
    (hlow : ∀ u, m * ‖u‖ ≤ ‖fderiv ℝ (pic F p) (extChartAt 𝓘(ℝ, Whitney.E n) p x) u‖) :
    m * ‖zl_dF F x (gradFun (indMetric hF himm) f x)‖ ≤
      ‖fderiv ℝ (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm)
        (extChartAt 𝓘(ℝ, Whitney.E n) p x)‖ := by
  set g := indMetric hF himm with hg
  set w := gradFun g f x with hw
  set u := mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) (extChartAt 𝓘(ℝ, Whitney.E n) p) x w
    with hu
  set t := ‖zl_dF F x w‖ with ht
  set Dn := ‖fderiv ℝ (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm)
    (extChartAt 𝓘(ℝ, Whitney.E n) p x)‖ with hDn
  have h1 : t ^ 2 = g.inner x w w := (zl_ind_inner hF himm x w).symm
  have h2 : g.inner x w w = zl_d f x w := inner_gradFun g f x w
  have h3 : zl_d f x w = fderiv ℝ (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) p x) u := zl_mfderiv_chart p hx hf.contMDiffAt w
  have h4 : zl_dF F x w = fderiv ℝ (pic F p) (extChartAt 𝓘(ℝ, Whitney.E n) p x) u :=
    pw_mfderiv_F hF p hx w
  have h5 : fderiv ℝ (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) p x) u ≤ Dn * ‖u‖ :=
    (le_abs_self _).trans (by
      have := (fderiv ℝ (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm)
        (extChartAt 𝓘(ℝ, Whitney.E n) p x)).le_opNorm u
      rwa [Real.norm_eq_abs] at this)
  have h6 : m * ‖u‖ ≤ t := by
    have := hlow u
    rw [← h4] at this
    exact this
  have hDn0 : 0 ≤ Dn := norm_nonneg _
  have hu0 : 0 ≤ ‖u‖ := norm_nonneg _
  have h7 : t ^ 2 ≤ Dn * ‖u‖ := by rw [h1, h2, h3]; exact h5
  by_contra hcon
  rw [not_le] at hcon
  have htpos : 0 < t := by
    by_contra h0
    have : t ≤ 0 := not_lt.1 h0
    nlinarith [norm_nonneg (zl_dF F x w)]
  have h8 : m * t ^ 2 ≤ Dn * t := by
    calc m * t ^ 2 ≤ m * (Dn * ‖u‖) := mul_le_mul_of_nonneg_left h7 hm.le
      _ = Dn * (m * ‖u‖) := by ring
      _ ≤ Dn * t := mul_le_mul_of_nonneg_left h6 hDn0
  nlinarith

/-- `α R⁻¹ p + |β| q R⁻¹` is bounded by `p / a + |β| q / a²`. -/
theorem ct_alg_i {a α β p q : ℝ} (ha : 0 < a) (haα : a ≤ α) (hp : 0 ≤ p) (hq : 0 ≤ q) :
    (α ^ 2 + β ^ 2)⁻¹ * (|α| * p + |β| * q) ≤ p * a⁻¹ + |β| * q * (a ^ 2)⁻¹ := by
  have hα : 0 < α := lt_of_lt_of_le ha haα
  have hR : 0 < α ^ 2 + β ^ 2 := by positivity
  rw [abs_of_pos hα, mul_add]
  have h1 : (α ^ 2 + β ^ 2)⁻¹ * (α * p) ≤ p * a⁻¹ := by
    rw [inv_mul_eq_div, div_le_iff₀ hR]
    have h3 : α * p ≤ p * a⁻¹ * (α ^ 2 + β ^ 2) := by
      have : α ≤ a⁻¹ * (α ^ 2 + β ^ 2) := by
        rw [← div_eq_inv_mul, le_div_iff₀ ha]
        nlinarith [sq_nonneg β]
      nlinarith [mul_le_mul_of_nonneg_left this hp]
    exact h3
  have h2 : (α ^ 2 + β ^ 2)⁻¹ * (|β| * q) ≤ |β| * q * (a ^ 2)⁻¹ := by
    rw [mul_comm]
    exact mul_le_mul_of_nonneg_left
      (inv_anti₀ (by positivity) (by nlinarith [sq_nonneg β])) (by positivity)
  linarith


/-- Near a point where `ζ ≠ 0` the bound of `ct_bound_global` is uniform. -/
theorem ct_local_nonzero (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    {x₀ : M} (hx₀ : zRho F φ x₀ ≠ 0) :
    ∃ K : ℝ, ∃ N ∈ 𝓝 x₀, ∀ ε : ℝ, 0 < ε → ∀ x ∈ N, zRho F φ x ≠ 0 →
      ‖zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)‖ ≤ K := by
  have hρ0 : 0 < zRho F φ x₀ := lt_of_le_of_ne (by unfold zRho; positivity) (Ne.symm hx₀)
  have hcρ : Continuous (zRho F φ) := (contMDiff_zRho hF hφ).continuous
  have hcF : Continuous fun x => ‖F x‖ := hF.continuous.norm
  set K0 := (‖F x₀‖ + 1) ^ 2 / (zRho F φ x₀ / 2) with hK0
  refine ⟨1 + K0, {x | zRho F φ x₀ / 2 < zRho F φ x} ∩ {x | ‖F x‖ < ‖F x₀‖ + 1}, ?_, ?_⟩
  · refine Filter.inter_mem ((isOpen_lt continuous_const hcρ).mem_nhds ?_)
      ((isOpen_lt hcF continuous_const).mem_nhds ?_)
    · show zRho F φ x₀ / 2 < zRho F φ x₀
      linarith
    · show ‖F x₀‖ < ‖F x₀‖ + 1
      linarith
  · intro ε hε x hxN hx
    obtain ⟨h1, h2⟩ := hxN
    have h1' : zRho F φ x₀ / 2 < zRho F φ x := h1
    have h2' : ‖F x‖ < ‖F x₀‖ + 1 := h2
    have h := ct_bound_global hF himm hLag hφ hdφ hε hx
    set w := zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)
    have hw0 : 0 ≤ ‖w‖ := norm_nonneg _
    have h3 : ‖w‖ ^ 2 * (zRho F φ x₀ / 2) ≤ (‖F x₀‖ + 1) ^ 2 := by
      calc ‖w‖ ^ 2 * (zRho F φ x₀ / 2) ≤ ‖w‖ ^ 2 * zRho F φ x :=
            mul_le_mul_of_nonneg_left h1'.le (sq_nonneg _)
        _ ≤ ‖F x‖ ^ 2 := h
        _ ≤ (‖F x₀‖ + 1) ^ 2 := pow_le_pow_left₀ (norm_nonneg _) h2'.le 2
    have h4 : ‖w‖ ^ 2 ≤ K0 := by
      rw [hK0, le_div_iff₀ (by positivity)]; exact h3
    nlinarith [sq_nonneg (‖w‖ - 1)]

/-- Near a zero of `ζ` the gradient `dF ∇ϑ_ε` is bounded uniformly in `ε`. -/
theorem ct_local_zero (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    {p : M} (hp : zRho F φ p = 0) :
    ∃ K : ℝ, ∃ N ∈ 𝓝 p, ∀ ε : ℝ, 0 < ε → ∀ x ∈ N, zRho F φ x ≠ 0 →
      ‖zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)‖ ≤ K := by
  have hz0 : zRe F p = 0 := by
    have : zRe F p ^ 2 = 0 := by unfold zRho at hp; nlinarith [sq_nonneg (zRe F p), sq_nonneg (φ p)]
    exact pow_eq_zero_iff (two_ne_zero) |>.1 this
  have hφp : φ p = 0 := by
    have : φ p ^ 2 = 0 := by unfold zRho at hp; nlinarith [sq_nonneg (zRe F p), sq_nonneg (φ p)]
    exact pow_eq_zero_iff (two_ne_zero) |>.1 this
  have hFp : F p = 0 := by
    have : ‖F p‖ ^ 2 = 0 := by unfold zRe at hz0; linarith
    exact norm_eq_zero.1 (pow_eq_zero_iff (two_ne_zero) |>.1 this)
  have hpsrc : p ∈ (extChartAt 𝓘(ℝ, Whitney.E n) p).source := mem_extChartAt_source p
  have hy₀ : extChartAt 𝓘(ℝ, Whitney.E n) p p ∈ (extChartAt 𝓘(ℝ, Whitney.E n) p).target :=
    (extChartAt 𝓘(ℝ, Whitney.E n) p).map_source hpsrc
  have hU := isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) p
  have hX := contDiffOn_pic hF p
  have hI := isImmersionAt_pic hF himm p hy₀
  have hL := isLagrangianAt_pic hF hLag p hy₀
  have hXp : pic F p (extChartAt 𝓘(ℝ, Whitney.E n) p p) = 0 := by
    change F ((extChartAt 𝓘(ℝ, Whitney.E n) p).symm (extChartAt 𝓘(ℝ, Whitney.E n) p p)) = 0
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) p).left_inv hpsrc]; exact hFp
  have hφs : ContDiffOn ℝ ∞ (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) p).target :=
    (hφ.comp_contMDiffOn (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) p)).contDiffOn
  have hφh : ∀ y ∈ (extChartAt 𝓘(ℝ, Whitney.E n) p).target, ∀ i,
      Whitney.pd (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm) i y =
        ⟪Whitney.J (pic F p y), Whitney.dX (pic F p) y i⟫ :=
    fun y hy i => zl_pd_height hF hφ hdφ p hy i
  have hφ0 : (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm) (extChartAt 𝓘(ℝ, Whitney.E n) p p) = 0 := by
    simp only [Function.comp_apply, (extChartAt 𝓘(ℝ, Whitney.E n) p).left_inv hpsrc]
    exact hφp
  obtain ⟨c, C, δ, hc, hC, hδ, hδ1, hb⟩ := Whitney.ab_bounds hU hy₀ hX hI hL hXp hφs hφh hφ0
  obtain ⟨m, δ', hm, hδ', hlow⟩ := ct_lower hU hy₀ hX hI
  have hm₀ : 0 < c ^ 2 / 2 := by positivity
  refine ⟨C / m / (c ^ 2 / 2) + C ^ 3 / m / (c ^ 2 / 2) ^ 2,
    (chartAt (Whitney.E n) p).source ∩ (extChartAt 𝓘(ℝ, Whitney.E n) p) ⁻¹'
      Metric.ball (extChartAt 𝓘(ℝ, Whitney.E n) p p) (min δ δ'), ?_, ?_⟩
  · exact Filter.inter_mem (chart_source_mem_nhds _ p)
      ((continuousAt_extChartAt (I := 𝓘(ℝ, Whitney.E n)) p).preimage_mem_nhds
        (Metric.ball_mem_nhds _ (lt_min hδ hδ')))
  · intro ε hε x hxN hx
    obtain ⟨hxsrc, hxball⟩ := hxN
    have hxball' : ‖extChartAt 𝓘(ℝ, Whitney.E n) p x - extChartAt 𝓘(ℝ, Whitney.E n) p p‖ <
        min δ δ' := by
      have := hxball
      rwa [Set.mem_preimage, Metric.mem_ball, dist_eq_norm] at this
    set y := extChartAt 𝓘(ℝ, Whitney.E n) p x with hy
    set y₀ := extChartAt 𝓘(ℝ, Whitney.E n) p p with hy₀def
    have hxδ : ‖y - y₀‖ < δ := lt_of_lt_of_le hxball' (min_le_left _ _)
    have hxδ' : ‖y - y₀‖ < δ' := lt_of_lt_of_le hxball' (min_le_right _ _)
    obtain ⟨hyU, h1, h2, h3, h4, h5⟩ := hb y hxδ
    have hxs : x ∈ (extChartAt 𝓘(ℝ, Whitney.E n) p).source := by
      rw [extChartAt_source_eq_chartAt_source]; exact hxsrc
    have hne : x ≠ p := by rintro rfl; exact hx hp
    have hr : 0 < ‖y - y₀‖ := by
      refine norm_pos_iff.2 (sub_ne_zero.2 fun h => hne ?_)
      exact (extChartAt 𝓘(ℝ, Whitney.E n) p).injOn hxs hpsrc h
    set r := ‖y - y₀‖ with hrdef
    have hlowx := hlow y hxδ'
    have hdX : DifferentiableAt ℝ (pic F p) y :=
      (hX.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hyU)
    -- the bound on `A`
    have hA1 := ct_grad_le hF himm (contMDiff_zRe hF) p hxsrc hm hlowx
    have hA2 : fderiv ℝ (zRe F ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm) y =
        (innerSL ℝ (pic F p y)).comp (fderiv ℝ (pic F p) y) :=
      (Whitney.ab_hasFDerivAt_a (X := pic F p) hdX).fderiv
    have hDa : ‖(innerSL ℝ (pic F p y)).comp (fderiv ℝ (pic F p) y)‖ ≤ C * r * C :=
      (Whitney.ab_norm_da _ _).trans (mul_le_mul h2 h3 (norm_nonneg _) (by positivity))
    rw [hA2] at hA1
    have hA3 := hA1.trans hDa
    -- the bound on `B`
    have hB1 := ct_grad_le hF himm hφ p hxsrc hm hlowx
    have hB3 : m * ‖zl_dF F x (gradFun (indMetric hF himm) φ x)‖ ≤ C * r ^ 2 := hB1.trans h4
    -- the values of `a`, `φ`
    have hφx : φ x = (φ ∘ (extChartAt 𝓘(ℝ, Whitney.E n) p).symm) y := by
      simp only [hy, Function.comp_apply, (extChartAt 𝓘(ℝ, Whitney.E n) p).left_inv hxs]
    have hβ : |φ x| ≤ C * r ^ 3 := by rw [hφx]; exact h5
    have hakey : c ^ 2 / 2 * r ^ 2 ≤ zRe F x := by
      have := pow_le_pow_left₀ (by positivity) h1 2
      have hz : zRe F x = ‖pic F p y‖ ^ 2 / 2 := by
        change ‖F x‖ ^ 2 / 2 = ‖F ((extChartAt 𝓘(ℝ, Whitney.E n) p).symm y)‖ ^ 2 / 2
        rw [hy, (extChartAt 𝓘(ℝ, Whitney.E n) p).left_inv hxs]
      rw [hz]; nlinarith
    have ha0 : 0 < zRe F x := lt_of_lt_of_le (by positivity) hakey
    -- assemble
    rw [ct_dF_grad_ctArg hF himm hφ hε x]
    set A := zl_dF F x (gradFun (indMetric hF himm) (zRe F) x) with hAdef
    set B := zl_dF F x (gradFun (indMetric hF himm) φ x) with hBdef
    have hAle : ‖A‖ ≤ C ^ 2 / m * r := by
      rw [div_mul_eq_mul_div, le_div_iff₀ hm]; nlinarith
    have hBle : ‖B‖ ≤ C / m * r ^ 2 := by
      rw [div_mul_eq_mul_div, le_div_iff₀ hm]; nlinarith
    set α := zRe F x + ε with hα
    have hRpos : 0 < α ^ 2 + φ x ^ 2 := by
      have : 0 < α := by rw [hα]; linarith
      positivity
    rw [norm_smul, Real.norm_of_nonneg (inv_nonneg.2 hRpos.le)]
    have hs : ‖α • B - φ x • A‖ ≤ |α| * ‖B‖ + |φ x| * ‖A‖ :=
      (norm_sub_le _ _).trans (by rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs])
    have hfin := ct_alg_i (a := zRe F x) (α := α) (β := φ x) (p := ‖B‖) (q := ‖A‖) ha0
      (by rw [hα]; linarith) (norm_nonneg _) (norm_nonneg _)
    have hT2 := Whitney.ab_t2 (x := ‖B‖) (K := C / m) (m := c ^ 2 / 2) (r := r) (A := zRe F x)
      (norm_nonneg _) hBle (by positivity) hm₀ hr hakey
    have hT1 := Whitney.ab_t1 (x := |φ x| * ‖A‖) (K := C ^ 3 / m) (m := c ^ 2 / 2) (r := r)
      (A := zRe F x) (by positivity)
      (by
        calc |φ x| * ‖A‖ ≤ (C * r ^ 3) * (C ^ 2 / m * r) :=
              mul_le_mul hβ hAle (norm_nonneg _) (by positivity)
          _ = C ^ 3 / m * r ^ 4 := by ring)
      (by positivity) hm₀ hr hakey
    calc (α ^ 2 + φ x ^ 2)⁻¹ * ‖α • B - φ x • A‖
        ≤ (α ^ 2 + φ x ^ 2)⁻¹ * (|α| * ‖B‖ + |φ x| * ‖A‖) :=
          mul_le_mul_of_nonneg_left hs (inv_nonneg.2 hRpos.le)
      _ ≤ ‖B‖ * (zRe F x)⁻¹ + |φ x| * ‖A‖ * (zRe F x ^ 2)⁻¹ := hfin
      _ ≤ C / m / (c ^ 2 / 2) + C ^ 3 / m / (c ^ 2 / 2) ^ 2 := add_le_add hT2 hT1

/-- A uniform bound on `‖dF ∇ϑ_ε‖` off the zeros of `ζ`, for all `ε > 0`. -/
theorem ct_bound [CompactSpace M] (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ ε : ℝ, 0 < ε → ∀ x : M, zRho F φ x ≠ 0 →
      ‖zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)‖ ≤ K := by
  have h := isCompact_univ (X := M) |>.induction_on
    (p := fun s : Set M => ∃ K : ℝ, ∀ ε : ℝ, 0 < ε → ∀ x ∈ s, zRho F φ x ≠ 0 →
      ‖zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)‖ ≤ K)
    ⟨0, fun ε _ x hx => hx.elim⟩
    (fun s t hst ⟨K, hK⟩ => ⟨K, fun ε hε x hx => hK ε hε x (hst hx)⟩)
    (fun s t ⟨K1, hK1⟩ ⟨K2, hK2⟩ => ⟨max K1 K2, fun ε hε x hx hρ => by
      rcases hx with hx | hx
      · exact (hK1 ε hε x hx hρ).trans (le_max_left _ _)
      · exact (hK2 ε hε x hx hρ).trans (le_max_right _ _)⟩)
    (fun x₀ _ => by
      by_cases hx₀ : zRho F φ x₀ = 0
      · obtain ⟨K, N, hN, hK⟩ := ct_local_zero hF himm hLag hφ hdφ hx₀
        exact ⟨N, by rw [nhdsWithin_univ]; exact hN, K, fun ε hε x hx => hK ε hε x hx⟩
      · obtain ⟨K, N, hN, hK⟩ := ct_local_nonzero hF himm hLag hφ hdφ hx₀
        exact ⟨N, by rw [nhdsWithin_univ]; exact hN, K, fun ε hε x hx => hK ε hε x hx⟩)
  obtain ⟨K, hK⟩ := h
  refine ⟨max K 0, le_max_right _ _, fun ε hε x hx => ?_⟩
  exact (hK ε hε x (Set.mem_univ x) hx).trans (le_max_left _ _)


/-! ### The cross term -/

/-- In dimension `0` the ambient space is trivial. -/
theorem ct_inner_zero (hn : n = 0) (u v : Whitney.Amb n) : ⟪u, v⟫ = 0 := by
  subst hn
  have hu : u = 0 := by
    ext i
    rcases i with i | i <;> exact i.elim0
  rw [hu]; simp

/-- **The cross term.** For a closed Lagrangian immersion with height normalized by `div(JH) = cφ`,
`∫ ⟨JH, dF∇ϑ⟩ = −c ∫ φ ϑ`, `ϑ = arg ζ` (`∇θ = −JH`: this is the paper's `∫⟨∇θ,∇ϑ⟩ = c∫φϑ`). -/
theorem integral_cross_term [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫) {c : ℝ}
    (hnorm : ∀ x, Whitney.flowPot (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) = c * φ x) :
    ∫ x, ⟪Whitney.J (Hg hF himm x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x
        (gradFun (indMetric hF himm) (zArg F φ) x)⟫
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) =
      -c * ∫ x, φ x * zArg F φ x
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) := by
  have hfin := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace
    (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)
  obtain ⟨K, hK0, hK⟩ := ct_bound hF himm hLag hφ hdφ
  have hgood : ∀ᵐ x ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M)
      (indMetric hF himm)), zRho F φ x ≠ 0 ∨ n = 0 := by
    by_cases hn : n = 0
    · exact Filter.Eventually.of_forall fun _ => Or.inr hn
    · exact (ct_ae_ne hF himm (Nat.one_le_iff_ne_zero.2 hn)).mono fun x hx => Or.inl hx
  have hJH : Continuous fun x => ‖Whitney.J (Hg hF himm x)‖ :=
    ((Whitney.J (ν := Fin n)).continuous.comp (contMDiff_Hg hF himm).continuous).norm
  have hL : Tendsto (fun ε : ℝ => ∫ x, ⟪Whitney.J (Hg hF himm x),
        zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)⟫
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)))
      (𝓝[>] 0)
      (𝓝 (∫ x, ⟪Whitney.J (Hg hF himm x),
        zl_dF F x (gradFun (indMetric hF himm) (zArg F φ) x)⟫
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)))) := by
    refine MeasureTheory.tendsto_integral_filter_of_dominated_convergence
      (fun x => ‖Whitney.J (Hg hF himm x)‖ * K) ?_ ?_ ?_ ?_
    · filter_upwards [self_mem_nhdsWithin] with ε hε
      have hε' : (0 : ℝ) < ε := hε
      have hcont : Continuous fun x => ⟪Whitney.J (Hg hF himm x),
          zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)⟫ := by
        have : (fun x => ⟪Whitney.J (Hg hF himm x),
            zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)⟫) =
            tangentSectionAction (I := 𝓘(ℝ, Whitney.E n)) (JHfield hF himm) (ctArg F φ ε) :=
          funext fun x => ct_inner_eq hF himm hLag _ x
        rw [this]
        exact (tangentSectionAction_contMDiff _ (contMDiff_ctArg hF hφ hε')).continuous
      exact hcont.aestronglyMeasurable
    · filter_upwards [self_mem_nhdsWithin] with ε hε
      have hε' : (0 : ℝ) < ε := hε
      filter_upwards [hgood] with x hx
      rcases hx with hx | hn
      · calc ‖⟪Whitney.J (Hg hF himm x),
              zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)⟫‖
            ≤ ‖Whitney.J (Hg hF himm x)‖ *
              ‖zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)‖ :=
              norm_inner_le_norm _ _
          _ ≤ ‖Whitney.J (Hg hF himm x)‖ * K :=
              mul_le_mul_of_nonneg_left (hK ε hε' x hx) (norm_nonneg _)
      · rw [ct_inner_zero hn]
        simp only [norm_zero]
        positivity
    · exact (hJH.mul continuous_const).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    · filter_upwards [hgood] with x hx
      rcases hx with hx | hn
      · exact tendsto_const_nhds.inner (ct_tendsto_grad hF himm hφ hx)
      · simp only [ct_inner_zero hn]
        exact tendsto_const_nhds
  have hR : Tendsto (fun ε : ℝ => ∫ x, φ x * ctArg F φ ε x
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)))
      (𝓝[>] 0)
      (𝓝 (∫ x, φ x * zArg F φ x
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)))) := by
    refine MeasureTheory.tendsto_integral_filter_of_dominated_convergence
      (fun x => |φ x| * Real.pi) ?_ ?_ ?_ ?_
    · filter_upwards [self_mem_nhdsWithin] with ε hε
      have hε' : (0 : ℝ) < ε := hε
      exact (hφ.continuous.mul (contMDiff_ctArg hF hφ hε').continuous).aestronglyMeasurable
    · filter_upwards [self_mem_nhdsWithin] with ε hε
      refine Filter.Eventually.of_forall fun x => ?_
      rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
      exact mul_le_mul_of_nonneg_left (abs_ctArg_le ε x) (abs_nonneg _)
    · exact ((hφ.continuous.abs).mul continuous_const).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    · exact Filter.Eventually.of_forall fun x => (tendsto_ctArg x).const_mul (φ x)
  have hlim2 : Tendsto (fun ε : ℝ => ∫ x, ⟪Whitney.J (Hg hF himm x),
        zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)⟫
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)))
      (𝓝[>] 0)
      (𝓝 (-c * ∫ x, φ x * zArg F φ x
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)))) := by
    refine (hR.const_mul (-c)).congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε hε
    exact (ct_ibp hF himm hLag hφ hnorm (show (0 : ℝ) < ε from hε)).symm
  exact tendsto_nhds_unique hL hlim2

/-- info: 'WhitneyGlobal.integral_cross_term' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms integral_cross_term

/-- info: 'WhitneyGlobal.ct_ibp' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms ct_ibp

/-- info: 'WhitneyGlobal.ct_bound' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms ct_bound

/-- info: 'WhitneyGlobal.ct_measure_finite' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms ct_measure_finite

end WhitneyGlobal
