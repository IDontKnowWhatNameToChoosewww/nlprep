import Whitney.Radial

/-!
# Theorem 1: the Whitney sphere is a self-shrinker

In the stereographic chart `y ↦ (2y/(1+t), σ(t−1)/(t+1))` (`t = |y|²`, `σ = 1` from the north pole,
`σ = −1` from the south pole) the Whitney immersion `W(u, s) = (1 + is)u/(1 + s²)` is radial,
`W = ψ(t) y` with `ψ = A + iB`, `A = (1+t)/(1+t²)`, `B = σ(t−1)/(1+t²)`, i.e. `ψ = (1 − iσ)/(1 − iσt)`.
It is conformal with `g = L I`, `L = 2/(1+t²)`, and `isShrinkerOn_rad` applies with the explicit
profiles
`K₁ = (n+2)(t+1)(t²−4t+1)/(1+t²)²`, `K₂ = −σ(n+2)(t−1)(t²+4t+1)/(1+t²)²` (`H = (K₁ + iK₂) y`),
`P = σ n(n+2)(t²−1)/(t²+1)` (`div(JH) = P`, i.e. `4n(n+2) f_W`), and `c = 2n(n+2)`.
-/

open Real Finset

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

namespace Sphere

/-- `1 + t²`. -/
def q (t : ℝ) : ℝ := 1 + t ^ 2

theorem q_pos (t : ℝ) : 0 < q t := by unfold q; positivity

theorem q_ne (t : ℝ) : q t ≠ 0 := (q_pos t).ne'

theorem hasDerivAt_q (t : ℝ) : HasDerivAt q (2 * t) t :=
  ((hasDerivAt_pow 2 t).const_add 1).congr_deriv (by norm_num)

