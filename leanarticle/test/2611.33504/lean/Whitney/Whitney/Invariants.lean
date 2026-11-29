import Whitney.Scaling
import Whitney.Homothety
import Whitney.TorusNDouble
import Whitney.TorusNGeom
import Mathlib.Data.Real.Pointwise

/-!
# Elementary invariance facts

The primitive invariant `𝒜(F) = sup |f(x) − f(y)|` over double points `F(x) = F(y)` (`f` a primitive of
`F*λ₀`): `𝒜(rF) = r² 𝒜(F)`, invariance under exact symplectomorphisms (`Φ*λ₀ = λ₀ + dS`, `Φ` injective),
positivity for the tori; and the blow-up rate `|H_t| = (4c)^{-1/4} |H_*| (T − t)^{-1/4}` of a homothetic family.
-/

set_option autoImplicit false

open Real Finset Matrix

open scoped InnerProductSpace RealInnerProductSpace Pointwise

noncomputable section

namespace Whitney

/-- `f` is a primitive of `X*λ₀`: `df = X*λ₀`. -/
def IsPrimitive {k N : ℕ} (X : E k → Amb N) (f : E k → ℝ) : Prop :=
  ∀ y i, pd f i y = lam0 (X y) (dX X y i)

/-- The primitive differences over double points. -/
def primDiffs {k N : ℕ} (X : E k → Amb N) (f : E k → ℝ) : Set ℝ :=
  {d | ∃ x y, X x = X y ∧ d = |f x - f y|}

/-- The invariant `𝒜(X)`. -/
noncomputable def primInv {k N : ℕ} (X : E k → Amb N) (f : E k → ℝ) : ℝ := sSup (primDiffs X f)

theorem iv_lam0_smul {N : ℕ} (r : ℝ) (z v : Amb N) : lam0 (r • z) (r • v) = r ^ 2 * lam0 z v := by
  simp only [lam0, map_smul, real_inner_smul_left, real_inner_smul_right]
  ring

/-- `r²f` is a primitive of `rX`. -/
theorem IsPrimitive.smul {k N : ℕ} {X : E k → Amb N} {f : E k → ℝ} (h : IsPrimitive X f)
    (_hX : ∀ y, DifferentiableAt ℝ X y) (r : ℝ) :
    IsPrimitive (r • X) (fun y => r ^ 2 * f y) := by
  intro y i
  rw [pd_smul]
  have : dX (r • X) y i = r • dX X y i := dX_smul r X y i
  rw [this, h y i]
  exact (iv_lam0_smul r _ _).symm

theorem primDiffs_smul {k N : ℕ} (X : E k → Amb N) (f : E k → ℝ) {r : ℝ} (hr : r ≠ 0) :
    primDiffs (r • X) (fun y => r ^ 2 * f y) = (fun d => r ^ 2 * d) '' primDiffs X f := by
  ext d
  constructor
  · rintro ⟨x, y, hxy, rfl⟩
    refine ⟨|f x - f y|, ⟨x, y, ?_, rfl⟩, ?_⟩
    · simpa [hr] using hxy
    · simp only
      rw [← mul_sub, abs_mul, abs_of_nonneg (sq_nonneg r)]
  · rintro ⟨_, ⟨x, y, hxy, rfl⟩, rfl⟩
    refine ⟨x, y, ?_, ?_⟩
    · show r • X x = r • X y
      rw [hxy]
    · simp only
      rw [← mul_sub, abs_mul, abs_of_nonneg (sq_nonneg r)]

/-- `𝒜(rF) = r² 𝒜(F)`. -/
theorem primInv_smul {k N : ℕ} (X : E k → Amb N) (f : E k → ℝ) {r : ℝ} (hr : r ≠ 0) :
    primInv (r • X) (fun y => r ^ 2 * f y) = r ^ 2 * primInv X f := by
  rw [primInv, primInv, primDiffs_smul X f hr]
  have := Real.sSup_smul_of_nonneg (a := r ^ 2) (by positivity) (primDiffs X f)
  have himg : (fun d => r ^ 2 * d) '' primDiffs X f = r ^ 2 • primDiffs X f := by
    ext d; simp [Set.mem_smul_set]
  rw [himg]
  exact this

/-- Ambient symplectomorphisms with `Φ*λ₀ = λ₀ + dS` preserve primitives: `f + S ∘ X` is a primitive of
`Φ ∘ X`. (Extra hypothesis `hf`: differentiability of `f`, needed for `pd` of a sum.) -/
theorem IsPrimitive.comp {k N : ℕ} {X : E k → Amb N} {f : E k → ℝ} (h : IsPrimitive X f)
    {Φ : Amb N → Amb N} {S : Amb N → ℝ}
    (hΦ : ∀ z, DifferentiableAt ℝ Φ z) (hS : ∀ z, DifferentiableAt ℝ S z)
    (hX : ∀ y, DifferentiableAt ℝ X y) (hf : ∀ y, DifferentiableAt ℝ f y)
    (hlam : ∀ z v, lam0 (Φ z) (fderiv ℝ Φ z v) = lam0 z v + fderiv ℝ S z v) :
    IsPrimitive (Φ ∘ X) (fun y => f y + S (X y)) := by
  intro y i
  have h1 : pd (fun y => f y + S (X y)) i y = pd f i y + fderiv ℝ S (X y) (dX X y i) := by
    have hSX : DifferentiableAt ℝ (fun y => S (X y)) y := (hS (X y)).comp y (hX y)
    have hadd : fderiv ℝ (fun y => f y + S (X y)) y =
        fderiv ℝ f y + fderiv ℝ (fun y => S (X y)) y := fderiv_fun_add (hf y) hSX
    have hch : fderiv ℝ (fun y => S (X y)) y = (fderiv ℝ S (X y)).comp (fderiv ℝ X y) :=
      fderiv_comp y (hS (X y)) (hX y)
    rw [pd, hadd, hch]
    rfl
  have h2 : dX (Φ ∘ X) y i = fderiv ℝ Φ (X y) (dX X y i) := by
    rw [dX, fderiv_comp y (hΦ (X y)) (hX y)]
    rfl
  rw [h1, h y i, h2]
  exact (hlam (X y) (dX X y i)).symm

