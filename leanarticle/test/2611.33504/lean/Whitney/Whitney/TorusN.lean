import Whitney.Profile
import Whitney.Torus
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Complex.RealDeriv

/-!
# The Chen–Warren tori `F_{N;m₁,m₂}` as self-shrinkers, for every `N ≥ 1`

`F(σ, τ) = z_N(σ) ψ_{m₁,m₂}(τ)` with the complex profile curve
`z_N = (√(N+1) + √N e^{iσ})^{N+1} / (√N + √(N+1) e^{iσ})^N`. With `P = √(N(N+1))`, `A = 2N+1`,
`D = A + 2P cos σ`: `|z|² = D`, `z'/z = q = iPe^{iσ}/D`, `|z'|² = P²/D`, `Im(z̄ z') = P cos σ`,
`div(JH) = 4 sin σ / P`, and the immersion is a self-shrinker with constant `4/P²`.
All quantities are computed through `q` (no real and imaginary parts are expanded by hand); the
instance of the calculus of `Whitney.Profile` is the same as for `N = 1` in `Whitney.Torus`.
-/

set_option autoImplicit false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

/-- The profile curve `z_N`. -/
noncomputable def zN (N : ℕ) (σ : ℝ) : ℂ :=
  (Real.sqrt (N + 1) + Real.sqrt N * Complex.exp (σ * Complex.I)) ^ (N + 1) /
    (Real.sqrt N + Real.sqrt (N + 1) * Complex.exp (σ * Complex.I)) ^ N
noncomputable def PN (N : ℕ) : ℝ := Real.sqrt (N * (N + 1))
noncomputable def DN (N : ℕ) (σ : ℝ) : ℝ := 2 * N + 1 + 2 * PN N * Real.cos σ
/-- The torus `F_{N;m₁,m₂}`. -/
noncomputable def torusN (N : ℕ) (m₁ m₂ : ℝ) : E 2 → Amb 2 :=
  prof (fun σ => (zN N σ).re) (fun σ => (zN N σ).im) (Torus.psi m₁ m₂)

namespace TorusN

variable {N : ℕ}

/-! ### Elementary facts -/

theorem tn_P_eq (N : ℕ) : PN N = Real.sqrt N * Real.sqrt (N + 1) :=
  Real.sqrt_mul (Nat.cast_nonneg N) _

theorem tn_P_sq (N : ℕ) : PN N ^ 2 = N * (N + 1) :=
  Real.sq_sqrt (by positivity)

theorem tn_P_pos (hN : 0 < N) : 0 < PN N := by
  unfold PN
  exact Real.sqrt_pos.2 (by positivity)

theorem tn_n_sq (N : ℕ) : Real.sqrt N ^ 2 = N := Real.sq_sqrt (Nat.cast_nonneg N)

theorem tn_r_sq (N : ℕ) : Real.sqrt (N + 1) ^ 2 = N + 1 := Real.sq_sqrt (by positivity)

theorem tn_D_pos (hN : 0 < N) (σ : ℝ) : 0 < DN N σ := by
  have hP := tn_P_pos hN
  have hsq := tn_P_sq N
  have hN' : (1 : ℝ) ≤ N := by exact_mod_cast hN
  have h1 : PN N < N + 1 / 2 := by nlinarith
  have h2 := neg_one_le_cos σ
  unfold DN
  nlinarith

theorem tn_D_ne (hN : 0 < N) (σ : ℝ) : DN N σ ≠ 0 := (tn_D_pos hN σ).ne'

theorem tn_hasDerivAt_D (N : ℕ) (σ : ℝ) : HasDerivAt (DN N) (-(2 * PN N * Real.sin σ)) σ :=
  (((hasDerivAt_cos σ).const_mul (2 * PN N)).const_add ((2 : ℝ) * N + 1)).congr_deriv (by ring)

/-! ### The exponential -/

/-- `E σ = e^{iσ}`. -/
def tn_E (σ : ℝ) : ℂ := Complex.exp (σ * Complex.I)

theorem tn_E_re (σ : ℝ) : (tn_E σ).re = Real.cos σ := Complex.exp_ofReal_mul_I_re σ

theorem tn_E_im (σ : ℝ) : (tn_E σ).im = Real.sin σ := Complex.exp_ofReal_mul_I_im σ

theorem tn_E_eq (σ : ℝ) : tn_E σ = (Real.cos σ : ℂ) + (Real.sin σ : ℂ) * Complex.I := by
  apply Complex.ext <;> simp [tn_E_re, tn_E_im, Complex.cos_ofReal_re, Complex.sin_ofReal_re]

theorem tn_E_ne (σ : ℝ) : tn_E σ ≠ 0 := Complex.exp_ne_zero _

