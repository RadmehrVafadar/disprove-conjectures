import Hunt.Graph

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

namespace Cubic751f4064
open Hunt Hunt.Graph

def graph : Graph := ⟨18, [(0,1), (0,6), (0,7), (1,8), (1,9), (2,3), (2,10),
    (2,11), (3,12), (3,13), (4,5), (4,14), (4,15), (5,16),
    (5,17), (6,9), (6,15), (7,9), (7,15), (8,12), (8,13),
    (10,11), (10,12), (11,13), (14,16), (14,17), (16,17)]⟩

def rotation : List (List Nat) := [[1,7,6], [0,9,8], [3,11,10], [12,13,2], [15,5,14], [4,16,17],
    [9,0,15], [15,0,9], [1,12,13], [1,6,7], [2,11,12], [10,2,13],
    [8,3,10], [11,3,8], [16,4,17], [6,7,4], [5,14,17], [14,5,16]]

theorem hypotheses : graph.cubicPlanar := by
  refine ⟨?_, ?_, ?_, Or.inr ⟨graph, rotation, rfl, ?_, ?_, ?_, ?_⟩⟩ <;> native_decide

private theorem matchingLower (m : BitVec 27) :
    graph.maximalMatching m = true → (7 : BitVec 28) ≤ cardBV m := by
  let masks1 : List (BitVec 27) :=
    [0x3, 0x5, 0x9, 0x11, 0x6, 0x8002, 0x10002,
    0x20004, 0x40004, 0x18, 0x80008, 0x100008, 0x8010, 0x20010,
    0x60, 0xa0, 0x120, 0x220, 0xc0, 0x200040, 0x400040,
    0x200080, 0x800080, 0x300, 0x80100, 0x400100, 0x100200, 0x800200,
    0xc00, 0x1400, 0x2400, 0x4400, 0x1800, 0x1000800, 0x2000800,
    0x11000, 0x41000, 0x6000, 0x1002000, 0x4002000, 0x2004000, 0x4004000,
    0x18000, 0x28000, 0x50000, 0x60000, 0x180000, 0x480000, 0x900000,
    0x600000, 0xa00000, 0x3000000, 0x5000000, 0x6000000]
  have conflicts' : graph.conflicts = masks1 := by native_decide
  let masks2 : List (BitVec 27) :=
    [0x1f, 0x18007, 0x60007, 0x180019, 0x28019, 0x3e0, 0x6000e0,
    0xa000e0, 0x480320, 0x900320, 0x7c00, 0x3001c00, 0x51c00, 0x5006400,
    0x6006400, 0x38012, 0x59002, 0x68014, 0x71004, 0x580108, 0x980208,
    0xe000c0, 0x680140, 0xb00280, 0x7002800, 0x7004800, 0x7006000]
  have stars : graph.edgeStars = masks2 := by native_decide
  rw [maximalMatching, matching, conflicts', stars]
  change ((masks1.all (fun c : BitVec 27 => m &&& c != c)) && (masks2.all (fun c : BitVec 27 => m &&& c != (0 : BitVec 27)))) = true → _
  rw [cardBV,
    show List.range 27 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13,
    14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26] from rfl]
  simp only [masks1, masks2, List.all_cons, List.all_nil, List.map_cons, List.map_nil, tally,
    Bool.and_true]
  bv_decide

theorem refutation : ¬ proposed751f4064 graph := by
  intro proposed
  have cover : graph.totalDom 63 = true := by native_decide
  obtain ⟨m, maximal, bound⟩ := proposed hypotheses 63 cover
  have low : 7 ≤ card m := matchingLower m maximal
  have six : card (63 : BitVec graph.order) = 6 := by native_decide
  omega

end Cubic751f4064

theorem counterexample : Cubic751f4064.graph.cubicPlanar ∧
    ¬ Hunt.Graph.proposed751f4064 Cubic751f4064.graph :=
  ⟨Cubic751f4064.hypotheses, Cubic751f4064.refutation⟩
