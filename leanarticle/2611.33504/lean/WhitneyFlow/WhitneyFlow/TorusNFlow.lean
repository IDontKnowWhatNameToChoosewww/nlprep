import WhitneyFlow.TorusFlow
import Whitney.TorusN
import Whitney.Noncongruence

/-!
# The flow of the Chen–Warren tori `F_{N;m₁,m₂}` on `S¹ × S¹`, for every `N ≥ 1`

The tori of `Whitney.TorusN` as maps of the closed manifold `T² = Sn 1 × Sn 1`, with the profile curve
`z_N = (√(N+1) + √N w)^{N+1} / (√N + √(N+1) w)^N` written in the circle coordinates `w = x + iy`, and `ψ`
as in `TorusFlow.lean`:

* `isLagImmersion_and_isShrinker_FtorN`: a Lagrangian immersion and a self-shrinker with constant
  `c_N = 4/(N(N+1))`;
* `torusN_flow`: `ρ(t) F_{N;m₁,m₂} ∘ χ t`, `ρ(t) = (r₀⁴ − 4 c_N t)^{1/4}`, solves the flow on `[0, T]`, and
  every solution from `r₀ F_{N;m₁,m₂}` has image `ρ(t) F_{N;m₁,m₂}(T²)` at time `t`.
-/

set_option autoImplicit false

open Whitney Whitney.TorusN Set

open scoped ContDiff Manifold InnerProductSpace RealInnerProductSpace

noncomputable section

namespace WhitneyFlow

/-! ### The profile curve in circle coordinates -/

/-- `z_N` as a function of `w ∈ ℂ`. -/
def tnf_zFun (N : ℕ) (w : ℂ) : ℂ :=
  (((Real.sqrt (N + 1) : ℝ) : ℂ) + ((Real.sqrt N : ℝ) : ℂ) * w) ^ (N + 1) /
    (((Real.sqrt N : ℝ) : ℂ) + ((Real.sqrt (N + 1) : ℝ) : ℂ) * w) ^ N

/-- The real part of `z_N(x + iy)`. -/
def reN (N : ℕ) (x y : ℝ) : ℝ := (tnf_zFun N ((x : ℂ) + (y : ℂ) * Complex.I)).re

/-- The imaginary part of `z_N(x + iy)`. -/
def imN (N : ℕ) (x y : ℝ) : ℝ := (tnf_zFun N ((x : ℂ) + (y : ℂ) * Complex.I)).im

/-- **The torus `F_{N;m₁,m₂}` on `S¹ × S¹`.** -/
def FtorN (N m₁ m₂ : ℕ) (pq : Sn 1 × Sn 1) : Amb 2 :=
  cv (reN N (uOf (pq.1 : Rn1 1) 0) (sOf (pq.1 : Rn1 1)))
    (imN N (uOf (pq.1 : Rn1 1) 0) (sOf (pq.1 : Rn1 1)))
    (psiAmb m₁ m₂ (uOf (pq.2 : Rn1 1) 0) (sOf (pq.2 : Rn1 1)))

theorem tnf_zFun_cos (N : ℕ) (θ : ℝ) :
    tnf_zFun N ((Real.cos θ : ℂ) + (Real.sin θ : ℂ) * Complex.I) = zN N θ := by
  rw [← tn_E_eq θ]
  exact (tn_z_eq N θ).symm

theorem tnf_reN_cos (N : ℕ) (θ : ℝ) : reN N (Real.cos θ) (Real.sin θ) = (zN N θ).re := by
  rw [reN, tnf_zFun_cos]

theorem tnf_imN_cos (N : ℕ) (θ : ℝ) : imN N (Real.cos θ) (Real.sin θ) = (zN N θ).im := by
  rw [imN, tnf_zFun_cos]

