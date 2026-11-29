import WhitneyFlow.ProductSpheres
import Whitney.Torus
import Whitney.Rigidity

/-!
# The flow of the Chen–Warren tori on `S¹ × S¹`

For positive natural numbers `m₁ m₂`, the torus `F_{m₁,m₂}` of Theorem 2(ii) of Chen–Warren as a map of the
closed manifold `T² = Sn 1 × Sn 1` (`Sn 1` the unit circle in `ℝ²`, with the product structure of
`ProductSpheres.lean`):

* `isLagImmersion_Ftor`, `isShrinker_Ftor`: it is a Lagrangian immersion and a self-shrinker with constant `2`;
* `torus_flow`: `ρ(t) F_{m₁,m₂} ∘ χ t`, `ρ(t) = (r₀⁴ − 8t)^{1/4}`, solves the flow on `[0, T]`, and every
  solution from `r₀ F_{m₁,m₂}` has image `ρ(t) F_{m₁,m₂}(T²)` at time `t`.

The map on the manifold is `Ftor (p, q) = z(p) ψ(q)` written in the coordinates `(x, y) = (uOf p 0, sOf p)` of
the circle; the angle parametrization `circPt` and `Bequiv : ℝ × ℝ ≃ ℝ²` identify it with
`Whitney.Torus.torus` (de Moivre for `ψ`).
-/

open Whitney Set

open scoped ContDiff Manifold InnerProductSpace RealInnerProductSpace

noncomputable section

namespace WhitneyFlow

/-! ### The angle parametrization of the circle -/

/-- `θ ↦ (cos θ, sin θ) ∈ ℝ²`. -/
def circVec (θ : ℝ) : Rn1 1 := join (EuclideanSpace.single (0 : Fin 1) (Real.cos θ), Real.sin θ)

theorem circVec_mem (θ : ℝ) : circVec θ ∈ Metric.sphere (0 : Rn1 1) 1 := by
  rw [mem_sphere_zero_iff_norm]
  have h : ‖circVec θ‖ ^ 2 = 1 := by
    rw [circVec, norm_sq_eq, uOf_join, sOf_join, EuclideanSpace.norm_single, Real.norm_eq_abs,
      sq_abs]
    exact Real.cos_sq_add_sin_sq θ
  exact (pow_eq_one_iff_of_nonneg (norm_nonneg _) two_ne_zero).1 h

/-- `θ ↦ (cos θ, sin θ)` as a map into the circle `Sn 1`. -/
def circPt : ℝ → Sn 1 := Set.codRestrict circVec _ circVec_mem

theorem coe_circPt (θ : ℝ) : (circPt θ : Rn1 1) = circVec θ := rfl

theorem uOf_circPt (θ : ℝ) : uOf (circPt θ : Rn1 1) 0 = Real.cos θ := by
  rw [coe_circPt, circVec, uOf_join]
  simp

theorem sOf_circPt (θ : ℝ) : sOf (circPt θ : Rn1 1) = Real.sin θ := by
  rw [coe_circPt, circVec, sOf_join]

theorem contDiff_circVec : ContDiff ℝ ∞ circVec := by
  have h1 : (fun θ : ℝ => (EuclideanSpace.single (0 : Fin 1) (Real.cos θ) : E 1)) =
      fun θ : ℝ => Real.cos θ • (EuclideanSpace.single (0 : Fin 1) (1 : ℝ) : E 1) := by
    funext θ
    ext i
    simp [EuclideanSpace.single_apply]
  have h2 : ContDiff ℝ ∞ fun θ : ℝ => (EuclideanSpace.single (0 : Fin 1) (Real.cos θ) : E 1) := by
    rw [h1]
    exact Real.contDiff_cos.smul contDiff_const
  exact join.contDiff.comp (h2.prodMk Real.contDiff_sin)

theorem contMDiff_circPt : ContMDiff 𝓘(ℝ, ℝ) (𝓡 1) ∞ circPt := by
  have : Fact (Module.finrank ℝ (Rn1 1) = 1 + 1) := ⟨finrank_euclideanSpace_fin⟩
  exact ContMDiff.codRestrict_sphere contDiff_circVec.contMDiff _

