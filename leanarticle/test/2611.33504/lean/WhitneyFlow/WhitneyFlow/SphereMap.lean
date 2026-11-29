import Whitney.Theorem1
import Whitney.Smooth
import Mathlib.Geometry.Manifold.Instances.Sphere

/-!
# The Whitney immersion as a map of the manifold `Sⁿ`

`Sⁿ = Metric.sphere (0 : ℝⁿ⁺¹) 1` with Mathlib's manifold structure (stereographic charts at every point).
A point `q ∈ ℝⁿ⁺¹` is `(u, s)` with `u = uOf q ∈ ℝⁿ` (the first `n` coordinates) and `s = sOf q` (the last).

* `Wsph : Sⁿ → ℂⁿ`, `Wsph (u, s) = (1 + is)u/(1 + s²)`, is smooth (`contMDiff_Wsph`);
* `stereoPt σ : ℝⁿ → Sⁿ` (`σ = ±1`), the inverse stereographic projection `Whitney.stereo σ` as a map into
  the manifold, is smooth (`contMDiff_stereoPt`), and `Wsph ∘ stereoPt σ = rad A (B σ)`, the chart
  expression used in `Whitney/Theorem1.lean` (`Wsph_stereoPt`);
* every point with `s ≠ σ` is in the image of `stereoPt σ` (`exists_stereoPt_eq`), so the two maps cover `Sⁿ`.
-/

open Whitney

open scoped ContDiff Manifold InnerProductSpace RealInnerProductSpace

noncomputable section

namespace WhitneyFlow

variable {n : ℕ}

/-- The ambient space `ℝⁿ⁺¹` of `Sⁿ`. -/
abbrev Rn1 (n : ℕ) := EuclideanSpace ℝ (Fin (n + 1))

/-- The sphere `Sⁿ`. -/
abbrev Sn (n : ℕ) := Metric.sphere (0 : Rn1 n) 1

/-- The first `n` coordinates. -/
def uOfL : Rn1 n →ₗ[ℝ] E n where
  toFun q := WithLp.toLp 2 fun i => q (Fin.castSucc i)
  map_add' a b := by ext i; simp
  map_smul' c a := by ext i; simp

/-- The first `n` coordinates, `u`. -/
def uOf : Rn1 n →L[ℝ] E n := LinearMap.toContinuousLinearMap uOfL

@[simp] theorem uOf_apply (q : Rn1 n) (i : Fin n) : uOf q i = q (Fin.castSucc i) := rfl

/-- The last coordinate, `s`. -/
def sOf : Rn1 n →L[ℝ] ℝ := EuclideanSpace.proj (Fin.last n)

@[simp] theorem sOf_apply (q : Rn1 n) : sOf q = q (Fin.last n) := rfl

/-- `(u, s) ↦ (u₁, …, uₙ, s)`. -/
def joinL : E n × ℝ →ₗ[ℝ] Rn1 n where
  toFun p := WithLp.toLp 2 (Fin.snoc (α := fun _ => ℝ) (fun i => p.1 i) p.2)
  map_add' a b := by
    ext i
    refine Fin.lastCases ?_ (fun j => ?_) i <;> simp
  map_smul' c a := by
    ext i
    refine Fin.lastCases ?_ (fun j => ?_) i <;> simp

/-- `(u, s) ↦ (u₁, …, uₙ, s)`. -/
def join : E n × ℝ →L[ℝ] Rn1 n := LinearMap.toContinuousLinearMap joinL

theorem join_castSucc (p : E n × ℝ) (i : Fin n) : join p (Fin.castSucc i) = p.1 i := by
  simp [join, joinL]

theorem join_last (p : E n × ℝ) : join p (Fin.last n) = p.2 := by
  simp [join, joinL]

theorem uOf_join (p : E n × ℝ) : uOf (join p) = p.1 := by
  ext i
  rw [uOf_apply, join_castSucc]

theorem sOf_join (p : E n × ℝ) : sOf (join p) = p.2 := join_last p

theorem join_uOf_sOf (q : Rn1 n) : join (uOf q, sOf q) = q := by
  ext i
  refine Fin.lastCases ?_ (fun j => ?_) i
  · rw [join_last]
    rfl
  · rw [join_castSucc]
    rfl

theorem norm_sq_eq (q : Rn1 n) : ‖q‖ ^ 2 = ‖uOf q‖ ^ 2 + sOf q ^ 2 := by
  rw [EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq, Fin.sum_univ_castSucc]
  simp [Real.norm_eq_abs, sq_abs]

/-! ### The Whitney map -/

/-- `(u, s) ↦ (1 + is)u/(1 + s²)` on `ℝⁿ⁺¹`. -/
def Wamb (q : Rn1 n) : Amb n := whitneyMap (uOf q) (sOf q)

theorem contDiff_Wamb : ContDiff ℝ ∞ (Wamb (n := n)) := by
  have hs : ContDiff ℝ ∞ fun q : Rn1 n => sOf q := sOf.contDiff
  have hd : ContDiff ℝ ∞ fun q : Rn1 n => 1 + sOf q ^ 2 := contDiff_const.add (hs.pow 2)
  have hne : ∀ q : Rn1 n, 1 + sOf q ^ 2 ≠ 0 := fun q => by positivity
  have hu : ContDiff ℝ ∞ fun q : Rn1 n => incl (uOf q) := incl.contDiff.comp uOf.contDiff
  have hJu : ContDiff ℝ ∞ fun q : Rn1 n => (J : Amb n →L[ℝ] Amb n) (incl (uOf q)) :=
    (J : Amb n →L[ℝ] Amb n).contDiff.comp hu
  exact ((contDiff_const.div hd hne).smul hu).add ((hs.div hd hne).smul hJu)

