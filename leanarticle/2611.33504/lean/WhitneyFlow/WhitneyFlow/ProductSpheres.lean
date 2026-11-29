import WhitneyFlow.Main
import Whitney.WhitneyProduct
import CWFlow.Scalar.LinearChange

/-!
# The flow of a product of two Whitney spheres

For dimensions `n 0, n 1 ≥ 1` and scales `r 0, r 1 > 0`, the product immersion
`Wprod : S^{n 0} × S^{n 1} → ℂ^{n 0 + n 1}`, `(p, q) ↦ (r 0 · W(p), r 1 · W(q))`, on the product manifold.

* `isLagImmersion_Wprod`, `isShrinker_Wprod`: if `2 n_k (n_k + 2) / r_k⁴ = c` for both factors (equal collapse
  times), `Wprod` is a Lagrangian immersion and a self-shrinker with constant `c` (Corollary 1 of Chen–Warren,
  as a statement on the manifold, for two factors);
* `whitney_product_flow`: then `ρ(t) Wprod ∘ χ t`, `ρ(t) = (r₀⁴ − 4ct)^{1/4}`, solves the flow on `[0, T]` for
  `4cT < r₀⁴`, and every solution starting at `r₀ Wprod` has image `ρ(t) Wprod(M)` at time `t`.

With `n 0 = n 1 = 1` and `r = 1` this is the product of two Bernoulli lemniscates (Theorem 2(i), `c = 6`).

The product manifold is modelled on the vector space `ℝ^{n 0} × ℝ^{n 1}`, while the product immersion of
`Whitney/Product.lean` lives on `ℝ^{Σ k, Fin (n k)}`; `splitEquiv` identifies the two, and
`CWFlow/Scalar/LinearChange.lean` transports the geometry.
-/

open Whitney Set

open scoped ContDiff Manifold InnerProductSpace RealInnerProductSpace

noncomputable section

namespace WhitneyFlow

/-! ### The product manifold, modelled on a vector space -/

instance prodSphereChartedSpace (a b : ℕ) : ChartedSpace (E a × E b) (Sn a × Sn b) :=
  prodChartedSpace (E a) (Sn a) (E b) (Sn b)

theorem isManifold_prod_aux (a b : ℕ) :
    @IsManifold ℝ _ (E a × E b) _ _ (ModelProd (E a) (E b)) _ ((𝓡 a).prod (𝓡 b)) ∞
      (Sn a × Sn b) _ (prodChartedSpace (E a) (Sn a) (E b) (Sn b)) :=
  inferInstance

instance prodSphereIsManifold (a b : ℕ) : IsManifold 𝓘(ℝ, E a × E b) ∞ (Sn a × Sn b) := by
  rw [modelWithCornersSelf_prod]
  exact isManifold_prod_aux a b

variable (n : Fin 2 → ℕ)

/-- The index type of `ℝ^{n 0 + n 1}` as used by `Whitney.prodImm`. -/
abbrev IdxP (n : Fin 2 → ℕ) := Σ k : Fin 2, Fin (n k)

/-- `x ↦ (x restricted to the first factor, x restricted to the second factor)`. -/
def splitL : EI (IdxP n) →ₗ[ℝ] E (n 0) × E (n 1) :=
  ((res (ι := fun k : Fin 2 => Fin (n k)) 0).prod
    (res (ι := fun k : Fin 2 => Fin (n k)) 1)).toLinearMap

theorem splitL_apply (x : EI (IdxP n)) :
    splitL n x = (res (ι := fun k : Fin 2 => Fin (n k)) 0 x,
      res (ι := fun k : Fin 2 => Fin (n k)) 1 x) := rfl

theorem splitL_injective : Function.Injective (splitL n) := by
  rw [injective_iff_map_eq_zero]
  intro x hx
  rw [splitL_apply, Prod.mk_eq_zero] at hx
  ext ⟨k, i⟩
  revert i
  fin_cases k
  · intro i
    exact congrArg (fun v : E (n 0) => v i) hx.1
  · intro i
    exact congrArg (fun v : E (n 1) => v i) hx.2

theorem finrank_split :
    Module.finrank ℝ (EI (IdxP n)) = Module.finrank ℝ (E (n 0) × E (n 1)) := by
  simp [Fin.sum_univ_two]