/-- `E² + 1 = 2 cos σ E`. -/
theorem tn_E_quad (σ : ℝ) : tn_E σ ^ 2 + 1 = 2 * (Real.cos σ : ℂ) * tn_E σ := by
  have h : (Real.sin σ : ℂ) ^ 2 + (Real.cos σ : ℂ) ^ 2 = 1 := by
    exact_mod_cast Real.sin_sq_add_cos_sq σ
  rw [tn_E_eq]
  linear_combination (-1 : ℂ) * h + (Real.sin σ : ℂ) ^ 2 * Complex.I_sq

/-! ### The curve `u`, `w`, `z` -/

/-- `u = √(N+1) + √N e^{iσ}`. -/
def tn_u (N : ℕ) (σ : ℝ) : ℂ := (Real.sqrt (N + 1) : ℝ) + (Real.sqrt N : ℝ) * tn_E σ

/-- `w = √N + √(N+1) e^{iσ}`. -/
def tn_w (N : ℕ) (σ : ℝ) : ℂ := (Real.sqrt N : ℝ) + (Real.sqrt (N + 1) : ℝ) * tn_E σ

theorem tn_z_eq (N : ℕ) (σ : ℝ) : zN N σ = tn_u N σ ^ (N + 1) / tn_w N σ ^ N := rfl

theorem tn_normSq_lin (p q σ : ℝ) :
    Complex.normSq ((p : ℂ) + (q : ℂ) * tn_E σ) = p ^ 2 + q ^ 2 + 2 * p * q * Real.cos σ := by
  rw [Complex.normSq_apply]
  simp only [Complex.add_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, tn_E_re,
    tn_E_im, Complex.add_im, Complex.mul_im]
  linear_combination q ^ 2 * Real.sin_sq_add_cos_sq σ

theorem tn_normSq_u (N : ℕ) (σ : ℝ) : Complex.normSq (tn_u N σ) = DN N σ := by
  unfold tn_u DN
  rw [tn_normSq_lin, tn_P_eq]
  linear_combination tn_r_sq N + tn_n_sq N

theorem tn_normSq_w (N : ℕ) (σ : ℝ) : Complex.normSq (tn_w N σ) = DN N σ := by
  unfold tn_w DN
  rw [tn_normSq_lin, tn_P_eq]
  linear_combination tn_r_sq N + tn_n_sq N

theorem tn_u_ne (hN : 0 < N) (σ : ℝ) : tn_u N σ ≠ 0 := fun h => by
  have := tn_normSq_u N σ
  rw [h, map_zero] at this
  exact tn_D_ne hN σ this.symm

theorem tn_w_ne (hN : 0 < N) (σ : ℝ) : tn_w N σ ≠ 0 := fun h => by
  have := tn_normSq_w N σ
  rw [h, map_zero] at this
  exact tn_D_ne hN σ this.symm

theorem tn_z_ne (hN : 0 < N) (σ : ℝ) : zN N σ ≠ 0 := by
  rw [tn_z_eq]
  exact div_ne_zero (pow_ne_zero _ (tn_u_ne hN σ)) (pow_ne_zero _ (tn_w_ne hN σ))

/-- `|z|² = D`. -/
theorem tn_normSq_z (hN : 0 < N) (σ : ℝ) : Complex.normSq (zN N σ) = DN N σ := by
  have hD := tn_D_ne hN σ
  rw [tn_z_eq, map_div₀, map_pow, map_pow, tn_normSq_u, tn_normSq_w, pow_succ]
  field_simp

/-- `u w = e^{iσ} D`. -/
theorem tn_uw (N : ℕ) (σ : ℝ) : tn_u N σ * tn_w N σ = tn_E σ * (DN N σ : ℂ) := by
  have hn : ((Real.sqrt N : ℝ) : ℂ) ^ 2 = N := by exact_mod_cast tn_n_sq N
  have hr : ((Real.sqrt (N + 1) : ℝ) : ℂ) ^ 2 = N + 1 := by exact_mod_cast tn_r_sq N
  have quad := tn_E_quad σ
  unfold tn_u tn_w DN
  rw [tn_P_eq]
  push_cast at quad ⊢
  linear_combination ((Real.sqrt N : ℂ) * (Real.sqrt (N + 1) : ℂ)) * quad +
    tn_E σ * (hr + hn)

/-- `(N+1) √N w − N √(N+1) u = P e^{iσ}`. -/
theorem tn_key (N : ℕ) (σ : ℝ) :
    ((N : ℂ) + 1) * (Real.sqrt N : ℝ) * tn_w N σ - (N : ℂ) * (Real.sqrt (N + 1) : ℝ) * tn_u N σ =
      (PN N : ℂ) * tn_E σ := by
  have hn : ((Real.sqrt N : ℝ) : ℂ) ^ 2 = N := by exact_mod_cast tn_n_sq N
  have hr : ((Real.sqrt (N + 1) : ℝ) : ℂ) ^ 2 = N + 1 := by exact_mod_cast tn_r_sq N
  unfold tn_u tn_w
  rw [tn_P_eq]
  push_cast
  linear_combination ((N : ℂ) + 1) * hn - (N : ℂ) * hr

