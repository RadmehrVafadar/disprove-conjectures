import Std
import Std.Tactic.BVDecide

namespace Hunt

/-- Vertices are numbered from zero to order minus one. Each undirected edge
    appears once with its smaller endpoint first. -/
structure Graph where
  order : Nat
  edges : List (Nat × Nat)
  deriving Repr, DecidableEq

namespace Graph

def vertices (g : Graph) : List Nat := List.range g.order

def simple (g : Graph) : Bool :=
  g.edges.all (fun (u,v) => decide (u < v ∧ v < g.order)) && g.edges.Nodup

def adj (g : Graph) (u v : Nat) : Bool :=
  g.edges.contains (min u v, max u v)

def neighbors (g : Graph) (u : Nat) : List Nat := g.vertices.filter (g.adj u)

def expand (g : Graph) (s : List Nat) : List Nat :=
  g.vertices.filter fun v => s.contains v || (g.neighbors v).any s.contains

def connected (g : Graph) : Bool :=
  let reached := g.vertices.foldl (fun s _ => g.expand s) [0]
  g.order > 0 && g.vertices.all reached.contains

def degree (g : Graph) (v : Nat) := (g.neighbors v).length

def neighborhood (g : Graph) (s : List Nat) : List Nat :=
  g.vertices.filter fun v => (g.neighbors v).any s.contains

def degreesTwo (g : Graph) := g.vertices.filter (fun v => g.degree v == 2)

def minimumVertices (g : Graph) (f : Nat → Nat) :=
  g.vertices.filter fun v => g.vertices.all (fun w => decide (f v ≤ f w))

def induced (g : Graph) (s : List Nat) : Graph :=
  {g with edges := g.edges.filter fun (u,v) => s.contains u && s.contains v}

def subsets {α : Type} : List α → List (List α)
  | [] => [[]]
  | x :: xs => let rest := subsets xs; rest ++ rest.map (x :: ·)

def localIndependence (g : Graph) (v : Nat) : Nat :=
  ((subsets (g.neighbors v)).filter fun s =>
    s.all (fun u => s.all (fun w => !g.adj u w))).foldl (fun k s => max k s.length) 0

def mask (n : Nat) (vertices : List Nat) : BitVec n :=
  vertices.foldl (fun m v => m ||| ((1 : BitVec n) <<< v)) 0

/-- For an unselected vertex v, its neighbors must still meet the set after
    deleting any single neighbor. The full neighborhood covers isolated v. -/
def dominationClauses (g : Graph) : List (BitVec g.order) :=
  g.vertices.flatMap fun v =>
    let ns := g.neighbors v
    (ns :: ns.map (fun u => ns.erase u)).map (fun xs => mask g.order (v :: xs))

def twoDom (g : Graph) (s : BitVec g.order) : Bool :=
  g.dominationClauses.all (fun c => s &&& c != 0)

def openClauses (g : Graph) : List (BitVec g.order) :=
  g.vertices.map (fun v => mask g.order (g.neighbors v))

def totalDom (g : Graph) (s : BitVec g.order) : Bool :=
  g.openClauses.all (fun c => s &&& c != 0)

def subcubicTree (g : Graph) : Prop :=
  g.simple = true ∧ g.connected = true ∧ 2 ≤ g.order ∧
  g.edges.length + 1 = g.order ∧ g.vertices.all (fun v => decide (g.degree v ≤ 3)) = true

/-- Each round ignites a previously unburned vertex and spreads the old fires. -/
def burn (g : Graph) : List Nat → List Nat → Option (List Nat)
  | [], burned => some burned
  | v :: rest, burned =>
    if v < g.order && !burned.contains v then
      g.burn rest (v :: g.expand burned)
    else none

def burns (g : Graph) (sources : List Nat) : Bool :=
  match g.burn sources [] with
  | none => false
  | some burned => g.vertices.all burned.contains

def conflicts (g : Graph) : List (BitVec g.edges.length) :=
  g.edges.zipIdx.flatMap fun (e,i) =>
    (g.edges.zipIdx.filter (fun (f,j) =>
      i < j && (e.1 == f.1 || e.1 == f.2 || e.2 == f.1 || e.2 == f.2))).map
      (fun (_,j) => mask g.edges.length [i,j])

def matching (g : Graph) (m : BitVec g.edges.length) : Bool :=
  g.conflicts.all (fun c => m &&& c != c)

def edgeStars (g : Graph) : List (BitVec g.edges.length) :=
  g.edges.map fun e =>
    mask g.edges.length ((g.edges.zipIdx.filter (fun (f,_) =>
      e.1 == f.1 || e.1 == f.2 || e.2 == f.1 || e.2 == f.2)).map Prod.snd)

/-- A matching is maximal precisely when every edge meets a selected edge. -/
def maximalMatching (g : Graph) (m : BitVec g.edges.length) : Bool :=
  g.matching m && g.edgeStars.all (fun star => m &&& star != 0)

def faceNext (rot : List (List Nat)) (dart : Nat × Nat) : Nat × Nat :=
  let turn := rot[dart.2]!
  (dart.2, turn[(turn.idxOf dart.1 + 1) % turn.length]!)

