import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.InnerProductSpace.GramMatrix
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Tactic

/-!
# Calculus on a parametrized immersion into `ℂᴺ`

`ℂᴺ` is modelled as `ℝᴺ ⊕ ℝᴺ` (coordinates `(q, p)`, `z = q + ip`) with the Euclidean inner product
and the complex structure `J(q, p) = (−p, q)`. A parametrized immersion is `X : ℝᵏ → ℂᴺ` with
`∂₁X, …, ∂ₖX` linearly independent. As in `../SLAG master/Slag/MichaelSimon/GraphCalculus.lean`, with
`∂ᵢX = DX(eᵢ)` in place of `(eᵢ, ∂ᵢf)`:
`gᵢⱼ = ⟨∂ᵢX, ∂ⱼX⟩`, `∇^M φ = gⁱʲφᵢ∂ⱼX`, `div_M V = gⁱʲ⟨∂ᵢV, ∂ⱼX⟩`, `P_T v = gⁱʲ⟨v, ∂ᵢX⟩∂ⱼX`,
`H = (det g)^{-1/2} ∂ᵢ(√det g gⁱʲ∂ⱼX)`, and the shrinker operator `J∇^M div_M(JH)`.

Theorem 4 of Chen–Warren, pointwise: at a point where `X` is a Lagrangian immersion and
`J∇div(JH) = −cX^⊥`, `∂ₖ div(JH) = c⟨JX, ∂ₖX⟩ = 2c λ₀(∂ₖX)`, i.e. `X*λ₀ = d(div(JH)/2c)`.
-/

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

/-- Euclidean space with coordinates indexed by a finite type `ι` (index types rather than dimensions, so
that products are indexed by sums). -/
abbrev EI (ι : Type*) := EuclideanSpace ℝ ι

/-- Euclidean space `ℝᵏ`. -/
abbrev E (k : ℕ) := EI (Fin k)

/-- The `i`-th coordinate vector. -/
abbrev e {ι : Type*} [DecidableEq ι] (i : ι) : EI ι := EuclideanSpace.single i 1

/-- The partial derivative `∂ᵢφ(x)`. -/
def pd {ι : Type*} [Fintype ι] [DecidableEq ι] (φ : EI ι → ℝ) (i : ι) (x : EI ι) : ℝ :=
  fderiv ℝ φ x (e i)

/-- `ℂ^ν = ℝ^ν ⊕ ℝ^ν`, with `Sum.inl k ↦ qₖ` and `Sum.inr k ↦ pₖ`. -/
abbrev AmbI (ν : Type*) := EuclideanSpace ℝ (ν ⊕ ν)

/-- `ℂᴺ = ℝᴺ ⊕ ℝᴺ`. -/
abbrev Amb (N : ℕ) := AmbI (Fin N)

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν]

/-! ### The complex structure -/

/-- `J(q, p) = (−p, q)`, i.e. multiplication by `i`. -/
def JL : AmbI ν →ₗ[ℝ] AmbI ν where
  toFun v := WithLp.toLp 2 (Sum.elim (fun j => -v (Sum.inr j)) fun j => v (Sum.inl j))
  map_add' a b := by ext s; cases s <;> simp; ring
  map_smul' c a := by ext s; cases s <;> simp

/-- The complex structure `J`, as a continuous linear map. -/
def J : AmbI ν →L[ℝ] AmbI ν := LinearMap.toContinuousLinearMap JL

@[simp] theorem J_inl (v : AmbI ν) (j : ν) : J v (Sum.inl j) = -v (Sum.inr j) := rfl

@[simp] theorem J_inr (v : AmbI ν) (j : ν) : J v (Sum.inr j) = v (Sum.inl j) := rfl

theorem J_J (v : AmbI ν) : J (J v) = -v := by
  ext s
  cases s <;> simp

theorem inner_J_J (v w : AmbI ν) : ⟪J v, J w⟫ = ⟪v, w⟫ := by
  simp only [PiLp.inner_apply, Fintype.sum_sum_type, J_inl, J_inr, RCLike.inner_apply, conj_trivial]
  rw [add_comm]
  congr 1
  exact Finset.sum_congr rfl fun j _ => by ring

theorem inner_J_left (v w : AmbI ν) : ⟪J v, w⟫ = -⟪v, J w⟫ := by
  have h := inner_J_J v (J w)
  rw [J_J, inner_neg_right] at h
  linarith

