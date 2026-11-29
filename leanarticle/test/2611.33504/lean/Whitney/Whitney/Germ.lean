import Whitney.Immersion

set_option autoImplicit false

/-!
# Germ lemmas for the immersion calculus

Every operator of the immersion calculus (`pd`, `dX`, `metric`, `tgrad`, `tdiv`, `proj`, `perp`,
`meanCurv`, `flowPot`, `flowVel`) evaluated at `x` depends only on the germs at `x` of its inputs.
Each pointwise `_congr` lemma comes with an `eventuallyEq_` version on a neighbourhood.
-/

open scoped Topology

namespace Whitney

variable {ι ν : Type*} [Fintype ι] [DecidableEq ι] [Fintype ν]
variable {X Y : EI ι → AmbI ν} {x : EI ι}

theorem pd_congr {f f' : EI ι → ℝ} (h : f =ᶠ[𝓝 x] f') (i : ι) : pd f i x = pd f' i x := by
  unfold pd; rw [h.fderiv_eq]

theorem dX_congr (h : X =ᶠ[𝓝 x] Y) : dX X x = dX Y x := by
  funext i; unfold dX; rw [h.fderiv_eq]

theorem eventuallyEq_dX (h : X =ᶠ[𝓝 x] Y) : (fun y => dX X y) =ᶠ[𝓝 x] fun y => dX Y y :=
  h.eventuallyEq_nhds.mono fun _ hy => dX_congr hy

theorem metric_congr (h : X =ᶠ[𝓝 x] Y) : metric X x = metric Y x := by
  unfold metric; rw [dX_congr h]

theorem eventuallyEq_metric (h : X =ᶠ[𝓝 x] Y) :
    (fun y => metric X y) =ᶠ[𝓝 x] fun y => metric Y y :=
  h.eventuallyEq_nhds.mono fun _ hy => metric_congr hy

theorem isImmersionAt_congr (h : X =ᶠ[𝓝 x] Y) : IsImmersionAt X x ↔ IsImmersionAt Y x := by
  unfold IsImmersionAt; rw [dX_congr h]

theorem isLagrangianAt_congr (h : X =ᶠ[𝓝 x] Y) : IsLagrangianAt X x ↔ IsLagrangianAt Y x := by
  unfold IsLagrangianAt; rw [dX_congr h]

theorem tgrad_congr (h : X =ᶠ[𝓝 x] Y) {f f' : EI ι → ℝ} (hf : f =ᶠ[𝓝 x] f') :
    tgrad X f x = tgrad Y f' x := by
  simp only [tgrad, metric_congr h, dX_congr h, pd_congr hf]

theorem eventuallyEq_tgrad (h : X =ᶠ[𝓝 x] Y) {f f' : EI ι → ℝ} (hf : f =ᶠ[𝓝 x] f') :
    (fun y => tgrad X f y) =ᶠ[𝓝 x] fun y => tgrad Y f' y :=
  (h.eventuallyEq_nhds.and hf.eventuallyEq_nhds).mono fun _ hy => tgrad_congr hy.1 hy.2

theorem tdiv_congr (h : X =ᶠ[𝓝 x] Y) {V W : EI ι → AmbI ν} (hV : V =ᶠ[𝓝 x] W) :
    tdiv X V x = tdiv Y W x := by
  simp only [tdiv, metric_congr h, dX_congr h, hV.fderiv_eq]

theorem eventuallyEq_tdiv (h : X =ᶠ[𝓝 x] Y) {V W : EI ι → AmbI ν} (hV : V =ᶠ[𝓝 x] W) :
    (fun y => tdiv X V y) =ᶠ[𝓝 x] fun y => tdiv Y W y :=
  (h.eventuallyEq_nhds.and hV.eventuallyEq_nhds).mono fun _ hy => tdiv_congr hy.1 hy.2

theorem proj_congr (h : X =ᶠ[𝓝 x] Y) (v : AmbI ν) : proj X x v = proj Y x v := by
  simp only [proj, metric_congr h, dX_congr h]

theorem perp_congr (h : X =ᶠ[𝓝 x] Y) (v : AmbI ν) : perp X x v = perp Y x v := by
  simp only [perp, proj_congr h]

theorem meanCurv_congr (h : X =ᶠ[𝓝 x] Y) : meanCurv X x = meanCurv Y x := by
  have key : ∀ i : ι, (fun y => √(metric X y).det •
      ∑ j, (metric X y)⁻¹ i j • dX X y j) =ᶠ[𝓝 x] fun y => √(metric Y y).det •
      ∑ j, (metric Y y)⁻¹ i j • dX Y y j := fun i =>
    h.eventuallyEq_nhds.mono fun y hy => by simp only [metric_congr hy, dX_congr hy]
  unfold meanCurv
  rw [metric_congr h]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [(key i).fderiv_eq]

theorem eventuallyEq_meanCurv (h : X =ᶠ[𝓝 x] Y) :
    (fun y => meanCurv X y) =ᶠ[𝓝 x] fun y => meanCurv Y y :=
  h.eventuallyEq_nhds.mono fun _ hy => meanCurv_congr hy

theorem flowPot_congr (h : X =ᶠ[𝓝 x] Y) : flowPot X x = flowPot Y x := by
  unfold flowPot
  exact tdiv_congr h (eventuallyEq_meanCurv h |>.fun_comp J)

theorem eventuallyEq_flowPot (h : X =ᶠ[𝓝 x] Y) : flowPot X =ᶠ[𝓝 x] flowPot Y :=
  h.eventuallyEq_nhds.mono fun _ hy => flowPot_congr hy

theorem flowVel_congr (h : X =ᶠ[𝓝 x] Y) : flowVel X x = flowVel Y x := by
  unfold flowVel
  rw [tgrad_congr h (eventuallyEq_flowPot h)]

end Whitney

/-- info: 'Whitney.meanCurv_congr' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.meanCurv_congr

/-- info: 'Whitney.flowPot_congr' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.flowPot_congr

/-- info: 'Whitney.flowVel_congr' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.flowVel_congr

/-- info: 'Whitney.tdiv_congr' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Whitney.tdiv_congr
