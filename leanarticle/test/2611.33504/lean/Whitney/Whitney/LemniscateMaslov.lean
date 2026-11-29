import Whitney.MaslovClass
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv

/-!
# The product of two Bernoulli lemniscates has vanishing Maslov class

The lemniscate `lem θ = (1 + i sin θ) cos θ / (1 + sin² θ)` (the unit circle `(u, s) = (cos θ, sin θ)` in
`W₁(u, s) = (1 + i s) u / (1 + s²)`) has velocity
`lem' θ = i (1 + i sin θ)³ / (1 + sin² θ)² = (1 + sin² θ)^{-1/2} exp(i (π/2 + 3 arctan (sin θ)))`.
Hence its angle `π/2 + 3 arctan (sin θ)` is a globally defined, `2π`-periodic real function (Chen–Warren,
Proposition 2(ii)), and `lemProd y = (lem (y 0), lem (y 1))` has `det_ℂ(∂₀, ∂₁) = lem'(y 0) lem'(y 1)`
with a periodic continuous logarithm.  So its Maslov class vanishes, and by `torusN_not_joined_maslov_zero`
no `F_{N;m₁,m₂}` can be joined to it.
-/

set_option autoImplicit false

open Real

open scoped InnerProductSpace RealInnerProductSpace

noncomputable section

namespace Whitney

/-- The lemniscate in the circle parameter. -/
def lem (θ : ℝ) : ℂ := (1 + Real.sin θ * Complex.I) * Real.cos θ / (1 + Real.sin θ ^ 2)

/-- Its velocity. -/
def lem' (θ : ℝ) : ℂ := Complex.I * (1 + Real.sin θ * Complex.I) ^ 3 / (1 + Real.sin θ ^ 2) ^ 2

theorem lm_den_ne (θ : ℝ) : (1 + (Real.sin θ : ℂ) ^ 2) ≠ 0 := by
  have : (1 + (Real.sin θ : ℂ) ^ 2) = ((1 + Real.sin θ ^ 2 : ℝ) : ℂ) := by push_cast; ring
  rw [this]
  exact_mod_cast (by positivity : (1 + Real.sin θ ^ 2) ≠ 0)

