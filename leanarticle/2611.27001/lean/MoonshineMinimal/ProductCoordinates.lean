import MoonshineMinimal.Coordinates
import CFSG.Monster.Griess.Trilinear
import VOA.Moonshine.MonsterGriess.Algebra

/-!
Compare the original Griess products using the same explicit coordinate map.
Every summation is reindexed by the specified short or spin equivalence;
all 24-dimensional matrix indices remain unchanged.

Compile-pending source candidate. No generator containment or triality theorem
is asserted by this module.
-/
namespace MoonshineMinimal.ProductCoordinates

open scoped Matrix

open GolayCoordinates ShortCoordinates SpinCoordinates Coordinates

theorem uQ_forward (c : CFSG.Monster.Griess.ShortIdx) :
    VOA.Moonshine.MonsterGriess.uQ (shortEquiv c) = CFSG.Monster.Griess.uQ c := by
  funext i
  exact congrArg (fun z : ℤ => (z : ℚ)) (uvec_forward_entry c i)

theorem Umat_forward (c : CFSG.Monster.Griess.ShortIdx) :
    VOA.Moonshine.MonsterGriess.Umat (shortEquiv c) = CFSG.Monster.Griess.Umat c := by
  simp only [VOA.Moonshine.MonsterGriess.Umat, CFSG.Monster.Griess.Umat, uQ_forward]

theorem qf_forward (c : CFSG.Monster.Griess.ShortIdx)
    (M : Matrix (Fin 24) (Fin 24) ℚ) :
    VOA.Moonshine.MonsterGriess.qf (shortEquiv c) M = CFSG.Monster.Griess.qf c M := by
  simp only [VOA.Moonshine.MonsterGriess.qf, CFSG.Monster.Griess.qf, uQ_forward]

/-- This pair map uses exactly the codeword and cocode maps of the short indices. -/
def shortPairEquiv : (CFSG.Monster.Code.C × CFSG.Monster.Spin.Cocode) ≃ₗ[ZMod 2]
    (VOA.Moonshine.MonsterGriess.Code.C × VOA.Moonshine.MonsterGriess.Spin.Cocode) :=
  codeEquiv.prodCongr cocodeEquiv

theorem short_add_condition (d e c : CFSG.Monster.Griess.ShortIdx) :
    (shortEquiv c).1 = (shortEquiv d).1 + (shortEquiv e).1 ↔ c.1 = d.1 + e.1 := by
  change shortPairEquiv c.1 = shortPairEquiv d.1 + shortPairEquiv e.1 ↔ _
  rw [← shortPairEquiv.map_add]
  exact shortPairEquiv.injective.eq_iff

/-- Preserve the original conditional structure constant and original pairing sign. -/
theorem tau_forward (d e c : CFSG.Monster.Griess.ShortIdx) :
    VOA.Moonshine.MonsterGriess.tau (shortEquiv d) (shortEquiv e) (shortEquiv c) =
      CFSG.Monster.Griess.tau d e c := by
  rw [VOA.Moonshine.MonsterGriess.tau, CFSG.Monster.Griess.tau]
  by_cases h : c.1 = d.1 + e.1
  · rw [if_pos ((short_add_condition d e c).mpr h), if_pos h]
    change VOA.Moonshine.MonsterGriess.sgn
      (VOA.Moonshine.MonsterGriess.Spin.pair (codeEquiv e.1.1) (cocodeEquiv d.1.2)) =
      CFSG.Monster.sgn (CFSG.Monster.Spin.pair e.1.1 d.1.2)
    rw [pair_compatibility] <;> rfl
  · rw [if_neg ((short_add_condition d e c).not.mpr h), if_neg h]

theorem Rmat_forward_entry (c : CFSG.Monster.Griess.ShortIdx)
    (i j : CFSG.Monster.Spin.SpinIdx) :
    VOA.Moonshine.MonsterGriess.Rmat (shortEquiv c) (spinIndexEquiv i) (spinIndexEquiv j) =
      CFSG.Monster.Griess.Rmat c i j :=
  qmat_forward_entry 0 c.1.1 c.1.2 i j

