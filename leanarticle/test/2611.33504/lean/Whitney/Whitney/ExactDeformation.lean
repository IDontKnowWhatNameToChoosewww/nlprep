import Whitney.BlackBox
import Whitney.ExactSymplectic
import Whitney.TorusNGeom
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Calculus.ParametricIntervalIntegral
import Mathlib.MeasureTheory.Integral.DominatedConvergence

/-!
# Proposition 2(ii) of Chen–Warren: the exact-deformation part

The flow `∂ₜF = J∇div(JH)` has `β = ω₀(∂ₜF, dF·) = −d div(JH)`, so it is an exact deformation
(`omega_flowVel`). Exactness of a torus (a smooth periodic primitive of `X*λ₀`) is preserved along exact
deformations (`isExactTorus_of_exactDeformation`): with `K = λ₀(∂ₛG) + h_s`, the periodic function
`f₁ = f₀ + ∫₀¹ K ds` is a primitive of `G₁*λ₀`. The tori `F_{N;m₁,m₂}` are exact (`isExactTorus_torusN`), so,
assuming Gromov's theorem (`GromovTorus`, `Whitney/BlackBox.lean`), none of them is exactly deformable to an
embedded Lagrangian torus (`torusN_not_exactDeformation_embedded`).
-/

set_option autoImplicit false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace ContDiff Interval

noncomputable section

namespace Whitney

/-- The symplectic form `ω₀(u, v) = ⟨Ju, v⟩`, so that `ω₀ = dλ₀` for `λ₀ = ½⟨Jz, dz⟩`. -/
def ω₀ (u v : Amb 2) : ℝ := ⟪J u, v⟫

/-- `ω₀(∂ₜF, ∂ᵢF) = −∂ᵢ div(JH)` for the flow `∂ₜF = J∇div(JH)`: `β = −d div(JH)`. -/
theorem omega_flowVel {X : E 2 → Amb 2} {y : E 2} (hX : IsImmersionAt X y) (i : Fin 2) :
    ω₀ (flowVel X y) (dX X y i) = -pd (flowPot X) i y := by
  unfold ω₀ flowVel
  rw [J_J, inner_neg_left, inner_tgrad_dX hX]

/-! ### The tori are exact -/

theorem ed_psi_period (m₁ m₂ : ℕ) (τ : ℝ) (k : ℤ) :
    Torus.psi m₁ m₂ (τ + 2 * π * k) = Torus.psi m₁ m₂ τ := by
  have h1 : (m₁ : ℝ) * (τ + 2 * π * k) = m₁ * τ + ((m₁ * k : ℤ) : ℝ) * (2 * π) := by push_cast; ring
  have h2 : (m₂ : ℝ) * (τ + 2 * π * k) = m₂ * τ + ((m₂ * k : ℤ) : ℝ) * (2 * π) := by push_cast; ring
  simp only [Torus.psi, h1, h2, Real.cos_add_int_mul_two_pi, Real.sin_add_int_mul_two_pi]

theorem ed_zN_period (N : ℕ) (σ : ℝ) (k : ℤ) : zN N (σ + 2 * π * k) = zN N σ := by
  have h : Complex.exp (((σ + 2 * π * k : ℝ) : ℂ) * Complex.I) = Complex.exp ((σ : ℂ) * Complex.I) := by
    have : (((σ + 2 * π * k : ℝ) : ℂ) * Complex.I) = (σ : ℂ) * Complex.I + k * (2 * π * Complex.I) := by
      push_cast; ring
    rw [this, Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, mul_one]
  unfold zN
  rw [h]

theorem ed_latt_apply_zero (y : E 2) (k : Fin 2 → ℤ) : (y + latt k) 0 = y 0 + 2 * π * k 0 := rfl

theorem ed_latt_apply_one (y : E 2) (k : Fin 2 → ℤ) : (y + latt k) 1 = y 1 + 2 * π * k 1 := rfl

theorem ed_torusN_periodic (N : ℕ) (m₁ m₂ : ℕ) (y : E 2) (k : Fin 2 → ℤ) :
    torusN N m₁ m₂ (y + latt k) = torusN N m₁ m₂ y := by
  unfold torusN prof
  simp only [ed_latt_apply_zero, ed_latt_apply_one, ed_psi_period, ed_zN_period]

