import Whitney.Profile

/-!
# The Chen–Warren tori as self-shrinkers

`F(σ, τ) = z(σ) ψ(τ)` with the profile curve `z = (√2 + e^{iσ})²/(1 + √2 e^{iσ})` and the Legendrian
curve `ψ(τ) = (k₂ e^{i m₁ τ}, k₁ e^{−i m₂ τ})`, as an instance of the calculus of `Whitney.Profile`.
With `ρ = √2`, `c = cos σ`, `s = sin σ`, `D = 3 + 2ρc`: `|z|² = D`, `|z'|² = 2/D`, `Im(z̄ z') = ρ c`,
`div(JH) = 2ρ s`, and the immersion is a self-shrinker with constant `2`.
-/

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

namespace Torus

local notation "ρ" => Real.sqrt 2

theorem rho_sq : ρ ^ 2 = 2 := Real.sq_sqrt (by norm_num)

theorem rho_pow2 : ρ ^ 2 = 2 := rho_sq

theorem rho_pow3 : ρ ^ 3 = 2 * ρ ^ 1 := by linear_combination ρ ^ 1 * rho_sq

theorem rho_pow4 : ρ ^ 4 = 2 * ρ ^ 2 := by linear_combination ρ ^ 2 * rho_sq

theorem rho_pow5 : ρ ^ 5 = 2 * ρ ^ 3 := by linear_combination ρ ^ 3 * rho_sq

theorem rho_pow6 : ρ ^ 6 = 2 * ρ ^ 4 := by linear_combination ρ ^ 4 * rho_sq

theorem rho_pow7 : ρ ^ 7 = 2 * ρ ^ 5 := by linear_combination ρ ^ 5 * rho_sq

theorem rho_pow8 : ρ ^ 8 = 2 * ρ ^ 6 := by linear_combination ρ ^ 6 * rho_sq

theorem rho_pow9 : ρ ^ 9 = 2 * ρ ^ 7 := by linear_combination ρ ^ 7 * rho_sq

theorem rho_pow10 : ρ ^ 10 = 2 * ρ ^ 8 := by linear_combination ρ ^ 8 * rho_sq

theorem sin_pow2 (σ : ℝ) : sin σ ^ 2 = 1 - cos σ ^ 2 := sin_sq σ

theorem sin_pow3 (σ : ℝ) : sin σ ^ 3 = sin σ ^ 1 * (1 - cos σ ^ 2) := by
  linear_combination sin σ ^ 1 * sin_sq_add_cos_sq σ

theorem sin_pow4 (σ : ℝ) : sin σ ^ 4 = sin σ ^ 2 * (1 - cos σ ^ 2) := by
  linear_combination sin σ ^ 2 * sin_sq_add_cos_sq σ

theorem sin_pow5 (σ : ℝ) : sin σ ^ 5 = sin σ ^ 3 * (1 - cos σ ^ 2) := by
  linear_combination sin σ ^ 3 * sin_sq_add_cos_sq σ

theorem sin_pow6 (σ : ℝ) : sin σ ^ 6 = sin σ ^ 4 * (1 - cos σ ^ 2) := by
  linear_combination sin σ ^ 4 * sin_sq_add_cos_sq σ

theorem sin_pow7 (σ : ℝ) : sin σ ^ 7 = sin σ ^ 5 * (1 - cos σ ^ 2) := by
  linear_combination sin σ ^ 5 * sin_sq_add_cos_sq σ

theorem sin_pow8 (σ : ℝ) : sin σ ^ 8 = sin σ ^ 6 * (1 - cos σ ^ 2) := by
  linear_combination sin σ ^ 6 * sin_sq_add_cos_sq σ

theorem rho_pos : 0 < ρ := Real.sqrt_pos.2 (by norm_num)

theorem rho_lt : ρ < 3 / 2 := by nlinarith [rho_sq, rho_pos]

/-! ### The profile curve -/

/-- `D = |z|² = 3 + 2√2 cos σ`. -/
def D (σ : ℝ) : ℝ := 3 + 2 * ρ * cos σ

theorem D_pos (σ : ℝ) : 0 < D σ := by
  have := cos_le_one σ
  have := neg_one_le_cos σ
  have := rho_lt
  have := rho_pos
  unfold D
  nlinarith

theorem D_ne (σ : ℝ) : D σ ≠ 0 := (D_pos σ).ne'