/-- `ℝ^{Σ k, Fin (n k)} ≃ ℝ^{n 0} × ℝ^{n 1}`. -/
def splitEquiv : EI (IdxP n) ≃L[ℝ] E (n 0) × E (n 1) :=
  (LinearMap.linearEquivOfInjective (splitL n) (splitL_injective n)
    (finrank_split n)).toContinuousLinearEquiv

theorem splitEquiv_apply (x : EI (IdxP n)) :
    splitEquiv n x = (res (ι := fun k : Fin 2 => Fin (n k)) 0 x,
      res (ι := fun k : Fin 2 => Fin (n k)) 1 x) := rfl

theorem res_zero_symm (y : E (n 0) × E (n 1)) :
    res (ι := fun k : Fin 2 => Fin (n k)) 0 ((splitEquiv n).symm y) = y.1 := by
  have h := (splitEquiv n).apply_symm_apply y
  rw [splitEquiv_apply] at h
  exact congrArg Prod.fst h

theorem res_one_symm (y : E (n 0) × E (n 1)) :
    res (ι := fun k : Fin 2 => Fin (n k)) 1 ((splitEquiv n).symm y) = y.2 := by
  have h := (splitEquiv n).apply_symm_apply y
  rw [splitEquiv_apply] at h
  exact congrArg Prod.snd h

/-! ### The product immersion -/

variable (σ r : Fin 2 → ℝ)

/-- `(p, q) ↦ (r 0 · W(p), r 1 · W(q))` on `S^{n 0} × S^{n 1}`. -/
def Wprod (p : Sn (n 0) × Sn (n 1)) : AmbI (IdxP n) :=
  emb (ν := fun k : Fin 2 => Fin (n k)) 0 (r 0 • Wsph p.1) +
    emb (ν := fun k : Fin 2 => Fin (n k)) 1 (r 1 • Wsph p.2)

theorem contMDiff_Wprod :
    ContMDiff 𝓘(ℝ, E (n 0) × E (n 1)) 𝓘(ℝ, AmbI (IdxP n)) ∞ (Wprod n r) := by
  rw [modelWithCornersSelf_prod]
  have h1 : ContMDiff ((𝓡 (n 0)).prod (𝓡 (n 1))) 𝓘(ℝ, Amb (n 0)) ∞
      (fun p : Sn (n 0) × Sn (n 1) => Wsph p.1) := contMDiff_Wsph.comp contMDiff_fst
  have h2 : ContMDiff ((𝓡 (n 0)).prod (𝓡 (n 1))) 𝓘(ℝ, Amb (n 1)) ∞
      (fun p : Sn (n 0) × Sn (n 1) => Wsph p.2) := contMDiff_Wsph.comp contMDiff_snd
  have T0 : ContMDiff 𝓘(ℝ, Amb (n 0)) 𝓘(ℝ, AmbI (IdxP n)) ∞
      (fun v : Amb (n 0) => emb (ν := fun k : Fin 2 => Fin (n k)) 0 (r 0 • v)) :=
    ((emb (ν := fun k : Fin 2 => Fin (n k)) 0).contDiff.comp
      (contDiff_const_smul (r 0))).contMDiff
  have T1 : ContMDiff 𝓘(ℝ, Amb (n 1)) 𝓘(ℝ, AmbI (IdxP n)) ∞
      (fun v : Amb (n 1) => emb (ν := fun k : Fin 2 => Fin (n k)) 1 (r 1 • v)) :=
    ((emb (ν := fun k : Fin 2 => Fin (n k)) 1).contDiff.comp
      (contDiff_const_smul (r 1))).contMDiff
  exact (T0.comp h1).add (T1.comp h2)

/-- The product of two stereographic parametrizations. -/
def prodParam (hσ : ∀ k, σ k = 1 ∨ σ k = -1) (y : E (n 0) × E (n 1)) : Sn (n 0) × Sn (n 1) :=
  (stereoPt (σ 0) (hσ 0) y.1, stereoPt (σ 1) (hσ 1) y.2)