theorem tnf_den_ne {N : ℕ} (hN : 0 < N) (p : Sn 1) :
    (((Real.sqrt N : ℝ) : ℂ) + ((Real.sqrt (N + 1) : ℝ) : ℂ) *
      (((uOf (p : Rn1 1) 0 : ℝ) : ℂ) + ((sOf (p : Rn1 1) : ℝ) : ℂ) * Complex.I)) ^ N ≠ 0 := by
  obtain ⟨θ, hc, hs⟩ := exists_angle _ _ (sph_sq p)
  refine pow_ne_zero _ ?_
  have := tn_w_ne hN θ
  unfold tn_w at this
  rwa [tn_E_eq, hc, hs] at this

theorem tnf_contDiffAt_zq {N : ℕ} (hN : 0 < N) (p : Sn 1) :
    ContDiffAt ℝ ∞ (fun q : Rn1 1 =>
      tnf_zFun N (((uOf q 0 : ℝ) : ℂ) + ((sOf q : ℝ) : ℂ) * Complex.I)) (p : Rn1 1) := by
  have hx : ContDiff ℝ ∞ fun q : Rn1 1 => uOf q 0 :=
    (EuclideanSpace.proj (0 : Fin 1)).contDiff.comp uOf.contDiff
  have hy : ContDiff ℝ ∞ fun q : Rn1 1 => sOf q := sOf.contDiff
  have hz : ContDiff ℝ ∞ fun q : Rn1 1 => ((uOf q 0 : ℝ) : ℂ) + ((sOf q : ℝ) : ℂ) * Complex.I :=
    (Complex.ofRealCLM.contDiff.comp hx).add ((Complex.ofRealCLM.contDiff.comp hy).mul contDiff_const)
  have hu : ContDiff ℝ ∞ fun q : Rn1 1 => (((Real.sqrt (N + 1) : ℝ) : ℂ) +
      ((Real.sqrt N : ℝ) : ℂ) * (((uOf q 0 : ℝ) : ℂ) + ((sOf q : ℝ) : ℂ) * Complex.I)) :=
    contDiff_const.add (contDiff_const.mul hz)
  have hw : ContDiff ℝ ∞ fun q : Rn1 1 => (((Real.sqrt N : ℝ) : ℂ) +
      ((Real.sqrt (N + 1) : ℝ) : ℂ) * (((uOf q 0 : ℝ) : ℂ) + ((sOf q : ℝ) : ℂ) * Complex.I)) :=
    contDiff_const.add (contDiff_const.mul hz)
  have h := (hu.pow (N + 1)).contDiffAt.mul ((hw.pow N).contDiffAt.inv (tnf_den_ne hN p))
  have e : (fun q : Rn1 1 => tnf_zFun N (((uOf q 0 : ℝ) : ℂ) + ((sOf q : ℝ) : ℂ) * Complex.I)) =
      fun q : Rn1 1 => (((Real.sqrt (N + 1) : ℝ) : ℂ) +
      ((Real.sqrt N : ℝ) : ℂ) * (((uOf q 0 : ℝ) : ℂ) + ((sOf q : ℝ) : ℂ) * Complex.I)) ^ (N + 1) *
      ((((Real.sqrt N : ℝ) : ℂ) + ((Real.sqrt (N + 1) : ℝ) : ℂ) *
      (((uOf q 0 : ℝ) : ℂ) + ((sOf q : ℝ) : ℂ) * Complex.I)) ^ N)⁻¹ :=
    funext fun _ => div_eq_mul_inv _ _
  rw [e]
  exact h

theorem tnf_contMDiff_reS {N : ℕ} (hN : 0 < N) :
    ContMDiff (𝓡 1) 𝓘(ℝ, ℝ) ∞ (fun p : Sn 1 => reN N (uOf (p : Rn1 1) 0) (sOf (p : Rn1 1))) := by
  have : Fact (Module.finrank ℝ (Rn1 1) = 1 + 1) := ⟨finrank_euclideanSpace_fin⟩
  intro p
  have hc : ContMDiff (𝓡 1) 𝓘(ℝ, Rn1 1) ∞ ((↑) : Sn 1 → Rn1 1) := contMDiff_coe_sphere
  have h : ContDiffAt ℝ ∞ (fun q : Rn1 1 => reN N (uOf q 0) (sOf q)) (p : Rn1 1) :=
    Complex.reCLM.contDiff.contDiffAt.comp (p : Rn1 1) (tnf_contDiffAt_zq hN p)
  have h' : ContMDiffAt 𝓘(ℝ, Rn1 1) 𝓘(ℝ, ℝ) ∞ (fun q : Rn1 1 => reN N (uOf q 0) (sOf q)) (p : Rn1 1) :=
    h.contMDiffAt
  exact h'.comp p (hc p)

