import Whitney.ExactSymplectic
import Mathlib.Analysis.Calculus.ParametricIntervalIntegral
import Mathlib.Analysis.Calculus.FDeriv.Symmetric
import Mathlib.Analysis.Calculus.Gradient.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# Hamiltonian isotopies are exact; tori and their dilations are not Hamiltonian isotopic

If `Φ : ℝ × ℂⁿ → ℂⁿ` is smooth with `Φ(0, ·) = id` and `∂ₜΦ = J ∇Hₜ ∘ Φ` for a smooth `H`, then
`Φₜ*λ₀ = λ₀ + dS` with `S = ∫₀ᵗ (½⟨JΦ, ∂ₜΦ⟩ − Hₛ ∘ Φₛ) ds` (Cartan's formula, in coordinates).
Combined with `torusN_not_exact_symplectic_dilate` this gives Proposition 2(iii) of Chen–Warren in its
Hamiltonian-isotopy form.
-/

set_option autoImplicit false

open Real

open scoped InnerProductSpace RealInnerProductSpace ContDiff Interval

noncomputable section

namespace Whitney

variable {ν : Type*} [Fintype ν]

/-- Differentiation under the integral sign for a smooth `h(s, w)`, in the `w` variable. -/
theorem hi_hasFDerivAt_primitive {h : ℝ × AmbI ν → ℝ} (hh : ContDiff ℝ ∞ h) (t : ℝ) (z : AmbI ν) :
    HasFDerivAt (fun w => ∫ s in (0:ℝ)..t, h (s, w))
      (∫ s in (0:ℝ)..t, (fderiv ℝ h (s, z)).comp (ContinuousLinearMap.inr ℝ ℝ (AmbI ν))) z := by
  have hd : Differentiable ℝ h := hh.differentiable (by simp)
  have hcf : Continuous (fderiv ℝ h) := hh.continuous_fderiv (by simp)
  have hK : IsCompact (Set.uIcc (0:ℝ) t ×ˢ Metric.closedBall z 1) :=
    isCompact_uIcc.prod (isCompact_closedBall z 1)
  obtain ⟨C, hC⟩ := hK.exists_bound_of_continuousOn hcf.continuousOn
  have hcont : ∀ x : AmbI ν, Continuous fun s : ℝ => h (s, x) := fun x =>
    hh.continuous.comp (continuous_id.prodMk continuous_const)
  refine intervalIntegral.hasFDerivAt_integral_of_dominated_of_fderiv_le
    (F := fun x s => h (s, x))
    (F' := fun x s => (fderiv ℝ h (s, x)).comp (ContinuousLinearMap.inr ℝ ℝ (AmbI ν)))
    (bound := fun _ => C * ‖ContinuousLinearMap.inr ℝ ℝ (AmbI ν)‖)
    (Metric.closedBall_mem_nhds z one_pos) ?_ ?_ ?_ ?_ ?_ ?_
  · exact Filter.Eventually.of_forall fun x => (hcont x).aestronglyMeasurable
  · exact (hcont z).intervalIntegrable _ _
  · exact ((hcf.comp (continuous_id.prodMk continuous_const)).clm_comp
      continuous_const).aestronglyMeasurable
  · refine Filter.Eventually.of_forall fun s hs x hx => ?_
    refine (ContinuousLinearMap.opNorm_comp_le _ _).trans
      (mul_le_mul_of_nonneg_right ?_ (norm_nonneg _))
    exact hC _ ⟨Set.uIoc_subset_uIcc hs, hx⟩
  · exact intervalIntegrable_const
  · refine Filter.Eventually.of_forall fun s _ x _ => ?_
    exact (hd (s, x)).hasFDerivAt.comp x (hasFDerivAt_prodMk_right s x)


/-- **Hamiltonian isotopies are exact.** If `Φ : ℝ × ℂⁿ → ℂⁿ` is smooth, `Φ(0, ·) = id`, and
`∂ₜΦ(t, z) = J ∇H_t(Φ(t, z))` for a smooth Hamiltonian `H : ℝ × ℂⁿ → ℝ`, then for every `t` there is a
differentiable `S` with `Φₜ*λ₀ = λ₀ + dS`. -/
theorem exact_of_hamiltonian_isotopy {Φ : ℝ × AmbI ν → AmbI ν} {H : ℝ × AmbI ν → ℝ}
    (hΦ : ContDiff ℝ ∞ Φ) (hH : ContDiff ℝ ∞ H) (h0 : ∀ z, Φ (0, z) = z)
    (hflow : ∀ t z, HasDerivAt (fun s => Φ (s, z)) (J (gradient (fun w => H (t, w)) (Φ (t, z)))) t)
    (t : ℝ) :
    ∃ S : AmbI ν → ℝ, (∀ z, DifferentiableAt ℝ S z) ∧
      ∀ z v, lam0 (Φ (t, z)) (fderiv ℝ (fun w => Φ (t, w)) z v) = lam0 z v + fderiv ℝ S z v := by
  have hΦd : Differentiable ℝ Φ := hΦ.differentiable (by simp)
  have hHd : Differentiable ℝ H := hH.differentiable (by simp)
  have hΦ' : ContDiff ℝ ∞ (fderiv ℝ Φ) := hΦ.fderiv_right (by simp)
  have hΦ'd : Differentiable ℝ (fderiv ℝ Φ) := hΦ'.differentiable (by simp)
  have hsymm : ∀ x u w, fderiv ℝ (fderiv ℝ Φ) x u w = fderiv ℝ (fderiv ℝ Φ) x w u := fun x u w =>
    (hΦ.contDiffAt.isSymmSndFDerivAt (by rw [minSmoothness_of_isRCLikeNormedField]; exact (show ((2:ℕ∞):ℕ∞ω) ≤ ((⊤:ℕ∞):ℕ∞ω) from WithTop.coe_le_coe.mpr le_top))) u w
  set B : ℝ × AmbI ν → AmbI ν := fun x => fderiv ℝ Φ x (1, 0) with hB
  have hBc : ContDiff ℝ ∞ B := hΦ'.clm_apply contDiff_const
  have hΦt : ∀ s z, HasDerivAt (fun r => Φ (r, z)) (B (s, z)) s := by
    intro s z
    have := (hΦd (s, z)).hasFDerivAt.comp_hasDerivAt s
      ((hasDerivAt_id s).prodMk (hasDerivAt_const s z))
    exact this
  have hBflow : ∀ s z, B (s, z) = J (gradient (fun w => H (s, w)) (Φ (s, z))) :=
    fun s z => (hΦt s z).unique (hflow s z)
  have hHg : ∀ s y w, fderiv ℝ H (s, y) (0, w) = ⟪gradient (fun w => H (s, w)) y, w⟫ := by
    intro s y w
    rw [gradient, InnerProductSpace.toDual_symm_apply]
    have := (hHd (s, y)).hasFDerivAt.comp y (hasFDerivAt_prodMk_right s y)
    rw [show fderiv ℝ (fun w => H (s, w)) y = _ from this.fderiv]
    simp
  set h : ℝ × AmbI ν → ℝ := fun x => (1/2 : ℝ) • ⟪J (Φ x), B x⟫ - H (x.1, Φ x) with hhdef
  have hhc : ContDiff ℝ ∞ h := by
    have eJ : ContDiff ℝ ∞ (fun x : ℝ × AmbI ν => J (Φ x)) := (ContinuousLinearMap.contDiff (J : AmbI ν →L[ℝ] AmbI ν)).comp hΦ
    have e1 : ContDiff ℝ ∞ (fun x : ℝ × AmbI ν => ⟪J (Φ x), B x⟫) :=
      ContDiff.inner ℝ eJ hBc
    have e2 : ContDiff ℝ ∞ (fun x : ℝ × AmbI ν => H (x.1, Φ x)) :=
      hH.comp (contDiff_fst.prodMk hΦ)
    exact (e1.const_smul (1/2 : ℝ)).sub e2
  have hcf : Continuous (fderiv ℝ h) := hhc.continuous_fderiv (by simp)
  refine ⟨fun w => ∫ s in (0:ℝ)..t, h (s, w),
    fun z => (hi_hasFDerivAt_primitive hhc t z).differentiableAt, ?_⟩
  intro z v
  have hcont : Continuous fun s : ℝ => fderiv ℝ h (s, z) (0, v) :=
    (hcf.comp (continuous_id.prodMk continuous_const)).clm_apply continuous_const
  have hAfd : ∀ x, HasFDerivAt (fun y => fderiv ℝ Φ y (0, v))
      ((ContinuousLinearMap.apply ℝ (AmbI ν) ((0:ℝ), v)).comp (fderiv ℝ (fderiv ℝ Φ) x)) x :=
    fun x => (ContinuousLinearMap.apply ℝ (AmbI ν) ((0:ℝ), v)).hasFDerivAt.comp x (hΦ'd x).hasFDerivAt
  have hBfd : ∀ x, HasFDerivAt B
      ((ContinuousLinearMap.apply ℝ (AmbI ν) ((1:ℝ), (0 : AmbI ν))).comp (fderiv ℝ (fderiv ℝ Φ) x)) x :=
    fun x => (ContinuousLinearMap.apply ℝ (AmbI ν) ((1:ℝ), (0 : AmbI ν))).hasFDerivAt.comp x
      (hΦ'd x).hasFDerivAt
  have hkey : ∀ s, HasDerivAt (fun r => (1/2 : ℝ) • ⟪J (Φ (r, z)), fderiv ℝ Φ (r, z) (0, v)⟫)
      (fderiv ℝ h (s, z) (0, v)) s := by
    intro s
    have hγ : HasDerivAt (fun r : ℝ => (r, z)) ((1:ℝ), (0 : AmbI ν)) s :=
      (hasDerivAt_id s).prodMk (hasDerivAt_const s z)
    have hAt : HasDerivAt (fun r => fderiv ℝ Φ (r, z) (0, v))
        (fderiv ℝ (fderiv ℝ Φ) (s, z) (1, 0) (0, v)) s := by
      exact (hAfd (s, z)).comp_hasDerivAt s hγ
    have hJΦ : HasDerivAt (fun r => J (Φ (r, z))) (J (B (s, z))) s :=
      J.hasFDerivAt.comp_hasDerivAt s (hΦt s z)
    have hin := (HasDerivAt.inner ℝ hJΦ hAt).const_smul (1/2 : ℝ)
    have hFh := by
      have h1 := J.hasFDerivAt.comp (s, z) (hΦd (s, z)).hasFDerivAt
      have h2 := (HasFDerivAt.inner (𝕜 := ℝ) h1 (hBfd (s, z))).const_smul (1/2 : ℝ)
      have h3 := (hHd (s, Φ (s, z))).hasFDerivAt.comp (s, z)
        ((hasFDerivAt_fst).prodMk (hΦd (s, z)).hasFDerivAt)
      exact h2.sub h3
    refine hin.congr_deriv ?_
    rw [show fderiv ℝ h (s, z) = _ from hFh.fderiv]
    simp only [sub_apply, smul_apply,
      ContinuousLinearMap.comp_apply, ContinuousLinearMap.prod_apply, fderivInnerCLM_apply,
      ContinuousLinearMap.apply_apply, ContinuousLinearMap.coe_fst', smul_eq_mul,
      Function.comp_apply]
    rw [hHg, hsymm (s, z) (1, 0) (0, v), hBflow s z]
    generalize gradient (fun w => H (s, w)) (Φ (s, z)) = g
    generalize fderiv ℝ Φ (s, z) (0, v) = a
    have e1 : ⟪J (J g), a⟫ = -⟪g, a⟫ := by rw [J_J, inner_neg_left]
    have e2 : ⟪J a, J g⟫ = ⟪g, a⟫ := by rw [inner_J_J]; exact real_inner_comm _ _
    linarith
  have hint := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (a := (0:ℝ)) (b := t)
    (f := fun r => (1/2 : ℝ) • ⟪J (Φ (r, z)), fderiv ℝ Φ (r, z) (0, v)⟫)
    (f' := fun s => fderiv ℝ h (s, z) (0, v)) (fun s _ => hkey s) (hcont.intervalIntegrable _ _)
  have hF2 : ∀ r, fderiv ℝ (fun w => Φ (r, w)) z v = fderiv ℝ Φ (r, z) (0, v) := by
    intro r
    have := (hΦd (r, z)).hasFDerivAt.comp z (hasFDerivAt_prodMk_right r z)
    rw [show fderiv ℝ (fun w => Φ (r, w)) z = _ from this.fderiv]
    simp
  have h00 : fderiv ℝ Φ (0, z) (0, v) = v := by
    rw [← hF2 0, show (fun w => Φ (0, w)) = id from funext h0, fderiv_id]
    rfl
  have hI : (∫ s in (0:ℝ)..t, (fderiv ℝ h (s, z)).comp (ContinuousLinearMap.inr ℝ ℝ (AmbI ν))) v
      = ∫ s in (0:ℝ)..t, fderiv ℝ h (s, z) (0, v) := by
    rw [ContinuousLinearMap.intervalIntegral_apply
      (((hcf.comp (continuous_id.prodMk continuous_const)).clm_comp
        continuous_const).intervalIntegrable _ _)]
    simp
  rw [(hi_hasFDerivAt_primitive hhc t z).fderiv, hF2 t, hI, hint]
  simp only [h0, h00, lam0, smul_eq_mul]
  ring

/-- info: 'Whitney.exact_of_hamiltonian_isotopy' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exact_of_hamiltonian_isotopy

/-- **Proposition 2(iii)**, as stated: for `r > 0`, `r ≠ 1`, `F_{N;m₁,m₂}` and `r F_{N;m₁,m₂}` are not
ambient Hamiltonian isotopic, even after reparametrization. -/
theorem torusN_not_hamiltonian_isotopic_dilate {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁)
    (hm₂ : 0 < m₂) {r : ℝ} (hr : 0 < r) (hr1 : r ≠ 1) :
    ¬ ∃ (Φ : ℝ × Amb 2 → Amb 2) (H : ℝ × Amb 2 → ℝ) (ψ : E 2 → E 2),
      ContDiff ℝ ∞ Φ ∧ ContDiff ℝ ∞ H ∧ (∀ z, Φ (0, z) = z) ∧
      (∀ t z, HasDerivAt (fun s => Φ (s, z))
        (J (gradient (fun w => H (t, w)) (Φ (t, z)))) t) ∧
      Function.Injective (fun z => Φ (1, z)) ∧
      Differentiable ℝ ψ ∧ Function.Surjective ψ ∧
      ∀ y, Φ (1, torusN N m₁ m₂ y) = r • torusN N m₁ m₂ (ψ y) := by
  rintro ⟨Φ, H, ψ, hΦ, hH, h0, hflow, hinj, hψ, hsurj, hmap⟩
  obtain ⟨S, hS, hlam⟩ := exact_of_hamiltonian_isotopy hΦ hH h0 hflow 1
  have hΦ1 : ∀ z, DifferentiableAt ℝ (fun w => Φ (1, w)) z := fun z =>
    ((hΦ.differentiable (by simp)) (1, z)).comp z
      (hasFDerivAt_prodMk_right (1:ℝ) z).differentiableAt
  exact torusN_not_exact_symplectic_dilate hN hm₁ hm₂ hr hr1
    ⟨fun z => Φ (1, z), S, ψ, hinj, hΦ1, hS, hlam, hψ, hsurj, hmap⟩

/-- info: 'Whitney.torusN_not_hamiltonian_isotopic_dilate' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_not_hamiltonian_isotopic_dilate

end Whitney
