import WhitneyGlobal.Endpoint
import WhitneyGlobal.Cover

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# Theorem 4 (Rigidity in a Korányi sphere): assembly

Let `Y = kY F φ R = (1 − is) F / R`.  We show that `Y(M)` lies in one Lagrangian `n`-plane `P`
(`exists_plane`) and combine this with `exists_whitney_cover` (`koranyi_rigidity`).

The plane field is `Λ x = dY_x(T_xM)` (the range of the derivative of the chart picture of `Y`) at the zeros
of `F`, and `Λ x = e^{iπ/4} dF_{e(x)}(T_{e(x)}M)` elsewhere, `e(x)` the endpoint of the flow line through `x`
(`Endpoint.lean`).  `Λ` is locally constant on `{F ≠ 0}` (endpoints are locally constant) and at a zero `p`
(in a chart ball around `p`, each level set of `Λ` on the punctured ball is open and closed in the punctured
ball, so one of them accumulates at `p`; there `Y` maps an open set into a plane `Q` and `dY_p(T_pM) ⊆ Q`,
with equality by dimension count).  A locally constant map on a connected space is constant.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open Filter DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator

noncomputable section

namespace WhitneyGlobal

/-! ### Planes -/

theorem t4_rotL_injective {n : ℕ} (α : ℝ) : Function.Injective (rotL (n := n) α) := by
  rw [← LinearMap.ker_eq_bot, LinearMap.ker_eq_bot']
  intro v hv
  have h := norm_rot α v
  rw [← rotL_apply, hv] at h
  simpa using h.symm

theorem t4_finrank_map {n : ℕ} (L : Submodule ℝ (Whitney.Amb n)) (α : ℝ) :
    Module.finrank ℝ (L.map (rotL α)) = Module.finrank ℝ L :=
  (LinearEquiv.finrank_eq (Submodule.equivMapOfInjective (rotL α) (t4_rotL_injective α) L)).symm

theorem t4_lag_map {n : ℕ} (L : Submodule ℝ (Whitney.Amb n))
    (hL : ∀ u ∈ L, ∀ w ∈ L, ⟪Whitney.J u, w⟫ = 0) (α : ℝ) :
    ∀ u ∈ L.map (rotL α), ∀ w ∈ L.map (rotL α), ⟪Whitney.J u, w⟫ = 0 := by
  rintro _ ⟨a, ha, rfl⟩ _ ⟨b, hb, rfl⟩
  have h1 := hL a ha b hb
  have h2 : ⟪a, Whitney.J b⟫ = 0 := by rw [real_inner_comm]; exact hL b hb a ha
  have h3 := Whitney.inner_J_J a b
  simp only [rotL_apply, rot, map_add, map_smul, Whitney.J_J, smul_neg, inner_add_left, inner_add_right,
    inner_neg_left, inner_neg_right, real_inner_smul_left, real_inner_smul_right, h1, h2, h3]
  ring

theorem t4_norm_sub_smul_J {n : ℕ} (s : ℝ) (u : Whitney.Amb n) :
    ‖u - s • Whitney.J u‖ ^ 2 = (1 + s ^ 2) * ‖u‖ ^ 2 := by
  have hz : ⟪Whitney.J u, u⟫ = 0 := Whitney.inner_J_self _
  have hJ : ‖Whitney.J u‖ ^ 2 = ‖u‖ ^ 2 := Whitney.hz_norm_J _
  rw [norm_sub_sq_real, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs, hJ, real_inner_smul_right,
    real_inner_comm, hz]
  ring

/-! ### Topological lemmas -/

/-- In a preconnected open `V` containing `p`, if `Λ` is locally constant on `V ∖ {p}`, every level set
`{z ∈ V ∖ {p} | Λ z = Λ x}` is open and accumulates at `p`. -/
theorem t4_punct {X β : Type*} [TopologicalSpace X] [T1Space X] (Λ : X → β) (p : X) (V : Set X)
    (hVo : IsOpen V) (hVc : IsPreconnected V) (hVp : p ∈ V)
    (hloc : ∀ z ∈ V, z ≠ p → ∀ᶠ y in 𝓝 z, Λ y = Λ z) {x : X} (hx : x ∈ V) (hxp : x ≠ p) :
    IsOpen {z | z ∈ V ∧ z ≠ p ∧ Λ z = Λ x} ∧ p ∈ closure {z | z ∈ V ∧ z ≠ p ∧ Λ z = Λ x} := by
  have hCo : IsOpen {z | z ∈ V ∧ z ≠ p ∧ Λ z = Λ x} := by
    rw [isOpen_iff_mem_nhds]
    rintro z ⟨hzV, hzp, hz⟩
    filter_upwards [hVo.mem_nhds hzV, isOpen_compl_singleton.mem_nhds hzp, hloc z hzV hzp]
      with y hy1 hy2 hy3
    exact ⟨hy1, hy2, hy3.trans hz⟩
  refine ⟨hCo, ?_⟩
  by_contra hpc
  have := hVc.subset_of_closure_inter_subset hCo ⟨x, hx, hx, hxp, rfl⟩ (by
    rintro z ⟨hzc, hzV⟩
    by_cases hzp : z = p
    · exact absurd (hzp ▸ hzc) hpc
    · refine ⟨hzV, hzp, ?_⟩
      obtain ⟨y, hy1, hy2⟩ := mem_closure_iff_nhds.1 hzc _ (hloc z hzV hzp)
      exact (show Λ y = Λ z from hy1).symm.trans hy2.2.2)
  exact (this hVp).2.1 rfl

/-- If `G` maps an open set `A` into a closed subspace `Q`, so does `fderiv G` on `A`. -/
theorem t4_fderiv_mem {E V : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedAddCommGroup V]
    [NormedSpace ℝ V] {G : E → V} {A : Set E} (hA : IsOpen A) (Q : Submodule ℝ V)
    (hQ : IsClosed (Q : Set V)) (hG : ∀ y ∈ A, DifferentiableAt ℝ G y) (hGQ : ∀ y ∈ A, G y ∈ Q)
    {y : E} (hy : y ∈ A) (w : E) : fderiv ℝ G y w ∈ Q := by
  have h1 : HasDerivAt (fun t : ℝ => G (y + t • w)) (fderiv ℝ G y w) 0 := by
    have hl : HasDerivAt (fun t : ℝ => y + t • w) w 0 := by
      simpa using ((hasDerivAt_id (0 : ℝ)).smul_const w).const_add y
    have hg : HasFDerivAt G (fderiv ℝ G y) (y + (0 : ℝ) • w) := by
      simpa using (hG y hy).hasFDerivAt
    exact hg.comp_hasDerivAt 0 hl
  rw [hasDerivAt_iff_tendsto_slope] at h1
  refine hQ.mem_of_tendsto h1 ?_
  have hev : ∀ᶠ t in 𝓝 (0 : ℝ), y + t • w ∈ A := by
    have hc : Continuous fun t : ℝ => y + t • w := by fun_prop
    exact (hc.tendsto 0).eventually_mem (by simpa using hA.mem_nhds hy)
  filter_upwards [nhdsWithin_le_nhds hev] with t ht
  rw [slope_def_module]
  exact Q.smul_mem _ (Q.sub_mem (hGQ _ ht) (by simpa using hGQ y hy))

/-! ### The plane `e^{iπ/4} dF_p(T_pM)` -/

section Plane

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ} {R : ℝ}

