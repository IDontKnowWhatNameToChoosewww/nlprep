import Whitney.Invariants
import Whitney.Noncongruence
import Mathlib.Analysis.Calculus.MeanValue

/-!
# Proposition 2(iii) of Chen–Warren: tori and their dilations are not exactly symplectomorphic

Uniqueness of primitives up to a constant, reparametrization invariance of primitives and of the set of
primitive differences, finiteness and positivity of `𝒜` for the tori, and the conclusion: for `r > 0`,
`r ≠ 1`, no exact symplectomorphism of `ℂ²` (`Φ*λ₀ = λ₀ + dS`), composed with a reparametrization,
carries `F_{N;m₁,m₂}` to `r F_{N;m₁,m₂}`.
-/

set_option autoImplicit false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

/-- A linear map on `E k` is the sum over the basis vectors. -/
theorem es_expand {k : ℕ} {G : Type*} [NormedAddCommGroup G] [NormedSpace ℝ G] (L : E k →L[ℝ] G)
    (v : E k) : L v = ∑ i, v i • L (e i) := by
  conv_lhs => rw [← (EuclideanSpace.basisFun (Fin k) ℝ).sum_repr v]
  simp [map_sum]

/-- Primitives of the same map differ by a constant (`E k` is connected). -/
theorem IsPrimitive.eq_add_const {k N : ℕ} {X : E k → Amb N} {f f' : E k → ℝ} (hf : IsPrimitive X f)
    (hf' : IsPrimitive X f') (hfd : Differentiable ℝ f) (hfd' : Differentiable ℝ f') :
    ∃ C : ℝ, ∀ y, f' y = f y + C := by
  have hder : ∀ y, fderiv ℝ (fun y => f' y - f y) y = 0 := by
    intro y
    ext v
    rw [fderiv_fun_sub (hfd' y) (hfd y)]
    rw [ContinuousLinearMap.sub_apply]
    simp only [ContinuousLinearMap.zero_apply]
    rw [es_expand (fderiv ℝ f' y) v, es_expand (fderiv ℝ f y) v]
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_eq_zero fun i _ => ?_
    have h1 : fderiv ℝ f' y (e i) = fderiv ℝ f y (e i) := by
      have := hf' y i
      have h2 := hf y i
      simp only [pd] at this h2
      rw [this, h2]
    rw [h1]
    simp
  have hc : ∀ y, (fun y => f' y - f y) y = (fun y => f' y - f y) 0 :=
    fun y => is_const_of_fderiv_eq_zero (hfd'.sub hfd) hder y 0
  refine ⟨f' 0 - f 0, fun y => ?_⟩
  have := hc y
  simp only at this
  linarith

theorem es_lam0_fderiv {k N : ℕ} (X : E k → Amb N) (x w : E k) (z : Amb N) :
    lam0 z (fderiv ℝ X x w) = ∑ j, w j * lam0 z (fderiv ℝ X x (e j)) := by
  rw [es_expand (fderiv ℝ X x) w]
  simp [lam0, inner_sum, inner_smul_right, Finset.sum_div, mul_div_assoc]

/-- Primitives pull back under reparametrization. -/
theorem IsPrimitive.comp_reparam {k N : ℕ} {X : E k → Amb N} {f : E k → ℝ} (h : IsPrimitive X f)
    (hX : Differentiable ℝ X) (hfd : Differentiable ℝ f) {ψ : E k → E k} (hψ : Differentiable ℝ ψ) :
    IsPrimitive (X ∘ ψ) (f ∘ ψ) := by
  intro y i
  have h1 : pd (f ∘ ψ) i y = fderiv ℝ f (ψ y) (fderiv ℝ ψ y (e i)) := by
    rw [pd, fderiv_comp y (hfd (ψ y)) (hψ y)]
    rfl
  have h2 : dX (X ∘ ψ) y i = fderiv ℝ X (ψ y) (fderiv ℝ ψ y (e i)) := by
    rw [dX, fderiv_comp y (hX (ψ y)) (hψ y)]
    rfl
  rw [h1, h2]
  show _ = lam0 (X (ψ y)) _
  rw [es_lam0_fderiv X (ψ y) _ (X (ψ y)), es_expand (fderiv ℝ f (ψ y))]
  refine Finset.sum_congr rfl fun j _ => ?_
  have := h (ψ y) j
  simp only [pd] at this
  rw [smul_eq_mul, this]
  rfl

theorem primDiffs_reparam {k N : ℕ} (X : E k → Amb N) (f : E k → ℝ) {ψ : E k → E k}
    (hψ : Function.Surjective ψ) : primDiffs (X ∘ ψ) (f ∘ ψ) = primDiffs X f := by
  ext d
  constructor
  · rintro ⟨x, y, hxy, rfl⟩
    exact ⟨ψ x, ψ y, hxy, rfl⟩
  · rintro ⟨x, y, hxy, rfl⟩
    obtain ⟨x', rfl⟩ := hψ x
    obtain ⟨y', rfl⟩ := hψ y
    exact ⟨x', y', hxy, rfl⟩

theorem primDiffs_add_const {k N : ℕ} (X : E k → Amb N) (f : E k → ℝ) (C : ℝ) :
    primDiffs X (fun y => f y + C) = primDiffs X f := by
  ext d
  simp only [primDiffs, Set.mem_setOf_eq]
  refine exists_congr fun x => exists_congr fun y => and_congr_right fun _ => ?_
  have : f x + C - (f y + C) = f x - f y := by ring
  rw [this]

theorem es_differentiable_heightN (N : ℕ) : Differentiable ℝ (heightN N) := by
  have h : Differentiable ℝ (fun x : E 2 => x 0) :=
    (EuclideanSpace.proj (0 : Fin 2) : E 2 →L[ℝ] ℝ).differentiable
  exact (differentiable_const _).mul (Real.differentiable_sin.comp h)

theorem bddAbove_primDiffs_torusN {N : ℕ} (hN : 0 < N) (m₁ m₂ : ℝ) :
    BddAbove (primDiffs (torusN N m₁ m₂) (fun y => heightN N y / 2)) := by
  have hP : 0 ≤ PN N := Real.sqrt_nonneg _
  refine ⟨PN N, ?_⟩
  rintro d ⟨x, y, -, rfl⟩
  have hb : ∀ z : E 2, |heightN N z / 2| ≤ PN N / 2 := by
    intro z
    unfold heightN
    rw [abs_div, abs_mul, abs_of_nonneg hP]
    have := Real.abs_sin_le_one (z 0)
    have h2 : |(2 : ℝ)| = 2 := abs_of_pos two_pos
    rw [h2]
    nlinarith
  have := abs_sub (heightN N x / 2) (heightN N y / 2)
  have h3 := hb x
  have h4 := hb y
  have h5 : |heightN N y / 2| = |heightN N y / 2| := rfl
  have := abs_sub_le_iff.mpr (⟨by linarith [(abs_le.mp h3).2, (abs_le.mp h4).1],
    by linarith [(abs_le.mp h3).1, (abs_le.mp h4).2]⟩ :
      heightN N x / 2 - heightN N y / 2 ≤ PN N ∧ heightN N y / 2 - heightN N x / 2 ≤ PN N)
  exact abs_sub_le_iff.mpr ⟨by linarith [(abs_le.mp h3).2, (abs_le.mp h4).1],
    by linarith [(abs_le.mp h3).1, (abs_le.mp h4).2]⟩

theorem primInv_torusN_pos {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    0 < primInv (torusN N m₁ m₂) (fun y => heightN N y / 2) := by
  obtain ⟨-, d, hd, hpos⟩ := torusN_primDiff_pos hN hm₁ hm₂
  exact lt_of_lt_of_le hpos (le_csSup (bddAbove_primDiffs_torusN hN m₁ m₂) hd)

/-- **Proposition 2(iii).** For `r > 0`, `r ≠ 1`, no exact symplectomorphism `Φ` of `ℂ²` (`Φ*λ₀ = λ₀ + dS`),
composed with any surjective reparametrization `ψ`, carries `F_{N;m₁,m₂}` to `r F_{N;m₁,m₂}`. -/
theorem torusN_not_exact_symplectic_dilate {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    {r : ℝ} (hr : 0 < r) (hr1 : r ≠ 1) :
    ¬ ∃ (Φ : Amb 2 → Amb 2) (S : Amb 2 → ℝ) (ψ : E 2 → E 2),
      Function.Injective Φ ∧ (∀ z, DifferentiableAt ℝ Φ z) ∧ (∀ z, DifferentiableAt ℝ S z) ∧
      (∀ z v, lam0 (Φ z) (fderiv ℝ Φ z v) = lam0 z v + fderiv ℝ S z v) ∧
      Differentiable ℝ ψ ∧ Function.Surjective ψ ∧
      ∀ y, Φ (torusN N m₁ m₂ y) = r • torusN N m₁ m₂ (ψ y) := by
  rintro ⟨Φ, S, ψ, hinj, hΦ, hS, hlam, hψ, hsurj, hmap⟩
  set F := torusN N m₁ m₂ with hF
  set f : E 2 → ℝ := fun y => heightN N y / 2 with hfdef
  have hFd : Differentiable ℝ F :=
    (nc_contDiff_torusN hN m₁ m₂).differentiable (by simp)
  have hfd : Differentiable ℝ f := by
    show Differentiable ℝ (fun y => heightN N y / 2)
    have h : (fun y => heightN N y / 2) = fun y => heightN N y * 2⁻¹ := by
      funext y; rw [div_eq_mul_inv]
    rw [h]
    exact (es_differentiable_heightN N).mul_const _
  have hprim : IsPrimitive F f := (torusN_primDiff_pos hN hm₁ hm₂).1
  have hΦF : Φ ∘ F = (r • F) ∘ ψ := funext hmap
  have P1 := hprim.comp hΦ hS (fun y => hFd y) (fun y => hfd y) hlam
  have hP2 : IsPrimitive (r • F) (fun y => r ^ 2 * f y) := hprim.smul (fun y => hFd y) r
  have hrF : Differentiable ℝ (r • F) := hFd.const_smul r
  have hrf : Differentiable ℝ (fun y => r ^ 2 * f y) := hfd.const_mul _
  have P2 := hP2.comp_reparam hrF hrf hψ
  rw [hΦF] at P1
  have hSF : Differentiable ℝ (fun y => S (F y)) := fun y => (hS (F y)).comp y (hFd y)
  obtain ⟨C, hC⟩ := P1.eq_add_const P2 (hfd.add hSF) (hrf.comp hψ)
  have hfun : (fun y => f y + S (F y)) = fun y => ((fun y => r ^ 2 * f y) ∘ ψ) y + (-C) := by
    funext y
    have := hC y
    linarith
  have hA : primDiffs F f = primDiffs (Φ ∘ F) (fun y => f y + S (F y)) :=
    (primDiffs_comp F f hinj S).symm
  have hset : primDiffs (r • F) (fun y => r ^ 2 * f y) = primDiffs F f := by
    rw [hA, hfun, primDiffs_add_const, hΦF, primDiffs_reparam _ _ hsurj]
  have hinv : r ^ 2 * primInv F f = primInv F f := by
    rw [← primInv_smul F f hr.ne']
    unfold primInv
    rw [hset]
  have hpos := primInv_torusN_pos hN hm₁ hm₂
  have h1 : r ^ 2 = 1 := by
    have : (r ^ 2 - 1) * primInv F f = 0 := by linarith
    rcases mul_eq_zero.mp this with h | h
    · linarith
    · exact absurd h hpos.ne'
  have : r = 1 := by nlinarith
  exact hr1 this

/-- info: 'Whitney.IsPrimitive.eq_add_const' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms IsPrimitive.eq_add_const

/-- info: 'Whitney.IsPrimitive.comp_reparam' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms IsPrimitive.comp_reparam

/-- info: 'Whitney.primInv_torusN_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms primInv_torusN_pos

/-- info: 'Whitney.torusN_not_exact_symplectic_dilate' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_not_exact_symplectic_dilate

end Whitney