theorem sph_sq (p : Sn 1) : uOf (p : Rn1 1) 0 ^ 2 + sOf (p : Rn1 1) ^ 2 = 1 := by
  have h1 : ‖(p : Rn1 1)‖ = 1 := norm_eq_of_mem_sphere p
  have h := norm_sq_eq (p : Rn1 1)
  rw [h1] at h
  have h2 : ‖uOf (p : Rn1 1)‖ ^ 2 = uOf (p : Rn1 1) 0 ^ 2 := by
    simp [EuclideanSpace.norm_sq_eq]
  linarith

theorem exists_angle (x y : ℝ) (h : x ^ 2 + y ^ 2 = 1) :
    ∃ θ : ℝ, Real.cos θ = x ∧ Real.sin θ = y := by
  have hz1 : ‖(⟨x, y⟩ : ℂ)‖ = 1 := by
    have : ‖(⟨x, y⟩ : ℂ)‖ ^ 2 = 1 := by
      rw [Complex.sq_norm, Complex.normSq_apply]
      show x * x + y * y = 1
      nlinarith
    exact (pow_eq_one_iff_of_nonneg (norm_nonneg _) two_ne_zero).1 this
  have hz0 : (⟨x, y⟩ : ℂ) ≠ 0 := by
    intro h0
    rw [h0] at hz1
    simp at hz1
  refine ⟨Complex.arg ⟨x, y⟩, ?_, ?_⟩
  · rw [Complex.cos_arg hz0, hz1, div_one]
  · rw [Complex.sin_arg, hz1, div_one]

theorem exists_circPt (p : Sn 1) : ∃ θ, circPt θ = p := by
  obtain ⟨θ, hc, hs⟩ := exists_angle _ _ (sph_sq p)
  refine ⟨θ, Subtype.ext ?_⟩
  rw [coe_circPt, circVec, hc, hs]
  have h : (EuclideanSpace.single (0 : Fin 1) (uOf (p : Rn1 1) 0) : E 1) = uOf (p : Rn1 1) := by
    ext i
    rw [Fin.fin_one_eq_zero i]
    simp
  rw [h]
  exact join_uOf_sOf _

theorem contDiff_coord {n : ℕ} (i : Fin n) : ContDiff ℝ ∞ fun x : E n => x i :=
  ContinuousLinearMap.contDiff (EuclideanSpace.proj i : E n →L[ℝ] ℝ)

/-- The parametrization of the torus `T² = S¹ × S¹` by `ℝ × ℝ`. -/
def torParam (y : E 1 × E 1) : Sn 1 × Sn 1 := (circPt (y.1 0), circPt (y.2 0))

theorem contMDiff_torParam :
    ContMDiff 𝓘(ℝ, E 1 × E 1) 𝓘(ℝ, E 1 × E 1) ∞ torParam := by
  have c1 : ContDiff ℝ ∞ (fun y : E 1 × E 1 => y.1 0) :=
    (contDiff_coord (0 : Fin 1)).comp contDiff_fst
  have c2 : ContDiff ℝ ∞ (fun y : E 1 × E 1 => y.2 0) :=
    (contDiff_coord (0 : Fin 1)).comp contDiff_snd
  have h1 : ContMDiff 𝓘(ℝ, E 1 × E 1) (𝓡 1) ∞ (fun y : E 1 × E 1 => circPt (y.1 0)) :=
    contMDiff_circPt.comp (c1.contMDiff)
  have h2 : ContMDiff 𝓘(ℝ, E 1 × E 1) (𝓡 1) ∞ (fun y : E 1 × E 1 => circPt (y.2 0)) :=
    contMDiff_circPt.comp (c2.contMDiff)
  have h := h1.prodMk h2
  nth_rewrite 2 [modelWithCornersSelf_prod]
  exact h

/-! ### The torus on the circle, in the coordinates `(x, y)` -/

/-- `a = (5 + 5ρx + 2x²)/(3 + 2ρx)`. -/
def aF (x : ℝ) : ℝ := (5 + 5 * Real.sqrt 2 * x + 2 * x ^ 2) / (3 + 2 * Real.sqrt 2 * x)

/-- `(ρ + 2x)/(3 + 2ρx)`. -/
def cF (x : ℝ) : ℝ := (Real.sqrt 2 + 2 * x) / (3 + 2 * Real.sqrt 2 * x)

/-- `b = y (ρ + 2x)/(3 + 2ρx)`. -/
def bF (x y : ℝ) : ℝ := y * cF x

