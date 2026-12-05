import Std.Tactic

namespace GoodEdges

/-- A Boolean incidence matrix represents a simple bipartite graph with the given part sizes. -/
abbrev Graph := Fin 25 → Fin 26 → Bool

def leftDegree (g : Graph) (u : Fin 25) : Nat :=
  (List.finRange 26).countP (g u)

def rightDegree (g : Graph) (v : Fin 26) : Nat :=
  (List.finRange 25).countP (fun u => g u v)

def edgeCount (g : Graph) : Nat :=
  ((List.finRange 25).map (leftDegree g)).sum

def Admissible (g : Graph) : Prop :=
  edgeCount g = 105 ∧ (∀ u, 0 < leftDegree g u) ∧ (∀ v, 0 < rightDegree g v)

def goodCount (g : Graph) : Nat :=
  ((List.finRange 25).map fun u =>
    (List.finRange 26).countP fun v => g u v && decide (rightDegree g v < leftDegree g u)).sum

def conjecture : Prop := ∀ g : Graph, Admissible g → goodCount g ≤ 84

/-- The first twenty rows form five disjoint 4-by-5 blocks. The final five share column 25. -/
def witness (u : Fin 25) (v : Fin 26) : Bool :=
  if u.val < 20 then v.val < 25 && u.val / 4 == v.val / 5 else v.val == 25

end GoodEdges

open GoodEdges

theorem counterexample : Admissible witness ∧ goodCount witness = 100 ∧ ¬ conjecture := by
  have admissible : Admissible witness := by
    unfold Admissible
    decide +kernel
  have count : goodCount witness = 100 := by decide +kernel
  refine ⟨admissible, count, ?_⟩
  intro h
  have bound := h witness admissible
  omega