theorem ed_heightN_periodic (N : ℕ) (y : E 2) (k : Fin 2 → ℤ) :
    heightN N (y + latt k) = heightN N y := by
  unfold heightN
  rw [ed_latt_apply_zero]
  have : y 0 + 2 * π * k 0 = y 0 + (k 0 : ℝ) * (2 * π) := by ring
  rw [this, Real.sin_add_int_mul_two_pi]

theorem ed_contDiff_heightN (N : ℕ) : ContDiff ℝ ∞ (heightN N) := by
  have h : ContDiff ℝ ∞ (fun x : E 2 => x 0) :=
    (EuclideanSpace.proj (0 : Fin 2) : E 2 →L[ℝ] ℝ).contDiff
  exact contDiff_const.mul (Real.contDiff_sin.comp h)

/-- The tori are exact on the torus (primitive `f_N = φ_N/2`). -/
theorem isExactTorus_torusN {N : ℕ} (hN : 0 < N) (m₁ m₂ : ℕ) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    IsLagTorusMap (torusN N m₁ m₂) ∧ IsExactTorus (torusN N m₁ m₂) := by
  have h1 : (0 : ℝ) < m₁ := by exact_mod_cast hm₁
  have h2 : (0 : ℝ) < m₂ := by exact_mod_cast hm₂
  refine ⟨⟨nc_contDiff_torusN hN _ _, fun y => ((torusN_self_shrinker hN h1 h2).1 y).1,
    fun y => ((torusN_self_shrinker hN h1 h2).1 y).2, ed_torusN_periodic N m₁ m₂⟩,
    fun y => heightN N y / 2, ?_, ?_, (torusN_primDiff_pos hN h1 h2).1⟩
  · exact (ed_contDiff_heightN N).div_const 2
  · intro y k
    show heightN N (y + latt k) / 2 = heightN N y / 2
    rw [ed_heightN_periodic]

/-! ### Exact deformations -/

/-- A smooth family `G : ℝ × ℝ² → ℂ²` of Lagrangian tori (`t ∈ [0,1]`) is an exact deformation if
`β_t(X) = ω₀(∂ₜG_t, dG_t(X))` is exact on the torus for every `t ∈ [0,1]`. -/
def IsExactDeformation (G : ℝ × E 2 → Amb 2) : Prop :=
  ContDiff ℝ ∞ G ∧ (∀ t ∈ Set.Icc (0 : ℝ) 1, IsLagTorusMap fun y => G (t, y)) ∧
    ∀ t ∈ Set.Icc (0 : ℝ) 1, ∃ h : E 2 → ℝ, ContDiff ℝ ∞ h ∧ (∀ y k, h (y + latt k) = h y) ∧
      ∀ y i, ω₀ (fderiv ℝ G (t, y) (1, 0)) (dX (fun y => G (t, y)) y i) = pd h i y

/-! ### Calculus of `λ₀` along a family -/