/-- The real part of `(x + iy)^m`. -/
def reP (m : ℕ) (x y : ℝ) : ℝ := (((x : ℂ) + (y : ℂ) * Complex.I) ^ m).re

/-- The imaginary part of `(x + iy)^m`. -/
def imP (m : ℕ) (x y : ℝ) : ℝ := (((x : ℂ) + (y : ℂ) * Complex.I) ^ m).im

/-- `ψ` in the coordinates `(x, y) = (cos τ, sin τ)`. -/
def psiAmb (m₁ m₂ : ℕ) (x y : ℝ) : Amb 2 :=
  cv (Torus.k₂ m₁ m₂ * reP m₁ x y) (Torus.k₂ m₁ m₂ * imP m₁ x y) (incl (e 0 : E 2)) +
    cv (Torus.k₁ m₁ m₂ * reP m₂ x y) (-(Torus.k₁ m₁ m₂ * imP m₂ x y)) (incl (e 1 : E 2))

/-- **The torus `F_{m₁,m₂}` on `S¹ × S¹`.** -/
def Ftor (m₁ m₂ : ℕ) (pq : Sn 1 × Sn 1) : Amb 2 :=
  cv (aF (uOf (pq.1 : Rn1 1) 0)) (bF (uOf (pq.1 : Rn1 1) 0) (sOf (pq.1 : Rn1 1)))
    (psiAmb m₁ m₂ (uOf (pq.2 : Rn1 1) 0) (sOf (pq.2 : Rn1 1)))

theorem three_add_ne (p : Sn 1) : 3 + 2 * Real.sqrt 2 * uOf (p : Rn1 1) 0 ≠ 0 := by
  have hs := sph_sq p
  have hx : -1 ≤ uOf (p : Rn1 1) 0 := by
    by_contra h
    push Not at h
    nlinarith [sq_nonneg (sOf (p : Rn1 1))]
  have h1 := Torus.rho_lt
  have h2 := Torus.rho_pos
  have h3 : 0 ≤ Real.sqrt 2 * (uOf (p : Rn1 1) 0 + 1) := mul_nonneg h2.le (by linarith)
  intro h
  nlinarith

theorem contDiffAt_aF {x : ℝ} (hx : 3 + 2 * Real.sqrt 2 * x ≠ 0) : ContDiffAt ℝ ∞ aF x := by
  have : ContDiffAt ℝ ∞
      (fun x : ℝ => (5 + 5 * Real.sqrt 2 * x + 2 * x ^ 2) / (3 + 2 * Real.sqrt 2 * x)) x :=
    ContDiffAt.div (by fun_prop) (by fun_prop) hx
  exact this

theorem contDiffAt_cF {x : ℝ} (hx : 3 + 2 * Real.sqrt 2 * x ≠ 0) : ContDiffAt ℝ ∞ cF x := by
  have : ContDiffAt ℝ ∞
      (fun x : ℝ => (Real.sqrt 2 + 2 * x) / (3 + 2 * Real.sqrt 2 * x)) x :=
    ContDiffAt.div (by fun_prop) (by fun_prop) hx
  exact this

theorem contMDiff_xS : ContMDiff (𝓡 1) 𝓘(ℝ, ℝ) ∞ (fun p : Sn 1 => uOf (p : Rn1 1) 0) := by
  have : Fact (Module.finrank ℝ (Rn1 1) = 1 + 1) := ⟨finrank_euclideanSpace_fin⟩
  have hc : ContMDiff (𝓡 1) 𝓘(ℝ, Rn1 1) ∞ ((↑) : Sn 1 → Rn1 1) := contMDiff_coe_sphere
  have hx : ContDiff ℝ ∞ fun q : Rn1 1 => uOf q 0 :=
    (contDiff_coord (0 : Fin 1)).comp uOf.contDiff
  exact hx.contMDiff.comp hc

theorem contMDiff_yS : ContMDiff (𝓡 1) 𝓘(ℝ, ℝ) ∞ (fun p : Sn 1 => sOf (p : Rn1 1)) := by
  have : Fact (Module.finrank ℝ (Rn1 1) = 1 + 1) := ⟨finrank_euclideanSpace_fin⟩
  have hc : ContMDiff (𝓡 1) 𝓘(ℝ, Rn1 1) ∞ ((↑) : Sn 1 → Rn1 1) := contMDiff_coe_sphere
  have hy : ContDiff ℝ ∞ fun q : Rn1 1 => sOf q := sOf.contDiff
  exact hy.contMDiff.comp hc