/-- Reduction modulo `ρ² = 2`, `sin² = 1 − cos²`. -/
macro "red" : tactic =>
  `(tactic| ((try simp only [Nat.reduceSub, Nat.reduceAdd, Nat.cast_ofNat, Nat.cast_one]); field_simp; (try simp only [D]); ring_nf; (try simp only [rho_pow2, rho_pow3, rho_pow4, rho_pow5, rho_pow6, rho_pow7, rho_pow8, rho_pow9, rho_pow10, sin_pow2, sin_pow3, sin_pow4, sin_pow5, sin_pow6, sin_pow7, sin_pow8]); (try ring_nf)))

/-- Polynomial factors in `cos σ`. -/
def Pa (σ : ℝ) : ℝ := cos σ ^ 2 + 3 * ρ / 2 * cos σ + 5 / 4
def Pb (σ : ℝ) : ℝ := (cos σ + ρ) * (cos σ ^ 2 + ρ / 2 * cos σ - 1 / 4)
def Qa (σ : ℝ) : ℝ :=
  cos σ ^ 4 + 9 * ρ / 4 * cos σ ^ 3 + 13 / 4 * cos σ ^ 2 + 15 * ρ / 16 * cos σ + 1 / 4
def Rb (σ : ℝ) : ℝ := cos σ ^ 3 + 9 * ρ / 4 * cos σ ^ 2 + 15 / 4 * cos σ + 17 * ρ / 16
def S1 (σ : ℝ) : ℝ :=
  cos σ ^ 4 + 39 * ρ / 16 * cos σ ^ 3 + 135 / 32 * cos σ ^ 2 + 89 * ρ / 64 * cos σ + 27 / 128
def S2 (σ : ℝ) : ℝ :=
  cos σ ^ 5 + 39 * ρ / 16 * cos σ ^ 4 + 119 / 32 * cos σ ^ 3 + 27 * ρ / 64 * cos σ ^ 2 -
    163 / 128 * cos σ - 27 * ρ / 64

/-- `z = a + ib`. -/
def a (σ : ℝ) : ℝ := (5 + 5 * ρ * cos σ + 2 * cos σ ^ 2) / D σ ^ 1
def b (σ : ℝ) : ℝ := sin σ * (ρ + 2 * cos σ) / D σ ^ 1
/-- `z' = a1 + i b1`. -/
def a1 (σ : ℝ) : ℝ := -4 * ρ * sin σ * Pa σ / D σ ^ 2
def b1 (σ : ℝ) : ℝ := 4 * ρ * Pb σ / D σ ^ 2
/-- `z'' = a2 + i b2`. -/
def a2 (σ : ℝ) : ℝ := -16 * Qa σ / D σ ^ 3
def b2 (σ : ℝ) : ℝ := -16 * sin σ * Rb σ / D σ ^ 3
/-- `α = α1 + i α2`, the coefficient of `ψ` in the mean curvature, and its derivative. -/
def al1 (σ : ℝ) : ℝ := -16 * ((cos σ + 3 * ρ / 8) * Pb σ) / D σ ^ 2
def al2 (σ : ℝ) : ℝ := -16 * sin σ * ((cos σ + 3 * ρ / 8) * Pa σ) / D σ ^ 2
def al1' (σ : ℝ) : ℝ := 64 * ρ * sin σ * S1 σ / D σ ^ 3
def al2' (σ : ℝ) : ℝ := -64 * ρ * S2 σ / D σ ^ 3

theorem hasDerivAt_D (σ : ℝ) : HasDerivAt D (-(2 * ρ * sin σ)) σ :=
  (((hasDerivAt_cos σ).const_mul (2 * ρ)).const_add 3).congr_deriv (by ring)

