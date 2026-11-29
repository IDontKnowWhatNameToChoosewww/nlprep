import Whitney.Profile
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.ContDiff.Basic
import Mathlib.Analysis.Calculus.Deriv.Shift

/-!
# Theorem 2(iii): solitons `z(σ) ψ(τ)` in `ℂ²`, the Legendrian angle is linear

`ψ : ℝ → S³ ⊂ ℂ²` is a smooth Legendrian curve parametrized by arclength, `z = a + ib` a smooth regular
curve in `ℂ \ {0}`.

* `leg_second_deriv`: `ψ'' = −ψ + η Jψ'` with `η = ⟨ψ'', Jψ'⟩` (the derivative of the Legendrian angle).
* `exists_flowPot_prof_eq`: `div(JH) = G(σ) − η'(τ)/|z(σ)|²`.
* `deriv_deriv_eta_eq_zero`: if `zψ` is a soliton (any constant `c`), then `η'' = 0`.
* `eta_const`: if moreover `ψ` is periodic, then `η` is constant.

The rotation group is constructed in `Whitney/Rotation.lean`, and the theorem is assembled in
`Whitney/Theorem2.lean`.
-/

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

section Smooth

variable {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] {f : ℝ → F}

theorem hasDerivAt_of_smooth (hf : ContDiff ℝ ∞ f) (s : ℝ) : HasDerivAt f (deriv f s) s :=
  ((contDiff_infty_iff_deriv.1 hf).1 s).hasDerivAt

theorem smooth_deriv (hf : ContDiff ℝ ∞ f) : ContDiff ℝ ∞ (deriv f) :=
  (contDiff_infty_iff_deriv.1 hf).2

theorem deriv_periodic {L : ℝ} (hper : ∀ τ, f (τ + L) = f τ) (τ : ℝ) :
    deriv f (τ + L) = deriv f τ := by
  rw [← deriv_comp_add_const]
  congr 1
  funext t
  exact hper t

end Smooth

/-! ### The second derivative of a Legendrian curve in `S³` -/

/-- The point `(σ, τ)` of `ℝ²`. -/
def pt (σ τ : ℝ) : E 2 := !₂[σ, τ]

@[simp] theorem pt_zero (σ τ : ℝ) : pt σ τ 0 = σ := rfl

@[simp] theorem pt_one (σ τ : ℝ) : pt σ τ 1 = τ := rfl

/-- In `ℂ²`, a vector orthogonal to `ψ, Jψ, ψ', Jψ'` vanishes. -/
theorem eq_zero_of_inner_legFrame {ψ ψ1 : ℝ → Amb 2} (F : IsLegFrame ψ ψ1 1)
    (h1 : ∀ τ, HasDerivAt ψ (ψ1 τ) τ) (τ : ℝ) {r : Amb 2} (hr1 : ⟪r, ψ τ⟫ = 0)
    (hr2 : ⟪r, ψ1 τ⟫ = 0) (hr3 : ⟪r, J (ψ τ)⟫ = 0) (hr4 : ⟪r, J (ψ1 τ)⟫ = 0) : r = 0 := by
  have ha : ∀ s : ℝ, HasDerivAt (fun s : ℝ => s) ((fun _ : ℝ => (1 : ℝ)) s) s := fun s =>
    hasDerivAt_id' s
  have hb : ∀ s : ℝ, HasDerivAt (fun _ : ℝ => (0 : ℝ)) ((fun _ : ℝ => (0 : ℝ)) s) s := fun s =>
    hasDerivAt_const s 0
  have hcv : ∀ u : Amb 2, cv 1 0 u = u := fun u => by simp [cv]
  have d0 : dX (prof (fun s : ℝ => s) (fun _ => (0 : ℝ)) ψ) (pt 1 τ) 0 = ψ τ := by
    rw [dX_prof_zero ha hb h1, pt_one, hcv]
  have d1 : dX (prof (fun s : ℝ => s) (fun _ => (0 : ℝ)) ψ) (pt 1 τ) 1 = ψ1 τ := by
    rw [dX_prof_one ha hb h1, pt_one, pt_zero, hcv]
  have hX : IsImmersionAt (prof (fun s : ℝ => s) (fun _ => (0 : ℝ)) ψ) (pt 1 τ) :=
    isImmersionAt_prof F one_ne_zero ha hb h1 _ (by simp) (by simp)
  have hL := isLagrangianAt_prof F ha hb h1 (pt 1 τ)
  refine eq_zero_of_inner_frame hX hL (fun l => ?_) fun l => ?_
  · fin_cases l
    · exact d0 ▸ hr1
    · exact d1 ▸ hr2
  · fin_cases l
    · exact d0 ▸ hr3
    · exact d1 ▸ hr4