theorem lm_hasDerivAt_lem (θ : ℝ) : HasDerivAt lem (lem' θ) θ := by
  have hs : HasDerivAt (fun θ : ℝ => (Real.sin θ : ℂ)) (Real.cos θ) θ :=
    (Real.hasDerivAt_sin θ).ofReal_comp
  have hc : HasDerivAt (fun θ : ℝ => (Real.cos θ : ℂ)) (-Real.sin θ) θ :=
    by simpa using (Real.hasDerivAt_cos θ).ofReal_comp
  have hN : HasDerivAt (fun θ : ℝ => (1 + (Real.sin θ : ℂ) * Complex.I) * (Real.cos θ : ℂ))
      ((Real.cos θ * Complex.I) * Real.cos θ + (1 + Real.sin θ * Complex.I) * (-Real.sin θ)) θ :=
    ((hs.mul_const Complex.I).const_add 1).mul hc
  have hD : HasDerivAt (fun θ : ℝ => 1 + (Real.sin θ : ℂ) ^ 2)
      (2 * (Real.sin θ : ℂ) * Real.cos θ) θ := by
    have := (hs.pow 2).const_add 1
    simpa using this
  have h := hN.div hD (lm_den_ne θ)
  have hsc : (Real.sin θ : ℂ) ^ 2 + (Real.cos θ : ℂ) ^ 2 = 1 := by
    exact_mod_cast Real.sin_sq_add_cos_sq θ
  have hne := lm_den_ne θ
  refine (h.congr_deriv ?_)
  unfold lem'
  rw [div_eq_div_iff (pow_ne_zero 2 hne) (pow_ne_zero 2 hne)]
  set s : ℂ := (Real.sin θ : ℂ)
  set c : ℂ := (Real.cos θ : ℂ)
  set i : ℂ := Complex.I
  have hi : i ^ 2 + 1 = 0 := by simp [i]
  have hs0 : s ^ 2 + c ^ 2 - 1 = 0 := by linear_combination hsc
  linear_combination
    (-i*s^6 - i*s^4 + i*s^2 + i - 2*s^5 - 4*s^3 - 2*s) * hs0 +
    (-i^2*s^7 - 2*i^2*s^5 - i^2*s^3 - 3*i*s^6 - 6*i*s^4 - 3*i*s^2 + s^7 - s^5 - 5*s^3 - 3*s) * hi

/-- The logarithm of `lem'`: `−log √(1 + sin² θ) + i (π/2 + 3 arctan (sin θ))`. -/
def lemLog (θ : ℝ) : ℂ :=
  ((-Real.log (Real.sqrt (1 + Real.sin θ ^ 2)) : ℝ) : ℂ) +
    ((π / 2 + 3 * Real.arctan (Real.sin θ) : ℝ) : ℂ) * Complex.I

theorem lm_exp_lemLog (θ : ℝ) : Complex.exp (lemLog θ) = lem' θ := by
  have hD : (0 : ℝ) < 1 + Real.sin θ ^ 2 := by positivity
  have hq : 0 < Real.sqrt (1 + Real.sin θ ^ 2) := Real.sqrt_pos.2 hD
  have hq2 : Real.sqrt (1 + Real.sin θ ^ 2) ^ 2 = 1 + Real.sin θ ^ 2 := Real.sq_sqrt hD.le
  unfold lemLog
  rw [Complex.exp_add, ← Complex.ofReal_exp, Real.exp_neg, Real.exp_log hq]
  set q : ℝ := Real.sqrt (1 + Real.sin θ ^ 2) with hqdef
  have hE : Complex.exp (((Real.arctan (Real.sin θ) : ℝ) : ℂ) * Complex.I) =
      (1 + (Real.sin θ : ℂ) * Complex.I) / (q : ℂ) := by
    rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin, Real.cos_arctan,
      Real.sin_arctan]
    push_cast
    ring
  have hI : Complex.exp (((π / 2 : ℝ) : ℂ) * Complex.I) = Complex.I := by
    rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin, Real.cos_pi_div_two,
      Real.sin_pi_div_two]
    simp
  have h3 : Complex.exp (((π / 2 + 3 * Real.arctan (Real.sin θ) : ℝ) : ℂ) * Complex.I) =
      Complex.I * (Complex.exp (((Real.arctan (Real.sin θ) : ℝ) : ℂ) * Complex.I)) ^ 3 := by
    have : (((π / 2 + 3 * Real.arctan (Real.sin θ) : ℝ) : ℂ) * Complex.I) =
        ((π / 2 : ℝ) : ℂ) * Complex.I + (((Real.arctan (Real.sin θ) : ℝ) : ℂ) * Complex.I) +
          (((Real.arctan (Real.sin θ) : ℝ) : ℂ) * Complex.I) +
          (((Real.arctan (Real.sin θ) : ℝ) : ℂ) * Complex.I) := by
      push_cast; ring
    rw [this, Complex.exp_add, Complex.exp_add, Complex.exp_add, hI]
    ring
  rw [h3, hE]
  have hqc : (q : ℂ) ≠ 0 := by exact_mod_cast hq.ne'
  have hq2c : (q : ℂ) ^ 2 = 1 + (Real.sin θ : ℂ) ^ 2 := by exact_mod_cast hq2
  unfold lem'
  rw [← hq2c]
  push_cast
  field_simp

theorem lm_contDiff_lem {n : WithTop ℕ∞} : ContDiff ℝ n lem := by
  have hs : ContDiff ℝ n (fun θ : ℝ => (Real.sin θ : ℂ)) :=
    Complex.ofRealCLM.contDiff.comp Real.contDiff_sin
  have hc : ContDiff ℝ n (fun θ : ℝ => (Real.cos θ : ℂ)) :=
    Complex.ofRealCLM.contDiff.comp Real.contDiff_cos
  have hi : ContDiff ℝ n (fun θ : ℝ => (((1 + Real.sin θ ^ 2)⁻¹ : ℝ) : ℂ)) :=
    Complex.ofRealCLM.contDiff.comp
      ((contDiff_const.add (Real.contDiff_sin.pow 2)).inv (fun θ => by positivity))
  have h : lem = fun θ : ℝ => ((1 + (Real.sin θ : ℂ) * Complex.I) * (Real.cos θ : ℂ)) *
      (((1 + Real.sin θ ^ 2)⁻¹ : ℝ) : ℂ) := by
    funext θ
    unfold lem
    push_cast
    ring
  rw [h]
  exact ((contDiff_const.add (hs.mul contDiff_const)).mul hc).mul hi

