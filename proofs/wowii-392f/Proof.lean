import Hunt.Graph

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

namespace WOW392f
open Hunt Hunt.Graph

/-- Edge list of the finite witness; endpoints are numbered from zero. -/
def graph : Graph := ⟨31, [(0,2), (0,11), (0,20), (0,29), (1,3), (1,11),
    (1,20), (1,29), (4,8), (4,9), (4,10), (5,7),
    (5,8), (5,9), (6,7), (6,8), (6,9), (7,12),
    (10,11), (11,12), (13,17), (13,18), (13,19), (14,16),
    (14,17), (14,18), (15,16), (15,17), (15,18), (16,21),
    (19,20), (20,21), (22,26), (22,27), (22,28), (23,25),
    (23,26), (23,27), (24,25), (24,26), (24,27), (25,30),
    (28,29), (29,30)]⟩

private theorem dominationBound (s : BitVec 31) : graph.twoDom s = true →
    (17 : BitVec 32) ≤ cardBV s := by
  let masks1 : List (BitVec 31) :=
    [0x20100805, 0x20100801, 0x20100005, 0x20000805, 0x100805, 0x2010080a,
    0x20100802, 0x2010000a, 0x2000080a, 0x10080a, 0x5, 0x4,
    0xa, 0x8, 0x710, 0x610, 0x510, 0x310,
    0x3a0, 0x320, 0x2a0, 0x1a0, 0x3c0, 0x340,
    0x2c0, 0x1c0, 0x10e0, 0x10c0, 0x10a0, 0xe0,
    0x170, 0x160, 0x150, 0x130, 0x270, 0x260,
    0x250, 0x230, 0xc10, 0xc00, 0x410, 0x1c03,
    0x1c02, 0x1c01, 0x1803, 0xc03, 0x1880, 0x1800,
    0x1080, 0xe2000, 0xc2000, 0xa2000, 0x62000, 0x74000,
    0x64000, 0x54000, 0x34000, 0x78000, 0x68000, 0x58000,
    0x38000, 0x21c000, 0x218000, 0x214000, 0x1c000, 0x2e000,
    0x2c000, 0x2a000, 0x26000, 0x4e000, 0x4c000, 0x4a000,
    0x46000, 0x182000, 0x180000, 0x82000, 0x380003, 0x380002,
    0x380001, 0x300003, 0x180003, 0x310000, 0x300000, 0x210000,
    0x1c400000, 0x18400000, 0x14400000, 0xc400000, 0xe800000, 0xc800000,
    0xa800000, 0x6800000, 0xf000000, 0xd000000, 0xb000000, 0x7000000,
    0x43800000, 0x43000000, 0x42800000, 0x3800000, 0x5c00000, 0x5800000,
    0x5400000, 0x4c00000, 0x9c00000, 0x9800000, 0x9400000, 0x8c00000,
    0x30400000, 0x30000000, 0x10400000, 0x70000003, 0x70000002, 0x70000001,
    0x60000003, 0x30000003, 0x62000000, 0x60000000, 0x42000000]
  have clauses : graph.dominationClauses = masks1 := by native_decide
  rw [twoDom, clauses]
  change (masks1.all (fun c : BitVec 31 => s &&& c != (0 : BitVec 31))) = true → _
  rw [cardBV, show List.range 31 =
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14,
    15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
    30] from rfl]
  simp only [masks1, List.all_cons, List.all_nil, List.map_cons, List.map_nil, tally,
    Bool.and_true]
  bv_decide

private theorem matchingBound (s : BitVec 44) : graph.matching s = true →
    cardBV s ≤ (14 : BitVec 45) := by
  let masks1 : List (BitVec 44) :=
    [0x3, 0x5, 0x9, 0x6, 0xa, 0x22,
    0x40002, 0x80002, 0xc, 0x44, 0x40000004, 0x80000004,
    0x88, 0x40000000008, 0x80000000008, 0x30, 0x50, 0x90,
    0x60, 0xa0, 0x40020, 0x80020, 0xc0, 0x40000040,
    0x80000040, 0x40000000080, 0x80000000080, 0x300, 0x500, 0x1100,
    0x8100, 0x600, 0x2200, 0x10200, 0x40400, 0x1800,
    0x2800, 0x4800, 0x20800, 0x3000, 0x9000, 0x12000,
    0xc000, 0x14000, 0x24000, 0x18000, 0xa0000, 0xc0000,
    0x300000, 0x500000, 0x1100000, 0x8100000, 0x600000, 0x2200000,
    0x10200000, 0x40400000, 0x1800000, 0x2800000, 0x4800000, 0x20800000,
    0x3000000, 0x9000000, 0x12000000, 0xc000000, 0x14000000, 0x24000000,
    0x18000000, 0xa0000000, 0xc0000000, 0x300000000, 0x500000000, 0x1100000000,
    0x8100000000, 0x600000000, 0x2200000000, 0x10200000000, 0x40400000000, 0x1800000000,
    0x2800000000, 0x4800000000, 0x20800000000, 0x3000000000, 0x9000000000, 0x12000000000,
    0xc000000000, 0x14000000000, 0x24000000000, 0x18000000000, 0xa0000000000, 0xc0000000000]
  have clauses : graph.conflicts = masks1 := by native_decide
  rw [matching, clauses]
  change (masks1.all (fun c : BitVec 44 => s &&& c != c)) = true → _
  rw [cardBV, show List.range 44 =
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14,
    15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
    30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43] from rfl]
  simp only [masks1, List.all_cons, List.all_nil, List.map_cons, List.map_nil, tally,
    Bool.and_true]
  bv_decide

theorem hypotheses : graph.simple = true ∧ graph.connected = true ∧ 2 < graph.order := by
  native_decide

theorem refutation : ¬ proposed392f graph := by
  intro h
  obtain ⟨d, m, t, hd, hm, _, claimed⟩ := h hypotheses
  have lo : 17 ≤ card d := dominationBound d hd
  have hi : card m ≤ 14 := matchingBound m hm
  have correction : graph.private392 = 2 := by native_decide
  have empty : card t = 0 := by
    change card (n := 0) t = 0
    rfl
  omega

end WOW392f

theorem counterexample : WOW392f.graph.simple = true ∧ WOW392f.graph.connected = true ∧
    2 < WOW392f.graph.order ∧ ¬ Hunt.Graph.proposed392f WOW392f.graph :=
  ⟨WOW392f.hypotheses.1, WOW392f.hypotheses.2.1, WOW392f.hypotheses.2.2, WOW392f.refutation⟩