/-- `ψ'' = −ψ + ⟨ψ'', Jψ'⟩ Jψ'` for an arclength Legendrian curve in `S³ ⊂ ℂ²`. -/
theorem leg_second_deriv {ψ ψ1 ψ2 : ℝ → Amb 2} (F : IsLegFrame ψ ψ1 1)
    (h1 : ∀ τ, HasDerivAt ψ (ψ1 τ) τ) (h2 : ∀ τ, HasDerivAt ψ1 (ψ2 τ) τ) (τ : ℝ) :
    ψ2 τ = (-(1 : ℝ)) • ψ τ + ⟪ψ2 τ, J (ψ1 τ)⟫ • J (ψ1 τ) := by
  have hA : ⟪ψ2 τ, ψ τ⟫ = -1 := by
    have hd : HasDerivAt (fun t => ⟪ψ1 t, ψ t⟫) (⟪ψ1 τ, ψ1 τ⟫ + ⟪ψ2 τ, ψ τ⟫) τ :=
      (h2 τ).inner ℝ (h1 τ)
    rw [show (fun t => ⟪ψ1 t, ψ t⟫) = fun _ => (0 : ℝ) from funext F.orth'] at hd
    have h := hd.unique (hasDerivAt_const τ 0)
    rw [F.speed] at h
    linarith
  have hB : ⟪ψ2 τ, ψ1 τ⟫ = 0 := by
    have hd : HasDerivAt (fun t => ⟪ψ1 t, ψ1 t⟫) (⟪ψ1 τ, ψ2 τ⟫ + ⟪ψ2 τ, ψ1 τ⟫) τ :=
      (h2 τ).inner ℝ (h2 τ)
    rw [show (fun t => ⟪ψ1 t, ψ1 t⟫) = fun _ => (1 : ℝ) from funext F.speed] at hd
    have h := hd.unique (hasDerivAt_const τ 1)
    rw [real_inner_comm (ψ2 τ) (ψ1 τ)] at h
    linarith
  have hC : ⟪ψ2 τ, J (ψ τ)⟫ = 0 := by
    have hJ : HasDerivAt (fun t => J (ψ t)) (J (ψ1 τ)) τ :=
      (J.hasFDerivAt (x := ψ τ)).comp_hasDerivAt τ (h1 τ)
    have hd : HasDerivAt (fun t => ⟪ψ1 t, J (ψ t)⟫) (⟪ψ1 τ, J (ψ1 τ)⟫ + ⟪ψ2 τ, J (ψ τ)⟫) τ :=
      (h2 τ).inner ℝ hJ
    rw [show (fun t => ⟪ψ1 t, J (ψ t)⟫) = fun _ => (0 : ℝ) from funext F.leg'] at hd
    have h := hd.unique (hasDerivAt_const τ 0)
    rw [inner_self_J] at h
    linarith
  have hJ1 : ⟪J (ψ1 τ), ψ τ⟫ = 0 := by rw [real_inner_comm, F.leg]
  have hJ2 : ⟪J (ψ1 τ), ψ1 τ⟫ = 0 := inner_J_self _
  have hJ3 : ⟪J (ψ1 τ), J (ψ τ)⟫ = 0 := by rw [inner_J_J, F.orth']
  have hJ4 : ⟪J (ψ1 τ), J (ψ1 τ)⟫ = 1 := by rw [inner_J_J, F.speed]
  have h := eq_zero_of_inner_legFrame F h1 τ
    (r := ψ2 τ - ((-(1 : ℝ)) • ψ τ + ⟪ψ2 τ, J (ψ1 τ)⟫ • J (ψ1 τ)))
    (by rw [inner_sub_left, inner_add_left, real_inner_smul_left, real_inner_smul_left, hA,
      F.norm, hJ1]; ring)
    (by rw [inner_sub_left, inner_add_left, real_inner_smul_left, real_inner_smul_left, hB,
      F.orth, hJ2]; ring)
    (by rw [inner_sub_left, inner_add_left, real_inner_smul_left, real_inner_smul_left, hC,
      inner_self_J, hJ3]; ring)
    (by rw [inner_sub_left, inner_add_left, real_inner_smul_left, real_inner_smul_left,
      F.leg, hJ4]; ring)
  exact sub_eq_zero.1 h

/-! ### The potential of `z ψ` for smooth data -/

variable {a b : ℝ → ℝ} {ψ : ℝ → Amb 2}

/-- `η = ⟨ψ'', Jψ'⟩`, the derivative of the Legendrian angle. -/
def legEta (ψ : ℝ → Amb 2) (τ : ℝ) : ℝ := ⟪deriv (deriv ψ) τ, J (deriv ψ τ)⟫

theorem smooth_legEta (hψ : ContDiff ℝ ∞ ψ) : ContDiff ℝ ∞ (legEta ψ) := by
  have hJ : ContDiff ℝ ∞ fun t => J (deriv ψ t) :=
    (J : Amb 2 →L[ℝ] Amb 2).contDiff.comp (smooth_deriv hψ)
  exact (smooth_deriv (smooth_deriv hψ)).inner ℝ hJ

/-- `div(JH) = G(σ) − η'(τ)/|z(σ)|²` with `G` differentiable. -/
theorem exists_flowPot_prof_eq (ha : ContDiff ℝ ∞ a) (hb : ContDiff ℝ ∞ b)
    (hψ : ContDiff ℝ ∞ ψ) (F : IsLegFrame ψ (deriv ψ) 1) (hP : ∀ s, a s ^ 2 + b s ^ 2 ≠ 0)
    (hQ : ∀ s, deriv a s ^ 2 + deriv b s ^ 2 ≠ 0) :
    ∃ G : ℝ → ℝ, Differentiable ℝ G ∧ ∀ x : E 2, flowPot (prof a b ψ) x =
      G (x 0) - deriv (legEta ψ) (x 1) / (a (x 0) ^ 2 + b (x 0) ^ 2) := by
  have ha1 := smooth_deriv ha
  have hb1 := smooth_deriv hb
  have ha2 := smooth_deriv ha1
  have hb2 := smooth_deriv hb1
  have hPs : ContDiff ℝ ∞ fun s => a s ^ 2 + b s ^ 2 := (ha.pow 2).add (hb.pow 2)
  have hQs : ContDiff ℝ ∞ fun s => deriv a s ^ 2 + deriv b s ^ 2 := (ha1.pow 2).add (hb1.pow 2)
  have hPQpos : ∀ s, 0 < (a s ^ 2 + b s ^ 2) * (deriv a s ^ 2 + deriv b s ^ 2) := fun s =>
    mul_pos (lt_of_le_of_ne (by positivity) (hP s).symm)
      (lt_of_le_of_ne (by positivity) (hQ s).symm)
  set w : ℝ → ℝ := fun s => √((a s ^ 2 + b s ^ 2) * (deriv a s ^ 2 + deriv b s ^ 2)) with hwdef
  have hw : ContDiff ℝ ∞ w := (hPs.mul hQs).sqrt fun s => (hPQpos s).ne'
  have hw0 : ∀ s, 0 < w s := fun s => Real.sqrt_pos.2 (hPQpos s)
  have hwPQ : ∀ s, w s ^ 2 = (a s ^ 2 + b s ^ 2) * (deriv a s ^ 2 + deriv b s ^ 2) := fun s =>
    Real.sq_sqrt (hPQpos s).le
  set m : ℝ → ℝ := fun s => w s / (deriv a s ^ 2 + deriv b s ^ 2) with hmdef
  have hm : ContDiff ℝ ∞ m := hw.div hQs hQ
  have hmw : ∀ s, m s * (deriv a s ^ 2 + deriv b s ^ 2) = w s := fun s =>
    div_mul_cancel₀ _ (hQ s)
  have hm1 := smooth_deriv hm
  set α1 : ℝ → ℝ := fun s => (w s)⁻¹ * (deriv m s * deriv a s + m s * deriv (deriv a) s) -
    a s / (a s ^ 2 + b s ^ 2) with hα1def
  set α2 : ℝ → ℝ := fun s => (w s)⁻¹ * (deriv m s * deriv b s + m s * deriv (deriv b) s) -
    b s / (a s ^ 2 + b s ^ 2) with hα2def
  have hα1 : ContDiff ℝ ∞ α1 :=
    ((hw.inv fun s => (hw0 s).ne').mul ((hm1.mul ha1).add (hm.mul ha2))).sub (ha.div hPs hP)
  have hα2 : ContDiff ℝ ∞ α2 :=
    ((hw.inv fun s => (hw0 s).ne').mul ((hm1.mul hb1).add (hm.mul hb2))).sub (hb.div hPs hP)
  have hψ1 := smooth_deriv hψ
  have hη := smooth_legEta hψ
  have hp2 : ∀ τ, deriv (deriv ψ) τ = (-(1 : ℝ)) • ψ τ + legEta ψ τ • J (deriv ψ τ) := fun τ =>
    leg_second_deriv F (hasDerivAt_of_smooth hψ) (hasDerivAt_of_smooth hψ1) τ
  have hH := meanCurv_prof (η := legEta ψ) F one_pos (hasDerivAt_of_smooth ha)
    (hasDerivAt_of_smooth hb) (hasDerivAt_of_smooth ha1) (hasDerivAt_of_smooth hb1)
    (hasDerivAt_of_smooth hψ) (hasDerivAt_of_smooth hψ1) hp2 (hasDerivAt_of_smooth hw) hw0 hwPQ
    (hasDerivAt_of_smooth hm) hmw
  have hpot := flowPot_prof (η := legEta ψ) (α1 := α1) (α2 := α2) F one_ne_zero
    (hasDerivAt_of_smooth ha) (hasDerivAt_of_smooth hb) (hasDerivAt_of_smooth hψ)
    (hasDerivAt_of_smooth hψ1) hp2 hP hQ hH (hasDerivAt_of_smooth hα1) (hasDerivAt_of_smooth hα2)
    (hasDerivAt_of_smooth hη)
  refine ⟨fun s => (deriv α1 s * deriv b s - deriv α2 s * deriv a s) /
      (deriv a s ^ 2 + deriv b s ^ 2) + (α1 s * b s - α2 s * a s) / (a s ^ 2 + b s ^ 2), ?_,
    fun x => ?_⟩
  · have hc : ContDiff ℝ ∞ fun s => (deriv α1 s * deriv b s - deriv α2 s * deriv a s) /
        (deriv a s ^ 2 + deriv b s ^ 2) + (α1 s * b s - α2 s * a s) / (a s ^ 2 + b s ^ 2) :=
      ((((smooth_deriv hα1).mul hb1).sub ((smooth_deriv hα2).mul ha1)).div hQs hQ).add
        (((hα1.mul hb).sub (hα2.mul ha)).div hPs hP)
    exact hc.differentiable (by simp)
  · rw [hpot x, one_mul]

/-- If `zψ` is a soliton, the Legendrian angle of `ψ` has vanishing third derivative: `η'' = 0`. -/
theorem deriv_deriv_legEta_eq_zero (ha : ContDiff ℝ ∞ a) (hb : ContDiff ℝ ∞ b)
    (hψ : ContDiff ℝ ∞ ψ) (F : IsLegFrame ψ (deriv ψ) 1) (hP : ∀ s, a s ^ 2 + b s ^ 2 ≠ 0)
    (hQ : ∀ s, deriv a s ^ 2 + deriv b s ^ 2 ≠ 0) {c : ℝ}
    (hS : IsShrinkerOn (prof a b ψ) c Set.univ) (τ : ℝ) : deriv (deriv (legEta ψ)) τ = 0 := by
  obtain ⟨G, hG, hpot⟩ := exists_flowPot_prof_eq ha hb hψ F hP hQ
  have hη1 := smooth_deriv (smooth_legEta hψ)
  have hfun : flowPot (prof a b ψ) =
      fun y : E 2 => G (y 0) - deriv (legEta ψ) (y 1) / (a (y 0) ^ 2 + b (y 0) ^ 2) :=
    funext hpot
  have h := ((shrinker_prof_iff F one_ne_zero (hasDerivAt_of_smooth ha) (hasDerivAt_of_smooth hb)
    (hasDerivAt_of_smooth hψ) (pt 0 τ) (hP _) (hQ _) c).1 (hS (pt 0 τ) (Set.mem_univ _))).2
  have h0 : HasFDerivAt (fun y : E 2 => y 0) (EuclideanSpace.proj 0 : E 2 →L[ℝ] ℝ) (pt 0 τ) :=
    (EuclideanSpace.proj (0 : Fin 2) : E 2 →L[ℝ] ℝ).hasFDerivAt
  have h1 : HasFDerivAt (fun y : E 2 => y 1) (EuclideanSpace.proj 1 : E 2 →L[ℝ] ℝ) (pt 0 τ) :=
    (EuclideanSpace.proj (1 : Fin 2) : E 2 →L[ℝ] ℝ).hasFDerivAt
  have hPd : HasDerivAt (fun s => a s ^ 2 + b s ^ 2)
      (2 * a 0 ^ 1 * deriv a 0 + 2 * b 0 ^ 1 * deriv b 0) (0 : ℝ) :=
    ((hasDerivAt_of_smooth ha 0).pow 2).add ((hasDerivAt_of_smooth hb 0).pow 2)
  have hGd : HasDerivAt G (deriv G 0) (pt 0 τ 0) := (hG 0).hasDerivAt
  have hEd : HasDerivAt (deriv (legEta ψ)) (deriv (deriv (legEta ψ)) τ) (pt 0 τ 1) :=
    hasDerivAt_of_smooth hη1 τ
  have hPd' : HasDerivAt (fun s => (a s ^ 2 + b s ^ 2)⁻¹)
      (-(2 * a 0 ^ 1 * deriv a 0 + 2 * b 0 ^ 1 * deriv b 0) / (a 0 ^ 2 + b 0 ^ 2) ^ 2)
      (pt 0 τ 0) := hPd.inv (hP 0)
  have hGf := hGd.comp_hasFDerivAt (pt 0 τ) h0
  have hEf := hEd.comp_hasFDerivAt (pt 0 τ) h1
  have hPf := hPd'.comp_hasFDerivAt (pt 0 τ) h0
  have hne : a (pt 0 τ 0) ^ 2 + b (pt 0 τ 0) ^ 2 ≠ 0 := hP _
  have hf : HasFDerivAt
      (fun y : E 2 => G (y 0) - deriv (legEta ψ) (y 1) / (a (y 0) ^ 2 + b (y 0) ^ 2)) _
      (pt 0 τ) := hGf.sub (hEf.mul hPf)
  rw [hfun, pd, hf.fderiv] at h
  simp only [_root_.sub_apply, _root_.smul_apply, PiLp.proj_apply, e_one_zero, e_one_one,
    smul_eq_mul, mul_zero, mul_one, zero_sub, pt_zero, pt_one, sub_zero] at h
  have hP0 := hP 0
  field_simp at h
  simpa [hP0] using h

/-- For a periodic `ψ` and a soliton `zψ`, `η` is constant. -/
theorem legEta_const (ha : ContDiff ℝ ∞ a) (hb : ContDiff ℝ ∞ b)
    (hψ : ContDiff ℝ ∞ ψ) (F : IsLegFrame ψ (deriv ψ) 1) (hP : ∀ s, a s ^ 2 + b s ^ 2 ≠ 0)
    (hQ : ∀ s, deriv a s ^ 2 + deriv b s ^ 2 ≠ 0) {c : ℝ}
    (hS : IsShrinkerOn (prof a b ψ) c Set.univ) {L : ℝ} (hL : L ≠ 0)
    (hper : ∀ τ, ψ (τ + L) = ψ τ) (τ : ℝ) : legEta ψ τ = legEta ψ 0 := by
  have hη := smooth_legEta hψ
  have hη1 := smooth_deriv hη
  have h2 := deriv_deriv_legEta_eq_zero ha hb hψ F hP hQ hS
  have hk : ∀ t, deriv (legEta ψ) t = deriv (legEta ψ) 0 := fun t =>
    is_const_of_deriv_eq_zero (hη1.differentiable (by simp)) h2 t 0
  have hgd : ∀ t, HasDerivAt (fun t => legEta ψ t - deriv (legEta ψ) 0 * t) 0 t := fun t => by
    have h := (hasDerivAt_of_smooth hη t).sub ((hasDerivAt_id' t).const_mul (deriv (legEta ψ) 0))
    rw [hk t, mul_one, sub_self] at h
    exact h
  have hg : ∀ t s, legEta ψ t - deriv (legEta ψ) 0 * t = legEta ψ s - deriv (legEta ψ) 0 * s :=
    is_const_of_deriv_eq_zero (fun t => (hgd t).differentiableAt) fun t => (hgd t).deriv
  have hperη : legEta ψ (0 + L) = legEta ψ 0 := by
    have hp1 := deriv_periodic hper
    have hp2 := deriv_periodic hp1
    rw [legEta, legEta, hp1, hp2]
  have hk0 : deriv (legEta ψ) 0 = 0 := by
    have h := hg (0 + L) 0
    rw [hperη, zero_add, mul_zero] at h
    have h' : deriv (legEta ψ) 0 * L = 0 := by linarith
    exact (mul_eq_zero.1 h').resolve_right hL
  have h := hg τ 0
  rw [hk0] at h
  linarith

end Whitney