theorem tn_hasDerivAt_E (σ : ℝ) : HasDerivAt tn_E (tn_E σ * Complex.I) σ := by
  have h : HasDerivAt (fun σ : ℝ => (σ : ℂ) * Complex.I) Complex.I σ := by
    simpa using (hasDerivAt_id σ).ofReal_comp.mul_const Complex.I
  exact h.cexp

theorem tn_hasDerivAt_u (N : ℕ) (σ : ℝ) :
    HasDerivAt (tn_u N) ((Real.sqrt N : ℝ) * (tn_E σ * Complex.I)) σ :=
  ((tn_hasDerivAt_E σ).const_mul ((Real.sqrt N : ℝ) : ℂ)).const_add _

theorem tn_hasDerivAt_w (N : ℕ) (σ : ℝ) :
    HasDerivAt (tn_w N) ((Real.sqrt (N + 1) : ℝ) * (tn_E σ * Complex.I)) σ :=
  ((tn_hasDerivAt_E σ).const_mul ((Real.sqrt (N + 1) : ℝ) : ℂ)).const_add _

/-- `q = i P e^{iσ}/D = z'/z`. -/
def tnq (N : ℕ) (σ : ℝ) : ℂ := ((PN N / DN N σ : ℝ) : ℂ) * (Complex.I * tn_E σ)

theorem tn_hasDerivAt_z (hN : 0 < N) (σ : ℝ) : HasDerivAt (zN N) (zN N σ * tnq N σ) σ := by
  have hu0 := tn_u_ne hN σ
  have hw0 := tn_w_ne hN σ
  have hD : (DN N σ : ℂ) ≠ 0 := by exact_mod_cast tn_D_ne hN σ
  have key := tn_key N σ
  have uw := tn_uw N σ
  have h := ((tn_hasDerivAt_u N σ).fun_pow (N + 1)).fun_div
    ((tn_hasDerivAt_w N σ).fun_pow N) (pow_ne_zero _ hw0)
  refine h.congr_deriv ?_
  obtain ⟨M, rfl⟩ : ∃ M, N = M + 1 := ⟨N - 1, by omega⟩
  simp only [tnq, tn_z_eq, Nat.add_sub_cancel]
  push_cast at key ⊢
  generalize tn_u (M + 1) σ = u at *
  generalize tn_w (M + 1) σ = w at *
  generalize tn_E σ = E at *
  have num : ((↑M + 1 + 1) * u ^ (M + 1) * (↑√(↑M + 1) * (E * Complex.I)) * w ^ (M + 1) -
        u ^ (M + 1 + 1) * ((↑M + 1) * w ^ M * (↑√(↑M + 1 + 1) * (E * Complex.I)))) =
      u ^ (M + 1) * w ^ M * (Complex.I * E * ((PN (M + 1) : ℂ) * E)) := by
    linear_combination (u ^ (M + 1) * w ^ M * Complex.I * E) * key
  rw [num]
  have hE : E = u * w / (DN (M + 1) σ : ℂ) := by
    field_simp
    linear_combination -uw
  rw [hE]
  field_simp
  ring

/-! ### `q`, `κ` and their derivatives -/

/-- `A = 2N + 1`. -/
def tnA (N : ℕ) : ℝ := 2 * N + 1

theorem tn_D_eq (N : ℕ) (σ : ℝ) : DN N σ = tnA N + 2 * PN N * Real.cos σ := rfl

theorem tn_hDdef (N : ℕ) (σ : ℝ) :
    (DN N σ : ℂ) = (tnA N : ℂ) + 2 * (PN N : ℂ) * (Real.cos σ : ℂ) := by
  rw [tn_D_eq]; push_cast; ring

/-- `q' `. -/
def tnqd (N : ℕ) (σ : ℝ) : ℂ :=
  ((2 * PN N ^ 2 * Real.sin σ / DN N σ ^ 2 : ℝ) : ℂ) * (Complex.I * tn_E σ) -
    ((PN N / DN N σ : ℝ) : ℂ) * tn_E σ

theorem tn_hasDerivAt_q (hN : 0 < N) (σ : ℝ) : HasDerivAt (tnq N) (tnqd N σ) σ := by
  have hD := tn_D_ne hN σ
  have hr : HasDerivAt (fun σ => PN N / DN N σ) (2 * PN N ^ 2 * Real.sin σ / DN N σ ^ 2) σ :=
    ((hasDerivAt_const σ (PN N)).div (tn_hasDerivAt_D N σ) hD).congr_deriv (by
      field_simp
      ring)
  have h := hr.ofReal_comp.mul ((tn_hasDerivAt_E σ).const_mul Complex.I)
  refine h.congr_deriv ?_
  unfold tnqd
  linear_combination ((PN N / DN N σ : ℝ) : ℂ) * tn_E σ * Complex.I_sq