theorem ed_hasDerivAt_lam0 {z v : ℝ → Amb 2} {z' v' : Amb 2} {t : ℝ} (hz : HasDerivAt z z' t)
    (hv : HasDerivAt v v' t) :
    HasDerivAt (fun t => lam0 (z t) (v t)) (lam0 z' (v t) + lam0 (z t) v') t := by
  have h := (((J (ν := Fin 2)).hasFDerivAt.comp_hasDerivAt t hz).inner ℝ hv).div_const 2
  refine h.congr_deriv ?_
  simp only [Function.comp, lam0]
  ring

/-- `λ₀(G x)(DG x d')` -/
def ed_L (G : ℝ × E 2 → Amb 2) (x d : ℝ × E 2) : ℝ := lam0 (G x) (fderiv ℝ G x d)

/-- The derivative of `ed_L G · d'` in the direction `d`. -/
def ed_dL (G : ℝ × E 2 → Amb 2) (x d d' : ℝ × E 2) : ℝ :=
  lam0 (fderiv ℝ G x d) (fderiv ℝ G x d') + lam0 (G x) (fderiv ℝ (fderiv ℝ G) x d d')

theorem ed_contDiff_fderiv {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) :
    ContDiff ℝ ∞ (fderiv ℝ G) := hG.fderiv_right (by norm_cast)

theorem ed_hasDerivAt_L {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) {γ : ℝ → ℝ × E 2} {d : ℝ × E 2}
    {r : ℝ} (hγ : HasDerivAt γ d r) (d' : ℝ × E 2) :
    HasDerivAt (fun r : ℝ => ed_L G (γ r) d') (ed_dL G (γ r) d d') r := by
  have hGd : HasDerivAt (fun r : ℝ => G (γ r)) (fderiv ℝ G (γ r) d) r :=
    ((hG.differentiable (by norm_cast)) (γ r)).hasFDerivAt.comp_hasDerivAt r hγ
  have hD : HasDerivAt (fun r : ℝ => fderiv ℝ G (γ r) d')
      (fderiv ℝ (fderiv ℝ G) (γ r) d d') r := by
    have hdf : Differentiable ℝ (fderiv ℝ G) :=
      (ed_contDiff_fderiv hG).differentiable (by norm_cast)
    have h2 := ((hdf (γ r)).hasFDerivAt.comp_hasDerivAt r hγ).clm_apply (hasDerivAt_const r d')
    refine h2.congr_deriv ?_
    simp
  exact ed_hasDerivAt_lam0 hGd hD

theorem ed_dL_sub {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) (x d d' : ℝ × E 2) :
    ed_dL G x d d' - ed_dL G x d' d = ⟪J (fderiv ℝ G x d), fderiv ℝ G x d'⟫ := by
  have hs : IsSymmSndFDerivAt ℝ G x :=
    (hG.contDiffAt (n := ∞)).isSymmSndFDerivAt
      (by simp [minSmoothness_of_isRCLikeNormedField]; norm_cast)
  have := hs.eq d d'
  unfold ed_dL
  rw [this]
  unfold lam0
  rw [inner_J_left (fderiv ℝ G x d') (fderiv ℝ G x d)]
  rw [real_inner_comm (J (fderiv ℝ G x d)) (fderiv ℝ G x d')]
  ring

theorem ed_contDiff_L {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) (d : ℝ × E 2) :
    ContDiff ℝ ∞ (fun x => ed_L G x d) := by
  unfold ed_L lam0
  exact (((J (ν := Fin 2)).contDiff.comp hG).inner ℝ
    ((ed_contDiff_fderiv hG).clm_apply contDiff_const)).div_const 2

theorem ed_contDiff_dL {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) (d d' : ℝ × E 2) :
    ContDiff ℝ ∞ (fun x => ed_dL G x d d') := by
  have hD : ContDiff ℝ ∞ (fderiv ℝ G) := ed_contDiff_fderiv hG
  have hD2 : ContDiff ℝ ∞ (fderiv ℝ (fderiv ℝ G)) := hD.fderiv_right (by norm_cast)
  unfold ed_dL lam0
  exact ((((J (ν := Fin 2)).contDiff.comp (hD.clm_apply contDiff_const)).inner ℝ
    (hD.clm_apply contDiff_const)).div_const 2).add
    ((((J (ν := Fin 2)).contDiff.comp hG).inner ℝ
      ((hD2.clm_apply contDiff_const).clm_apply contDiff_const)).div_const 2)

theorem ed_dX {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) (s : ℝ) (y : E 2) (i : Fin 2) :
    dX (fun y => G (s, y)) y i = fderiv ℝ G (s, y) (0, e i) := by
  have h := ((hG.differentiable (by norm_cast)) (s, y)).hasFDerivAt.comp y
    (hasFDerivAt_prodMk_right s y)
  unfold dX
  show fderiv ℝ (G ∘ fun y => (s, y)) y (e i) = _
  rw [h.fderiv]
  simp

theorem ed_pd_eq {φ : E 2 → ℝ} {y : E 2} (hφ : DifferentiableAt ℝ φ y) {i : Fin 2} {c : ℝ}
    (h : HasDerivAt (fun r : ℝ => φ (y + r • e i)) c 0) : pd φ i y = c := by
  have hl : HasDerivAt (fun r : ℝ => y + r • e i) (e i) 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const (e i)).const_add y
  have hf : HasFDerivAt φ (fderiv ℝ φ y) (y + (0 : ℝ) • e i) := by simpa using hφ.hasFDerivAt
  exact (hf.comp_hasDerivAt (0 : ℝ) hl).unique h

theorem ed_hasDerivAt_s {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) (s : ℝ) (y : E 2) :
    HasDerivAt (fun r : ℝ => G (r, y)) (fderiv ℝ G (s, y) (1, 0)) s :=
  ((hG.differentiable (by norm_cast)) (s, y)).hasFDerivAt.comp_hasDerivAt s
    ((hasDerivAt_id' s).prodMk (hasDerivAt_const s y))

theorem ed_fderiv_s_periodic {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G)
    (hper : ∀ s ∈ Set.Icc (0 : ℝ) 1, ∀ y k, G (s, y + latt k) = G (s, y)) {s : ℝ}
    (hs : s ∈ Set.Icc (0 : ℝ) 1) (y : E 2) (k : Fin 2 → ℤ) :
    fderiv ℝ G (s, y + latt k) (1, 0) = fderiv ℝ G (s, y) (1, 0) := by
  have hcont : ∀ y' : E 2, Continuous (fun s : ℝ => fderiv ℝ G (s, y') (1, 0)) := fun y' =>
    ((ed_contDiff_fderiv hG).continuous.comp (continuous_id.prodMk continuous_const)).clm_apply
      continuous_const
  have hIoo : Set.EqOn (fun s : ℝ => fderiv ℝ G (s, y + latt k) (1, 0))
      (fun s : ℝ => fderiv ℝ G (s, y) (1, 0)) (Set.Ioo 0 1) := by
    intro s hs
    have h1 := ed_hasDerivAt_s hG s (y + latt k)
    have h2 := ed_hasDerivAt_s hG s y
    have hev : (fun r : ℝ => G (r, y)) =ᶠ[nhds s] (fun r : ℝ => G (r, y + latt k)) := by
      filter_upwards [Ioo_mem_nhds hs.1 hs.2] with r hr
      exact (hper r ⟨hr.1.le, hr.2.le⟩ y k).symm
    exact (h1.congr_of_eventuallyEq hev).unique h2
  exact hIoo.of_subset_closure (hcont _).continuousOn (hcont _).continuousOn
    Set.Ioo_subset_Icc_self (closure_Ioo zero_ne_one).symm.subset hs

/-! ### The correction `h̃` -/

/-- `ω₀(∂ₛG, ∂ⱼG)`, the coefficients of `β_s`. -/
def ed_beta (G : ℝ × E 2 → Amb 2) (x : ℝ × E 2) (j : Fin 2) : ℝ :=
  ⟪J (fderiv ℝ G x (1, 0)), fderiv ℝ G x (0, e j)⟫

/-- `h̃(s, y) = ∫₀¹ Σⱼ yⱼ β_s(ry)ⱼ dr`: a primitive of `β_s` vanishing at `0`, jointly continuous. -/
def ed_hh (G : ℝ × E 2 → Amb 2) (s : ℝ) (y : E 2) : ℝ :=
  ∫ r in (0 : ℝ)..1, ∑ j, y j * ed_beta G (s, r • y) j

theorem ed_contDiff_beta {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) (j : Fin 2) :
    ContDiff ℝ ∞ (fun x => ed_beta G x j) := by
  have hD : ContDiff ℝ ∞ (fderiv ℝ G) := ed_contDiff_fderiv hG
  unfold ed_beta
  exact ((J (ν := Fin 2)).contDiff.comp (hD.clm_apply contDiff_const)).inner ℝ
    (hD.clm_apply contDiff_const)

theorem ed_continuous_hh {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) :
    Continuous (fun p : ℝ × E 2 => ed_hh G p.1 p.2) := by
  unfold ed_hh
  refine intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    (f := fun (p : ℝ × E 2) (r : ℝ) => ∑ j, p.2 j * ed_beta G (p.1, r • p.2) j) ?_ 0 1
  refine continuous_finsetSum _ fun j _ => ?_
  have hc : Continuous (fun q : (ℝ × E 2) × ℝ => q.1.2 j) :=
    (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ).continuous.comp (continuous_snd.comp continuous_fst)
  have hb : Continuous (fun q : (ℝ × E 2) × ℝ => ed_beta G (q.1.1, q.2 • q.1.2) j) :=
    (ed_contDiff_beta hG j).continuous.comp
      ((continuous_fst.comp continuous_fst).prodMk (continuous_snd.smul (continuous_snd.comp continuous_fst)))
  exact hc.mul hb

theorem ed_hh_eq {G : ℝ × E 2 → Amb 2} {s : ℝ} {h : E 2 → ℝ} (hh : ContDiff ℝ ∞ h)
    (hder : ∀ y j, ed_beta G (s, y) j = pd h j y) (y : E 2) : ed_hh G s y = h y - h 0 := by
  have hint : ∀ r : ℝ, ∑ j, y j * ed_beta G (s, r • y) j = fderiv ℝ h (r • y) y := by
    intro r
    rw [es_expand (fderiv ℝ h (r • y)) y]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [hder, smul_eq_mul]
    rfl
  unfold ed_hh
  simp_rw [hint]
  have hd : ∀ r ∈ Set.uIcc (0 : ℝ) 1, HasDerivAt (fun r : ℝ => h (r • y)) (fderiv ℝ h (r • y) y) r := by
    intro r _
    have hl : HasDerivAt (fun r : ℝ => r • y) y r := by
      simpa using (hasDerivAt_id' r).smul_const y
    exact ((hh.differentiable (by norm_cast)) (r • y)).hasFDerivAt.comp_hasDerivAt r hl
  have hci : Continuous (fun r : ℝ => fderiv ℝ h (r • y) y) :=
    ((hh.continuous_fderiv (by norm_cast)).comp (continuous_id.smul continuous_const)).clm_apply
      continuous_const
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd (hci.intervalIntegrable _ _)]
  simp

/-! ### Differentiation of `f₁ = f₀ + ∫₀¹ K ds` -/

/-- Differentiation under the integral sign for jointly continuous data. -/
theorem ed_hasFDerivAt_integral {K : ℝ → E 2 → ℝ} {D : ℝ → E 2 → (E 2 →L[ℝ] ℝ)}
    (hK : Continuous fun p : ℝ × E 2 => K p.1 p.2) (hD : Continuous fun p : ℝ × E 2 => D p.1 p.2)
    (hd : ∀ s ∈ Set.Icc (0 : ℝ) 1, ∀ y, HasFDerivAt (K s) (D s y) y) (y : E 2) :
    HasFDerivAt (fun y => ∫ s in (0 : ℝ)..1, K s y) (∫ s in (0 : ℝ)..1, D s y) y := by
  obtain ⟨C, hC⟩ := (isCompact_Icc.prod (isCompact_closedBall y (1 : ℝ))).exists_bound_of_continuousOn
    (f := fun p : ℝ × E 2 => D p.1 p.2) hD.continuousOn
  have hKs : ∀ x : E 2, Continuous fun t : ℝ => K t x := fun x =>
    hK.comp (continuous_id.prodMk continuous_const)
  have hDs : Continuous fun t : ℝ => D t y := hD.comp (continuous_id.prodMk continuous_const)
  refine intervalIntegral.hasFDerivAt_integral_of_dominated_of_fderiv_le (bound := fun _ => C)
    (s := Metric.closedBall y 1) (F := fun y s => K s y) (F' := fun y s => D s y)
    (μ := MeasureTheory.volume) (Metric.closedBall_mem_nhds y one_pos) ?_ ?_ ?_ ?_ ?_ ?_
  · exact Filter.Eventually.of_forall fun x => (hKs x).aestronglyMeasurable
  · exact (hKs y).intervalIntegrable _ _
  · exact hDs.aestronglyMeasurable
  · refine Filter.Eventually.of_forall fun t ht x hx => ?_
    rw [Set.uIoc_of_le zero_le_one] at ht
    exact hC (t, x) ⟨⟨ht.1.le, ht.2⟩, hx⟩
  · exact intervalIntegrable_const
  · refine Filter.Eventually.of_forall fun t ht x _ => ?_
    rw [Set.uIoc_of_le zero_le_one] at ht
    exact hd t ⟨ht.1.le, ht.2⟩ x

/-- `λ₀(G)(∂ₛG)`. -/
def ed_B (G : ℝ × E 2 → Amb 2) (s : ℝ) (y : E 2) : ℝ := ed_L G (s, y) (1, 0)

/-- The integrand `K = λ₀(∂ₛG) + h̃`. -/
def ed_K (G : ℝ × E 2 → Amb 2) (s : ℝ) (y : E 2) : ℝ := ed_B G s y + ed_hh G s y

/-- The derivative `d_y K` as a continuous linear map. -/
def ed_D (G : ℝ × E 2 → Amb 2) (s : ℝ) (y : E 2) : E 2 →L[ℝ] ℝ :=
  ∑ j, ed_dL G (s, y) (1, 0) (0, e j) • (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ)

theorem ed_sum_proj_e (c : Fin 2 → ℝ) (i : Fin 2) :
    (∑ j, c j • (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ)) (e i) = c i := by
  rw [ContinuousLinearMap.sum_apply, Finset.sum_eq_single i]
  · simp
  · intro j _ hj
    simp [EuclideanSpace.single_apply, hj.symm]
  · simp

theorem ed_contDiff_B {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) (s : ℝ) :
    ContDiff ℝ ∞ (fun y => ed_B G s y) :=
  (ed_contDiff_L hG (1, 0)).comp (contDiff_const.prodMk contDiff_id)

theorem ed_continuous_B {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) :
    Continuous (fun p : ℝ × E 2 => ed_B G p.1 p.2) :=
  (ed_contDiff_L hG (1, 0)).continuous

theorem ed_continuous_D {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) :
    Continuous (fun p : ℝ × E 2 => ed_D G p.1 p.2) := by
  unfold ed_D
  refine continuous_finsetSum _ fun j _ => ?_
  exact ((ed_contDiff_dL hG (1, 0) (0, e j)).continuous).smul continuous_const

theorem ed_pd_B {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) (s : ℝ) (y : E 2) (i : Fin 2) :
    pd (fun y => ed_B G s y) i y = ed_dL G (s, y) (0, e i) (1, 0) := by
  refine ed_pd_eq ((ed_contDiff_B hG s).differentiable (by norm_cast) y) ?_
  have hγ : HasDerivAt (fun r : ℝ => (s, y + r • e i)) (0, e i) 0 :=
    (hasDerivAt_const (0 : ℝ) s).prodMk
      (by simpa using ((hasDerivAt_id (0 : ℝ)).smul_const (e i)).const_add y)
  have := ed_hasDerivAt_L hG hγ (1, 0)
  simpa [ed_B] using this

theorem ed_hasFDerivAt_K {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) {s : ℝ} {h : E 2 → ℝ}
    (hh : ContDiff ℝ ∞ h) (hder : ∀ y j, ed_beta G (s, y) j = pd h j y) (y : E 2) :
    HasFDerivAt (fun y => ed_K G s y) (ed_D G s y) y := by
  have hK : (fun y => ed_K G s y) = fun y => ed_B G s y + (h y - h 0) := by
    funext y
    unfold ed_K
    rw [ed_hh_eq hh hder]
  have hBd : DifferentiableAt ℝ (fun y => ed_B G s y) y :=
    (ed_contDiff_B hG s).differentiable (by norm_cast) y
  have hhd : DifferentiableAt ℝ h y := hh.differentiable (by norm_cast) y
  have h1 := hBd.hasFDerivAt.add (hhd.hasFDerivAt.sub_const (h 0))
  rw [hK]
  refine h1.congr_fderiv ?_
  ext v
  rw [ContinuousLinearMap.add_apply, es_expand (fderiv ℝ (fun y => ed_B G s y) y) v,
    es_expand (fderiv ℝ h y) v, ← Finset.sum_add_distrib]
  simp only [ed_D, ContinuousLinearMap.coe_sum', Finset.sum_apply, ContinuousLinearMap.coe_smul',
    Pi.smul_apply, smul_eq_mul]
  refine Finset.sum_congr rfl fun j _ => ?_
  have hB : fderiv ℝ (fun y => ed_B G s y) y (e j) = ed_dL G (s, y) (0, e j) (1, 0) :=
    ed_pd_B hG s y j
  have hH : fderiv ℝ h y (e j) = ed_beta G (s, y) j := (hder y j).symm
  have hs := ed_dL_sub hG (s, y) (1, 0) (0, e j)
  have hbeta : ed_beta G (s, y) j = ⟪J (fderiv ℝ G (s, y) (1, 0)), fderiv ℝ G (s, y) (0, e j)⟫ := rfl
  rw [hB, hH, hbeta]
  have hp : (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ) v = v j := rfl
  rw [← hs, hp]
  ring

theorem ed_continuous_K {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) :
    Continuous (fun p : ℝ × E 2 => ed_K G p.1 p.2) :=
  (ed_continuous_B hG).add (ed_continuous_hh hG)

theorem ed_hasFDerivAt_F {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) {H : ℝ → E 2 → ℝ}
    (hsm : ∀ s ∈ Set.Icc (0 : ℝ) 1, ContDiff ℝ ∞ (H s))
    (hder : ∀ s ∈ Set.Icc (0 : ℝ) 1, ∀ y j, ed_beta G (s, y) j = pd (H s) j y) (y : E 2) :
    HasFDerivAt (fun y => ∫ s in (0 : ℝ)..1, ed_K G s y) (∫ s in (0 : ℝ)..1, ed_D G s y) y :=
  ed_hasFDerivAt_integral (K := ed_K G) (D := ed_D G) (ed_continuous_K hG) (ed_continuous_D hG)
    (fun s hs y => ed_hasFDerivAt_K hG (hsm s hs) (hder s hs) y) y

theorem ed_pd_F {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ ∞ G) {H : ℝ → E 2 → ℝ}
    (hsm : ∀ s ∈ Set.Icc (0 : ℝ) 1, ContDiff ℝ ∞ (H s))
    (hder : ∀ s ∈ Set.Icc (0 : ℝ) 1, ∀ y j, ed_beta G (s, y) j = pd (H s) j y) (y : E 2) (i : Fin 2) :
    pd (fun y => ∫ s in (0 : ℝ)..1, ed_K G s y) i y =
      ed_L G (1, y) (0, e i) - ed_L G (0, y) (0, e i) := by
  have hF := ed_hasFDerivAt_F hG hsm hder y
  have hDc : Continuous fun s : ℝ => ed_D G s y := by
    have h := ed_continuous_D hG
    exact h.comp (f := fun s : ℝ => (s, y)) (continuous_id.prodMk continuous_const)
  have h1 : pd (fun y => ∫ s in (0 : ℝ)..1, ed_K G s y) i y =
      ∫ s in (0 : ℝ)..1, ed_D G s y (e i) := by
    have hc := (ContinuousLinearMap.apply ℝ ℝ (e i)).intervalIntegral_comp_comm
      (μ := MeasureTheory.volume) (a := 0) (b := 1) (f := fun s : ℝ => ed_D G s y)
      (hDc.intervalIntegrable _ _)
    have hf : pd (fun y => ∫ s in (0 : ℝ)..1, ed_K G s y) i y =
        (∫ s in (0 : ℝ)..1, ed_D G s y) (e i) := by
      unfold pd
      rw [hF.fderiv]
    rw [hf]
    exact hc.symm
  have h2 : ∀ s : ℝ, ed_D G s y (e i) = ed_dL G (s, y) (1, 0) (0, e i) := by
    intro s
    exact ed_sum_proj_e (fun j => ed_dL G (s, y) (1, 0) (0, e j)) i
  rw [h1]
  simp_rw [h2]
  have hd : ∀ s ∈ Set.uIcc (0 : ℝ) 1,
      HasDerivAt (fun r : ℝ => ed_L G (r, y) (0, e i)) (ed_dL G (s, y) (1, 0) (0, e i)) s := by
    intro s _
    exact ed_hasDerivAt_L hG ((hasDerivAt_id' s).prodMk (hasDerivAt_const s y)) (0, e i)
  have hci : Continuous fun s : ℝ => ed_dL G (s, y) (1, 0) (0, e i) :=
    (ed_contDiff_dL hG (1, 0) (0, e i)).continuous.comp (continuous_id.prodMk continuous_const)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd (hci.intervalIntegrable _ _)]

theorem ed_clm_ext {L L' : E 2 →L[ℝ] ℝ} (h : ∀ j, L (e j) = L' (e j)) : L = L' := by
  ext v
  rw [es_expand L v, es_expand L' v]
  exact Finset.sum_congr rfl fun j _ => by rw [h j]

/-- **Exactness is preserved along exact deformations.** -/
theorem isExactTorus_of_exactDeformation {G : ℝ × E 2 → Amb 2} (hG : IsExactDeformation G)
    (h0 : IsExactTorus (fun y => G (0, y))) : IsExactTorus (fun y => G (1, y)) := by
  obtain ⟨hGs, hLag, hex⟩ := hG
  obtain ⟨f0, hf0s, hf0p, hf0⟩ := h0
  choose! H hHs hHp hHd using hex
  have hper : ∀ s ∈ Set.Icc (0 : ℝ) 1, ∀ y k, G (s, y + latt k) = G (s, y) :=
    fun s hs => (hLag s hs).2.2.2
  have hder : ∀ s ∈ Set.Icc (0 : ℝ) 1, ∀ y j, ed_beta G (s, y) j = pd (H s) j y := by
    intro s hs y j
    rw [← hHd s hs y j, ed_dX hGs]
    rfl
  have hF := ed_hasFDerivAt_F hGs hHs hder
  set F : E 2 → ℝ := fun y => ∫ s in (0 : ℝ)..1, ed_K G s y with hFdef
  have hFd : Differentiable ℝ F := fun y => (hF y).differentiableAt
  have hf0d : Differentiable ℝ f0 := hf0s.differentiable (by norm_cast)
  have hprim : ∀ y i, pd (fun y => f0 y + F y) i y =
      lam0 (G (1, y)) (dX (fun y => G (1, y)) y i) := by
    intro y i
    unfold pd
    rw [fderiv_fun_add (hf0d y) (hFd y)]
    have h1 := hf0 y i
    have h2 := ed_pd_F hGs hHs hder y i
    unfold pd at h1 h2
    rw [ContinuousLinearMap.add_apply, h1, h2, ed_dX hGs, ed_dX hGs]
    simp only [ed_L]
    ring
  refine ⟨fun y => f0 y + F y, ?_, ?_, hprim⟩
  · rw [contDiff_infty_iff_fderiv]
    refine ⟨hf0d.add hFd, ?_⟩
    have hfd : fderiv ℝ (fun y => f0 y + F y) =
        fun y => ∑ j, ed_L G (1, y) (0, e j) • (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ) := by
      funext y
      refine ed_clm_ext fun j => ?_
      rw [ed_sum_proj_e (fun j => ed_L G (1, y) (0, e j)) j]
      have := hprim y j
      unfold pd at this
      rw [this, ed_dX hGs]
      rfl
    rw [hfd]
    refine ContDiff.sum fun j _ => ?_
    exact ((ed_contDiff_L hGs (0, e j)).comp (contDiff_const.prodMk contDiff_id)).smul contDiff_const
  · intro y k
    have hK : ∀ s ∈ Set.uIcc (0 : ℝ) 1, ed_K G s (y + latt k) = ed_K G s y := by
      intro s hs
      rw [Set.uIcc_of_le zero_le_one] at hs
      unfold ed_K ed_B ed_L
      rw [ed_hh_eq (hHs s hs) (hder s hs), ed_hh_eq (hHs s hs) (hder s hs), hper s hs y k,
        ed_fderiv_s_periodic hGs hper hs y k, hHp s hs y k]
    have hFp : F (y + latt k) = F y := intervalIntegral.integral_congr hK
    show f0 (y + latt k) + F (y + latt k) = f0 y + F y
    rw [hFp, hf0p y k]

/-! ### Proposition 2(ii), first part -/

/-- **Proposition 2(ii), first part** (assuming Gromov's theorem): `F_{N;m₁,m₂}` cannot be joined to an
embedded Lagrangian torus by an exact Lagrangian deformation, even after reparametrization. -/
theorem torusN_not_exactDeformation_embedded (hGromov : GromovTorus) {N : ℕ} (hN : 0 < N) (m₁ m₂ : ℕ)
    (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    ¬ ∃ (G : ℝ × E 2 → Amb 2) (ψ : E 2 → E 2) (A : Matrix (Fin 2) (Fin 2) ℤ),
      IsExactDeformation G ∧ ContDiff ℝ ∞ ψ ∧ (∀ y k, ψ (y + latt k) = ψ y + latt (A.mulVec k)) ∧
      (∀ y, G (0, y) = torusN N m₁ m₂ (ψ y)) ∧ IsEmbeddedTorus (fun y => G (1, y)) := by
  rintro ⟨G, ψ, A, hGd, hψs, hψp, hG0, hemb⟩
  obtain ⟨-, f, hfs, hfp, hfprim⟩ := isExactTorus_torusN hN m₁ m₂ hm₁ hm₂
  have hFd : Differentiable ℝ (torusN N m₁ m₂) :=
    (nc_contDiff_torusN hN _ _).differentiable (by norm_cast)
  have hfd : Differentiable ℝ f := hfs.differentiable (by norm_cast)
  have hψd : Differentiable ℝ ψ := hψs.differentiable (by norm_cast)
  have hprim : IsPrimitive (fun y => G (0, y)) (f ∘ ψ) := by
    have : (fun y => G (0, y)) = torusN N m₁ m₂ ∘ ψ := funext hG0
    rw [this]
    exact hfprim.comp_reparam hFd hfd hψd
  have h0 : IsExactTorus (fun y => G (0, y)) :=
    ⟨f ∘ ψ, hfs.comp hψs, fun y k => by simp only [Function.comp, hψp, hfp], hprim⟩
  exact hGromov (fun y => G (1, y)) (hGd.2.1 1 ⟨zero_le_one, le_rfl⟩) hemb
    (isExactTorus_of_exactDeformation hGd h0)

/-- info: 'Whitney.omega_flowVel' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms omega_flowVel

/-- info: 'Whitney.isExactTorus_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms isExactTorus_torusN

/-- info: 'Whitney.isExactTorus_of_exactDeformation' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms isExactTorus_of_exactDeformation

/-- info: 'Whitney.torusN_not_exactDeformation_embedded' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_not_exactDeformation_embedded

end Whitney
