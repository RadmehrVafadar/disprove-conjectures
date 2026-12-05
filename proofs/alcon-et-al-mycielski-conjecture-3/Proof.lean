import Std

namespace NeighborLocating

abbrev Edge := Nat → Nat → Bool

def base (u v : Nat) : Bool :=
  [(0,3),(0,4),(1,3),(1,4),(2,3),(2,4),(2,5),(2,6),(5,6)].contains (min u v, max u v)

/-- The originals are numbered below n, then the shadows, then the apex. -/
def mycielski (g : Edge) (n u v : Nat) : Bool :=
  if u < n then
    if v < n then g u v else v < 2*n && g u (v-n)
  else if u < 2*n then
    if v < n then g (u-n) v else v == 2*n
  else u == 2*n && n ≤ v && v < 2*n

def HasNeighbor {n k} (g : Edge) (c : Fin n → Fin k) (v : Fin n) (a : Fin k) : Prop :=
  ∃ w : Fin n, g v w = true ∧ c w = a

def Valid {n k} (g : Edge) (c : Fin n → Fin k) : Prop :=
  (∀ u v : Fin n, g u v = true → c u ≠ c v) ∧
  ∀ u v, c u = c v → (∀ a, HasNeighbor g c u a ↔ HasNeighbor g c v a) → u = v

def Admits (g : Edge) (n k : Nat) := ∃ c : Fin n → Fin k, Valid g c
def Minimum (g : Edge) (n k : Nat) := Admits g n k ∧ ∀ q, Admits g n q → k ≤ q

def seven {k : Nat} (a b c d e f g : Fin k) (v : Fin 7) : Fin k :=
  match v.val with
  | 0 => a | 1 => b | 2 => c | 3 => d | 4 => e | 5 => f | _ => g

private theorem reconstruct (c : Fin 7 → Fin 4) :
    seven (c 0) (c 1) (c 2) (c 3) (c 4) (c 5) (c 6) = c := by
  funext v
  match v with
  | ⟨0,_⟩ | ⟨1,_⟩ | ⟨2,_⟩ | ⟨3,_⟩ | ⟨4,_⟩ | ⟨5,_⟩ | ⟨6,_⟩ => rfl
  | ⟨_+7,h⟩ => omega

theorem impossibleFour : ¬Admits base 7 4 := by
  have table : ∀ a b c d e f g : Fin 4, ¬Valid base (seven a b c d e f g) := by
    unfold Valid HasNeighbor
    native_decide
  rintro ⟨c, ok⟩
  apply table (c 0) (c 1) (c 2) (c 3) (c 4) (c 5) (c 6)
  simpa [reconstruct] using ok

theorem extend {n k q : Nat} {g : Edge} (bound : k ≤ q) {c : Fin n → Fin k} (ok : Valid g c) :
    Valid g (fun v => (c v).castLE bound) := by
  have equal {a b : Fin k} : a.castLE bound = b.castLE bound ↔ a = b :=
    ⟨fun e => Fin.ext (congrArg (fun z : Fin q => z.val) e), fun e => e ▸ rfl⟩
  constructor
  · exact fun u v edge e => ok.1 u v edge (equal.mp e)
  · intro u v hc same
    apply ok.2 u v (equal.mp hc)
    intro a
    simpa only [HasNeighbor, equal] using same (a.castLE bound)

def baseColors : Fin 7 → Fin 5 := seven 0 1 1 2 3 4 2

def fullColors (v : Fin 15) : Fin 5 :=
  [0,1,1,2,3,4,2,4,0,0,3,4,3,0,1][v.val]!

theorem baseMinimum : Minimum base 7 5 := by
  refine ⟨⟨baseColors, ?_⟩, ?_⟩
  · unfold Valid HasNeighbor; native_decide
  · intro k ⟨c, ok⟩
    by_cases hk : k ≤ 4
    · exact (impossibleFour ⟨_, extend hk ok⟩).elim
    · omega

theorem fullFive : Admits (mycielski base 7) 15 5 := by
  refine ⟨fullColors, ?_⟩
  unfold Valid HasNeighbor
  native_decide

def SimpleUndirected (g : Edge) (n : Nat) : Prop :=
  (∀ v : Fin n, g v v = false) ∧ (∀ u v : Fin n, g u v = g v u)

def Conjecture : Prop := ∀ (g : Edge) (n k : Nat),
  SimpleUndirected g n → Minimum g n k → Minimum (mycielski g n) (2*n+1) (k+1)

end NeighborLocating

open NeighborLocating

theorem counterexample :
    SimpleUndirected base 7 ∧
    (∀ v : Fin 7, v = 2 ∨ base v 2 = true ∨ ∃ w : Fin 7, base v w = true ∧ base w 2 = true) ∧
    Minimum base 7 5 ∧ Admits (mycielski base 7) 15 5 ∧ ¬Conjecture := by
  have simple : SimpleUndirected base 7 := by unfold SimpleUndirected; native_decide
  refine ⟨simple, by native_decide, baseMinimum, fullFive, ?_⟩
  intro claim
  have lower := (claim base 7 5 simple baseMinimum).2 5 fullFive
  omega
