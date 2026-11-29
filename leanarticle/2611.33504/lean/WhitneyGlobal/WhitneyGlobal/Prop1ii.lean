import WhitneyGlobal.ConcentrationM

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# Proposition 1(ii) of Chen–Warren (assembly), `n = 2`

For a closed Lagrangian immersion `F : M → ℂ²` with Legendrian height `φ` normalized by `div(JH) = cφ`:
`ζ = ½|F|² + iφ` has finitely many zeros, `(c/2) ∫ φ ϑ = ∫ |∇ϑ|² + 2π k` (`ϑ = arg ζ`, `k` the number
of zeros), and `φ ϑ ≥ 0`.

The proof integrates the regularized identity `∫ Δu_ε = 0` (`integral_lap_uEps`, `lap_uEps_eq`), lets
`ε → 0⁺` using dominated convergence (`|dF∇ϑ| ≤ K` off the zeros, from `ct_bound`), the concentration
`∫ concM ε → 4πk` (`tendsto_integral_concM`) and the cross term `integral_cross_term`.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open Filter MeasureTheory
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator DifferentialGeometry.Integral.DivergenceTheorem
  DifferentialGeometry.Integral.Measure

noncomputable section

namespace WhitneyGlobal

/-- `arg` has the sign of the imaginary part. -/
theorem p1_sign (a b : ℝ) : 0 ≤ b * Complex.arg ((a : ℂ) + (b : ℂ) * Complex.I) := by
  have him : ((a : ℂ) + (b : ℂ) * Complex.I).im = b := by simp
  rcases lt_trichotomy b 0 with h | h | h
  · have := Complex.arg_neg_iff.2 (show ((a : ℂ) + (b : ℂ) * Complex.I).im < 0 by rw [him]; exact h)
    nlinarith
  · simp [h]
  · have := Complex.arg_nonneg_iff.2
      (show 0 ≤ ((a : ℂ) + (b : ℂ) * Complex.I).im by rw [him]; exact h.le)
    positivity

section Two

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E 2) M]
  [IsManifold 𝓘(ℝ, Whitney.E 2) ∞ M] [T2Space M] {F : M → Whitney.Amb 2} {φ : M → ℝ}

local instance p1_ms : MeasurableSpace M := borel M
local instance p1_bs : BorelSpace M := ⟨rfl⟩

