import Whitney.TorusNMaslov
import Whitney.BlackBox
import Whitney.Noncongruence
import Mathlib.Analysis.Complex.CoveringMap
import Mathlib.Topology.Homotopy.Lifting
import Mathlib.Analysis.Convex.Contractible
import Mathlib.Analysis.Normed.Module.Connected

/-!
# The Maslov class of a Lagrangian torus and its invariance

For a `C¹` Lagrangian immersion `X : ℝ² → ℂ²` periodic under the lattice `Λ = (2πℤ)²` the function
`y ↦ det_ℂ(∂₀X, ∂₁X)(y)` is continuous and nonvanishing, hence has a continuous logarithm `L`
(`ℝ²` is simply connected).  The imaginary part of `L(y + λ) − L(y)` is `maslov X λ · π`, an integer
multiple of `π` independent of `y` and of the choice of `L`.  We prove that the Maslov class is additive,
invariant under continuous families of Lagrangian tori, and transforms by the lattice automorphism under
reparametrization; then we compute it for the tori `F_{N;m₁,m₂}` (Chen–Warren, Proposition 2(i)).
-/

set_option autoImplicit false

open Real

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

-- `latt k = 2π k` is defined in `Whitney.BlackBox`.

/-- A `C¹` Lagrangian immersion of `ℝ²` periodic under the lattice `(2πℤ)²`. -/
structure IsLagTorus (X : E 2 → Amb 2) : Prop where
  contDiff : ContDiff ℝ 1 X
  immersion : ∀ y, IsImmersionAt X y
  lagrangian : ∀ y, IsLagrangianAt X y
  periodic : ∀ y k, X (y + latt k) = X y

/-- `det_ℂ(∂₀X, ∂₁X)`. -/
def cd (X : E 2 → Amb 2) (y : E 2) : ℂ := cdet (dX X y 0) (dX X y 1)

theorem mc_latt_add (k k' : Fin 2 → ℤ) : latt (k + k') = latt k + latt k' := by
  ext i
  fin_cases i <;> simp [latt, pt] <;> ring

theorem mc_continuous_latt_add (k : Fin 2 → ℤ) : Continuous (fun y : E 2 => y + latt k) :=
  continuous_id.add continuous_const

/-! ### Logarithms -/

