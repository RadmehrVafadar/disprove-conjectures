import Hunt.Graph

set_option maxRecDepth 100000
set_option maxHeartbeats 8000000

namespace RainbowMatching
open Hunt Hunt.Graph

/-- A color occurrence is bit v or bit (order+v). For each vertex and color,
    the corresponding clause is met when the vertex is colored itself or
    some neighbor carries that color. A double label costs two occurrences. -/
def rainbowClauses (g : Graph) : List (BitVec (g.order + g.order)) :=
  g.vertices.flatMap fun v => [0,1].map (fun k =>
    mask _ (v :: (g.order + v) :: (g.neighbors v).map (fun w => k*g.order+w)))

def rainbow (g : Graph) (s : BitVec (g.order + g.order)) :=
  (rainbowClauses g).all fun c => s &&& c != 0

def singleton (g : Graph) (s : BitVec (g.order + g.order)) :=
  g.vertices.all fun v => !(s.getLsbD v && s.getLsbD (g.order+v))

/-- A feasible labeling no larger than a matching expresses the inequality
    between the minimum labeling weight and maximum matching cardinality. -/
def proposed (g : Graph) (oneColor : Bool) : Prop :=
  g.cubicPlanar → ∃ (s : BitVec (g.order+g.order)) (m : BitVec g.edges.length),
    rainbow g s = true ∧ (oneColor = true → singleton g s = true) ∧
    g.matching m = true ∧ card s ≤ card m

def graph : Graph := ⟨20, [(0,5), (0,12), (0,19), (1,3), (1,4), (1,5), (2,3), (2,4), (2,5), (3,4), (6,7), (6,8), (6,12),
    (7,8), (7,10), (8,11), (9,10), (9,11), (9,12), (10,11), (13,14), (13,15), (13,19), (14,15),
    (14,17), (15,18), (16,17), (16,18), (16,19), (17,18)]⟩

def rotation : List (List Nat) := [[5, 12, 19], [5, 3, 4], [3, 5, 4], [1, 2, 4], [2, 1, 3], [0, 1, 2], [12, 7, 8], [6, 10, 8], [7,
    11, 6], [10, 12, 11], [11, 7, 9], [8, 10, 9], [0, 6, 9], [19, 14, 15], [13, 17, 15], [14, 18, 13],
    [17, 19, 18], [18, 14, 16], [15, 17, 16], [0, 13, 16]]

theorem hypotheses : graph.cubicPlanar := by
  refine ⟨?_, ?_, ?_, Or.inr ⟨graph, rotation, rfl, ?_, ?_, ?_, ?_⟩⟩ <;> native_decide

private theorem matchingUpper (s : BitVec 30) :
    graph.matching s = true → cardBV s ≤ (9 : BitVec 31) := by
  let clauses : List (BitVec 30) := [0x3, 0x5, 0x21, 0x101, 0x6, 0x1002, 0x40002, 0x400004, 0x10000004, 0x18, 0x28, 0x48, 0x208, 0x30,
    0x90, 0x210, 0x120, 0xc0, 0x140, 0x240, 0x180, 0x280, 0xc00, 0x1400, 0x2400, 0x4400, 0x1800,
    0x2800, 0x8800, 0x41000, 0x6000, 0xa000, 0x14000, 0x84000, 0x28000, 0x88000, 0x30000, 0x50000,
    0x90000, 0x60000, 0xa0000, 0x300000, 0x500000, 0x900000, 0x1100000, 0x600000, 0xa00000, 0x2200000,
    0x10400000, 0x1800000, 0x2800000, 0x5000000, 0x21000000, 0xa000000, 0x22000000, 0xc000000,
    0x14000000, 0x24000000, 0x18000000, 0x28000000]
  have cert : graph.conflicts = clauses := by native_decide
  rw [matching, cert]
  change clauses.all (fun c : BitVec 30 => s &&& c != c) = true → _
  rw [cardBV,
    show List.range 30 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26,
    27, 28, 29] from rfl]
  simp only [clauses, List.all_cons, List.all_nil, List.map_cons, List.map_nil, tally,
    Bool.and_true]
  bv_decide

private theorem rainbowLower (s : BitVec 40) :
    rainbow graph s = true → (10 : BitVec 41) ≤ cardBV s := by
  let clauses : List (BitVec 40) := [0x181021, 0x8102100001, 0x20003a, 0x3a00002, 0x40003c, 0x3c00004, 0x80001e, 0x1e00008, 0x100001e,
    0x1e00010, 0x2000027, 0x2700020, 0x40011c0, 0x11c000040, 0x80005c0, 0x5c000080, 0x100009c0,
    0x9c000100, 0x20001e00, 0x1e0000200, 0x40000e80, 0xe8000400, 0x80000f00, 0xf0000800, 0x100001241,
    0x124101000, 0x20008e000, 0x8e00002000, 0x40002e000, 0x2e00004000, 0x80004e000, 0x4e00008000,
    0x10000f0000, 0xf000010000, 0x2000074000, 0x7400020000, 0x4000078000, 0x7800040000, 0x8000092001,
    0x9200180000]
  have cert : rainbowClauses graph = clauses := by native_decide
  rw [rainbow, cert]
  change clauses.all (fun c : BitVec 40 => s &&& c != 0) = true → _
  rw [cardBV,
    show List.range 40 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26,
    27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39] from rfl]
  simp only [clauses, List.all_cons, List.all_nil, List.map_cons, List.map_nil, tally,
    Bool.and_true]
  bv_decide

theorem attained :
    ∃ (s : BitVec 40) (m : BitVec 30), rainbow graph s = true ∧ singleton graph s = true ∧
      card s = 10 ∧ graph.matching m = true ∧ card m = 9 := by
  refine ⟨0x8684241084, 0x610d0a4, ?_⟩
  native_decide

theorem refutation (oneColor : Bool) : ¬ proposed graph oneColor := by
  intro h
  obtain ⟨s, m, hcolor, _, hmatch, hle⟩ := h hypotheses
  have lower : 10 ≤ card s := rainbowLower s hcolor
  have upper : card m ≤ 9 := matchingUpper m hmatch
  omega

end RainbowMatching

theorem counterexample : RainbowMatching.graph.cubicPlanar ∧
    ¬ RainbowMatching.proposed RainbowMatching.graph true ∧
    ¬ RainbowMatching.proposed RainbowMatching.graph false :=
  ⟨RainbowMatching.hypotheses, RainbowMatching.refutation true, RainbowMatching.refutation false⟩
