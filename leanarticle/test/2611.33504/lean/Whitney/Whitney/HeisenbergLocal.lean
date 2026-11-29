import Whitney.Heisenberg
import Whitney.Germ
import Whitney.Globalize
import Whitney.Criterion

set_option autoImplicit false

/-!
# Local versions of the §2.5 identities

`Whitney/Heisenberg.lean` proves the identities `∇(½|X|²) = X^⊤`, `∇φ = J X^⊥`, `Δ(½|X|²) = n + ⟨H,X⟩`,
`Δφ = ⟨H, JX⟩` for globally defined immersions. Here the hypotheses (smoothness, immersion, Lagrangian,
height relation) hold only on an open set `U ∋ x`, as for a chart picture of an immersed manifold.
We also prove the product rule `tdiv_smul`, the Laplacian chain rule `lap_comp` and the formulas
for `ρ = (½|X|²)² + φ²`.
-/

open Filter Topology
open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

section Aux

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν] {X : EI ι → AmbI ν} {x : EI ι}

/-- Product rule: `div(a V) = a div V + ⟨∇a, V⟩`. -/
theorem tdiv_smul {a : EI ι → ℝ} {V : EI ι → AmbI ν} (ha : DifferentiableAt ℝ a x)
    (hV : DifferentiableAt ℝ V x) :
    tdiv X (fun y => a y • V y) x = a x * tdiv X V x +
      ∑ i, ∑ j, (metric X x)⁻¹ i j * pd a i x * ⟪V x, dX X x j⟫ := by
  have h : HasFDerivAt (fun y => a y • V y) (a x • fderiv ℝ V x + (fderiv ℝ a x).smulRight (V x)) x :=
    ha.hasFDerivAt.smul hV.hasFDerivAt
  unfold tdiv
  rw [h.fderiv]
  simp only [add_apply, smul_apply,
    ContinuousLinearMap.smulRight_apply, inner_add_left, real_inner_smul_left, mul_add,
    Finset.sum_add_distrib]
  congr 1
  · rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    ring
  · refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    simp only [pd]
    ring

theorem hl_tdiv_add {V W : EI ι → AmbI ν} (hV : DifferentiableAt ℝ V x)
    (hW : DifferentiableAt ℝ W x) :
    tdiv X (fun y => V y + W y) x = tdiv X V x + tdiv X W x := by
  have h : fderiv ℝ (fun y => V y + W y) x = fderiv ℝ V x + fderiv ℝ W x :=
    (hV.hasFDerivAt.add hW.hasFDerivAt).fderiv
  unfold tdiv
  rw [h]
  simp only [add_apply, inner_add_left, mul_add, Finset.sum_add_distrib]

theorem hl_pd_comp {f : EI ι → ℝ} {Φ : ℝ → ℝ} {Φ' : ℝ} (hf : DifferentiableAt ℝ f x)
    (hΦ : HasDerivAt Φ Φ' (f x)) (i : ι) :
    pd (fun y' => Φ (f y')) i x = Φ' * pd f i x := by
  have h := hΦ.comp_hasFDerivAt x hf.hasFDerivAt
  unfold pd
  rw [show (fun y' => Φ (f y')) = Φ ∘ f from rfl, h.fderiv]
  simp

