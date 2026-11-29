import WhitneyGlobal.Pointwise
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Complex.Arg

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# The Korányi angle (Chen–Warren, Theorem 4, first step)

Let `F : M → ℂⁿ` be a Lagrangian immersion with a Legendrian height `φ` (`dφ = ⟨JF, dF ·⟩`) such that
`(½|F|²)² + φ² = R⁴/4`.  The angle `ϑ = arg(½|F|² + iφ)` is smooth with values in `[-π/2, π/2]`, satisfies
`½|F|² = (R²/2) cos ϑ`, `φ = (R²/2) sin ϑ`, and, intrinsically,

* `dϑ(v) = (2/R²) ⟨cos ϑ · JF − sin ϑ · F, dF v⟩`;
* `dF(∇ϑ) = (2/R²)(cos ϑ JF − sin ϑ F)` (the vector `cos ϑ F + sin ϑ JF` is normal, hence its `J`-image
  is tangent, by the Lagrangian condition);
* `|∇ϑ|² = 4 cos ϑ / R²`, and `∇ϑ = 0 ↔ F = 0 ↔ cos ϑ = 0`;
* on a compact manifold `F` vanishes somewhere (at a maximum of `ϑ`).
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator

noncomputable section

namespace WhitneyGlobal

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ} {R : ℝ}

/-- The angle `ϑ = arg(½|F|² + iφ)`. -/
noncomputable def kAngle (F : M → Whitney.Amb n) (φ : M → ℝ) (x : M) : ℝ :=
  Complex.arg (((‖F x‖ ^ 2 / 2 : ℝ) : ℂ) + (φ x : ℂ) * Complex.I)

theorem an_norm_zeta (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    ‖(((‖F x‖ ^ 2 / 2 : ℝ) : ℂ) + (φ x : ℂ) * Complex.I)‖ = R ^ 2 / 2 := by
  have h : ‖(((‖F x‖ ^ 2 / 2 : ℝ) : ℂ) + (φ x : ℂ) * Complex.I)‖ ^ 2 = (R ^ 2 / 2) ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im,
      Complex.ofReal_im, Complex.add_im, Complex.mul_im]
    nlinarith [hK x]
  exact (sq_eq_sq₀ (norm_nonneg _) (by positivity)).1 h

theorem kAngle_polar (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    ‖F x‖ ^ 2 = R ^ 2 * Real.cos (kAngle F φ x) ∧ φ x = R ^ 2 / 2 * Real.sin (kAngle F φ x) := by
  have hn := an_norm_zeta hR hK x
  have h1 := Complex.norm_mul_cos_arg (((‖F x‖ ^ 2 / 2 : ℝ) : ℂ) + (φ x : ℂ) * Complex.I)
  have h2 := Complex.norm_mul_sin_arg (((‖F x‖ ^ 2 / 2 : ℝ) : ℂ) + (φ x : ℂ) * Complex.I)
  rw [hn] at h1 h2
  simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im,
    Complex.ofReal_im, Complex.add_im, Complex.mul_im] at h1 h2
  change R ^ 2 / 2 * Real.cos (kAngle F φ x) = _ at h1
  change R ^ 2 / 2 * Real.sin (kAngle F φ x) = _ at h2
  constructor
  · linarith
  · linarith

theorem kAngle_mem_Icc (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    kAngle F φ x ∈ Set.Icc (-(Real.pi / 2)) (Real.pi / 2) := by
  have h : |kAngle F φ x| ≤ Real.pi / 2 := by
    rw [kAngle, Complex.abs_arg_le_pi_div_two_iff]
    simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im,
      Complex.ofReal_im]
    have := sq_nonneg ‖F x‖
    nlinarith
  exact abs_le.1 h

theorem an_slit (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    (((‖F x‖ ^ 2 / 2 : ℝ) : ℂ) + (φ x : ℂ) * Complex.I) ∈ Complex.slitPlane := by
  rw [Complex.mem_slitPlane_iff]
  simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re, Complex.I_im,
    Complex.ofReal_im, Complex.add_im, Complex.mul_im]
  by_cases h : 0 < ‖F x‖ ^ 2 / 2
  · left; simpa using h
  · right
    have h0 : ‖F x‖ ^ 2 / 2 = 0 := le_antisymm (not_lt.1 h) (by positivity)
    have := hK x
    rw [h0] at this
    intro h'
    simp at h'
    have : φ x = 0 := by simpa using h'
    rw [this] at *
    have : R ^ 4 / 4 > 0 := by positivity
    nlinarith

