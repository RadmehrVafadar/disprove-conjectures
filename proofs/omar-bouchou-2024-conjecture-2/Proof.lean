import Hunt.DoubleRoman

set_option maxRecDepth 10000
set_option maxHeartbeats 1000000

namespace CliqueCorona
open Hunt Hunt.Graph Hunt.DoubleRoman

def graph : Graph := ⟨12,
  [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3),(4,5),(4,6),(4,7),(5,6),(5,7),(6,7),
   (8,9),(8,10),(8,11),(9,10),(9,11),(10,11),(0,4),(4,8),(0,8)]⟩

def hypotheses (g : Graph) : Prop :=
  g.simple = true ∧ g.connected = true ∧ g.vertices.all (fun u => decide (3 ≤ g.degree u)) = true

def proposed (g : Graph) : Prop :=
  hypotheses g → ∃ f, OuterValid g f ∧ weight g f ≤ (g.order : Int) + 1

private def cost (a b c d : Label) : Int := (a.val : Int) + b.val + c.val + d.val

/-- The last three vertices have no external neighbors. Check all 256
    labelings of a four-clique, leaving its attachment vertex unrestricted. -/
private theorem blockBound : ∀ a b c d : Label,
    outerGuarded b [a,c,d] = true → outerGuarded c [a,b,d] = true →
    outerGuarded d [a,b,c] = true →
    4 ≤ cost a b c d ∧ (a ≠ 0 → 5 ≤ cost a b c d) := by decide +kernel

private theorem separate {a b : Label} {ns : List Label} (h : outerGuarded a ns = true)
    (mem : b ∈ ns) : a ≠ 0 ∨ b ≠ 0 := by
  by_cases ha : a = 0
  · subst a
    have neighbors := (Bool.and_eq_true_iff.mp h).2
    have nonzero : ns.all (· != 0) = true := by simpa using neighbors
    exact Or.inr (by simpa using List.all_eq_true.mp nonzero b mem)
  · exact Or.inl ha

private theorem lower (f : Nat → Label) (h : OuterValid graph f) : 14 ≤ weight graph f := by
  have p := blockBound (f 0) (f 1) (f 2) (f 3) (h 1 (by decide)) (h 2 (by decide)) (h 3 (by decide))
  have q := blockBound (f 4) (f 5) (f 6) (f 7) (h 5 (by decide)) (h 6 (by decide)) (h 7 (by decide))
  have r := blockBound (f 8) (f 9) (f 10) (f 11) (h 9 (by decide)) (h 10 (by decide)) (h 11 (by decide))
  have v0 : outerGuarded (f 0) [f 1,f 2,f 3,f 4,f 8] = true := h 0 (by decide)
  have v4 : outerGuarded (f 4) [f 0,f 5,f 6,f 7,f 8] = true := h 4 (by decide)
  have pq := separate v0 (show f 4 ∈ [f 1,f 2,f 3,f 4,f 8] by simp)
  have pr := separate v0 (show f 8 ∈ [f 1,f 2,f 3,f 4,f 8] by simp)
  have qr := separate v4 (show f 8 ∈ [f 0,f 5,f 6,f 7,f 8] by simp)
  have total : weight graph f = cost (f 0) (f 1) (f 2) (f 3) +
      cost (f 4) (f 5) (f 6) (f 7) + cost (f 8) (f 9) (f 10) (f 11) := by
    simp only [weight, graph, vertices, show List.range 12 = [0,1,2,3,4,5,6,7,8,9,10,11] from rfl,
      List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, cost, Int.add_assoc, Int.add_zero]
  rw [total]
  grind

def optimal (v : Nat) : Label :=
  if [0,5,9].contains v then 0 else if [4,8].contains v then 3 else if v = 1 then 2 else 1

theorem sourceHypotheses : hypotheses graph := by unfold hypotheses; decide +kernel

theorem attained : OuterValid graph optimal ∧ weight graph optimal = 14 := by
  constructor
  · intro v hv
    have table : ∀ i : Fin 12, outerGuarded (optimal i.val) ((graph.neighbors i.val).map optimal) = true := by
      decide +kernel
    exact table ⟨v,hv⟩
  · decide +kernel

end CliqueCorona

open CliqueCorona

theorem counterexample : hypotheses graph ∧ ¬ proposed graph ∧
    Hunt.DoubleRoman.OuterValid graph optimal ∧ Hunt.DoubleRoman.weight graph optimal = 14 := by
  refine ⟨sourceHypotheses, ?_, attained⟩
  intro bound
  obtain ⟨f, valid, small⟩ := bound sourceHypotheses
  have enough := CliqueCorona.lower f valid
  change _ ≤ (12 : Int) + 1 at small
  omega