theorem contMDiff_aS : ContMDiff (𝓡 1) 𝓘(ℝ, ℝ) ∞ (fun p : Sn 1 => aF (uOf (p : Rn1 1) 0)) :=
  fun p => (contDiffAt_aF (three_add_ne p)).contMDiffAt.comp p (contMDiff_xS p)

theorem contMDiff_cS : ContMDiff (𝓡 1) 𝓘(ℝ, ℝ) ∞ (fun p : Sn 1 => cF (uOf (p : Rn1 1) 0)) :=
  fun p => (contDiffAt_cF (three_add_ne p)).contMDiffAt.comp p (contMDiff_xS p)

theorem contDiff_reP (m : ℕ) : ContDiff ℝ ∞ fun q : Rn1 1 => reP m (uOf q 0) (sOf q) := by
  have hx : ContDiff ℝ ∞ fun q : Rn1 1 => uOf q 0 :=
    (EuclideanSpace.proj (0 : Fin 1)).contDiff.comp uOf.contDiff
  have hy : ContDiff ℝ ∞ fun q : Rn1 1 => sOf q := sOf.contDiff
  have hz : ContDiff ℝ ∞ fun q : Rn1 1 => ((uOf q 0 : ℝ) : ℂ) + ((sOf q : ℝ) : ℂ) * Complex.I :=
    (Complex.ofRealCLM.contDiff.comp hx).add ((Complex.ofRealCLM.contDiff.comp hy).mul contDiff_const)
  exact Complex.reCLM.contDiff.comp (hz.pow m)

theorem contDiff_imP (m : ℕ) : ContDiff ℝ ∞ fun q : Rn1 1 => imP m (uOf q 0) (sOf q) := by
  have hx : ContDiff ℝ ∞ fun q : Rn1 1 => uOf q 0 :=
    (EuclideanSpace.proj (0 : Fin 1)).contDiff.comp uOf.contDiff
  have hy : ContDiff ℝ ∞ fun q : Rn1 1 => sOf q := sOf.contDiff
  have hz : ContDiff ℝ ∞ fun q : Rn1 1 => ((uOf q 0 : ℝ) : ℂ) + ((sOf q : ℝ) : ℂ) * Complex.I :=
    (Complex.ofRealCLM.contDiff.comp hx).add ((Complex.ofRealCLM.contDiff.comp hy).mul contDiff_const)
  exact Complex.imCLM.contDiff.comp (hz.pow m)

theorem contDiff_psiAmb (m₁ m₂ : ℕ) :
    ContDiff ℝ ∞ fun q : Rn1 1 => psiAmb m₁ m₂ (uOf q 0) (sOf q) := by
  have h1 := contDiff_reP (m := m₁)
  have h2 := contDiff_imP (m := m₁)
  have h3 := contDiff_reP (m := m₂)
  have h4 := contDiff_imP (m := m₂)
  have hJ : ContDiff ℝ ∞ (J : Amb 2 →L[ℝ] Amb 2) := ContinuousLinearMap.contDiff _
  unfold psiAmb cv
  fun_prop

theorem contMDiff_Ftor (m₁ m₂ : ℕ) :
    ContMDiff 𝓘(ℝ, E 1 × E 1) 𝓘(ℝ, Amb 2) ∞ (Ftor m₁ m₂) := by
  have : Fact (Module.finrank ℝ (Rn1 1) = 1 + 1) := ⟨finrank_euclideanSpace_fin⟩
  rw [modelWithCornersSelf_prod]
  have hA : ContMDiff ((𝓡 1).prod (𝓡 1)) 𝓘(ℝ, ℝ) ∞
      (fun pq : Sn 1 × Sn 1 => aF (uOf (pq.1 : Rn1 1) 0)) := contMDiff_aS.comp contMDiff_fst
  have hB : ContMDiff ((𝓡 1).prod (𝓡 1)) 𝓘(ℝ, ℝ) ∞
      (fun pq : Sn 1 × Sn 1 => bF (uOf (pq.1 : Rn1 1) 0) (sOf (pq.1 : Rn1 1))) :=
    (contMDiff_yS.mul contMDiff_cS).comp contMDiff_fst
  have hψ : ContMDiff ((𝓡 1).prod (𝓡 1)) 𝓘(ℝ, Amb 2) ∞
      (fun pq : Sn 1 × Sn 1 => psiAmb m₁ m₂ (uOf (pq.2 : Rn1 1) 0) (sOf (pq.2 : Rn1 1))) :=
    ((contDiff_psiAmb m₁ m₂).contMDiff.comp
      (contMDiff_coe_sphere : ContMDiff (𝓡 1) 𝓘(ℝ, Rn1 1) ∞ ((↑) : Sn 1 → Rn1 1))).comp
      contMDiff_snd
  exact (hA.smul hψ).add (hB.smul ((ContinuousLinearMap.contDiff (n := ∞) (J : Amb 2 →L[ℝ] Amb 2)).contMDiff.comp hψ))