theorem contMDiff_prodParam (hσ : ∀ k, σ k = 1 ∨ σ k = -1) :
    ContMDiff 𝓘(ℝ, E (n 0) × E (n 1)) 𝓘(ℝ, E (n 0) × E (n 1)) ∞ (prodParam n σ hσ) := by
  have h1 : ContMDiff 𝓘(ℝ, E (n 0) × E (n 1)) (𝓡 (n 0)) ∞
      (fun y : E (n 0) × E (n 1) => stereoPt (σ 0) (hσ 0) y.1) :=
    (contMDiff_stereoPt (hσ 0)).comp contDiff_fst.contMDiff
  have h2 : ContMDiff 𝓘(ℝ, E (n 0) × E (n 1)) (𝓡 (n 1)) ∞
      (fun y : E (n 0) × E (n 1) => stereoPt (σ 1) (hσ 1) y.2) :=
    (contMDiff_stereoPt (hσ 1)).comp contDiff_snd.contMDiff
  have h := h1.prodMk h2
  nth_rewrite 2 [modelWithCornersSelf_prod]
  exact h

/-- The product immersion in the product of stereographic charts, on `ℝ^{n 0} × ℝ^{n 1}`. -/
def prodX : E (n 0) × E (n 1) → AmbI (IdxP n) :=
  prodImm (fun k : Fin 2 => sWhit (n k) (σ k) (r k)) ∘ (splitEquiv n).symm

theorem Wprod_prodParam (hσ : ∀ k, σ k = 1 ∨ σ k = -1) (y : E (n 0) × E (n 1)) :
    Wprod n r (prodParam n σ hσ y) = prodX n σ r y := by
  simp only [Wprod, prodParam, prodX, Function.comp_apply, prodImm, Fin.sum_univ_two,
    res_zero_symm, res_one_symm, Wsph_stereoPt]
  rfl

variable {n σ r}

/-- The product immersion `prodX`, in the terms of `CWFlow`. -/
theorem prodX_cwflow (hn : ∀ k, 0 < n k) (hσ : ∀ k, σ k = 1 ∨ σ k = -1) (hr : ∀ k, 0 < r k) {c : ℝ}
    (hbal : ∀ k, 2 * (n k : ℝ) * (n k + 2) / r k ^ 4 = c) (y : E (n 0) × E (n 1)) :
    Function.Injective (fderiv ℝ (prodX n σ r) y) ∧
      (∀ a b, ⟪(J : AmbI (IdxP n) →L[ℝ] AmbI (IdxP n)) (fderiv ℝ (prodX n σ r) y a),
        fderiv ℝ (prodX n σ r) y b⟫ = 0) ∧
      CWFlow.flowVel (J : AmbI (IdxP n) →L[ℝ] AmbI (IdxP n)) (prodX n σ r) y =
        -c • CWFlow.perpOf (fderiv ℝ (prodX n σ r) y) (prodX n σ r y) := by
  have hYs : ContDiff ℝ ∞ (prodImm fun k : Fin 2 => sWhit (n k) (σ k) (r k)) :=
    contDiff_prodImm fun k => contDiff_sWhit _ _ _
  have hYI : ∀ x, IsImmersionAt (prodImm fun k : Fin 2 => sWhit (n k) (σ k) (r k)) x := fun x =>
    (whitney_product_lagrangian_immersion n σ r hσ hr x).1
  have hYL : ∀ x, IsLagrangianAt (prodImm fun k : Fin 2 => sWhit (n k) (σ k) (r k)) x := fun x =>
    (whitney_product_lagrangian_immersion n σ r hσ hr x).2
  have hYS := (whitney_product_shrinker_iff n hn σ r hσ hr c).2 hbal
  have hinj : ∀ x, Function.Injective
      (fderiv ℝ (prodImm fun k : Fin 2 => sWhit (n k) (σ k) (r k)) x) := fun x =>
    injective_fderiv (hYI x)
  have hfd := CWFlow.fderiv_comp_linearEquiv (splitEquiv n).symm
    (prodImm fun k : Fin 2 => sWhit (n k) (σ k) (r k)) y
  refine ⟨?_, fun a b => ?_, ?_⟩
  · intro u w huw
    apply (splitEquiv n).symm.injective
    apply hinj ((splitEquiv n).symm y)
    have h : fderiv ℝ (prodX n σ r) y u = fderiv ℝ (prodX n σ r) y w := huw
    rw [prodX, hfd] at h
    exact h
  · rw [prodX, hfd]
    exact lagrangian_fderiv (hYL _) _ _
  · refine CWFlow.shrinker_comp_linearEquiv (splitEquiv n).symm hYs hinj
      (J : AmbI (IdxP n) →L[ℝ] AmbI (IdxP n)) ?_
    rw [flowVel_eq hYs hYI, perpOf_eq_perp (hYI _)]
    exact hYS _ (mem_univ _)