theorem primDiffs_comp {k N : ℕ} (X : E k → Amb N) (f : E k → ℝ) {Φ : Amb N → Amb N}
    (hinj : Function.Injective Φ) (S : Amb N → ℝ) :
    primDiffs (Φ ∘ X) (fun y => f y + S (X y)) = primDiffs X f := by
  ext d
  constructor
  · rintro ⟨x, y, hxy, rfl⟩
    have hx : X x = X y := hinj hxy
    refine ⟨x, y, hx, ?_⟩
    simp only [hx]
    congr 1
    ring
  · rintro ⟨x, y, hxy, rfl⟩
    refine ⟨x, y, by simp [hxy], ?_⟩
    simp only [hxy]
    congr 1
    ring

/-- The tori have a positive primitive difference (`f_N = φ_N/2 = (P/2) sin σ`). -/
theorem torusN_primDiff_pos {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    IsPrimitive (torusN N m₁ m₂) (fun y => heightN N y / 2) ∧
      ∃ d ∈ primDiffs (torusN N m₁ m₂) (fun y => heightN N y / 2), 0 < d := by
  refine ⟨fun y i => ?_, ?_⟩
  · have : (fun y => heightN N y / 2) = fun y => (1 / 2 : ℝ) * heightN N y := by
      funext y; ring
    rw [this, pd_smul, pd_heightN hN hm₁ hm₂, lam0]
    ring
  · obtain ⟨σ₀, -, h⟩ := torusN_double_point hN m₁ m₂
    let x : E 2 := !₂[σ₀, 0]
    let y : E 2 := !₂[2 * π - σ₀, 0]
    obtain ⟨h1, -, h3⟩ := h x y (by simp [x]) (by simp [y]) (by simp [x, y])
    refine ⟨|heightN N x / 2 - heightN N y / 2|, ⟨x, y, h1, rfl⟩, ?_⟩
    apply abs_pos.mpr
    unfold heightN
    intro h0
    linarith

/-- `|H|` along a homothetic family: `|H_t| = (4c)^{-1/4} |H_*| (T − t)^{-1/4}`, `T = r₀⁴/(4c)`. -/
theorem norm_meanCurv_homothetic {k N : ℕ} {X : E k → Amb N} {c r₀ t : ℝ} (hc : 0 < c) (_hr₀ : 0 < r₀)
    (ht : 4 * c * t < r₀ ^ 4) (x : E k) :
    ‖meanCurv (shrinkRadius c r₀ t • X) x‖ =
      (4 * c) ^ (-(1 / 4 : ℝ)) * ‖meanCurv X x‖ * (r₀ ^ 4 / (4 * c) - t) ^ (-(1 / 4 : ℝ)) := by
  have hρ := shrinkRadius_pos ht
  have hm : meanCurv (shrinkRadius c r₀ t • X) x = (shrinkRadius c r₀ t)⁻¹ • meanCurv X x :=
    meanCurv_smul hρ x
  rw [hm, norm_smul, norm_inv, Real.norm_of_nonneg hρ.le]
  have hT : 0 < r₀ ^ 4 / (4 * c) - t := by
    have : t < r₀ ^ 4 / (4 * c) := by rw [lt_div_iff₀ (by positivity)]; linarith
    linarith
  have hs : shrinkRadius c r₀ t = (4 * c * (r₀ ^ 4 / (4 * c) - t)) ^ ((1 : ℝ) / 4) := by
    rw [shrinkRadius]
    congr 1
    field_simp
  have hi : (shrinkRadius c r₀ t)⁻¹ =
      (4 * c) ^ (-(1 / 4 : ℝ)) * (r₀ ^ 4 / (4 * c) - t) ^ (-(1 / 4 : ℝ)) := by
    rw [hs, ← Real.rpow_neg (by positivity), ← Real.mul_rpow (by positivity) hT.le]
  rw [hi]
  ring

/-- info: 'Whitney.IsPrimitive.smul' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms IsPrimitive.smul

/-- info: 'Whitney.primDiffs_smul' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms primDiffs_smul

/-- info: 'Whitney.primInv_smul' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms primInv_smul

/-- info: 'Whitney.IsPrimitive.comp' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms IsPrimitive.comp

/-- info: 'Whitney.primDiffs_comp' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms primDiffs_comp

/-- info: 'Whitney.torusN_primDiff_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_primDiff_pos

/-- info: 'Whitney.norm_meanCurv_homothetic' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms norm_meanCurv_homothetic

end Whitney
