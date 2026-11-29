# HSLflow-Whitney

A Lean 4 formalization of

> Jingyi Chen and Micah Warren, *The Whitney sphere and tori as self-shrinkers*

for the Hamiltonian gradient flow of volume `∂ₜF = J∇div(JH)` of Lagrangian immersions in `ℂⁿ`
(Chen–Warren, *A geometric flow towards Hamiltonian stationary submanifolds*, arXiv:2403.13997).

Every result of the paper is verified with no axioms beyond those of Lean's core logic
(`propext`, `Classical.choice`, `Quot.sound`), with one exception: Gromov's theorem
(M. Gromov, *Pseudo holomorphic curves in symplectic manifolds*, Invent. Math. 82 (1985), Corollary 2.3.B₂)
is not formalized. The statements that use it take it as an explicit hypothesis
(`Whitney.GromovTorus`, `WhitneyGlobal.GromovClosed`). Each main theorem is followed in its file by a
`#guard_msgs in #print axioms` check, so a build fails if anything else is used.

## Layout

| Package | Content | Depends on |
|---|---|---|
| `Whitney/` | Immersion calculus in coordinates; all explicit and local results | Mathlib |
| `WhitneyGlobal/` | Results on closed manifolds: Theorem 3, Theorem 4, Proposition 1 | `Whitney`, DifferentialGeometry |
| `WhitneyFlow/` | The explicit shrinkers as solutions of the flow: homothetic evolution and uniqueness | `Whitney`, `CWFlow` |
| `CWFlow/` | Short-time existence and uniqueness of the flow on closed manifolds (arXiv:2403.13997, Prop. 3.2, Thm. 3.4) | ShortTime |

External dependencies, pinned: Mathlib `v4.33.1`;
[DifferentialGeometry](https://github.com/qinz1yang/differential-geometry) `v0.1.3`;
[parabolic-short-time-lean](https://github.com/micah541/parabolic-short-time-lean) (`ShortTime`, commit `7b15b01`).

## Where the results are

| Paper | Lean |
|---|---|
| Lemma 1 (shrinker criterion) | `Whitney.shrinker_iff` |
| Theorem 1 (Whitney sphere, `c = 2n(n+2)`) | `Whitney.whitney_sphere_self_shrinker`; on `Sⁿ`: `WhitneyFlow.isShrinker_Wsph`; angle: `Whitney.Sphere.meanCurv_eq_J_tgrad_angle`, `lap_angle`, `det_frame_rad` |
| Homothetic evolution, uniqueness, blow-up rate | `WhitneyFlow.whitney_sphere_flow`; `Whitney.homothetic_normal_velocity`, `Whitney.norm_meanCurv_homothetic` |
| Corollary 1 (products) | `Whitney.whitney_product_shrinker_iff`, `whitney_product_lagrangian_immersion`, `ne_card_zero_set`; flow: `WhitneyFlow.whitney_product_flow` |
| Theorem 2(i) | `Whitney.lemniscate_torus_shrinker` |
| Theorem 2(ii) | `Whitney.torusN_self_shrinker`, `metric_torusN`, `flowPot_torusN`, `gaussCurv_torusN`, `gaussExt_torusN`, `norm_meanCurv_torusN_sq`, `radius_ratio`, `torusN_not_congruent_prodCurve`, `torusN_not_similar`, `torusN_not_similar_equal_weight`, `torusN_noncongruent`; flow: `WhitneyFlow.torusN_flow` |
| Theorem 2(iii) | `Whitney.soliton_prof_circle_invariant` |
| Theorem 3 | `WhitneyGlobal.shrinker_exact`, `WhitneyGlobal.no_closed_embedded_shrinker` (assuming `GromovClosed`); in charts: `Whitney.shrinker_centred_iff` |
| Theorem 4 (Korányi rigidity) | `WhitneyGlobal.koranyi_rigidity`, `WhitneyGlobal.koranyi_shrinker` |
| Identities (zeta) | `Whitney.lap_half_normSq`, `lap_height`, `normSq_tgrad_add` |
| Proposition 1(i) | `WhitneyGlobal.volume_identity` |
| Proposition 1(ii) | `WhitneyGlobal.prop1_ii` |
| Proposition 2(i) | `Whitney.maslov_torusN_class`, `range_maslov_torusN`, `torusN_not_joined` |
| Proposition 2(ii) | `Whitney.torusN_not_exactDeformation_embedded` (assuming `GromovTorus`), `torusN_not_joined_maslov_zero`, `maslov_lemProd`, `torusN_not_joined_lemProd` |
| Proposition 2(iii) | `Whitney.torusN_double_point`, `primInv_smul`, `exact_of_hamiltonian_isotopy`, `torusN_not_hamiltonian_isotopic_dilate` |

## Building

Lean `v4.33.1` (see each `lean-toolchain`). Build each package from its own directory:

```
cd Whitney        && lake exe cache get && lake build
cd WhitneyGlobal  && lake exe cache get && lake build
cd WhitneyFlow    && lake exe cache get && lake build
```

Each package fetches its dependencies into its own `.lake/packages`; `lake exe cache get` downloads the
compiled Mathlib. DifferentialGeometry and ShortTime are compiled from
source on first build; this takes a while and several GB of memory.