theorem isLagImmersion_and_isShrinker_Wprod (hn : ∀ k, 0 < n k) (hr : ∀ k, 0 < r k) {c : ℝ}
    (hbal : ∀ k, 2 * (n k : ℝ) * (n k + 2) / r k ^ 4 = c) :
    CWFlow.IsLagImmersion (E (n 0) × E (n 1)) (J : AmbI (IdxP n) →L[ℝ] AmbI (IdxP n))
        (Wprod n r) ∧
      CWFlow.IsShrinker (E (n 0) × E (n 1)) (J : AmbI (IdxP n) →L[ℝ] AmbI (IdxP n))
        (Wprod n r) c := by
  refine CWFlow.isLagImmersion_and_isShrinker_of_param (contMDiff_Wprod n r) fun p => ?_
  obtain ⟨σ₀, hσ₀, y₀, hy₀⟩ := exists_stereoPt_cover p.1
  obtain ⟨σ₁, hσ₁, y₁, hy₁⟩ := exists_stereoPt_cover p.2
  have hσ : ∀ k : Fin 2, (![σ₀, σ₁] : Fin 2 → ℝ) k = 1 ∨ (![σ₀, σ₁] : Fin 2 → ℝ) k = -1 := by
    intro k
    fin_cases k
    · exact hσ₀
    · exact hσ₁
  refine ⟨univ, prodParam n ![σ₀, σ₁] hσ, prodX n ![σ₀, σ₁] r, (y₀, y₁), isOpen_univ, mem_univ _,
    ?_, (contMDiff_prodParam n _ hσ).contMDiffOn, fun y _ => Wprod_prodParam n _ r hσ y,
    ?_, fun y _ => (prodX_cwflow hn hσ hr hbal y).1,
    fun y _ => (prodX_cwflow hn hσ hr hbal y).2.1, fun y _ => (prodX_cwflow hn hσ hr hbal y).2.2⟩
  · exact Prod.ext hy₀ hy₁
  · exact ((contDiff_prodImm fun k => contDiff_sWhit _ _ _).comp
      (splitEquiv n).symm.contDiff).contDiffOn

/-- **Corollary 1 on `S^{n 0} × S^{n 1}`**: with equal collapse times the product is a Lagrangian immersion. -/
theorem isLagImmersion_Wprod (hn : ∀ k, 0 < n k) (hr : ∀ k, 0 < r k) {c : ℝ}
    (hbal : ∀ k, 2 * (n k : ℝ) * (n k + 2) / r k ^ 4 = c) :
    CWFlow.IsLagImmersion (E (n 0) × E (n 1)) (J : AmbI (IdxP n) →L[ℝ] AmbI (IdxP n))
      (Wprod n r) :=
  (isLagImmersion_and_isShrinker_Wprod hn hr hbal).1

/-- **Corollary 1 on `S^{n 0} × S^{n 1}`**: with equal collapse times the product is a self-shrinker. -/
theorem isShrinker_Wprod (hn : ∀ k, 0 < n k) (hr : ∀ k, 0 < r k) {c : ℝ}
    (hbal : ∀ k, 2 * (n k : ℝ) * (n k + 2) / r k ^ 4 = c) :
    CWFlow.IsShrinker (E (n 0) × E (n 1)) (J : AmbI (IdxP n) →L[ℝ] AmbI (IdxP n)) (Wprod n r) c :=
  (isLagImmersion_and_isShrinker_Wprod hn hr hbal).2

