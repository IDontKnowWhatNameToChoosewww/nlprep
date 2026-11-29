import WhitneyGlobal.Theorem4
import Whitney.Reparam

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# Theorem 4, last clause: the Korányi-rigid immersion is a self-shrinker

By `koranyi_rigidity`, `F = R · U ∘ W_n ∘ Π` with `U` unitary (commuting with `J`) and `Π : M → Sⁿ` smooth.
In the chart at `α`, near a point `y` of the chart target, pick `σ = ±1` with `s(Π(φ_α⁻¹ y)) ≠ σ`
(the stereographic chart `stereo σ` misses only `(0, σ)`), and let
`ψ(y') = (1 − σ s)⁻¹ u`, `(u, s) = Π(φ_α⁻¹ y')`. Then `stereo σ ∘ ψ = Π ∘ φ_α⁻¹` near `y`, so
`pic F α = R · U ∘ rad A (B σ) ∘ ψ` near `y` (`whitneyMap_stereo`).  The derivative of `ψ` at `y` is
injective (hence bijective) because that of `pic F α` is.  The shrinker equation for `rad A (B σ)`
(`Sphere.isShrinkerOn`), unitary invariance, the scaling law and the local reparametrization lemma
(`Whitney/Reparam.lean`) give the equation for `pic F α` at `y`, with `c = 2n(n+2)/R⁴`.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open Filter DifferentialGeometry

noncomputable section

namespace WhitneyGlobal

