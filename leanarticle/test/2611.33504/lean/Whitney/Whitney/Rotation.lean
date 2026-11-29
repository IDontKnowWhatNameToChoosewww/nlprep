import Whitney.Profile
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Analysis.InnerProductSpace.PiL2

/-!
# The rotation group of a constant-coefficient Legendrian curve in `S³`

If `ψ'' = −ψ + η Jψ'` is a unit-speed Legendrian curve then `ψ, Jψ, ψ', Jψ'` is an orthonormal frame of
`ℂ²`, and the linear isometries `U δ` carrying the frame at `0` to the frame at `δ` form a one-parameter
group commuting with `J`, with `U δ ψ(τ) = ψ(τ + δ)` (`exists_rotation_group`).
-/

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

section Frame

variable {ψ ψ1 : ℝ → Amb 2}

/-- The frame `ψ, Jψ, ψ', Jψ'` at `τ`. -/
def legFrame (ψ ψ1 : ℝ → Amb 2) (τ : ℝ) : Fin 4 → Amb 2 :=
  ![ψ τ, J (ψ τ), ψ1 τ, J (ψ1 τ)]

theorem legFrame_orthonormal (F : IsLegFrame ψ ψ1 1) (τ : ℝ) : Orthonormal ℝ (legFrame ψ ψ1 τ) := by
  rw [orthonormal_iff_ite]
  have h1 := F.norm τ
  have h2 := F.speed τ
  have h3 := F.orth τ
  have h4 := F.leg τ
  have h3' := F.orth' τ
  have h4' := F.leg' τ
  have a1 : ⟪J (ψ τ), ψ τ⟫ = 0 := inner_J_self _
  have a2 : ⟪J (ψ τ), J (ψ τ)⟫ = 1 := by rw [inner_J_J]; exact h1
  have a3 : ⟪J (ψ τ), ψ1 τ⟫ = 0 := by rw [inner_J_left, h4]; simp
  have a4 : ⟪J (ψ τ), J (ψ1 τ)⟫ = 0 := by rw [inner_J_J]; exact h3
  have a5 : ⟪ψ1 τ, J (ψ1 τ)⟫ = 0 := inner_self_J _
  have a6 : ⟪J (ψ1 τ), ψ τ⟫ = 0 := by rw [real_inner_comm]; exact h4
  have a7 : ⟪J (ψ1 τ), J (ψ τ)⟫ = 0 := by rw [inner_J_J]; exact h3'
  have a8 : ⟪J (ψ1 τ), ψ1 τ⟫ = 0 := inner_J_self _
  have a9 : ⟪J (ψ1 τ), J (ψ1 τ)⟫ = 1 := by rw [inner_J_J]; exact h2
  have a10 : ⟪ψ τ, J (ψ τ)⟫ = 0 := inner_self_J _
  have nrm : ∀ x : Amb 2, ⟪x, x⟫ = 1 → ‖x‖ = 1 := fun x hx => by
    rw [real_inner_self_eq_norm_sq] at hx
    exact (pow_eq_one_iff_of_nonneg (norm_nonneg _) two_ne_zero).1 hx
  have n1 := nrm _ h1
  have n2 := nrm _ h2
  have n3 := nrm _ a2
  have n4 := nrm _ a9
  intro i j
  fin_cases i <;> fin_cases j <;>
    simp [legFrame, n1, n2, n3, n4, h3, h4, h3', h4', a1, a2, a3, a4, a5, a6, a7, a8, a9, a10]

theorem finrank_amb_two : Module.finrank ℝ (Amb 2) = 4 := by
  simp [finrank_euclideanSpace]

/-- The frame at `τ`, as an orthonormal basis. -/
def legBasis (F : IsLegFrame ψ ψ1 1) (τ : ℝ) : OrthonormalBasis (Fin 4) ℝ (Amb 2) :=
  OrthonormalBasis.mk (legFrame_orthonormal F τ)
    (by
      have := (legFrame_orthonormal F τ).linearIndependent.span_eq_top_of_card_eq_finrank
        (by rw [finrank_amb_two]; simp)
      exact this.ge)

theorem legBasis_apply (F : IsLegFrame ψ ψ1 1) (τ : ℝ) (i : Fin 4) :
    legBasis F τ i = legFrame ψ ψ1 τ i := by
  simp [legBasis]

/-- The isometry taking the frame at `0` to the frame at `δ`. -/
def rotU (F : IsLegFrame ψ ψ1 1) (δ : ℝ) : Amb 2 ≃ₗᵢ[ℝ] Amb 2 :=
  (legBasis F 0).equiv (legBasis F δ) (Equiv.refl _)