theorem inner_J_self (v : AmbI ν) : ⟪J v, v⟫ = 0 := by
  have h := inner_J_left v v
  have h2 : ⟪v, J v⟫ = ⟪J v, v⟫ := real_inner_comm _ _
  linarith

/-- The Liouville form `λ₀ = ½ Σ (qⱼ dpⱼ − pⱼ dqⱼ)` at `z`, applied to `v`: `λ₀(v) = ½⟨Jz, v⟩`. -/
def lam0 (z v : AmbI ν) : ℝ := ⟪J z, v⟫ / 2

/-! ### The induced geometry -/

/-- `∂ᵢX(x)`. -/
def dX (X : EI ι → AmbI ν) (x : EI ι) (i : ι) : AmbI ν := fderiv ℝ X x (e i)

/-- The induced metric `gᵢⱼ = ⟨∂ᵢX, ∂ⱼX⟩`. -/
def metric (X : EI ι → AmbI ν) (x : EI ι) : Matrix (ι) (ι) ℝ :=
  Matrix.of fun i j => ⟪dX X x i, dX X x j⟫

/-- `X` is an immersion at `x`: `∂₁X, …, ∂ₖX` are linearly independent. -/
def IsImmersionAt (X : EI ι → AmbI ν) (x : EI ι) : Prop := LinearIndependent ℝ (dX X x)

/-- `X` is Lagrangian at `x`: `ω₀(∂ᵢX, ∂ⱼX) = ⟨J∂ᵢX, ∂ⱼX⟩ = 0`. -/
def IsLagrangianAt (X : EI ι → AmbI ν) (x : EI ι) : Prop := ∀ i j, ⟪J (dX X x i), dX X x j⟫ = 0

/-- `Σᵢⱼ gⁱʲ aᵢ ∂ⱼX`, the tangent vector with `⟨·, ∂ₖX⟩ = aₖ`. -/
def lift (X : EI ι → AmbI ν) (x : EI ι) (a : ι → ℝ) : AmbI ν :=
  ∑ i, ∑ j, ((metric X x)⁻¹ i j * a i) • dX X x j

/-- The tangential gradient `∇^M φ = gⁱʲ φᵢ ∂ⱼX`. -/
def tgrad (X : EI ι → AmbI ν) (φ : EI ι → ℝ) (x : EI ι) : AmbI ν :=
  ∑ i, ∑ j, ((metric X x)⁻¹ i j * pd φ i x) • dX X x j

/-- The divergence `div_M V = gⁱʲ ⟨∂ᵢV, ∂ⱼX⟩` of a vector field `V` along `X`. -/
def tdiv (X : EI ι → AmbI ν) (V : EI ι → AmbI ν) (x : EI ι) : ℝ :=
  ∑ i, ∑ j, (metric X x)⁻¹ i j * ⟪fderiv ℝ V x (e i), dX X x j⟫

/-- The orthogonal projection `P_T v = gⁱʲ ⟨v, ∂ᵢX⟩ ∂ⱼX` onto the tangent space. -/
def proj (X : EI ι → AmbI ν) (x : EI ι) (v : AmbI ν) : AmbI ν :=
  ∑ i, ∑ j, ((metric X x)⁻¹ i j * ⟪v, dX X x i⟫) • dX X x j

/-- The normal part `v^⊥ = v − P_T v`. -/
def perp (X : EI ι → AmbI ν) (x : EI ι) (v : AmbI ν) : AmbI ν := v - proj X x v

/-- The mean curvature vector `H = Δ_g X = (det g)^{-1/2} ∂ᵢ(√det g gⁱʲ ∂ⱼX)`. -/
def meanCurv (X : EI ι → AmbI ν) (x : EI ι) : AmbI ν :=
  (√(metric X x).det)⁻¹ • ∑ i, fderiv ℝ (fun y => √(metric X y).det •
    ∑ j, (metric X y)⁻¹ i j • dX X y j) x (e i)

/-- The potential `div_M(JH)` of the flow `∂ₜX = J∇div(JH)`. -/
def flowPot (X : EI ι → AmbI ν) : EI ι → ℝ := tdiv X fun y => J (meanCurv X y)

/-- The velocity `J∇^M div_M(JH)` of the Hamiltonian gradient flow of volume. -/
def flowVel (X : EI ι → AmbI ν) (x : EI ι) : AmbI ν := J (tgrad X (flowPot X) x)