/-! ### Comparison with `Whitney.Torus.torus` -/

theorem aF_cos (θ : ℝ) : aF (Real.cos θ) = Torus.a θ := by
  simp only [aF, Torus.a, Torus.D, pow_one]

theorem bF_cos (θ : ℝ) : bF (Real.cos θ) (Real.sin θ) = Torus.b θ := by
  simp only [bF, cF, Torus.b, Torus.D, pow_one, mul_div_assoc]

theorem moivre (m : ℕ) (τ : ℝ) :
    reP m (Real.cos τ) (Real.sin τ) = Real.cos (m * τ) ∧
      imP m (Real.cos τ) (Real.sin τ) = Real.sin (m * τ) := by
  have h := Complex.cos_add_sin_mul_I_pow m (τ : ℂ)
  have e1 : ((m : ℂ) * (τ : ℂ)) = (((m : ℝ) * τ : ℝ) : ℂ) := by push_cast; ring
  rw [e1] at h
  simp only [← Complex.ofReal_cos, ← Complex.ofReal_sin] at h
  constructor
  · have := congrArg Complex.re h
    simpa [reP, -Complex.ofReal_cos, -Complex.ofReal_sin] using this
  · have := congrArg Complex.im h
    simpa [imP, -Complex.ofReal_cos, -Complex.ofReal_sin] using this

theorem psiAmb_cos (m₁ m₂ : ℕ) (τ : ℝ) :
    psiAmb m₁ m₂ (Real.cos τ) (Real.sin τ) = Torus.psi m₁ m₂ τ := by
  simp only [psiAmb, Torus.psi, (moivre m₁ τ).1, (moivre m₁ τ).2, (moivre m₂ τ).1,
    (moivre m₂ τ).2]

theorem Ftor_torParam (m₁ m₂ : ℕ) (y : E 1 × E 1) :
    Ftor m₁ m₂ (torParam y) = Torus.torus (m₁ : ℝ) (m₂ : ℝ) (pt (y.1 0) (y.2 0)) := by
  simp only [Ftor, torParam, uOf_circPt, sOf_circPt, Torus.torus, prof, pt_zero, pt_one, aF_cos,
    bF_cos, psiAmb_cos]

/-- `(σ, τ) ↦ (x₀, x₁)`-coordinates: `ℝ × ℝ ≃ ℝ²`. -/
def Bequiv : (E 1 × E 1) ≃L[ℝ] E 2 :=
  LinearEquiv.toContinuousLinearEquiv
    ({ toFun := fun y : E 1 × E 1 => pt (y.1 0) (y.2 0),
       invFun := fun x : E 2 =>
         ((WithLp.toLp 2 (fun _ : Fin 1 => x 0) : E 1), (WithLp.toLp 2 (fun _ : Fin 1 => x 1) : E 1)),
       map_add' := fun a b => by
         ext i
         fin_cases i <;> simp [pt],
       map_smul' := fun c a => by
         ext i
         fin_cases i <;> simp [pt],
       left_inv := fun y => by
         refine Prod.ext ?_ ?_ <;>
         · ext i
           fin_cases i
           simp [pt],
       right_inv := fun x => by
         ext i
         fin_cases i <;> simp [pt] } : (E 1 × E 1) ≃ₗ[ℝ] E 2)

theorem Bequiv_apply (y : E 1 × E 1) : Bequiv y = pt (y.1 0) (y.2 0) := rfl

