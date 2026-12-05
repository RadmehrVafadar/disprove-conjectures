import Std.Tactic

set_option maxRecDepth 20000
set_option maxHeartbeats 2000000

namespace Trihex
inductive Kind | hex | up | down deriving DecidableEq, Repr
structure Cell where
  kind : Kind
  x : Int
  y : Int
  deriving DecidableEq, Repr

/-- Hexagonal tiles are triangular-lattice vertices. Triangular tiles are its faces. -/
def neighbors : Cell → List Cell
  | ⟨.hex,x,y⟩ => [⟨.up,x,y⟩, ⟨.up,x-1,y⟩, ⟨.up,x,y-1⟩,
                     ⟨.down,x-1,y-1⟩, ⟨.down,x-1,y⟩, ⟨.down,x,y-1⟩]
  | ⟨.up,x,y⟩ => [⟨.hex,x,y⟩, ⟨.hex,x+1,y⟩, ⟨.hex,x,y+1⟩]
  | ⟨.down,x,y⟩ => [⟨.hex,x+1,y+1⟩, ⟨.hex,x+1,y⟩, ⟨.hex,x,y+1⟩]

inductive Reach (ok : Cell → Bool) (root : Cell) : Cell → Prop
  | start : ok root = true → Reach ok root root
  | step {u v} : Reach ok root u → v ∈ neighbors u → ok v = true → Reach ok root v

def Connected (ok : Cell → Bool) : Prop :=
  ∃ root, ok root = true ∧ ∀ v, ok v = true → Reach ok root v

def free (h s : List Cell) (v : Cell) : Bool := !h.contains v && !s.contains v

def enclosing (h s : List Cell) : Prop :=
  h.Nodup ∧ s.Nodup ∧ Connected h.contains ∧ Connected s.contains ∧
  (∀ v ∈ h, v ∉ s) ∧ (∀ v ∈ h, ∀ w ∈ neighbors v, w ∈ h ∨ w ∈ s) ∧
  Connected (free h s)

/-- The claimed maximum implies this upper bound for every admissible shell. -/
def formula : Prop := ∀ h s, enclosing h s →
  (s.length = 5 ∨ s.length = 11 ∨ (15 ≤ s.length ∧ s.length % 2 = 1)) →
  h.length ≤ (s.length*s.length+6)/18

def hole : List Cell := [⟨.hex,-1,0⟩, ⟨.hex,-1,1⟩, ⟨.hex,0,-1⟩, ⟨.hex,0,0⟩, ⟨.hex,0,1⟩, ⟨.hex,1,-1⟩, ⟨.hex,1,0⟩, ⟨.up,-2,0⟩, ⟨.up,-2,1⟩, ⟨.up,-1,-1⟩, ⟨.up,-1,0⟩, ⟨.up,-1,1⟩, ⟨.up,0,-2⟩, ⟨.up,0,-1⟩, ⟨.up,0,0⟩, ⟨.up,0,1⟩, ⟨.up,1,-2⟩, ⟨.up,1,-1⟩, ⟨.up,1,0⟩, ⟨.down,-2,-1⟩, ⟨.down,-2,0⟩, ⟨.down,-2,1⟩, ⟨.down,-1,-2⟩, ⟨.down,-1,-1⟩, ⟨.down,-1,0⟩, ⟨.down,-1,1⟩, ⟨.down,0,-2⟩, ⟨.down,0,-1⟩, ⟨.down,0,0⟩, ⟨.down,1,-2⟩, ⟨.down,1,-1⟩]
def shell : List Cell := [⟨.hex,-2,0⟩, ⟨.hex,-2,1⟩, ⟨.hex,-2,2⟩, ⟨.hex,-1,-1⟩, ⟨.hex,-1,2⟩, ⟨.hex,0,-2⟩, ⟨.hex,0,2⟩, ⟨.hex,1,-2⟩, ⟨.hex,1,1⟩, ⟨.hex,2,-2⟩, ⟨.hex,2,-1⟩, ⟨.hex,2,0⟩, ⟨.up,-2,-1⟩, ⟨.up,-2,2⟩, ⟨.up,-1,-2⟩, ⟨.up,-1,2⟩, ⟨.up,2,-2⟩, ⟨.up,2,-1⟩, ⟨.down,-3,0⟩, ⟨.down,-3,1⟩, ⟨.down,0,-3⟩, ⟨.down,0,1⟩, ⟨.down,1,-3⟩]