/-- `|∇ϑ|²_g`. -/
def p1_N (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (φ : M → ℝ) (x : M) : ℝ :=
  (indMetric hF himm).inner x (gradFun (indMetric hF himm) (zArg F φ) x)
    (gradFun (indMetric hF himm) (zArg F φ) x)

/-- `⟨JH, dF ∇ϑ⟩`. -/
def p1_C (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (φ : M → ℝ) (x : M) : ℝ :=
  ⟪Whitney.J (Hg hF himm x), mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x
    (gradFun (indMetric hF himm) (zArg F φ) x)⟫

/-- `|∇ϑ_ε|²_g`. -/
def p1_Ne (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (φ : M → ℝ) (ε : ℝ) (x : M) : ℝ :=
  (indMetric hF himm).inner x (gradFun (indMetric hF himm) (ctArg F φ ε) x)
    (gradFun (indMetric hF himm) (ctArg F φ ε) x)

/-- `⟨JH, dF ∇ϑ_ε⟩`. -/
def p1_Ce (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (φ : M → ℝ) (ε : ℝ) (x : M) : ℝ :=
  ⟪Whitney.J (Hg hF himm x), zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)⟫

/-- The regularized integrand `(ρ/(ρ+ε²)) (2|∇ϑ|² + ⟨JH, dF∇ϑ⟩)`. -/
def p1_f (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (φ : M → ℝ) (ε : ℝ) (x : M) : ℝ :=
  zRho F φ x / (zRho F φ x + ε ^ 2) * (2 * p1_N hF himm φ x + p1_C hF himm φ x)

theorem p1_N_eq (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (φ : M → ℝ) (x : M) :
    p1_N hF himm φ x = ‖zl_dF F x (gradFun (indMetric hF himm) (zArg F φ) x)‖ ^ 2 :=
  zl_ind_inner hF himm x _

theorem p1_Ne_eq (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (φ : M → ℝ) (ε : ℝ) (x : M) :
    p1_Ne hF himm φ ε x = ‖zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)‖ ^ 2 :=
  zl_ind_inner hF himm x _

/-- A sequence `ε_k = 1/(k+1) → 0⁺`. -/
theorem p1_seq : Tendsto (fun k : ℕ => 1 / ((k : ℝ) + 1)) atTop (𝓝[>] (0 : ℝ)) :=
  tendsto_nhdsWithin_iff.2 ⟨tendsto_one_div_add_atTop_nhds_zero_nat,
    Eventually.of_forall fun k => by show (0 : ℝ) < 1 / ((k : ℝ) + 1); positivity⟩

theorem p1_meas_N [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ) :
    AEStronglyMeasurable (p1_N hF himm φ)
      (riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E 2)) (M := M) (indMetric hF himm)) := by
  refine aestronglyMeasurable_of_tendsto_ae (u := atTop)
    (f := fun k : ℕ => p1_Ne hF himm φ (1 / ((k : ℝ) + 1))) (g := p1_N hF himm φ) (fun k => ?_) ?_
  · exact (cm_contMDiff_N _ (contMDiff_ctArg hF hφ (by positivity))).continuous.aestronglyMeasurable
  · filter_upwards [ct_ae_ne (φ := φ) hF himm (by norm_num)] with x hx
    have h2 := ((ct_tendsto_grad hF himm hφ hx).norm.pow 2).comp p1_seq
    rw [p1_N_eq]
    exact Tendsto.congr (fun k => (p1_Ne_eq hF himm φ _ x).symm) h2

theorem p1_meas_C [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ, Whitney.Amb 2) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E 2) 𝓘(ℝ) ∞ φ) :
    AEStronglyMeasurable (p1_C hF himm φ)
      (riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E 2)) (M := M) (indMetric hF himm)) := by
  refine aestronglyMeasurable_of_tendsto_ae (u := atTop)
    (f := fun k : ℕ => p1_Ce hF himm φ (1 / ((k : ℝ) + 1))) (g := p1_C hF himm φ) (fun k => ?_) ?_
  · have hε : (0 : ℝ) < 1 / ((k : ℝ) + 1) := by positivity
    have : p1_Ce hF himm φ (1 / ((k : ℝ) + 1)) =
        tangentSectionAction (I := 𝓘(ℝ, Whitney.E 2)) (JHfield hF himm)
          (ctArg F φ (1 / ((k : ℝ) + 1))) :=
      funext fun x => ct_inner_eq hF himm hLag _ x
    rw [this]
    exact (tangentSectionAction_contMDiff _ (contMDiff_ctArg hF hφ hε)).continuous.aestronglyMeasurable
  · filter_upwards [ct_ae_ne (φ := φ) hF himm (by norm_num)] with x hx
    have h3 : Tendsto (fun ε : ℝ => ⟪Whitney.J (Hg hF himm x),
        zl_dF F x (gradFun (indMetric hF himm) (ctArg F φ ε) x)⟫) (𝓝[>] 0)
        (𝓝 ⟪Whitney.J (Hg hF himm x),
          zl_dF F x (gradFun (indMetric hF himm) (zArg F φ) x)⟫) :=
      tendsto_const_nhds.inner (ct_tendsto_grad hF himm hφ hx)
    exact h3.comp p1_seq

end Two

section Gen

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ}

local instance p1_ms' : MeasurableSpace M := borel M
local instance p1_bs' : BorelSpace M := ⟨rfl⟩