/-- **The Whitney immersion** `Sⁿ → ℂⁿ`. -/
def Wsph (p : Sn n) : Amb n := Wamb (p : Rn1 n)

theorem contMDiff_Wsph : ContMDiff (𝓡 n) 𝓘(ℝ, Amb n) ∞ (Wsph (n := n)) := by
  haveI := Fact.mk (@finrank_euclideanSpace_fin ℝ _ (n + 1))
  exact contDiff_Wamb.contMDiff.comp contMDiff_coe_sphere

/-! ### The stereographic parametrizations -/

theorem contDiff_join_stereo (σ : ℝ) : ContDiff ℝ ∞ fun y : E n => join (stereo σ y) := by
  have hN : ContDiff ℝ ∞ fun y : E n => ‖y‖ ^ 2 := contDiff_norm_sq ℝ
  have h1 : ∀ y : E n, 1 + ‖y‖ ^ 2 ≠ 0 := fun y => by positivity
  have h2 : ∀ y : E n, ‖y‖ ^ 2 + 1 ≠ 0 := fun y => by positivity
  have ha : ContDiff ℝ ∞ fun y : E n => (2 / (1 + ‖y‖ ^ 2)) • y :=
    (contDiff_const.div (contDiff_const.add hN) h1).smul contDiff_id
  have hb : ContDiff ℝ ∞ fun y : E n => σ * (‖y‖ ^ 2 - 1) / (‖y‖ ^ 2 + 1) :=
    (contDiff_const.mul (hN.sub contDiff_const)).div (hN.add contDiff_const) h2
  exact join.contDiff.comp (ha.prodMk hb)

theorem join_stereo_mem {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    join (stereo σ y) ∈ Metric.sphere (0 : Rn1 n) 1 := by
  rw [mem_sphere_zero_iff_norm]
  have h : ‖join (stereo σ y)‖ ^ 2 = 1 := by
    rw [norm_sq_eq, uOf_join, sOf_join]
    exact stereo_mem_sphere hσ y
  exact (pow_eq_one_iff_of_nonneg (norm_nonneg _) two_ne_zero).1 h

/-- Inverse stereographic projection from the pole `(0, σ)`, as a map into the manifold `Sⁿ`. -/
def stereoPt (σ : ℝ) (hσ : σ = 1 ∨ σ = -1) : E n → Sn n :=
  Set.codRestrict (fun y : E n => join (stereo σ y)) _ (join_stereo_mem hσ)

theorem coe_stereoPt {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    (stereoPt σ hσ y : Rn1 n) = join (stereo σ y) := rfl

theorem contMDiff_stereoPt {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) :
    ContMDiff 𝓘(ℝ, E n) (𝓡 n) ∞ (stereoPt (n := n) σ hσ) := by
  haveI := Fact.mk (@finrank_euclideanSpace_fin ℝ _ (n + 1))
  exact ContMDiff.codRestrict_sphere (contDiff_join_stereo σ).contMDiff _

/-- In the parametrization `stereoPt σ` the Whitney immersion is `rad A (B σ)`. -/
theorem Wsph_stereoPt {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) (y : E n) :
    Wsph (stereoPt σ hσ y) = rad Sphere.A (Sphere.B σ) y := by
  rw [Wsph, coe_stereoPt, Wamb, uOf_join, sOf_join, whitneyMap_stereo hσ]

/-- Every point of `Sⁿ` other than the pole `(0, σ)` is in the image of `stereoPt σ`. -/
theorem exists_stereoPt_eq {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) (p : Sn n) (hp : sOf (p : Rn1 n) ≠ σ) :
    ∃ y, stereoPt σ hσ y = p := by
  have hus : ‖uOf (p : Rn1 n)‖ ^ 2 + sOf (p : Rn1 n) ^ 2 = 1 := by
    rw [← norm_sq_eq, norm_eq_of_mem_sphere p, one_pow]
  refine ⟨(1 - σ * sOf (p : Rn1 n))⁻¹ • uOf (p : Rn1 n), Subtype.ext ?_⟩
  rw [coe_stereoPt, stereo_surj hσ hus hp, join_uOf_sOf]

/-- The two parametrizations cover `Sⁿ`. -/
theorem exists_stereoPt_cover (p : Sn n) :
    ∃ (σ : ℝ) (hσ : σ = 1 ∨ σ = -1) (y : E n), stereoPt σ hσ y = p := by
  by_cases h : sOf (p : Rn1 n) = 1
  · obtain ⟨y, hy⟩ := exists_stereoPt_eq (Or.inr rfl) p (by rw [h]; norm_num)
    exact ⟨-1, Or.inr rfl, y, hy⟩
  · obtain ⟨y, hy⟩ := exists_stereoPt_eq (Or.inl rfl) p h
    exact ⟨1, Or.inl rfl, y, hy⟩

end WhitneyFlow
