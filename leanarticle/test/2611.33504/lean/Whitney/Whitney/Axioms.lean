import Whitney.Theorem1
import Whitney.Scaling
import Whitney.Exactness
import Whitney.WhitneyProduct
import Whitney.Torus
import Whitney.Theorem2iii
import Whitney.Homothety

/-!
# Axiom check for the main results

Each result depends only on `propext`, `Classical.choice`, `Quot.sound`. The file fails to compile if any of
them picks up another axiom (or `sorryAx`).
-/

/-- info: 'Whitney.whitney_sphere_self_shrinker' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.whitney_sphere_self_shrinker

/-- info: 'Whitney.IsShrinkerOn.smul' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.IsShrinkerOn.smul

/-- info: 'Whitney.shrinker_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.shrinker_iff

/-- info: 'Whitney.shrinker_centred_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.shrinker_centred_iff

/-- info: 'Whitney.whitney_product_lagrangian_immersion' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.whitney_product_lagrangian_immersion

/-- info: 'Whitney.whitney_product_shrinker_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.whitney_product_shrinker_iff

/-- info: 'Whitney.lemniscate_torus_shrinker' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.lemniscate_torus_shrinker

/-- info: 'Whitney.Torus.torus_self_shrinker' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.Torus.torus_self_shrinker

/-- info: 'Whitney.Torus.torus_not_injective' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.Torus.torus_not_injective

/-- info: 'Whitney.Torus.norm_meanCurv_torus_sq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.Torus.norm_meanCurv_torus_sq

/-- info: 'Whitney.soliton_prof_circle_invariant' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.soliton_prof_circle_invariant

/-- info: 'Whitney.homothetic_normal_velocity' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Whitney.homothetic_normal_velocity
