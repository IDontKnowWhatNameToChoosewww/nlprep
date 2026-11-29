import Whitney.Immersion

/-!
# The shrinker criterion

For a Lagrangian immersion `X : ℝⁿ → ℂⁿ` (half-dimensional) and any `c : ℝ`, at each point

`J∇div(JH) = −c X^⊥  ⟺  ∂ₗ div(JH) = 2c λ₀(∂ₗX)` for all `l`,

i.e. `d div(JH) = 2c X*λ₀` (Lemma "shrinker criterion"). The forward direction is
`pd_flowPot_of_shrinker` and needs no dimension hypothesis. The converse uses that `∂ᵢX, J∂ᵢX` span `ℂⁿ`,
so that `J(v^⊥) = (Jv)^⊤`.

More generally (`soliton_iff`), for any vector `V`: `J∇div(JH) = V^⊥ ⟺ ∂ₗ div(JH) = −⟨JV, ∂ₗX⟩`.
-/

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {X : EI ι → AmbI ι} {x : EI ι}

theorem lift_smul {ν : Type*} [Fintype ν] {X : EI ι → AmbI ν} {x : EI ι} (c : ℝ) (a : ι → ℝ) :
    lift X x (fun i => c * a i) = c • lift X x a := by
  simp only [lift, Finset.smul_sum, smul_smul]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  congr 1
  ring

theorem lift_neg {ν : Type*} [Fintype ν] {X : EI ι → AmbI ν} {x : EI ι} (a : ι → ℝ) :
    lift X x (fun i => -a i) = -lift X x a := by
  have h := lift_smul (X := X) (x := x) (-1) a
  simpa using h