theorem contMDiff_kAngle (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) (hR : 0 < R)
    (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (kAngle F φ) := by
  have hu := pw_contMDiff_half hF
  have hg : ContDiff ℝ ∞ (fun p : ℝ × ℝ => ((p.1 : ℝ) : ℂ) + (p.2 : ℂ) * Complex.I) :=
    (Complex.ofRealCLM.contDiff.comp contDiff_fst).add
      ((Complex.ofRealCLM.contDiff.comp contDiff_snd).mul contDiff_const)
  have hζ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, ℂ) ∞
      (fun x => (((‖F x‖ ^ 2 / 2 : ℝ) : ℂ) + (φ x : ℂ) * Complex.I)) :=
    hg.contMDiff.comp (hu.prodMk_space hφ)
  intro x
  have hlogC : ContDiffAt ℝ ∞ Complex.log
      (((‖F x‖ ^ 2 / 2 : ℝ) : ℂ) + (φ x : ℂ) * Complex.I) :=
    (Complex.contDiffAt_log (an_slit hR hK x)).restrict_scalars ℝ
  have hlogIm := (Complex.imCLM.contDiff.contDiffAt (x := _)).comp _ hlogC
  have h := hlogIm.contMDiffAt.comp x (hζ x)
  refine h.congr_of_eventuallyEq (Filter.Eventually.of_forall fun z => ?_)
  simp [kAngle, Complex.log_im]

/-! ### The differential of `ϑ` -/

theorem an_hasMFDerivAt_half (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F) (x : M) :
    HasMFDerivAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) (fun p => ‖F p‖ ^ 2 / 2) x
      ((innerSL ℝ (F x)).comp (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) := by
  have hFd : HasMFDerivAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x
      (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x) :=
    (hF.mdifferentiable (by simp) x).hasMFDerivAt
  have h1 : HasFDerivAt (fun w : Whitney.Amb n => ‖w‖ ^ 2 / 2) (innerSL ℝ (F x)) (F x) := by
    have e : (fun w : Whitney.Amb n => ‖w‖ ^ 2 / 2) = fun w => (1 / 2 : ℝ) * ‖w‖ ^ 2 := by
      funext w; ring
    have := ((hasStrictFDerivAt_norm_sq (F x)).hasFDerivAt).const_mul (1 / 2 : ℝ)
    rw [e]
    refine this.congr_fderiv ?_
    ext v
    simp
  exact h1.hasMFDerivAt.comp x hFd

/-- `dθ(v)` as a real number (avoids the `TangentSpace` type of `mfderiv`). -/
def an_d (θ : M → ℝ) (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) : ℝ :=
  mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) θ x v

/-- `dF(v)` as a vector of `ℂⁿ`. -/
def an_dF (F : M → Whitney.Amb n) (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    Whitney.Amb n :=
  mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v

theorem an_mfderiv_congr {f g : M → ℝ} (h : f = g) (x : M) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) f x = mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) g x := by
  subst h; rfl

theorem an_mfderiv_scale {θ : M → ℝ} (hθ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ θ) (G : ℝ → ℝ)
    {G' : ℝ} (x : M) (hG : HasDerivAt G G' (θ x)) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    an_d (fun p => G (θ p)) x v = G' * an_d θ x v := by
  have h := (hG.hasFDerivAt.hasMFDerivAt).comp x ((hθ.mdifferentiable (by simp) x).hasMFDerivAt)
  have h2 : mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) (fun p => G (θ p)) x = _ := h.mfderiv
  unfold an_d
  rw [h2]
  exact mul_comm _ _

