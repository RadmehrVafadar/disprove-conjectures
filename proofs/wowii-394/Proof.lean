import Hunt.Graph

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

namespace WOW394
open Hunt Hunt.Graph

/-- Edge list of the finite witness; endpoints are numbered from zero. -/
def graph : Graph := ⟨16, [(0,1), (0,5), (0,12), (2,6), (2,7), (2,8),
    (3,4), (3,5), (4,5), (3,6), (4,7), (5,8),
    (9,13), (9,14), (9,15), (10,11), (10,12), (11,12),
    (10,13), (11,14), (12,15)]⟩

private theorem dominationBound (s : BitVec 16) : graph.twoDom s = true →
    (9 : BitVec 17) ≤ cardBV s := by
  let masks1 : List (BitVec 16) :=
    [0x1023, 0x1021, 0x1003, 0x23, 0x3, 0x2,
    0x1c4, 0x184, 0x144, 0xc4, 0x78, 0x68,
    0x58, 0x38, 0xb8, 0xb0, 0x98, 0x38,
    0x139, 0x138, 0x131, 0x129, 0x39, 0x4c,
    0x48, 0x44, 0x94, 0x90, 0x84, 0x124,
    0x120, 0x104, 0xe200, 0xc200, 0xa200, 0x6200,
    0x3c00, 0x3400, 0x2c00, 0x1c00, 0x5c00, 0x5800,
    0x4c00, 0x1c00, 0x9c01, 0x9c00, 0x9801, 0x9401,
    0x1c01, 0x2600, 0x2400, 0x2200, 0x4a00, 0x4800,
    0x4200, 0x9200, 0x9000, 0x8200]
  have clauses : graph.dominationClauses = masks1 := by native_decide
  rw [twoDom, clauses]
  change (masks1.all (fun c : BitVec 16 => s &&& c != (0 : BitVec 16))) = true → _
  rw [cardBV, show List.range 16 =
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14,
    15] from rfl]
  simp only [masks1, List.all_cons, List.all_nil, List.map_cons, List.map_nil, tally,
    Bool.and_true]
  bv_decide

private theorem matchingBound (s : BitVec 21) : graph.matching s = true →
    cardBV s ≤ (7 : BitVec 22) := by
  let masks1 : List (BitVec 21) :=
    [0x3, 0x5, 0x6, 0x82, 0x102, 0x802,
    0x10004, 0x20004, 0x100004, 0x18, 0x28, 0x208,
    0x30, 0x410, 0x820, 0xc0, 0x140, 0x240,
    0x440, 0x180, 0x280, 0x880, 0x500, 0x900,
    0x3000, 0x5000, 0x41000, 0x6000, 0x82000, 0x104000,
    0x18000, 0x28000, 0x48000, 0x88000, 0x30000, 0x50000,
    0x110000, 0xa0000, 0x120000]
  have clauses : graph.conflicts = masks1 := by native_decide
  rw [matching, clauses]
  change (masks1.all (fun c : BitVec 21 => s &&& c != c)) = true → _
  rw [cardBV, show List.range 21 =
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14,
    15, 16, 17, 18, 19, 20] from rfl]
  simp only [masks1, List.all_cons, List.all_nil, List.map_cons, List.map_nil, tally,
    Bool.and_true]
  bv_decide

theorem hypotheses : graph.simple = true ∧ graph.connected = true ∧ 2 < graph.order := by
  native_decide

theorem refutation : ¬ proposed394 graph := by
  intro h
  obtain ⟨d, m, hd, hm, claimed⟩ := h hypotheses
  have lo : 9 ≤ card d := dominationBound d hd
  have hi : card m ≤ 7 := matchingBound m hm
  have correction : graph.correction394 = 1 := by native_decide
  omega

end WOW394

theorem counterexample : WOW394.graph.simple = true ∧ WOW394.graph.connected = true ∧
    2 < WOW394.graph.order ∧ ¬ Hunt.Graph.proposed394 WOW394.graph :=
  ⟨WOW394.hypotheses.1, WOW394.hypotheses.2.1, WOW394.hypotheses.2.2, WOW394.refutation⟩
