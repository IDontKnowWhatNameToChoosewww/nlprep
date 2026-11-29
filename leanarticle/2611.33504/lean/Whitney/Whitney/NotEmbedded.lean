import Whitney.WhitneyProduct
import Whitney.Theorem1
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Data.Fintype.Pi

/-!
# Corollary 1 (Chen–Warren): products of Whitney spheres are not embedded

The Whitney sphere `Sⁿ = {(u, s) : ‖u‖² + s² = 1}` is mapped by `W(u, s) = (1 + is)u/(1 + s²)`
(`whitneyMap`) and both poles `(0, ±1)` go to the origin, so `W` is not injective. For a finite family
`n : κ → ℕ`, scales `a k > 0`, the product of spheres is formalized as the subtype
`ne_Prod n = Π k, {p : E (n k) × ℝ // ‖p.1‖² + p.2² = 1}` and the product map as
`ne_prodMap a p = fun k => a k • whitneyMap (p k).1.1 (p k).1.2`. The preimage of `0` consists exactly of
the tuples of poles, so has `2 ^ #κ` elements, and the map is not injective when `κ` is nonempty.
-/

set_option autoImplicit false

open Real

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

/-- The sphere `{(u, s) : ‖u‖² + s² = 1} ⊂ E n × ℝ`. -/
abbrev ne_Sph (n : ℕ) : Type := {p : E n × ℝ // ‖p.1‖ ^ 2 + p.2 ^ 2 = 1}

/-- The product of spheres. -/
abbrev ne_Prod {κ : Type*} (n : κ → ℕ) : Type _ := Π k, ne_Sph (n k)

/-- The product of scaled Whitney maps. -/
def ne_prodMap {κ : Type*} {n : κ → ℕ} (a : κ → ℝ) (p : ne_Prod n) : Π k, Amb (n k) :=
  fun k => a k • whitneyMap (p k).1.1 (p k).1.2

theorem whitneyMap_pole {n : ℕ} (s : ℝ) (hs : s ^ 2 = 1) : whitneyMap (0 : E n) s = 0 := by
  have : (1 : ℝ) + s ^ 2 ≠ 0 := by rw [hs]; norm_num
  simp [whitneyMap, cv, map_zero, smul_zero]

theorem whitneyMap_zero_iff {n : ℕ} (u : E n) (s : ℝ) : whitneyMap u s = 0 → u = 0 := by
  intro h
  ext j
  have h1 := congrArg (fun v : Amb n => v (Sum.inl j)) h
  have hs : (1 : ℝ) + s ^ 2 ≠ 0 := by positivity
  simp [whitneyMap, cv] at h1
  simpa [hs] using h1

/-- On the sphere, `W(u, s) = 0` iff `(u, s)` is a pole `(0, ±1)`. -/
theorem whitneyMap_eq_zero_iff {n : ℕ} (u : E n) (s : ℝ) (h : ‖u‖ ^ 2 + s ^ 2 = 1) :
    whitneyMap u s = 0 ↔ u = 0 ∧ (s = 1 ∨ s = -1) := by
  constructor
  · intro hw
    have hu := whitneyMap_zero_iff u s hw
    subst hu
    refine ⟨rfl, ?_⟩
    have : s ^ 2 = 1 := by simpa using h
    have h2 : (s - 1) * (s + 1) = 0 := by nlinarith
    rcases mul_eq_zero.mp h2 with h3 | h3
    · left; linarith
    · right; linarith
  · rintro ⟨rfl, hs⟩
    exact whitneyMap_pole s (by rcases hs with rfl | rfl <;> norm_num)


variable {κ : Type*} {n : κ → ℕ}

/-- The point of the product of spheres whose `k`-th coordinate is the pole `(0, ±1)` chosen by `b k`. -/
def ne_pole (n : κ → ℕ) (b : κ → Bool) : ne_Prod n := fun k =>
  ⟨(0, if b k then 1 else -1), by split_ifs <;> simp⟩

theorem ne_prodMap_pole (a : κ → ℝ) (b : κ → Bool) : ne_prodMap a (ne_pole n b) = 0 := by
  funext k
  have : (if b k then (1 : ℝ) else -1) ^ 2 = 1 := by split_ifs <;> norm_num
  simp only [ne_prodMap, ne_pole, Pi.zero_apply]
  rw [whitneyMap_pole _ this, smul_zero]

theorem ne_pole_injective : Function.Injective (ne_pole n) := by
  intro b b' h
  funext k
  have h1 := congrArg (fun p : ne_Prod n => (p k).1.2) h
  simp only [ne_pole] at h1
  cases hb : b k <;> cases hb' : b' k <;> simp [hb, hb'] at h1 ⊢ <;> norm_num at h1

/-- The zeros of the product map are exactly the tuples of poles. -/
theorem ne_prodMap_eq_zero_iff [Finite κ] {a : κ → ℝ} (ha : ∀ k, 0 < a k) (p : ne_Prod n) :
    ne_prodMap a p = 0 ↔ ∃ b, p = ne_pole n b := by
  constructor
  · intro h
    have hk : ∀ k, ∃ c : Bool, p k = (ne_pole n (fun _ => c) k) := by
      intro k
      have h0 : a k • whitneyMap (p k).1.1 (p k).1.2 = 0 := congrFun h k
      have h1 : whitneyMap (p k).1.1 (p k).1.2 = 0 := by
        rcases smul_eq_zero.mp h0 with h2 | h2
        · exact absurd h2 (ha k).ne'
        · exact h2
      obtain ⟨hu, hs⟩ := (whitneyMap_eq_zero_iff _ _ (p k).2).mp h1
      rcases hs with hs | hs
      · exact ⟨true, Subtype.ext (Prod.ext hu (by simpa [ne_pole] using hs))⟩
      · exact ⟨false, Subtype.ext (Prod.ext hu (by simpa [ne_pole] using hs))⟩
    choose c hc using hk
    exact ⟨c, funext fun k => by simpa [ne_pole] using hc k⟩
  · rintro ⟨b, rfl⟩
    exact ne_prodMap_pole a b

/-- **Corollary 1 (non-embeddedness).** For positive scales `a k`, the preimage of `0` under the product of
scaled Whitney maps on the product of spheres has exactly `2 ^ #κ` points. -/
theorem ne_card_zero_set [Fintype κ] {a : κ → ℝ} (ha : ∀ k, 0 < a k) :
    Nat.card {p : ne_Prod n // ne_prodMap a p = 0} = 2 ^ Fintype.card κ := by
  have e : (κ → Bool) ≃ {p : ne_Prod n // ne_prodMap a p = 0} :=
    Equiv.ofBijective (fun b => ⟨ne_pole n b, ne_prodMap_pole a b⟩)
      ⟨fun b b' h => ne_pole_injective (congrArg Subtype.val h), fun ⟨p, hp⟩ => by
        obtain ⟨b, rfl⟩ := (ne_prodMap_eq_zero_iff ha p).mp hp
        exact ⟨b, rfl⟩⟩
  rw [← Nat.card_congr e, Nat.card_fun]
  simp

/-- The product of Whitney spheres is not injective (hence not embedded) when `κ` is nonempty. -/
theorem ne_not_injective [Nonempty κ] (a : κ → ℝ) :
    ¬ Function.Injective (ne_prodMap (n := n) a) := by
  intro hinj
  obtain ⟨k⟩ := ‹Nonempty κ›
  have h := hinj ((ne_prodMap_pole a (fun _ => true)).trans (ne_prodMap_pole a (fun _ => false)).symm)
  have h1 := congrArg (fun p : ne_Prod n => (p k).1.2) h
  simp [ne_pole] at h1
  norm_num at h1

/-- One Whitney sphere: the poles are the only preimages of `0`, and they are distinct. -/
theorem ne_whitney_sphere_not_injective (n : ℕ) :
    ¬ Set.InjOn (fun p : E n × ℝ => whitneyMap p.1 p.2) {p | ‖p.1‖ ^ 2 + p.2 ^ 2 = 1} := by
  intro h
  have m1 : ((0 : E n), (1 : ℝ)) ∈ {p : E n × ℝ | ‖p.1‖ ^ 2 + p.2 ^ 2 = 1} := by
    show ‖(0 : E n)‖ ^ 2 + (1 : ℝ) ^ 2 = 1
    simp
  have m2 : ((0 : E n), (-1 : ℝ)) ∈ {p : E n × ℝ | ‖p.1‖ ^ 2 + p.2 ^ 2 = 1} := by
    show ‖(0 : E n)‖ ^ 2 + (-1 : ℝ) ^ 2 = 1
    simp
  have e : whitneyMap ((0 : E n), (1 : ℝ)).1 ((0 : E n), (1 : ℝ)).2
      = whitneyMap ((0 : E n), (-1 : ℝ)).1 ((0 : E n), (-1 : ℝ)).2 :=
    (whitneyMap_pole (n := n) 1 (by norm_num)).trans (whitneyMap_pole (n := n) (-1) (by norm_num)).symm
  have h3 := h m1 m2 e
  have h2 : (1 : ℝ) = -1 := congrArg Prod.snd h3
  norm_num at h2

/-- info: 'Whitney.whitneyMap_eq_zero_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms whitneyMap_eq_zero_iff
/-- info: 'Whitney.ne_card_zero_set' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms ne_card_zero_set
/-- info: 'Whitney.ne_not_injective' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms ne_not_injective
/-- info: 'Whitney.ne_whitney_sphere_not_injective' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms ne_whitney_sphere_not_injective

end Whitney
