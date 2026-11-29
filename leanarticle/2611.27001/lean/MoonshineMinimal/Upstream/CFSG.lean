import CFSG.YGroups.Y443.Tri.AssemblyLit
import CFSG.Sporadic.Th.Max3.Maximal
import CFSG.Sporadic.Bridge.Y443Relabel
import CFSG.Sporadic.Bridge.Y322Central
import MoonshineMinimal.MonsterGroup

/-!
Endpoint assembly at CFSG commit
69cb972f587a3ecc035e092253167ff2e303c962.

These four entry modules supply the specific generation, Ivanov-equivalence,
Thompson-centralizer and presentation-bridge results used below. All deep
proofs remain imported from CFSG. This is a reduced interface, not a claim of
a globally minimal transitive import closure.
-/

namespace MoonshineMinimal

noncomputable section

def cfsgOpenEquivGmat :
    CFSG.Open.MonsterY443Derived ≃* CFSG.Monster.Generated.Gmat :=
  (CFSG.YGroups.Y443.y443IvanovInputs_of
    CFSG.YGroups.Y443.gmsInterfaces_Gmat
    CFSG.YGroups.Y443.triangleStabMaximal_fM
    (CFSG.YGroups.Y443.triangulable_twoAGraph_fM_C
      CFSG.Monster.Existence.babyLineOddOrder
      CFSG.YGroups.Y443.oddTypeOrdersCF_tStarG
      (CFSG.YGroups.Y443.threeCGenerated_tStarG
        CFSG.Sporadic.Th.th_sup_centralizer_eq_top))).equiv

/-- Named native-to-presentation maps, with an explicit forward map sigma and
inverse rho upstream. No Classical.choice of a whole equivalence is needed. -/
def nativeY443EquivMonster :
    CFSG.Blueprint.NativeSporadic.M ≃* MonsterGroup :=
  (CFSG.Sporadic.Bridge.Y443.mulEquivTCG
    (CFSG.Sporadic.Bridge.Y443.zFacts_of_centralWord
      CFSG.Sporadic.Bridge.Y322.centralWord)).trans
    TauCeti.Sporadic.Monster.mulEquivPresentedGroupCoxeterAppend.symm

def cfsgGmatEquivMonster :
    CFSG.Monster.Generated.Gmat ≃* MonsterGroup :=
  (CFSG.Sporadic.Bridge.Y443.commutatorMulEquiv.trans
    cfsgOpenEquivGmat).symm.trans
      nativeY443EquivMonster

def cfsgAutOEquivMonster :
    CFSG.Monster.Griess.AutO ≃* MonsterGroup :=
  (MulEquiv.subgroupCongr
    CFSG.YGroups.Y443.Gmat_eq_AutO_of_stroth).symm.trans
      cfsgGmatEquivMonster

end

end MoonshineMinimal