/-- The two differentiated polar identities. -/
theorem an_identities (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M)
    (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    ⟪F x, an_dF F x v⟫ = R ^ 2 / 2 * (-Real.sin (kAngle F φ x)) * an_d (kAngle F φ) x v ∧
    ⟪Whitney.J (F x), an_dF F x v⟫ = R ^ 2 / 2 * Real.cos (kAngle F φ x) * an_d (kAngle F φ) x v := by
  have hθ := contMDiff_kAngle hF hφ hR hK
  have hp := fun p => kAngle_polar hR hK p
  have hueq : (fun p => ‖F p‖ ^ 2 / 2) = fun p => R ^ 2 / 2 * Real.cos (kAngle F φ p) :=
    funext fun p => by linarith [(hp p).1]
  have hfeq : φ = fun p => R ^ 2 / 2 * Real.sin (kAngle F φ p) := funext fun p => (hp p).2
  have hGu : HasDerivAt (fun t => R ^ 2 / 2 * Real.cos t)
      (R ^ 2 / 2 * -Real.sin (kAngle F φ x)) (kAngle F φ x) :=
    (Real.hasDerivAt_cos _).const_mul _
  have hGf : HasDerivAt (fun t => R ^ 2 / 2 * Real.sin t)
      (R ^ 2 / 2 * Real.cos (kAngle F φ x)) (kAngle F φ x) :=
    (Real.hasDerivAt_sin _).const_mul _
  constructor
  · have h1 := (an_hasMFDerivAt_half hF x).mfderiv
    have h2 := an_mfderiv_scale hθ (fun t => R ^ 2 / 2 * Real.cos t) x hGu v
    have h3 : an_d (fun p => ‖F p‖ ^ 2 / 2) x v =
        an_d (fun p => R ^ 2 / 2 * Real.cos (kAngle F φ p)) x v := by
      unfold an_d; rw [an_mfderiv_congr hueq x]
      all_goals rfl
    have h4 : an_d (fun p => ‖F p‖ ^ 2 / 2) x v = ⟪F x, an_dF F x v⟫ := by
      unfold an_d an_dF; rw [h1]
      all_goals rfl
    rw [← h4, h3]; exact h2
  · have h2 := an_mfderiv_scale hθ (fun t => R ^ 2 / 2 * Real.sin t) x hGf v
    have h3 : an_d φ x v = an_d (fun p => R ^ 2 / 2 * Real.sin (kAngle F φ p)) x v := by
      unfold an_d; rw [an_mfderiv_congr hfeq x]
      all_goals rfl
    have h5 : ⟪Whitney.J (F x), an_dF F x v⟫ = an_d φ x v := (hdφ x v).symm
    rw [h5, h3]; exact h2

/-- `dϑ(v) = (2/R²) ⟨cos ϑ · JF − sin ϑ · F, dF v⟩`. -/
theorem mfderiv_kAngle (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M)
    (v : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) (kAngle F φ) x v : ℝ) = (2 / R ^ 2) *
      ⟪Real.cos (kAngle F φ x) • Whitney.J (F x) - Real.sin (kAngle F φ x) • F x,
        mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫ := by
  obtain ⟨h1, h2⟩ := an_identities hF hφ hdφ hR hK x v
  show an_d (kAngle F φ) x v = (2 / R ^ 2) *
    ⟪Real.cos (kAngle F φ x) • Whitney.J (F x) - Real.sin (kAngle F φ x) • F x, an_dF F x v⟫
  rw [inner_sub_left, real_inner_smul_left, real_inner_smul_left, h1, h2]
  have hcs := Real.cos_sq_add_sin_sq (kAngle F φ x)
  have hR2 : R ^ 2 ≠ 0 := by positivity
  generalize an_d (kAngle F φ) x v = d at *
  generalize Real.cos (kAngle F φ x) = c at *
  generalize Real.sin (kAngle F φ x) = s at *
  field_simp
  linear_combination (-d) * hcs

/-! ### Tangency of `J`(normal) for a Lagrangian immersion -/