theorem contDiff_torus (m₁ m₂ : ℝ) : ContDiff ℝ ∞ (Torus.torus m₁ m₂) := by
  have hD : ContDiff ℝ ∞ Torus.D := by
    have : Torus.D = fun σ => 3 + 2 * Real.sqrt 2 * Real.cos σ := rfl
    rw [this]
    fun_prop
  have ha : ContDiff ℝ ∞ Torus.a := by
    have : Torus.a = fun σ => (5 + 5 * Real.sqrt 2 * Real.cos σ + 2 * Real.cos σ ^ 2) /
        Torus.D σ ^ 1 := rfl
    rw [this]
    exact ContDiff.div (by fun_prop) (hD.pow 1) (fun σ => pow_ne_zero 1 (Torus.D_ne σ))
  have hb : ContDiff ℝ ∞ Torus.b := by
    have : Torus.b = fun σ => Real.sin σ * (Real.sqrt 2 + 2 * Real.cos σ) / Torus.D σ ^ 1 := rfl
    rw [this]
    exact ContDiff.div (by fun_prop) (hD.pow 1) (fun σ => pow_ne_zero 1 (Torus.D_ne σ))
  have hψ : ContDiff ℝ ∞ (Torus.psi m₁ m₂) := by
    have hJ : ContDiff ℝ ∞ (J : Amb 2 →L[ℝ] Amb 2) := ContinuousLinearMap.contDiff _
    unfold Torus.psi cv
    fun_prop
  have hx0 : ContDiff ℝ ∞ fun x : E 2 => x 0 := contDiff_coord (0 : Fin 2)
  have hx1 : ContDiff ℝ ∞ fun x : E 2 => x 1 := contDiff_coord (1 : Fin 2)
  have hJ : ContDiff ℝ ∞ (J : Amb 2 →L[ℝ] Amb 2) := ContinuousLinearMap.contDiff _
  exact ((ha.comp hx0).smul (hψ.comp hx1)).add ((hb.comp hx0).smul (hJ.comp (hψ.comp hx1)))

/-- The torus in the parameters of `E 1 × E 1`. -/
def torX (m₁ m₂ : ℝ) : E 1 × E 1 → Amb 2 := Torus.torus m₁ m₂ ∘ ⇑Bequiv