/-- **The flow of a product of two Whitney spheres with equal collapse times.** -/
theorem whitney_product_flow (hn : ∀ k, 0 < n k) (hr : ∀ k, 0 < r k) {c : ℝ}
    (hbal : ∀ k, 2 * (n k : ℝ) * (n k + 2) / r k ^ 4 = c) {r₀ T : ℝ} (hr₀ : 0 < r₀) (hT : 0 < T)
    (hTc : 4 * c * T < r₀ ^ 4) :
    (∃ χ : ℝ → ((Sn (n 0) × Sn (n 1)) ≃ₘ⟮𝓘(ℝ, E (n 0) × E (n 1)), 𝓘(ℝ, E (n 0) × E (n 1))⟯
        (Sn (n 0) × Sn (n 1))), (∀ p, χ 0 p = p) ∧
      CWFlow.IsFlow (E (n 0) × E (n 1)) (J : AmbI (IdxP n) →L[ℝ] AmbI (IdxP n)) T
        (fun t p => CWFlow.shrinkRadius c r₀ t • Wprod n r (χ t p))) ∧
    ∀ Φ : ℝ → Sn (n 0) × Sn (n 1) → AmbI (IdxP n),
      CWFlow.IsFlow (E (n 0) × E (n 1)) (J : AmbI (IdxP n) →L[ℝ] AmbI (IdxP n)) T Φ →
      (Φ 0 = fun p => r₀ • Wprod n r p) → ∀ t ∈ Icc (0 : ℝ) T,
        range (Φ t) = (fun v => CWFlow.shrinkRadius c r₀ t • v) '' range (Wprod n r) := by
  haveI : NeZero (Module.finrank ℝ (E (n 0) × E (n 1))) :=
    ⟨by
      have h0 := hn 0
      simp
      omega⟩
  have hdim : Module.finrank ℝ (AmbI (IdxP n)) = 2 * Module.finrank ℝ (E (n 0) × E (n 1)) := by
    simp [Fin.sum_univ_two, two_mul]
  refine ⟨CWFlow.exists_homothetic_flow (isLagImmersion_Wprod hn hr hbal)
    (isShrinker_Wprod hn hr hbal) hr₀ hT hTc, fun Φ hΦ h0 t ht => ?_⟩
  exact CWFlow.range_flow_of_shrinker (fun u v => inner_J_J u v) (fun v => J_J v) hdim
    (isLagImmersion_Wprod hn hr hbal) (isShrinker_Wprod hn hr hbal) hr₀ hT hTc hΦ h0 ht

/-- info: 'WhitneyFlow.whitney_product_flow' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms whitney_product_flow

/-- **Theorem 2(i) on `S¹ × S¹`**: the product of two Bernoulli lemniscates is a self-shrinker with
constant `6`, and for `0 < T < r₀⁴/24` its flow from scale `r₀` is the homothety
`ρ(t) = (r₀⁴ − 24t)^{1/4}`, uniquely. -/
theorem lemniscate_torus_flow {r₀ T : ℝ} (hr₀ : 0 < r₀) (hT : 0 < T) (hTc : 24 * T < r₀ ^ 4) :
    CWFlow.IsShrinker (E 1 × E 1) (J : AmbI (IdxP fun _ => 1) →L[ℝ] AmbI (IdxP fun _ => 1))
        (Wprod (fun _ => 1) fun _ => 1) 6 ∧
      ∀ Φ : ℝ → Sn 1 × Sn 1 → AmbI (IdxP fun _ => 1),
        CWFlow.IsFlow (E 1 × E 1) (J : AmbI (IdxP fun _ => 1) →L[ℝ] AmbI (IdxP fun _ => 1)) T Φ →
        (Φ 0 = fun p => r₀ • Wprod (fun _ => 1) (fun _ => 1) p) → ∀ t ∈ Icc (0 : ℝ) T,
          range (Φ t) = (fun v => CWFlow.shrinkRadius 6 r₀ t • v) ''
            range (Wprod (fun _ => 1) fun _ => 1) := by
  have hn : ∀ k : Fin 2, 0 < (fun _ : Fin 2 => 1) k := fun _ => one_pos
  have hr : ∀ k : Fin 2, (0 : ℝ) < (fun _ : Fin 2 => (1 : ℝ)) k := fun _ => one_pos
  have hbal : ∀ k : Fin 2, 2 * (((fun _ : Fin 2 => 1) k : ℕ) : ℝ) * (((fun _ : Fin 2 => 1) k : ℕ) + 2) /
      (fun _ : Fin 2 => (1 : ℝ)) k ^ 4 = 6 := fun _ => by norm_num
  exact ⟨isShrinker_Wprod hn hr hbal,
    (whitney_product_flow hn hr hbal hr₀ hT (by linarith)).2⟩

end WhitneyFlow