theorem mc_log_eq {B : Type*} [TopologicalSpace B] [PreconnectedSpace B] {L₁ L₂ : B → ℂ}
    (h₁ : Continuous L₁) (h₂ : Continuous L₂)
    (he : ∀ b, Complex.exp (L₁ b) = Complex.exp (L₂ b)) (b₀ : B) :
    ∀ b, L₁ b - L₂ b = L₁ b₀ - L₂ b₀ := by
  have hd : Complex.exp (L₁ b₀ - L₂ b₀) = 1 := by
    rw [Complex.exp_sub, he b₀, div_self (Complex.exp_ne_zero _)]
  have h := Complex.isCoveringMap_exp.eq_of_comp_eq (g₁ := L₁)
    (g₂ := fun b => L₂ b + (L₁ b₀ - L₂ b₀)) h₁ (h₂.add continuous_const) ?_ b₀ ?_
  · intro b
    have h' : L₁ b = L₂ b + (L₁ b₀ - L₂ b₀) := congrFun h b
    rw [h']; ring
  · funext b
    apply Subtype.ext
    show Complex.exp (L₁ b) = Complex.exp (L₂ b + (L₁ b₀ - L₂ b₀))
    rw [Complex.exp_add, hd, mul_one, he b]
  · ring

theorem mc_lift {B : Type*} [TopologicalSpace B] [SimplyConnectedSpace B]
    [LocallyPathConnectedSpace B] {c : B → ℂ} (hc : Continuous c) (h0 : ∀ b, c b ≠ 0) (b₀ : B) :
    ∃ L : B → ℂ, Continuous L ∧ ∀ b, Complex.exp (L b) = c b := by
  let f : C(B, {z : ℂ // z ≠ 0}) := ⟨fun b => ⟨c b, h0 b⟩, hc.subtype_mk _⟩
  obtain ⟨F, ⟨-, hF⟩, -⟩ := Complex.isCoveringMap_exp.existsUnique_continuousMap_lifts f b₀
    (Complex.log (c b₀)) (Subtype.ext (Complex.exp_log (h0 b₀)))
  refine ⟨F, F.continuous, fun b => ?_⟩
  have := congrArg Subtype.val (congrFun hF b)
  exact this

/-! ### `cdet` -/

theorem mc_normSq_cdet (v w : Amb 2) :
    Complex.normSq (cdet v w) = ⟪v, v⟫ * ⟪w, w⟫ - ⟪v, w⟫ ^ 2 - ⟪J v, w⟫ ^ 2 := by
  simp only [cdet, cc, Complex.normSq_apply, PiLp.inner_apply, Fintype.sum_sum_type, J_inl, J_inr,
    RCLike.inner_apply, conj_trivial, Fin.sum_univ_two]
  simp
  ring

theorem mc_cdet_ne_zero {X : E 2 → Amb 2} {y : E 2} (hI : IsImmersionAt X y)
    (hL : IsLagrangianAt X y) : cd X y ≠ 0 := by
  intro h
  have h1 := mc_normSq_cdet (dX X y 0) (dX X y 1)
  have h2 : ⟪J (dX X y 0), dX X y 1⟫ = 0 := hL 0 1
  have h3 : (metric X y).det = 0 := by
    have : Complex.normSq (cd X y) = 0 := by rw [h]; simp
    unfold cd at this
    rw [h1, h2] at this
    have hc := real_inner_comm (dX X y 0) (dX X y 1)
    rw [Matrix.det_fin_two]
    simp only [metric, Matrix.of_apply]
    rw [hc]
    linear_combination this
  exact (isUnit_det_metric hI).ne_zero h3

theorem mc_cont_cc (j : Fin 2) : Continuous (fun v : Amb 2 => cc v j) := by
  unfold cc
  have h : ∀ s, Continuous (fun v : Amb 2 => v s) := fun s =>
    (EuclideanSpace.proj s : Amb 2 →L[ℝ] ℝ).continuous
  exact (Complex.continuous_ofReal.comp (h _)).add
    ((Complex.continuous_ofReal.comp (h _)).mul continuous_const)

theorem mc_cont_cdet {B : Type*} [TopologicalSpace B] {v w : B → Amb 2} (hv : Continuous v)
    (hw : Continuous w) : Continuous (fun b => cdet (v b) (w b)) := by
  unfold cdet
  exact (((mc_cont_cc 0).comp hv).mul ((mc_cont_cc 1).comp hw)).sub
    (((mc_cont_cc 1).comp hv).mul ((mc_cont_cc 0).comp hw))

theorem mc_continuous_dX {X : E 2 → Amb 2} (hX : ContDiff ℝ 1 X) (i : Fin 2) :
    Continuous (fun y => dX X y i) :=
  (hX.continuous_fderiv one_ne_zero).clm_apply continuous_const

theorem mc_dX_periodic {X : E 2 → Amb 2} (hX : ∀ y k, X (y + latt k) = X y) (k : Fin 2 → ℤ)
    (y : E 2) (i : Fin 2) : dX X (y + latt k) i = dX X y i := by
  unfold dX
  have h : (fun x => X (x + latt k)) = X := funext fun x => hX x k
  have := fderiv_comp_add_right (f := X) (x := y) (𝕜 := ℝ) (latt k)
  rw [h] at this
  rw [← this]

theorem IsLagTorus.cd_props {X : E 2 → Amb 2} (hX : IsLagTorus X) :
    Continuous (cd X) ∧ (∀ y, cd X y ≠ 0) ∧ ∀ y k, cd X (y + latt k) = cd X y := by
  refine ⟨mc_cont_cdet (mc_continuous_dX hX.contDiff 0) (mc_continuous_dX hX.contDiff 1),
    fun y => mc_cdet_ne_zero (hX.immersion y) (hX.lagrangian y), fun y k => ?_⟩
  unfold cd
  rw [mc_dX_periodic hX.periodic, mc_dX_periodic hX.periodic]

/-! ### The Maslov class -/

open scoped Classical in
/-- The period of a continuous logarithm of `c` along `latt k`, as an integer multiple of `π` (`0` if `c`
has no such logarithm). -/
def mper (c : E 2 → ℂ) (k : Fin 2 → ℤ) : ℤ :=
  if h : ∃ (m : ℤ) (L : E 2 → ℂ), Continuous L ∧ (∀ y, Complex.exp (L y) = c y) ∧
      ∀ y, (L (y + latt k) - L y).im = m * π then h.choose else 0

theorem mc_period {c : E 2 → ℂ} (k : Fin 2 → ℤ) (hper : ∀ y, c (y + latt k) = c y)
    {L : E 2 → ℂ} (hL : Continuous L) (he : ∀ y, Complex.exp (L y) = c y) :
    ∃ n : ℤ, ∀ y, L (y + latt k) - L y = (n : ℂ) * (2 * π * Complex.I) := by
  have hc : ∀ y, L (y + latt k) - L y = L (0 + latt k) - L 0 :=
    mc_log_eq (L₁ := fun y => L (y + latt k)) (hL.comp (mc_continuous_latt_add k)) hL
      (fun y => by show Complex.exp (L (y + latt k)) = Complex.exp (L y); rw [he, he, hper]) 0
  have h1 : Complex.exp (L (0 + latt k) - L 0) = 1 := by
    have : Complex.exp (L (0 + latt k)) = Complex.exp (L 0) := by rw [he, he, hper]
    rw [Complex.exp_sub, this, div_self (Complex.exp_ne_zero _)]
  obtain ⟨n, hn⟩ := Complex.exp_eq_one_iff.1 h1
  exact ⟨n, fun y => by rw [hc y, hn]⟩

theorem mper_eq {c : E 2 → ℂ} (hc : Continuous c) (h0 : ∀ y, c y ≠ 0) (k : Fin 2 → ℤ)
    (hper : ∀ y, c (y + latt k) = c y) {L : E 2 → ℂ} (hL : Continuous L)
    (he : ∀ y, Complex.exp (L y) = c y) (y : E 2) :
    (L (y + latt k) - L y).im = mper c k * π := by
  have hex : ∃ (m : ℤ) (L : E 2 → ℂ), Continuous L ∧ (∀ y, Complex.exp (L y) = c y) ∧
      ∀ y, (L (y + latt k) - L y).im = m * π := by
    obtain ⟨L₀, hL₀, he₀⟩ := mc_lift hc h0 0
    obtain ⟨n, hn⟩ := mc_period k hper hL₀ he₀
    refine ⟨2 * n, L₀, hL₀, he₀, fun y => ?_⟩
    rw [hn]
    simp
    ring
  unfold mper
  rw [dif_pos hex]
  obtain ⟨L', hL', he', hm⟩ := hex.choose_spec
  have hd := mc_log_eq hL hL' (fun b => by rw [he, he']) 0
  have h1 := hd (y + latt k)
  have h2 := hd y
  have h3 : L (y + latt k) - L y = L' (y + latt k) - L' y := by linear_combination h1 - h2
  rw [h3, hm y]

/-- The Maslov class: `maslov X k · π` is the increase of the imaginary part of a continuous logarithm of
`det_ℂ(∂₀X, ∂₁X)` along `y ↦ y + 2π k`. -/
def maslov (X : E 2 → Amb 2) (k : Fin 2 → ℤ) : ℤ := mper (cd X) k

theorem IsLagTorus.exists_log {X : E 2 → Amb 2} (hX : IsLagTorus X) :
    ∃ L : E 2 → ℂ, Continuous L ∧ ∀ y, Complex.exp (L y) = cd X y := by
  obtain ⟨h1, h2, -⟩ := hX.cd_props
  exact mc_lift h1 h2 0

theorem IsLagTorus.maslov_eq {X : E 2 → Amb 2} (hX : IsLagTorus X) {L : E 2 → ℂ}
    (hL : Continuous L) (he : ∀ y, Complex.exp (L y) = cd X y) (k : Fin 2 → ℤ) (y : E 2) :
    (L (y + latt k) - L y).im = maslov X k * π := by
  obtain ⟨h1, h2, h3⟩ := hX.cd_props
  exact mper_eq h1 h2 k (fun y => h3 y k) hL he y

theorem IsLagTorus.maslov_add {X : E 2 → Amb 2} (hX : IsLagTorus X) (k k' : Fin 2 → ℤ) :
    maslov X (k + k') = maslov X k + maslov X k' := by
  obtain ⟨L, hL, he⟩ := hX.exists_log
  have e1 := hX.maslov_eq hL he (k + k') 0
  have e2 := hX.maslov_eq hL he k 0
  have e3 := hX.maslov_eq hL he k' (latt k)
  rw [mc_latt_add] at e1
  simp only [zero_add] at e1 e2
  have h : L (latt k + latt k') - L 0 = (L (latt k + latt k') - L (latt k)) + (L (latt k) - L 0) := by
    ring
  rw [h, Complex.add_im, e2, e3] at e1
  have h' : ((maslov X (k + k') : ℤ) : ℝ) = ((maslov X k + maslov X k' : ℤ) : ℝ) := by
    push_cast
    apply mul_right_cancel₀ Real.pi_ne_zero
    linarith
  exact_mod_cast h'

theorem IsLagTorus.maslov_eq_sum {X : E 2 → Amb 2} (hX : IsLagTorus X) (k : Fin 2 → ℤ) :
    maslov X k = k 0 * maslov X ![1, 0] + k 1 * maslov X ![0, 1] := by
  let f : (Fin 2 → ℤ) →+ ℤ :=
    { toFun := maslov X
      map_zero' := by simpa using hX.maslov_add 0 0
      map_add' := hX.maslov_add }
  have hk : k = k 0 • (![1, 0] : Fin 2 → ℤ) + k 1 • (![0, 1] : Fin 2 → ℤ) := by
    funext i
    fin_cases i <;> simp
  have h := congrArg f hk
  rw [map_add, map_zsmul, map_zsmul] at h
  have h' : maslov X k = k 0 • maslov X ![1, 0] + k 1 • maslov X ![0, 1] := h
  rw [h']
  simp

/-! ### The tori `F_{N;m₁,m₂}` -/

section Tori

open TorusN

theorem mc_exp_period (σ : ℝ) (k : ℤ) :
    Complex.exp (((σ + 2 * π * k : ℝ) : ℂ) * Complex.I) = Complex.exp ((σ : ℂ) * Complex.I) := by
  have : (((σ + 2 * π * k : ℝ) : ℂ) * Complex.I) =
      (σ : ℂ) * Complex.I + k * (2 * π * Complex.I) := by
    push_cast; ring
  rw [this, Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, mul_one]

theorem mc_zN_period (N : ℕ) (σ : ℝ) (k : ℤ) : zN N (σ + 2 * π * k) = zN N σ := by
  unfold zN
  rw [mc_exp_period]

theorem mc_cos_period (m : ℕ) (τ : ℝ) (k : ℤ) :
    Real.cos (m * (τ + 2 * π * k)) = Real.cos (m * τ) := by
  have : (m : ℝ) * (τ + 2 * π * k) = m * τ + ((m * k : ℤ) : ℝ) * (2 * π) := by push_cast; ring
  rw [this]; exact Real.cos_add_int_mul_two_pi _ _

theorem mc_sin_period (m : ℕ) (τ : ℝ) (k : ℤ) :
    Real.sin (m * (τ + 2 * π * k)) = Real.sin (m * τ) := by
  have : (m : ℝ) * (τ + 2 * π * k) = m * τ + ((m * k : ℤ) : ℝ) * (2 * π) := by push_cast; ring
  rw [this]; exact Real.sin_add_int_mul_two_pi _ _

theorem mc_psi_period (a b : ℕ) (τ : ℝ) (k : ℤ) :
    Torus.psi (a : ℝ) (b : ℝ) (τ + 2 * π * k) = Torus.psi a b τ := by
  unfold Torus.psi
  simp only [mc_cos_period, mc_sin_period]

theorem mc_torusN_periodic (N : ℕ) (a b : ℕ) (y : E 2) (k : Fin 2 → ℤ) :
    torusN N a b (y + latt k) = torusN N a b y := by
  unfold torusN prof
  have h0 : (y + latt k) 0 = y 0 + 2 * π * (k 0 : ℝ) := by simp [latt]
  have h1 : (y + latt k) 1 = y 1 + 2 * π * (k 1 : ℝ) := by simp [latt]
  rw [h0, h1]
  simp only [mc_zN_period, mc_psi_period]

theorem mc_isLagTorus_torusN {N : ℕ} (hN : 0 < N) (a b : ℕ) (ha : 0 < a) (hb : 0 < b) :
    IsLagTorus (torusN N a b) where
  contDiff := (nc_contDiff_torusN hN a b).of_le (by exact_mod_cast le_top)
  immersion x := ((torusN_self_shrinker hN (m₁ := (a : ℝ)) (m₂ := (b : ℝ)) (Nat.cast_pos.2 ha)
    (Nat.cast_pos.2 hb)).1 x).1
  lagrangian x := ((torusN_self_shrinker hN (m₁ := (a : ℝ)) (m₂ := (b : ℝ)) (Nat.cast_pos.2 ha)
    (Nat.cast_pos.2 hb)).1 x).2
  periodic y k := mc_torusN_periodic N a b y k

theorem mc_cont_lagAngleN {N : ℕ} (hN : 0 < N) (m₁ m₂ : ℝ) : Continuous (lagAngleN N m₁ m₂) := by
  have h0 : Continuous fun y : E 2 => y 0 := (EuclideanSpace.proj (0 : Fin 2) : E 2 →L[ℝ] ℝ).continuous
  have h1 : Continuous fun y : E 2 => y 1 := (EuclideanSpace.proj (1 : Fin 2) : E 2 →L[ℝ] ℝ).continuous
  have harg : Continuous (argN N) :=
    continuous_iff_continuousAt.2 fun σ => (td_hasDerivAt_arg hN σ).continuousAt
  unfold lagAngleN
  exact ((continuous_const.mul (harg.comp h0)).add h0).add (continuous_const.mul h1)

theorem mc_torusN_log {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℝ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (hcd : Continuous (cd (torusN N m₁ m₂))) (hne : ∀ y, cd (torusN N m₁ m₂) y ≠ 0) :
    ∃ L : E 2 → ℂ, Continuous L ∧ (∀ y, Complex.exp (L y) = cd (torusN N m₁ m₂) y) ∧
      ∀ y, (L y).im = lagAngleN N m₁ m₂ y := by
  refine ⟨fun y => (Real.log ‖cd (torusN N m₁ m₂) y‖ : ℂ) +
    (lagAngleN N m₁ m₂ y : ℂ) * Complex.I, ?_, ?_, ?_⟩
  · refine (Complex.continuous_ofReal.comp (Continuous.log (continuous_norm.comp hcd)
      fun y => norm_ne_zero_iff.2 (hne y))).add ?_
    exact (Complex.continuous_ofReal.comp (mc_cont_lagAngleN hN m₁ m₂)).mul continuous_const
  · intro y
    obtain ⟨R, hR, hc⟩ := cdet_torusN hN hm₁ hm₂ y
    have hc' : cd (torusN N m₁ m₂) y = R * Complex.exp (lagAngleN N m₁ m₂ y * Complex.I) := hc
    have hn : ‖cd (torusN N m₁ m₂) y‖ = R := by
      rw [hc', norm_mul, Complex.norm_exp_ofReal_mul_I, mul_one]
      simp [abs_of_pos hR]
    show Complex.exp ((Real.log ‖cd (torusN N m₁ m₂) y‖ : ℂ) +
      (lagAngleN N m₁ m₂ y : ℂ) * Complex.I) = _
    rw [hn, hc', Complex.exp_add, ← Complex.ofReal_exp, Real.exp_log hR]
  · intro y
    simp

theorem mc_maslov_torusN_aux {N : ℕ} (hN : 0 < N) (a b : ℕ) (ha : 0 < a) (hb : 0 < b)
    (k : Fin 2 → ℤ) (y : E 2) :
    (maslov (torusN N a b) k : ℝ) * π = lagAngleN N a b (y + latt k) - lagAngleN N a b y := by
  have hT := mc_isLagTorus_torusN hN a b ha hb
  obtain ⟨hc, hne, -⟩ := hT.cd_props
  obtain ⟨L, hL, he, him⟩ := mc_torusN_log hN (Nat.cast_pos.2 ha) (Nat.cast_pos.2 hb) hc hne
  rw [← hT.maslov_eq hL he k y, Complex.sub_im, him, him]

/-- The tori: Maslov indices `2(1−2N)` and `2(m₁−m₂)` on the coordinate circles. -/
theorem maslov_torusN_class {N : ℕ} (hN : 0 < N) (m₁ m₂ : ℕ) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    IsLagTorus (torusN N m₁ m₂) ∧ maslov (torusN N m₁ m₂) ![1, 0] = 2 * (1 - 2 * (N : ℤ)) ∧
      maslov (torusN N m₁ m₂) ![0, 1] = 2 * ((m₁ : ℤ) - m₂) := by
  have hπ := Real.pi_ne_zero
  refine ⟨mc_isLagTorus_torusN hN m₁ m₂ hm₁ hm₂, ?_, ?_⟩
  · have h := mc_maslov_torusN_aux hN m₁ m₂ hm₁ hm₂ ![1, 0] 0
    have h2 := (maslov_torusN_E hN (m₁ : ℝ) (m₂ : ℝ) (0 : E 2) (0 + latt ![1, 0])).1
      (by simp) (by simp [latt]) (by simp [latt])
    have h3 : (maslov (torusN N m₁ m₂) ![1, 0] : ℝ) = 2 * (1 - 2 * (N : ℝ)) := by
      rw [← h2, ← h]; field_simp
    exact_mod_cast h3
  · have h := mc_maslov_torusN_aux hN m₁ m₂ hm₁ hm₂ ![0, 1] 0
    have h2 := (maslov_torusN_E hN (m₁ : ℝ) (m₂ : ℝ) (0 : E 2) (0 + latt ![0, 1])).2
      (by simp [latt]) (by simp [latt])
    have h3 : (maslov (torusN N m₁ m₂) ![0, 1] : ℝ) = 2 * ((m₁ : ℝ) - m₂) := by
      rw [← h2, ← h]; field_simp
    exact_mod_cast h3

theorem mc_range_gcd (a b : ℤ) :
    Set.range (fun k : Fin 2 → ℤ => k 0 * a + k 1 * b) =
      Set.range (fun j : ℤ => j * (Int.gcd a b : ℤ)) := by
  ext z
  constructor
  · rintro ⟨k, rfl⟩
    obtain ⟨u, hu⟩ := Int.gcd_dvd_left a b
    obtain ⟨v, hv⟩ := Int.gcd_dvd_right a b
    refine ⟨k 0 * u + k 1 * v, ?_⟩
    show (k 0 * u + k 1 * v) * (Int.gcd a b : ℤ) = k 0 * a + k 1 * b
    linear_combination (-(k 0)) * hu + (-(k 1)) * hv
  · rintro ⟨j, rfl⟩
    refine ⟨![j * Int.gcdA a b, j * Int.gcdB a b], ?_⟩
    show (j * Int.gcdA a b) * a + (j * Int.gcdB a b) * b = j * (Int.gcd a b : ℤ)
    linear_combination (-j) * Int.gcd_eq_gcd_ab a b

theorem mc_gcd_two (N : ℕ) (d : ℤ) :
    (Int.gcd (2 * (1 - 2 * (N : ℤ))) (2 * d) : ℤ) = 2 * (Int.gcd (2 * (N : ℤ) - 1) d : ℤ) := by
  rw [Int.gcd_mul_left, show (1 - 2 * (N : ℤ)) = -(2 * (N : ℤ) - 1) by ring, Int.neg_gcd]
  simp

/-- `d_F`: the image of the Maslov class of `F_{N;m₁,m₂}` is `2 gcd(2N−1, |m₁−m₂|) ℤ`. -/
theorem range_maslov_torusN {N : ℕ} (hN : 0 < N) (m₁ m₂ : ℕ) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    Set.range (maslov (torusN N m₁ m₂)) =
      Set.range (fun j : ℤ => j * (2 * Int.gcd (2 * (N : ℤ) - 1) ((m₁ : ℤ) - m₂))) := by
  obtain ⟨hT, h1, h2⟩ := maslov_torusN_class hN m₁ m₂ hm₁ hm₂
  have : maslov (torusN N m₁ m₂) = fun k => k 0 * (2 * (1 - 2 * (N : ℤ))) +
      k 1 * (2 * ((m₁ : ℤ) - m₂)) := funext fun k => by rw [hT.maslov_eq_sum, h1, h2]
  rw [this, mc_range_gcd, mc_gcd_two]

end Tori

/-! ### Deformation invariance -/

/-- Clamping the parameter `t` into `[0, 1]`. -/
def mc_clamp (t : ℝ) : ℝ := max 0 (min 1 t)

theorem mc_clamp_mem (t : ℝ) : mc_clamp t ∈ Set.Icc (0 : ℝ) 1 :=
  ⟨le_max_left _ _, max_le zero_le_one (min_le_left _ _)⟩

theorem mc_clamp_of_mem {t : ℝ} (ht : t ∈ Set.Icc (0 : ℝ) 1) : mc_clamp t = t := by
  unfold mc_clamp
  rw [min_eq_right ht.2, max_eq_right ht.1]

theorem mc_continuous_clamp : Continuous mc_clamp :=
  continuous_const.max (continuous_const.min continuous_id)

theorem mc_slice_dX {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ 1 G) (t : ℝ) (y : E 2) (i : Fin 2) :
    dX (fun y => G (t, y)) y i = fderiv ℝ G (t, y) (0, e i) := by
  have h1 : HasFDerivAt (fun y : E 2 => (t, y)) (ContinuousLinearMap.inr ℝ ℝ (E 2)) y :=
    hasFDerivAt_prodMk_right t y
  have h2 : HasFDerivAt G (fderiv ℝ G (t, y)) (t, y) :=
    (hG.differentiable one_ne_zero (t, y)).hasFDerivAt
  have h3 := (h2.comp y h1).fderiv
  unfold dX
  have : (fun y => G (t, y)) = G ∘ fun y : E 2 => (t, y) := rfl
  rw [this, h3]
  simp

/-- The determinant `det_ℂ(∂₀G_t, ∂₁G_t)` of the family with the parameter clamped to `[0, 1]`. -/
def mc_cG (G : ℝ × E 2 → Amb 2) (p : ℝ × E 2) : ℂ :=
  cdet (fderiv ℝ G (mc_clamp p.1, p.2) (0, e 0)) (fderiv ℝ G (mc_clamp p.1, p.2) (0, e 1))

theorem mc_cG_eq {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ 1 G) (t : ℝ) (y : E 2) :
    mc_cG G (t, y) = cd (fun y => G (mc_clamp t, y)) y := by
  simp only [mc_cG, cd, mc_slice_dX hG]

theorem mc_cont_cG {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ 1 G) : Continuous (mc_cG G) := by
  have hcl : Continuous (fun p : ℝ × E 2 => (mc_clamp p.1, p.2)) :=
    (mc_continuous_clamp.comp continuous_fst).prodMk continuous_snd
  have hfd : ∀ v : ℝ × E 2, Continuous fun p : ℝ × E 2 => fderiv ℝ G (mc_clamp p.1, p.2) v :=
    fun v => ((hG.continuous_fderiv one_ne_zero).comp hcl).clm_apply continuous_const
  exact mc_cont_cdet (hfd (0, e 0)) (hfd (0, e 1))

/-- **Deformation invariance.** A family `G : ℝ × E 2 → Amb 2`, `C¹` jointly, with every `G t`
(`t ∈ [0,1]`) a Lagrangian torus, has `t`-independent Maslov class. -/
theorem maslov_deformation {G : ℝ × E 2 → Amb 2} (hG : ContDiff ℝ 1 G)
    (hGt : ∀ t ∈ Set.Icc (0 : ℝ) 1, IsLagTorus (fun y => G (t, y))) (k : Fin 2 → ℤ) :
    maslov (fun y => G (0, y)) k = maslov (fun y => G (1, y)) k := by
  have hne : ∀ p, mc_cG G p ≠ 0 := by
    rintro ⟨t, y⟩
    rw [mc_cG_eq hG]
    exact (hGt _ (mc_clamp_mem t)).cd_props.2.1 y
  have hper : ∀ p : ℝ × E 2, mc_cG G (p.1, p.2 + latt k) = mc_cG G p := by
    rintro ⟨t, y⟩
    show mc_cG G (t, y + latt k) = mc_cG G (t, y)
    rw [mc_cG_eq hG, mc_cG_eq hG]
    exact (hGt _ (mc_clamp_mem t)).cd_props.2.2 y k
  obtain ⟨L, hL, he⟩ := mc_lift (mc_cont_cG hG) hne ((0 : ℝ), (0 : E 2))
  have hconst := mc_log_eq (L₁ := fun p : ℝ × E 2 => L (p.1, p.2 + latt k)) (L₂ := L)
    (hL.comp (continuous_fst.prodMk (continuous_snd.add continuous_const))) hL
    (fun p => by
      show Complex.exp (L (p.1, p.2 + latt k)) = Complex.exp (L p)
      rw [he, he]; exact hper p) ((0 : ℝ), (0 : E 2))
  have key : ∀ t ∈ Set.Icc (0 : ℝ) 1,
      (L (t, 0 + latt k) - L (t, 0)).im = maslov (fun y => G (t, y)) k * π := by
    intro t ht
    obtain ⟨h1, h2, h3⟩ := (hGt t ht).cd_props
    exact mper_eq (c := cd (fun y => G (t, y))) h1 h2 k (fun y => h3 y k)
      (L := fun y => L (t, y)) (hL.comp (continuous_const.prodMk continuous_id))
      (fun y => by
        show Complex.exp (L (t, y)) = _
        rw [he, mc_cG_eq hG, mc_clamp_of_mem ht]) 0
  have h0 := key 0 ⟨le_rfl, zero_le_one⟩
  have h1 := key 1 ⟨zero_le_one, le_rfl⟩
  have e1 : L (1, 0 + latt k) - L (1, 0) = L (0, 0 + latt k) - L (0, 0) := hconst (1, 0)
  rw [e1] at h1
  have := h0.symm.trans h1
  exact_mod_cast mul_right_cancel₀ Real.pi_ne_zero this

/-! ### Reparametrization -/

theorem mc_cc_smul (a : ℝ) (v : Amb 2) (j : Fin 2) : cc (a • v) j = (a : ℂ) * cc v j := by
  simp only [cc, PiLp.smul_apply, smul_eq_mul]; push_cast; ring

theorem mc_cdet_comb (v0 v1 : Amb 2) (a b c d : ℝ) :
    cdet (a • v0 + b • v1) (c • v0 + d • v1) = ((a * d - b * c : ℝ) : ℂ) * cdet v0 v1 := by
  simp only [cdet, tm_cc_add, mc_cc_smul]; push_cast; ring

theorem mc_immersion_of_cd_ne {X : E 2 → Amb 2} {y : E 2} (h : cd X y ≠ 0) : IsImmersionAt X y := by
  unfold IsImmersionAt
  rw [Fintype.linearIndependent_iff]
  intro g hg
  rw [Fin.sum_univ_two] at hg
  have c0 : cdet (0 : Amb 2) (dX X y 1) = 0 := by simp [cdet, cc]
  have c1 : cdet (dX X y 0) (0 : Amb 2) = 0 := by simp [cdet, cc]
  have e1 := mc_cdet_comb (dX X y 0) (dX X y 1) (g 0) (g 1) 0 1
  have e2 := mc_cdet_comb (dX X y 0) (dX X y 1) 1 0 (g 0) (g 1)
  rw [hg] at e1
  simp only [zero_smul, one_smul, zero_add, c0] at e1
  rw [hg] at e2
  simp only [zero_smul, one_smul, add_zero, c1] at e2
  have h0 : g 0 = 0 := by
    rcases mul_eq_zero.1 e1.symm with h1 | h1
    · simpa using h1
    · exact absurd h1 h
  have h1' : g 1 = 0 := by
    rcases mul_eq_zero.1 e2.symm with h1 | h1
    · simpa using h1
    · exact absurd h1 h
  intro i
  fin_cases i
  · exact h0
  · exact h1'

theorem mc_basis_expand (w : E 2) : w = w 0 • e 0 + w 1 • e 1 := by
  ext i
  fin_cases i <;> simp [e]

theorem mc_comp_dX {X : E 2 → Amb 2} {ψ : E 2 → E 2} (hX : ContDiff ℝ 1 X) (hψ : ContDiff ℝ 1 ψ) (y : E 2)
    (j : Fin 2) :
    dX (X ∘ ψ) y j = (fderiv ℝ ψ y (e j)) 0 • dX X (ψ y) 0 + (fderiv ℝ ψ y (e j)) 1 • dX X (ψ y) 1 := by
  have hXd : DifferentiableAt ℝ X (ψ y) := (hX.differentiable one_ne_zero) _
  have hψd : DifferentiableAt ℝ ψ y := (hψ.differentiable one_ne_zero) _
  unfold dX
  rw [fderiv_comp y hXd hψd, ContinuousLinearMap.comp_apply]
  conv_lhs => rw [mc_basis_expand (fderiv ℝ ψ y (e j))]
  rw [map_add, map_smul, map_smul]

/-- The Jacobian determinant of `ψ`. -/
def mc_jac (ψ : E 2 → E 2) (y : E 2) : ℝ :=
  (fderiv ℝ ψ y (e 0)) 0 * (fderiv ℝ ψ y (e 1)) 1 - (fderiv ℝ ψ y (e 0)) 1 * (fderiv ℝ ψ y (e 1)) 0

theorem mc_cd_comp {X : E 2 → Amb 2} {ψ : E 2 → E 2} (hX : ContDiff ℝ 1 X) (hψ : ContDiff ℝ 1 ψ) (y : E 2) :
    cd (X ∘ ψ) y = (mc_jac ψ y : ℂ) * cd X (ψ y) := by
  unfold cd mc_jac
  rw [mc_comp_dX hX hψ, mc_comp_dX hX hψ, mc_cdet_comb]

theorem mc_jac_ne_zero {ψ : E 2 → E 2} (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y)) (y : E 2) :
    mc_jac ψ y ≠ 0 := by
  have hinj : ∀ g0 g1 : ℝ, g0 * (fderiv ℝ ψ y (e 0)) 0 + g1 * (fderiv ℝ ψ y (e 1)) 0 = 0 →
      g0 * (fderiv ℝ ψ y (e 0)) 1 + g1 * (fderiv ℝ ψ y (e 1)) 1 = 0 → g0 = 0 ∧ g1 = 0 := by
    intro g0 g1 h0 h1
    have hw : fderiv ℝ ψ y (g0 • e 0 + g1 • e 1) = fderiv ℝ ψ y 0 := by
      rw [map_add, map_smul, map_smul, map_zero]
      ext i
      fin_cases i
      · simpa using h0
      · simpa using h1
    have := (hψi y).1 hw
    have c0 := congrArg (fun w : E 2 => w 0) this
    have c1 := congrArg (fun w : E 2 => w 1) this
    simp [e] at c0 c1
    exact ⟨c0, c1⟩
  intro hj
  unfold mc_jac at hj
  set a00 := (fderiv ℝ ψ y (e 0)) 0 with ha00
  set a10 := (fderiv ℝ ψ y (e 0)) 1 with ha10
  set a01 := (fderiv ℝ ψ y (e 1)) 0 with ha01
  set a11 := (fderiv ℝ ψ y (e 1)) 1 with ha11
  have s1 := hinj a01 (-a00) (by ring) (by linear_combination (-1 : ℝ) * hj)
  have s2 := hinj a11 (-a10) (by linear_combination hj) (by ring)
  have s3 := hinj 1 0 (by simp; linarith [s1.2]) (by simp; linarith [s2.2])
  exact one_ne_zero s3.1

theorem mc_cont_fd {ψ : E 2 → E 2} (hψ : ContDiff ℝ 1 ψ) (j i : Fin 2) :
    Continuous fun y => (fderiv ℝ ψ y (e j)) i :=
  (EuclideanSpace.proj i : E 2 →L[ℝ] ℝ).continuous.comp
    ((hψ.continuous_fderiv one_ne_zero).clm_apply continuous_const)

theorem mc_cont_jac {ψ : E 2 → E 2} (hψ : ContDiff ℝ 1 ψ) : Continuous (mc_jac ψ) := by
  unfold mc_jac
  exact ((mc_cont_fd hψ 0 0).mul (mc_cont_fd hψ 1 1)).sub ((mc_cont_fd hψ 0 1).mul (mc_cont_fd hψ 1 0))

theorem mc_fderiv_periodic {ψ : E 2 → E 2} (A : Matrix (Fin 2) (Fin 2) ℤ)
    (hA : ∀ y k, ψ (y + latt k) = ψ y + latt (A.mulVec k)) (k : Fin 2 → ℤ) (y : E 2) :
    fderiv ℝ ψ (y + latt k) = fderiv ℝ ψ y := by
  have h : (fun x => ψ (x + latt k)) = fun x => ψ x + latt (A.mulVec k) := funext fun x => hA x k
  have h1 := fderiv_comp_add_right (f := ψ) (x := y) (𝕜 := ℝ) (latt k)
  rw [h, fderiv_add_const] at h1
  exact h1.symm

theorem mc_same_sign {δ : E 2 → ℝ} (hδ : Continuous δ) (h0 : ∀ y, δ y ≠ 0) :
    (∀ y, 0 < δ y) ∨ ∀ y, δ y < 0 := by
  by_cases hp : ∀ y, 0 < δ y
  · exact Or.inl hp
  · right
    push Not at hp
    obtain ⟨y0, hy0⟩ := hp
    have hy0' : δ y0 < 0 := lt_of_le_of_ne hy0 (h0 y0)
    intro y
    by_contra hy
    have hy' : 0 < δ y := lt_of_le_of_ne (not_lt.1 hy) (Ne.symm (h0 y))
    obtain ⟨z, hz⟩ := intermediate_value_univ y0 y hδ
      (show (0 : ℝ) ∈ Set.Icc (δ y0) (δ y) from ⟨hy0'.le, hy'.le⟩)
    exact h0 z hz

theorem mc_log_real {δ : E 2 → ℝ} (hδ : Continuous δ) (h0 : ∀ y, δ y ≠ 0) :
    ∃ F : ℝ → ℂ, Continuous (fun y => F (δ y)) ∧ ∀ y, Complex.exp (F (δ y)) = δ y := by
  have hc : Continuous fun y => Real.log |δ y| :=
    Continuous.log hδ.abs fun y => abs_ne_zero.2 (h0 y)
  rcases mc_same_sign hδ h0 with hp | hn
  · refine ⟨fun s => (Real.log |s| : ℂ), Complex.continuous_ofReal.comp hc, fun y => ?_⟩
    show Complex.exp ((Real.log |δ y| : ℝ) : ℂ) = (δ y : ℂ)
    rw [← Complex.ofReal_exp, Real.exp_log (abs_pos.2 (h0 y)), abs_of_pos (hp y)]
  · refine ⟨fun s => (Real.log |s| : ℂ) + π * Complex.I,
      (Complex.continuous_ofReal.comp hc).add continuous_const, fun y => ?_⟩
    show Complex.exp (((Real.log |δ y| : ℝ) : ℂ) + π * Complex.I) = (δ y : ℂ)
    rw [Complex.exp_add, Complex.exp_pi_mul_I, ← Complex.ofReal_exp,
      Real.exp_log (abs_pos.2 (h0 y)), abs_of_neg (hn y)]
    push_cast
    ring

/-- **Reparametrization.** If `ψ` is a `C¹` lift of a torus diffeomorphism (`ψ (y + latt k) = ψ y +
latt (A k)` for an integer matrix `A`, `fderiv ψ` bijective everywhere), then
`maslov (X ∘ ψ) k = maslov X (A k)`. -/
theorem maslov_reparam {X : E 2 → Amb 2} (hX : IsLagTorus X) {ψ : E 2 → E 2}
    (hψ : ContDiff ℝ 1 ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y))
    (A : Matrix (Fin 2) (Fin 2) ℤ)
    (hA : ∀ y k, ψ (y + latt k) = ψ y + latt (A.mulVec k)) (k : Fin 2 → ℤ) :
    IsLagTorus (X ∘ ψ) ∧ maslov (X ∘ ψ) k = maslov X (A.mulVec k) := by
  have hjne := mc_jac_ne_zero hψi
  have hjc := mc_cont_jac hψ
  have hcd := mc_cd_comp hX.contDiff hψ
  have hT : IsLagTorus (X ∘ ψ) :=
    { contDiff := hX.contDiff.comp hψ
      immersion := fun y => mc_immersion_of_cd_ne (by
        rw [hcd y]
        exact mul_ne_zero (by exact_mod_cast hjne y) (hX.cd_props.2.1 _))
      lagrangian := fun y i j => by
        have hL := hX.lagrangian (ψ y)
        rw [mc_comp_dX hX.contDiff hψ, mc_comp_dX hX.contDiff hψ]
        simp [map_add, map_smul, inner_add_left, inner_add_right, real_inner_smul_left,
          real_inner_smul_right, hL 0 0, hL 0 1, hL 1 0, hL 1 1]
      periodic := fun y k => by
        show X (ψ (y + latt k)) = X (ψ y)
        rw [hA, hX.periodic] }
  refine ⟨hT, ?_⟩
  obtain ⟨L, hL, he⟩ := hX.exists_log
  obtain ⟨F, hFc, hFe⟩ := mc_log_real hjc hjne
  obtain ⟨h1, h2, h3⟩ := hT.cd_props
  have hlog : ∀ y, Complex.exp (L (ψ y) + F (mc_jac ψ y)) = cd (X ∘ ψ) y := by
    intro y
    rw [Complex.exp_add, he, hFe, hcd y, mul_comm]
  have hLc : Continuous fun y => L (ψ y) + F (mc_jac ψ y) := (hL.comp hψ.continuous).add hFc
  have e1 : ((L (ψ (0 + latt k)) + F (mc_jac ψ (0 + latt k))) -
      (L (ψ 0) + F (mc_jac ψ 0))).im = (mper (cd (X ∘ ψ)) k : ℝ) * π :=
    mper_eq h1 h2 k (fun y => h3 y k) hLc hlog 0
  have e2 := hX.maslov_eq hL he (A.mulVec k) (ψ 0)
  have hJper : mc_jac ψ (0 + latt k) = mc_jac ψ 0 := by
    unfold mc_jac
    rw [mc_fderiv_periodic A hA k]
  have h4 : L (ψ (0 + latt k)) + F (mc_jac ψ (0 + latt k)) - (L (ψ 0) + F (mc_jac ψ 0)) =
      L (ψ 0 + latt (A.mulVec k)) - L (ψ 0) := by
    rw [hJper, hA]; ring
  rw [h4, e2] at e1
  have := mul_right_cancel₀ Real.pi_ne_zero e1
  show mper (cd (X ∘ ψ)) k = _
  exact_mod_cast this.symm

/-! ### Invariance of the range; the obstruction -/

theorem mc_mulVec_surj (A : Matrix (Fin 2) (Fin 2) ℤ) (h : IsUnit A.det) :
    Function.Surjective A.mulVec := fun v =>
  ⟨A⁻¹.mulVec v, by rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv A h, Matrix.one_mulVec]⟩

theorem mc_range_reparam {X : E 2 → Amb 2} (hX : IsLagTorus X) {ψ : E 2 → E 2}
    (hψ : ContDiff ℝ 1 ψ) (hψi : ∀ y, Function.Bijective (fderiv ℝ ψ y))
    (A : Matrix (Fin 2) (Fin 2) ℤ)
    (hA : ∀ y k, ψ (y + latt k) = ψ y + latt (A.mulVec k)) (hAs : Function.Surjective A.mulVec) :
    Set.range (maslov (X ∘ ψ)) = Set.range (maslov X) := by
  ext z
  constructor
  · rintro ⟨k, rfl⟩
    exact ⟨A.mulVec k, ((maslov_reparam hX hψ hψi A hA k).2).symm⟩
  · rintro ⟨k, rfl⟩
    obtain ⟨k', rfl⟩ := hAs k
    exact ⟨k', (maslov_reparam hX hψ hψi A hA k').2⟩

theorem mc_gcd_eq_of_range {g g' : ℕ}
    (h : Set.range (fun j : ℤ => j * (2 * (g : ℤ))) = Set.range (fun j : ℤ => j * (2 * (g' : ℤ)))) :
    g = g' := by
  have h1 : (2 * (g : ℤ)) ∈ Set.range (fun j : ℤ => j * (2 * (g : ℤ))) := ⟨1, by simp⟩
  have h2 : (2 * (g' : ℤ)) ∈ Set.range (fun j : ℤ => j * (2 * (g' : ℤ))) := ⟨1, by simp⟩
  rw [h] at h1
  rw [← h] at h2
  obtain ⟨j, hj⟩ := h1
  obtain ⟨j', hj'⟩ := h2
  have d1 : (g' : ℤ) ∣ g := Dvd.intro_left j (by simp only at hj; linarith)
  have d2 : (g : ℤ) ∣ g' := Dvd.intro_left j' (by simp only at hj'; linarith)
  exact Nat.dvd_antisymm (Int.natCast_dvd_natCast.1 d2) (Int.natCast_dvd_natCast.1 d1)

/-- **Proposition 2(i), last part.** Tori with different `d_F` cannot be joined by a family of Lagrangian
immersions, even after reparametrization (by lifts of torus diffeomorphisms, `A ∈ GL₂(ℤ)`). -/
theorem torusN_not_joined {N N' : ℕ} (hN : 0 < N) (hN' : 0 < N') {m₁ m₂ m₁' m₂' : ℕ} (hm₁ : 0 < m₁)
    (hm₂ : 0 < m₂) (hm₁' : 0 < m₁') (hm₂' : 0 < m₂')
    (hd : Int.gcd (2 * (N : ℤ) - 1) ((m₁ : ℤ) - m₂) ≠ Int.gcd (2 * (N' : ℤ) - 1) ((m₁' : ℤ) - m₂')) :
    ¬ ∃ (G : ℝ × E 2 → Amb 2) (ψ₀ ψ₁ : E 2 → E 2) (A₀ A₁ : Matrix (Fin 2) (Fin 2) ℤ),
      ContDiff ℝ 1 G ∧ (∀ t ∈ Set.Icc (0 : ℝ) 1, IsLagTorus (fun y => G (t, y))) ∧
      IsUnit A₀.det ∧ IsUnit A₁.det ∧ ContDiff ℝ 1 ψ₀ ∧ ContDiff ℝ 1 ψ₁ ∧
      (∀ y, Function.Bijective (fderiv ℝ ψ₀ y)) ∧ (∀ y, Function.Bijective (fderiv ℝ ψ₁ y)) ∧
      (∀ y k, ψ₀ (y + latt k) = ψ₀ y + latt (A₀.mulVec k)) ∧
      (∀ y k, ψ₁ (y + latt k) = ψ₁ y + latt (A₁.mulVec k)) ∧
      (∀ y, G (0, y) = torusN N m₁ m₂ (ψ₀ y)) ∧ (∀ y, G (1, y) = torusN N' m₁' m₂' (ψ₁ y)) := by
  rintro ⟨G, ψ₀, ψ₁, A₀, A₁, hG, hGt, hA₀, hA₁, hψ₀, hψ₁, hψ₀i, hψ₁i, hψ₀A, hψ₁A, hG0, hG1⟩
  have hF := mc_isLagTorus_torusN hN m₁ m₂ hm₁ hm₂
  have hF' := mc_isLagTorus_torusN hN' m₁' m₂' hm₁' hm₂'
  have r0 := mc_range_reparam hF hψ₀ hψ₀i A₀ hψ₀A (mc_mulVec_surj A₀ hA₀)
  have r1 := mc_range_reparam hF' hψ₁ hψ₁i A₁ hψ₁A (mc_mulVec_surj A₁ hA₁)
  have h0 : (fun y => G (0, y)) = torusN N m₁ m₂ ∘ ψ₀ := funext hG0
  have h1 : (fun y => G (1, y)) = torusN N' m₁' m₂' ∘ ψ₁ := funext hG1
  have hdef : maslov (fun y => G (0, y)) = maslov (fun y => G (1, y)) :=
    funext fun k => maslov_deformation hG hGt k
  rw [h0, h1] at hdef
  have : Set.range (maslov (torusN N m₁ m₂)) = Set.range (maslov (torusN N' m₁' m₂')) := by
    rw [← r0, ← r1, hdef]
  rw [range_maslov_torusN hN m₁ m₂ hm₁ hm₂, range_maslov_torusN hN' m₁' m₂' hm₁' hm₂'] at this
  exact hd (mc_gcd_eq_of_range this)

/-- Proposition 2(ii), Maslov part: no such family joins a torus to a Lagrangian torus with vanishing
Maslov class. -/
theorem torusN_not_joined_maslov_zero {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℕ} (hm₁ : 0 < m₁)
    (hm₂ : 0 < m₂) {X : E 2 → Amb 2} (hX0 : ∀ k, maslov X k = 0) :
    ¬ ∃ (G : ℝ × E 2 → Amb 2) (ψ₀ : E 2 → E 2) (A₀ : Matrix (Fin 2) (Fin 2) ℤ),
      ContDiff ℝ 1 G ∧ (∀ t ∈ Set.Icc (0 : ℝ) 1, IsLagTorus (fun y => G (t, y))) ∧
      IsUnit A₀.det ∧ ContDiff ℝ 1 ψ₀ ∧ (∀ y, Function.Bijective (fderiv ℝ ψ₀ y)) ∧
      (∀ y k, ψ₀ (y + latt k) = ψ₀ y + latt (A₀.mulVec k)) ∧
      (∀ y, G (0, y) = torusN N m₁ m₂ (ψ₀ y)) ∧ (∀ y, G (1, y) = X y) := by
  rintro ⟨G, ψ₀, A₀, hG, hGt, hA₀, hψ₀, hψ₀i, hψ₀A, hG0, hG1⟩
  obtain ⟨hF, hm1, -⟩ := maslov_torusN_class hN m₁ m₂ hm₁ hm₂
  have h0 : (fun y => G (0, y)) = torusN N m₁ m₂ ∘ ψ₀ := funext hG0
  have h1 : (fun y => G (1, y)) = X := funext hG1
  have key : ∀ k, maslov (torusN N m₁ m₂) (A₀.mulVec k) = 0 := fun k => by
    rw [← (maslov_reparam hF hψ₀ hψ₀i A₀ hψ₀A k).2, ← h0, maslov_deformation hG hGt k, h1, hX0]
  obtain ⟨k, hk⟩ := mc_mulVec_surj A₀ hA₀ ![1, 0]
  have := key k
  rw [hk, hm1] at this
  omega

/-- info: 'Whitney.maslov_torusN_class' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms maslov_torusN_class

/-- info: 'Whitney.range_maslov_torusN' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms range_maslov_torusN

/-- info: 'Whitney.maslov_deformation' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms maslov_deformation

/-- info: 'Whitney.maslov_reparam' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms maslov_reparam

/-- info: 'Whitney.torusN_not_joined' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_not_joined

/-- info: 'Whitney.torusN_not_joined_maslov_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_not_joined_maslov_zero

end Whitney