theorem tn_q_sq (N : ℕ) (σ : ℝ) :
    tnq N σ ^ 2 = -(((PN N / DN N σ : ℝ) : ℂ) ^ 2 * tn_E σ ^ 2) := by
  unfold tnq
  linear_combination (((PN N / DN N σ : ℝ) : ℂ) ^ 2 * tn_E σ ^ 2) * Complex.I_sq

/-- `κ = k E` with `k = −(2 − A/D)/P`. -/
def tnk (N : ℕ) (σ : ℝ) : ℝ := -(2 - tnA N / DN N σ) / PN N

def tnκ (N : ℕ) (σ : ℝ) : ℂ := (tnk N σ : ℂ) * tn_E σ

def tnκd (N : ℕ) (σ : ℝ) : ℂ :=
  ((2 * tnA N * Real.sin σ / DN N σ ^ 2 : ℝ) : ℂ) * tn_E σ + (tnk N σ : ℂ) * (tn_E σ * Complex.I)

theorem tn_hasDerivAt_k (hN : 0 < N) (σ : ℝ) :
    HasDerivAt (tnk N) (2 * tnA N * Real.sin σ / DN N σ ^ 2) σ := by
  have hD := tn_D_ne hN σ
  have hP := (tn_P_pos hN).ne'
  have h1 : HasDerivAt (fun σ => tnA N / DN N σ) (2 * PN N * tnA N * Real.sin σ / DN N σ ^ 2) σ :=
    ((hasDerivAt_const σ (tnA N)).div (tn_hasDerivAt_D N σ) hD).congr_deriv (by
      field_simp
      ring)
  have h2 := ((h1.const_sub 2).neg).div_const (PN N)
  refine h2.congr_deriv ?_
  field_simp

theorem tn_hasDerivAt_κ (hN : 0 < N) (σ : ℝ) : HasDerivAt (tnκ N) (tnκd N σ) σ :=
  ((tn_hasDerivAt_k hN σ).ofReal_comp.mul (tn_hasDerivAt_E σ)).congr_deriv (by
    unfold tnκd; ring)

/-- The coefficient identity: `P⁻¹ (m₁ q + m (q² + q')) − 1/D = κ` (`m = D/P`, `m₁ = −2 sin σ`). -/
theorem tn_κ_eq (hN : 0 < N) (σ : ℝ) :
    ((PN N)⁻¹ : ℝ) * (((-2 * Real.sin σ : ℝ) : ℂ) * tnq N σ +
        ((DN N σ / PN N : ℝ) : ℂ) * (tnq N σ ^ 2 + tnqd N σ)) - 1 / (DN N σ : ℂ) = tnκ N σ := by
  have hD : (DN N σ : ℂ) ≠ 0 := by exact_mod_cast tn_D_ne hN σ
  have hP : (PN N : ℂ) ≠ 0 := by exact_mod_cast (tn_P_pos hN).ne'
  have quad := tn_E_quad σ
  have hc : (Real.cos σ : ℂ) = ((DN N σ : ℂ) - (tnA N : ℂ)) / (2 * (PN N : ℂ)) := by
    rw [tn_hDdef]; field_simp; ring
  have step : ((PN N)⁻¹ : ℝ) * (((-2 * Real.sin σ : ℝ) : ℂ) * tnq N σ +
        ((DN N σ / PN N : ℝ) : ℂ) * (tnq N σ ^ 2 + tnqd N σ)) - 1 / (DN N σ : ℂ) =
      -(tn_E σ ^ 2 + 1) / (DN N σ : ℂ) - tn_E σ / (PN N : ℂ) := by
    rw [tn_q_sq]
    unfold tnq tnqd
    push_cast
    field_simp
    ring
  rw [step]
  unfold tnκ tnk
  rw [show -(tn_E σ ^ 2 + 1) = -(2 * (Real.cos σ : ℂ) * tn_E σ) by rw [← quad], hc]
  push_cast
  field_simp
  ring

/-! ### The potential: a computation about functions of `σ` -/

theorem tn_sq_mul (Z q : ℂ) :
    (Z * q).re ^ 2 + (Z * q).im ^ 2 = (Z.re ^ 2 + Z.im ^ 2) * (q.re ^ 2 + q.im ^ 2) := by
  simp only [Complex.mul_re, Complex.mul_im]
  ring