theorem an_exists_tangent (himm : ∀ x, Function.Injective
      (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (x : M) (N : Whitney.Amb n)
    (hN : ∀ v : TangentSpace 𝓘(ℝ, Whitney.E n) x,
      ⟪N, mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫ = 0) :
    ∃ u : TangentSpace 𝓘(ℝ, Whitney.E n) x,
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x u = Whitney.J N := by
  set A : TangentSpace 𝓘(ℝ, Whitney.E n) x →ₗ[ℝ] Whitney.Amb n :=
    (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x).toLinearMap with hAdef
  have hA : Function.Injective A := himm x
  set JA : TangentSpace 𝓘(ℝ, Whitney.E n) x →ₗ[ℝ] Whitney.Amb n :=
    (Whitney.J : Whitney.Amb n →L[ℝ] Whitney.Amb n).toLinearMap ∘ₗ A with hJAdef
  have hJinj : Function.Injective (Whitney.J : Whitney.Amb n →L[ℝ] Whitney.Amb n) :=
    fun a b h => by
      have := congrArg Whitney.J h
      rw [Whitney.J_J, Whitney.J_J] at this
      exact neg_injective this
  have hJA : Function.Injective JA := hJinj.comp hA
  have hdimT : Module.finrank ℝ (TangentSpace 𝓘(ℝ, Whitney.E n) x) = n := by
    change Module.finrank ℝ (Whitney.E n) = n
    exact finrank_euclideanSpace_fin
  have hdimA : Module.finrank ℝ (Whitney.Amb n) = n + n := by
    simp [finrank_euclideanSpace]
  have hfinL : Module.finrank ℝ (LinearMap.range A) = n := by
    rw [LinearMap.finrank_range_of_inj hA, hdimT]
  have hfinK : Module.finrank ℝ (LinearMap.range JA) = n := by
    rw [LinearMap.finrank_range_of_inj hJA, hdimT]
  have hle : LinearMap.range JA ≤ (LinearMap.range A)ᗮ := by
    rintro _ ⟨u, rfl⟩
    rw [Submodule.mem_orthogonal]
    rintro _ ⟨w, rfl⟩
    change ⟪A w, Whitney.J (A u)⟫ = 0
    rw [real_inner_comm]
    exact hLag x u w
  have horth := Submodule.finrank_add_finrank_orthogonal (LinearMap.range A)
  rw [hfinL, hdimA] at horth
  have hEq : LinearMap.range JA = (LinearMap.range A)ᗮ :=
    Submodule.eq_of_le_of_finrank_eq hle (by omega)
  have hNmem : N ∈ (LinearMap.range A)ᗮ := by
    rw [Submodule.mem_orthogonal]
    rintro _ ⟨v, rfl⟩
    rw [real_inner_comm]
    exact hN v
  rw [← hEq] at hNmem
  obtain ⟨u0, hu0⟩ := hNmem
  refine ⟨-u0, ?_⟩
  have h1 : Whitney.J (A u0) = N := hu0
  have h2 : Whitney.J N = -(A u0) := by
    rw [← h1, Whitney.J_J]
  change A (-u0) = _
  rw [map_neg, h2]

/-- The induced metric is `⟨dF ·, dF ·⟩`. -/
theorem an_ind_inner (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (x : M) (v w : TangentSpace 𝓘(ℝ, Whitney.E n) x) :
    (indMetric hF himm).inner x v w =
      ⟪an_dF F x v, an_dF F x w⟫ := rfl

/-- `dF(∇ϑ) = (2/R²)(cos ϑ JF − sin ϑ F)`. -/
theorem mfderiv_gradFun_kAngle (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x
        (gradFun (indMetric hF himm) (kAngle F φ) x) =
      (2 / R ^ 2) • (Real.cos (kAngle F φ x) • Whitney.J (F x) -
        Real.sin (kAngle F φ x) • F x) := by
  set c := Real.cos (kAngle F φ x) with hc
  set s := Real.sin (kAngle F φ x) with hs
  have hnormal : ∀ v : TangentSpace 𝓘(ℝ, Whitney.E n) x,
      ⟪c • F x + s • Whitney.J (F x), an_dF F x v⟫ = 0 := by
    intro v
    obtain ⟨h1, h2⟩ := an_identities hF hφ hdφ hR hK x v
    rw [inner_add_left, real_inner_smul_left, real_inner_smul_left, h1, h2]
    ring
  obtain ⟨u0, hu0⟩ := an_exists_tangent himm hLag x _ hnormal
  have hJN : Whitney.J (c • F x + s • Whitney.J (F x)) = c • Whitney.J (F x) - s • F x := by
    rw [map_add, map_smul, map_smul, Whitney.J_J]
    module
  have hu : mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x ((2 / R ^ 2) • u0) =
      (2 / R ^ 2) • (c • Whitney.J (F x) - s • F x) := by
    rw [map_smul, hu0, hJN]
    all_goals rfl
  suffices h : gradFun (indMetric hF himm) (kAngle F φ) x = (2 / R ^ 2) • u0 by rw [h]; exact hu
  set w := gradFun (indMetric hF himm) (kAngle F φ) x - (2 / R ^ 2) • u0 with hw
  have hu' : an_dF F x ((2 / R ^ 2) • u0) =
      (2 / R ^ 2) • (c • Whitney.J (F x) - s • F x) := hu
  have hzero : ∀ v : TangentSpace 𝓘(ℝ, Whitney.E n) x, (indMetric hF himm).inner x w v = 0 := by
    intro v
    rw [hw, map_sub, sub_apply, inner_gradFun, an_ind_inner, hu']
    have hk : an_d (kAngle F φ) x v = (2 / R ^ 2) *
        ⟪c • Whitney.J (F x) - s • F x, an_dF F x v⟫ := mfderiv_kAngle hF hφ hdφ hR hK x v
    change an_d (kAngle F φ) x v - ⟪(2 / R ^ 2) • (c • Whitney.J (F x) - s • F x), an_dF F x v⟫ = 0
    rw [hk, real_inner_smul_left]
    ring
  by_contra hne
  have hne' : w ≠ 0 := fun h0 => hne (sub_eq_zero.1 h0)
  have hpos := (indMetric hF himm).pos x w hne'
  rw [hzero w] at hpos
  exact lt_irrefl _ hpos

/-- `|∇ϑ|² = 4 cos ϑ / R²`. -/
theorem inner_gradFun_kAngle (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    (indMetric hF himm).inner x (gradFun (indMetric hF himm) (kAngle F φ) x)
        (gradFun (indMetric hF himm) (kAngle F φ) x) =
      4 * Real.cos (kAngle F φ x) / R ^ 2 := by
  have hg : an_dF F x (gradFun (indMetric hF himm) (kAngle F φ) x) =
      (2 / R ^ 2) • (Real.cos (kAngle F φ x) • Whitney.J (F x) -
        Real.sin (kAngle F φ x) • F x) := mfderiv_gradFun_kAngle hF himm hLag hφ hdφ hR hK x
  rw [an_ind_inner, hg, real_inner_self_eq_norm_sq]
  set c := Real.cos (kAngle F φ x)
  set s := Real.sin (kAngle F φ x)
  have hcs : c ^ 2 + s ^ 2 = 1 := by simp [c, s]
  have hpol : ‖F x‖ ^ 2 = R ^ 2 * c := (kAngle_polar hR hK x).1
  have hz : ⟪Whitney.J (F x), F x⟫ = 0 := Whitney.inner_J_self _
  have hn : ‖c • Whitney.J (F x) - s • F x‖ ^ 2 = ‖F x‖ ^ 2 := by
    rw [norm_sub_sq_real, norm_smul, norm_smul, real_inner_smul_left, real_inner_smul_right, hz]
    have hJ : ‖Whitney.J (F x)‖ ^ 2 = ‖F x‖ ^ 2 := Whitney.hz_norm_J _
    have e1 : (‖c‖ * ‖Whitney.J (F x)‖) ^ 2 = c ^ 2 * ‖F x‖ ^ 2 := by
      rw [mul_pow, hJ, Real.norm_eq_abs, sq_abs]
    have e2 : (‖s‖ * ‖F x‖) ^ 2 = s ^ 2 * ‖F x‖ ^ 2 := by
      rw [mul_pow, Real.norm_eq_abs, sq_abs]
    rw [e1, e2]
    simp only [mul_zero]
    linear_combination (‖F x‖ ^ 2) * hcs
  rw [norm_smul, mul_pow, hn, hpol, Real.norm_eq_abs, sq_abs]
  have hR2 : R ^ 2 ≠ 0 := by positivity
  field_simp
  ring

theorem cos_kAngle_eq_zero_iff (hR : 0 < R)
    (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    Real.cos (kAngle F φ x) = 0 ↔ F x = 0 := by
  have hpol := (kAngle_polar hR hK x).1
  have hR2 : R ^ 2 ≠ 0 := by positivity
  constructor
  · intro h
    rw [h, mul_zero] at hpol
    exact norm_eq_zero.1 (pow_eq_zero_iff (two_ne_zero)|>.1 hpol)
  · intro h
    have : R ^ 2 * Real.cos (kAngle F φ x) = 0 := by rw [← hpol, h]; simp
    exact (mul_eq_zero.1 this).resolve_left hR2

theorem gradFun_kAngle_eq_zero_iff (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    gradFun (indMetric hF himm) (kAngle F φ) x = 0 ↔ F x = 0 := by
  constructor
  · intro h
    have h1 := inner_gradFun_kAngle hF himm hLag hφ hdφ hR hK x
    rw [h] at h1
    have h2 : 4 * Real.cos (kAngle F φ x) / R ^ 2 = 0 := by
      rw [← h1]; simp
    have hR2 : R ^ 2 ≠ 0 := by positivity
    have h3 : Real.cos (kAngle F φ x) = 0 := by
      rcases div_eq_zero_iff.1 h2 with h4 | h4
      · linarith
      · exact absurd h4 hR2
    exact (cos_kAngle_eq_zero_iff hR hK x).1 h3
  · intro h
    have h1 := mfderiv_gradFun_kAngle hF himm hLag hφ hdφ hR hK x
    have h2 : (2 / R ^ 2) • (Real.cos (kAngle F φ x) • Whitney.J (F x) -
        Real.sin (kAngle F φ x) • F x) = 0 := by rw [h]; simp
    exact himm x (h1.trans (h2.trans (map_zero _).symm))

/-! ### Zeros exist -/

theorem an_mfderiv_eq_zero_of_max {f : M → ℝ}
    (hf : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ f) {x₀ : M} (hmax : ∀ y, f y ≤ f x₀) :
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) f x₀ = 0 := by
  have hxsrc : x₀ ∈ (extChartAt 𝓘(ℝ, Whitney.E n) x₀).source := mem_extChartAt_source x₀
  have hxt := (extChartAt 𝓘(ℝ, Whitney.E n) x₀).map_source hxsrc
  have hfd : DifferentiableAt ℝ (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x₀).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x₀ x₀) :=
    ((hf.comp_contMDiffOn (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) x₀)).contDiffOn.contDiffAt
      ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) x₀).mem_nhds hxt)).differentiableAt
      (by simp)
  have hloc : IsLocalMax (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x₀).symm)
      (extChartAt 𝓘(ℝ, Whitney.E n) x₀ x₀) := by
    refine Filter.Eventually.of_forall fun y => ?_
    change f ((extChartAt 𝓘(ℝ, Whitney.E n) x₀).symm y) ≤
      f ((extChartAt 𝓘(ℝ, Whitney.E n) x₀).symm (extChartAt 𝓘(ℝ, Whitney.E n) x₀ x₀))
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) x₀).left_inv hxsrc]
    exact hmax _
  have hz := hloc.fderiv_eq_zero
  have hcong : f =ᶠ[𝓝 x₀]
      (f ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x₀).symm) ∘ (extChartAt 𝓘(ℝ, Whitney.E n) x₀) := by
    filter_upwards [(isOpen_extChartAt_source (I := 𝓘(ℝ, Whitney.E n)) x₀).mem_nhds hxsrc]
      with z hz
    change f z = f ((extChartAt 𝓘(ℝ, Whitney.E n) x₀).symm ((extChartAt 𝓘(ℝ, Whitney.E n) x₀) z))
    rw [(extChartAt 𝓘(ℝ, Whitney.E n) x₀).left_inv hz]
  rw [hcong.mfderiv_eq]
  have hφ : MDifferentiableAt 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n)
      (extChartAt 𝓘(ℝ, Whitney.E n) x₀) x₀ := mdifferentiableAt_extChartAt (mem_chart_source _ x₀)
  have hchain := mfderiv_comp x₀ (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ, Whitney.E n))
    (I'' := 𝓘(ℝ)) hfd.mdifferentiableAt hφ
  rw [hchain, mfderiv_eq_fderiv, hz]
  exact ContinuousLinearMap.zero_comp _

