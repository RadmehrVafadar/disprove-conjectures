import Std

namespace Hunt.ResolvingPartition

/-- A walk with a specified length in the adjacency relation. -/
inductive Walk (edge : V → V → Bool) : Nat → V → V → Prop
  | nil (v : V) : Walk edge 0 v v
  | step {u v w n} : edge u v = true → Walk edge n v w → Walk edge (n+1) u w

def Within (edge : V → V → Bool) (part : V → C) (v : V) (c : C) (r : Nat) :=
  ∃ w n, Walk edge n v w ∧ part w = c ∧ n ≤ r

/-- Two distance vectors coincide if for each class the same integral radii
    reach it from both vertices. The partition has no unused class. -/
def Resolves (edge : V → V → Bool) (part : V → C) :=
  (∀ c, ∃ v, part v = c) ∧ ∀ u v, (∀ c r, Within edge part u c r ↔ Within edge part v c r) → u = v

theorem certificate {edge : V → V → Bool} {part : V → C} (d : V → C → Nat)
    (onto : ∀ c, ∃ v, part v = c)
    (zero : ∀ u c, d u c = 0 ↔ part u = c)
    (stepBound : ∀ u v c, edge u v = true → d u c ≤ d v c + 1)
    (descent : ∀ u c, d u c ≠ 0 → ∃ v, edge u v = true ∧ d v c + 1 = d u c)
    (distinguishes : ∀ u v, (∀ c, d u c = d v c) → u = v) : Resolves edge part := by
  have lower {u v n} (w : Walk edge n u v) (c : C) : d u c ≤ n + d v c := by
    induction w with
    | nil => simp
    | step h _ ih => have h' := stepBound _ _ c h; omega
  have attain (c : C) : ∀ k u, d u c = k → ∃ w, Walk edge k u w ∧ part w = c := by
    intro k
    induction k with
    | zero => intro u h; exact ⟨u,.nil _,(zero u c).mp h⟩
    | succ k ih =>
      intro u h
      obtain ⟨v,hedge,hd⟩ := descent u c (by omega)
      obtain ⟨w,hw,hc⟩ := ih v (by omega)
      exact ⟨w,.step hedge hw,hc⟩
  have iffBall (u : V) (c : C) (r : Nat) : Within edge part u c r ↔ d u c ≤ r := by
    constructor
    · rintro ⟨w,k,hw,hc,hk⟩
      have hd := lower hw c
      rw [(zero w c).mpr hc] at hd
      omega
    · intro hd
      obtain ⟨w,hw,hc⟩ := attain c (d u c) u rfl
      exact ⟨w,d u c,hw,hc,hd⟩
  refine ⟨onto,?_⟩
  intro u v same
  apply distinguishes
  intro c
  exact Nat.le_antisymm
    ((iffBall ..).mp ((same c (d v c)).mpr ((iffBall ..).mpr (Nat.le_refl _))))
    ((iffBall ..).mp ((same c (d u c)).mp ((iffBall ..).mpr (Nat.le_refl _))))

end Hunt.ResolvingPartition