theorem tn_pot_gen {Z q K K' : ℂ} (hZ : Z ≠ 0) (hq : q ≠ 0) :
    ((Z * (q * K + K')).re * (Z * q).im - (Z * (q * K + K')).im * (Z * q).re) /
        ((Z * q).re ^ 2 + (Z * q).im ^ 2) +
      ((Z * K).re * Z.im - (Z * K).im * Z.re) / (Z.re ^ 2 + Z.im ^ 2) =
    -(K + K' / q).im - K.im := by
  have h1 : Z.re ^ 2 + Z.im ^ 2 ≠ 0 := by
    have := Complex.normSq_pos.2 hZ
    rw [Complex.normSq_apply] at this
    nlinarith
  have h2 : q.re ^ 2 + q.im ^ 2 ≠ 0 := by
    have := Complex.normSq_pos.2 hq
    rw [Complex.normSq_apply] at this
    nlinarith
  have h3 : q.re * q.re + q.im * q.im ≠ 0 := by
    intro h; apply h2; linarith
  rw [tn_sq_mul, Complex.add_im, Complex.div_im, Complex.normSq_apply]
  simp only [Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im]
  field_simp
  ring

/-- `κ'/q = D k/P − 2 i A sin σ/(P D)`. -/
theorem tn_κd_div_q (hN : 0 < N) (σ : ℝ) :
    tnκd N σ / tnq N σ = ((DN N σ * tnk N σ / PN N : ℝ) : ℂ) -
      ((2 * tnA N * Real.sin σ / (PN N * DN N σ) : ℝ) : ℂ) * Complex.I := by
  have hD : (DN N σ : ℂ) ≠ 0 := by exact_mod_cast tn_D_ne hN σ
  have hP : (PN N : ℂ) ≠ 0 := by exact_mod_cast (tn_P_pos hN).ne'
  have hE := tn_E_ne σ
  have hq : tnq N σ ≠ 0 := by
    unfold tnq
    refine mul_ne_zero ?_ (mul_ne_zero Complex.I_ne_zero hE)
    push_cast
    exact div_ne_zero hP hD
  rw [div_eq_iff hq]
  unfold tnκd tnq
  push_cast
  field_simp
  ring_nf
  simp only [Complex.I_sq]
  ring

theorem tn_pot_eq (hN : 0 < N) (σ : ℝ) :
    ((zN N σ * (tnq N σ * tnκ N σ + tnκd N σ)).re * (zN N σ * tnq N σ).im -
        (zN N σ * (tnq N σ * tnκ N σ + tnκd N σ)).im * (zN N σ * tnq N σ).re) /
        ((zN N σ * tnq N σ).re ^ 2 + (zN N σ * tnq N σ).im ^ 2) +
      ((zN N σ * tnκ N σ).re * (zN N σ).im - (zN N σ * tnκ N σ).im * (zN N σ).re) /
        ((zN N σ).re ^ 2 + (zN N σ).im ^ 2) = 4 * Real.sin σ / PN N := by
  have hD := tn_D_ne hN σ
  have hP := (tn_P_pos hN).ne'
  have hq : tnq N σ ≠ 0 := by
    unfold tnq
    refine mul_ne_zero ?_ (mul_ne_zero Complex.I_ne_zero (tn_E_ne σ))
    push_cast
    exact div_ne_zero (by exact_mod_cast hP) (by exact_mod_cast hD)
  rw [tn_pot_gen (tn_z_ne hN σ) hq, tn_κd_div_q hN]
  have e1 : (tnκ N σ).im = tnk N σ * Real.sin σ := by
    simp [tnκ, tn_E_im]
  simp only [Complex.add_im, Complex.sub_im, Complex.ofReal_im, Complex.mul_im, Complex.ofReal_re,
    Complex.I_re, Complex.I_im, e1]
  unfold tnk
  field_simp
  ring

/-! ### Real and imaginary parts -/

def tna (N : ℕ) (σ : ℝ) : ℝ := (zN N σ).re
def tnb (N : ℕ) (σ : ℝ) : ℝ := (zN N σ).im
def tna1 (N : ℕ) (σ : ℝ) : ℝ := (zN N σ * tnq N σ).re
def tnb1 (N : ℕ) (σ : ℝ) : ℝ := (zN N σ * tnq N σ).im
def tna2 (N : ℕ) (σ : ℝ) : ℝ := (zN N σ * (tnq N σ ^ 2 + tnqd N σ)).re
def tnb2 (N : ℕ) (σ : ℝ) : ℝ := (zN N σ * (tnq N σ ^ 2 + tnqd N σ)).im
def tnal1 (N : ℕ) (σ : ℝ) : ℝ := (zN N σ * tnκ N σ).re
def tnal2 (N : ℕ) (σ : ℝ) : ℝ := (zN N σ * tnκ N σ).im
def tnal1' (N : ℕ) (σ : ℝ) : ℝ := (zN N σ * (tnq N σ * tnκ N σ + tnκd N σ)).re
def tnal2' (N : ℕ) (σ : ℝ) : ℝ := (zN N σ * (tnq N σ * tnκ N σ + tnκd N σ)).im

theorem torusN_eq (N : ℕ) (m₁ m₂ : ℝ) :
    torusN N m₁ m₂ = prof (tna N) (tnb N) (Torus.psi m₁ m₂) := rfl

theorem tn_hasDerivAt_re {f : ℝ → ℂ} {f' : ℂ} {x : ℝ} (h : HasDerivAt f f' x) :
    HasDerivAt (fun t => (f t).re) f'.re x := by
  exact Complex.reCLM.hasFDerivAt.comp_hasDerivAt x h

theorem tn_hasDerivAt_im {f : ℝ → ℂ} {f' : ℂ} {x : ℝ} (h : HasDerivAt f f' x) :
    HasDerivAt (fun t => (f t).im) f'.im x := by
  exact Complex.imCLM.hasFDerivAt.comp_hasDerivAt x h

theorem tn_hasDerivAt_a (hN : 0 < N) (σ : ℝ) : HasDerivAt (tna N) (tna1 N σ) σ :=
  tn_hasDerivAt_re (tn_hasDerivAt_z hN σ)

theorem tn_hasDerivAt_b (hN : 0 < N) (σ : ℝ) : HasDerivAt (tnb N) (tnb1 N σ) σ :=
  tn_hasDerivAt_im (tn_hasDerivAt_z hN σ)

theorem tn_hasDerivAt_zq (hN : 0 < N) (σ : ℝ) :
    HasDerivAt (fun σ => zN N σ * tnq N σ) (zN N σ * (tnq N σ ^ 2 + tnqd N σ)) σ :=
  ((tn_hasDerivAt_z hN σ).mul (tn_hasDerivAt_q hN σ)).congr_deriv (by ring)

theorem tn_hasDerivAt_a1 (hN : 0 < N) (σ : ℝ) : HasDerivAt (tna1 N) (tna2 N σ) σ :=
  tn_hasDerivAt_re (tn_hasDerivAt_zq hN σ)

theorem tn_hasDerivAt_b1 (hN : 0 < N) (σ : ℝ) : HasDerivAt (tnb1 N) (tnb2 N σ) σ :=
  tn_hasDerivAt_im (tn_hasDerivAt_zq hN σ)

theorem tn_hasDerivAt_zκ (hN : 0 < N) (σ : ℝ) :
    HasDerivAt (fun σ => zN N σ * tnκ N σ) (zN N σ * (tnq N σ * tnκ N σ + tnκd N σ)) σ :=
  ((tn_hasDerivAt_z hN σ).mul (tn_hasDerivAt_κ hN σ)).congr_deriv (by ring)

theorem tn_hasDerivAt_al1 (hN : 0 < N) (σ : ℝ) : HasDerivAt (tnal1 N) (tnal1' N σ) σ :=
  tn_hasDerivAt_re (tn_hasDerivAt_zκ hN σ)

theorem tn_hasDerivAt_al2 (hN : 0 < N) (σ : ℝ) : HasDerivAt (tnal2 N) (tnal2' N σ) σ :=
  tn_hasDerivAt_im (tn_hasDerivAt_zκ hN σ)

/-! ### The invariants `|z|² = D`, `|z'|² = P²/D`, `Im(z̄ z') = P cos σ` -/

theorem tn_a_sq_add_b_sq (hN : 0 < N) (σ : ℝ) : tna N σ ^ 2 + tnb N σ ^ 2 = DN N σ := by
  have := tn_normSq_z hN σ
  rw [Complex.normSq_apply] at this
  unfold tna tnb
  rw [sq, sq]
  exact this

theorem tn_q_re (N : ℕ) (σ : ℝ) : (tnq N σ).re = -(PN N / DN N σ * Real.sin σ) := by
  simp [tnq, tn_E_re, tn_E_im]

theorem tn_q_im (N : ℕ) (σ : ℝ) : (tnq N σ).im = PN N / DN N σ * Real.cos σ := by
  simp [tnq, tn_E_re, tn_E_im]

theorem tn_q_normSq (N : ℕ) (σ : ℝ) :
    (tnq N σ).re ^ 2 + (tnq N σ).im ^ 2 = (PN N / DN N σ) ^ 2 := by
  rw [tn_q_re, tn_q_im]
  linear_combination (PN N / DN N σ) ^ 2 * Real.sin_sq_add_cos_sq σ

theorem tn_a1_sq_add_b1_sq (hN : 0 < N) (σ : ℝ) :
    tna1 N σ ^ 2 + tnb1 N σ ^ 2 = PN N ^ 2 / DN N σ := by
  have hD := tn_D_ne hN σ
  have e := tn_sq_mul (zN N σ) (tnq N σ)
  have h1 : (zN N σ).re ^ 2 + (zN N σ).im ^ 2 = DN N σ := tn_a_sq_add_b_sq hN σ
  unfold tna1 tnb1
  rw [e, h1, tn_q_normSq]
  field_simp

theorem tn_a_mul_b1_sub (hN : 0 < N) (σ : ℝ) :
    tna N σ * tnb1 N σ - tnb N σ * tna1 N σ = PN N * Real.cos σ := by
  have hD := tn_D_ne hN σ
  have h1 : (zN N σ).re ^ 2 + (zN N σ).im ^ 2 = DN N σ := tn_a_sq_add_b_sq hN σ
  have h : tna N σ * tnb1 N σ - tnb N σ * tna1 N σ =
      ((zN N σ).re ^ 2 + (zN N σ).im ^ 2) * (tnq N σ).im := by
    unfold tna tnb tna1 tnb1
    simp only [Complex.mul_re, Complex.mul_im]
    ring
  rw [h, h1, tn_q_im]
  field_simp

theorem tn_a_sq_ne (hN : 0 < N) (σ : ℝ) : tna N σ ^ 2 + tnb N σ ^ 2 ≠ 0 := by
  rw [tn_a_sq_add_b_sq hN]; exact tn_D_ne hN σ

theorem tn_a1_sq_ne (hN : 0 < N) (σ : ℝ) : tna1 N σ ^ 2 + tnb1 N σ ^ 2 ≠ 0 := by
  rw [tn_a1_sq_add_b1_sq hN]
  exact div_ne_zero (pow_ne_zero 2 (tn_P_pos hN).ne') (tn_D_ne hN σ)

/-! ### The mean curvature -/

theorem tn_zκ_eq (hN : 0 < N) (σ : ℝ) :
    zN N σ * tnκ N σ = ((PN N)⁻¹ : ℝ) * (((-2 * Real.sin σ : ℝ) : ℂ) * (zN N σ * tnq N σ) +
        ((DN N σ / PN N : ℝ) : ℂ) * (zN N σ * (tnq N σ ^ 2 + tnqd N σ))) -
      zN N σ / (DN N σ : ℂ) := by
  rw [← tn_κ_eq hN σ]
  ring

theorem tn_al1_eq (hN : 0 < N) (σ : ℝ) :
    tnal1 N σ = (PN N)⁻¹ * ((-2 * Real.sin σ) * tna1 N σ + (DN N σ / PN N) * tna2 N σ) -
      tna N σ / (tna N σ ^ 2 + tnb N σ ^ 2) := by
  rw [tn_a_sq_add_b_sq hN]
  unfold tnal1 tna1 tna2 tna
  rw [tn_zκ_eq hN]
  simp only [Complex.sub_re, Complex.re_ofReal_mul, Complex.add_re, Complex.div_ofReal_re]

theorem tn_al2_eq (hN : 0 < N) (σ : ℝ) :
    tnal2 N σ = (PN N)⁻¹ * ((-2 * Real.sin σ) * tnb1 N σ + (DN N σ / PN N) * tnb2 N σ) -
      tnb N σ / (tna N σ ^ 2 + tnb N σ ^ 2) := by
  rw [tn_a_sq_add_b_sq hN]
  unfold tnal2 tnb1 tnb2 tnb
  rw [tn_zκ_eq hN]
  simp only [Complex.sub_im, Complex.im_ofReal_mul, Complex.add_im, Complex.div_ofReal_im]

theorem tn_meanCurv {m₁ m₂ : ℝ} (hN : 0 < N) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (y : E 2) :
    meanCurv (torusN N m₁ m₂) y = cv (tnal1 N (y 0)) (tnal2 N (y 0)) (Torus.psi m₁ m₂ (y 1)) +
      (m₁ - m₂) • cv (-tnb N (y 0) / (m₁ * m₂ * (tna N (y 0) ^ 2 + tnb N (y 0) ^ 2)))
        (tna N (y 0) / (m₁ * m₂ * (tna N (y 0) ^ 2 + tnb N (y 0) ^ 2)))
        (Torus.psi1 m₁ m₂ (y 1)) := by
  have hP := (tn_P_pos hN).ne'
  have hm : ∀ s, HasDerivAt (fun σ => DN N σ / PN N) (-2 * Real.sin s) s := fun s =>
    ((tn_hasDerivAt_D N s).div_const (PN N)).congr_deriv (by
      field_simp)
  have hmw : ∀ s, DN N s / PN N * (tna1 N s ^ 2 + tnb1 N s ^ 2) = PN N := fun s => by
    have := tn_D_ne hN s
    rw [tn_a1_sq_add_b1_sq hN]
    field_simp
  have hwPQ : ∀ s, PN N ^ 2 = (tna N s ^ 2 + tnb N s ^ 2) * (tna1 N s ^ 2 + tnb1 N s ^ 2) :=
    fun s => by
      have := tn_D_ne hN s
      rw [tn_a_sq_add_b_sq hN, tn_a1_sq_add_b1_sq hN]
      field_simp
  have h := meanCurv_prof (Torus.isLegFrame_psi hm₁ hm₂) (mul_pos hm₁ hm₂) (tn_hasDerivAt_a hN)
    (tn_hasDerivAt_b hN) (tn_hasDerivAt_a1 hN) (tn_hasDerivAt_b1 hN) (Torus.hasDerivAt_psi m₁ m₂)
    (Torus.hasDerivAt_psi1 m₁ m₂) (η := fun _ => m₁ - m₂) (fun τ => by rw [Torus.psi2_eq])
    (w := fun _ => PN N) (w1 := fun _ => 0) (fun s => hasDerivAt_const s (PN N))
    (fun _ => tn_P_pos hN) hwPQ (m := fun σ => DN N σ / PN N) (m1 := fun σ => -2 * Real.sin σ)
    hm hmw y
  rw [torusN_eq, h, tn_al1_eq hN, tn_al2_eq hN]

end TorusN

open TorusN

theorem metric_torusN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2) :
    metric (torusN N m₁ m₂) x = Matrix.diagonal ![PN N ^ 2 / DN N (x 0), m₁ * m₂ * DN N (x 0)] := by
  rw [torusN_eq, metric_prof (Torus.isLegFrame_psi hm₁ hm₂) (tn_hasDerivAt_a hN)
    (tn_hasDerivAt_b hN) (Torus.hasDerivAt_psi m₁ m₂), tn_a1_sq_add_b1_sq hN,
    tn_a_sq_add_b_sq hN]

theorem flowPot_torusN {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    flowPot (torusN N m₁ m₂) = fun y => 4 * Real.sin (y 0) / PN N := by
  funext x
  rw [torusN_eq, flowPot_prof (Torus.isLegFrame_psi hm₁ hm₂) (mul_pos hm₁ hm₂).ne'
    (tn_hasDerivAt_a hN) (tn_hasDerivAt_b hN) (Torus.hasDerivAt_psi m₁ m₂)
    (Torus.hasDerivAt_psi1 m₁ m₂) (η := fun _ => m₁ - m₂) (fun τ => by rw [Torus.psi2_eq])
    (tn_a_sq_ne hN) (tn_a1_sq_ne hN)
    (α1 := tnal1 N) (α2 := tnal2 N) (α1' := tnal1' N) (α2' := tnal2' N)
    (fun y => by rw [← torusN_eq]; exact tn_meanCurv hN hm₁ hm₂ y) (tn_hasDerivAt_al1 hN)
    (tn_hasDerivAt_al2 hN) (η' := fun _ => 0) (fun τ => hasDerivAt_const τ (m₁ - m₂)) x]
  simp only [zero_div, sub_zero]
  exact tn_pot_eq hN (x 0)

/-- **The Chen–Warren tori `F_{N;m₁,m₂}` are Lagrangian immersed self-shrinkers**, with constant
`4/(N(N+1))`. -/
theorem torusN_self_shrinker {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    (∀ x, IsImmersionAt (torusN N m₁ m₂) x ∧ IsLagrangianAt (torusN N m₁ m₂) x) ∧
      IsShrinkerOn (torusN N m₁ m₂) (4 / (N * (N + 1))) Set.univ := by
  have F := Torus.isLegFrame_psi hm₁ hm₂
  have hv := (mul_pos hm₁ hm₂).ne'
  refine ⟨fun x => ⟨?_, ?_⟩, ?_⟩
  · rw [torusN_eq]
    exact isImmersionAt_prof F hv (tn_hasDerivAt_a hN) (tn_hasDerivAt_b hN)
      (Torus.hasDerivAt_psi m₁ m₂) x (tn_a_sq_ne hN _) (tn_a1_sq_ne hN _)
  · rw [torusN_eq]
    exact isLagrangianAt_prof F (tn_hasDerivAt_a hN) (tn_hasDerivAt_b hN)
      (Torus.hasDerivAt_psi m₁ m₂) x
  · rw [torusN_eq]
    refine isShrinkerOn_prof F hv (tn_hasDerivAt_a hN) (tn_hasDerivAt_b hN)
      (Torus.hasDerivAt_psi m₁ m₂) (tn_a_sq_ne hN) (tn_a1_sq_ne hN)
      (G := fun σ => 4 * Real.sin σ / PN N) (flowPot_torusN hN hm₁ hm₂) (fun s => ?_)
    have hP := (tn_P_pos hN).ne'
    refine (((hasDerivAt_sin s).const_mul 4).div_const (PN N)).congr_deriv ?_
    rw [tn_a_mul_b1_sub hN, ← tn_P_sq N]
    field_simp

/-- info: 'Whitney.torusN_self_shrinker' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_self_shrinker

/-- info: 'Whitney.metric_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms metric_torusN

/-- info: 'Whitney.flowPot_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms flowPot_torusN

end Whitney