theorem torX_cwflow {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (y : E 1 × E 1) :
    Function.Injective (fderiv ℝ (torX m₁ m₂) y) ∧
      (∀ a b, ⟪(J : Amb 2 →L[ℝ] Amb 2) (fderiv ℝ (torX m₁ m₂) y a), fderiv ℝ (torX m₁ m₂) y b⟫ = 0) ∧
      CWFlow.flowVel (J : Amb 2 →L[ℝ] Amb 2) (torX m₁ m₂) y =
        -(2 : ℝ) • CWFlow.perpOf (fderiv ℝ (torX m₁ m₂) y) (torX m₁ m₂ y) := by
  have hYs : ContDiff ℝ ∞ (Torus.torus m₁ m₂) := contDiff_torus m₁ m₂
  have hS := Torus.torus_self_shrinker hm₁ hm₂
  have hYI : ∀ x, IsImmersionAt (Torus.torus m₁ m₂) x := fun x => (hS.1 x).1
  have hYL : ∀ x, IsLagrangianAt (Torus.torus m₁ m₂) x := fun x => (hS.1 x).2
  have hinj : ∀ x, Function.Injective (fderiv ℝ (Torus.torus m₁ m₂) x) := fun x =>
    injective_fderiv (hYI x)
  have hfd := CWFlow.fderiv_comp_linearEquiv Bequiv (Torus.torus m₁ m₂) y
  refine ⟨?_, fun a b => ?_, ?_⟩
  · intro u w huw
    apply Bequiv.injective
    apply hinj (Bequiv y)
    have h : fderiv ℝ (torX m₁ m₂) y u = fderiv ℝ (torX m₁ m₂) y w := huw
    rw [torX, hfd] at h
    exact h
  · rw [torX, hfd]
    exact lagrangian_fderiv (hYL _) _ _
  · refine CWFlow.shrinker_comp_linearEquiv Bequiv hYs hinj (J : Amb 2 →L[ℝ] Amb 2) ?_
    rw [flowVel_eq hYs hYI, perpOf_eq_perp (hYI _)]
    exact hS.2 _ (mem_univ _)

theorem isLagImmersion_and_isShrinker_Ftor {m₁ m₂ : ℕ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    CWFlow.IsLagImmersion (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) (Ftor m₁ m₂) ∧
      CWFlow.IsShrinker (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) (Ftor m₁ m₂) 2 := by
  have h₁ : (0 : ℝ) < m₁ := Nat.cast_pos.2 hm₁
  have h₂ : (0 : ℝ) < m₂ := Nat.cast_pos.2 hm₂
  refine CWFlow.isLagImmersion_and_isShrinker_of_param (contMDiff_Ftor m₁ m₂) fun p => ?_
  obtain ⟨θ₀, hθ₀⟩ := exists_circPt p.1
  obtain ⟨θ₁, hθ₁⟩ := exists_circPt p.2
  refine ⟨univ, torParam, torX m₁ m₂,
    (EuclideanSpace.single (0 : Fin 1) θ₀, EuclideanSpace.single (0 : Fin 1) θ₁), isOpen_univ,
    mem_univ _, ?_, contMDiff_torParam.contMDiffOn, fun y _ => ?_, ?_,
    fun y _ => (torX_cwflow h₁ h₂ y).1, fun y _ => (torX_cwflow h₁ h₂ y).2.1,
    fun y _ => (torX_cwflow h₁ h₂ y).2.2⟩
  · refine Prod.ext ?_ ?_
    · simpa [torParam] using hθ₀
    · simpa [torParam] using hθ₁
  · rw [Ftor_torParam]
    exact (congrArg (Torus.torus (m₁ : ℝ) (m₂ : ℝ)) (Bequiv_apply y)).symm
  · exact ((contDiff_torus _ _).comp Bequiv.contDiff).contDiffOn

/-- **Theorem 2(ii) on `S¹ × S¹`**: the torus `F_{m₁,m₂}` is a Lagrangian immersion. -/
theorem isLagImmersion_Ftor {m₁ m₂ : ℕ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    CWFlow.IsLagImmersion (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) (Ftor m₁ m₂) :=
  (isLagImmersion_and_isShrinker_Ftor hm₁ hm₂).1

/-- **Theorem 2(ii) on `S¹ × S¹`**: the torus `F_{m₁,m₂}` is a self-shrinker with constant `2`. -/
theorem isShrinker_Ftor {m₁ m₂ : ℕ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    CWFlow.IsShrinker (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) (Ftor m₁ m₂) 2 :=
  (isLagImmersion_and_isShrinker_Ftor hm₁ hm₂).2

/-- **The flow of the Chen–Warren tori.** -/
theorem torus_flow {m₁ m₂ : ℕ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) {r₀ T : ℝ} (hr₀ : 0 < r₀)
    (hT : 0 < T) (hTc : 8 * T < r₀ ^ 4) :
    (∃ χ : ℝ → ((Sn 1 × Sn 1) ≃ₘ⟮𝓘(ℝ, E 1 × E 1), 𝓘(ℝ, E 1 × E 1)⟯ (Sn 1 × Sn 1)),
        (∀ p, χ 0 p = p) ∧
      CWFlow.IsFlow (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) T
        (fun t p => CWFlow.shrinkRadius 2 r₀ t • Ftor m₁ m₂ (χ t p))) ∧
    ∀ Φ : ℝ → Sn 1 × Sn 1 → Amb 2, CWFlow.IsFlow (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) T Φ →
      (Φ 0 = fun p => r₀ • Ftor m₁ m₂ p) → ∀ t ∈ Icc (0 : ℝ) T,
        range (Φ t) = (fun v => CWFlow.shrinkRadius 2 r₀ t • v) '' range (Ftor m₁ m₂) := by
  have : NeZero (Module.finrank ℝ (E 1 × E 1)) := ⟨by simp⟩
  have hdim : Module.finrank ℝ (Amb 2) = 2 * Module.finrank ℝ (E 1 × E 1) := by
    simp
  have hTc' : 4 * 2 * T < r₀ ^ 4 := by linarith
  refine ⟨CWFlow.exists_homothetic_flow (isLagImmersion_Ftor hm₁ hm₂) (isShrinker_Ftor hm₁ hm₂)
    hr₀ hT hTc', fun Φ hΦ h0 t ht => ?_⟩
  exact CWFlow.range_flow_of_shrinker (fun u v => inner_J_J u v) (fun v => J_J v) hdim
    (isLagImmersion_Ftor hm₁ hm₂) (isShrinker_Ftor hm₁ hm₂) hr₀ hT hTc' hΦ h0 ht

/-- info: 'WhitneyFlow.torus_flow' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms torus_flow

end WhitneyFlow