/-- Reindex the original inner spin sum in matrix multiplication. -/
theorem Rmat_w_forward (c : CFSG.Monster.Griess.ShortIdx)
    (N : CFSG.Monster.Griess.SpaceW) :
    VOA.Moonshine.MonsterGriess.Rmat (shortEquiv c) * wEquiv N =
      wEquiv (CFSG.Monster.Griess.Rmat c * N) := by
  ext j i
  obtain ⟨k, rfl⟩ := spinIndexEquiv.surjective j
  rw [w_forward_at_index]
  change (∑ l, VOA.Moonshine.MonsterGriess.Rmat (shortEquiv c) (spinIndexEquiv k) l *
      wEquiv N l i) = ∑ l, CFSG.Monster.Griess.Rmat c k l * N l i
  calc
    (∑ l, VOA.Moonshine.MonsterGriess.Rmat (shortEquiv c) (spinIndexEquiv k) l *
        wEquiv N l i) =
        ∑ l, VOA.Moonshine.MonsterGriess.Rmat (shortEquiv c) (spinIndexEquiv k)
          (spinIndexEquiv l) * wEquiv N (spinIndexEquiv l) i :=
      (spinIndexEquiv.sum_comp (fun l =>
        VOA.Moonshine.MonsterGriess.Rmat (shortEquiv c) (spinIndexEquiv k) l *
          wEquiv N l i)).symm
    _ = ∑ l, CFSG.Monster.Griess.Rmat c k l * N l i := by
      simp only [Rmat_forward_entry, w_forward_at_index]