/-- The finite search records actual paths: the next cell is adjacent to a
    previously reached cell, and must lie in the indicated region. -/
def flood (domain : List Cell) (ok : Cell → Bool) (root : Cell) : Nat → List Cell
  | 0 => [root]
  | k+1 =>
    let prev := flood domain ok root k
    domain.filter fun v => ok v && (prev.contains v || prev.any (fun u => (neighbors u).contains v))

theorem floodSound {domain ok root} (hr : ok root = true) (k : Nat)
    {v : Cell} (hv : v ∈ flood domain ok root k) : Reach ok root v := by
  induction k generalizing v with
  | zero =>
    simp [flood] at hv
    subst v
    exact .start hr
  | succ k ih =>
    simp only [flood, List.mem_filter, Bool.and_eq_true, Bool.or_eq_true,
      List.contains_iff_mem, List.any_eq_true] at hv
    obtain ⟨_, okv, old | ⟨u, old, edge⟩⟩ := hv
    · exact ih old
    · exact .step (ih old) edge okv

private theorem finiteConnected (cells : List Cell) (root : Cell) (n : Nat)
    (hr : cells.contains root = true)
    (hc : cells.all (flood cells cells.contains root n).contains = true) :
    Connected cells.contains := by
  refine ⟨root, hr, fun v hv => floodSound (domain := cells) hr n ?_⟩
  exact List.contains_iff_mem.mp (List.all_eq_true.mp hc v (List.contains_iff_mem.mp hv))

def coords : List Int := [-4,-3,-2,-1,0,1,2,3,4]
def cellsOn (axis : List Int) : List Cell := [Kind.hex, .up, .down].flatMap (fun k =>
  axis.flatMap (fun x => axis.map (fun y => ⟨k,x,y⟩)))
def box : List Cell := cellsOn coords
def collar : List Cell := cellsOn ([-5] ++ coords ++ [5])
def root : Cell := ⟨.hex,4,4⟩
abbrev exterior := free hole shell
abbrev ExtPath := Reach exterior root

private theorem insideBox {k x y} (hx : -4 ≤ x ∧ x ≤ 4) (hy : -4 ≤ y ∧ y ≤ 4) :
    (⟨k,x,y⟩ : Cell) ∈ box := by
  have within {t : Int} (h : -4 ≤ t ∧ t ≤ 4) : t ∈ coords := by
    simp [coords]
    omega
  apply List.mem_flatMap.mpr
  refine ⟨k, ?_, List.mem_flatMap.mpr ⟨x, within hx, List.mem_map.mpr ⟨y, within hy, rfl⟩⟩⟩
  cases k <;> simp

private def reached := flood collar exterior root 45
private theorem covered : box.all (fun v => !exterior v || reached.contains v) = true := by
  native_decide

private theorem boxPath {v : Cell} (hv : v ∈ box) (ok : exterior v = true) : ExtPath v := by
  have hit := List.all_eq_true.mp covered v hv
  simp [ok] at hit
  exact floodSound (domain := collar) (by native_decide : exterior root = true) 45 hit

private theorem outerFree (k : Kind) (x y : Int)
    (h : x ≤ -4 ∨ 4 ≤ x ∨ y ≤ -4 ∨ 4 ≤ y) : exterior ⟨k,x,y⟩ = true := by
  have allInside : (hole ++ shell).all (fun v =>
    decide (-4 < v.x ∧ v.x < 4 ∧ -4 < v.y ∧ v.y < 4)) = true := by native_decide
  have outside : (⟨k,x,y⟩ : Cell) ∉ hole ++ shell := by
    intro hv
    have opp := of_decide_eq_true (List.all_eq_true.mp allInside _ hv)
    change -4 < x ∧ x < 4 ∧ -4 < y ∧ y < 4 at opp
    omega
  simpa [free, List.mem_append] using outside

