import Std

namespace Pan

abbrev Entries := Nat → Nat → Int
abbrev Row := List (Nat × Int)

def allowed : List (Int × Int × Int) :=
  [(0,0,0), (0,1,0), (0,0,1), (1,0,0), (1,0,1), (-1,0,0), (-1,1,0)]

def Admissible (p c : Nat) (e p₁ p₂ : Entries) : Prop :=
  0 < p ∧ 0 < c ∧ ∀ i : Fin p, ∀ j : Fin c, (e i j, p₁ i j, p₂ i j) ∈ allowed

/-- Entries of the repeated block matrix, in the source's zero-based row and column order. -/
def entry (p c : Nat) (e p₁ p₂ : Entries) (i j : Nat) : Int :=
  let h := 3*p+1
  let w := p+c
  let r := i % h
  let k := j % w
  let id := if r % p = k then (1 : Int) else 0
  if j / w = i / h then
    if r < p then (if k < p then -id else -(e r (k-p)))
    else if r < 2*p then (if k < p then -id else p₁ (r-p) (k-p))
    else if r < 3*p then (if k < p then id else p₂ (r-2*p) (k-p))
    else if k < p then 0 else 1
  else if j / w = i / h + 1 ∧ r < p ∧ r = k then 1 else 0

def sparseRow (width : Nat) (a : Nat → Int) : Row :=
  (List.range width).filterMap fun j => if a j = 0 then none else some (j, a j)

def sideRow (p i : Nat) : Bool :=
  let r := i % (3*p+1)
  decide (p ≤ r ∧ r < 3*p)

/-- Order the two side constraints per state first. Every row still occurs once. -/
def rowOrder (p t : Nat) : List Nat :=
  let rows := List.range (t*(3*p+1))
  rows.filter (sideRow p) ++ rows.filter (fun i => !(sideRow p i))

theorem rowOrder_perm (p t : Nat) : (rowOrder p t).Perm (List.range (t*(3*p+1))) :=
  List.filter_append_perm _ _

def matrix (p c : Nat) (e p₁ p₂ : Entries) (t : Nat) : List Row :=
  (rowOrder p t).map fun i => sparseRow (t*(p+c)) (entry p c e p₁ p₂ i)

/-- Laplace expansion along the first row. Only its nonzero entries are stored.
    The parity of the column position gives the cofactor sign. -/
def det : List Row → List Nat → Int
  | [], cs => if cs.isEmpty then 1 else 0
  | r :: rs, cs =>
    (r.map fun (j,a) =>
      if j ∈ cs then
        (if cs.idxOf j % 2 = 0 then a else -a) * det rs (cs.erase j)
      else 0).sum

def TotallyUnimodular (m : List Row) (width : Nat) : Prop :=
  ∀ rs, rs.Sublist m → ∀ cs, cs.Sublist (List.range width) →
    rs.length = cs.length → (det rs cs).natAbs ≤ 1

private def bounded (m : List Row) (columns : List Nat) : Prop :=
  ∀ rs, rs.Sublist m → ∀ cs, cs.Sublist columns → (det rs cs).natAbs ≤ 1

private def subsets {α : Type} : List α → List (List α)
  | [] => [[]]
  | x :: xs => let ss := subsets xs; ss ++ ss.map (x :: ·)

private theorem mem_subsets {α : Type} {rs m : List α} (h : rs.Sublist m) :
    rs ∈ subsets m := by
  induction m generalizing rs with
  | nil => cases h; simp [subsets]
  | cons a m ih =>
    rcases List.sublist_cons_iff.mp h with skip | ⟨tail,heq,keep⟩
    · exact List.mem_append_left _ (ih skip)
    · subst rs
      exact List.mem_append_right _ (List.mem_map.mpr ⟨tail, ih keep, rfl⟩)

private def check (m : List Row) (columns : List Nat) : Bool :=
  (subsets m).all fun rs => (subsets columns).all fun cs => decide ((det rs cs).natAbs ≤ 1)

private theorem check_sound {m columns} (ok : check m columns = true) : bounded m columns := by
  intro rs hrs cs hcs
  exact of_decide_eq_true (List.all_eq_true.mp
    (List.all_eq_true.mp ok rs (mem_subsets hrs)) cs (mem_subsets hcs))

private def unitRow (u : Nat × Bool) : Row := [(u.1, if u.2 then 1 else -1)]

private theorem addUnits (units : List (Nat × Bool)) {m columns} (ok : bounded m columns) :
    bounded (units.map unitRow ++ m) columns := by
  induction units with
  | nil => exact ok
  | cons u us ih =>
    intro rs hrs cs hcs
    rcases List.sublist_cons_iff.mp hrs with hs | ⟨tail,rfl,hs⟩
    · exact ih _ hs _ hcs
    · have smaller := ih _ hs _ (List.erase_sublist (a := u.1) |>.trans hcs)
      by_cases hj : u.1 ∈ cs
      · cases hv : u.2 <;> by_cases hp : cs.idxOf u.1 % 2 = 0 <;>
          simpa [det, unitRow, hj, hv, hp] using smaller
      · simp [det, unitRow, hj]

def E : Entries
  | 0, 1 => 1
  | 1, 1 => -1
  | 2, 0 => 1
  | _, _ => 0

def Z : Entries := fun _ _ => 0

private def units : List (Nat × Bool) :=
  [(0,false),(1,false),(2,false),(0,true),(1,true),(2,true),
   (5,false),(6,false),(7,false),(5,true),(6,true),(7,true)]

private def core : List Row :=
  [0,1,2,9,10,11,12,19].map fun i => sparseRow 10 (entry 3 2 E Z Z i)

theorem twoBlocks : TotallyUnimodular (matrix 3 2 E Z Z 2) 10 := by
  have coreOK : check core (List.range 10) = true := by native_decide
  have split : matrix 3 2 E Z Z 2 = units.map unitRow ++ core := by decide
  rw [split]
  intro rs hrs cs hcs _
  exact addUnits units (check_sound coreOK) rs hrs cs hcs

private def minorRows : List Row :=
  [1,2,9,10,11,12,20,22,29].map fun i => sparseRow 15 (entry 3 2 E Z Z i)

private def minorCols := [3,4,6,7,9,10,12,13,14]

theorem threeBlocks : ¬ TotallyUnimodular (matrix 3 2 E Z Z 3) 15 := by
  intro h
  have bound := h minorRows (by decide) minorCols (by decide) (by decide)
  have value : det minorRows minorCols = -2 := by decide
  rw [value] at bound
  exact absurd bound (by decide)

def Conjecture : Prop :=
  ∀ p c e p₁ p₂, Admissible p c e p₁ p₂ →
    TotallyUnimodular (matrix p c e p₁ p₂ 2) (2*(p+c)) →
    ∀ t, 0 < t → TotallyUnimodular (matrix p c e p₁ p₂ t) (t*(p+c))

end Pan

open Pan

theorem counterexample :
    Admissible 3 2 E Z Z ∧ TotallyUnimodular (matrix 3 2 E Z Z 2) 10 ∧
    ¬ TotallyUnimodular (matrix 3 2 E Z Z 3) 15 ∧ ¬ Conjecture := by
  have good : Admissible 3 2 E Z Z := by unfold Admissible; decide
  exact ⟨good, twoBlocks, threeBlocks, fun h => threeBlocks (h _ _ _ _ _ good twoBlocks 3 (by decide))⟩