/-- The coordinate statement: if `Y = R · U ∘ W ∘ G` near `y`, where `G` is smooth with values in the
sphere and `G(y)` is not the pole `(0, σ)` of the stereographic chart, and `Y` is an immersion at `y`,
then `Y` satisfies the shrinker equation at `y` with constant `2n(n+2)/R⁴`. -/
theorem ts_local {n : ℕ} {R : ℝ} (hR : 0 < R) (U : Whitney.Amb n ≃ₗᵢ[ℝ] Whitney.Amb n)
    (hUJ : ∀ v, U (Whitney.J v) = Whitney.J (U v)) {G : Whitney.E n → Whitney.E n × ℝ}
    {T : Set (Whitney.E n)} (hT : IsOpen T) (hG : ContDiffOn ℝ ∞ G T) {y : Whitney.E n} (hy : y ∈ T)
    (hsph : ∀ y' ∈ T, ‖(G y').1‖ ^ 2 + (G y').2 ^ 2 = 1) {σ : ℝ} (hσ : σ = 1 ∨ σ = -1)
    (hs : (G y).2 ≠ σ) {Y : Whitney.E n → Whitney.Amb n}
    (hY : ∀ y' ∈ T, Y y' = R • U (Whitney.whitneyMap (G y').1 (G y').2))
    (hYI : Whitney.IsImmersionAt Y y) :
    Whitney.flowVel Y y = -(2 * n * (n + 2) / R ^ 4) • Whitney.perp Y y (Y y) := by
  have hX₀s : ContDiff ℝ ∞ (Whitney.rad (n := n) Whitney.Sphere.A (Whitney.Sphere.B σ)) :=
    Whitney.Sphere.contDiff_rad n σ
  have hX₀I := (Whitney.whitney_sphere_self_shrinker n hσ).2.2.2.1
  have hX₀sh := (Whitney.whitney_sphere_self_shrinker n hσ).2.2.2.2
  let Uu : Whitney.Amb n →ₗᵢ[ℝ] Whitney.Amb n := U.toLinearIsometry
  let X₂ : Whitney.E n → Whitney.Amb n := fun z =>
    R • Uu (Whitney.rad (n := n) Whitney.Sphere.A (Whitney.Sphere.B σ) z)
  have hX₂s : ContDiff ℝ ∞ X₂ :=
    (Uu.toContinuousLinearMap.contDiff.comp hX₀s).const_smul R
  have hX₂sh : Whitney.IsShrinkerOn X₂ (2 * n * (n + 2) / R ^ 4) Set.univ :=
    (hX₀sh.comp_unitary hX₀s (fun z => (hX₀I z).1) Uu hUJ).smul hR
  -- the reparametrization
  let W : Set (Whitney.E n) := T ∩ G ⁻¹' {p | p.2 ≠ σ}
  have ht : IsOpen {p : Whitney.E n × ℝ | p.2 ≠ σ} :=
    (isOpen_compl_singleton (x := σ)).preimage continuous_snd
  have hWo : IsOpen W := hG.continuousOn.isOpen_inter_preimage hT ht
  have hyW : y ∈ W := ⟨hy, hs⟩
  let ψ : Whitney.E n → Whitney.E n := fun y' => (1 - σ * (G y').2)⁻¹ • (G y').1
  have hd : ∀ y' ∈ W, 1 - σ * (G y').2 ≠ 0 := by
    intro y' hy' h
    apply hy'.2
    rcases hσ with rfl | rfl
    · linarith
    · linarith
  have hG' : ContDiffOn ℝ ∞ G W := hG.mono Set.inter_subset_left
  have hψs : ContDiffOn ℝ ∞ ψ W :=
    ((contDiffOn_const.sub (contDiffOn_const.mul (contDiff_snd.comp_contDiffOn hG'))).inv hd).smul
      (contDiff_fst.comp_contDiffOn hG')
  have hstereo : ∀ y' ∈ W, Whitney.stereo σ (ψ y') = G y' := fun y' hy' =>
    (Whitney.stereo_surj hσ (hsph y' hy'.1) hy'.2).trans Prod.mk.eta
  have hYe : Y =ᶠ[𝓝 y] X₂ ∘ ψ := by
    filter_upwards [hWo.mem_nhds hyW] with y' hy'
    have h := Whitney.whitneyMap_stereo hσ (ψ y')
    rw [hstereo y' hy'] at h
    rw [hY y' hy'.1]
    show _ = R • Uu (Whitney.rad (n := n) Whitney.Sphere.A (Whitney.Sphere.B σ) (ψ y'))
    rw [← h]
    rfl
  have hDψ : Function.Injective (fderiv ℝ ψ y) := by
    have hψd : DifferentiableAt ℝ ψ y :=
      (hψs.contDiffAt (hWo.mem_nhds hyW)).differentiableAt (by simp)
    have hX₂d : DifferentiableAt ℝ X₂ (ψ y) := (hX₂s.differentiable (by simp)) _
    have h1 : fderiv ℝ Y y = (fderiv ℝ X₂ (ψ y)).comp (fderiv ℝ ψ y) := by
      rw [hYe.fderiv_eq]
      exact fderiv_comp y hX₂d hψd
    have hinj : Function.Injective (fderiv ℝ Y y) := (Whitney.gl_isImmersionAt_iff Y y).1 hYI
    rw [h1] at hinj
    intro v w hvw
    apply hinj
    show fderiv ℝ X₂ (ψ y) (fderiv ℝ ψ y v) = fderiv ℝ X₂ (ψ y) (fderiv ℝ ψ y w)
    rw [hvw]
  have hψb : Function.Bijective (fderiv ℝ ψ y) := Whitney.rp_bij _ hDψ
  have hX₂I : Whitney.IsImmersionAt X₂ (ψ y) := by
    rw [Whitney.gl_isImmersionAt_iff]
    have hf : ∀ v, fderiv ℝ X₂ (ψ y) v =
        R • Uu (fderiv ℝ (Whitney.rad (n := n) Whitney.Sphere.A (Whitney.Sphere.B σ)) (ψ y) v) :=
      fun v => by
      have h1 := Whitney.fderiv_smul_fun R
        (fun z => Uu (Whitney.rad (n := n) Whitney.Sphere.A (Whitney.Sphere.B σ) z)) (ψ y)
      show fderiv ℝ (fun z => R • Uu (Whitney.rad (n := n) Whitney.Sphere.A (Whitney.Sphere.B σ) z))
        (ψ y) v = _
      rw [h1, ContinuousLinearMap.smul_apply, Whitney.rp_fderiv_U]
    have hin := (Whitney.gl_isImmersionAt_iff _ (ψ y)).1 (hX₀I (ψ y)).1
    intro v w hvw
    rw [hf, hf] at hvw
    exact hin (Uu.injective (smul_right_injective _ hR.ne' hvw))
  exact Whitney.shrinker_at_of_local_reparam (X := X₂) (Y := Y) (ψ := ψ) (c := 2 * n * (n + 2) / R ^ 4)
    (x := y) (U := W) (V := Set.univ) hWo hyW hψs hψb isOpen_univ (Set.mem_univ _)
    hX₂s.contDiffOn hX₂I (hX₂sh (ψ y) (Set.mem_univ _)) hYe

section Main

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ} {R : ℝ}
  (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
  (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
  (hLag : IsLagrangianImm F)
  (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
  (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
    mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
      ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
  (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4)

include hF himm hLag hφ hdφ hR hK

/-- **Theorem 4, last clause.** The immersion is a self-shrinker with `c = 2n(n+2)/R⁴`, in every chart. -/
theorem koranyi_shrinker [CompactSpace M] [ConnectedSpace M] (hn : 1 ≤ n) (α : M) :
    Whitney.IsShrinkerOn (pic F α) (2 * n * (n + 2) / R ^ 4)
      (extChartAt 𝓘(ℝ, Whitney.E n) α).target := by
  obtain ⟨U, Pi, hUJ, hPi, -, -, -, hFac⟩ := koranyi_rigidity hF himm hLag hφ hdφ hR hK hn
  intro y hy
  let Eq := WithLp.prodContinuousLinearEquiv 2 ℝ (Whitney.E n) ℝ
  let G : Whitney.E n → Whitney.E n × ℝ := fun y' =>
    Eq ((Pi ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y') : WithLp 2 (Whitney.E n × ℝ)))
  have hGs : ContDiffOn ℝ ∞ G (extChartAt 𝓘(ℝ, Whitney.E n) α).target :=
    Eq.contDiff.comp_contDiffOn
      (((contMDiff_coe_sphere (m := ∞) (n := n)).comp hPi).comp_contMDiffOn
        (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) α)).contDiffOn
  have hsph : ∀ y' ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target,
      ‖(G y').1‖ ^ 2 + (G y').2 ^ 2 = 1 := by
    intro y' _
    have hp := (Pi ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y')).2
    rw [mem_sphere_zero_iff_norm] at hp
    have h2 := WithLp.prod_norm_sq_eq_of_L2
      ((Pi ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y') : WithLp 2 (Whitney.E n × ℝ)))
    rw [hp] at h2
    have h3 : ‖((Pi ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y') :
        WithLp 2 (Whitney.E n × ℝ))).snd‖ ^ 2 =
        (((Pi ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y') : WithLp 2 (Whitney.E n × ℝ))).snd) ^ 2 := by
      rw [Real.norm_eq_abs, sq_abs]
    show ‖((Pi ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y') : WithLp 2 (Whitney.E n × ℝ))).fst‖ ^ 2 +
      (((Pi ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y') : WithLp 2 (Whitney.E n × ℝ))).snd) ^ 2 = 1
    linarith
  have hYG : ∀ y' ∈ (extChartAt 𝓘(ℝ, Whitney.E n) α).target,
      pic F α y' = R • U (Whitney.whitneyMap (G y').1 (G y').2) := fun y' _ =>
    hFac ((extChartAt 𝓘(ℝ, Whitney.E n) α).symm y')
  have hI := isImmersionAt_pic hF himm α hy
  obtain ⟨σ, hσ, hs⟩ : ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ (G y).2 ≠ σ := by
    by_cases h : (G y).2 = 1
    · exact ⟨-1, Or.inr rfl, by rw [h]; norm_num⟩
    · exact ⟨1, Or.inl rfl, h⟩
  have := ts_local hR U hUJ (isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) α) hGs hy hsph hσ hs
    hYG hI
  exact this

end Main

/-- info: 'WhitneyGlobal.ts_local' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms ts_local

/-- info: 'WhitneyGlobal.koranyi_shrinker' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms koranyi_shrinker

end WhitneyGlobal
