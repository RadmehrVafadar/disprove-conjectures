import Hunt.Graph

namespace Hunt.DoubleRoman

abbrev Label := Fin 4

/-- A zero needs a three or two twos, and a one needs at least one two or three. -/
def guarded (label : Label) (neighbors : List Label) : Bool :=
  decide (2 ≤ label.val) || neighbors.any (fun n => n.val == 3) ||
    (if label.val == 1 then neighbors.any (fun n => n.val == 2)
     else decide (2 ≤ neighbors.countP (fun n => n.val == 2)))

def Valid (g : Graph) (f : Nat → Label) : Prop :=
  ∀ v, v < g.order → guarded (f v) ((g.neighbors v).map f) = true

def weight (g : Graph) (f : Nat → Label) : Int :=
  (g.vertices.map (fun v => ((f v).val : Int))).sum

/-- The additional condition for an outer-independent double Roman labeling
    forbids adjacent zeros. Vertices labeled one may still be adjacent. -/
def outerGuarded (label : Label) (neighbors : List Label) : Bool :=
  guarded label neighbors && (label != 0 || neighbors.all (· != 0))

def OuterValid (g : Graph) (f : Nat → Label) : Prop :=
  ∀ v, v < g.order → outerGuarded (f v) ((g.neighbors v).map f) = true

end Hunt.DoubleRoman