/-- `N/D^k` has derivative `(N' D + 2kρ sin σ N)/D^{k+1}`. -/
theorem hasDerivAt_div_D {N : ℝ → ℝ} {N' σ : ℝ} (k : ℕ) (hN : HasDerivAt N N' σ) :
    HasDerivAt (fun σ => N σ / D σ ^ k) ((N' * D σ + 2 * k * ρ * sin σ * N σ) / D σ ^ (k + 1)) σ := by
  have hD := D_ne σ
  refine (hN.div ((hasDerivAt_D σ).pow k) (pow_ne_zero k hD)).congr_deriv ?_
  rcases k with _ | k
  · simp
    field_simp
  · simp only [Nat.add_sub_cancel, Pi.pow_apply]
    push_cast
    field_simp
    ring

theorem hasDerivAt_Pa (σ : ℝ) : HasDerivAt Pa (-((2 * cos σ + 3 * ρ / 2) * sin σ)) σ := by
  have hc := hasDerivAt_cos σ
  have h : HasDerivAt (fun x => cos x ^ 2 + 3 * ρ / 2 * cos x + 5 / 4) _ σ :=
    ((hc.pow 2).add (hc.const_mul (3 * ρ / 2))).add_const (5 / 4)
  refine h.congr_deriv ?_
  norm_num
  ring

theorem hasDerivAt_Pb (σ : ℝ) : HasDerivAt Pb
    (-sin σ * (cos σ ^ 2 + ρ / 2 * cos σ - 1 / 4) - (cos σ + ρ) * ((2 * cos σ + ρ / 2) * sin σ)) σ := by
  have hc := hasDerivAt_cos σ
  have h : HasDerivAt (fun x => (cos x + ρ) * (cos x ^ 2 + ρ / 2 * cos x - 1 / 4)) _ σ :=
    (hc.add_const ρ).mul ((((hc.pow 2).add (hc.const_mul (ρ / 2))).sub_const (1 / 4)))
  refine h.congr_deriv ?_
  norm_num
  ring

theorem hasDerivAt_a (σ : ℝ) : HasDerivAt a (a1 σ) σ := by
  have hc := hasDerivAt_cos σ
  have hN : HasDerivAt (fun x => 5 + 5 * ρ * cos x + 2 * cos x ^ 2) _ σ :=
    ((hc.const_mul (5 * ρ)).const_add 5).add ((hc.pow 2).const_mul 2)
  refine (hasDerivAt_div_D 1 hN).congr_deriv ?_
  have := D_ne σ
  simp only [a1, Pa]
  red

theorem hasDerivAt_b (σ : ℝ) : HasDerivAt b (b1 σ) σ := by
  have hc := hasDerivAt_cos σ
  have hs := hasDerivAt_sin σ
  have hN : HasDerivAt (fun x => sin x * (ρ + 2 * cos x)) _ σ :=
    hs.mul ((hc.const_mul 2).const_add ρ)
  refine (hasDerivAt_div_D 1 hN).congr_deriv ?_
  have := D_ne σ
  simp only [b1, Pb]
  red

theorem hasDerivAt_a1 (σ : ℝ) : HasDerivAt a1 (a2 σ) σ := by
  have hs := hasDerivAt_sin σ
  have hN : HasDerivAt (fun x => -4 * ρ * sin x * Pa x) _ σ :=
    (hs.const_mul (-4 * ρ)).mul (hasDerivAt_Pa σ)
  refine (hasDerivAt_div_D 2 hN).congr_deriv ?_
  have := D_ne σ
  simp only [a2, Qa, Pa]
  red

theorem hasDerivAt_b1 (σ : ℝ) : HasDerivAt b1 (b2 σ) σ := by
  have hN : HasDerivAt (fun x => 4 * ρ * Pb x) _ σ := (hasDerivAt_Pb σ).const_mul (4 * ρ)
  refine (hasDerivAt_div_D 2 hN).congr_deriv ?_
  have := D_ne σ
  simp only [b2, Rb, Pb]
  red

theorem hasDerivAt_al1 (σ : ℝ) : HasDerivAt al1 (al1' σ) σ := by
  have hc := hasDerivAt_cos σ
  have hN : HasDerivAt (fun x => -16 * ((cos x + 3 * ρ / 8) * Pb x)) _ σ :=
    ((hc.add_const (3 * ρ / 8)).mul (hasDerivAt_Pb σ)).const_mul (-16)
  refine (hasDerivAt_div_D 2 hN).congr_deriv ?_
  have := D_ne σ
  simp only [al1', S1, Pb]
  red

theorem hasDerivAt_al2 (σ : ℝ) : HasDerivAt al2 (al2' σ) σ := by
  have hc := hasDerivAt_cos σ
  have hs := hasDerivAt_sin σ
  have hN : HasDerivAt (fun x => -16 * sin x * ((cos x + 3 * ρ / 8) * Pa x)) _ σ :=
    (hs.const_mul (-16)).mul ((hc.add_const (3 * ρ / 8)).mul (hasDerivAt_Pa σ))
  refine (hasDerivAt_div_D 2 hN).congr_deriv ?_
  have := D_ne σ
  simp only [al2', S2, Pa]
  red

/-! ### Relations: `|z|² = D`, `|z'|² = 2/D`, `Im(z̄ z') = ρ cos σ` -/

theorem a_sq_add_b_sq (σ : ℝ) : a σ ^ 2 + b σ ^ 2 = D σ := by
  have := D_ne σ
  simp only [a, b]
  red

theorem a1_sq_add_b1_sq (σ : ℝ) : a1 σ ^ 2 + b1 σ ^ 2 = 2 / D σ := by
  have := D_ne σ
  simp only [a1, b1, Pa, Pb]
  red

theorem a_mul_b1_sub (σ : ℝ) : a σ * b1 σ - b σ * a1 σ = ρ * cos σ := by
  have := D_ne σ
  simp only [a, b, a1, b1, Pa, Pb]
  red

theorem a_sq_add_b_sq_ne (σ : ℝ) : a σ ^ 2 + b σ ^ 2 ≠ 0 := by
  rw [a_sq_add_b_sq]; exact D_ne σ

theorem a1_sq_add_b1_sq_ne (σ : ℝ) : a1 σ ^ 2 + b1 σ ^ 2 ≠ 0 := by
  rw [a1_sq_add_b1_sq]; exact div_ne_zero two_ne_zero (D_ne σ)

/-- `α1 = w⁻¹ (m₁ z₁' + m z₂') − Re(z)/|z|²` with `w = √2`, `m = D/√2`, `m' = −2 sin σ`. -/
theorem al1_eq (σ : ℝ) :
    al1 σ = ρ⁻¹ * ((-2 * sin σ) * a1 σ + (D σ / ρ) * a2 σ) - a σ / (a σ ^ 2 + b σ ^ 2) := by
  have := D_ne σ
  have hρ := rho_pos.ne'
  rw [a_sq_add_b_sq]
  simp only [al1, a1, a2, a, Pa, Pb, Qa]
  red

theorem al2_eq (σ : ℝ) :
    al2 σ = ρ⁻¹ * ((-2 * sin σ) * b1 σ + (D σ / ρ) * b2 σ) - b σ / (a σ ^ 2 + b σ ^ 2) := by
  have := D_ne σ
  have hρ := rho_pos.ne'
  rw [a_sq_add_b_sq]
  simp only [al2, b1, b2, b, Pa, Pb, Rb]
  red

/-- `div(JH) = 2√2 sin σ`. -/
theorem pot_eq (σ : ℝ) :
    (al1' σ * b1 σ - al2' σ * a1 σ) / (a1 σ ^ 2 + b1 σ ^ 2) +
      (al1 σ * b σ - al2 σ * a σ) / (a σ ^ 2 + b σ ^ 2) = 2 * ρ * sin σ := by
  have := D_ne σ
  rw [a_sq_add_b_sq, a1_sq_add_b1_sq]
  simp only [al1', al2', al1, al2, a, b, a1, b1, S1, S2, Pa, Pb]
  red

/-! ### The Legendrian curve -/

section Psi

variable {N : ℕ}

theorem hasDerivAt_cv {A B : ℝ → ℝ} {A' B' t : ℝ} (hA : HasDerivAt A A' t) (hB : HasDerivAt B B' t)
    (v : Amb N) : HasDerivAt (fun τ => cv (A τ) (B τ) v) (cv A' B' v) t :=
  (hA.smul_const v).add (hB.smul_const (J v))

end Psi

theorem inner_e_e (i j : Fin 2) : ⟪(e i : E 2), e j⟫ = if i = j then 1 else 0 := by
  rw [inner_e, e_apply]

theorem inner_two (a b c d a' b' c' d' : ℝ) :
    ⟪cv a b (incl (e 0 : E 2)) + cv c d (incl (e 1 : E 2)),
      cv a' b' (incl (e 0 : E 2)) + cv c' d' (incl (e 1 : E 2))⟫ =
      (a * a' + b * b') + (c * c' + d * d') := by
  have h00 : ⟪(e 0 : E 2), e 0⟫ = 1 := by simp
  have h11 : ⟪(e 1 : E 2), e 1⟫ = 1 := by simp
  have h01 : ⟪(e 0 : E 2), e 1⟫ = 0 := by simp [inner_e_e]
  have h10 : ⟪(e 1 : E 2), e 0⟫ = 0 := by simp [inner_e_e]
  simp only [inner_add_left, inner_add_right, inner_cv_incl, h00, h11, h01, h10]
  ring

theorem inner_two_J (a b c d a' b' c' d' : ℝ) :
    ⟪cv a b (incl (e 0 : E 2)) + cv c d (incl (e 1 : E 2)),
      J (cv a' b' (incl (e 0 : E 2)) + cv c' d' (incl (e 1 : E 2)))⟫ =
      (a * (-b') + b * a') + (c * (-d') + d * c') := by
  rw [map_add, J_cv, J_cv, inner_two]

/-- `k₂ = √(m₂/(m₁+m₂))`, `k₁ = √(m₁/(m₁+m₂))`. -/
def k₂ (m₁ m₂ : ℝ) : ℝ := √(m₂ / (m₁ + m₂))
def k₁ (m₁ m₂ : ℝ) : ℝ := √(m₁ / (m₁ + m₂))

theorem k₂_sq {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) : k₂ m₁ m₂ ^ 2 = m₂ / (m₁ + m₂) :=
  Real.sq_sqrt (by positivity)

theorem k₁_sq {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) : k₁ m₁ m₂ ^ 2 = m₁ / (m₁ + m₂) :=
  Real.sq_sqrt (by positivity)

/-- `ψ(τ) = (k₂ e^{i m₁ τ}, k₁ e^{−i m₂ τ})`. -/
def psi (m₁ m₂ τ : ℝ) : Amb 2 :=
  cv (k₂ m₁ m₂ * cos (m₁ * τ)) (k₂ m₁ m₂ * sin (m₁ * τ)) (incl (e 0 : E 2)) +
    cv (k₁ m₁ m₂ * cos (m₂ * τ)) (-(k₁ m₁ m₂ * sin (m₂ * τ))) (incl (e 1 : E 2))

/-- `ψ'`. -/
def psi1 (m₁ m₂ τ : ℝ) : Amb 2 :=
  cv (-(k₂ m₁ m₂ * (m₁ * sin (m₁ * τ)))) (k₂ m₁ m₂ * (m₁ * cos (m₁ * τ))) (incl (e 0 : E 2)) +
    cv (-(k₁ m₁ m₂ * (m₂ * sin (m₂ * τ)))) (-(k₁ m₁ m₂ * (m₂ * cos (m₂ * τ)))) (incl (e 1 : E 2))

/-- `ψ''`. -/
def psi2 (m₁ m₂ τ : ℝ) : Amb 2 :=
  cv (-(k₂ m₁ m₂ * (m₁ * (m₁ * cos (m₁ * τ))))) (-(k₂ m₁ m₂ * (m₁ * (m₁ * sin (m₁ * τ)))))
      (incl (e 0 : E 2)) +
    cv (-(k₁ m₁ m₂ * (m₂ * (m₂ * cos (m₂ * τ))))) (k₁ m₁ m₂ * (m₂ * (m₂ * sin (m₂ * τ))))
      (incl (e 1 : E 2))

theorem hd_cos (k m τ : ℝ) :
    HasDerivAt (fun τ => k * cos (m * τ)) (-(k * (m * sin (m * τ)))) τ :=
  ((((hasDerivAt_id' τ).const_mul m).cos).const_mul k).congr_deriv (by ring)

theorem hd_sin (k m τ : ℝ) :
    HasDerivAt (fun τ => k * sin (m * τ)) (k * (m * cos (m * τ))) τ :=
  ((((hasDerivAt_id' τ).const_mul m).sin).const_mul k).congr_deriv (by ring)

theorem hd_nsin (k m τ : ℝ) :
    HasDerivAt (fun τ => -(k * sin (m * τ))) (-(k * (m * cos (m * τ)))) τ :=
  (hd_sin k m τ).neg

theorem hd_msin (k m τ : ℝ) :
    HasDerivAt (fun τ => -(k * (m * sin (m * τ)))) (-(k * (m * (m * cos (m * τ))))) τ :=
  (((((hasDerivAt_id' τ).const_mul m).sin).const_mul m).const_mul k).neg.congr_deriv (by ring)

theorem hd_mcos (k m τ : ℝ) :
    HasDerivAt (fun τ => k * (m * cos (m * τ))) (-(k * (m * (m * sin (m * τ))))) τ :=
  (((((hasDerivAt_id' τ).const_mul m).cos).const_mul m).const_mul k).congr_deriv (by ring)

theorem hd_nmcos (k m τ : ℝ) :
    HasDerivAt (fun τ => -(k * (m * cos (m * τ)))) (k * (m * (m * sin (m * τ)))) τ :=
  (hd_mcos k m τ).neg.congr_deriv (by ring)

theorem hasDerivAt_psi (m₁ m₂ τ : ℝ) : HasDerivAt (psi m₁ m₂) (psi1 m₁ m₂ τ) τ :=
  (hasDerivAt_cv (hd_cos _ _ τ) (hd_sin _ _ τ) _).add
    (hasDerivAt_cv (hd_cos _ _ τ) (hd_nsin _ _ τ) _)

theorem hasDerivAt_psi1 (m₁ m₂ τ : ℝ) : HasDerivAt (psi1 m₁ m₂) (psi2 m₁ m₂ τ) τ :=
  (hasDerivAt_cv (hd_msin _ _ τ) (hd_mcos _ _ τ) _).add
    (hasDerivAt_cv (hd_msin _ _ τ) (hd_nmcos _ _ τ) _)

/-- `ψ'' = −m₁m₂ ψ + (m₁ − m₂) Jψ'`. -/
theorem psi2_eq (m₁ m₂ τ : ℝ) :
    psi2 m₁ m₂ τ = (-(m₁ * m₂)) • psi m₁ m₂ τ + (m₁ - m₂) • J (psi1 m₁ m₂ τ) := by
  simp only [psi, psi1, psi2, cv, map_add, map_smul, J_J, smul_add, smul_neg]
  module

theorem isLegFrame_psi {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    IsLegFrame (psi m₁ m₂) (psi1 m₁ m₂) (m₁ * m₂) := by
  have h2 := k₂_sq hm₁ hm₂
  have h1 := k₁_sq hm₁ hm₂
  have hs : m₁ + m₂ ≠ 0 := by positivity
  have hk : k₂ m₁ m₂ ^ 2 + k₁ m₁ m₂ ^ 2 = 1 := by
    rw [h1, h2]; field_simp; try ring
  have hk3 : k₂ m₁ m₂ ^ 2 * m₁ ^ 2 + k₁ m₁ m₂ ^ 2 * m₂ ^ 2 = m₁ * m₂ := by
    rw [h1, h2]; field_simp; try ring
  have hk4 : -(k₂ m₁ m₂ ^ 2 * m₁) + k₁ m₁ m₂ ^ 2 * m₂ = 0 := by
    rw [h1, h2]; field_simp; try ring
  refine ⟨fun τ => ?_, fun τ => ?_, fun τ => ?_, fun τ => ?_⟩
  · simp only [psi, inner_two]
    linear_combination (k₂ m₁ m₂ ^ 2) * sin_sq_add_cos_sq (m₁ * τ) +
      (k₁ m₁ m₂ ^ 2) * sin_sq_add_cos_sq (m₂ * τ) + hk
  · simp only [psi1, inner_two]
    linear_combination (k₂ m₁ m₂ ^ 2 * m₁ ^ 2) * sin_sq_add_cos_sq (m₁ * τ) +
      (k₁ m₁ m₂ ^ 2 * m₂ ^ 2) * sin_sq_add_cos_sq (m₂ * τ) + hk3
  · simp only [psi, psi1, inner_two]
    ring
  · simp only [psi, psi1, inner_two_J]
    linear_combination (-(k₂ m₁ m₂ ^ 2 * m₁)) * sin_sq_add_cos_sq (m₁ * τ) +
      (k₁ m₁ m₂ ^ 2 * m₂) * sin_sq_add_cos_sq (m₂ * τ) + hk4

/-! ### The torus -/

/-- `F(σ, τ) = z(σ) ψ(τ)`. -/
def torus (m₁ m₂ : ℝ) : E 2 → Amb 2 := prof a b (psi m₁ m₂)

theorem meanCurv_torus {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (y : E 2) :
    meanCurv (torus m₁ m₂) y = cv (al1 (y 0)) (al2 (y 0)) (psi m₁ m₂ (y 1)) +
      (m₁ - m₂) • cv (-b (y 0) / (m₁ * m₂ * (a (y 0) ^ 2 + b (y 0) ^ 2)))
        (a (y 0) / (m₁ * m₂ * (a (y 0) ^ 2 + b (y 0) ^ 2))) (psi1 m₁ m₂ (y 1)) := by
  have hm : ∀ s, HasDerivAt (fun σ => D σ / ρ) (-2 * sin s) s := fun s =>
    ((hasDerivAt_D s).div_const ρ).congr_deriv (by
      have := rho_pos.ne'
      field_simp)
  have hmw : ∀ s, D s / ρ * (a1 s ^ 2 + b1 s ^ 2) = ρ := fun s => by
    have := D_ne s
    have := rho_pos.ne'
    rw [a1_sq_add_b1_sq]
    field_simp
    simp only [rho_pow2]
  have hwPQ : ∀ s, ρ ^ 2 = (a s ^ 2 + b s ^ 2) * (a1 s ^ 2 + b1 s ^ 2) := fun s => by
    have := D_ne s
    rw [a_sq_add_b_sq, a1_sq_add_b1_sq, rho_pow2]
    field_simp
  have h := meanCurv_prof (isLegFrame_psi hm₁ hm₂) (mul_pos hm₁ hm₂) hasDerivAt_a hasDerivAt_b
    hasDerivAt_a1 hasDerivAt_b1 (hasDerivAt_psi m₁ m₂) (hasDerivAt_psi1 m₁ m₂)
    (η := fun _ => m₁ - m₂) (fun τ => by rw [psi2_eq]) (w := fun _ => ρ) (w1 := fun _ => 0)
    (fun s => hasDerivAt_const s ρ) (fun _ => rho_pos) hwPQ (m := fun σ => D σ / ρ)
    (m1 := fun σ => -2 * sin σ) hm hmw y
  rw [torus, h, al1_eq, al2_eq]

theorem flowPot_torus {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    flowPot (torus m₁ m₂) = fun y => 2 * ρ * sin (y 0) := by
  funext x
  rw [torus, flowPot_prof (isLegFrame_psi hm₁ hm₂) (mul_pos hm₁ hm₂).ne' hasDerivAt_a hasDerivAt_b
    (hasDerivAt_psi m₁ m₂) (hasDerivAt_psi1 m₁ m₂) (η := fun _ => m₁ - m₂) (fun τ => by
      rw [psi2_eq]) (fun s => a_sq_add_b_sq_ne s) (fun s => a1_sq_add_b1_sq_ne s)
    (α1 := al1) (α2 := al2) (α1' := al1') (α2' := al2')
    (fun y => meanCurv_torus hm₁ hm₂ y) hasDerivAt_al1 hasDerivAt_al2
    (η' := fun _ => 0) (fun τ => hasDerivAt_const τ (m₁ - m₂)) x]
  simp only [zero_div, sub_zero]
  exact pot_eq (x 0)

/-- **The Chen–Warren tori are Lagrangian immersed self-shrinkers** (with constant `2`). -/
theorem torus_self_shrinker {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    (∀ x, IsImmersionAt (torus m₁ m₂) x ∧ IsLagrangianAt (torus m₁ m₂) x) ∧
      IsShrinkerOn (torus m₁ m₂) 2 Set.univ := by
  have F := isLegFrame_psi hm₁ hm₂
  have hv := (mul_pos hm₁ hm₂).ne'
  refine ⟨fun x => ⟨?_, ?_⟩, ?_⟩
  · exact isImmersionAt_prof F hv hasDerivAt_a hasDerivAt_b (hasDerivAt_psi m₁ m₂) x
      (a_sq_add_b_sq_ne _) (a1_sq_add_b1_sq_ne _)
  · exact isLagrangianAt_prof F hasDerivAt_a hasDerivAt_b (hasDerivAt_psi m₁ m₂) x
  · exact isShrinkerOn_prof F hv hasDerivAt_a hasDerivAt_b (hasDerivAt_psi m₁ m₂)
      a_sq_add_b_sq_ne a1_sq_add_b1_sq_ne (G := fun σ => 2 * ρ * sin σ) (flowPot_torus hm₁ hm₂)
      (fun s => ((hasDerivAt_sin s).const_mul (2 * ρ)).congr_deriv (by rw [a_mul_b1_sub]; ring))

/-! ### Extras: the induced metric, non-embeddedness, and the mean curvature -/

/-- The induced metric `g = (2/D) dσ² + m₁m₂ D dτ²`. -/
theorem metric_torus {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2) :
    metric (torus m₁ m₂) x = Matrix.diagonal ![2 / D (x 0), m₁ * m₂ * D (x 0)] := by
  rw [torus, metric_prof (isLegFrame_psi hm₁ hm₂) hasDerivAt_a hasDerivAt_b (hasDerivAt_psi m₁ m₂),
    a1_sq_add_b1_sq, a_sq_add_b_sq]

theorem a_b_of_cos {σ : ℝ} (h : cos σ = -ρ / 2) : a σ = 1 ∧ b σ = 0 := by
  have hD : D σ = 1 := by
    simp only [D]
    rw [h]
    linear_combination (-1) * rho_sq
  constructor
  · simp only [a]
    rw [hD, h, one_pow, div_one]
    linear_combination (-2) * rho_sq
  · simp only [b]
    rw [h]
    ring

theorem cos_three_pi_div_four : cos (3 * π / 4) = -ρ / 2 := by
  rw [show 3 * π / 4 = π - π / 4 by ring, Real.cos_pi_sub, Real.cos_pi_div_four]
  ring

theorem cos_five_pi_div_four : cos (5 * π / 4) = -ρ / 2 := by
  rw [show 5 * π / 4 = π / 4 + π by ring, Real.cos_add_pi, Real.cos_pi_div_four]
  ring

/-- The profile curve passes through `1` at `σ = 3π/4` and at `σ = 5π/4`. -/
theorem a_b_at_special :
    a (3 * π / 4) = 1 ∧ b (3 * π / 4) = 0 ∧ a (5 * π / 4) = 1 ∧ b (5 * π / 4) = 0 :=
  ⟨(a_b_of_cos cos_three_pi_div_four).1, (a_b_of_cos cos_three_pi_div_four).2,
    (a_b_of_cos cos_five_pi_div_four).1, (a_b_of_cos cos_five_pi_div_four).2⟩

/-- The torus is not embedded: it takes the same value at `(3π/4, τ)` and `(5π/4, τ)`. -/
theorem torus_eq_of_special (m₁ m₂ : ℝ) (x y : E 2) (hx : x 0 = 3 * π / 4) (hy : y 0 = 5 * π / 4)
    (hτ : x 1 = y 1) : torus m₁ m₂ x = torus m₁ m₂ y := by
  obtain ⟨h1, h2, h3, h4⟩ := a_b_at_special
  simp only [torus, prof, hx, hy, h1, h2, h3, h4, hτ]

theorem torus_not_injective (m₁ m₂ : ℝ) :
    ∃ x y : E 2, x ≠ y ∧ torus m₁ m₂ x = torus m₁ m₂ y := by
  refine ⟨!₂[3 * π / 4, 0], !₂[5 * π / 4, 0], ?_, ?_⟩
  · intro h
    have h0 := congrFun (congrArg (fun v : E 2 => (v : Fin 2 → ℝ)) h) 0
    simp at h0
  · exact torus_eq_of_special m₁ m₂ _ _ (by simp) (by simp) (by simp)

theorem norm_sq_cv_cv {p p1 : ℝ → Amb 2} {v : ℝ} (F : IsLegFrame p p1 v) (x y u w : ℝ) (τ : ℝ) :
    ‖cv x y (p τ) + cv u w (p1 τ)‖ ^ 2 = x ^ 2 + y ^ 2 + v * (u ^ 2 + w ^ 2) := by
  rw [← real_inner_self_eq_norm_sq]
  simp only [inner_add_left, inner_add_right, inner_cv_cv, F.norm, F.speed, F.orth, F.orth', F.leg,
    F.leg', inner_self_J]
  ring

theorem al_sq (σ : ℝ) : al1 σ ^ 2 + al2 σ ^ 2 = (2 * D σ - 3) ^ 2 / (2 * D σ) := by
  have := D_ne σ
  simp only [al1, al2, Pa, Pb]
  red

/-- `|H|² = (2D − 3)²/(2D) + (m₁ − m₂)²/(m₁ m₂ D)`. -/
theorem norm_meanCurv_torus_sq {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (x : E 2) :
    ‖meanCurv (torus m₁ m₂) x‖ ^ 2 =
      (2 * D (x 0) - 3) ^ 2 / (2 * D (x 0)) + (m₁ - m₂) ^ 2 / (m₁ * m₂ * D (x 0)) := by
  have hD := D_ne (x 0)
  have hm : m₁ * m₂ ≠ 0 := (mul_pos hm₁ hm₂).ne'
  rw [meanCurv_torus hm₁ hm₂ x, smul_cv, norm_sq_cv_cv (isLegFrame_psi hm₁ hm₂),
    a_sq_add_b_sq]
  have e1 : ((m₁ - m₂) * (-b (x 0) / (m₁ * m₂ * D (x 0)))) ^ 2 +
      ((m₁ - m₂) * (a (x 0) / (m₁ * m₂ * D (x 0)))) ^ 2 =
      (m₁ - m₂) ^ 2 * (a (x 0) ^ 2 + b (x 0) ^ 2) / (m₁ * m₂ * D (x 0)) ^ 2 := by ring
  rw [e1, a_sq_add_b_sq, al_sq]
  field_simp

theorem meanCurv_torus_ne {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (h : m₁ ≠ m₂) (x : E 2) :
    meanCurv (torus m₁ m₂) x ≠ 0 := by
  intro h0
  have h1 := norm_meanCurv_torus_sq hm₁ hm₂ x
  rw [h0, norm_zero] at h1
  have hD := D_pos (x 0)
  have hne : m₁ - m₂ ≠ 0 := sub_ne_zero.2 h
  have hA : 0 ≤ (2 * D (x 0) - 3) ^ 2 / (2 * D (x 0)) := by positivity
  have hB : 0 < (m₁ - m₂) ^ 2 / (m₁ * m₂ * D (x 0)) := by positivity
  linarith

theorem meanCurv_torus_eq_zero_iff {m : ℝ} (hm : 0 < m) (x : E 2) :
    meanCurv (torus m m) x = 0 ↔ D (x 0) = 3 / 2 := by
  have h1 := norm_meanCurv_torus_sq hm hm x
  have hD := D_pos (x 0)
  rw [sub_self] at h1
  constructor
  · intro h0
    rw [h0, norm_zero] at h1
    have h2 : (2 * D (x 0) - 3) ^ 2 / (2 * D (x 0)) = 0 := by
      have : (0 : ℝ) ^ 2 / (m * m * D (x 0)) = 0 := by simp
      rw [this, add_zero] at h1
      simpa using h1.symm
    rcases div_eq_zero_iff.1 h2 with h3 | h3
    · have := pow_eq_zero_iff (two_ne_zero) |>.1 h3
      linarith
    · linarith
  · intro h0
    have h2 : ‖meanCurv (torus m m) x‖ ^ 2 = 0 := by
      rw [h1, h0]
      norm_num
    exact norm_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 h2)

/-! ### Fidelity lemmas -/

/-- The squared norm of the denominator is `D σ`. -/
theorem z_den_normSq (σ : ℝ) :
    Complex.normSq ((1 : ℂ) + (ρ : ℝ) * Complex.exp (σ * Complex.I)) = D σ := by
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin, Complex.normSq_apply]
  simp only [D]
  simp [Complex.cos_ofReal_re, Complex.sin_ofReal_re]
  linear_combination (sin σ ^ 2 + cos σ ^ 2) * rho_sq + 2 * sin_sq_add_cos_sq σ

theorem z_den_ne (σ : ℝ) :
    (1 : ℂ) + (ρ : ℝ) * Complex.exp (σ * Complex.I) ≠ 0 := by
  intro h
  have h1 := z_den_normSq σ
  rw [h, map_zero] at h1
  exact D_ne σ h1.symm

/-- `a + ib` is the paper's curve `z = (√2 + e^{iσ})²/(1 + √2 e^{iσ})`. -/
theorem z_eq (σ : ℝ) :
    ((a σ : ℂ) + (b σ : ℂ) * Complex.I) =
      ((ρ : ℝ) + Complex.exp (σ * Complex.I)) ^ 2 / (1 + (ρ : ℝ) * Complex.exp (σ * Complex.I)) := by
  rw [eq_div_iff (z_den_ne σ), Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  have hD := D_ne σ
  apply Complex.ext
  · simp [pow_two, Complex.cos_ofReal_re, Complex.sin_ofReal_re]
    simp only [a, b]
    red
  · simp [pow_two, Complex.cos_ofReal_re, Complex.sin_ofReal_re]
    simp only [a, b]
    red

/-- `fTor σ = sin σ / √2`, the primitive of `F^*λ₀`. -/
def fTor (σ : ℝ) : ℝ := sin σ / ρ

theorem fTor_diff : fTor (3 * π / 4) - fTor (5 * π / 4) = 1 := by
  have h1 : sin (3 * π / 4) = ρ / 2 := by
    rw [show 3 * π / 4 = π - π / 4 by ring, Real.sin_pi_sub, Real.sin_pi_div_four]
  have h2 : sin (5 * π / 4) = -(ρ / 2) := by
    rw [show 5 * π / 4 = π / 4 + π by ring, Real.sin_add_pi, Real.sin_pi_div_four]
  have := rho_pos.ne'
  simp only [fTor, h1, h2]
  field_simp
  ring

end Torus

end Whitney