theorem rotU_frame (F : IsLegFrame ψ ψ1 1) (δ : ℝ) (i : Fin 4) :
    rotU F δ (legFrame ψ ψ1 0 i) = legFrame ψ ψ1 δ i := by
  have := OrthonormalBasis.equiv_apply_basis (legBasis F 0) (legBasis F δ) (Equiv.refl _) i
  rw [legBasis_apply, legBasis_apply] at this
  exact this

theorem ext_frame (F : IsLegFrame ψ ψ1 1) {f g : Amb 2 →ₗ[ℝ] Amb 2}
    (h : ∀ i, f (legFrame ψ ψ1 0 i) = g (legFrame ψ ψ1 0 i)) : f = g := by
  refine (legBasis F 0).toBasis.ext fun i => ?_
  rw [OrthonormalBasis.coe_toBasis, legBasis_apply]
  exact h i

theorem rotU_comm_J (F : IsLegFrame ψ ψ1 1) (δ : ℝ) (v : Amb 2) :
    rotU F δ (J v) = J (rotU F δ v) := by
  have e0 : rotU F δ (ψ 0) = ψ δ := rotU_frame F δ 0
  have e1 : rotU F δ (J (ψ 0)) = J (ψ δ) := rotU_frame F δ 1
  have e2 : rotU F δ (ψ1 0) = ψ1 δ := rotU_frame F δ 2
  have e3 : rotU F δ (J (ψ1 0)) = J (ψ1 δ) := rotU_frame F δ 3
  have h : ((rotU F δ).toLinearEquiv.toLinearMap ∘ₗ (J : Amb 2 →L[ℝ] Amb 2).toLinearMap) =
      (J : Amb 2 →L[ℝ] Amb 2).toLinearMap ∘ₗ (rotU F δ).toLinearEquiv.toLinearMap := by
    refine ext_frame F fun i => ?_
    fin_cases i
    · simp [legFrame, e0, e1]
    · simp [legFrame, e0, e1, J_J]
    · simp [legFrame, e2, e3]
    · simp [legFrame, e2, e3, J_J]
  exact LinearMap.congr_fun h v

variable {η : ℝ}

theorem rotU_psi (hψ : ∀ τ, HasDerivAt ψ (ψ1 τ) τ)
    (hψ1 : ∀ τ, HasDerivAt ψ1 (-ψ τ + η • J (ψ1 τ)) τ) (F : IsLegFrame ψ ψ1 1) (δ τ : ℝ) :
    rotU F δ (ψ τ) = ψ (τ + δ) ∧ rotU F δ (ψ1 τ) = ψ1 (τ + δ) := by
  let A : Amb 2 × Amb 2 →L[ℝ] Amb 2 × Amb 2 :=
    (ContinuousLinearMap.snd ℝ (Amb 2) (Amb 2)).prod
      (-(ContinuousLinearMap.fst ℝ (Amb 2) (Amb 2)) +
        η • (J : Amb 2 →L[ℝ] Amb 2).comp (ContinuousLinearMap.snd ℝ (Amb 2) (Amb 2)))
  have hA : ∀ x : Amb 2 × Amb 2, A x = (x.2, -x.1 + η • J x.2) := fun x => by
    simp [A]
  let R : Amb 2 →L[ℝ] Amb 2 := (rotU F δ).toContinuousLinearEquiv.toContinuousLinearMap
  have hR : ∀ v, R v = rotU F δ v := fun v => rfl
  let f : ℝ → Amb 2 × Amb 2 := fun τ => (rotU F δ (ψ τ), rotU F δ (ψ1 τ))
  let g : ℝ → Amb 2 × Amb 2 := fun τ => (ψ (τ + δ), ψ1 (τ + δ))
  have hf : ∀ t, HasDerivAt f (A (f t)) t := fun t => by
    have h1 := R.hasFDerivAt.comp_hasDerivAt t (hψ t)
    have h2 := R.hasFDerivAt.comp_hasDerivAt t (hψ1 t)
    have h := h1.prodMk h2
    rw [hA]
    simp only [hR, map_add, map_neg, map_smul, rotU_comm_J F] at h
    exact h
  have hg : ∀ t, HasDerivAt g (A (g t)) t := fun t => by
    have h1 := (hψ (t + δ)).comp_add_const t δ
    have h2 := (hψ1 (t + δ)).comp_add_const t δ
    have h := h1.prodMk h2
    rw [hA]
    exact h
  have key := ODE_solution_unique_univ (v := fun _ => A) (s := fun _ => Set.univ) (K := ‖A‖₊)
    (t₀ := 0) (f := f) (g := g) (fun _ => A.lipschitz.lipschitzOnWith)
    (fun t => ⟨hf t, Set.mem_univ _⟩) (fun t => ⟨hg t, Set.mem_univ _⟩)
    (by
      have e0 : rotU F δ (ψ 0) = ψ δ := rotU_frame F δ 0
      have e2 : rotU F δ (ψ1 0) = ψ1 δ := rotU_frame F δ 2
      simp only [f, g, e0, e2, zero_add])
  have := congrFun key τ
  simp only [f, g, Prod.mk.injEq] at this
  exact this