theorem tnf_contMDiff_imS {N : ℕ} (hN : 0 < N) :
    ContMDiff (𝓡 1) 𝓘(ℝ, ℝ) ∞ (fun p : Sn 1 => imN N (uOf (p : Rn1 1) 0) (sOf (p : Rn1 1))) := by
  have : Fact (Module.finrank ℝ (Rn1 1) = 1 + 1) := ⟨finrank_euclideanSpace_fin⟩
  intro p
  have hc : ContMDiff (𝓡 1) 𝓘(ℝ, Rn1 1) ∞ ((↑) : Sn 1 → Rn1 1) := contMDiff_coe_sphere
  have h : ContDiffAt ℝ ∞ (fun q : Rn1 1 => imN N (uOf q 0) (sOf q)) (p : Rn1 1) :=
    Complex.imCLM.contDiff.contDiffAt.comp (p : Rn1 1) (tnf_contDiffAt_zq hN p)
  have h' : ContMDiffAt 𝓘(ℝ, Rn1 1) 𝓘(ℝ, ℝ) ∞ (fun q : Rn1 1 => imN N (uOf q 0) (sOf q)) (p : Rn1 1) :=
    h.contMDiffAt
  exact h'.comp p (hc p)

theorem contMDiff_FtorN {N : ℕ} (hN : 0 < N) (m₁ m₂ : ℕ) :
    ContMDiff 𝓘(ℝ, E 1 × E 1) 𝓘(ℝ, Amb 2) ∞ (FtorN N m₁ m₂) := by
  have : Fact (Module.finrank ℝ (Rn1 1) = 1 + 1) := ⟨finrank_euclideanSpace_fin⟩
  rw [modelWithCornersSelf_prod]
  have hA : ContMDiff ((𝓡 1).prod (𝓡 1)) 𝓘(ℝ, ℝ) ∞
      (fun pq : Sn 1 × Sn 1 => reN N (uOf (pq.1 : Rn1 1) 0) (sOf (pq.1 : Rn1 1))) :=
    (tnf_contMDiff_reS hN).comp contMDiff_fst
  have hB : ContMDiff ((𝓡 1).prod (𝓡 1)) 𝓘(ℝ, ℝ) ∞
      (fun pq : Sn 1 × Sn 1 => imN N (uOf (pq.1 : Rn1 1) 0) (sOf (pq.1 : Rn1 1))) :=
    (tnf_contMDiff_imS hN).comp contMDiff_fst
  have hψ : ContMDiff ((𝓡 1).prod (𝓡 1)) 𝓘(ℝ, Amb 2) ∞
      (fun pq : Sn 1 × Sn 1 => psiAmb m₁ m₂ (uOf (pq.2 : Rn1 1) 0) (sOf (pq.2 : Rn1 1))) :=
    ((contDiff_psiAmb m₁ m₂).contMDiff.comp
      (contMDiff_coe_sphere : ContMDiff (𝓡 1) 𝓘(ℝ, Rn1 1) ∞ ((↑) : Sn 1 → Rn1 1))).comp
      contMDiff_snd
  exact (hA.smul hψ).add (hB.smul ((ContinuousLinearMap.contDiff (n := ∞) (J : Amb 2 →L[ℝ] Amb 2)).contMDiff.comp hψ))

/-! ### Comparison with `Whitney.torusN` -/

theorem FtorN_torParam (N m₁ m₂ : ℕ) (y : E 1 × E 1) :
    FtorN N m₁ m₂ (torParam y) = torusN N (m₁ : ℝ) (m₂ : ℝ) (pt (y.1 0) (y.2 0)) := by
  simp only [FtorN, torParam, uOf_circPt, sOf_circPt, torusN, prof, pt_zero, pt_one, tnf_reN_cos,
    tnf_imN_cos, psiAmb_cos]