/-- `X` is a self-shrinker with constant `c` on `U`: `J∇div(JH) = −c X^⊥` there. -/
def IsShrinkerOn (X : EI ι → AmbI ν) (c : ℝ) (U : Set (EI ι)) : Prop :=
  ∀ x ∈ U, flowVel X x = -c • perp X x (X x)

variable {X : EI ι → AmbI ν} {x : EI ι}

theorem tgrad_eq_lift (φ : EI ι → ℝ) : tgrad X φ x = lift X x fun i => pd φ i x := rfl

theorem proj_eq_lift (v : AmbI ν) : proj X x v = lift X x fun i => ⟪v, dX X x i⟫ := rfl

/-! ### The metric -/

theorem metric_eq_gram (X : EI ι → AmbI ν) (x : EI ι) : metric X x = gram ℝ (dX X x) := rfl

theorem posDef_metric (hX : IsImmersionAt X x) : (metric X x).PosDef :=
  posDef_gram_of_linearIndependent hX

theorem isUnit_det_metric (hX : IsImmersionAt X x) : IsUnit (metric X x).det :=
  (isUnit_iff_ne_zero).2 (posDef_metric hX).det_pos.ne'

theorem inv_metric_mul (hX : IsImmersionAt X x) (i l : ι) :
    ∑ j, (metric X x)⁻¹ i j * metric X x j l = if i = l then 1 else 0 := by
  have h := congrFun (congrFun (nonsing_inv_mul (metric X x) (isUnit_det_metric hX)) i) l
  rw [Matrix.mul_apply] at h
  rw [h, Matrix.one_apply]

/-! ### Tangent vectors -/

theorem inner_lift_dX (hX : IsImmersionAt X x) (a : ι → ℝ) (l : ι) :
    ⟪lift X x a, dX X x l⟫ = a l := by
  simp only [lift, sum_inner, real_inner_smul_left]
  have h : ∀ i, ∑ j, (metric X x)⁻¹ i j * a i * ⟪dX X x j, dX X x l⟫ =
      a i * if i = l then 1 else 0 := fun i => by
    rw [← inv_metric_mul hX i l, Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by simp only [metric, Matrix.of_apply]; ring
  simp only [h, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq', Finset.mem_univ, if_true]

theorem inner_tgrad_dX (hX : IsImmersionAt X x) (φ : EI ι → ℝ) (l : ι) :
    ⟪tgrad X φ x, dX X x l⟫ = pd φ l x :=
  inner_lift_dX hX _ l

theorem inner_proj_dX (hX : IsImmersionAt X x) (v : AmbI ν) (l : ι) :
    ⟪proj X x v, dX X x l⟫ = ⟪v, dX X x l⟫ :=
  inner_lift_dX hX _ l

/-- On a Lagrangian, `J` maps tangent vectors to normal vectors. -/
theorem inner_J_lift_dX (hL : IsLagrangianAt X x) (a : ι → ℝ) (l : ι) :
    ⟪J (lift X x a), dX X x l⟫ = 0 := by
  have hL' : ∀ i j, ⟪J (dX X x i), dX X x j⟫ = 0 := hL
  simp only [lift, map_sum, map_smul, sum_inner, real_inner_smul_left, hL', mul_zero,
    Finset.sum_const_zero]

/-! ### Theorem 4: shrinkers are exact -/

/-- At a point where `X` is a Lagrangian immersion and `J∇div(JH) = −cX^⊥`,
`∂ₖ div(JH) = c⟨JX, ∂ₖX⟩ = 2c λ₀(∂ₖX)`: the one-form `X*λ₀` is `d(div(JH)/2c)`. -/
theorem pd_flowPot_of_shrinker (hX : IsImmersionAt X x) (hL : IsLagrangianAt X x) {c : ℝ}
    (hS : flowVel X x = -c • perp X x (X x)) (l : ι) :
    pd (flowPot X) l x = 2 * c * lam0 (X x) (dX X x l) := by
  have hT : tgrad X (flowPot X) x = c • J (perp X x (X x)) := by
    have h := congrArg J hS
    rw [flowVel, J_J, map_smul] at h
    rw [← neg_neg (tgrad X (flowPot X) x), h, neg_smul, neg_neg]
  rw [← inner_tgrad_dX hX, hT, real_inner_smul_left, perp, map_sub, inner_sub_left, proj_eq_lift,
    inner_J_lift_dX hL, sub_zero, lam0]
  ring

end Whitney
