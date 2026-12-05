import Hunt.ResolvingPartition

open Hunt.ResolvingPartition

namespace F3

abbrev Label := Char × Nat
def row (c : Char) (n : Nat) := (List.range n).map fun i => (c, i+1)

/-- Row labels and edge rules of Figure 3 in Mehreen, Farooq and Akhter. -/
def lastIndex (n : Nat) := 4*n-11
def vertices (n : Nat) : List Label :=
  row 'a' 6 ++ row 'b' (lastIndex n) ++ row 'c' (lastIndex n) ++
  row 'x' (lastIndex n) ++ row 'y' (lastIndex n) ++ row 'z' 6

def directed (n : Nat) (u v : Label) : Bool := Id.run do
  let L := lastIndex n
  let (s,i) := u
  let (t,j) := v
  let paths := ['b','c','x','y'].contains s && s == t && j == i+1
  let ribs := i == j && ((i%2 == 1 && ((s == 'x' && t == 'b') || (s == 'y' && t == 'c'))) ||
    (i%2 == 0 && s == 'b' && t == 'c'))
  let folds := (s == 'x' || s == 'y') && s == t && i%2 == 0 && i < j && i+j == L+1
  let hexagon := s == 'a' && t == 'a' && j == i%6+1
  let caps := [ (('a',1),('x',1)), (('a',2),('x',L)), (('a',3),('z',4)),
    (('a',4),('y',L)), (('a',5),('y',1)), (('a',6),('z',1)),
    (('z',1),('z',2)), (('z',2),('z',3)), (('z',3),('z',1)),
    (('z',4),('z',5)), (('z',5),('z',6)), (('z',6),('z',4)),
    (('z',2),('b',1)), (('z',3),('c',1)), (('z',5),('b',L)), (('z',6),('c',L)) ]
  return paths || ribs || folds || hexagon || caps.contains (u,v)

abbrev V (n : Nat) := Fin (vertices n).length
def edge (n : Nat) (u v : V n) :=
  directed n ((vertices n).get u) ((vertices n).get v) ||
  directed n ((vertices n).get v) ((vertices n).get u)

/-- Decimal digits record the distances to parts zero, one and two, in row order. -/
def digits : Array Nat := #[
  104, 14, 23, 12, 102, 203,
  303, 402, 301, 310, 220, 130, 31, 42, 33,
  302, 401, 410, 420, 330, 240, 140, 41, 32,
  204, 103, 202, 101, 110, 11, 22, 13, 24,
  201, 210, 320, 430, 440, 340, 230, 120, 21,
  304, 404, 403, 34, 44, 43]
def value (v : V 5) (c : Fin 3) : Nat :=
  let w := digits[v.val]!
  match c with
  | 0 => w / 100
  | 1 => w / 10 % 10
  | 2 => w % 10
def part (v : V 5) : Fin 3 := if value v 0 = 0 then 0 else if value v 1 = 0 then 1 else 2

theorem witness : Resolves (edge 5) part := by
  apply certificate value
  · native_decide
  · native_decide
  · native_decide
  · native_decide
  · native_decide

/-- Dimension four requires absence of a three-part resolving partition. -/
def requiresFour := ∀ n, 5 ≤ n → ¬ ∃ c : V n → Fin 3, Resolves (edge n) c

end F3

open F3

theorem counterexample : 5 ≤ 5 ∧ (vertices 5).length = 48 ∧ (vertices 5).Nodup ∧
    (∀ u : V 5, edge 5 u u = false ∧ ((List.finRange (vertices 5).length).filter (edge 5 u)).length = 3) ∧
    Resolves (edge 5) part ∧ ¬ requiresFour := by
  exact ⟨by decide, by native_decide, by native_decide, by native_decide, witness,
    fun h => h 5 (by decide) ⟨part,witness⟩⟩
