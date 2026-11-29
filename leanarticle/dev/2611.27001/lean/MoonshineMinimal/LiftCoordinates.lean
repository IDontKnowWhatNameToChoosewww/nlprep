import MoonshineMinimal.SpinGroupCoordinates
import MoonshineMinimal.ShortCoordinates

/-! Original signed short-coordinate lifts under the specified Q map.
Compile-pending candidate; no visible-group or triality compatibility is asserted.
-/
namespace MoonshineMinimal.LiftCoordinates

open GolayCoordinates LatticeCoordinates ShortCoordinates SpinGroupCoordinates

noncomputable section

theorem x_single_forward (c : CFSG.Monster.Griess.ShortIdx) :
    xEquiv (Pi.single c (1 : ℚ)) = Pi.single (shortEquiv c) 1 := by
  classical
  funext j
  obtain ⟨k, rfl⟩ := shortEquiv.surjective j
  rw [x_forward_at_index]
  simp only [Pi.single_apply, shortEquiv.injective.eq_iff]

theorem isShortCoord_Q_forward (r : CFSG.Monster.Spin.Q) :
    CFSG.Monster.Griess.IsShortCoord (CFSG.Monster.Griess.coordOf r) ↔
      VOA.Moonshine.MonsterGriess.IsShortCoord
        (VOA.Moonshine.MonsterGriess.coordOf (QEquiv r)) := by
  rw [coordOf_forward]
  exact isShortCoord_forward _ _

theorem shortIndex_Q_forward (r : CFSG.Monster.Spin.Q)
    (hr : CFSG.Monster.Griess.IsShortCoord (CFSG.Monster.Griess.coordOf r)) :
    shortEquiv ⟨CFSG.Monster.Griess.coordOf r, hr⟩ =
      ⟨VOA.Moonshine.MonsterGriess.coordOf (QEquiv r),
        (isShortCoord_Q_forward r).mp hr⟩ := by
  apply Subtype.ext
  exact (coordOf_forward r).symm

/-- Includes the zero lift on the original non-short coordinates. -/
theorem xLift_forward (r : CFSG.Monster.Spin.Q) :
    xEquiv (CFSG.Monster.Griess.Xlift r) =
      VOA.Moonshine.MonsterGriess.Xlift (QEquiv r) := by
  classical
  by_cases hr : CFSG.Monster.Griess.IsShortCoord (CFSG.Monster.Griess.coordOf r)
  · have hf : VOA.Moonshine.MonsterGriess.IsShortCoord
        (VOA.Moonshine.MonsterGriess.coordOf (QEquiv r)) :=
      (isShortCoord_Q_forward r).mp hr
    let cC : CFSG.Monster.Griess.ShortIdx := ⟨CFSG.Monster.Griess.coordOf r, hr⟩
    let cF : VOA.Moonshine.MonsterGriess.ShortIdx :=
      ⟨VOA.Moonshine.MonsterGriess.coordOf (QEquiv r), hf⟩
    have hindex : shortEquiv cC = cF := shortIndex_Q_forward r hr
    have hsgn : CFSG.Monster.sgn (CFSG.Monster.Griess.centralCoord r) =
        VOA.Moonshine.MonsterGriess.sgn
          (VOA.Moonshine.MonsterGriess.centralCoord (QEquiv r)) :=
      (show CFSG.Monster.sgn (CFSG.Monster.Griess.centralCoord r) =
          VOA.Moonshine.MonsterGriess.sgn (CFSG.Monster.Griess.centralCoord r) from rfl).trans
        (congrArg VOA.Moonshine.MonsterGriess.sgn (centralCoord_forward r).symm)
    have hformula : CFSG.Monster.sgn (CFSG.Monster.Griess.centralCoord r) •
        Pi.single (shortEquiv cC) (1 : ℚ) =
      VOA.Moonshine.MonsterGriess.sgn
          (VOA.Moonshine.MonsterGriess.centralCoord (QEquiv r)) • Pi.single cF (1 : ℚ) :=
      congrArg₂ (fun (q : ℚ) (c : VOA.Moonshine.MonsterGriess.ShortIdx) =>
        q • Pi.single c (1 : ℚ)) hsgn hindex
    exact (congrArg xEquiv (CFSG.Monster.Griess.Xlift_eq hr)).trans
      ((xEquiv.map_smul (CFSG.Monster.sgn (CFSG.Monster.Griess.centralCoord r))
          (Pi.single cC (1 : ℚ))).trans
        ((congrArg (fun x : VOA.Moonshine.MonsterGriess.SpaceX =>
            CFSG.Monster.sgn (CFSG.Monster.Griess.centralCoord r) • x)
            (x_single_forward cC)).trans
          (hformula.trans (VOA.Moonshine.MonsterGriess.Xlift_eq hf).symm)))
  · have hf : ¬ VOA.Moonshine.MonsterGriess.IsShortCoord
        (VOA.Moonshine.MonsterGriess.coordOf (QEquiv r)) :=
      fun h => hr ((isShortCoord_Q_forward r).mpr h)
    simp only [CFSG.Monster.Griess.Xlift, VOA.Moonshine.MonsterGriess.Xlift,
      dite_eq_right hr, dite_eq_right hf, map_zero]

end

end MoonshineMinimal.LiftCoordinates