/-- `Q p = e^{iπ/4} dF_p(T_pM)`. -/
def t4_Q (F : M → Whitney.Amb n) (p : M) : Submodule ℝ (Whitney.Amb n) :=
  (LinearMap.range (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F p).toLinearMap).map
    (rotL (Real.pi / 4))

theorem t4_Q_finrank
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x)) (p : M) :
    Module.finrank ℝ (t4_Q F p) = n := by
  unfold t4_Q
  refine (t4_finrank_map _ _).trans ?_
  refine (LinearMap.finrank_range_of_inj
    (f := (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F p).toLinearMap) (himm p)).trans ?_
  show Module.finrank ℝ (Whitney.E n) = n
  simp

theorem t4_Q_lag (hLag : IsLagrangianImm F) (p : M) :
    ∀ u ∈ t4_Q F p, ∀ w ∈ t4_Q F p, ⟪Whitney.J u, w⟫ = 0 := by
  unfold t4_Q
  refine t4_lag_map _ ?_ _
  rintro _ ⟨v, rfl⟩ _ ⟨w, rfl⟩
  exact hLag p v w

end Plane

/-! ### Local constancy at a zero -/

section Core

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ} {R : ℝ}
  (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
  (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
  (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
  (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4)

include hF himm hφ hR hK

/-- At a zero `p`, `dY_p` (in the chart) is injective: its range has dimension `n`. -/
theorem t4_dY_finrank {p : M} (hp : F p = 0) :
    Module.finrank ℝ (LinearMap.range (fderiv ℝ (pic (kY F φ R) p)
      (extChartAt 𝓘(ℝ, Whitney.E n) p p)).toLinearMap) = n := by
  set ψ := extChartAt 𝓘(ℝ, Whitney.E n) p with hψ
  set y₀ := ψ p with hy₀
  obtain ⟨hs, hinj, h0, -⟩ := zs_chart_data hF himm p
  have hy : y₀ ∈ ψ.target := ψ.map_source (mem_extChartAt_source p)
  have hσ : ContDiffOn ℝ ∞ (fun y => kS F φ (ψ.symm y)) ψ.target :=
    ((cv_contMDiff_kS hF hφ hR hK).comp_contMDiffOn
      (contMDiffOn_extChartAt_symm (I := 𝓘(ℝ, Whitney.E n)) p)).contDiffOn
  have hσd : DifferentiableAt ℝ (fun y => kS F φ (ψ.symm y)) y₀ :=
    (hσ.contDiffAt ((isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) p).mem_nhds hy)).differentiableAt
      (by simp)
  have ha := hs.hasFDerivAt
  have hJa := (Whitney.J : Whitney.Amb n →L[ℝ] Whitney.Amb n).hasFDerivAt.comp y₀ ha
  have hsm := hσd.hasFDerivAt.smul hJa
  have hY := (ha.sub hsm).const_smul R⁻¹
  have hY' : HasFDerivAt (pic (kY F φ R) p) _ y₀ := hY
  have h0' : pic F p y₀ = 0 := h0.trans hp
  have hσ0 : kS F φ (ψ.symm y₀) = kS F φ p := by
    rw [hy₀, ψ.left_inv (mem_extChartAt_source p)]
  have hval : ∀ w, fderiv ℝ (pic (kY F φ R) p) y₀ w =
      R⁻¹ • (fderiv ℝ (pic F p) y₀ w - kS F φ p • Whitney.J (fderiv ℝ (pic F p) y₀ w)) := by
    intro w
    rw [hY'.fderiv]
    simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.sub_apply,
      ContinuousLinearMap.add_apply, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.smulRight_apply, Function.comp_apply, h0', map_zero, smul_zero, add_zero, hσ0]
    rfl
  have hinjD : Function.Injective (fderiv ℝ (pic (kY F φ R) p) y₀) := by
    rw [injective_iff_map_eq_zero]
    intro w hw
    rw [hval] at hw
    have hR0 : R⁻¹ ≠ 0 := inv_ne_zero hR.ne'
    have h1 := (smul_eq_zero.1 hw).resolve_left hR0
    have h2 := t4_norm_sub_smul_J (kS F φ p) (fderiv ℝ (pic F p) y₀ w)
    rw [h1, norm_zero] at h2
    have h2' : (1 + kS F φ p ^ 2) * ‖fderiv ℝ (pic F p) y₀ w‖ ^ 2 = 0 := by rw [← h2]; norm_num
    have h3 : ‖fderiv ℝ (pic F p) y₀ w‖ = 0 := by
      have hpos : 0 < 1 + kS F φ p ^ 2 := by positivity
      have : ‖fderiv ℝ (pic F p) y₀ w‖ ^ 2 = 0 := by
        rcases mul_eq_zero.1 h2' with h | h
        · exact absurd h hpos.ne'
        · exact h
      exact pow_eq_zero_iff (by norm_num) |>.1 this
    apply hinj
    rw [map_zero]
    exact norm_eq_zero.1 h3
  rw [LinearMap.finrank_range_of_inj
    (f := (fderiv ℝ (pic (kY F φ R) p) y₀).toLinearMap) hinjD]
  simp

/-- The plane field is locally constant at a zero. -/
theorem t4_zero_local (Λ : M → Submodule ℝ (Whitney.Amb n))
    (hΛ1 : ∀ x, F x ≠ 0 → ∀ᶠ y in 𝓝 x, Λ y = Λ x)
    (hΛ2 : ∀ x, F x ≠ 0 → kY F φ R x ∈ Λ x)
    (hΛ3 : ∀ x, F x ≠ 0 → Module.finrank ℝ (Λ x) = n)
    {p : M} (hp : F p = 0)
    (hΛp : Λ p = LinearMap.range (fderiv ℝ (pic (kY F φ R) p)
      (extChartAt 𝓘(ℝ, Whitney.E n) p p)).toLinearMap) :
    ∀ᶠ x in 𝓝 p, Λ x = Λ p := by
  set ψ := extChartAt 𝓘(ℝ, Whitney.E n) p with hψ
  set y₀ := ψ p with hy₀
  have hYs := cv_contMDiff_kY hF hφ hR hK
  have hGd : ContDiffOn ℝ ∞ (pic (kY F φ R) p) ψ.target := contDiffOn_pic hYs p
  have hyt : y₀ ∈ ψ.target := ψ.map_source (mem_extChartAt_source p)
  have hto : IsOpen ψ.target := isOpen_extChartAt_target (I := 𝓘(ℝ, Whitney.E n)) p
  have hrank := t4_dY_finrank hF himm hφ hR hK hp
  have hsymm : ContinuousOn ψ.symm ψ.target := continuousOn_extChartAt_symm p
  have hsy : ψ.symm y₀ = p := ψ.left_inv (mem_extChartAt_source p)
  have hev : ∀ᶠ y in 𝓝 y₀, y ∈ ψ.target ∧ (y ≠ y₀ → F (ψ.symm y) ≠ 0) := by
    have h2 : ∀ᶠ x in 𝓝 p, x ≠ p → F x ≠ 0 := eventually_nhdsWithin_iff.1 (eventually_ne_zero hF himm hp)
    have h2' : ∀ᶠ x in 𝓝 (ψ.symm y₀), x ≠ p → F x ≠ 0 := by rw [hsy]; exact h2
    have hc : ContinuousAt ψ.symm y₀ := hsymm.continuousAt (hto.mem_nhds hyt)
    filter_upwards [hc.tendsto.eventually h2', hto.mem_nhds hyt] with y hy1 hy2
    refine ⟨hy2, fun hne => hy1 fun h => hne ?_⟩
    rw [← ψ.right_inv hy2, h]
  obtain ⟨ρ, hρ, hball⟩ := Metric.eventually_nhds_iff_ball.1 hev
  have hloc : ∀ z ∈ Metric.ball y₀ ρ, z ≠ y₀ →
      ∀ᶠ y in 𝓝 z, Λ (ψ.symm y) = Λ (ψ.symm z) := by
    intro z hz hne
    obtain ⟨hzt, hzF⟩ := hball z hz
    have hc : ContinuousAt ψ.symm z := hsymm.continuousAt (hto.mem_nhds hzt)
    exact hc.tendsto.eventually (hΛ1 _ (hzF hne))
  have hnhds : ∀ᶠ x in 𝓝 p, x ∈ ψ.source ∧ ψ x ∈ Metric.ball y₀ ρ := by
    refine Filter.Eventually.and (extChartAt_source_mem_nhds (I := 𝓘(ℝ, Whitney.E n)) p) ?_
    exact (continuousAt_extChartAt (I := 𝓘(ℝ, Whitney.E n)) p).tendsto.eventually_mem
      (Metric.isOpen_ball.mem_nhds (Metric.mem_ball_self hρ))
  filter_upwards [hnhds] with x hx
  obtain ⟨hxs, hxb⟩ := hx
  by_cases hxp : x = p
  · rw [hxp]
  have hyne : ψ x ≠ y₀ := fun h => hxp (ψ.injOn hxs (mem_extChartAt_source p) h)
  obtain ⟨hAo, hcl⟩ := t4_punct (fun y => Λ (ψ.symm y)) y₀ (Metric.ball y₀ ρ) Metric.isOpen_ball
    (convex_ball y₀ ρ).isPreconnected (Metric.mem_ball_self hρ) hloc hxb hyne
  have hΛx : Λ (ψ.symm (ψ x)) = Λ x := by rw [ψ.left_inv hxs]
  have hFx : F x ≠ 0 := by
    have := (hball _ hxb).2 hyne
    rwa [ψ.left_inv hxs] at this
  set A : Set (Whitney.E n) :=
    {z | z ∈ Metric.ball y₀ ρ ∧ z ≠ y₀ ∧ Λ (ψ.symm z) = Λ (ψ.symm (ψ x))} with hA
  have hAo' : IsOpen A := hAo
  have hcl' : y₀ ∈ closure A := hcl
  have hGQ : ∀ z ∈ A, pic (kY F φ R) p z ∈ Λ x := by
    rintro z ⟨hzb, hzne, hz⟩
    obtain ⟨hzt, hzF⟩ := hball z hzb
    rw [← hΛx, ← hz]
    exact hΛ2 _ (hzF hzne)
  have hGdiff : ∀ z ∈ A, DifferentiableAt ℝ (pic (kY F φ R) p) z := fun z hz =>
    (hGd.contDiffAt (hto.mem_nhds (hball z hz.1).1)).differentiableAt (by simp)
  have hQc : IsClosed (Λ x : Set (Whitney.Amb n)) := Submodule.closed_of_finiteDimensional _
  have hD : ContinuousOn (fun z => fderiv ℝ (pic (kY F φ R) p) z) ψ.target :=
    hGd.continuousOn_fderiv_of_isOpen hto (by simp)
  have hDc : ContinuousAt (fun z => fderiv ℝ (pic (kY F φ R) p) z) y₀ :=
    hD.continuousAt (hto.mem_nhds hyt)
  have hle : LinearMap.range (fderiv ℝ (pic (kY F φ R) p) y₀).toLinearMap ≤ Λ x := by
    rintro _ ⟨w, rfl⟩
    have hcw : ContinuousAt (fun z => fderiv ℝ (pic (kY F φ R) p) z w) y₀ :=
      (ContinuousLinearMap.apply ℝ (Whitney.Amb n) w).continuous.continuousAt.comp hDc
    have h1 := mem_closure_image hcw hcl'
    have h2 : closure ((fun z => fderiv ℝ (pic (kY F φ R) p) z w) '' A) ⊆
        (Λ x : Set (Whitney.Amb n)) :=
      closure_minimal (by
        rintro _ ⟨z, hz, rfl⟩
        exact t4_fderiv_mem hAo' (Λ x) hQc hGdiff hGQ hz w) hQc
    exact h2 h1
  have heq := Submodule.eq_of_le_of_finrank_eq hle (by rw [hrank, hΛ3 x hFx])
  rw [hΛp, heq]

end Core

/-! ### Theorem 4 -/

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

/-- `Y = (1 − is)F/R` takes values in a single Lagrangian `n`-plane. -/
theorem exists_plane [CompactSpace M] [ConnectedSpace M] (hn : 1 ≤ n) :
    ∃ P : Submodule ℝ (Whitney.Amb n), Module.finrank ℝ P = n ∧
      (∀ u ∈ P, ∀ w ∈ P, ⟪Whitney.J u, w⟫ = 0) ∧ ∀ x, kY F φ R x ∈ P := by
  obtain ⟨Ψ, hΨ⟩ := exists_isFlow hF himm hLag hφ hdφ hR hK
  have hex : ∀ q, ∃ p, F q ≠ 0 → (F p = 0 ∧ Tendsto (fun t => Ψ (t, q)) atBot (𝓝 p)) := by
    intro q
    by_cases hq : F q ≠ 0
    · obtain ⟨p, hp1, hp2⟩ := exists_endpoint hF himm hLag hφ hdφ hR hK hΨ hq
      exact ⟨p, fun _ => ⟨hp1, hp2⟩⟩
    · exact ⟨q, fun h => absurd h hq⟩
  choose e he using hex
  have heloc : ∀ q₀, F q₀ ≠ 0 → ∀ᶠ q in 𝓝 q₀, F q ≠ 0 ∧ e q = e q₀ := by
    intro q₀ hq₀
    filter_upwards [hF.continuous.continuousAt.eventually_ne hq₀,
      endpoint_locallyConstant hF himm hLag hφ hdφ hR hK hΨ hq₀ (he q₀ hq₀).2] with q hq hlim
    exact ⟨hq, tendsto_nhds_unique (he q hq).2 hlim⟩
  obtain ⟨Λ, hΛ0, hΛ1⟩ : ∃ Λ : M → Submodule ℝ (Whitney.Amb n),
      (∀ x, F x = 0 → Λ x = LinearMap.range (fderiv ℝ (pic (kY F φ R) x)
        (extChartAt 𝓘(ℝ, Whitney.E n) x x)).toLinearMap) ∧ (∀ x, F x ≠ 0 → Λ x = t4_Q F (e x)) := by
    classical
    exact ⟨fun x => if F x = 0 then LinearMap.range (fderiv ℝ (pic (kY F φ R) x)
        (extChartAt 𝓘(ℝ, Whitney.E n) x x)).toLinearMap else t4_Q F (e x),
      fun x hx => if_pos hx, fun x hx => if_neg hx⟩
  have hΛloc : ∀ x, F x ≠ 0 → ∀ᶠ y in 𝓝 x, Λ y = Λ x := by
    intro x hx
    filter_upwards [heloc x hx] with y hy
    rw [hΛ1 y hy.1, hΛ1 x hx, hy.2]
  have hΛ2 : ∀ x, F x ≠ 0 → kY F φ R x ∈ Λ x := by
    intro x hx
    rw [hΛ1 x hx]
    exact epY_mem_rot_range hF himm hLag hφ hdφ hR hK hΨ hx (he x hx).2
  have hΛ3 : ∀ x, F x ≠ 0 → Module.finrank ℝ (Λ x) = n := by
    intro x hx
    rw [hΛ1 x hx]
    exact t4_Q_finrank himm _
  have hlocal : ∀ p, ∀ᶠ x in 𝓝 p, Λ x = Λ p := by
    intro p
    by_cases hp : F p = 0
    · exact t4_zero_local hF himm hφ hR hK Λ hΛloc hΛ2 hΛ3 hp (hΛ0 p hp)
    · exact hΛloc p hp
  have hlc : IsLocallyConstant Λ := (IsLocallyConstant.iff_eventually_eq Λ).2 hlocal
  have hconst : ∀ x y, Λ x = Λ y := fun x y =>
    hlc.apply_eq_of_isPreconnected isPreconnected_univ (Set.mem_univ x) (Set.mem_univ y)
  obtain ⟨q, hq⟩ : ∃ q, F q ≠ 0 := by
    by_contra hcon
    push Not at hcon
    obtain ⟨x⟩ := (inferInstance : Nonempty M)
    have hFz : F = fun _ => 0 := funext hcon
    have hd : mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x = 0 := by
      rw [hFz]; exact mfderiv_const
    have hz : ∀ v : TangentSpace 𝓘(ℝ, Whitney.E n) x, v = 0 := fun v =>
      himm x (by rw [hd]; simp)
    have hnt : Nontrivial (Whitney.E n) := by
      refine Module.finrank_pos_iff (R := ℝ).1 ?_
      simp only [finrank_euclideanSpace_fin]
      omega
    obtain ⟨v, hv⟩ := exists_ne (0 : Whitney.E n)
    exact hv (hz v)
  refine ⟨Λ q, ?_, ?_, ?_⟩
  · rw [hΛ1 q hq]; exact t4_Q_finrank himm _
  · rw [hΛ1 q hq]; exact t4_Q_lag hLag _
  · intro x
    by_cases hx : F x = 0
    · have : kY F φ R x = 0 := by simp [kY, hx]
      rw [this]; exact (Λ q).zero_mem
    · rw [← hconst x q]; exact hΛ2 x hx

/-- **Theorem 4 (Rigidity in a Korányi sphere).** A closed connected Lagrangian immersion whose Legendrian
lift lies in the Korányi sphere of radius `R` factors as `F = R · U ∘ W_n ∘ Π` with `U` unitary and
`Π : M → Sⁿ` a smooth local diffeomorphism and covering map, bijective (hence a diffeomorphism) for `n ≥ 2`. -/
theorem koranyi_rigidity [CompactSpace M] [ConnectedSpace M] (hn : 1 ≤ n) :
    ∃ (U : Whitney.Amb n ≃ₗᵢ[ℝ] Whitney.Amb n)
      (Pi : M → Metric.sphere (0 : WithLp 2 (Whitney.E n × ℝ)) 1),
      (∀ v, U (Whitney.J v) = Whitney.J (U v)) ∧
      ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) ∞ Pi ∧
      IsLocalDiffeomorph 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) ∞ Pi ∧ IsCoveringMap Pi ∧
      (2 ≤ n → Function.Bijective Pi) ∧
      ∀ x, F x = R • U (Whitney.whitneyMap (Pi x : WithLp 2 (Whitney.E n × ℝ)).fst
        (Pi x : WithLp 2 (Whitney.E n × ℝ)).snd) := by
  obtain ⟨P, hPdim, hPLag, hY⟩ := exists_plane hF himm hLag hφ hdφ hR hK hn
  exact exists_whitney_cover hF himm hLag hφ hdφ hR hK hn hPdim hPLag hY

end Main

/-- info: 'WhitneyGlobal.exists_plane' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exists_plane

/-- info: 'WhitneyGlobal.koranyi_rigidity' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms koranyi_rigidity

end WhitneyGlobal