/-- The torus in the parameters of `E 1 × E 1`. -/
def torXN (N : ℕ) (m₁ m₂ : ℝ) : E 1 × E 1 → Amb 2 := torusN N m₁ m₂ ∘ ⇑Bequiv

theorem torXN_cwflow {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) (y : E 1 × E 1) :
    Function.Injective (fderiv ℝ (torXN N m₁ m₂) y) ∧
      (∀ a b, ⟪(J : Amb 2 →L[ℝ] Amb 2) (fderiv ℝ (torXN N m₁ m₂) y a),
        fderiv ℝ (torXN N m₁ m₂) y b⟫ = 0) ∧
      CWFlow.flowVel (J : Amb 2 →L[ℝ] Amb 2) (torXN N m₁ m₂) y =
        -(4 / ((N : ℝ) * (N + 1))) • CWFlow.perpOf (fderiv ℝ (torXN N m₁ m₂) y) (torXN N m₁ m₂ y) := by
  have hYs : ContDiff ℝ ∞ (torusN N m₁ m₂) := nc_contDiff_torusN hN m₁ m₂
  have hS := torusN_self_shrinker hN hm₁ hm₂
  have hYI : ∀ x, IsImmersionAt (torusN N m₁ m₂) x := fun x => (hS.1 x).1
  have hYL : ∀ x, IsLagrangianAt (torusN N m₁ m₂) x := fun x => (hS.1 x).2
  have hinj : ∀ x, Function.Injective (fderiv ℝ (torusN N m₁ m₂) x) := fun x =>
    injective_fderiv (hYI x)
  have hfd := CWFlow.fderiv_comp_linearEquiv Bequiv (torusN N m₁ m₂) y
  refine ⟨?_, fun a b => ?_, ?_⟩
  · intro u w huw
    apply Bequiv.injective
    apply hinj (Bequiv y)
    have h : fderiv ℝ (torXN N m₁ m₂) y u = fderiv ℝ (torXN N m₁ m₂) y w := huw
    rw [torXN, hfd] at h
    exact h
  · rw [torXN, hfd]
    exact lagrangian_fderiv (hYL _) _ _
  · refine CWFlow.shrinker_comp_linearEquiv Bequiv hYs hinj (J : Amb 2 →L[ℝ] Amb 2) ?_
    rw [flowVel_eq hYs hYI, perpOf_eq_perp (hYI _)]
    exact hS.2 _ (mem_univ _)

theorem isLagImmersion_and_isShrinker_FtorN {N m₁ m₂ : ℕ} (hN : 0 < N) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    CWFlow.IsLagImmersion (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) (FtorN N m₁ m₂) ∧
      CWFlow.IsShrinker (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) (FtorN N m₁ m₂)
        (4 / ((N : ℝ) * (N + 1))) := by
  have h₁ : (0 : ℝ) < m₁ := Nat.cast_pos.2 hm₁
  have h₂ : (0 : ℝ) < m₂ := Nat.cast_pos.2 hm₂
  refine CWFlow.isLagImmersion_and_isShrinker_of_param (contMDiff_FtorN hN m₁ m₂) fun p => ?_
  obtain ⟨θ₀, hθ₀⟩ := exists_circPt p.1
  obtain ⟨θ₁, hθ₁⟩ := exists_circPt p.2
  refine ⟨univ, torParam, torXN N m₁ m₂,
    (EuclideanSpace.single (0 : Fin 1) θ₀, EuclideanSpace.single (0 : Fin 1) θ₁), isOpen_univ,
    mem_univ _, ?_, contMDiff_torParam.contMDiffOn, fun y _ => ?_, ?_,
    fun y _ => (torXN_cwflow hN h₁ h₂ y).1, fun y _ => (torXN_cwflow hN h₁ h₂ y).2.1,
    fun y _ => (torXN_cwflow hN h₁ h₂ y).2.2⟩
  · refine Prod.ext ?_ ?_
    · simpa [torParam] using hθ₀
    · simpa [torParam] using hθ₁
  · rw [FtorN_torParam]
    exact (congrArg (torusN N (m₁ : ℝ) (m₂ : ℝ)) (Bequiv_apply y)).symm
  · exact ((nc_contDiff_torusN hN _ _).comp Bequiv.contDiff).contDiffOn

