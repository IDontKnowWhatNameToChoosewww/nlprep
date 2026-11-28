import Mathlib

/-!
A stand-in for someone else's autoformalization output: six declarations that
claim to formalize statements of one paper, and one helper lemma.  Deliberately
no `\label`, no sentence id, no paper path -- exactly what a Lean repository
usually carries.  The comments name the printed numbers a reader would see.
-/

/- Theorem A -/
theorem theorem_A {R : Type*} [CommRing R] (I : Ideal R) (h : I.IsMaximal) :
    I ≠ ⊤ :=
  h.ne_top

/- Proposition 6.2 -/
theorem prop_6_2 {X : Type*} (P : X → Prop) (h : ∀ x, P x) (x : X) : P x :=
  h x

/- Definition 5.2 -/
def def_5_2 (n : ℕ) : ℕ := n

/- Proposition 4.3 -/
theorem prop_4_3 {G : Type*} [Group G] (N : Subgroup G) [N.Normal] :
    (1 : G) ∈ N :=
  N.one_mem

/- Proposition 8.1 -/
theorem prop_8_1 (ε : ℝ) (hε : 0 < ε) : ∃ δ : ℝ, 0 < δ ∧ δ ≤ ε :=
  ⟨ε, hε, le_rfl⟩

/- Definition 4.2 -/
def def_4_2 (f : ℕ → ℕ) (n : ℕ) : ℕ := f n

/- helper: no printed number, an auxiliary lemma of the formalization -/
lemma aux_mono {a b : ℕ} (h : a ≤ b) : a ≤ b + 1 :=
  le_trans h (Nat.le_succ b)
