import Whitney.Immersion
import Whitney.ZeroDirections
import Mathlib.Analysis.Calculus.Taylor
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Asymptotics.Defs

set_option autoImplicit false

/-!
# Local estimates at a zero of a Lagrangian immersion (coordinates)

Let `X : ℝᵏ → ℂⁿ` be smooth on an open `U ∋ y₀`, an immersion at `y₀`, Lagrangian at `y₀`, with
`X y₀ = 0`, and let `φ` be a height: `dφ = ⟨J X, dX⟩`, `φ y₀ = 0`. With `r = ‖y − y₀‖`:

* `norm_ge_near_zero`: `|X| ≥ c r`;
* `norm_le_near_zero`: `|X| ≤ C r`, `|DX| ≤ C`;
* `fderiv_height_le`: `|dφ| ≤ C r²`;
* `height_le`: `|φ| ≤ C r³`;
* `normSq_expansion`: `| |X|² − |A(y−y₀)|² | ≤ C r³`.

This is the local analysis in the proof of Proposition 1(ii) of Chen–Warren.
-/

open Filter Topology Metric
open scoped ContDiff RealInnerProductSpace

noncomputable section

namespace Whitney

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

theorem ze_norm_J (w : AmbI ι) : ‖J w‖ = ‖w‖ := by
  have h := inner_J_J w w
  rw [real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq] at h
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 h

theorem ze_sum_e (v : EI ι) : ∑ i, v i • e i = v := by
  have := (EuclideanSpace.basisFun ι ℝ).sum_repr v
  simpa [EuclideanSpace.basisFun_apply] using this

theorem ze_inj {X : EI ι → AmbI ι} {y : EI ι} (h : IsImmersionAt X y) :
    Function.Injective (fderiv ℝ X y) := by
  rw [injective_iff_map_eq_zero]
  intro v hv
  have hsum : ∑ i, v i • dX X y i = 0 := by
    calc ∑ i, v i • dX X y i = fderiv ℝ X y v := by
          conv_rhs => rw [← ze_sum_e v]
          simp only [map_sum, map_smul, dX]
      _ = 0 := hv
  have := Fintype.linearIndependent_iff.1 h (fun i => v i) hsum
  ext j
  simpa using this j

/-- A Lagrangian immersion has `⟨J A u, A v⟩ = 0` for all `u, v`. -/
theorem ze_lagr {X : EI ι → AmbI ι} {y : EI ι} (h : IsLagrangianAt X y) (u v : EI ι) :
    ⟪J (fderiv ℝ X y u), fderiv ℝ X y v⟫ = 0 := by
  have h1 : ∀ j, ⟪J (fderiv ℝ X y u), fderiv ℝ X y (e j)⟫ = 0 := by
    intro j
    conv_lhs => rw [← ze_sum_e u]
    simp only [map_sum, map_smul, sum_inner, inner_smul_left]
    refine Finset.sum_eq_zero fun i _ => ?_
    have := h i j
    simp only [dX] at this
    simp [this]
  conv_lhs => rw [← ze_sum_e v]
  simp only [map_sum, map_smul, inner_sum, inner_smul_right]
  exact Finset.sum_eq_zero fun j _ => by rw [h1 j, mul_zero]

/-- The derivative of a height is `⟨J X, DX ·⟩` in all directions. -/
theorem ze_fderiv_height {X : EI ι → AmbI ι} {φ : EI ι → ℝ} {y : EI ι}
    (h : ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) (v : EI ι) :
    fderiv ℝ φ y v = ⟪J (X y), fderiv ℝ X y v⟫ := by
  rw [← ze_sum_e v]
  simp only [map_sum, map_smul, inner_sum, inner_smul_right, smul_eq_mul]
  refine Finset.sum_congr rfl fun i _ => ?_
  have := h i
  simp only [pd, dX] at this
  rw [this]

