import WhitneyGlobal.Angle
import Whitney.Theorem1
import DifferentialGeometry.Topology.Covering.SimplyConnected
import DifferentialGeometry.Topology.FundamentalGroup.Sphere
import DifferentialGeometry.Topology.Manifold.OpenEmbedding
import Mathlib.Geometry.Manifold.Instances.Sphere
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv

set_option autoImplicit false

set_option linter.unusedSectionVars false

/-!
# Theorem 4, last step: `F = R · U ∘ W_n ∘ Π`

Let `F : M → ℂⁿ` be a Lagrangian immersion of a compact connected manifold with the height `φ` and
`(½|F|²)² + φ² = R⁴/4`.  With `ϑ = kAngle F φ`, `s = tan(ϑ/2)` and `Y = (1 − is) F / R` we show
`|Y|² + s² = 1` and `F = R (1 + s²)⁻¹ (Y + i s Y)`.  If `Y` takes values in a Lagrangian `n`-plane `P`,
a unitary `U` with `U(ℝⁿ) = P` gives `G = (U⁻¹ Y, s) : M → Sⁿ ⊂ ℝⁿ × ℝ`; `G` is an immersion between
manifolds of the same dimension, hence a local diffeomorphism, hence a covering (`M` compact), and a
diffeomorphism for `n ≥ 2` (`Sⁿ` simply connected).  Then `F = R · U ∘ W_n ∘ G`.
-/

open scoped Manifold ContDiff Topology RealInnerProductSpace
open DifferentialGeometry DifferentialGeometry.Tensor.Coordinates
  DifferentialGeometry.Geometry.Operator

noncomputable section

namespace WhitneyGlobal

variable {n : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Whitney.E n) M]
  [IsManifold 𝓘(ℝ, Whitney.E n) ∞ M] [T2Space M] {F : M → Whitney.Amb n} {φ : M → ℝ} {R : ℝ}

/-- `s = tan(ϑ/2)`. -/
noncomputable def kS (F : M → Whitney.Amb n) (φ : M → ℝ) (x : M) : ℝ := Real.tan (kAngle F φ x / 2)

/-- `Y = (1 − is) F / R`. -/
noncomputable def kY (F : M → Whitney.Amb n) (φ : M → ℝ) (R : ℝ) (x : M) : Whitney.Amb n :=
  R⁻¹ • (F x - kS F φ x • Whitney.J (F x))