theorem rotU_frame_gen (hψ : ∀ τ, HasDerivAt ψ (ψ1 τ) τ)
    (hψ1 : ∀ τ, HasDerivAt ψ1 (-ψ τ + η • J (ψ1 τ)) τ) (F : IsLegFrame ψ ψ1 1) (δ τ : ℝ)
    (i : Fin 4) : rotU F δ (legFrame ψ ψ1 τ i) = legFrame ψ ψ1 (τ + δ) i := by
  obtain ⟨h0, h1⟩ := rotU_psi hψ hψ1 F δ τ
  fin_cases i
  · exact h0
  · exact (rotU_comm_J F δ _).trans (congrArg J h0)
  · exact h1
  · exact (rotU_comm_J F δ _).trans (congrArg J h1)

theorem exists_rotation_group {ψ ψ1 : ℝ → Amb 2} {η : ℝ}
    (hψ : ∀ τ, HasDerivAt ψ (ψ1 τ) τ)
    (hψ1 : ∀ τ, HasDerivAt ψ1 (-ψ τ + η • J (ψ1 τ)) τ)
    (F : IsLegFrame ψ ψ1 1) :
    ∃ U : ℝ → (Amb 2 ≃ₗᵢ[ℝ] Amb 2),
      (∀ δ v, U δ (J v) = J (U δ v)) ∧
      (∀ δ τ, U δ (ψ τ) = ψ (τ + δ)) ∧
      (∀ δ τ, U δ (ψ1 τ) = ψ1 (τ + δ)) ∧
      (∀ δ δ' v, U (δ + δ') v = U δ (U δ' v)) ∧
      (∀ L, (∀ τ, ψ (τ + L) = ψ τ) → ∀ v, U L v = v) ∧
      ∃ δ v, U δ v ≠ v := by
  refine ⟨rotU F, rotU_comm_J F, fun δ τ => (rotU_psi hψ hψ1 F δ τ).1,
    fun δ τ => (rotU_psi hψ hψ1 F δ τ).2, ?_, ?_, ?_⟩
  · intro δ δ' v
    have h : ((rotU F (δ + δ')).toLinearEquiv.toLinearMap) =
        (rotU F δ).toLinearEquiv.toLinearMap ∘ₗ (rotU F δ').toLinearEquiv.toLinearMap := by
      refine ext_frame F fun i => ?_
      have a := rotU_frame_gen hψ hψ1 F (δ + δ') 0 i
      have b := rotU_frame_gen hψ hψ1 F δ' 0 i
      have c := rotU_frame_gen hψ hψ1 F δ (0 + δ') i
      simp only [zero_add] at a b c
      simp only [LinearMap.comp_apply, LinearEquiv.coe_coe, LinearIsometryEquiv.coe_toLinearEquiv]
      rw [b, c, a, add_comm]
    exact LinearMap.congr_fun h v
  · intro L hL v
    have hL1 : ∀ τ, ψ1 (τ + L) = ψ1 τ := fun τ => by
      have h1 := (hψ (τ + L)).comp_add_const τ L
      have h2 : (fun x => ψ (x + L)) = ψ := funext hL
      rw [h2] at h1
      exact h1.unique (hψ τ)
    have h : ((rotU F L).toLinearEquiv.toLinearMap) = LinearMap.id := by
      refine ext_frame F fun i => ?_
      have a := rotU_frame_gen hψ hψ1 F L 0 i
      simp only [zero_add] at a
      simp only [LinearEquiv.coe_coe, LinearIsometryEquiv.coe_toLinearEquiv, LinearMap.id_apply]
      rw [a]
      have c0 : ψ L = ψ 0 := by simpa using hL 0
      have c1 : ψ1 L = ψ1 0 := by simpa using hL1 0
      fin_cases i <;> simp [legFrame, c0, c1]
    exact LinearMap.congr_fun h v
  · by_contra hcon
    push_neg at hcon
    have hc : ∀ τ, ψ τ = ψ 0 := fun τ => by
      have := (rotU_psi hψ hψ1 F τ 0).1
      rw [hcon] at this
      simpa using this.symm
    have h1 : HasDerivAt ψ 0 0 := by
      have : ψ = fun _ => ψ 0 := funext hc
      rw [this]; exact hasDerivAt_const _ _
    have h2 := (hψ 0).unique h1
    have := F.speed 0
    rw [h2] at this
    simp at this

end Frame

end Whitney
