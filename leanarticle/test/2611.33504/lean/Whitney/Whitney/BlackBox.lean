import Whitney.Immersion
import Whitney.Rigidity
import Whitney.Invariants

/-!
# Theorems from the literature used as explicit hypotheses

Results that need machinery Mathlib lacks are not proved here. Each is a `Prop`, defined once in this file with
a docstring citing the source, and enters the theorems that depend on it as an explicit hypothesis (never as an
`axiom`).

* `GromovTorus`: Gromov's theorem on exact Lagrangian embeddings, for tori in `ℂ²`.

The notions it is stated with (`latt`, `IsLagTorusMap`, `IsExactTorus`, `IsEmbeddedTorus`) are defined here so
that the hypothesis is self-contained.
-/

set_option autoImplicit false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace ContDiff

noncomputable section

namespace Whitney

/-- The lattice vector `2π k` of `(2πℤ)²`. -/
def latt (k : Fin 2 → ℤ) : E 2 := pt (2 * π * k 0) (2 * π * k 1)

/-- A smooth Lagrangian immersion `ℝ² → ℂ²` periodic under the lattice `(2πℤ)²`: a parametrized Lagrangian
torus. -/
def IsLagTorusMap (X : E 2 → Amb 2) : Prop :=
  ContDiff ℝ ∞ X ∧ (∀ y, IsImmersionAt X y) ∧ (∀ y, IsLagrangianAt X y) ∧
    ∀ y k, X (y + latt k) = X y

/-- Exactness on the torus: `X*λ₀` has a smooth periodic primitive. -/
def IsExactTorus (X : E 2 → Amb 2) : Prop :=
  ∃ f : E 2 → ℝ, ContDiff ℝ ∞ f ∧ (∀ y k, f (y + latt k) = f y) ∧ IsPrimitive X f

/-- The torus map `X` is injective on the torus `ℝ²/(2πℤ)²`. -/
def IsEmbeddedTorus (X : E 2 → Amb 2) : Prop :=
  ∀ y y', X y = X y' → ∃ k, y' = y + latt k

/-- **Gromov's theorem** for tori: `ℂ²` contains no closed embedded exact Lagrangian torus.

Source: M. Gromov, *Pseudo holomorphic curves in symplectic manifolds*, Invent. Math. 82 (1985), 307–347,
Corollary 2.3.B₂, p. 330 (a closed exact Lagrangian submanifold of `ℂⁿ`, embedded, does not exist; for an
embedded torus `X*λ₀ = df` with `f` periodic is the exactness of the embedded Lagrangian). Not formalized;
used as an explicit hypothesis. -/
def GromovTorus : Prop :=
  ∀ X : E 2 → Amb 2, IsLagTorusMap X → IsEmbeddedTorus X → ¬ IsExactTorus X

end Whitney