theorem cv_cos_half (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    0 < Real.cos (kAngle F φ x / 2) := by
  have h := kAngle_mem_Icc hR hK x
  have hpi := Real.pi_pos
  apply Real.cos_pos_of_mem_Ioo
  constructor <;> linarith [h.1, h.2]

theorem cv_one_add_mul_cos (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    (1 + kS F φ x ^ 2) * Real.cos (kAngle F φ x) = 1 - kS F φ x ^ 2 := by
  have hc := cv_cos_half hR hK x
  have h2 : Real.cos (kAngle F φ x) = 2 * Real.cos (kAngle F φ x / 2) ^ 2 - 1 := by
    rw [← Real.cos_two_mul]; congr 1; ring
  have hs := Real.sin_sq_add_cos_sq (kAngle F φ x / 2)
  unfold kS
  rw [Real.tan_eq_sin_div_cos, h2]
  generalize Real.cos (kAngle F φ x / 2) = c at *
  generalize Real.sin (kAngle F φ x / 2) = sn at *
  field_simp
  nlinarith [hs]

theorem normSq_kY_add (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    ‖kY F φ R x‖ ^ 2 + kS F φ x ^ 2 = 1 := by
  have hpol := (kAngle_polar hR hK x).1
  have hcs := cv_one_add_mul_cos hR hK x
  have hz : ⟪Whitney.J (F x), F x⟫ = 0 := Whitney.inner_J_self _
  have hJ : ‖Whitney.J (F x)‖ ^ 2 = ‖F x‖ ^ 2 := Whitney.hz_norm_J _
  have h1 : ‖F x - kS F φ x • Whitney.J (F x)‖ ^ 2 = (1 + kS F φ x ^ 2) * ‖F x‖ ^ 2 := by
    rw [norm_sub_sq_real, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs, hJ, real_inner_smul_right,
      real_inner_comm, hz]
    ring
  unfold kY
  rw [norm_smul, mul_pow, h1, hpol, Real.norm_eq_abs, sq_abs]
  have hR2 : R ^ 2 ≠ 0 := by positivity
  have : R⁻¹ ^ 2 * ((1 + kS F φ x ^ 2) * (R ^ 2 * Real.cos (kAngle F φ x))) =
      (1 + kS F φ x ^ 2) * Real.cos (kAngle F φ x) := by
    field_simp
  rw [this, hcs]; ring

theorem eq_whitney_kY (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) (x : M) :
    F x = R • ((1 + kS F φ x ^ 2)⁻¹ • (kY F φ R x + kS F φ x • Whitney.J (kY F φ R x))) := by
  have h : kY F φ R x + kS F φ x • Whitney.J (kY F φ R x) = (R⁻¹ * (1 + kS F φ x ^ 2)) • F x := by
    unfold kY
    simp only [map_smul, map_sub, Whitney.J_J]
    module
  rw [h, smul_smul, smul_smul]
  have hR0 : R ≠ 0 := hR.ne'
  have : R * ((1 + kS F φ x ^ 2)⁻¹ * (R⁻¹ * (1 + kS F φ x ^ 2))) = 1 := by
    have : (1 + kS F φ x ^ 2) ≠ 0 := by positivity
    field_simp
  rw [mul_assoc, this, one_smul]

/-! ### The unitary -/

theorem cv_J_basisFun_inl (j : Fin n) :
    Whitney.J (EuclideanSpace.basisFun (Fin n ⊕ Fin n) ℝ (Sum.inl j)) =
      EuclideanSpace.basisFun (Fin n ⊕ Fin n) ℝ (Sum.inr j) := by
  ext s; cases s <;> simp

theorem cv_J_basisFun_inr (j : Fin n) :
    Whitney.J (EuclideanSpace.basisFun (Fin n ⊕ Fin n) ℝ (Sum.inr j)) =
      -EuclideanSpace.basisFun (Fin n ⊕ Fin n) ℝ (Sum.inl j) := by
  ext s; cases s <;> simp

theorem cv_incl_single (j : Fin n) :
    Whitney.incl (EuclideanSpace.single j 1) =
      EuclideanSpace.basisFun (Fin n ⊕ Fin n) ℝ (Sum.inl j) := by
  ext s; cases s <;> simp

theorem cv_exists_unitary (b : Fin n → Whitney.Amb n) (hon : Orthonormal ℝ b)
    (hL : ∀ i j, ⟪Whitney.J (b i), b j⟫ = 0) :
    ∃ U : Whitney.Amb n ≃ₗᵢ[ℝ] Whitney.Amb n, (∀ v, U (Whitney.J v) = Whitney.J (U v)) ∧
      ∀ j, U (Whitney.incl (EuclideanSpace.single j 1)) = b j := by
  set w : Fin n ⊕ Fin n → Whitney.Amb n := Sum.elim b (fun j => Whitney.J (b j)) with hw
  have hwon : Orthonormal ℝ w := by
    rw [orthonormal_iff_ite]
    rintro (i | i) (j | j)
    · simpa [hw] using orthonormal_iff_ite.1 hon i j
    · simp only [hw, Sum.elim_inl, Sum.elim_inr]
      rw [real_inner_comm]; simpa using hL j i
    · simp only [hw, Sum.elim_inl, Sum.elim_inr]
      simpa using hL i j
    · simp only [hw, Sum.elim_inr, Whitney.inner_J_J]
      simpa using orthonormal_iff_ite.1 hon i j
  have hcard : Fintype.card (Fin n ⊕ Fin n) = Module.finrank ℝ (Whitney.Amb n) := by
    simp
  let B2 : OrthonormalBasis (Fin n ⊕ Fin n) ℝ (Whitney.Amb n) :=
    OrthonormalBasis.mk hwon (hwon.linearIndependent.span_eq_top_of_card_eq_finrank' hcard).ge
  have hB2 : ∀ i, B2 i = w i := fun i => by
    simp [B2, OrthonormalBasis.coe_mk]
  let B1 := EuclideanSpace.basisFun (Fin n ⊕ Fin n) ℝ
  let U : Whitney.Amb n ≃ₗᵢ[ℝ] Whitney.Amb n := B1.equiv B2 (Equiv.refl _)
  have hU : ∀ i, U (B1 i) = w i := fun i => by
    rw [← hB2]; exact B1.equiv_apply_basis B2 (Equiv.refl _) i
  refine ⟨U, ?_, ?_⟩
  · intro v
    have : (U.toLinearEquiv.toLinearMap ∘ₗ (Whitney.J : Whitney.Amb n →L[ℝ] Whitney.Amb n).toLinearMap) =
        (Whitney.J : Whitney.Amb n →L[ℝ] Whitney.Amb n).toLinearMap ∘ₗ U.toLinearEquiv.toLinearMap := by
      refine B1.toBasis.ext fun i => ?_
      rcases i with j | j
      · have h1 : B1.toBasis (Sum.inl j) = B1 (Sum.inl j) := rfl
        simp only [LinearMap.comp_apply, h1, ContinuousLinearMap.coe_coe]
        rw [cv_J_basisFun_inl]
        change U (B1 (Sum.inr j)) = Whitney.J (U (B1 (Sum.inl j)))
        rw [hU, hU]; rfl
      · have h1 : B1.toBasis (Sum.inr j) = B1 (Sum.inr j) := rfl
        simp only [LinearMap.comp_apply, h1, ContinuousLinearMap.coe_coe]
        rw [cv_J_basisFun_inr]
        change U (-B1 (Sum.inl j)) = Whitney.J (U (B1 (Sum.inr j)))
        rw [map_neg, hU, hU]
        simp [hw, Whitney.J_J]
    exact LinearMap.congr_fun this v
  · intro j
    rw [cv_incl_single, hU]; rfl

/-! ### The orthonormal basis of `P` and the coordinate map -/

theorem cv_exists_basis {P : Submodule ℝ (Whitney.Amb n)} (hPdim : Module.finrank ℝ P = n) :
    ∃ b : Fin n → Whitney.Amb n, Orthonormal ℝ b ∧ (∀ j, b j ∈ P) ∧
      ∀ v ∈ P, ∑ j, ⟪b j, v⟫ • b j = v := by
  let B : OrthonormalBasis (Fin n) ℝ P := (stdOrthonormalBasis ℝ P).reindex (finCongr hPdim)
  refine ⟨fun j => (B j : Whitney.Amb n), ?_, fun j => (B j).2, ?_⟩
  · rw [orthonormal_iff_ite]
    intro i j
    have := orthonormal_iff_ite.1 B.orthonormal i j
    simpa using this
  · intro v hv
    have h := B.sum_repr' ⟨v, hv⟩
    have h2 := congrArg (fun w : P => (w : Whitney.Amb n)) h
    simpa using h2

/-- The coordinates `v ↦ (⟨b j, v⟩)ⱼ`. -/
def cvProj (b : Fin n → Whitney.Amb n) : Whitney.Amb n →L[ℝ] Whitney.E n :=
  LinearMap.toContinuousLinearMap
    { toFun := fun v => WithLp.toLp 2 (fun j => ⟪b j, v⟫)
      map_add' := fun v w => by ext j; simp [inner_add_right]
      map_smul' := fun c v => by ext j; simp [inner_smul_right] }

theorem cvProj_apply (b : Fin n → Whitney.Amb n) (v : Whitney.Amb n) (j : Fin n) :
    cvProj b v j = ⟪b j, v⟫ := rfl

theorem cv_incl_cvProj {b : Fin n → Whitney.Amb n} {P : Submodule ℝ (Whitney.Amb n)}
    (hb : ∀ v ∈ P, ∑ j, ⟪b j, v⟫ • b j = v) {U : Whitney.Amb n ≃ₗᵢ[ℝ] Whitney.Amb n}
    (hUb : ∀ j, U (Whitney.incl (EuclideanSpace.single j 1)) = b j) {v : Whitney.Amb n} (hv : v ∈ P) :
    U (Whitney.incl (cvProj b v)) = v := by
  have h : cvProj b v = ∑ j, ⟪b j, v⟫ • (EuclideanSpace.single j (1 : ℝ) : Whitney.E n) := by
    ext j
    simp [cvProj_apply, Finset.sum_apply, Pi.single_apply]
  rw [h, map_sum, map_sum]
  simp only [map_smul, hUb]
  exact hb v hv

theorem cv_contMDiff_kS (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) (hR : 0 < R)
    (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (kS F φ) := by
  have hθ := contMDiff_kAngle hF hφ hR hK
  intro x
  have h1 : ContDiffAt ℝ ∞ Real.tan (kAngle F φ x / 2) :=
    Real.contDiffAt_tan.2 (cv_cos_half hR hK x).ne'
  have h2 : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (fun y => kAngle F φ y / 2) :=
    (contDiff_id.div_const (2 : ℝ)).contMDiff.comp hθ
  exact h1.contMDiffAt.comp x (h2 x)

/-- `S = ` the round sphere `Sⁿ ⊂ ℝⁿ × ℝ`. -/
instance cv_fact_finrank (n : ℕ) :
    Fact (Module.finrank ℝ (WithLp 2 (Whitney.E n × ℝ)) = n + 1) :=
  ⟨by
    rw [(WithLp.linearEquiv 2 ℝ (Whitney.E n × ℝ)).finrank_eq, Module.finrank_prod]
    simp⟩

/-- The map `Ψ(w, t) = R (1 + t²)⁻¹ (U w + t J U w)` with `A = U ∘ incl`. -/
def cvPsi (R : ℝ) (A : Whitney.E n →L[ℝ] Whitney.Amb n) (p : Whitney.E n × ℝ) : Whitney.Amb n :=
  R • ((1 + p.2 ^ 2)⁻¹ • (A p.1 + p.2 • Whitney.J (A p.1)))

theorem cv_contDiff_psi (R : ℝ) (A : Whitney.E n →L[ℝ] Whitney.Amb n) :
    ContDiff ℝ ∞ (cvPsi R A) := by
  unfold cvPsi
  have h1 : ContDiff ℝ ∞ (fun p : Whitney.E n × ℝ => A p.1) := A.contDiff.comp contDiff_fst
  have h2 : ContDiff ℝ ∞ (fun p : Whitney.E n × ℝ => p.2) := contDiff_snd
  have h3 : ContDiff ℝ ∞ (fun p : Whitney.E n × ℝ => (1 + p.2 ^ 2)⁻¹) :=
    (contDiff_const.add (h2.pow 2)).inv fun p => by positivity
  exact (contDiff_const (c := R)).smul (h3.smul (h1.add (h2.smul ((Whitney.J : Whitney.Amb n →L[ℝ] _).contDiff.comp h1))))

theorem cv_contMDiff_kY (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ) (hR : 0 < R)
    (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4) :
    ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ (kY F φ R) := by
  have hs := cv_contMDiff_kS hF hφ hR hK
  have hJF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ (fun x => Whitney.J (F x)) :=
    (Whitney.J : Whitney.Amb n →L[ℝ] Whitney.Amb n).contDiff.contMDiff.comp hF
  exact (contMDiff_const : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ (fun _ : M => R⁻¹)).smul (hF.sub (hs.smul hJF))

theorem cv_norm_incl (w : Whitney.E n) : ‖Whitney.incl w‖ = ‖w‖ := by
  have : ‖Whitney.incl w‖ ^ 2 = ‖w‖ ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq, Whitney.inner_incl]
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 this

/-- **Theorem 4, last step.** If `Y` takes values in a Lagrangian `n`-plane `P`, then `F = R · U ∘ W_n ∘ Π`
for a unitary `U` and a smooth finite covering `Π : M → Sⁿ` that is a local diffeomorphism, bijective for
`n ≥ 2`. -/
theorem exists_whitney_cover [CompactSpace M] [ConnectedSpace M]
    (hF : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) ∞ F)
    (himm : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x))
    (hLag : IsLagrangianImm F)
    (hφ : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) ∞ φ)
    (hdφ : ∀ (x : M) (v : TangentSpace 𝓘(ℝ, Whitney.E n) x),
      mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ) φ x v =
        ⟪Whitney.J (F x), mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v⟫)
    (hR : 0 < R) (hK : ∀ x, (‖F x‖ ^ 2 / 2) ^ 2 + φ x ^ 2 = R ^ 4 / 4)
    (hn : 1 ≤ n) {P : Submodule ℝ (Whitney.Amb n)} (hPdim : Module.finrank ℝ P = n)
    (hPLag : ∀ u ∈ P, ∀ w ∈ P, ⟪Whitney.J u, w⟫ = 0) (hY : ∀ x, kY F φ R x ∈ P) :
    ∃ (U : Whitney.Amb n ≃ₗᵢ[ℝ] Whitney.Amb n)
      (Pi : M → Metric.sphere (0 : WithLp 2 (Whitney.E n × ℝ)) 1),
      (∀ v, U (Whitney.J v) = Whitney.J (U v)) ∧
      ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) ∞ Pi ∧
      IsLocalDiffeomorph 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) ∞ Pi ∧ IsCoveringMap Pi ∧
      (2 ≤ n → Function.Bijective Pi) ∧
      ∀ x, F x = R • U (Whitney.whitneyMap (Pi x : WithLp 2 (Whitney.E n × ℝ)).fst
        (Pi x : WithLp 2 (Whitney.E n × ℝ)).snd) := by
  obtain ⟨b, hbon, hbP, hbsum⟩ := cv_exists_basis hPdim
  obtain ⟨U, hUJ, hUb⟩ := cv_exists_unitary b hbon (fun i j => hPLag _ (hbP i) _ (hbP j))
  set A : Whitney.E n →L[ℝ] Whitney.Amb n :=
    U.toContinuousLinearEquiv.toContinuousLinearMap.comp Whitney.incl with hA
  have hAw : ∀ w, A w = U (Whitney.incl w) := fun w => rfl
  have hAu : ∀ x, A (cvProj b (kY F φ R x)) = kY F φ R x := fun x =>
    cv_incl_cvProj hbsum hUb (hY x)
  have hnorm_u : ∀ x, ‖cvProj b (kY F φ R x)‖ = ‖kY F φ R x‖ := fun x => by
    conv_rhs => rw [← hAu x, hAw, LinearIsometryEquiv.norm_map, cv_norm_incl]
  have hs := cv_contMDiff_kS hF hφ hR hK
  have hu : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) ∞ (fun x => cvProj b (kY F φ R x)) :=
    (cvProj b).contDiff.contMDiff.comp (cv_contMDiff_kY hF hφ hR hK)
  obtain ⟨H, hHdef⟩ : ∃ H : M → Whitney.E n × ℝ, H = fun x => (cvProj b (kY F φ R x), kS F φ x) :=
    ⟨_, rfl⟩
  have hH : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n × ℝ) ∞ H := by
    rw [hHdef]; exact hu.prodMk_space hs
  have hFeq : cvPsi R A ∘ H = F := by
    funext x
    simp only [Function.comp_apply, hHdef, cvPsi, hAu]
    exact (eq_whitney_kY hR hK x).symm
  have hHinj : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n × ℝ) H x) := by
    intro x
    have hΨd : DifferentiableAt ℝ (cvPsi R A) (H x) :=
      ((cv_contDiff_psi R A).differentiable (by simp)).differentiableAt
    have e := mfderiv_comp x (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ, Whitney.E n × ℝ))
      (I'' := 𝓘(ℝ, Whitney.Amb n)) (g := cvPsi R A) (f := H) hΨd.mdifferentiableAt
      (hH.mdifferentiable (by simp) x)
    rw [hFeq] at e
    have h := himm x
    have key : ∀ v, mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.Amb n) F x v =
        (mfderiv 𝓘(ℝ, Whitney.E n × ℝ) 𝓘(ℝ, Whitney.Amb n) (cvPsi R A) (H x))
          (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n × ℝ) H x v) := fun v => by
      have := congrArg (fun L => L v) e
      exact this
    intro v w hvw
    apply h
    rw [key, key, hvw]
  have hFx : ∀ x, F x = R • U (Whitney.whitneyMap (H x).1 (H x).2) := by
    intro x
    have h1 : F x = cvPsi R A (H x) := (congrFun hFeq x).symm
    rw [h1]
    simp only [cvPsi, hAw, Whitney.whitneyMap, Whitney.cv, map_add, map_smul, hUJ]
    congr 1
    module
  let Θ := (WithLp.prodContinuousLinearEquiv 2 ℝ (Whitney.E n) ℝ).symm
  obtain ⟨G, hGdef⟩ : ∃ G : M → WithLp 2 (Whitney.E n × ℝ), G = fun x => Θ (H x) := ⟨_, rfl⟩
  have hG : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, WithLp 2 (Whitney.E n × ℝ)) ∞ G := by
    rw [hGdef]; exact Θ.contDiff.contMDiff.comp hH
  have hGfst : ∀ x, (G x).fst = (H x).1 := fun x => by rw [hGdef]; rfl
  have hGsnd : ∀ x, (G x).snd = (H x).2 := fun x => by rw [hGdef]; rfl
  have hGinj : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, WithLp 2 (Whitney.E n × ℝ)) G x) := by
    intro x
    have e := mfderiv_comp x (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ, Whitney.E n × ℝ))
      (I'' := 𝓘(ℝ, WithLp 2 (Whitney.E n × ℝ))) (g := Θ) (f := H)
      (Θ.differentiableAt.mdifferentiableAt) (hH.mdifferentiable (by simp) x)
    have key : ∀ v, mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, WithLp 2 (Whitney.E n × ℝ)) G x v =
        Θ (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n × ℝ) H x v) := fun v => by
      have h2 := congrArg (fun L => L v) e
      have h3 : (Θ ∘ H) = G := by rw [hGdef]; rfl
      rw [h3] at h2
      have hΘ : mfderiv 𝓘(ℝ, Whitney.E n × ℝ) 𝓘(ℝ, WithLp 2 (Whitney.E n × ℝ)) Θ (H x) =
          Θ.toContinuousLinearMap := by
        rw [mfderiv_eq_fderiv]; exact Θ.toContinuousLinearMap.fderiv
      rw [hΘ] at h2
      exact h2
    intro v w hvw
    apply hHinj x
    apply Θ.injective
    rw [← key, ← key, hvw]
  have hH1 : ∀ x, (H x).1 = cvProj b (kY F φ R x) := fun x => by rw [hHdef]
  have hH2 : ∀ x, (H x).2 = kS F φ x := fun x => by rw [hHdef]
  have hnormG : ∀ x, ‖G x‖ = 1 := by
    intro x
    have h2 : ‖G x‖ ^ 2 = 1 := by
      rw [WithLp.prod_norm_sq_eq_of_L2, hGfst, hGsnd, hH1, hH2, hnorm_u, Real.norm_eq_abs, sq_abs]
      exact normSq_kY_add hR hK x
    exact (sq_eq_sq₀ (norm_nonneg _) zero_le_one).1 (by simpa using h2)
  have hmem : ∀ x, G x ∈ Metric.sphere (0 : WithLp 2 (Whitney.E n × ℝ)) 1 := fun x => by
    rw [mem_sphere_zero_iff_norm]; exact hnormG x
  let Pi : M → Metric.sphere (0 : WithLp 2 (Whitney.E n × ℝ)) 1 := Set.codRestrict G _ hmem
  have hPi : ContMDiff 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) ∞ Pi :=
    ContMDiff.codRestrict_sphere (n := n) hG hmem
  have hPiinj : ∀ x, Function.Injective (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) Pi x) := by
    intro x
    have e := mfderiv_comp x (I := 𝓘(ℝ, Whitney.E n)) (I' := 𝓘(ℝ, Whitney.E n))
      (I'' := 𝓘(ℝ, WithLp 2 (Whitney.E n × ℝ)))
      (g := ((↑) : Metric.sphere (0 : WithLp 2 (Whitney.E n × ℝ)) 1 → WithLp 2 (Whitney.E n × ℝ)))
      (f := Pi) ((contMDiff_coe_sphere (m := ∞) (n := n)).mdifferentiable (by simp) (Pi x))
      (hPi.mdifferentiable (by simp) x)
    have h3 : (((↑) : Metric.sphere (0 : WithLp 2 (Whitney.E n × ℝ)) 1 → WithLp 2 (Whitney.E n × ℝ)) ∘ Pi) = G := rfl
    rw [h3] at e
    have key : ∀ v, mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, WithLp 2 (Whitney.E n × ℝ)) G x v =
        (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, WithLp 2 (Whitney.E n × ℝ))
          (((↑) : Metric.sphere (0 : WithLp 2 (Whitney.E n × ℝ)) 1 → WithLp 2 (Whitney.E n × ℝ)))
          (Pi x)) (mfderiv 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) Pi x v) := fun v => by
      have h2 := congrArg (fun L => L v) e
      exact h2
    intro v w hvw
    apply hGinj x
    rw [key, key, hvw]
  have hloc : IsLocalDiffeomorph 𝓘(ℝ, Whitney.E n) 𝓘(ℝ, Whitney.E n) ∞ Pi :=
    DifferentialGeometry.Topology.Manifold.isLocalDiffeomorph_of_injective_mfderiv Pi hPi hPiinj rfl
  have hcov : IsCoveringMap Pi := hloc.isLocalHomeomorph.covering_compact
  refine ⟨U, Pi, hUJ, hPi, hloc, hcov, ?_, ?_⟩
  · intro h2
    let v : WithLp 2 (Whitney.E n × ℝ) := WithLp.toLp 2 (0, 1)
    have hvn : ‖v‖ = 1 := by
      have : ‖v‖ ^ 2 = 1 := by rw [WithLp.prod_norm_sq_eq_of_L2]; simp [v, WithLp.fst, WithLp.snd]
      exact (sq_eq_sq₀ (norm_nonneg _) zero_le_one).1 (by simpa using this)
    have hv0 : v ≠ 0 := by intro h; rw [h] at hvn; simp at hvn
    have hfin := Submodule.finrank_orthogonal_span_singleton (𝕜 := ℝ) (n := n) hv0
    have hrank : 1 < Module.rank ℝ ((ℝ ∙ v)ᗮ) := by
      rw [← Module.finrank_eq_rank', hfin]; exact_mod_cast h2
    haveI := DifferentialGeometry.Topology.simplyConnectedSpace_sphere_of_orthogonal_rank_gt_one
      v hvn hrank
    haveI : LocallyPathConnectedSpace (Metric.sphere (0 : WithLp 2 (Whitney.E n × ℝ)) 1) :=
      ChartedSpace.locallyPathConnectedSpace (Whitney.E n) _
    exact hcov.bijective_sc
  · intro x
    rw [hFx x]
    have hx : (Pi x : WithLp 2 (Whitney.E n × ℝ)) = G x := rfl
    rw [hx, hGfst, hGsnd]

/-- info: 'WhitneyGlobal.exists_whitney_cover' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exists_whitney_cover

end WhitneyGlobal
