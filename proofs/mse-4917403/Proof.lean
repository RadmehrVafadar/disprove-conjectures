import Std

namespace DecimalRecurrence

/-- Digits in units-first order. Reading both strings backwards leaves the
    subsequence relation unchanged, and multiplying by ten prepends a zero. -/
def digits (n : Nat) : List Nat :=
  if h : 10 ≤ n then n % 10 :: digits (n / 10) else [n]
termination_by n
decreasing_by exact Nat.div_lt_self (by omega) (by decide)

private theorem timesTen (n : Nat) (hn : 0 < n) : digits (10*n) = 0 :: digits n := by
  rw [digits, dif_pos (show 10 ≤ 10*n by omega)]
  simp [Nat.mul_comm]

def contains (a b : Nat) : Prop := (digits a).Sublist (digits b)

private theorem cancelZero {a b : Nat} (aPos : 0 < a) (bPos : 0 < b) :
    contains (10*a) (10*b) ↔ contains a b := by
  simp [contains, timesTen a aPos, timesTen b bPos]

/-- The candidate multiplier works, and every smaller proper multiplier fails. -/
def LeastFactor (a b r : Nat) : Prop :=
  2 ≤ r ∧ contains a (r*b) ∧ ∀ j : Fin r, 2 ≤ j.val → ¬ contains a (j.val*b)

private theorem scaleTen {a b r : Nat} (ha : 0 < a) (hb : 0 < b)
    (h : LeastFactor a b r) : LeastFactor (10*a) (10*b) r := by
  obtain ⟨hr, ok, minimal⟩ := h
  refine ⟨hr, ?_, ?_⟩
  · rw [Nat.mul_left_comm r 10 b]
    exact (cancelZero ha (Nat.mul_pos (by omega) hb)).2 ok
  · intro j hj
    rw [Nat.mul_left_comm j.val 10 b]
    exact fun yes => minimal j hj ((cancelZero ha (Nat.mul_pos (by omega) hb)).1 yes)

private theorem scalePowers {a b r : Nat} (ha : 0 < a) (hb : 0 < b)
    (h : LeastFactor a b r) (k : Nat) : LeastFactor (100^k*a) (100^k*b) r := by
  induction k with
  | zero => simpa using h
  | succ k ih =>
    have positive : 0 < 100^k := Nat.pow_pos (by decide)
    have one := scaleTen (Nat.mul_pos positive ha) (Nat.mul_pos positive hb) ih
    have two := scaleTen (Nat.mul_pos (by decide) (Nat.mul_pos positive ha))
      (Nat.mul_pos (by decide) (Nat.mul_pos positive hb)) one
    have normalize (v : Nat) : 10*(10*(100^k*v)) = 100^(k+1)*v := by
      rw [Nat.pow_succ]
      grind
    rwa [normalize a, normalize b] at two

def witness (n : Nat) : Nat :=
  if n%2 = 0 then 100^(n/2) else 25*100^(n/2)

private theorem evenTerm (k : Nat) : witness (2*k) = 100^k := by
  simp [witness, Nat.mul_comm]

private theorem oddTerm (k : Nat) : witness (2*k+1) = 25*100^k := by
  simp [witness, show (2*k+1)%2 = 1 by omega, show (2*k+1)/2 = k by omega]

def Admissible (s : Nat → Nat) : Prop :=
  (∀ n, 0 < s n) ∧ ∀ n, ∃ r, LeastFactor (s n) (s (n+1)) r ∧ s (n+2) = r*s (n+1)

private theorem phases (k : Nat) :
    LeastFactor (100^k) (25*100^k) 4 ∧ LeastFactor (25*100^k) (100^(k+1)) 25 := by
  have first : LeastFactor 1 25 4 := by unfold LeastFactor contains; native_decide
  have second : LeastFactor 25 100 25 := by unfold LeastFactor contains; native_decide
  constructor
  · simpa [Nat.mul_comm] using scalePowers (by decide) (by decide) first k
  · simpa [Nat.pow_succ, Nat.mul_comm] using scalePowers (by decide) (by decide) second k

private theorem steps (n : Nat) : (witness (n+1) = 25*witness n ∨ witness (n+1) = 4*witness n) ∧
    ∃ r, LeastFactor (witness n) (witness (n+1)) r ∧ witness (n+2) = r*witness (n+1) := by
  let k := n/2
  have split : n = 2*k ∨ n = 2*k+1 := by dsimp [k]; omega
  rcases split with he | ho
  · rw [he, evenTerm, oddTerm, show 2*k+2 = 2*(k+1) by omega, evenTerm]
    refine ⟨Or.inl rfl, 4, (phases k).1, ?_⟩
    simp [Nat.pow_succ, ← Nat.mul_assoc, Nat.mul_comm]
  · rw [ho, oddTerm, show 2*k+1+1 = 2*(k+1) by omega, evenTerm,
        show 2*k+1+2 = 2*(k+1)+1 by omega, oddTerm]
    refine ⟨Or.inr ?_, 25, (phases k).2, rfl⟩
    simp [Nat.pow_succ, ← Nat.mul_assoc, Nat.mul_comm]

private theorem positive (n : Nat) : 0 < witness n := by
  unfold witness
  have power : 0 < 100^(n/2) := Nat.pow_pos (by decide)
  split <;> omega

/-- This permits either phase at the start of the eventual alternating tail. -/
def eventuallyAlternating (s : Nat → Nat) (a b : Nat) : Prop :=
  ∃ N, ∀ k, s (N+2*k+1) = a*s (N+2*k) ∧ s (N+2*k+2) = b*s (N+2*k+1)

def ratiosDiverge (s : Nat → Nat) : Prop :=
  ∀ bound : Nat, ∃ N, ∀ n, N ≤ n → bound*s n < s (n+1)

def classified (s : Nat → Nat) : Prop :=
  eventuallyAlternating s 10 10 ∨ eventuallyAlternating s 2 5 ∨
    eventuallyAlternating s 5 2 ∨ ratiosDiverge s

private theorem violates : ¬ classified witness := by
  intro h
  rcases h with ⟨N,h⟩ | ⟨N,h⟩ | ⟨N,h⟩ | h
  all_goals first
  | have first := (h 0).1
    simp only [Nat.mul_zero, Nat.add_zero] at first
    have one := (steps N).1
    have pos := positive N
    omega
  | obtain ⟨N, high⟩ := h 25
    have hit := high N (Nat.le_refl _)
    have one := (steps N).1
    omega

end DecimalRecurrence

open DecimalRecurrence

theorem counterexample : witness 0 = 1 ∧ witness 1 = 25 ∧ Admissible witness ∧
    ¬ classified witness ∧ ¬ (∀ s, Admissible s → classified s) := by
  have good : Admissible witness := ⟨DecimalRecurrence.positive, fun n => (DecimalRecurrence.steps n).2⟩
  exact ⟨by decide, by decide, good, DecimalRecurrence.violates, fun h => DecimalRecurrence.violates (h _ good)⟩
