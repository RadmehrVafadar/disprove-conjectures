import Hunt.Graph

set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

namespace Tug
open Hunt

abbrev Vertex := Fin 13
def graph : Graph := ⟨13, [(0,1),(0,6),(1,2),(1,7),(2,3),(3,4),(4,5),
  (5,6),(7,8),(8,9),(9,10),(10,11),(11,12)]⟩

def target : Vertex := 3
def step (u v : Vertex) : Bool := graph.adj u.val v.val

inductive Walk : Vertex → Vertex → Nat → Prop where
  | nil (v) : Walk v v 0
  | cons {u v w n} : step u v = true → Walk v w n → Walk u w (n+1)

def decreasesDistance (u v : Vertex) : Prop :=
  ∃ n, Walk v target n ∧ ∀ k, Walk u target k → n < k

def depth (v : Vertex) : Nat := (#v[3,2,1,0,1,2,3,3,4,5,6,7,8] : Vector Nat 13)[v]

private theorem walkLower {u v : Vertex} {k : Nat} (w : Walk u v k) :
    depth u ≤ depth v + k := by
  have edgeBound : ∀ i j : Vertex, step i j = true → depth i ≤ depth j + 1 := by native_decide
  induction w with
  | nil => simp
  | cons h _ ih => have one := edgeBound _ _ h; omega

private theorem detour : ¬ decreasesDistance 0 6 := by
  intro ⟨n, hn, shorter⟩
  have path : Walk 0 target 3 :=
    Walk.cons (v := 1) (by decide) (Walk.cons (v := 2) (by decide)
      (Walk.cons (v := target) (by decide) (Walk.nil target)))
  have atLeast := walkLower hn
  change 3 ≤ 0 + n at atLeast
  exact (Nat.not_lt_of_ge (by omega : 3 ≤ n)) (shorter 3 path)

/-- A pure strategy can see the current vertex and all preceding tosses and vertices.
    Its return type enforces that each selected neighbor is legal. -/
abbrev History := List (Bool × Vertex)
abbrev Strategy := (u : Vertex) → History → {v : Vertex // step u v = true}

/-- The expected number of steps before hitting the target, truncated after k
    turns and multiplied by 5^k. Three equiprobable outcomes give the turn to
    the minimizer and the remaining two give it to the maximizer. -/
def duration (minimizer maximizer : Strategy) : Nat → Vertex → History → Nat
  | 0, _, _ => 0
  | k+1, u, hist =>
    if u = target then 0 else
    5^(k+1) + 3 * duration minimizer maximizer k (minimizer u hist).val ((true,u)::hist) +
      2 * duration minimizer maximizer k (maximizer u hist).val ((false,u)::hist)

def scale : Nat := 461457
def certificate (u : Vertex) : Nat :=
  (#v[4798090,4344490,2199253,0,1761925,3251170,4331395,6408703,8351380,10111753,11598670,12675403,13136860] : Vector Nat 13)[u]

def lowMove (u : Vertex) : Vertex := (#v[6,2,3,4,3,4,5,1,7,8,9,10,11] : Vector Vertex 13)[u]
def highMove (u : Vertex) : Vertex := (#v[1,7,1,2,5,6,0,8,9,10,11,12,11] : Vector Vertex 13)[u]
private theorem lowLegal : ∀ u, step u (lowMove u) = true := by native_decide
private theorem highLegal : ∀ u, step u (highMove u) = true := by native_decide

def lowPolicy : Strategy := fun u _ => ⟨lowMove u, lowLegal u⟩
def highPolicy : Strategy := fun u _ => ⟨highMove u, highLegal u⟩

private theorem bellmanUpper : ∀ u v : Vertex, u ≠ target → step u v = true →
    5 * scale + 3 * certificate (lowMove u) + 2 * certificate v ≤ 5 * certificate u := by
  native_decide

private theorem upper (opponent : Strategy) (k : Nat) (u : Vertex) (hist : History) :
    scale * duration lowPolicy opponent k u hist ≤ certificate u * 5^k := by
  induction k generalizing u hist with
  | zero => simp [duration]
  | succ k ih =>
    by_cases stop : u = target
    · simp [duration, stop]
    · let v := (opponent u hist).val
      have a := ih (lowMove u) ((true,u)::hist)
      have b := ih v ((false,u)::hist)
      have bound := Nat.mul_le_mul_right (5^k) (bellmanUpper u v stop (opponent u hist).property)
      simp only [duration, if_neg stop, lowPolicy]
      change scale * (5^(k+1) + 3 * _ + 2 * duration lowPolicy opponent k v _) ≤ _
      simp only [Nat.add_mul, Nat.mul_add, Nat.pow_succ] at bound ⊢
      grind

/-- These three columns list every legal neighbor. Repetitions pad vertices of degree 1 or 2. -/
def moveA (u : Vertex) : Vertex := (#v[1,0,1,2,3,4,0,1,7,8,9,10,11] : Vector Vertex 13)[u]
def moveB (u : Vertex) : Vertex := (#v[6,2,3,4,5,6,5,8,9,10,11,12,11] : Vector Vertex 13)[u]
def moveC (u : Vertex) : Vertex := (#v[1,7,1,2,3,4,0,1,7,8,9,10,11] : Vector Vertex 13)[u]

private theorem options : ∀ u v : Vertex, step u v = true →
    v = moveA u ∨ v = moveB u ∨ v = moveC u := by native_decide

def smallest (row : Vector Nat 13) (u : Vertex) : Nat :=
  min row[moveA u] (min row[moveB u] row[moveC u])

private theorem smallestLe (row : Vector Nat 13) {u v : Vertex} (h : step u v = true) :
    smallest row u ≤ row[v] := by
  rcases options u v h with rfl | rfl | rfl <;> unfold smallest <;> omega

/-- Finite-horizon lower bounds against the fixed delaying policy. -/
def floors : Nat → Vector Nat 13
  | 0 => Vector.replicate 13 0
  | k+1 =>
    let prev := floors k
    Vector.ofFn fun u => if u = target then 0 else
      5^(k+1) + 3 * smallest prev u + 2 * prev[highMove u]

private theorem lower (opponent : Strategy) (k : Nat) (u : Vertex) (hist : History) :
    (floors k)[u] ≤ duration opponent highPolicy k u hist := by
  induction k generalizing u hist with
  | zero => simp [floors, duration]
  | succ k ih =>
    by_cases stop : u = target
    · simp [floors, duration, stop]
    · have a := ih (opponent u hist).val ((true,u)::hist)
      have b := ih (highMove u) ((false,u)::hist)
      have c := smallestLe (floors k) (opponent u hist).property
      simpa [floors, duration, stop, highPolicy] using
        Nat.add_le_add (Nat.add_le_add_left (Nat.mul_le_mul_left 3 (Nat.le_trans c a)) (5^(k+1)))
          (Nat.mul_le_mul_left 2 b)

/-- A single rational number separates two moves even against opponents that
    depend on the whole history. All truncated expectations under one policy
    are bounded above; already one finite horizon under the other is larger. -/
def strictlyBetter (v w : Vertex) : Prop :=
  ∃ (den num : Nat), 0 < den ∧
    (∃ m : Strategy, ∀ (t : Strategy) (k : Nat) (h : History),
      den * duration m t k v h ≤ num * 5^k) ∧
    (∃ (t : Strategy) (k : Nat), ∀ (m : Strategy) (h : History),
      num * 5^k < den * duration m t k w h)

private theorem separation : strictlyBetter 6 1 := by
  refine ⟨scale, certificate 6, by decide, ⟨lowPolicy, fun t k h => upper t k 6 h⟩, ?_⟩
  refine ⟨highPolicy, 94, fun m h => ?_⟩
  have cut : certificate 6 * 5^94 < scale * (floors 94)[(1 : Vertex)] := by native_decide
  exact Nat.lt_of_lt_of_le cut (Nat.mul_le_mul_left scale (lower m 94 1 h))

end Tug

open Tug

/-- The rational threshold comparison is (2-3/5)^2 < 2, cleared of
    denominators. The unique best neighbor of 0 is a nongeodesic move. -/
theorem counterexample : graph.simple = true ∧ graph.connected = true ∧
    0 < (3 : Nat) ∧ 3 ≤ (5 : Nat) ∧ (2*5-3)^2 < 2*(5:Nat)^2 ∧
    step 0 6 = true ∧ ¬ decreasesDistance 0 6 ∧
    (∀ w : Vertex, step 0 w = true → w ≠ 6 → strictlyBetter 6 w) := by
  have alternatives : ∀ w : Vertex, step 0 w = true → w ≠ 6 → w = 1 := by native_decide
  refine ⟨by native_decide, by native_decide, by decide, by decide, by decide,
    by decide, detour, ?_⟩
  intro w hw h
  rw [alternatives w hw h]
  exact separation
