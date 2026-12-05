import Hunt.Graph

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

namespace AGF94acc505
open Hunt Hunt.Graph

def tree : Graph := ⟨34, [(0,1), (0,2), (0,3), (1,4), (1,5), (2,6), (2,7),
    (3,8), (3,9), (4,10), (4,11), (5,12), (5,13), (6,14),
    (6,15), (7,16), (7,17), (8,18), (8,19), (9,20), (9,21),
    (10,22), (11,23), (12,24), (13,25), (14,26), (15,27), (16,28),
    (17,29), (18,30), (19,31), (20,32), (21,33)]⟩

theorem hypotheses : tree.subcubicTree := by
  unfold subcubicTree
  native_decide

private theorem totalBound (s : BitVec 34) :
    tree.totalDom s = true → (19 : BitVec 35) ≤ cardBV s := by
  let masks1 : List (BitVec 34) :=
    [0xe, 0x31, 0xc1, 0x301, 0xc02, 0x3002,
    0xc004, 0x30004, 0xc0008, 0x300008, 0x400010, 0x800010,
    0x1000020, 0x2000020, 0x4000040, 0x8000040, 0x10000080, 0x20000080,
    0x40000100, 0x80000100, 0x100000200, 0x200000200, 0x400, 0x800,
    0x1000, 0x2000, 0x4000, 0x8000, 0x10000, 0x20000,
    0x40000, 0x80000, 0x100000, 0x200000]
  have clauses : tree.openClauses = masks1 := by native_decide
  rw [totalDom, clauses]
  change (masks1.all (fun c : BitVec 34 => s &&& c != (0 : BitVec 34))) = true → _
  rw [cardBV, show List.range 34 =
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14,
    15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
    30, 31, 32, 33] from rfl]
  simp only [masks1, List.all_cons, List.all_nil, List.map_cons, List.map_nil, tally,
    Bool.and_true]
  bv_decide

theorem refutation : ¬ proposed94acc505 tree := by
  intro claim
  have schedule : tree.burns [0,22,23,24,25] = true := by native_decide
  obtain ⟨d, hd, cost⟩ := claim hypotheses [0,22,23,24,25] schedule
  have low : 19 ≤ card d := totalBound d hd
  change card d + 8 ≤ 25 at cost
  omega

end AGF94acc505

theorem counterexample : AGF94acc505.tree.subcubicTree ∧
    ¬ Hunt.Graph.proposed94acc505 AGF94acc505.tree :=
  ⟨AGF94acc505.hypotheses, AGF94acc505.refutation⟩