/-- `N/(1+t²)^k` has derivative `(N'(1+t²) − 2ktN)/(1+t²)^{k+1}`. -/
theorem hasDerivAt_div_q {N : ℝ → ℝ} {N' t : ℝ} (k : ℕ) (hN : HasDerivAt N N' t) :
    HasDerivAt (fun t => N t / q t ^ k) ((N' * q t - 2 * k * t * N t) / q t ^ (k + 1)) t := by
  have hq := q_ne t
  refine (hN.div ((hasDerivAt_q t).pow k) (pow_ne_zero k hq)).congr_deriv ?_
  rcases k with _ | k
  · simp
    field_simp
  · simp only [Nat.add_sub_cancel, Pi.pow_apply]
    push_cast
    field_simp
    ring

/-! ### The profile `ψ = A + iB` and its derivatives -/

def A (t : ℝ) : ℝ := (1 + t) / q t ^ 1
def A1 (t : ℝ) : ℝ := -(t ^ 2 + 2 * t - 1) / q t ^ 2
def A2 (t : ℝ) : ℝ := 2 * (t - 1) * (t ^ 2 + 4 * t + 1) / q t ^ 3
def B (σ t : ℝ) : ℝ := σ * (t - 1) / q t ^ 1
def B1 (σ t : ℝ) : ℝ := -σ * (t ^ 2 - 2 * t - 1) / q t ^ 2
def B2 (σ t : ℝ) : ℝ := 2 * σ * (t + 1) * (t ^ 2 - 4 * t + 1) / q t ^ 3

theorem hasDerivAt_A (t : ℝ) : HasDerivAt A (A1 t) t :=
  (hasDerivAt_div_q 1 ((hasDerivAt_id' t).const_add 1)).congr_deriv (by
    have := q_ne t
    simp only [A1, q] at *
    field_simp
    ring)

theorem hasDerivAt_A1 (t : ℝ) : HasDerivAt A1 (A2 t) t :=
  (hasDerivAt_div_q 2 ((((hasDerivAt_pow 2 t).add ((hasDerivAt_id' t).const_mul 2)).sub_const
    1).neg)).congr_deriv (by
    have := q_ne t
    simp only [A2, q] at *
    norm_num
    field_simp
    ring)

theorem hasDerivAt_B (σ t : ℝ) : HasDerivAt (B σ) (B1 σ t) t :=
  (hasDerivAt_div_q 1 (((hasDerivAt_id' t).sub_const 1).const_mul σ)).congr_deriv (by
    have := q_ne t
    simp only [B1, q] at *
    field_simp
    ring)

theorem hasDerivAt_B1 (σ t : ℝ) : HasDerivAt (B1 σ) (B2 σ t) t :=
  (hasDerivAt_div_q 2 ((((hasDerivAt_pow 2 t).sub ((hasDerivAt_id' t).const_mul 2)).sub_const
    1).const_mul (-σ))).congr_deriv (by
    have := q_ne t
    simp only [B2, q] at *
    norm_num
    field_simp
    ring)

variable {σ : ℝ}

/-- `|ψ|² = L = 2/(1+t²)`. -/
def L (t : ℝ) : ℝ := 2 / q t ^ 1

theorem L_pos (t : ℝ) : 0 < L t := div_pos two_pos (pow_pos (q_pos t) 1)

theorem L_eq (hσ : σ = 1 ∨ σ = -1) (t : ℝ) : A t ^ 2 + B σ t ^ 2 = L t := by
  have := q_ne t
  rcases hσ with rfl | rfl <;> simp only [A, B, L, q] at * <;> field_simp <;> ring

theorem conformal (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    A t * A1 t + B σ t * B1 σ t + t * (A1 t ^ 2 + B1 σ t ^ 2) = 0 := by
  have := q_ne t
  rcases hσ with rfl | rfl <;> simp only [A, A1, B, B1, q] at * <;> field_simp <;> ring

theorem hasDerivAt_L (t : ℝ) : HasDerivAt L (-4 * t / q t ^ 2) t :=
  (hasDerivAt_div_q 1 (hasDerivAt_const t (2 : ℝ))).congr_deriv (by
    have := q_ne t
    field_simp
    ring)

/-! ### The volume weight `a = L^{n/2−1}` -/

/-- `a = L^{(n−2)/2}`. -/
def a (n : ℕ) (t : ℝ) : ℝ := L t ^ (((n : ℝ) - 2) / 2)

/-- `a' = L' (n−2)/2 · L^{(n−2)/2 − 1}`. -/
def a1 (n : ℕ) (t : ℝ) : ℝ := -4 * t / q t ^ 2 * (((n : ℝ) - 2) / 2) * L t ^ (((n : ℝ) - 2) / 2 - 1)

variable (n : ℕ)

theorem hasDerivAt_a (t : ℝ) : HasDerivAt (a n) (a1 n t) t :=
  (hasDerivAt_L t).rpow_const (Or.inl (L_pos t).ne')

theorem sqrt_L_pow (t : ℝ) : √(L t ^ n) = L t ^ ((n : ℝ) / 2) := by
  rw [Real.sqrt_eq_rpow, ← Real.rpow_natCast, ← Real.rpow_mul (L_pos t).le]
  ring_nf

theorem a_eq (t : ℝ) : a n t = L t ^ ((n : ℝ) / 2) / L t := by
  rw [a, show ((n : ℝ) - 2) / 2 = (n : ℝ) / 2 - 1 by ring, Real.rpow_sub_one (L_pos t).ne']

theorem a1_eq (t : ℝ) :
    a1 n t = -4 * t / q t ^ 2 * (((n : ℝ) - 2) / 2) * (L t ^ ((n : ℝ) / 2) / L t ^ 2) := by
  rw [a1, show ((n : ℝ) - 2) / 2 - 1 = (n : ℝ) / 2 - 2 by ring, Real.rpow_sub (L_pos t),
    Real.rpow_two]

theorem haL (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    a n t = √((A t ^ 2 + B σ t ^ 2) ^ n) * (A t ^ 2 + B σ t ^ 2)⁻¹ := by
  rw [L_eq hσ, sqrt_L_pow, a_eq, div_eq_mul_inv]

/-! ### Mean curvature, potential and the shrinker identities -/

def K1 (n : ℕ) (t : ℝ) : ℝ := (n + 2) * (t + 1) * (t ^ 2 - 4 * t + 1) / q t ^ 2
def K2 (σ : ℝ) (n : ℕ) (t : ℝ) : ℝ := -σ * (n + 2) * (t - 1) * (t ^ 2 + 4 * t + 1) / q t ^ 2
def dK1 (n : ℕ) (t : ℝ) : ℝ := -(n + 2) * (t ^ 4 - 6 * t ^ 3 - 12 * t ^ 2 + 10 * t + 3) / q t ^ 3
def dK2 (σ : ℝ) (n : ℕ) (t : ℝ) : ℝ :=
  σ * (n + 2) * (t ^ 4 + 6 * t ^ 3 - 12 * t ^ 2 - 10 * t + 3) / q t ^ 3
def P (σ : ℝ) (n : ℕ) (t : ℝ) : ℝ := σ * n * (n + 2) * (t ^ 2 - 1) / q t ^ 1
def P1 (σ : ℝ) (n : ℕ) (t : ℝ) : ℝ := 4 * σ * n * (n + 2) * t / q t ^ 2

theorem hK1 (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    K1 n t = (√((A t ^ 2 + B σ t ^ 2) ^ n))⁻¹ * ((2 * n + 2) * (a n t * A1 t) +
      4 * t * (a1 n t * A1 t + a n t * A2 t) + 2 * (a1 n t * A t + a n t * A1 t)) := by
  rw [L_eq hσ, sqrt_L_pow, a_eq, a1_eq]
  have hw : L t ^ ((n : ℝ) / 2) ≠ 0 := (Real.rpow_pos_of_pos (L_pos t) _).ne'
  have := q_ne t
  simp only [K1, A, A1, A2, L, q] at *
  field_simp
  ring

theorem hK2 (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    K2 σ n t = (√((A t ^ 2 + B σ t ^ 2) ^ n))⁻¹ * ((2 * n + 2) * (a n t * B1 σ t) +
      4 * t * (a1 n t * B1 σ t + a n t * B2 σ t) + 2 * (a1 n t * B σ t + a n t * B1 σ t)) := by
  rw [L_eq hσ, sqrt_L_pow, a_eq, a1_eq]
  have hw : L t ^ ((n : ℝ) / 2) ≠ 0 := (Real.rpow_pos_of_pos (L_pos t) _).ne'
  have := q_ne t
  simp only [K2, B, B1, B2, L, q] at *
  field_simp
  ring

theorem hasDerivAt_K1 (t : ℝ) : HasDerivAt (K1 n) (dK1 n t) t :=
  (hasDerivAt_div_q 2 ((((hasDerivAt_id' t).add_const 1).const_mul ((n : ℝ) + 2)).mul
    (((hasDerivAt_pow 2 t).sub ((hasDerivAt_id' t).const_mul 4)).add_const 1))).congr_deriv (by
    have := q_ne t
    simp only [dK1, q] at *
    norm_num
    field_simp
    ring)

theorem hasDerivAt_K2 (σ t : ℝ) : HasDerivAt (K2 σ n) (dK2 σ n t) t :=
  (hasDerivAt_div_q 2 ((((hasDerivAt_id' t).sub_const 1).const_mul (-σ * ((n : ℝ) + 2))).mul
    (((hasDerivAt_pow 2 t).add ((hasDerivAt_id' t).const_mul 4)).add_const 1))).congr_deriv (by
    have := q_ne t
    simp only [dK2, q] at *
    norm_num
    field_simp
    ring)

theorem hasDerivAt_P (σ t : ℝ) : HasDerivAt (P σ n) (P1 σ n t) t :=
  (hasDerivAt_div_q 1 (((hasDerivAt_pow 2 t).sub_const 1).const_mul
    (σ * (n : ℝ) * ((n : ℝ) + 2)))).congr_deriv (by
    have := q_ne t
    simp only [P1, q] at *
    norm_num
    field_simp
    ring)

theorem hP (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    P σ n t = (A t ^ 2 + B σ t ^ 2)⁻¹ *
      (4 * t ^ 2 * (-dK2 σ n t * A1 t + dK1 n t * B1 σ t) +
        2 * t * (-dK2 σ n t * A t + dK1 n t * B σ t) +
        2 * t * (-K2 σ n t * A1 t + K1 n t * B1 σ t) + n * (-K2 σ n t * A t + K1 n t * B σ t)) := by
  rw [L_eq hσ]
  have := q_ne t
  rcases hσ with rfl | rfl <;> simp only [P, K1, K2, dK1, dK2, A, A1, B, B1, L, q] at * <;>
    field_simp <;> ring

theorem hid1 (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    -((A t ^ 2 + B σ t ^ 2)⁻¹ * P1 σ n t * 2 * (B σ t + 2 * t * B1 σ t)) =
      -(2 * n * (n + 2) : ℝ) * (A t - (A t ^ 2 + B σ t ^ 2)⁻¹ *
        (A t ^ 2 + B σ t ^ 2 + 2 * t * (A t * A1 t + B σ t * B1 σ t)) * (A t + 2 * t * A1 t)) := by
  rw [L_eq hσ]
  have := q_ne t
  rcases hσ with rfl | rfl <;> simp only [P1, A, A1, B, B1, L, q] at * <;> field_simp <;> ring

theorem hid2 (hσ : σ = 1 ∨ σ = -1) (t : ℝ) :
    (A t ^ 2 + B σ t ^ 2)⁻¹ * P1 σ n t * 2 * (A t + 2 * t * A1 t) =
      -(2 * n * (n + 2) : ℝ) * (B σ t - (A t ^ 2 + B σ t ^ 2)⁻¹ *
        (A t ^ 2 + B σ t ^ 2 + 2 * t * (A t * A1 t + B σ t * B1 σ t)) * (B σ t + 2 * t * B1 σ t)) := by
  rw [L_eq hσ]
  have := q_ne t
  rcases hσ with rfl | rfl <;> simp only [P1, A, A1, B, B1, L, q] at * <;> field_simp <;> ring

/-- **Theorem 1**, in a stereographic chart: the Whitney immersion is a self-shrinker with
`c = 2n(n+2)`. -/
theorem isShrinkerOn (hσ : σ = 1 ∨ σ = -1) :
    IsShrinkerOn (rad (n := n) A (B σ)) (2 * n * (n + 2)) Set.univ := by
  have hL : ∀ t, A t ^ 2 + B σ t ^ 2 ≠ 0 := fun t => by rw [L_eq hσ]; exact (L_pos t).ne'
  have hH : ∀ y : E n, meanCurv (rad A (B σ)) y = rad (K1 n) (K2 σ n) y :=
    meanCurv_rad hasDerivAt_A (hasDerivAt_B σ) hasDerivAt_A1 (hasDerivAt_B1 σ) (conformal hσ)
      hL (hasDerivAt_a n) (haL n hσ) (hK1 n hσ) (hK2 n hσ)
  have hPot := flowPot_rad hasDerivAt_A (hasDerivAt_B σ) (conformal hσ) hL hH (hasDerivAt_K1 n)
    (hasDerivAt_K2 n σ) (hP n hσ)
  exact isShrinkerOn_rad hasDerivAt_A (hasDerivAt_B σ) (conformal hσ) hL hPot
    (hasDerivAt_P n σ) _ (fun t _ => hid1 n hσ t) (fun t _ => hid2 n hσ t)

end Sphere

end Whitney
