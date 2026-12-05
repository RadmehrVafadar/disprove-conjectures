import Hunt.Graph

set_option maxRecDepth 10000
set_option maxHeartbeats 5000000

namespace PrismRing
open Hunt Hunt.Graph

abbrev Label := Fin 4

def graph : Graph := ⟨18,
  [(0,1), (0,2), (0,15), (1,2), (1,4), (2,5), (3,4), (3,5), (3,6), (4,5),
   (6,7), (6,8), (7,8), (7,10), (8,11), (9,10), (9,11), (9,12), (10,11),
   (12,13), (12,14), (13,14), (13,16), (14,17), (15,16), (15,17), (16,17)]⟩

def hypotheses (g : Graph) : Prop :=
  g.simple = true ∧ 2 ≤ g.order ∧ g.connected = true ∧
  g.vertices.all (fun u => g.degree u == 3) = true

def guarded (label : Label) (neighbors : List Label) : Bool :=
  decide (2 ≤ label.val) || neighbors.any (fun n => n.val == 3) ||
    (if label.val == 1 then neighbors.any (fun n => n.val == 2)
     else decide (2 ≤ neighbors.countP (fun n => n.val == 2)))

def Valid (g : Graph) (f : Nat → Label) : Prop :=
  ∀ v, v < g.order → guarded (f v) ((g.neighbors v).map f) = true

def weight (g : Graph) (f : Nat → Label) : Int :=
  (g.vertices.map (fun v => ((f v).val : Int))).sum

def independent (g : Graph) (s : BitVec g.order) : Bool :=
  g.edges.all fun (u,v) => !(s.getLsbD u && s.getLsbD v)

/-- The minimum over valid labelings and maximum over independent sets meet the
    proposed bound exactly when some feasible pair meets it. -/
def proposed (g : Graph) : Prop :=
  hypotheses g → ∃ (f : Nat → Label) (s : BitVec g.order),
    Valid g f ∧ independent g s = true ∧ 3 * weight g f ≤ 7 * (card s : Int) + 5

structure Block where
  a : Label
  b : Label
  c : Label
  d : Label
  e : Label
  f : Label

def blockAt (label : Nat → Label) (start : Nat) : Block :=
  ⟨label start, label (start+1), label (start+2), label (start+3), label (start+4), label (start+5)⟩

def cost (p : Block) : Int :=
  (p.a.val : Int) + p.b.val + p.c.val + p.d.val + p.e.val + p.f.val

def internal (p : Block) : Bool :=
  guarded p.b [p.a,p.c,p.e] && guarded p.c [p.a,p.b,p.f] &&
  guarded p.e [p.b,p.d,p.f] && guarded p.f [p.c,p.d,p.e]

def credit (a : Label) : Int := if a.val ≥ 2 then 1 else 0

def debt (a b c : Label) : Int := if guarded a [b,c] then 0 else 1

def balance (p : Block) : Int :=
  credit p.a + credit p.d - debt p.a p.b p.c - debt p.d p.e p.f

abbrev localBound (p : Block) : Prop :=
  10 + balance p ≤ 2 * cost p ∧
  (2 * cost p = 10 + balance p → balance p = -2 ∨ balance p = 2)

/-- All 4^6 local labelings, including label 1. Only the two terminals
    can receive help from outside their block. -/
private theorem blockTable : ∀ a b c d e f : Label,
    internal ⟨a,b,c,d,e,f⟩ = true → localBound ⟨a,b,c,d,e,f⟩ := by native_decide

private theorem blockBound (p : Block) (h : internal p = true) : localBound p :=
  blockTable p.a p.b p.c p.d p.e p.f h

private theorem terminalTable : ∀ a b c outside : Label,
    (guarded a [b,c,outside] = true ∨ guarded a [outside,b,c] = true) →
    debt a b c ≤ credit outside := by native_decide

private theorem fourGuards {a b c d : Bool} (ha : a = true) (hb : b = true)
    (hc : c = true) (hd : d = true) : (a && b && c && d) = true := by
  simp [ha, hb, hc, hd]

