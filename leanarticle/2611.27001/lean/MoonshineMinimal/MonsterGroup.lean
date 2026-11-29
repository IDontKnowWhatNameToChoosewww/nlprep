import TauCeti.GroupTheory.SpecificGroups.CFSG.Sporadic.Monster

/-!
Semantic endpoint; verification status is recorded in acceptance artifacts.

TauCeti pin: 6e0c6acab5f4c6f42e5f5bab9bd5e4e84f74c380.

`MonsterGroup` is the independently defined Bray/Ivanov Monster presentation:
12 generators a,b1,c1,d1,e1,b2,c2,d2,e2,b3,c3,d3 on the Y443 diagram;
generator squares, adjacent-product cubes, nonadjacent-product squares;
(a b1 c1 a b2 c2 a b3 c3)^10 and (a b3 c3 d3 b1 c1 b2)^9.
All these words are imposed as relators. The group is a quotient of the free
group by their normal closure, not a group chosen by its name or metadata.

Source: Ivanov, Y-groups via Transitive Extension, J. Algebra 218 (1999),
412--435; presentation/quotient identification in section 3.9, pp. 430--431.
The named equivalence below exposes the exact Coxeter quotient. CFSG supplies
the imported equivalence from its concrete Griess model to this presentation.
-/

namespace MoonshineMinimal

/-- The standard Monster presentation, with its definition visible at this name. -/
abbrev MonsterGroup : Type := TauCeti.Sporadic.Monster.presentation.Group

/-- Semantic certificate: the target is exactly the Y443 Coxeter group with
the spider and central-word relations imposed. Both maps are supplied upstream. -/
def monsterPresentationEquiv :
    MonsterGroup ≃*
      PresentedGroup
        (TauCeti.Sporadic.Monster.coxeterMatrix.relationsSet ∪
          TauCeti.Relator.relatorSet TauCeti.Sporadic.Monster.adjoinedRelators) :=
  TauCeti.Sporadic.Monster.mulEquivPresentedGroupCoxeterAppend

end MoonshineMinimal
