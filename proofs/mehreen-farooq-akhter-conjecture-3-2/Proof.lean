import Hunt.ResolvingPartition

open Hunt.ResolvingPartition

namespace F4

abbrev Label := Char × Nat
def row (c : Char) (n : Nat) := (List.range n).map fun i => (c, i+1)

/-- Row labels and edge rules of Figure 4 in Mehreen, Farooq and Akhter. -/
def vertices (n : Nat) : List Label :=
  row 'a' 8 ++ row 'b' (6*n-1) ++ row 'x' (6*n-1) ++
  row 'y' (6*n-3) ++ row 'z' (6*n-3)

def directed (n : Nat) (u v : Label) : Bool := Id.run do
  let L := 6*n-1
  let S := 6*n-3
  let (s,i) := u
  let (t,j) := v
  let paths := ['b','x','y','z'].contains s && s == t && j == i+1
  let outer := s == 'x' && t == 'b' && i == j && i%2 == 1
  let offsets := i%2 == 0 && i == j+1 && ((s == 'x' && t == 'y') || (s == 'b' && t == 'z'))
  let inner := s == 'y' && t == 'z' && i == j && i%2 == 0
  let caps := [ (('a',1),('x',1)), (('a',1),('b',1)), (('a',1),('a',2)),
    (('a',2),('a',3)), (('a',3),('a',4)), (('a',4),('a',2)),
    (('a',3),('y',1)), (('a',4),('z',1)),
    (('a',5),('x',L)), (('a',5),('b',L)), (('a',5),('a',6)),
    (('a',6),('a',7)), (('a',7),('a',8)), (('a',8),('a',6)),
    (('a',7),('y',S)), (('a',8),('z',S)) ]
  return paths || outer || offsets || inner || caps.contains (u,v)

abbrev V (n : Nat) := Fin (vertices n).length
def edge (n : Nat) (u v : V n) :=
  directed n ((vertices n).get u) ((vertices n).get v) ||
  directed n ((vertices n).get v) ((vertices n).get u)

/-- Decimal digits record the distances to parts zero, one and two, in row order. -/
def digits : Array Nat := #[
  501, 402, 401, 301, 61, 52, 41, 42,
  410, 320, 230, 140, 51,
  510, 420, 330, 240, 150,
  310, 220, 130,
  210, 120, 31]
def value (v : V 1) (c : Fin 3) : Nat :=
  let w := digits[v.val]!
  match c with
  | 0 => w / 100
  | 1 => w / 10 % 10
  | 2 => w % 10
def part (v : V 1) : Fin 3 := if value v 0 = 0 then 0 else if value v 1 = 0 then 1 else 2

theorem witness : Resolves (edge 1) part := by
  apply certificate value
  · native_decide
  · native_decide
  · native_decide
  · native_decide
  · native_decide

/-- Dimension four requires absence of a three-part resolving partition. -/
def requiresFour := ∀ n, 1 ≤ n → ¬ ∃ c : V n → Fin 3, Resolves (edge n) c

end F4

open F4

theorem counterexample : 1 ≤ 1 ∧ (vertices 1).length = 24 ∧ (vertices 1).Nodup ∧
    (∀ u : V 1, edge 1 u u = false ∧ ((List.finRange (vertices 1).length).filter (edge 1 u)).length = 3) ∧
    Resolves (edge 1) part ∧ ¬ requiresFour := by
  exact ⟨by decide, by native_decide, by native_decide, by native_decide, witness,
    fun h => h 1 (by decide) ⟨part,witness⟩⟩