/-- **Theorem 2(ii) on `S¹ × S¹`**: the torus `F_{N;m₁,m₂}` is a Lagrangian immersion. -/
theorem isLagImmersion_FtorN {N m₁ m₂ : ℕ} (hN : 0 < N) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    CWFlow.IsLagImmersion (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) (FtorN N m₁ m₂) :=
  (isLagImmersion_and_isShrinker_FtorN hN hm₁ hm₂).1

/-- **Theorem 2(ii) on `S¹ × S¹`**: the torus `F_{N;m₁,m₂}` is a self-shrinker with constant
`4/(N(N+1))`. -/
theorem isShrinker_FtorN {N m₁ m₂ : ℕ} (hN : 0 < N) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    CWFlow.IsShrinker (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) (FtorN N m₁ m₂)
      (4 / ((N : ℝ) * (N + 1))) :=
  (isLagImmersion_and_isShrinker_FtorN hN hm₁ hm₂).2

/-- **The flow of the Chen–Warren tori `F_{N;m₁,m₂}`**: they move by homothety
`ρ(t) = (r₀⁴ − 4 c_N t)^{1/4}`, `c_N = 4/(N(N+1))`, on `[0, T]` for `4 c_N T < r₀⁴`, and that is the only
solution from `r₀ F_{N;m₁,m₂}`. -/
theorem torusN_flow {N m₁ m₂ : ℕ} (hN : 0 < N) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) {r₀ T : ℝ}
    (hr₀ : 0 < r₀) (hT : 0 < T) (hTc : 4 * (4 / ((N : ℝ) * (N + 1))) * T < r₀ ^ 4) :
    (∃ χ : ℝ → ((Sn 1 × Sn 1) ≃ₘ⟮𝓘(ℝ, E 1 × E 1), 𝓘(ℝ, E 1 × E 1)⟯ (Sn 1 × Sn 1)),
        (∀ p, χ 0 p = p) ∧
      CWFlow.IsFlow (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) T
        (fun t p => CWFlow.shrinkRadius (4 / ((N : ℝ) * (N + 1))) r₀ t • FtorN N m₁ m₂ (χ t p))) ∧
    ∀ Φ : ℝ → Sn 1 × Sn 1 → Amb 2, CWFlow.IsFlow (E 1 × E 1) (J : Amb 2 →L[ℝ] Amb 2) T Φ →
      (Φ 0 = fun p => r₀ • FtorN N m₁ m₂ p) → ∀ t ∈ Icc (0 : ℝ) T,
        range (Φ t) = (fun v => CWFlow.shrinkRadius (4 / ((N : ℝ) * (N + 1))) r₀ t • v) ''
          range (FtorN N m₁ m₂) := by
  have : NeZero (Module.finrank ℝ (E 1 × E 1)) := ⟨by simp⟩
  have hdim : Module.finrank ℝ (Amb 2) = 2 * Module.finrank ℝ (E 1 × E 1) := by
    simp
  refine ⟨CWFlow.exists_homothetic_flow (isLagImmersion_FtorN hN hm₁ hm₂)
    (isShrinker_FtorN hN hm₁ hm₂) hr₀ hT hTc, fun Φ hΦ h0 t ht => ?_⟩
  exact CWFlow.range_flow_of_shrinker (fun u v => inner_J_J u v) (fun v => J_J v) hdim
    (isLagImmersion_FtorN hN hm₁ hm₂) (isShrinker_FtorN hN hm₁ hm₂) hr₀ hT hTc hΦ h0 ht

/-- info: 'WhitneyFlow.torusN_flow' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms torusN_flow

end WhitneyFlow