private theorem lower (f : Nat → Label) (h : Valid graph f) : 16 ≤ weight graph f := by
  have h0 : guarded (f 0) [f 1, f 2, f 15] = true := h 0 (by decide)
  have h1 : guarded (f 1) [f 0, f 2, f 4] = true := h 1 (by decide)
  have h2 : guarded (f 2) [f 0, f 1, f 5] = true := h 2 (by decide)
  have h3 : guarded (f 3) [f 4, f 5, f 6] = true := h 3 (by decide)
  have h4 : guarded (f 4) [f 1, f 3, f 5] = true := h 4 (by decide)
  have h5 : guarded (f 5) [f 2, f 3, f 4] = true := h 5 (by decide)
  have h6 : guarded (f 6) [f 3, f 7, f 8] = true := h 6 (by decide)
  have h7 : guarded (f 7) [f 6, f 8, f 10] = true := h 7 (by decide)
  have h8 : guarded (f 8) [f 6, f 7, f 11] = true := h 8 (by decide)
  have h9 : guarded (f 9) [f 10, f 11, f 12] = true := h 9 (by decide)
  have h10 : guarded (f 10) [f 7, f 9, f 11] = true := h 10 (by decide)
  have h11 : guarded (f 11) [f 8, f 9, f 10] = true := h 11 (by decide)
  have h12 : guarded (f 12) [f 9, f 13, f 14] = true := h 12 (by decide)
  have h13 : guarded (f 13) [f 12, f 14, f 16] = true := h 13 (by decide)
  have h14 : guarded (f 14) [f 12, f 13, f 17] = true := h 14 (by decide)
  have h15 : guarded (f 15) [f 0, f 16, f 17] = true := h 15 (by decide)
  have h16 : guarded (f 16) [f 13, f 15, f 17] = true := h 16 (by decide)
  have h17 : guarded (f 17) [f 14, f 15, f 16] = true := h 17 (by decide)
  let x := blockAt f 0
  let y := blockAt f 6
  let z := blockAt f 12
  have ix : internal x = true := fourGuards h1 h2 h4 h5
  have iy : internal y = true := fourGuards h7 h8 h10 h11
  have iz : internal z = true := fourGuards h13 h14 h16 h17
  have lx : debt x.a x.b x.c ≤ credit z.d := terminalTable _ _ _ _ (Or.inl h0)
  have rx : debt x.d x.e x.f ≤ credit y.a := terminalTable _ _ _ _ (Or.inl h3)
  have ly : debt y.a y.b y.c ≤ credit x.d := terminalTable _ _ _ _ (Or.inr h6)
  have ry : debt y.d y.e y.f ≤ credit z.a := terminalTable _ _ _ _ (Or.inl h9)
  have lz : debt z.a z.b z.c ≤ credit y.d := terminalTable _ _ _ _ (Or.inr h12)
  have rz : debt z.d z.e z.f ≤ credit x.a := terminalTable _ _ _ _ (Or.inr h15)
  have net : 0 ≤ balance x + balance y + balance z := by unfold balance; omega
  obtain ⟨bx, ex⟩ := blockBound x ix
  obtain ⟨by', ey⟩ := blockBound y iy
  obtain ⟨bz, ez⟩ := blockBound z iz
  have sum : weight graph f = cost x + cost y + cost z := by
    simp only [weight, graph, vertices,
      show List.range 18 = [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17] from rfl,
      List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, x, y, z, blockAt, cost,
      Nat.reduceAdd, Int.add_assoc, Int.add_zero]
  rw [sum]
  by_cases small : 16 ≤ cost x + cost y + cost z
  · exact small
  exfalso
  have hx := ex (by omega)
  have hy := ey (by omega)
  have hz := ez (by omega)
  rcases hx with hx|hx <;> rcases hy with hy|hy <;> rcases hz with hz|hz <;> omega

private theorem upper (s : BitVec 18) :
    independent graph s = true → cardBV s ≤ (6 : BitVec 19) := by
  simp only [independent, graph, List.all_cons, List.all_nil, Bool.and_true]
  rw [cardBV, show List.range 18 = [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17] from rfl]
  simp only [List.map_cons, List.map_nil, tally]
  bv_decide

def optimal (u : Nat) : Label :=
  if [0,3,6,9].contains u then 3 else if [13,17].contains u then 2 else 0

theorem attained : Valid graph optimal ∧ weight graph optimal = 16 ∧
    independent graph 141474 = true ∧ card (141474 : BitVec 18) = 6 := by
  refine ⟨?_, ?_⟩
  · intro v hv
    change v < 18 at hv
    have check : ∀ i : Fin 18, guarded (optimal i.val) ((graph.neighbors i.val).map optimal) = true := by native_decide
    exact check ⟨v,hv⟩
  · native_decide

theorem sourceHypotheses : hypotheses graph := by unfold hypotheses; native_decide

end PrismRing

open PrismRing

theorem counterexample : hypotheses graph ∧ ¬ proposed graph := by
  refine ⟨sourceHypotheses, ?_⟩
  intro bound
  obtain ⟨f, s, hf, hs, inequality⟩ := bound sourceHypotheses
  have enough := lower f hf
  have small : Hunt.Graph.card s ≤ 6 := upper s hs
  omega