/-- For a Lagrangian immersion of half dimension, a vector orthogonal to all `∂ᵢX` and all `J∂ᵢX`
vanishes. -/
theorem eq_zero_of_inner_frame (hX : IsImmersionAt X x) (hL : IsLagrangianAt X x) {r : AmbI ι}
    (h1 : ∀ l, ⟪r, dX X x l⟫ = 0) (h2 : ∀ l, ⟪r, J (dX X x l)⟫ = 0) : r = 0 := by
  have hL' : ∀ i j, ⟪J (dX X x i), dX X x j⟫ = 0 := hL
  set f : ι ⊕ ι → AmbI ι := Sum.elim (dX X x) fun l => J (dX X x l) with hf
  have hli : LinearIndependent ℝ f := by
    refine Fintype.linearIndependent_iff.2 fun g hg => ?_
    rw [Fintype.sum_sum_type] at hg
    simp only [hf, Sum.elim_inl, Sum.elim_inr] at hg
    have hg' : (∑ i, g (Sum.inl i) • dX X x i) + J (∑ i, g (Sum.inr i) • dX X x i) = 0 := by
      rw [map_sum]
      simpa only [map_smul] using hg
    have hJ : ⟪J (∑ i, g (Sum.inr i) • dX X x i), ∑ i, g (Sum.inl i) • dX X x i⟫ = 0 := by
      simp only [map_sum, map_smul, sum_inner, inner_sum, real_inner_smul_left,
        real_inner_smul_right, hL', mul_zero, Finset.sum_const_zero]
    have hu : ∑ i, g (Sum.inl i) • dX X x i = 0 := by
      have h : ⟪(∑ i, g (Sum.inl i) • dX X x i) + J (∑ i, g (Sum.inr i) • dX X x i),
          ∑ i, g (Sum.inl i) • dX X x i⟫ = 0 := by rw [hg', inner_zero_left]
      rw [inner_add_left, hJ, add_zero] at h
      exact inner_self_eq_zero.1 h
    have hw : ∑ i, g (Sum.inr i) • dX X x i = 0 := by
      rw [hu, zero_add] at hg'
      have h := congrArg J hg'
      rw [J_J, map_zero] at h
      exact neg_eq_zero.1 h
    have ha := Fintype.linearIndependent_iff.1 hX _ hu
    have hb := Fintype.linearIndependent_iff.1 hX _ hw
    rintro (i | i)
    · exact ha i
    · exact hb i
  have hspan : Submodule.span ℝ (Set.range f) = ⊤ :=
    hli.span_eq_top_of_card_eq_finrank' (by simp)
  have hr : r ∈ Submodule.span ℝ (Set.range f) := by rw [hspan]; trivial
  obtain ⟨c, hc⟩ := (Submodule.mem_span_range_iff_exists_fun ℝ).1 hr
  have h : ⟪r, r⟫ = 0 := by
    have h' : ⟪∑ i, c i • f i, r⟫ = 0 := by
      rw [sum_inner]
      refine Finset.sum_eq_zero fun i _ => ?_
      rw [real_inner_smul_left, real_inner_comm]
      rcases i with i | i
      · simp only [hf, Sum.elim_inl, h1, mul_zero]
      · simp only [hf, Sum.elim_inr, h2, mul_zero]
    rwa [hc] at h'
  exact inner_self_eq_zero.1 h

/-- On a Lagrangian immersion of half dimension, `J((Jv)^⊤) = −v^⊥`. -/
theorem J_proj_J (hX : IsImmersionAt X x) (hL : IsLagrangianAt X x) (v : AmbI ι) :
    J (proj X x (J v)) = -perp X x v := by
  have hL' : ∀ i j, ⟪J (dX X x i), dX X x j⟫ = 0 := hL
  have h : J (proj X x (J v)) + perp X x v = 0 := by
    refine eq_zero_of_inner_frame hX hL (fun l => ?_) fun l => ?_
    · rw [inner_add_left, perp, inner_sub_left, inner_proj_dX hX, proj_eq_lift,
        inner_J_lift_dX hL]
      ring
    · have h3 : ⟪proj X x v, J (dX X x l)⟫ = 0 := by
        have h := inner_J_left (proj X x v) (dX X x l)
        rw [proj_eq_lift, inner_J_lift_dX hL] at h
        rw [proj_eq_lift]
        linarith
      have h4 := inner_J_left v (dX X x l)
      rw [inner_add_left, inner_J_J, inner_proj_dX hX, perp, inner_sub_left, h3]
      linarith
  exact eq_neg_of_add_eq_zero_left h

/-- **Soliton criterion.** For a Lagrangian immersion of half dimension and any vector `V`:
`J∇div(JH) = V^⊥` at `x` iff `∂ₗ div(JH) = −⟨JV, ∂ₗX⟩` for every `l`. -/
theorem soliton_iff (hX : IsImmersionAt X x) (hL : IsLagrangianAt X x) (V : AmbI ι) :
    flowVel X x = perp X x V ↔ ∀ l, pd (flowPot X) l x = -⟪J V, dX X x l⟫ := by
  constructor
  · intro hS l
    have hT : tgrad X (flowPot X) x = -J (perp X x V) := by
      have h := congrArg J hS
      rw [flowVel, J_J] at h
      rw [← h, neg_neg]
    rw [← inner_tgrad_dX hX, hT, inner_neg_left, perp, map_sub, inner_sub_left, proj_eq_lift,
      inner_J_lift_dX hL, sub_zero]
  · intro h
    have hT : tgrad X (flowPot X) x = -proj X x (J V) := by
      rw [tgrad_eq_lift, proj_eq_lift, ← lift_neg]
      congr 1
      funext l
      exact h l
    rw [flowVel, hT, map_neg, J_proj_J hX hL, neg_neg]

/-- **Shrinker criterion.** For a Lagrangian immersion of half dimension and `c : ℝ`:
`J∇div(JH) = −c X^⊥` at `x` iff `∂ₗ div(JH) = 2c λ₀(∂ₗX)` for every `l`, i.e.
`d div(JH) = 2c X*λ₀`. -/
theorem shrinker_iff (hX : IsImmersionAt X x) (hL : IsLagrangianAt X x) (c : ℝ) :
    flowVel X x = -c • perp X x (X x) ↔
      ∀ l, pd (flowPot X) l x = 2 * c * lam0 (X x) (dX X x l) := by
  have hp : -c • perp X x (X x) = perp X x (-c • X x) := by
    have hl : proj X x (-c • X x) = -c • proj X x (X x) := by
      rw [proj_eq_lift, proj_eq_lift, ← lift_smul]
      congr 1
      funext i
      rw [real_inner_smul_left]
    rw [perp, perp, hl, smul_sub]
  rw [hp, soliton_iff hX hL]
  refine forall_congr' fun l => ?_
  rw [map_smul, real_inner_smul_left, lam0]
  constructor <;> intro h <;> rw [h] <;> ring

end Whitney
