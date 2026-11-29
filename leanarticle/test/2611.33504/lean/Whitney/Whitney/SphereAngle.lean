import Whitney.SphereHeight
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import Mathlib.Analysis.SpecialFunctions.Complex.Arctan
import Mathlib.LinearAlgebra.Matrix.SchurComplement

/-!
# The Lagrangian angle of the Whitney sphere

In the stereographic chart `W(y) = z(t) y`, `t = ‖y‖²`, `z = A + iB = (1 − iσ)/(1 − iσt)`, put
`Θ(y) = (n+2) arctan(σ t)`. Then (Chen–Warren, proof of Theorem 1)

* `H = J∇Θ` (`meanCurv_eq_J_tgrad_angle`), hence `ΔΘ = −div(JH) = −4n(n+2) f_W` (`lap_angle`);
* `det_ℂ(∂₁W, …, ∂ₙW) = R e^{i(Θ − nσπ/4)}` with `R > 0` (`det_frame_rad`), so `Θ` is a Lagrangian
  angle up to a constant;
* `Θ = (n+2) arctan s + (n+2)σπ/4` with `s = σ(t−1)/(t+1)` the stereographic height
  (`angle_eq_paper`), so the paper's `θ = (n+2) arctan s + π/2` differs from `Θ` by a constant.
-/

set_option autoImplicit false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

namespace Sphere

variable {n : ℕ} {σ : ℝ}

/-- The Lagrangian angle `Θ(y) = (n+2) arctan(σ |y|²)` of the Whitney sphere. -/
noncomputable def angle (n : ℕ) (σ : ℝ) (y : E n) : ℝ := (n + 2) * Real.arctan (σ * ‖y‖ ^ 2)

/-- The profile `(n+2) arctan(σ t)`. -/
def sa_ang (n : ℕ) (σ t : ℝ) : ℝ := (n + 2) * Real.arctan (σ * t)

theorem sa_angle_eq (n : ℕ) (σ : ℝ) : angle n σ = fun y => sa_ang n σ (‖y‖ ^ 2) := rfl