def faces (g : Graph) (rot : List (List Nat)) : Nat :=
  let darts := g.edges.flatMap (fun (u,v) => [(u,v),(v,u)])
  let key (d : Nat × Nat) := d.1*g.order+d.2
  let representative (d : Nat × Nat) :=
    (darts.foldl (fun (state : (Nat × Nat) × Nat) _ =>
      let next := faceNext rot state.1
      (next, min state.2 (key next))) (d, key d)).2
  (darts.map representative).eraseDups.length

/-- For a connected simple graph, a rotation system gives an orientable
    cellular embedding. Euler characteristic two certifies the sphere. -/
def sphereRotation (g : Graph) (rot : List (List Nat)) : Bool :=
  rot.length == g.order && g.vertices.all (fun v =>
    let row := rot[v]!
    row.Nodup && row.all (g.adj v) && (g.neighbors v).all row.contains) &&
    g.order + g.faces rot == g.edges.length + 2

/-- A nonempty planar graph extends on the same vertices to a connected
    planar graph by drawing bridges between its components in the outer face.
    In the other direction, deleting the added edges preserves planarity. -/
def planar (g : Graph) : Prop :=
  g.order = 0 ∨ ∃ (h : Graph) (rot : List (List Nat)), h.order = g.order ∧
    h.simple = true ∧ h.connected = true ∧ g.edges.all h.edges.contains = true ∧
    h.sphereRotation rot = true

def cubicPlanar (g : Graph) : Prop :=
  g.simple = true ∧ 2 ≤ g.order ∧ g.vertices.all (fun v => g.degree v == 3) = true ∧ g.planar

def tally {w : Nat} : List Bool → BitVec w
  | [] => 0
  | b :: bs => (if b then 1 else 0) + tally bs

/-- The sum of n bits in n+1 bits. There is no wraparound. -/
def cardBV {n : Nat} (m : BitVec n) : BitVec (n+1) :=
  tally ((List.range n).map m.getLsbD)

def card {n : Nat} (m : BitVec n) : Nat := (cardBV m).toNat

private theorem tallyCount (n : Nat) (bs : List Bool) (h : bs.length < 2^(n+1)) :
    (tally (w := n+1) bs).toNat = bs.count true := by
  induction bs with
  | nil => simp [tally]
  | cons b bs ih =>
    simp only [List.length_cons] at h
    have short : bs.length < 2^(n+1) := by omega
    have countBound : bs.count true ≤ bs.length := List.count_le_length
    cases b with
    | false => simpa [tally] using ih short
    | true =>
      have fits : bs.count true + 1 < 2^(n+1) := by omega
      simp [tally, BitVec.toNat_add, ih short, Nat.mod_eq_of_lt fits, Nat.add_comm]

/-- The bitvector calculation counts actual selected vertices or edges. -/
theorem card_eq_count {n : Nat} (s : BitVec n) :
    card s = ((List.range n).map s.getLsbD).count true := by
  apply tallyCount
  simp only [List.length_map, List.length_range]
  exact Nat.lt_trans (Nat.lt_succ_self n) Nat.lt_two_pow_self

/-- Testing every successful burning schedule is equivalent to testing the
    minimum possible length, since the right side increases with length. -/
def proposed94acc505 (g : Graph) : Prop :=
  g.subcubicTree → ∀ sources, g.burns sources = true →
    ∃ (d : BitVec g.order), g.totalDom d = true ∧ card d + 8 ≤ 5*sources.length

/-- Comparing the minima is equivalent to producing a maximal matching
    no larger than each total dominating set. -/
def proposed751f4064 (g : Graph) : Prop :=
  g.cubicPlanar → ∀ d, g.totalDom d = true →
    ∃ m, g.maximalMatching m = true ∧ card m ≤ card d

def correction394 (g : Graph) : Nat :=
  (g.induced g.degreesTwo).edges.length + (g.minimumVertices g.localIndependence).length

def private392 (g : Graph) : Nat :=
  let support := g.neighborhood (g.minimumVertices g.degree)
  (g.vertices.filter fun v => ((g.neighbors v).filter support.contains).length == 1).length

/-- Existence of a dominating set and a matching of sufficient size is equivalent
    to the proposed inequality between the minimum and maximum cardinalities. -/
def proposed394 (g : Graph) : Prop :=
  (g.simple = true ∧ g.connected = true ∧ 2 < g.order) →
    ∃ (d : BitVec g.order) (m : BitVec g.edges.length),
      g.twoDom d = true ∧ g.matching m = true ∧ card d ≤ card m + g.correction394

def proposed392f (g : Graph) : Prop :=
  let h := g.induced (g.neighborhood g.degreesTwo)
  (g.simple = true ∧ g.connected = true ∧ 2 < g.order) →
    ∃ (d : BitVec g.order) (m : BitVec g.edges.length) (t : BitVec h.edges.length),
      g.twoDom d = true ∧ g.matching m = true ∧ h.matching t = true ∧
        card d ≤ card m + card t + g.private392

end Graph
end Hunt