/-- The zero set is nonempty (`ϑ` attains its maximum at a critical point). -/
theorem exists_zero [CompactSpace M] [Nonempty M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) :
    ∃ x, F x = 0 := by
  have hθ := contMDiff_kAngle hF hφ hR hK
  obtain ⟨x₀, -, hx₀⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hθ.continuous.continuousOn
  have hmax : ∀ y, kAngle F φ y ≤ kAngle F φ x₀ := fun y => isMaxOn_iff.1 hx₀ y (Set.mem_univ y)
  refine ⟨x₀, (gradFun_kAngle_eq_zero_iff hF himm hLag hφ hdφ hR hK x₀).1 ?_⟩
  exact gradFun_eq_zero_of_mfderiv_eq_zero _ _ (an_mfderiv_eq_zero_of_max hθ hmax)

/-- info: 'WhitneyGlobal.kAngle_polar' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms kAngle_polar

/-- info: 'WhitneyGlobal.kAngle_mem_Icc' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms kAngle_mem_Icc

/-- info: 'WhitneyGlobal.contMDiff_kAngle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms contMDiff_kAngle

/-- info: 'WhitneyGlobal.mfderiv_kAngle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms mfderiv_kAngle

/-- info: 'WhitneyGlobal.mfderiv_gradFun_kAngle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms mfderiv_gradFun_kAngle

/-- info: 'WhitneyGlobal.inner_gradFun_kAngle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms inner_gradFun_kAngle

/-- info: 'WhitneyGlobal.gradFun_kAngle_eq_zero_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms gradFun_kAngle_eq_zero_iff

/-- info: 'WhitneyGlobal.cos_kAngle_eq_zero_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms cos_kAngle_eq_zero_iff

/-- info: 'WhitneyGlobal.exists_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exists_zero

end WhitneyGlobal