theorem sa_hasDerivAt (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    HasDerivAt (sa_ang n σ) ((n + 2) * σ / q t) t := by
  have h := (((hasDerivAt_id' t).const_mul σ).arctan).const_mul ((n : ℝ) + 2)
  refine h.congr_deriv ?_
  have := q_ne t
  rcases hσ with rfl | rfl <;> simp only [q] at * <;> field_simp <;> ring

/-- The tangential gradient of `Θ`: `∇Θ = 2 L⁻¹ Θ'(t) (ψ + 2tψ') y`. -/
theorem sa_tgrad (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    tgrad (rad (n := n) A (B σ)) (angle n σ) y =
      cv ((A (‖y‖ ^ 2) ^ 2 + B σ (‖y‖ ^ 2) ^ 2)⁻¹ * ((n + 2) * σ / q (‖y‖ ^ 2)) * 2 *
          (A (‖y‖ ^ 2) + 2 * ‖y‖ ^ 2 * A1 (‖y‖ ^ 2)))
        ((A (‖y‖ ^ 2) ^ 2 + B σ (‖y‖ ^ 2) ^ 2)⁻¹ * ((n + 2) * σ / q (‖y‖ ^ 2)) * 2 *
          (B σ (‖y‖ ^ 2) + 2 * ‖y‖ ^ 2 * B1 σ (‖y‖ ^ 2))) (incl y) := by
  have hL : ∀ t, A t ^ 2 + B σ t ^ 2 ≠ 0 := fun t => by rw [L_eq hσ]; exact (L_pos t).ne'
  rw [tgrad_conformal (metric_rad hasDerivAt_A (hasDerivAt_B σ) (conformal hσ) y) (hL _),
    ← sum_coord_smul_dX hasDerivAt_A (hasDerivAt_B σ)]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [sa_angle_eq, pd_radial (sa_hasDerivAt hσ)]
  congr 1
  ring

/-- `H = J∇θ` on the Whitney sphere. -/
theorem meanCurv_eq_J_tgrad_angle (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    meanCurv (rad (n := n) A (B σ)) y = J (tgrad (rad A (B σ)) (angle n σ) y) := by
  have hL : ∀ t, A t ^ 2 + B σ t ^ 2 ≠ 0 := fun t => by rw [L_eq hσ]; exact (L_pos t).ne'
  have hH : ∀ y : E n, meanCurv (rad A (B σ)) y = rad (K1 n) (K2 σ n) y :=
    meanCurv_rad hasDerivAt_A (hasDerivAt_B σ) hasDerivAt_A1 (hasDerivAt_B1 σ) (conformal hσ)
      hL (hasDerivAt_a n) (haL n hσ) (hK1 n hσ) (hK2 n hσ)
  rw [hH, sa_tgrad hσ, J_cv, rad]
  have hq := q_ne (‖y‖ ^ 2)
  have hL2 := L_eq hσ (‖y‖ ^ 2)
  rw [hL2]
  congr 1
  · rcases hσ with rfl | rfl <;> simp only [K1, B, B1, L, q] at * <;> field_simp <;> ring
  · rcases hσ with rfl | rfl <;> simp only [K2, A, A1, L, q] at * <;> field_simp <;> ring

/-- `Δθ = −4n(n+2) f_W` with `f_W = height/2`. -/
theorem lap_angle (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    tdiv (rad (n := n) A (B σ)) (fun y' => tgrad (rad A (B σ)) (angle n σ) y') y =
      -(4 * n * (n + 2) : ℝ) * (height σ y / 2) := by
  have h1 : (fun y' => tgrad (rad (n := n) A (B σ)) (angle n σ) y') =
      fun y' => -(J (meanCurv (rad A (B σ)) y')) := by
    funext y'
    rw [meanCurv_eq_J_tgrad_angle hσ, J_J, neg_neg]
  have h2 : tdiv (rad (n := n) A (B σ)) (fun y' => -(J (meanCurv (rad A (B σ)) y'))) y =
      -flowPot (rad (n := n) A (B σ)) y := by
    simp only [tdiv, flowPot, fderiv_fun_neg, _root_.neg_apply, inner_neg_left,
      mul_neg, Finset.sum_neg_distrib]
  rw [h1, h2, flowPot_eq_height hσ]
  ring

/-- The paper's normalization: `θ = (n+2) arctan s + π/2` with `s = σ(t−1)/(t+1)`. -/
theorem angle_eq_paper (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    angle n σ y = (n + 2) * Real.arctan (σ * (‖y‖ ^ 2 - 1) / (‖y‖ ^ 2 + 1)) +
      (n + 2) * σ * π / 4 := by
  have ht : 0 ≤ ‖y‖ ^ 2 := by positivity
  set t := ‖y‖ ^ 2 with htdef
  have hpos : 0 < t + 1 := by linarith
  have hσσ : σ * σ = 1 := by rcases hσ with rfl | rfl <;> norm_num
  have hσa : Real.arctan σ = σ * π / 4 := by
    rcases hσ with rfl | rfl
    · rw [Real.arctan_one]; ring
    · rw [Real.arctan_neg, Real.arctan_one]; ring
  have hlt : σ * (t - 1) / (t + 1) * σ < 1 := by
    rw [show σ * (t - 1) / (t + 1) * σ = (σ * σ) * (t - 1) / (t + 1) by ring, hσσ, one_mul,
      div_lt_one hpos]
    linarith
  have h := Real.arctan_add hlt
  have hs : (σ * (t - 1) / (t + 1) + σ) / (1 - σ * (t - 1) / (t + 1) * σ) = σ * t := by
    have hne : t + 1 ≠ 0 := hpos.ne'
    have h2 : 1 - σ * (t - 1) / (t + 1) * σ = 2 / (t + 1) := by
      field_simp
      linear_combination (-(t - 1)) * hσσ
    rw [h2]
    field_simp
    ring
  rw [hs, hσa] at h
  unfold angle
  rw [← h]
  ring

/-! ### The complex determinant of the frame -/

/-- Complex coordinates `v_j = q_j + i p_j` on `ℂⁿ = ℝⁿ ⊕ ℝⁿ`. -/
def ccn {n : ℕ} (v : Amb n) (j : Fin n) : ℂ :=
  (v (Sum.inl j) : ℂ) + (v (Sum.inr j) : ℂ) * Complex.I

theorem sa_ccn_cv (a b : ℝ) (v : Amb n) (j : Fin n) :
    ccn (cv a b v) j = ((a : ℂ) + (b : ℂ) * Complex.I) * ccn v j := by
  simp only [ccn, cv, PiLp.add_apply, PiLp.smul_apply, J_inl, J_inr, smul_eq_mul]
  push_cast
  have := Complex.I_sq
  linear_combination (-(b : ℂ) * ((v (Sum.inr j) : ℝ) : ℂ)) * this

theorem sa_ccn_smul (r : ℝ) (v : Amb n) (j : Fin n) :
    ccn (r • v) j = (r : ℂ) * ccn v j := by
  simp only [ccn, PiLp.smul_apply, smul_eq_mul]
  push_cast
  ring

theorem sa_ccn_add (v w : Amb n) (j : Fin n) : ccn (v + w) j = ccn v j + ccn w j := by
  simp only [ccn, PiLp.add_apply]
  push_cast
  ring

theorem sa_ccn_incl (v : E n) (j : Fin n) : ccn (incl v) j = (v j : ℂ) := by
  simp [ccn]

/-- The frame matrix `M_{jk} = z δ_{jk} + 2 z' y_j y_k`, `z = A + iB`. -/
theorem sa_frame_matrix (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    (Matrix.of fun j k => ccn (dX (rad (n := n) A (B σ)) y k) j) =
      (((A (‖y‖ ^ 2) : ℂ) + (B σ (‖y‖ ^ 2) : ℂ) * Complex.I)) •
        (1 + Matrix.replicateCol Unit (fun j => (((A (‖y‖ ^ 2) : ℂ) + (B σ (‖y‖ ^ 2) : ℂ) *
            Complex.I)⁻¹ * ((A1 (‖y‖ ^ 2) : ℂ) + (B1 σ (‖y‖ ^ 2) : ℂ) * Complex.I)) *
            (y j : ℂ)) * Matrix.replicateRow Unit (fun k => 2 * (y k : ℂ))) := by
  have hz : ((A (‖y‖ ^ 2) : ℂ) + (B σ (‖y‖ ^ 2) : ℂ) * Complex.I) ≠ 0 := by
    intro h
    have h1 := congrArg Complex.re h
    have h2 := congrArg Complex.im h
    simp at h1 h2
    have := L_eq hσ (‖y‖ ^ 2)
    have h3 := L_pos (‖y‖ ^ 2)
    rw [h1, h2] at this
    simp at this
    linarith
  ext j k
  simp only [Matrix.of_apply, dX_rad hasDerivAt_A (hasDerivAt_B σ), sa_ccn_add, sa_ccn_smul,
    sa_ccn_cv, sa_ccn_incl, Matrix.smul_apply, Matrix.add_apply, Matrix.one_apply,
    Matrix.replicateCol_apply, Matrix.replicateRow_apply, Matrix.mul_apply, Finset.univ_unique,
    Finset.sum_const, Finset.card_singleton, one_smul, smul_eq_mul]
  have he : (((e k : E n) j : ℝ) : ℂ) = if j = k then 1 else 0 := by
    rw [e_apply]
    by_cases h : j = k
    · subst h; simp
    · simp [h, Ne.symm h]
  rw [he]
  have hzz := mul_inv_cancel₀ hz
  split_ifs <;> push_cast <;>
    linear_combination (-(2 * (y k : ℂ) * ((A1 (‖y‖ ^ 2) : ℂ) + (B1 σ (‖y‖ ^ 2) : ℂ) * Complex.I) *
      (y j : ℂ))) * hzz

/-- `det M = zⁿ (1 + 2t z'/z)`. -/
theorem sa_det_formula (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    (Matrix.of fun j k => ccn (dX (rad (n := n) A (B σ)) y k) j).det =
      ((A (‖y‖ ^ 2) : ℂ) + (B σ (‖y‖ ^ 2) : ℂ) * Complex.I) ^ n *
        (1 + 2 * ((‖y‖ ^ 2 : ℝ) : ℂ) * (((A1 (‖y‖ ^ 2) : ℂ) + (B1 σ (‖y‖ ^ 2) : ℂ) * Complex.I) /
          ((A (‖y‖ ^ 2) : ℂ) + (B σ (‖y‖ ^ 2) : ℂ) * Complex.I))) := by
  rw [sa_frame_matrix hσ, Matrix.det_smul, Matrix.det_one_add_replicateCol_mul_replicateRow,
    Fintype.card_fin]
  congr 2
  simp only [dotProduct]
  have : ∀ j : Fin n, 2 * (y j : ℂ) *
      (((A (‖y‖ ^ 2) : ℂ) + (B σ (‖y‖ ^ 2) : ℂ) * Complex.I)⁻¹ * ((A1 (‖y‖ ^ 2) : ℂ) +
        (B1 σ (‖y‖ ^ 2) : ℂ) * Complex.I) * (y j : ℂ)) =
      2 * (((A1 (‖y‖ ^ 2) : ℂ) + (B1 σ (‖y‖ ^ 2) : ℂ) * Complex.I) /
        ((A (‖y‖ ^ 2) : ℂ) + (B σ (‖y‖ ^ 2) : ℂ) * Complex.I)) * ((y j : ℂ) ^ 2) := fun j => by
    rw [div_eq_inv_mul]; ring
  rw [Finset.sum_congr rfl fun j _ => this j, ← Finset.mul_sum]
  have h2 : ∑ j : Fin n, ((y j : ℂ) ^ 2) = ((‖y‖ ^ 2 : ℝ) : ℂ) := by
    rw [← sum_sq_coord]; push_cast; rfl
  rw [h2]
  ring

theorem sa_zm (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    ((A t : ℂ) + (B σ t : ℂ) * Complex.I) * (1 - (σ : ℂ) * (t : ℂ) * Complex.I) =
      1 - (σ : ℂ) * Complex.I := by
  have hq : (q t : ℂ) ≠ 0 := by exact_mod_cast q_ne t
  have hq' : (1 + (t : ℂ) ^ 2) ≠ 0 := by simpa [q] using hq
  have hI := Complex.I_sq
  rcases hσ with rfl | rfl <;> simp only [A, B, q] <;> push_cast <;> field_simp <;>
    ring_nf <;> simp only [Complex.I_sq] <;> ring_nf

theorem sa_zm2 (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    (((A t : ℂ) + (B σ t : ℂ) * Complex.I) +
        2 * (t : ℂ) * ((A1 t : ℂ) + (B1 σ t : ℂ) * Complex.I)) *
        (1 - (σ : ℂ) * (t : ℂ) * Complex.I) ^ 2 =
      (1 - (σ : ℂ) * Complex.I) * (1 + (σ : ℂ) * (t : ℂ) * Complex.I) := by
  have hq : (q t : ℂ) ≠ 0 := by exact_mod_cast q_ne t
  have hq' : (1 + (t : ℂ) ^ 2) ≠ 0 := by simpa [q] using hq
  have hI3 : Complex.I ^ 3 = -Complex.I := by rw [pow_succ, Complex.I_sq]; ring
  rcases hσ with rfl | rfl <;> simp only [A, B, A1, B1, q] <;> push_cast <;> field_simp <;>
    ring_nf <;> simp only [Complex.I_sq, hI3] <;> ring_nf

theorem sa_polar (x : ℝ) :
    (1 : ℂ) + (x : ℂ) * Complex.I =
      ((√(1 + x ^ 2) : ℝ) : ℂ) * Complex.exp (((Real.arctan x : ℝ) : ℂ) * Complex.I) := by
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin, Real.cos_arctan,
    Real.sin_arctan]
  have hs : √(1 + x ^ 2) ≠ 0 := (Real.sqrt_pos.2 (by positivity)).ne'
  have hs' : ((√(1 + x ^ 2) : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hs
  push_cast at hs' ⊢
  field_simp

theorem sa_polar_one (hσ : σ = 1 ∨ σ = -1) :
    (1 : ℂ) - (σ : ℂ) * Complex.I =
      ((√2 : ℝ) : ℂ) * Complex.exp (((-(σ * π / 4) : ℝ) : ℂ) * Complex.I) := by
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  have hs2 : ((√2 : ℝ) : ℂ) ^ 2 = 2 := by
    rw [← Complex.ofReal_pow, Real.sq_sqrt (by norm_num)]; norm_num
  rcases hσ with rfl | rfl
  · rw [show -((1 : ℝ) * π / 4) = -(π / 4) by ring, Real.cos_neg, Real.sin_neg,
      Real.cos_pi_div_four, Real.sin_pi_div_four]
    push_cast
    linear_combination (-(1 / 2) * (1 - Complex.I)) * hs2
  · rw [show -((-1 : ℝ) * π / 4) = π / 4 by ring, Real.cos_pi_div_four, Real.sin_pi_div_four]
    push_cast
    linear_combination (-(1 / 2) * (1 + Complex.I)) * hs2

/-- `θ` is a Lagrangian angle: `det_ℂ(∂₁W, …, ∂ₙW) = R e^{i(θ − nσπ/4)}` with `R > 0`. -/
theorem det_frame_rad (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    ∃ R : ℝ, 0 < R ∧ (Matrix.of fun j k => ccn (dX (rad (n := n) A (B σ)) y k) j).det =
      R * Complex.exp ((angle n σ y - n * σ * π / 4 : ℝ) * Complex.I) := by
  rw [sa_det_formula hσ]
  set t : ℝ := ‖y‖ ^ 2 with htdef
  have ht : 0 ≤ t := by positivity
  have hσσ : σ * σ = 1 := by rcases hσ with rfl | rfl <;> norm_num
  have hzm := sa_zm hσ t
  have hzm2 := sa_zm2 hσ t
  have hp0 : (1 : ℂ) - (σ : ℂ) * Complex.I ≠ 0 := by
    intro h; have := congrArg Complex.re h; simp at this
  have hm0 : (1 : ℂ) - (σ : ℂ) * (t : ℂ) * Complex.I ≠ 0 := by
    intro h; have := congrArg Complex.re h; simp at this
  have hz0 : ((A t : ℂ) + (B σ t : ℂ) * Complex.I) ≠ 0 := by
    intro h; rw [h, zero_mul] at hzm; exact hp0 hzm.symm
  set z : ℂ := (A t : ℂ) + (B σ t : ℂ) * Complex.I with hzdef
  set z' : ℂ := (A1 t : ℂ) + (B1 σ t : ℂ) * Complex.I with hz'def
  set m : ℂ := 1 - (σ : ℂ) * (t : ℂ) * Complex.I with hmdef
  set p : ℂ := 1 - (σ : ℂ) * Complex.I with hpdef
  have hkey : m * (z + 2 * (t : ℂ) * z') = z * (1 + (σ : ℂ) * (t : ℂ) * Complex.I) := by
    apply mul_left_cancel₀ hm0
    linear_combination hzm2 - (1 + (σ : ℂ) * (t : ℂ) * Complex.I) * hzm
  have h3 : m * (1 + 2 * (t : ℂ) * (z' / z)) = 1 + (σ : ℂ) * (t : ℂ) * Complex.I := by
    apply mul_left_cancel₀ hz0
    calc z * (m * (1 + 2 * (t : ℂ) * (z' / z))) = m * (z + 2 * (t : ℂ) * z') := by
          field_simp
      _ = _ := hkey
  have hD : z ^ n * (1 + 2 * (t : ℂ) * (z' / z)) * m ^ (n + 1) =
      p ^ n * (1 + (σ : ℂ) * (t : ℂ) * Complex.I) := by
    calc z ^ n * (1 + 2 * (t : ℂ) * (z' / z)) * m ^ (n + 1)
        = (z * m) ^ n * (m * (1 + 2 * (t : ℂ) * (z' / z))) := by ring
      _ = _ := by rw [hzm, h3]
  -- polar forms
  have hx2 : (σ * t) ^ 2 = t ^ 2 := by rw [mul_pow, sq σ, hσσ, one_mul]
  have hu : (1 : ℂ) + (σ : ℂ) * (t : ℂ) * Complex.I =
      ((√(1 + t ^ 2) : ℝ) : ℂ) * Complex.exp (((Real.arctan (σ * t) : ℝ) : ℂ) * Complex.I) := by
    have h := sa_polar (σ * t)
    rw [hx2] at h
    push_cast at h ⊢
    exact h
  have hv : m = ((√(1 + t ^ 2) : ℝ) : ℂ) *
      (Complex.exp (((Real.arctan (σ * t) : ℝ) : ℂ) * Complex.I))⁻¹ := by
    have h := sa_polar (-(σ * t))
    rw [neg_sq, hx2, Real.arctan_neg] at h
    rw [← Complex.exp_neg, hmdef]
    have h' : (1 : ℂ) - (σ : ℂ) * (t : ℂ) * Complex.I = 1 + ((-(σ * t) : ℝ) : ℂ) * Complex.I := by
      push_cast; ring
    rw [h', h]
    congr 2
    push_cast
    ring
  have hpp := sa_polar_one hσ
  have hsq : ((√(1 + t ^ 2) : ℝ) : ℂ) ≠ 0 := by
    have : √(1 + t ^ 2) ≠ 0 := (Real.sqrt_pos.2 (by positivity)).ne'
    exact_mod_cast this
  have hE : Complex.exp (((Real.arctan (σ * t) : ℝ) : ℂ) * Complex.I) ≠ 0 := Complex.exp_ne_zero _
  have hexp : Complex.exp (((angle n σ y - n * σ * π / 4 : ℝ) : ℂ) * Complex.I) =
      Complex.exp (((Real.arctan (σ * t) : ℝ) : ℂ) * Complex.I) ^ (n + 2) *
        Complex.exp (((-(σ * π / 4) : ℝ) : ℂ) * Complex.I) ^ n := by
    rw [← Complex.exp_nat_mul, ← Complex.exp_nat_mul, ← Complex.exp_add]
    congr 1
    simp only [angle, htdef]
    push_cast
    ring
  refine ⟨(√2 / √(1 + t ^ 2)) ^ n, by positivity, ?_⟩
  apply mul_right_cancel₀ (pow_ne_zero (n + 1) hm0)
  rw [hD, hexp, hv, hpdef, hpp, hu]
  simp only [Complex.ofReal_pow, Complex.ofReal_div]
  have hsq2 : ((√2 : ℝ) : ℂ) ≠ 0 := by
    have : √2 ≠ 0 := (Real.sqrt_pos.2 (by norm_num)).ne'
    exact_mod_cast this
  generalize ((√2 : ℝ) : ℂ) = c at *
  generalize ((√(1 + t ^ 2) : ℝ) : ℂ) = d at *
  generalize Complex.exp (((Real.arctan (σ * t) : ℝ) : ℂ) * Complex.I) = E at *
  generalize Complex.exp (((-(σ * π / 4) : ℝ) : ℂ) * Complex.I) = w at *
  simp only [mul_pow, inv_pow]
  field_simp
  have hdn : d ^ n * d⁻¹ ^ n = 1 := by rw [← mul_pow, mul_inv_cancel₀ hsq, one_pow]
  linear_combination (-(c ^ n * w ^ n * d * E ^ 2 * E ^ n)) * hdn

end Sphere

end Whitney

/-- info: 'Whitney.Sphere.meanCurv_eq_J_tgrad_angle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.Sphere.meanCurv_eq_J_tgrad_angle

/-- info: 'Whitney.Sphere.lap_angle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.Sphere.lap_angle

/-- info: 'Whitney.Sphere.det_frame_rad' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.Sphere.det_frame_rad

/-- info: 'Whitney.Sphere.angle_eq_paper' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.Sphere.angle_eq_paper