/-- The product of two lemniscates, `y ↦ (lem (y 0), lem (y 1))`, with the coordinate convention of `cc`
(`Sum.inl j` the real part, `Sum.inr j` the imaginary part of the `j`-th complex coordinate). -/
def lemProd (y : E 2) : Amb 2 :=
  WithLp.toLp 2 (Sum.elim (fun j : Fin 2 => (lem (y j)).re) (fun j : Fin 2 => (lem (y j)).im))

theorem lm_lemProd_inl (y : E 2) (j : Fin 2) : lemProd y (Sum.inl j) = (lem (y j)).re := rfl

theorem lm_lemProd_inr (y : E 2) (j : Fin 2) : lemProd y (Sum.inr j) = (lem (y j)).im := rfl

theorem lm_contDiff_lemProd {n : WithTop ℕ∞} : ContDiff ℝ n lemProd := by
  refine contDiff_euclidean.2 fun s => ?_
  rcases s with j | j
  · exact Complex.reCLM.contDiff.comp
      ((lm_contDiff_lem (n := n)).comp (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ).contDiff)
  · exact Complex.imCLM.contDiff.comp
      ((lm_contDiff_lem (n := n)).comp (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ).contDiff)

theorem lm_fderiv (y v : E 2) (j : Fin 2) :
    fderiv ℝ lemProd y v (Sum.inl j) = (lem' (y j) * (v j : ℂ)).re ∧
      fderiv ℝ lemProd y v (Sum.inr j) = (lem' (y j) * (v j : ℂ)).im := by
  have hg : HasFDerivAt (fun x : E 2 => lem (x j))
      ((ContinuousLinearMap.smulRight (1 : ℝ →L[ℝ] ℝ) (lem' (y j))).comp
        (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ)) y :=
    HasFDerivAt.comp (g := lem) y (lm_hasDerivAt_lem (y j)).hasFDerivAt
      (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ).hasFDerivAt
  have hdiff : DifferentiableAt ℝ lemProd y :=
    (lm_contDiff_lemProd (n := 1)).differentiable one_ne_zero y
  constructor
  · have h1 := Complex.reCLM.hasFDerivAt.comp y hg
    have h2 : HasFDerivAt (fun x : E 2 => lemProd x (Sum.inl j))
        ((EuclideanSpace.proj (Sum.inl j) : Amb 2 →L[ℝ] ℝ).comp (fderiv ℝ lemProd y)) y :=
      (EuclideanSpace.proj (Sum.inl j) : Amb 2 →L[ℝ] ℝ).hasFDerivAt.comp y hdiff.hasFDerivAt
    have h3 := congrArg (fun f => f v) (h2.unique h1)
    simpa [mul_comm] using h3
  · have h1 := Complex.imCLM.hasFDerivAt.comp y hg
    have h2 : HasFDerivAt (fun x : E 2 => lemProd x (Sum.inr j))
        ((EuclideanSpace.proj (Sum.inr j) : Amb 2 →L[ℝ] ℝ).comp (fderiv ℝ lemProd y)) y :=
      (EuclideanSpace.proj (Sum.inr j) : Amb 2 →L[ℝ] ℝ).hasFDerivAt.comp y hdiff.hasFDerivAt
    have h3 := congrArg (fun f => f v) (h2.unique h1)
    simpa [mul_comm] using h3

theorem lm_dX_inl (y : E 2) (i j : Fin 2) :
    dX lemProd y i (Sum.inl j) = if j = i then (lem' (y j)).re else 0 := by
  unfold dX
  rw [(lm_fderiv y (e i) j).1]
  by_cases h : j = i
  · subst h; simp
  · simp [h]

theorem lm_dX_inr (y : E 2) (i j : Fin 2) :
    dX lemProd y i (Sum.inr j) = if j = i then (lem' (y j)).im else 0 := by
  unfold dX
  rw [(lm_fderiv y (e i) j).2]
  by_cases h : j = i
  · subst h; simp
  · simp [h]

theorem lm_cc_dX (y : E 2) (i j : Fin 2) :
    cc (dX lemProd y i) j = if j = i then lem' (y j) else 0 := by
  unfold cc
  rw [lm_dX_inl, lm_dX_inr]
  by_cases h : j = i
  · simp [h]
  · simp [h]

theorem lm_cd (y : E 2) : cd lemProd y = lem' (y 0) * lem' (y 1) := by
  unfold cd cdet
  simp [lm_cc_dX]

theorem lm_lem'_ne (θ : ℝ) : lem' θ ≠ 0 := by
  rw [← lm_exp_lemLog]
  exact Complex.exp_ne_zero _

theorem lm_lemProd_period (y : E 2) (k : Fin 2 → ℤ) : lemProd (y + latt k) = lemProd y := by
  have h : ∀ (θ : ℝ) (m : ℤ), lem (θ + 2 * π * m) = lem θ := fun θ m => by
    have e : θ + 2 * π * (m : ℝ) = θ + (m : ℝ) * (2 * π) := by ring
    unfold lem
    rw [e, Real.sin_add_int_mul_two_pi, Real.cos_add_int_mul_two_pi]
  have hj : ∀ j : Fin 2, (y + latt k) j = y j + 2 * π * (k j : ℝ) := fun j => by
    fin_cases j <;> simp [latt, pt]
  ext s
  rcases s with j | j
  · rw [lm_lemProd_inl, lm_lemProd_inl, hj, h]
  · rw [lm_lemProd_inr, lm_lemProd_inr, hj, h]

theorem isLagTorus_lemProd : IsLagTorus lemProd where
  contDiff := lm_contDiff_lemProd
  immersion y := mc_immersion_of_cd_ne (by
    rw [lm_cd]
    exact mul_ne_zero (lm_lem'_ne _) (lm_lem'_ne _))
  lagrangian y := by
    intro i j
    simp only [PiLp.inner_apply, Fintype.sum_sum_type, J_inl, J_inr, RCLike.inner_apply, conj_trivial,
      Fin.sum_univ_two, lm_dX_inl, lm_dX_inr]
    fin_cases i <;> fin_cases j <;> simp <;> ring
  periodic y k := lm_lemProd_period y k

theorem lm_continuous_lemLog : Continuous lemLog := by
  unfold lemLog
  have hq : ∀ θ : ℝ, Real.sqrt (1 + Real.sin θ ^ 2) ≠ 0 := fun θ =>
    (Real.sqrt_pos.2 (by positivity)).ne'
  have h1 : Continuous fun θ : ℝ => -Real.log (Real.sqrt (1 + Real.sin θ ^ 2)) :=
    (Continuous.log (by fun_prop) hq).neg
  have h2 : Continuous fun θ : ℝ => π / 2 + 3 * Real.arctan (Real.sin θ) :=
    continuous_const.add (continuous_const.mul (Real.continuous_arctan.comp Real.continuous_sin))
  exact (Complex.continuous_ofReal.comp h1).add ((Complex.continuous_ofReal.comp h2).mul continuous_const)

theorem lm_lemLog_period (θ : ℝ) (m : ℤ) : lemLog (θ + 2 * π * m) = lemLog θ := by
  have e : θ + 2 * π * (m : ℝ) = θ + (m : ℝ) * (2 * π) := by ring
  unfold lemLog
  rw [e, Real.sin_add_int_mul_two_pi]

/-- The product of two lemniscates has vanishing Maslov class. -/
theorem maslov_lemProd (k : Fin 2 → ℤ) : maslov lemProd k = 0 := by
  have hT := isLagTorus_lemProd
  set L : E 2 → ℂ := fun y => lemLog (y 0) + lemLog (y 1) with hL
  have hc : Continuous L := by
    have h : ∀ j : Fin 2, Continuous fun y : E 2 => y j := fun j =>
      (EuclideanSpace.proj j : E 2 →L[ℝ] ℝ).continuous
    exact (lm_continuous_lemLog.comp (h 0)).add (lm_continuous_lemLog.comp (h 1))
  have he : ∀ y, Complex.exp (L y) = cd lemProd y := fun y => by
    rw [lm_cd, hL]
    show Complex.exp (lemLog (y 0) + lemLog (y 1)) = _
    rw [Complex.exp_add, lm_exp_lemLog, lm_exp_lemLog]
  have h := hT.maslov_eq hc he k 0
  have hj : ∀ j : Fin 2, (0 + latt k : E 2) j = 2 * π * (k j : ℝ) := fun j => by
    fin_cases j <;> simp [latt, pt]
  have hz : L (0 + latt k) - L 0 = 0 := by
    have a : lemLog (2 * π * (k 0 : ℝ)) = lemLog 0 := by simpa using lm_lemLog_period 0 (k 0)
    have b : lemLog (2 * π * (k 1 : ℝ)) = lemLog 0 := by simpa using lm_lemLog_period 0 (k 1)
    have h0 : ∀ j : Fin 2, ((0 : E 2) j) = 0 := fun j => by simp
    show lemLog ((0 + latt k : E 2) 0) + lemLog ((0 + latt k : E 2) 1) -
      (lemLog ((0 : E 2) 0) + lemLog ((0 : E 2) 1)) = 0
    rw [hj 0, hj 1, h0 0, h0 1, a, b]
    ring
  rw [hz] at h
  have h' : (maslov lemProd k : ℝ) * π = 0 := by simpa using h.symm
  have := (mul_eq_zero.1 h').resolve_right Real.pi_ne_zero
  exact_mod_cast this

/-- **Proposition 2(ii), last claim**: no `F_{N;m₁,m₂}` can be joined to the product of two lemniscates by a
family of Lagrangian immersions, even after reparametrization. -/
theorem torusN_not_joined_lemProd {N : ℕ} (hN : 0 < N) {m₁ m₂ : ℕ} (hm₁ : 0 < m₁) (hm₂ : 0 < m₂) :
    ¬ ∃ (G : ℝ × E 2 → Amb 2) (ψ₀ ψ₁ : E 2 → E 2) (A₀ A₁ : Matrix (Fin 2) (Fin 2) ℤ),
      ContDiff ℝ 1 G ∧ (∀ t ∈ Set.Icc (0 : ℝ) 1, IsLagTorus (fun y => G (t, y))) ∧
      IsUnit A₀.det ∧ IsUnit A₁.det ∧ ContDiff ℝ 1 ψ₀ ∧ ContDiff ℝ 1 ψ₁ ∧
      (∀ y, Function.Bijective (fderiv ℝ ψ₀ y)) ∧ (∀ y, Function.Bijective (fderiv ℝ ψ₁ y)) ∧
      (∀ y k, ψ₀ (y + latt k) = ψ₀ y + latt (A₀.mulVec k)) ∧
      (∀ y k, ψ₁ (y + latt k) = ψ₁ y + latt (A₁.mulVec k)) ∧
      (∀ y, G (0, y) = torusN N m₁ m₂ (ψ₀ y)) ∧ (∀ y, G (1, y) = lemProd (ψ₁ y)) := by
  rintro ⟨G, ψ₀, ψ₁, A₀, A₁, hG, hGt, hA₀, hA₁, hψ₀, hψ₁, hψ₀i, hψ₁i, hψ₀A, hψ₁A, hG0, hG1⟩
  refine torusN_not_joined_maslov_zero (X := lemProd ∘ ψ₁) hN hm₁ hm₂
    (fun k => ?_) ⟨G, ψ₀, A₀, hG, hGt, hA₀, hψ₀, hψ₀i, hψ₀A, hG0, hG1⟩
  rw [(maslov_reparam isLagTorus_lemProd hψ₁ hψ₁i A₁ hψ₁A k).2, maslov_lemProd]

/-- info: 'Whitney.isLagTorus_lemProd' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms isLagTorus_lemProd

/-- info: 'Whitney.maslov_lemProd' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms maslov_lemProd

/-- info: 'Whitney.torusN_not_joined_lemProd' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms torusN_not_joined_lemProd

end Whitney