theorem hl_pd_add {f g : EI ι → ℝ} (hf : DifferentiableAt ℝ f x) (hg : DifferentiableAt ℝ g x)
    (i : ι) : pd (fun y' => f y' + g y') i x = pd f i x + pd g i x := by
  unfold pd
  have h : fderiv ℝ (fun y' => f y' + g y') x = fderiv ℝ f x + fderiv ℝ g x :=
    (hf.hasFDerivAt.add hg.hasFDerivAt).fderiv
  rw [h]
  simp

theorem hl_tgrad_comp {f : EI ι → ℝ} {Φ : ℝ → ℝ} {Φ' : ℝ} (hf : DifferentiableAt ℝ f x)
    (hΦ : HasDerivAt Φ Φ' (f x)) :
    tgrad X (fun y' => Φ (f y')) x = Φ' • tgrad X f x := by
  unfold tgrad
  simp only [hl_pd_comp hf hΦ, Finset.smul_sum, smul_smul]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  congr 1
  ring

theorem hl_tgrad_add {f g : EI ι → ℝ} (hf : DifferentiableAt ℝ f x)
    (hg : DifferentiableAt ℝ g x) :
    tgrad X (fun y' => f y' + g y') x = tgrad X f x + tgrad X g x := by
  unfold tgrad
  simp only [hl_pd_add hf hg, mul_add, add_smul, Finset.sum_add_distrib]

/-- `|∇f|² = gⁱʲ ∂ᵢf ∂ⱼf`. -/
theorem hl_normSq_tgrad (hI : IsImmersionAt X x) (f : EI ι → ℝ) :
    ‖tgrad X f x‖ ^ 2 = ∑ i, ∑ j, (metric X x)⁻¹ i j * pd f i x * pd f j x := by
  rw [← real_inner_self_eq_norm_sq]
  show ⟪∑ i, ∑ j, ((metric X x)⁻¹ i j * pd f i x) • dX X x j, tgrad X f x⟫ = _
  have hj : ∀ j, ⟪dX X x j, tgrad X f x⟫ = pd f j x := fun j => by
    rw [real_inner_comm]; exact inner_tgrad_dX hI f j
  simp only [sum_inner, real_inner_smul_left, hj]

/-- Differentiability of `tgrad Y f` at `x` for a global smooth immersion `Y`. -/
theorem hl_diff_tgrad {Y : EI ι → AmbI ν} (hY : ContDiff ℝ ∞ Y) (hI : ∀ y, IsImmersionAt Y y)
    {f : EI ι → ℝ} (hf : ContDiffAt ℝ ∞ f x) :
    DifferentiableAt ℝ (fun y => tgrad Y f y) x := by
  unfold tgrad
  refine DifferentiableAt.fun_sum fun i _ => DifferentiableAt.fun_sum fun j _ => ?_
  have hpd : ContDiffAt ℝ ∞ (fun y => pd f i y) x := by
    unfold pd
    exact (hf.fderiv_right (m := ∞) (by simp)).clm_apply contDiffAt_const
  exact (((contDiff_inv_metric_apply hY hI i j).contDiffAt.mul hpd).smul
    (contDiff_dX hY j).contDiffAt).differentiableAt (by simp)

theorem hl_diff_tgrad_local {U : Set (EI ι)} (hU : IsOpen U) (hx : x ∈ U)
    (hX : ContDiffOn ℝ ∞ X U) (hI : ∀ y ∈ U, IsImmersionAt X y) {f : EI ι → ℝ}
    (hf : ContDiffAt ℝ ∞ f x) : DifferentiableAt ℝ (fun y => tgrad X f y) x := by
  obtain ⟨Y, hYs, hYi, hY⟩ := exists_global_immersion hU hx hX (hI x hx)
  exact (hl_diff_tgrad hYs hYi hf).congr_of_eventuallyEq
    (eventuallyEq_tgrad hY.symm Filter.EventuallyEq.rfl)

theorem hl_pd_half (hXd : DifferentiableAt ℝ X x) (i : ι) :
    pd (fun y => ‖X y‖ ^ 2 / 2) i x = ⟪X x, dX X x i⟫ := by
  have h := (hXd.hasFDerivAt.norm_sq).const_mul (1 / 2 : ℝ)
  have e : (fun y => ‖X y‖ ^ 2 / 2) = fun y => (1 / 2 : ℝ) * ‖X y‖ ^ 2 :=
    funext fun _ => by ring
  unfold pd
  rw [e, h.fderiv]
  simp [dX]

theorem hl_tgrad_half (hXd : DifferentiableAt ℝ X x) :
    tgrad X (fun y => ‖X y‖ ^ 2 / 2) x = proj X x (X x) := by
  simp only [tgrad, proj, hl_pd_half hXd]

theorem hl_tdiv_JX {ι : Type*} [Fintype ι] [DecidableEq ι] {X : EI ι → AmbI ι} {x : EI ι}
    (hXd : DifferentiableAt ℝ X x) (hL : IsLagrangianAt X x) :
    tdiv X (fun y => J (X y)) x = 0 := by
  have hd : fderiv ℝ (fun y => J (X y)) x = (J (ν := ι)).comp (fderiv ℝ X x) :=
    ((J (ν := ι)).hasFDerivAt.comp x hXd.hasFDerivAt).fderiv
  have hL' : ∀ i j, ⟪J (dX X x i), dX X x j⟫ = 0 := hL
  unfold tdiv
  rw [hd]
  simp only [ContinuousLinearMap.comp_apply]
  refine Finset.sum_eq_zero fun i _ => Finset.sum_eq_zero fun j _ => ?_
  have : ⟪J (fderiv ℝ X x (e i)), dX X x j⟫ = 0 := hL' i j
  rw [this, mul_zero]

end Aux

section Local

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {X : EI ι → AmbI ι} {x : EI ι} {U : Set (EI ι)}

theorem hl_proj_J (hI : IsImmersionAt X x) (hL : IsLagrangianAt X x) (v : AmbI ι) :
    proj X x (J v) = J (perp X x v) := by
  have h := congrArg J (J_proj_J hI hL v)
  rw [J_J, map_neg] at h
  exact neg_inj.1 h

theorem lap_half_normSq_local (hU : IsOpen U) (hx : x ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : ∀ y ∈ U, IsImmersionAt X y) :
    tdiv X (fun y => tgrad X (fun y' => ‖X y'‖ ^ 2 / 2) y) x =
      (Fintype.card ι : ℝ) + ⟪meanCurv X x, X x⟫ := by
  obtain ⟨Y, hYs, hYi, hY⟩ := exists_global_immersion hU hx hX (hI x hx)
  have hXY : X =ᶠ[𝓝 x] Y := hY.symm
  have hf : (fun y' => ‖X y'‖ ^ 2 / 2) =ᶠ[𝓝 x] fun y' => ‖Y y'‖ ^ 2 / 2 :=
    hXY.mono fun y hy => by simp [hy]
  have h1 := tdiv_congr hXY (eventuallyEq_tgrad hXY hf)
  rw [h1, lap_half_normSq hYs hYi x, meanCurv_congr hXY, hXY.eq_of_nhds]

theorem tgrad_height_local (hx : x ∈ U) (hI : ∀ y ∈ U, IsImmersionAt X y)
    (hL : ∀ y ∈ U, IsLagrangianAt X y) {φ : EI ι → ℝ}
    (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) :
    tgrad X φ x = J (perp X x (X x)) := by
  have h : tgrad X φ x = proj X x (J (X x)) := by simp only [tgrad, proj, hφ x hx]
  rw [h, hl_proj_J (hI x hx) (hL x hx)]

theorem lap_height_local (hU : IsOpen U) (hx : x ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : ∀ y ∈ U, IsImmersionAt X y) (hL : ∀ y ∈ U, IsLagrangianAt X y) {φ : EI ι → ℝ}
    (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) :
    tdiv X (fun y => tgrad X φ y) x = ⟪meanCurv X x, J (X x)⟫ := by
  obtain ⟨Y, hYs, hYi, hY⟩ := exists_global_immersion hU hx hX (hI x hx)
  have hXY : X =ᶠ[𝓝 x] Y := hY.symm
  have hev : (fun y => tgrad X φ y) =ᶠ[𝓝 x] fun y => proj Y y (J (Y y)) := by
    filter_upwards [hU.mem_nhds hx, hXY.eventuallyEq_nhds] with y hyU hy
    have h : tgrad X φ y = proj X y (J (X y)) := by simp only [tgrad, proj, hφ y hyU]
    rw [h, proj_congr hy, hy.eq_of_nhds]
  have hJ : ContDiff ℝ ∞ fun y => J (Y y) := (J (ν := ι)).contDiff.comp hYs
  have hXd : DifferentiableAt ℝ X x := (hX.contDiffAt (hU.mem_nhds hx)).differentiableAt (by simp)
  have h0 : tdiv Y (fun y => J (Y y)) x = 0 := by
    have h := tdiv_congr hXY (V := fun y => J (X y)) (W := fun y => J (Y y))
      (hXY.mono fun y hy => by simp only [hy])
    rw [← h]
    exact hl_tdiv_JX hXd (hL x hx)
  rw [tdiv_congr hXY hev, tdiv_proj hYs hYi hJ x, h0, zero_add, meanCurv_congr hXY,
    hXY.eq_of_nhds]

/-- Chain rule for the Laplacian: `Δ(Φ ∘ f) = Φ'(f) Δf + Φ''(f) |∇f|²`. -/
theorem lap_comp (hU : IsOpen U) (hx : x ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : ∀ y ∈ U, IsImmersionAt X y) {f : EI ι → ℝ} (hf : ContDiffOn ℝ ∞ f U)
    {Φ Φ' Φ'' : ℝ → ℝ} (hΦ : ∀ t, HasDerivAt Φ (Φ' t) t) (hΦ' : ∀ t, HasDerivAt Φ' (Φ'' t) t) :
    tdiv X (fun y => tgrad X (fun y' => Φ (f y')) y) x =
      Φ' (f x) * tdiv X (fun y => tgrad X f y) x + Φ'' (f x) * ‖tgrad X f x‖ ^ 2 := by
  have hfc : ContDiffAt ℝ ∞ f x := hf.contDiffAt (hU.mem_nhds hx)
  have hfd : DifferentiableAt ℝ f x := hfc.differentiableAt (by simp)
  have hev : (fun y => tgrad X (fun y' => Φ (f y')) y) =ᶠ[𝓝 x]
      fun y => Φ' (f y) • tgrad X f y := by
    filter_upwards [hU.mem_nhds hx] with y hy
    exact hl_tgrad_comp ((hf.contDiffAt (hU.mem_nhds hy)).differentiableAt (by simp)) (hΦ _)
  have ha : DifferentiableAt ℝ (fun y => Φ' (f y)) x :=
    ((hΦ' (f x)).differentiableAt).comp x hfd
  have hV := hl_diff_tgrad_local hU hx hX hI hfc
  rw [tdiv_congr (Filter.EventuallyEq.refl _ X) hev, tdiv_smul ha hV]
  congr 1
  rw [hl_normSq_tgrad (hI x hx), Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [hl_pd_comp (Φ := Φ') hfd (hΦ' _) i, inner_tgrad_dX (hI x hx)]
  ring

/-- The Laplacian of `ρ = (½|X|²)² + φ²`. -/
theorem lap_rho (hU : IsOpen U) (hx : x ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : ∀ y ∈ U, IsImmersionAt X y) (hL : ∀ y ∈ U, IsLagrangianAt X y) {φ : EI ι → ℝ}
    (hφs : ContDiffOn ℝ ∞ φ U) (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) :
    tdiv X (fun y => tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2 + φ y' ^ 2) y) x =
      2 * (‖X x‖ ^ 2 / 2) * (Fintype.card ι + ⟪meanCurv X x, X x⟫) + 2 * ‖proj X x (X x)‖ ^ 2 +
        2 * φ x * ⟪meanCurv X x, J (X x)⟫ + 2 * ‖perp X x (X x)‖ ^ 2 := by
  have hs : ContDiffOn ℝ ∞ (fun y' => ‖X y'‖ ^ 2 / 2) U := fun y hy =>
    (((hX y hy).norm_sq ℝ).div_const 2)
  have hsc : ∀ y ∈ U, ContDiffAt ℝ ∞ (fun y' => ‖X y'‖ ^ 2 / 2) y := fun y hy =>
    hs.contDiffAt (hU.mem_nhds hy)
  have hφc : ∀ y ∈ U, ContDiffAt ℝ ∞ φ y := fun y hy => hφs.contDiffAt (hU.mem_nhds hy)
  have hs2 : ∀ y ∈ U, ContDiffAt ℝ ∞ (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2) y := fun y hy =>
    (hsc y hy).pow 2
  have hφ2 : ∀ y ∈ U, ContDiffAt ℝ ∞ (fun y' => φ y' ^ 2) y := fun y hy => (hφc y hy).pow 2
  have hev : (fun y => tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2 + φ y' ^ 2) y) =ᶠ[𝓝 x]
      fun y => tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2) y + tgrad X (fun y' => φ y' ^ 2) y := by
    filter_upwards [hU.mem_nhds hx] with y hy
    exact hl_tgrad_add ((hs2 y hy).differentiableAt (by simp))
      ((hφ2 y hy).differentiableAt (by simp))
  have hV := hl_diff_tgrad_local hU hx hX hI (hs2 x hx)
  have hW := hl_diff_tgrad_local hU hx hX hI (hφ2 x hx)
  have hsum : tdiv X (fun y => tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2) y +
        tgrad X (fun y' => φ y' ^ 2) y) x =
      tdiv X (fun y => tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2) y) x +
        tdiv X (fun y => tgrad X (fun y' => φ y' ^ 2) y) x := hl_tdiv_add hV hW
  have hΦ : ∀ t : ℝ, HasDerivAt (fun s : ℝ => s ^ 2) (2 * t) t := fun t => by
    simpa using hasDerivAt_pow 2 t
  have hΦ' : ∀ t : ℝ, HasDerivAt (fun s : ℝ => 2 * s) 2 t := fun t => by
    simpa using (hasDerivAt_id t).const_mul (2 : ℝ)
  have h1 : tdiv X (fun y => tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2) y) x =
      2 * (‖X x‖ ^ 2 / 2) * tdiv X (fun y => tgrad X (fun y' => ‖X y'‖ ^ 2 / 2) y) x +
        2 * ‖tgrad X (fun y' => ‖X y'‖ ^ 2 / 2) x‖ ^ 2 :=
    lap_comp (Φ := fun s : ℝ => s ^ 2) (Φ' := fun s : ℝ => 2 * s) (Φ'' := fun _ => 2)
      hU hx hX hI hs hΦ hΦ'
  have h2 : tdiv X (fun y => tgrad X (fun y' => φ y' ^ 2) y) x =
      2 * φ x * tdiv X (fun y => tgrad X φ y) x + 2 * ‖tgrad X φ x‖ ^ 2 :=
    lap_comp (Φ := fun s : ℝ => s ^ 2) (Φ' := fun s : ℝ => 2 * s) (Φ'' := fun _ => 2)
      hU hx hX hI hφs hΦ hΦ'
  have hXd : DifferentiableAt ℝ X x := (hX.contDiffAt (hU.mem_nhds hx)).differentiableAt (by simp)
  rw [tdiv_congr (Filter.EventuallyEq.refl _ X) hev, hsum, h1, h2,
    lap_half_normSq_local hU hx hX hI, lap_height_local hU hx hX hI hL hφ,
    hl_tgrad_half hXd, tgrad_height_local hx hI hL hφ, hz_norm_J]
  ring

theorem tgrad_rho (hx : x ∈ U) (hX : ContDiffOn ℝ ∞ X U) (hU : IsOpen U)
    (hI : ∀ y ∈ U, IsImmersionAt X y) (hL : ∀ y ∈ U, IsLagrangianAt X y) {φ : EI ι → ℝ}
    (hφs : ContDiffOn ℝ ∞ φ U) (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) :
    tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2 + φ y' ^ 2) x =
      (‖X x‖ ^ 2) • proj X x (X x) + (2 * φ x) • J (perp X x (X x)) := by
  have hXc : ContDiffAt ℝ ∞ X x := hX.contDiffAt (hU.mem_nhds hx)
  have hXd : DifferentiableAt ℝ X x := hXc.differentiableAt (by simp)
  have hsc : ContDiffAt ℝ ∞ (fun y' => ‖X y'‖ ^ 2 / 2) x := (hXc.norm_sq ℝ).div_const 2
  have hφc : ContDiffAt ℝ ∞ φ x := hφs.contDiffAt (hU.mem_nhds hx)
  have hΦ : ∀ t : ℝ, HasDerivAt (fun s : ℝ => s ^ 2) (2 * t) t := fun t => by
    simpa using hasDerivAt_pow 2 t
  have h1 : tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2) x =
      (2 * (‖X x‖ ^ 2 / 2)) • tgrad X (fun y' => ‖X y'‖ ^ 2 / 2) x :=
    hl_tgrad_comp (Φ := fun s : ℝ => s ^ 2) (hsc.differentiableAt (by simp)) (hΦ _)
  have h2 : tgrad X (fun y' => φ y' ^ 2) x = (2 * φ x) • tgrad X φ x :=
    hl_tgrad_comp (Φ := fun s : ℝ => s ^ 2) (hφc.differentiableAt (by simp)) (hΦ _)
  have hadd : tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2 + φ y' ^ 2) x =
      tgrad X (fun y' => (‖X y'‖ ^ 2 / 2) ^ 2) x + tgrad X (fun y' => φ y' ^ 2) x :=
    hl_tgrad_add ((hsc.pow 2).differentiableAt (by simp)) ((hφc.pow 2).differentiableAt (by simp))
  rw [hadd, h1, h2, hl_tgrad_half hXd, tgrad_height_local hx hI hL hφ]
  congr 2
  ring

/-- info: 'Whitney.tdiv_smul' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms tdiv_smul
/-- info: 'Whitney.lap_half_normSq_local' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms lap_half_normSq_local
/-- info: 'Whitney.tgrad_height_local' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms tgrad_height_local
/-- info: 'Whitney.lap_height_local' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms lap_height_local
/-- info: 'Whitney.lap_comp' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms lap_comp
/-- info: 'Whitney.lap_rho' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms lap_rho
/-- info: 'Whitney.tgrad_rho' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms tgrad_rho

end Local

end Whitney