/-- The original 24×24 sandwich matrix is unchanged. -/
theorem sandwich_forward (c : CFSG.Monster.Griess.ShortIdx)
    (N N' : CFSG.Monster.Griess.SpaceW) :
    (wEquiv N)ᵀ * VOA.Moonshine.MonsterGriess.Rmat (shortEquiv c) * wEquiv N' =
      Nᵀ * CFSG.Monster.Griess.Rmat c * N' := by
  rw [Matrix.mul_assoc, Rmat_w_forward, w_gram, ← Matrix.mul_assoc]

theorem Am_forward (u : CFSG.Monster.Griess.SpaceB) :
    VOA.Moonshine.MonsterGriess.Am (griessEquiv u) = CFSG.Monster.Griess.Am u := rfl

theorem xs_forward (u : CFSG.Monster.Griess.SpaceB) :
    VOA.Moonshine.MonsterGriess.xs (griessEquiv u) = xEquiv (CFSG.Monster.Griess.xs u) := rfl

theorem Nm_forward (u : CFSG.Monster.Griess.SpaceB) :
    VOA.Moonshine.MonsterGriess.Nm (griessEquiv u) = wEquiv (CFSG.Monster.Griess.Nm u) := rfl

theorem Umat_sum_forward (x y : CFSG.Monster.Griess.SpaceX) :
    (∑ c, (xEquiv x c * xEquiv y c) • VOA.Moonshine.MonsterGriess.Umat c) =
      ∑ c, (x c * y c) • CFSG.Monster.Griess.Umat c := by
  calc
    (∑ c, (xEquiv x c * xEquiv y c) • VOA.Moonshine.MonsterGriess.Umat c) =
        ∑ c, (xEquiv x (shortEquiv c) * xEquiv y (shortEquiv c)) •
          VOA.Moonshine.MonsterGriess.Umat (shortEquiv c) :=
      (shortEquiv.sum_comp (fun c =>
        (xEquiv x c * xEquiv y c) • VOA.Moonshine.MonsterGriess.Umat c)).symm
    _ = ∑ c, (x c * y c) • CFSG.Monster.Griess.Umat c := by
      simp only [x_forward_at_index, Umat_forward]

theorem tau_sum_forward (x y : CFSG.Monster.Griess.SpaceX)
    (c : CFSG.Monster.Griess.ShortIdx) :
    (∑ d, ∑ e, xEquiv x d * xEquiv y e *
      VOA.Moonshine.MonsterGriess.tau d e (shortEquiv c)) =
      ∑ d, ∑ e, x d * y e * CFSG.Monster.Griess.tau d e c := by
  calc
    (∑ d, ∑ e, xEquiv x d * xEquiv y e *
        VOA.Moonshine.MonsterGriess.tau d e (shortEquiv c)) =
        ∑ d, ∑ e, xEquiv x (shortEquiv d) * xEquiv y e *
          VOA.Moonshine.MonsterGriess.tau (shortEquiv d) e (shortEquiv c) :=
      (shortEquiv.sum_comp (fun d => ∑ e, xEquiv x d * xEquiv y e *
        VOA.Moonshine.MonsterGriess.tau d e (shortEquiv c))).symm
    _ = ∑ d, ∑ e, xEquiv x (shortEquiv d) * xEquiv y (shortEquiv e) *
        VOA.Moonshine.MonsterGriess.tau (shortEquiv d) (shortEquiv e) (shortEquiv c) := by
      apply Finset.sum_congr rfl
      intro d _
      exact (shortEquiv.sum_comp (fun e => xEquiv x (shortEquiv d) * xEquiv y e *
        VOA.Moonshine.MonsterGriess.tau (shortEquiv d) e (shortEquiv c))).symm
    _ = ∑ d, ∑ e, x d * y e * CFSG.Monster.Griess.tau d e c := by
      simp only [x_forward_at_index, tau_forward]

theorem W_sum_forward (x : CFSG.Monster.Griess.SpaceX)
    (N : CFSG.Monster.Griess.SpaceW) :
    (∑ c, xEquiv x c • (VOA.Moonshine.MonsterGriess.Rmat c * wEquiv N -
      (4 : ℚ)⁻¹ • (VOA.Moonshine.MonsterGriess.Rmat c * wEquiv N *
        VOA.Moonshine.MonsterGriess.Umat c))) =
      wEquiv (∑ c, x c • (CFSG.Monster.Griess.Rmat c * N -
        (4 : ℚ)⁻¹ • (CFSG.Monster.Griess.Rmat c * N * CFSG.Monster.Griess.Umat c))) := by
  calc
    (∑ c, xEquiv x c • (VOA.Moonshine.MonsterGriess.Rmat c * wEquiv N -
        (4 : ℚ)⁻¹ • (VOA.Moonshine.MonsterGriess.Rmat c * wEquiv N *
          VOA.Moonshine.MonsterGriess.Umat c))) =
        ∑ c, xEquiv x (shortEquiv c) •
          (VOA.Moonshine.MonsterGriess.Rmat (shortEquiv c) * wEquiv N -
            (4 : ℚ)⁻¹ • (VOA.Moonshine.MonsterGriess.Rmat (shortEquiv c) * wEquiv N *
              VOA.Moonshine.MonsterGriess.Umat (shortEquiv c))) :=
      (shortEquiv.sum_comp (fun c => xEquiv x c •
        (VOA.Moonshine.MonsterGriess.Rmat c * wEquiv N -
          (4 : ℚ)⁻¹ • (VOA.Moonshine.MonsterGriess.Rmat c * wEquiv N *
            VOA.Moonshine.MonsterGriess.Umat c)))).symm
    _ = ∑ c, x c • (wEquiv (CFSG.Monster.Griess.Rmat c * N) -
        (4 : ℚ)⁻¹ • (wEquiv (CFSG.Monster.Griess.Rmat c * N) *
          CFSG.Monster.Griess.Umat c)) := by
      simp only [x_forward_at_index, Rmat_w_forward, Umat_forward]
    _ = wEquiv (∑ c, x c • (CFSG.Monster.Griess.Rmat c * N -
        (4 : ℚ)⁻¹ • (CFSG.Monster.Griess.Rmat c * N * CFSG.Monster.Griess.Umat c))) := by
      simp only [map_sum, map_smul, map_sub, w_right_mul]

theorem gmulA_forward (u v : CFSG.Monster.Griess.SpaceB) :
    VOA.Moonshine.MonsterGriess.gmulA (griessEquiv u) (griessEquiv v) =
      CFSG.Monster.Griess.gmulA u v := by
  rw [VOA.Moonshine.MonsterGriess.gmulA, CFSG.Monster.Griess.gmulA]
  simp only [Am_forward, xs_forward, Nm_forward, w_gram]
  rw [Umat_sum_forward]

theorem gmulX_forward (u v : CFSG.Monster.Griess.SpaceB)
    (c : CFSG.Monster.Griess.ShortIdx) :
    VOA.Moonshine.MonsterGriess.gmulX (griessEquiv u) (griessEquiv v) (shortEquiv c) =
      CFSG.Monster.Griess.gmulX u v c := by
  rw [VOA.Moonshine.MonsterGriess.gmulX, CFSG.Monster.Griess.gmulX]
  simp only [Am_forward, xs_forward, Nm_forward, x_forward_at_index,
    sandwich_forward, qf_forward]
  rw [tau_sum_forward]

theorem gmulWHalf_forward (u v : CFSG.Monster.Griess.SpaceB) :
    VOA.Moonshine.MonsterGriess.gmulWHalf (griessEquiv u) (griessEquiv v) =
      wEquiv (CFSG.Monster.Griess.gmulWHalf u v) := by
  rw [VOA.Moonshine.MonsterGriess.gmulWHalf, CFSG.Monster.Griess.gmulWHalf]
  simp only [Am_forward, xs_forward, Nm_forward, map_add, map_smul, w_right_mul]
  rw [W_sum_forward]

theorem gmulW_forward (u v : CFSG.Monster.Griess.SpaceB) :
    VOA.Moonshine.MonsterGriess.gmulW (griessEquiv u) (griessEquiv v) =
      wEquiv (CFSG.Monster.Griess.gmulW u v) := by
  rw [VOA.Moonshine.MonsterGriess.gmulW, CFSG.Monster.Griess.gmulW,
    gmulWHalf_forward, gmulWHalf_forward, map_add]

/-- H2 candidate: this same explicit coordinate map preserves the original products. -/
theorem product_forward (u v : CFSG.Monster.Griess.SpaceB) :
    griessEquiv (CFSG.Monster.Griess.gmul u v) =
      VOA.Moonshine.MonsterGriess.gmul (griessEquiv u) (griessEquiv v) := by
  rw [CFSG.Monster.Griess.gmul_apply, VOA.Moonshine.MonsterGriess.gmul_apply]
  apply Prod.ext
  · apply Subtype.ext
    change CFSG.Monster.Griess.gmulA u v =
      VOA.Moonshine.MonsterGriess.gmulA (griessEquiv u) (griessEquiv v)
    exact (gmulA_forward u v).symm
  · apply Prod.ext
    · funext c
      obtain ⟨d, rfl⟩ := shortEquiv.surjective c
      change xEquiv (CFSG.Monster.Griess.gmulX u v) (shortEquiv d) =
        VOA.Moonshine.MonsterGriess.gmulX (griessEquiv u) (griessEquiv v) (shortEquiv d)
      rw [x_forward_at_index]
      exact (gmulX_forward u v d).symm
    · change wEquiv (CFSG.Monster.Griess.gmulW u v) =
        VOA.Moonshine.MonsterGriess.gmulW (griessEquiv u) (griessEquiv v)
      exact (gmulW_forward u v).symm

end MoonshineMinimal.ProductCoordinates