/-- **Proposition 1(ii).** `n = 2`: for a closed Lagrangian immersion with Legendrian height normalized by
`div(JH) = c φ`, `ζ` has finitely many zeros, `(c/2) ∫ φ ϑ = ∫ |∇ϑ|² + 2π k` with `k` the number of zeros of `ζ`,
and `φ ϑ ≥ 0`. -/
theorem prop1_ii [CompactSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F) (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hn : n = 2) {c : ℝ}
    (hnorm : ∀ x, Whitney.flowPot (pic F x) (extChartAt 𝓘(ℝ, Whitney.E n) x x) = c * φ x) :
    {x : M | zRho F φ x = 0}.Finite ∧
    c / 2 * ∫ x, φ x * zArg F φ x
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) =
      ∫ x, (indMetric hF himm).inner x (gradFun (indMetric hF himm) (zArg F φ) x)
          (gradFun (indMetric hF himm) (zArg F φ) x)
          ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E n)) (M := M) (indMetric hF himm)) +
        2 * Real.pi * Nat.card {x : M // zRho F φ x = 0} ∧
    ∀ x, 0 ≤ φ x * zArg F φ x := by
  subst hn
  refine ⟨?_, ?_, fun x => p1_sign _ _⟩
  · refine (finite_zeros hF himm).subset fun x hx => ?_
    have hx' : zRho F φ x = 0 := hx
    have h0 : zRe F x = 0 := by
      unfold zRho at hx'; nlinarith [sq_nonneg (zRe F x), sq_nonneg (φ x)]
    have : ‖F x‖ ^ 2 = 0 := by unfold zRe at h0; linarith
    simpa using this
  set μ := riemannianVolumeMeasure (I := 𝓘(ℝ, Whitney.E 2)) (M := M) (indMetric hF himm) with hμ
  have hfin : IsFiniteMeasure μ := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace
    (I := 𝓘(ℝ, Whitney.E 2)) (M := M) (indMetric hF himm)
  have hae : ∀ᵐ x ∂μ, zRho F φ x ≠ 0 := ct_ae_ne hF himm (by norm_num)
  obtain ⟨K, hK0, hK⟩ := ct_bound hF himm hLag hφ hdφ
  have hKz : ∀ x, zRho F φ x ≠ 0 →
      ‖zl_dF F x (gradFun (indMetric hF himm) (zArg F φ) x)‖ ≤ K := fun x hx =>
    le_of_tendsto (ct_tendsto_grad hF himm hφ hx).norm
      (by filter_upwards [self_mem_nhdsWithin] with ε hε; exact hK ε hε x hx)
  have hJHc : Continuous fun x => Whitney.J (Hg hF himm x) :=
    (Whitney.J (ν := Fin 2)).continuous.comp (contMDiff_Hg hF himm).continuous
  obtain ⟨Hb, hHb⟩ := isCompact_univ.exists_bound_of_continuousOn hJHc.continuousOn
  -- bounds on N and C off the zeros
  have hNb : ∀ x, zRho F φ x ≠ 0 → |p1_N hF himm φ x| ≤ K ^ 2 := fun x hx => by
    rw [p1_N_eq, abs_of_nonneg (sq_nonneg _)]
    exact pow_le_pow_left₀ (norm_nonneg _) (hKz x hx) 2
  have hCb : ∀ x, zRho F φ x ≠ 0 → |p1_C hF himm φ x| ≤ Hb * K := fun x hx => by
    have h1 : |p1_C hF himm φ x| ≤ ‖Whitney.J (Hg hF himm x)‖ *
        ‖zl_dF F x (gradFun (indMetric hF himm) (zArg F φ) x)‖ := by
      have := norm_inner_le_norm (𝕜 := ℝ) (Whitney.J (Hg hF himm x))
        (zl_dF F x (gradFun (indMetric hF himm) (zArg F φ) x))
      simpa [p1_C, zl_dF] using this
    exact h1.trans (mul_le_mul (hHb x (Set.mem_univ x)) (hKz x hx) (norm_nonneg _)
      ((norm_nonneg _).trans (hHb x (Set.mem_univ x))))
  have hmN := p1_meas_N hF himm hφ
  have hmC := p1_meas_C hF himm hLag hφ
  have hintN : Integrable (p1_N hF himm φ) μ :=
    Integrable.mono' (integrable_const (K ^ 2)) hmN
      (hae.mono fun x hx => by rw [Real.norm_eq_abs]; exact hNb x hx)
  have hintC : Integrable (p1_C hF himm φ) μ :=
    Integrable.mono' (integrable_const (Hb * K)) hmC
      (hae.mono fun x hx => by rw [Real.norm_eq_abs]; exact hCb x hx)
  have hmQ : AEStronglyMeasurable (fun x => 2 * p1_N hF himm φ x + p1_C hF himm φ x) μ :=
    (hmN.const_mul 2).add hmC
  set C0 : ℝ := 2 * K ^ 2 + Hb * K with hC0
  have hQb : ∀ x, zRho F φ x ≠ 0 → |2 * p1_N hF himm φ x + p1_C hF himm φ x| ≤ C0 := fun x hx => by
    have h1 := hNb x hx
    have h2 := hCb x hx
    rw [abs_le] at *
    constructor <;> linarith [h1.1, h1.2, h2.1, h2.2]
  -- factor bounds
  have hρ0 : ∀ x : M, 0 ≤ zRho F φ x := fun x => cm_zRho_nonneg x
  have hfac_nn : ∀ {ε : ℝ}, 0 < ε → ∀ x : M, 0 ≤ zRho F φ x / (zRho F φ x + ε ^ 2) := fun {ε} hε x =>
    div_nonneg (hρ0 x) (add_pos_of_nonneg_of_pos (hρ0 x) (by positivity)).le
  have hfac_le : ∀ {ε : ℝ}, 0 < ε → ∀ x : M, zRho F φ x / (zRho F φ x + ε ^ 2) ≤ 1 :=
    fun {ε} hε x => (div_le_one (add_pos_of_nonneg_of_pos (hρ0 x) (by positivity))).2
      (by linarith [sq_nonneg ε])
  have hfac_cont : ∀ {ε : ℝ}, 0 < ε →
      Continuous fun x : M => zRho F φ x / (zRho F φ x + ε ^ 2) := fun {ε} hε =>
    (contMDiff_zRho hF hφ).continuous.div ((contMDiff_zRho hF hφ).continuous.add continuous_const)
      (fun x => (add_pos_of_nonneg_of_pos (hρ0 x) (by positivity)).ne')
  have hmf : ∀ {ε : ℝ}, 0 < ε → AEStronglyMeasurable (p1_f hF himm φ ε) μ := fun {ε} hε =>
    (hfac_cont hε).aestronglyMeasurable.mul hmQ
  have hbf : ∀ {ε : ℝ}, 0 < ε → ∀ᵐ x ∂μ, ‖p1_f hF himm φ ε x‖ ≤ C0 := fun {ε} hε =>
    hae.mono fun x hx => by
      unfold p1_f
      rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg (hfac_nn hε x)]
      calc _ ≤ 1 * |2 * p1_N hF himm φ x + p1_C hF himm φ x| :=
            mul_le_mul_of_nonneg_right (hfac_le hε x) (abs_nonneg _)
        _ ≤ C0 := by rw [one_mul]; exact hQb x hx
  have hintf : ∀ {ε : ℝ}, 0 < ε → Integrable (p1_f hF himm φ ε) μ := fun {ε} hε =>
    Integrable.mono' (integrable_const C0) (hmf hε) (hbf hε)
  -- concentration integrability
  obtain ⟨B, hB⟩ := isCompact_univ.exists_bound_of_continuousOn
    (f := fun x => ‖F x‖ ^ 2) ((hF.continuous.norm.pow 2).continuousOn)
  have hintc : ∀ {ε : ℝ}, 0 < ε → Integrable (concM hF himm φ ε) μ := fun {ε} hε => by
    refine Integrable.mono' (integrable_const (2 * |B| / ε ^ 2))
      (cm_measurable_concM hF himm hφ ε).aestronglyMeasurable (ae_of_all _ fun x => ?_)
    rw [Real.norm_of_nonneg (cm_concM_nonneg hF himm ε x)]
    refine (cm_concM_le hF himm hLag hφ hdφ hε x).trans ?_
    have hx : ‖F x‖ ^ 2 ≤ |B| := by
      have := hB x (Set.mem_univ x)
      rw [Real.norm_of_nonneg (sq_nonneg _)] at this
      exact this.trans (le_abs_self _)
    have hε2 : 0 < ε ^ 2 := by positivity
    have hd : 0 < (zRho F φ x + ε ^ 2) ^ 2 := by have := hρ0 x; positivity
    rw [div_le_div_iff₀ hd hε2]
    have h3 : ε ^ 2 * ε ^ 2 ≤ (zRho F φ x + ε ^ 2) ^ 2 := by nlinarith [hρ0 x]
    have h4 : 0 ≤ |B| := abs_nonneg _
    nlinarith [mul_le_mul_of_nonneg_left hx hε2.le, mul_le_mul_of_nonneg_left h3 h4]
  -- the regularized identity
  have hid : ∀ {ε : ℝ}, 0 < ε →
      ∫ x, p1_f hF himm φ ε x ∂μ + ∫ x, concM hF himm φ ε x ∂μ = 0 := fun {ε} hε => by
    rw [← integral_add (hintf hε) (hintc hε)]
    rw [← integral_lap_uEps hF himm hφ hε]
    refine integral_congr_ae (hae.mono fun x hx => ?_)
    exact (lap_uEps_eq hF himm hLag hφ hdφ rfl hε hx).symm
  -- limits
  have hA : Tendsto (fun ε : ℝ => ∫ x, p1_f hF himm φ ε x ∂μ) (𝓝[>] 0)
      (𝓝 (∫ x, (2 * p1_N hF himm φ x + p1_C hF himm φ x) ∂μ)) := by
    refine tendsto_integral_filter_of_dominated_convergence (fun _ => C0) ?_ ?_
      (integrable_const _) ?_
    · filter_upwards [self_mem_nhdsWithin] with ε hε
      exact hmf (show (0 : ℝ) < ε from hε)
    · filter_upwards [self_mem_nhdsWithin] with ε hε
      exact hbf (show (0 : ℝ) < ε from hε)
    · filter_upwards [hae] with x hx
      have hc : ContinuousAt (fun ε : ℝ => zRho F φ x / (zRho F φ x + ε ^ 2)) 0 :=
        ContinuousAt.div continuousAt_const (continuousAt_const.add (continuousAt_id.pow 2))
          (by simpa using hx)
      have h1 : Tendsto (fun ε : ℝ => zRho F φ x / (zRho F φ x + ε ^ 2)) (𝓝[>] 0) (𝓝 1) := by
        have := hc.tendsto.mono_left (nhdsWithin_le_nhds (s := Set.Ioi (0 : ℝ)))
        simpa [div_self hx] using this
      have h2 := h1.mul_const (2 * p1_N hF himm φ x + p1_C hF himm φ x)
      rw [one_mul] at h2
      exact h2
  have hB' := tendsto_integral_concM hF himm hLag hφ hdφ (rfl : (2 : ℕ) = 2)
  have hsum := hA.add hB'
  have hz : Tendsto (fun ε : ℝ => ∫ x, p1_f hF himm φ ε x ∂μ + ∫ x, concM hF himm φ ε x ∂μ)
      (𝓝[>] 0) (𝓝 0) := by
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε hε
    exact (hid (show (0 : ℝ) < ε from hε)).symm
  have hlim := tendsto_nhds_unique hsum hz
  rw [integral_add (hintN.const_mul 2) hintC, integral_const_mul] at hlim
  have hcross : ∫ x, p1_C hF himm φ x ∂μ = -c * ∫ x, φ x * zArg F φ x ∂μ :=
    integral_cross_term hF himm hLag hφ hdφ hnorm
  rw [hcross] at hlim
  show c / 2 * ∫ x, φ x * zArg F φ x ∂μ = ∫ x, p1_N hF himm φ x ∂μ + _
  linarith

end Gen

/-- info: 'WhitneyGlobal.prop1_ii' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms prop1_ii

end WhitneyGlobal
