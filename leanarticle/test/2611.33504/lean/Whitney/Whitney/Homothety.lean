import Whitney.Scaling

/-!
# Homothetic motion of self-shrinkers

A self-shrinker with constant `c` moves by the homothety `F_t = r(t) X` with `r' = -c r⁻³`, i.e.
`r(t) = (r₀⁴ - 4ct)^{1/4}`, up to tangential reparametrization.
-/

open Real

noncomputable section

namespace Whitney

/-- The radius `r(t) = (r₀⁴ - 4ct)^{1/4}`. -/
def shrinkRadius (c r₀ t : ℝ) : ℝ := (r₀ ^ 4 - 4 * c * t) ^ ((1 : ℝ) / 4)

theorem shrinkRadius_zero {c r₀ : ℝ} (hr₀ : 0 ≤ r₀) : shrinkRadius c r₀ 0 = r₀ := by
  rw [shrinkRadius, mul_zero, sub_zero, ← Real.rpow_natCast, ← Real.rpow_mul hr₀]
  norm_num

theorem shrinkRadius_pos {c r₀ t : ℝ} (h : 4 * c * t < r₀ ^ 4) : 0 < shrinkRadius c r₀ t :=
  Real.rpow_pos_of_pos (by linarith) _

theorem shrinkRadius_pow_four {c r₀ t : ℝ} (h : 4 * c * t ≤ r₀ ^ 4) :
    shrinkRadius c r₀ t ^ 4 = r₀ ^ 4 - 4 * c * t := by
  rw [shrinkRadius, ← Real.rpow_natCast, ← Real.rpow_mul (by linarith)]
  norm_num

theorem hasDerivAt_shrinkRadius {c r₀ t : ℝ} (h : 4 * c * t < r₀ ^ 4) :
    HasDerivAt (shrinkRadius c r₀) (-c / shrinkRadius c r₀ t ^ 3) t := by
  have hb : 0 < r₀ ^ 4 - 4 * c * t := by linarith
  have h1 : HasDerivAt (fun s : ℝ => r₀ ^ 4 - 4 * c * s) (-(4 * c)) t := by
    simpa using ((hasDerivAt_id t).const_mul (4 * c)).const_sub (r₀ ^ 4)
  have h2 := h1.rpow_const (p := (1 : ℝ) / 4) (Or.inl hb.ne')
  refine HasDerivAt.congr_deriv (f := shrinkRadius c r₀) h2 ?_
  have hρ := shrinkRadius_pos h
  have h4 := shrinkRadius_pow_four h.le
  have e : (r₀ ^ 4 - 4 * c * t) ^ ((1 : ℝ) / 4 - 1) =
      shrinkRadius c r₀ t / (r₀ ^ 4 - 4 * c * t) := by
    rw [Real.rpow_sub hb, Real.rpow_one]; rfl
  rw [e, ← h4]
  field_simp

theorem shrinkRadius_collapse {c r₀ : ℝ} (hc : c ≠ 0) :
    shrinkRadius c r₀ (r₀ ^ 4 / (4 * c)) = 0 := by
  rw [shrinkRadius, show 4 * c * (r₀ ^ 4 / (4 * c)) = r₀ ^ 4 by field_simp, sub_self]
  exact Real.zero_rpow (by norm_num)

theorem proj_smul_vec {k N : ℕ} (X : E k → Amb N) (x : E k) (a : ℝ) (v : Amb N) :
    proj X x (a • v) = a • proj X x v := by
  simp only [proj, real_inner_smul_left, Finset.smul_sum, smul_smul]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  congr 1
  ring

theorem perp_smul_vec {k N : ℕ} (X : E k → Amb N) (x : E k) (a : ℝ) (v : Amb N) :
    perp X x (a • v) = a • perp X x v := by
  rw [perp, perp, proj_smul_vec, smul_sub]

/-- The normal component of the velocity of `F_s = r(s) X` at time `t` is `J∇div(JH)` of `F_t`.
(Stated for `E k → Amb N`, since `Whitney.Scaling` is only available for `Fin`-indexed spaces.) -/
theorem homothetic_normal_velocity {k N : ℕ} {X : E k → Amb N} {c r₀ t : ℝ} {U : Set (E k)}
    (hS : IsShrinkerOn X c U) (h : 4 * c * t < r₀ ^ 4) {x : E k} (hx : x ∈ U) :
    perp (fun y => shrinkRadius c r₀ t • X y) x
        (deriv (fun s => shrinkRadius c r₀ s • X x) t) =
      flowVel (fun y => shrinkRadius c r₀ t • X y) x := by
  have hρ := shrinkRadius_pos h
  have hd : deriv (fun s => shrinkRadius c r₀ s • X x) t =
      (-c / shrinkRadius c r₀ t ^ 3) • X x :=
    ((hasDerivAt_shrinkRadius h).smul_const (X x)).deriv
  rw [hd, perp_smul_vec, flowVel_smul hρ, hS x hx, smul_smul, div_eq_inv_mul,
    perp, perp, proj_smul_immersion hρ.ne']

theorem lemniscate_cartesian (u s : ℝ) (h : u ^ 2 + s ^ 2 = 1) :
    ((u / (1 + s ^ 2)) ^ 2 + (s * u / (1 + s ^ 2)) ^ 2) ^ 2 =
      (u / (1 + s ^ 2)) ^ 2 - (s * u / (1 + s ^ 2)) ^ 2 := by
  have hs : (1 + s ^ 2) ≠ 0 := by positivity
  field_simp
  have : u ^ 2 = 1 - s ^ 2 := by linarith
  have h4 : u ^ 4 = (1 - s ^ 2) ^ 2 := by rw [← this]; ring
  nlinarith [this, h4]

end Whitney