theorem ze_alg (a r b d : AmbI ι) (hl : ⟪J a, b⟫ = 0) :
    ⟪J (a + r), b + d⟫ = ⟪J a, d⟫ + ⟪J r, b + d⟫ := by
  simp only [map_add, inner_add_left, inner_add_right, hl]
  ring

/-- First-order Taylor with quadratic remainder and Lipschitz derivative, on a small ball. -/
theorem ze_taylor {f : EI ι → AmbI ι} {U : Set (EI ι)} (hU : IsOpen U) (hf : ContDiffOn ℝ ∞ f U)
    {y₀ : EI ι} (hy₀ : y₀ ∈ U) :
    ∃ C ε : ℝ, 0 ≤ C ∧ 0 < ε ∧ ∀ y, ‖y - y₀‖ ≤ ε →
      y ∈ U ∧ ‖fderiv ℝ f y - fderiv ℝ f y₀‖ ≤ C * ‖y - y₀‖ ∧
      ‖f y - f y₀ - fderiv ℝ f y₀ (y - y₀)‖ ≤ C * ‖y - y₀‖ ^ 2 := by
  obtain ⟨ε₀, hε₀, hball⟩ := Metric.isOpen_iff.1 hU y₀ hy₀
  set ε := ε₀ / 2 with hε
  have hεpos : 0 < ε := by positivity
  have hsub : closedBall y₀ ε ⊆ U := fun z hz =>
    hball (by
      rw [mem_ball]; rw [mem_closedBall] at hz; linarith)
  have hdf : ∀ z ∈ U, DifferentiableAt ℝ f z := fun z hz =>
    (hf.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hz)
  have hg : ContDiffOn ℝ 1 (fun z => fderiv ℝ f z) U :=
    hf.fderiv_of_isOpen hU (by first | exact WithTop.coe_le_coe.2 le_top | decide)
  have hdg : ∀ z ∈ U, DifferentiableAt ℝ (fun z => fderiv ℝ f z) z := fun z hz =>
    (hg.differentiableOn (by simp)).differentiableAt (hU.mem_nhds hz)
  have hg2 : ContDiffOn ℝ 0 (fun z => fderiv ℝ (fun z => fderiv ℝ f z) z) U :=
    hg.fderiv_of_isOpen hU (by simp)
  have hcont := hg2.continuousOn.mono hsub
  obtain ⟨C0, hC0⟩ := (isCompact_closedBall y₀ ε).exists_bound_of_continuousOn (E := EI ι →L[ℝ] EI ι →L[ℝ] AmbI ι) hcont
  set C := max C0 0 with hC
  have hC0' : 0 ≤ C := le_max_right _ _
  refine ⟨C, ε, hC0', hεpos, fun y hy => ?_⟩
  have hyb : y ∈ closedBall y₀ ε := by rw [mem_closedBall, dist_eq_norm]; exact hy
  refine ⟨hsub hyb, ?_, ?_⟩
  · have := Convex.norm_image_sub_le_of_norm_fderiv_le
      (f := fun z => fderiv ℝ f z) (s := closedBall y₀ ε) (C := C)
      (fun z hz => hdg z (hsub hz))
      (fun z hz => (hC0 z hz).trans (le_max_left _ _)) (convex_closedBall y₀ ε)
      (mem_closedBall_self hεpos.le) hyb
    exact this
  · set ρ := ‖y - y₀‖ with hρ
    have hρ0 : 0 ≤ ρ := norm_nonneg _
    have hyρ : y ∈ closedBall y₀ ρ := by rw [mem_closedBall, dist_eq_norm]
    have hsub2 : closedBall y₀ ρ ⊆ closedBall y₀ ε := closedBall_subset_closedBall hy
    have key := Convex.norm_image_sub_le_of_norm_hasFDerivWithin_le
      (f := fun z => f z - f y₀ - fderiv ℝ f y₀ (z - y₀))
      (f' := fun z => fderiv ℝ f z - fderiv ℝ f y₀) (s := closedBall y₀ ρ) (C := C * ρ)
      (x := y₀) (y := y)
      (fun z hz => by
        have h1 := (hdf z (hsub (hsub2 hz))).hasFDerivAt
        have h2 : HasFDerivAt (fun z : EI ι => fderiv ℝ f y₀ (z - y₀)) (fderiv ℝ f y₀) z := by
          have h := ((fderiv ℝ f y₀).hasFDerivAt (x := z - y₀)).comp z
            ((hasFDerivAt_id z).sub_const y₀)
          rw [ContinuousLinearMap.comp_id] at h
          exact h
        have := (h1.sub_const (f y₀)).sub h2
        exact this.hasFDerivWithinAt)
      (fun z hz => by
        have h3 : ‖z - y₀‖ ≤ ρ := by
          rw [mem_closedBall, dist_eq_norm] at hz; exact hz
        have h4 : ‖fderiv ℝ f z - fderiv ℝ f y₀‖ ≤ C * ‖z - y₀‖ := by
          have := Convex.norm_image_sub_le_of_norm_fderiv_le
            (f := fun z => fderiv ℝ f z) (s := closedBall y₀ ε) (C := C)
            (fun z hz => hdg z (hsub hz))
            (fun z hz => (hC0 z hz).trans (le_max_left _ _)) (convex_closedBall y₀ ε)
            (mem_closedBall_self hεpos.le) (hsub2 hz)
          exact this
        calc _ ≤ C * ‖z - y₀‖ := h4
          _ ≤ C * ρ := mul_le_mul_of_nonneg_left h3 hC0')
      (convex_closedBall y₀ ρ) (mem_closedBall_self hρ0) hyρ
    simp only [sub_self, map_zero, sub_zero] at key
    calc _ ≤ C * ρ * ‖y - y₀‖ := key
      _ = C * ρ ^ 2 := by rw [← hρ]; ring

variable {X : EI ι → AmbI ι} {y₀ : EI ι} {U : Set (EI ι)} {φ : EI ι → ℝ}

/-- `|X(y)| ≥ c r` near `y₀`. -/
theorem norm_ge_near_zero (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hI : IsImmersionAt X y₀) (h0 : X y₀ = 0) :
    ∃ c δ : ℝ, 0 < c ∧ 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ → c * ‖y - y₀‖ ≤ ‖X y‖ := by
  obtain ⟨m, hm, hlow⟩ := zd_lower (ze_inj hI)
  obtain ⟨C, ε, hC, hε, hT⟩ := ze_taylor hU hX hy₀
  refine ⟨m / 2, min ε (m / (2 * (C + 1))), by positivity, by positivity, fun y hy => ?_⟩
  have hyε : ‖y - y₀‖ ≤ ε := (lt_min_iff.1 hy).1.le
  have hyd : ‖y - y₀‖ < m / (2 * (C + 1)) := (lt_min_iff.1 hy).2
  obtain ⟨-, -, hR⟩ := hT y hyε
  rw [h0, sub_zero] at hR
  set r := ‖y - y₀‖ with hr
  have hr0 : 0 ≤ r := norm_nonneg _
  have h1 := hlow (y - y₀)
  have h2 : ‖fderiv ℝ X y₀ (y - y₀)‖ ≤ ‖X y‖ + ‖X y - fderiv ℝ X y₀ (y - y₀)‖ := by
    have := norm_sub_le (X y) (X y - fderiv ℝ X y₀ (y - y₀))
    simpa [norm_sub_rev] using this
  have h3 : (C + 1) * r < m / 2 := by
    rw [lt_div_iff₀ (by norm_num)]
    rw [lt_div_iff₀ (by positivity)] at hyd
    nlinarith
  nlinarith [mul_nonneg hC hr0, mul_nonneg hr0 hr0]

/-- `|X(y)| ≤ C r`, `|DX(y)| ≤ C`. -/
theorem norm_le_near_zero (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (h0 : X y₀ = 0) :
    ∃ C δ : ℝ, 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ → ‖X y‖ ≤ C * ‖y - y₀‖ ∧ ‖fderiv ℝ X y‖ ≤ C := by
  obtain ⟨C, ε, hC, hε, hT⟩ := ze_taylor hU hX hy₀
  refine ⟨‖fderiv ℝ X y₀‖ + C * ε, ε, hε, fun y hy => ?_⟩
  obtain ⟨-, hD, hR⟩ := hT y hy.le
  rw [h0, sub_zero] at hR
  have hr0 : 0 ≤ ‖y - y₀‖ := norm_nonneg _
  have hrε : ‖y - y₀‖ ≤ ε := hy.le
  have hAu : ‖fderiv ℝ X y₀ (y - y₀)‖ ≤ ‖fderiv ℝ X y₀‖ * ‖y - y₀‖ :=
    (fderiv ℝ X y₀).le_opNorm _
  have hCr : C * ‖y - y₀‖ ≤ C * ε := mul_le_mul_of_nonneg_left hrε hC
  constructor
  · have h5 : ‖X y‖ ≤ ‖fderiv ℝ X y₀ (y - y₀)‖ + ‖X y - fderiv ℝ X y₀ (y - y₀)‖ := by
      have := norm_add_le (fderiv ℝ X y₀ (y - y₀)) (X y - fderiv ℝ X y₀ (y - y₀))
      simpa using this
    nlinarith [mul_le_mul_of_nonneg_right hCr hr0]
  · have := norm_add_le (fderiv ℝ X y₀) (fderiv ℝ X y - fderiv ℝ X y₀)
    rw [add_sub_cancel] at this
    linarith

/-- `|dφ(y)| ≤ C r²`: the height is flat to second order at a zero. -/
theorem fderiv_height_le (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hL : IsLagrangianAt X y₀) (h0 : X y₀ = 0)
    (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) :
    ∃ C δ : ℝ, 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ → ‖fderiv ℝ φ y‖ ≤ C * ‖y - y₀‖ ^ 2 := by
  obtain ⟨C, ε, hC, hε, hT⟩ := ze_taylor hU hX hy₀
  set A := fderiv ℝ X y₀ with hA
  refine ⟨‖A‖ * C + C * (‖A‖ + C * ε), ε, hε, fun y hy => ?_⟩
  obtain ⟨hyU, hD, hR⟩ := hT y hy.le
  rw [h0, sub_zero] at hR
  set r := ‖y - y₀‖ with hr
  have hr0 : 0 ≤ r := norm_nonneg _
  have hrε : r ≤ ε := hy.le
  have hAu : ‖A (y - y₀)‖ ≤ ‖A‖ * r := A.le_opNorm _
  have hDX : ‖fderiv ℝ X y‖ ≤ ‖A‖ + C * ε := by
    have := norm_add_le A (fderiv ℝ X y - A)
    rw [add_sub_cancel] at this
    have := mul_le_mul_of_nonneg_left hrε hC
    linarith
  have hnn : 0 ≤ ‖A‖ * C + C * (‖A‖ + C * ε) := by positivity
  refine ContinuousLinearMap.opNorm_le_bound _ (by positivity) fun v => ?_
  rw [ze_fderiv_height (hφ y hyU) v]
  have hXy : X y = A (y - y₀) + (X y - A (y - y₀)) := by abel
  have hDv : fderiv ℝ X y v = A v + (fderiv ℝ X y - A) v := by simp
  rw [hXy, hDv, ze_alg _ _ _ _ (ze_lagr hL _ _)]
  rw [← hDv]
  set R := X y - A (y - y₀) with hRdef
  have e1 : |⟪J (A (y - y₀)), (fderiv ℝ X y - A) v⟫| ≤
      ‖A (y - y₀)‖ * (‖fderiv ℝ X y - A‖ * ‖v‖) := by
    refine (abs_real_inner_le_norm _ _).trans ?_
    rw [ze_norm_J]
    exact mul_le_mul_of_nonneg_left ((fderiv ℝ X y - A).le_opNorm v) (norm_nonneg _)
  have e2 : |⟪J R, fderiv ℝ X y v⟫| ≤ ‖R‖ * (‖fderiv ℝ X y‖ * ‖v‖) := by
    refine (abs_real_inner_le_norm _ _).trans ?_
    rw [ze_norm_J]
    exact mul_le_mul_of_nonneg_left ((fderiv ℝ X y).le_opNorm v) (norm_nonneg _)
  have hv0 : 0 ≤ ‖v‖ := norm_nonneg _
  have e3 : ‖A (y - y₀)‖ * (‖fderiv ℝ X y - A‖ * ‖v‖) ≤ (‖A‖ * r) * ((C * r) * ‖v‖) := by
    apply mul_le_mul hAu (mul_le_mul_of_nonneg_right hD hv0) (by positivity) (by positivity)
  have e4 : ‖R‖ * (‖fderiv ℝ X y‖ * ‖v‖) ≤ (C * r ^ 2) * ((‖A‖ + C * ε) * ‖v‖) := by
    apply mul_le_mul hR (mul_le_mul_of_nonneg_right hDX hv0) (by positivity) (by positivity)
  have e5 : |⟪J (A (y - y₀)), (fderiv ℝ X y - A) v⟫ + ⟪J R, fderiv ℝ X y v⟫| ≤
      |⟪J (A (y - y₀)), (fderiv ℝ X y - A) v⟫| + |⟪J R, fderiv ℝ X y v⟫| := abs_add_le _ _
  rw [Real.norm_eq_abs]
  nlinarith

/-- `|φ(y)| ≤ C r³`. -/
theorem height_le (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (hφs : ContDiffOn ℝ ∞ φ U)
    (hL : IsLagrangianAt X y₀) (h0 : X y₀ = 0)
    (hφ : ∀ y ∈ U, ∀ i, pd φ i y = ⟪J (X y), dX X y i⟫) (hφ0 : φ y₀ = 0) :
    ∃ C δ : ℝ, 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ → |φ y| ≤ C * ‖y - y₀‖ ^ 3 := by
  obtain ⟨C, δ, hδ, hb⟩ := fderiv_height_le hU hy₀ hX hL h0 hφ
  obtain ⟨ε₀, hε₀, hball⟩ := Metric.isOpen_iff.1 hU y₀ hy₀
  refine ⟨max C 0, min δ (ε₀ / 2), by positivity, fun y hy => ?_⟩
  have hyδ : ‖y - y₀‖ < δ := (lt_min_iff.1 hy).1
  have hyε : ‖y - y₀‖ < ε₀ / 2 := (lt_min_iff.1 hy).2
  set r := ‖y - y₀‖ with hr
  have hr0 : 0 ≤ r := norm_nonneg _
  have hzU : ∀ z ∈ closedBall y₀ r, z ∈ U := fun z hz =>
    hball (by
      rw [mem_ball, dist_eq_norm]; rw [mem_closedBall, dist_eq_norm] at hz; linarith)
  have hyb : y ∈ closedBall y₀ r := by rw [mem_closedBall, dist_eq_norm]
  have key := Convex.norm_image_sub_le_of_norm_fderiv_le
    (f := φ) (s := closedBall y₀ r) (C := max C 0 * r ^ 2)
    (fun z hz => (hφs.differentiableOn (by simp)).differentiableAt
      (hU.mem_nhds (hzU z hz)))
    (fun z hz => by
      have h3 : ‖z - y₀‖ ≤ r := by
        rw [mem_closedBall, dist_eq_norm] at hz; exact hz
      have h4 := hb z (by linarith)
      have h5 : 0 ≤ ‖z - y₀‖ := norm_nonneg _
      have h6 : ‖z - y₀‖ ^ 2 ≤ r ^ 2 := by nlinarith
      have h7 : 0 ≤ max C 0 := le_max_right _ _
      have h8 : C * ‖z - y₀‖ ^ 2 ≤ max C 0 * ‖z - y₀‖ ^ 2 :=
        mul_le_mul_of_nonneg_right (le_max_left _ _) (by positivity)
      nlinarith [mul_le_mul_of_nonneg_left h6 h7])
    (convex_closedBall y₀ r) (mem_closedBall_self hr0) hyb
  rw [hφ0, sub_zero, Real.norm_eq_abs] at key
  calc |φ y| ≤ max C 0 * r ^ 2 * ‖y - y₀‖ := key
    _ = max C 0 * r ^ 3 := by rw [← hr]; ring

/-- Second-order expansion of `|X|²`: `| |X(y)|² − |A(y − y₀)|² | ≤ C r³`. -/
theorem normSq_expansion (hU : IsOpen U) (hy₀ : y₀ ∈ U) (hX : ContDiffOn ℝ ∞ X U)
    (h0 : X y₀ = 0) :
    ∃ C δ : ℝ, 0 < δ ∧ ∀ y, ‖y - y₀‖ < δ →
      |‖X y‖ ^ 2 - ‖fderiv ℝ X y₀ (y - y₀)‖ ^ 2| ≤ C * ‖y - y₀‖ ^ 3 := by
  obtain ⟨C, ε, hC, hε, hT⟩ := ze_taylor hU hX hy₀
  set A := fderiv ℝ X y₀ with hA
  refine ⟨C * (2 * ‖A‖ + C * ε), ε, hε, fun y hy => ?_⟩
  obtain ⟨-, -, hR⟩ := hT y hy.le
  rw [h0, sub_zero] at hR
  set r := ‖y - y₀‖ with hr
  have hr0 : 0 ≤ r := norm_nonneg _
  have hrε : r ≤ ε := hy.le
  have hAu : ‖A (y - y₀)‖ ≤ ‖A‖ * r := A.le_opNorm _
  set a := ‖A (y - y₀)‖ with ha
  set b := ‖X y‖ with hb
  set ρ := ‖X y - A (y - y₀)‖ with hρ
  have ha0 : 0 ≤ a := norm_nonneg _
  have hb0 : 0 ≤ b := norm_nonneg _
  have hρ0 : 0 ≤ ρ := norm_nonneg _
  have h1 : |b - a| ≤ ρ := by
    have := abs_norm_sub_norm_le (X y) (A (y - y₀))
    exact this
  have h2 : b ≤ a + ρ := by linarith [(abs_le.1 h1).2]
  have h3 : |b ^ 2 - a ^ 2| ≤ ρ * (2 * a + ρ) := by
    have : b ^ 2 - a ^ 2 = (b - a) * (b + a) := by ring
    rw [this, abs_mul, abs_of_nonneg (by linarith : 0 ≤ b + a)]
    calc |b - a| * (b + a) ≤ ρ * (b + a) := mul_le_mul_of_nonneg_right h1 (by linarith)
      _ ≤ ρ * (2 * a + ρ) := mul_le_mul_of_nonneg_left (by linarith) hρ0
  have hCr : C * r ≤ C * ε := mul_le_mul_of_nonneg_left hrε hC
  have h4 : 2 * a + ρ ≤ r * (2 * ‖A‖ + C * ε) := by
    nlinarith [mul_le_mul_of_nonneg_right hCr hr0]
  calc |b ^ 2 - a ^ 2| ≤ ρ * (2 * a + ρ) := h3
    _ ≤ (C * r ^ 2) * (r * (2 * ‖A‖ + C * ε)) :=
        mul_le_mul hR h4 (by positivity) (by positivity)
    _ = C * (2 * ‖A‖ + C * ε) * r ^ 3 := by ring

/-- info: 'Whitney.norm_ge_near_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms norm_ge_near_zero

/-- info: 'Whitney.norm_le_near_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms norm_le_near_zero

/-- info: 'Whitney.fderiv_height_le' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms fderiv_height_le

/-- info: 'Whitney.height_le' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms height_le

/-- info: 'Whitney.normSq_expansion' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms normSq_expansion

end Whitney