private def beyond (x : Int) : Nat := (x-4).toNat + (-4-x).toNat

/-- Outside the finite box, move a lattice vertex one coordinate toward the box.
    The intervening up-face and the next vertex are in the empty collar or beyond. -/
private theorem hexPath (x y : Int) (ok : exterior ⟨.hex,x,y⟩ = true) :
    ExtPath ⟨.hex,x,y⟩ := by
  by_cases right : 4 < x
  · have prev := hexPath (x-1) y (outerFree _ _ _ (by omega))
    have middle : ExtPath ⟨.up,x-1,y⟩ :=
      .step prev (by simp [neighbors]) (outerFree _ _ _ (by omega))
    exact .step middle (by simp [neighbors]) ok
  by_cases left : x < -4
  · have prev := hexPath (x+1) y (outerFree _ _ _ (by omega))
    have middle : ExtPath ⟨.up,x,y⟩ :=
      .step prev (by simp [neighbors]) (outerFree _ _ _ (by omega))
    exact .step middle (by simp [neighbors]) ok
  by_cases top : 4 < y
  · have prev := hexPath x (y-1) (outerFree _ _ _ (by omega))
    have middle : ExtPath ⟨.up,x,y-1⟩ :=
      .step prev (by simp [neighbors]) (outerFree _ _ _ (by omega))
    exact .step middle (by simp [neighbors]) ok
  by_cases bottom : y < -4
  · have prev := hexPath x (y+1) (outerFree _ _ _ (by omega))
    have middle : ExtPath ⟨.up,x,y⟩ :=
      .step prev (by simp [neighbors]) (outerFree _ _ _ (by omega))
    exact .step middle (by simp [neighbors]) ok
  exact boxPath (insideBox (by omega) (by omega)) ok
termination_by beyond x + beyond y
decreasing_by all_goals unfold beyond; omega

private theorem exteriorConnected : Connected exterior := by
  refine ⟨root, by native_decide, ?_⟩
  rintro ⟨k,x,y⟩ ok
  by_cases within : (-4 ≤ x ∧ x ≤ 4) ∧ (-4 ≤ y ∧ y ≤ 4)
  · exact boxPath (insideBox within.1 within.2) ok
  cases k with
  | hex => exact hexPath x y ok
  | up =>
    exact .step (hexPath x y (outerFree _ _ _ (by omega))) (by simp [neighbors]) ok
  | down =>
    exact .step (hexPath (x+1) y (outerFree _ _ _ (by omega))) (by simp [neighbors]) ok

theorem witness : enclosing hole shell := by
  refine ⟨by native_decide, by native_decide, ?_, ?_, ?_, ?_, exteriorConnected⟩
  · exact finiteConnected hole ⟨.hex,0,0⟩ 20 (by native_decide) (by native_decide)
  · exact finiteConnected shell ⟨.hex,2,0⟩ 25 (by native_decide) (by native_decide)
  · have check : hole.all (fun v => !shell.contains v) = true := by native_decide
    intro v hv
    simpa using List.all_eq_true.mp check v hv
  · have check : hole.all (fun v => (neighbors v).all
      (fun w => hole.contains w || shell.contains w)) = true := by native_decide
    intro v hv w hw
    simpa using List.all_eq_true.mp (List.all_eq_true.mp check v hv) w hw

end Trihex

theorem counterexample : Trihex.enclosing Trihex.hole Trihex.shell ∧ ¬ Trihex.formula := by
  refine ⟨Trihex.witness, ?_⟩
  intro h
  have impossible := h Trihex.hole Trihex.shell Trihex.witness (by decide)
  exact (by decide : ¬(31 ≤ (23*23+6)/18)) impossible
