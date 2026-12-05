import Mathlib.Algebra.Polynomial.Basic
import Mathlib.RingTheory.Coprime.Lemmas
import Mathlib.Tactic.Ring

namespace Shapiro

def composition := [3,3,1,7]
def anchored (w : List Nat) :=
  w ≠ [] ∧ (∀ a ∈ w, 0 < a) ∧
    (w.length = 1 ∨ (w.head! % 2 = 1 ∧ w.getLast! % 2 = 1))

abbrev Prefix := Fin 5
abbrev Mask := Fin 10
abbrev LengthCode := Fin 16

def prefixWeight (j : Prefix) := (composition.take j.val).sum
def masks : List Nat := [1,2,5,10,21,4,20,8,16,0]
def bit (s : Mask) (j : Prefix) := masks[s.val]!.testBit j.val

/-- A single part absorbs a consecutive block and an even nonnegative excess. -/
def fits (i j : Prefix) (v : Nat) : Bool :=
  i ≤ j && prefixWeight j - prefixWeight i ≤ v && (prefixWeight j - prefixWeight i) % 2 == v % 2

def cap (v : Nat) : LengthCode :=
  ⟨if v < 14 then v else 14 + v%2, by split <;> omega⟩

def bump (r : LengthCode) : LengthCode :=
  ⟨if r.val = 15 then 14 else r.val+1, by have := r.isLt; split <;> omega⟩

private theorem cap_succ (v : Nat) : cap (v+1) = bump (cap v) := by
  apply Fin.ext
  change (if v+1 < 14 then v+1 else 14+(v+1)%2) =
    (if (if v < 14 then v else 14+v%2) = 15 then 14 else (if v < 14 then v else 14+v%2)+1)
  split <;> split <;> split <;> omega

private theorem fits_cap (i j : Prefix) (v : Nat) : fits i j (cap v) = fits i j v := by
  have bounds : ∀ i j : Prefix, prefixWeight j - prefixWeight i ≤ 14 := by native_decide
  have bound := bounds i j
  by_cases h : v < 14
  · simp [cap, h]
  · have a : prefixWeight j-prefixWeight i ≤ v := by omega
    have b : prefixWeight j-prefixWeight i ≤ 14+v%2 := by omega
    have e : (14+v%2)%2 = v%2 := by omega
    simp [fits, cap, h, a, b, e]

def nextMask (s : Mask) (r : LengthCode) : Mask :=
  let target := (List.finRange 5).foldl (fun m (j : Prefix) =>
    if (List.finRange 5).any (fun i => bit s i && fits i j r) then m+2^j.val else m) 0
  ⟨masks.idxOf target % 10, Nat.mod_lt _ (by decide)⟩

private theorem transition : ∀ (s : Mask) (r : LengthCode) (j : Prefix),
    bit (nextMask s r) j = true ↔ ∃ i : Prefix, bit s i = true ∧ fits i j r = true := by
  native_decide

def readParts : Mask → List Nat → Mask
  | s, [] => s
  | s, v::w => readParts (nextMask s (cap v)) w

/-- Lemma 1 of the source expresses descendant membership with these consecutive blocks. -/
inductive Realizes : Prefix → List Nat → Prefix → Prop
  | nil (i) : Realizes i [] i
  | cons {i j z v w} : fits i j v = true → Realizes j w z → Realizes i (v::w) z

theorem accepts (s : Mask) (w : List Nat) (j : Prefix) :
    bit (readParts s w) j = true ↔ ∃ i, bit s i = true ∧ Realizes i w j := by
  induction w generalizing s with
  | nil =>
    constructor
    · exact fun h => ⟨j,h,.nil j⟩
    · rintro ⟨i,h,real⟩; cases real; exact h
  | cons v w ih =>
    rw [readParts, ih]
    constructor
    · rintro ⟨z,hz,rest⟩
      obtain ⟨i,hi,block⟩ := (transition _ _ _).mp hz
      exact ⟨i,hi,.cons (by simpa only [fits_cap] using block) rest⟩
    · rintro ⟨i,hi,r⟩
      cases r with
      | cons block rest =>
        exact ⟨_, (transition _ _ _).mpr ⟨i,hi,by simpa only [fits_cap] using block⟩, rest⟩

/-- Reading one unit either extends the current part or closes it with a minus sign. -/
def mass : Nat → Mask → LengthCode → Int
  | 0, s, r => if r = 0 ∧ bit s 4 = true then 1 else 0
  | n+1, s, r => mass n s (bump r) - mass n (nextMask s (bump r)) 0

def cutWords : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => (cutWords n).map (false :: ·) ++ (cutWords n).map (true :: ·)

def weight : Mask → LengthCode → List Bool → Int
  | s,r,[] => if r = 0 ∧ bit s 4 = true then 1 else 0
  | s,r,false::w => weight s (bump r) w
  | s,r,true::w => -weight (nextMask s (bump r)) 0 w

private theorem negSum {α} (l : List α) (f : α → Int) :
    (l.map (fun x => -f x)).sum = -(l.map f).sum := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [ih, add_comm]

theorem sumWords (n : Nat) (s : Mask) (r : LengthCode) :
    mass n s r = ((cutWords n).map (weight s r)).sum := by
  induction n generalizing s r with
  | zero => simp [mass, cutWords, weight]
  | succ n ih =>
    simp only [mass, cutWords, List.map_append, List.sum_append, List.map_map]
    change _ = ((cutWords n).map (weight s (bump r))).sum +
      ((cutWords n).map (fun w => -weight (nextMask s (bump r)) 0 w)).sum
    rw [negSum, ← ih, ← ih]
    omega

def encodeParts : List Nat → List Bool
  | [] => []
  | v::ws => List.replicate (v-1) false ++ (true :: encodeParts ws)

private theorem skipUnits (s : Mask) (k d : Nat) (w : List Bool) :
    weight s (cap k) (List.replicate d false ++ w) = weight s (cap (k+d)) w := by
  induction d generalizing k with
  | zero => simp
  | succ d ih =>
    simp only [List.replicate_succ, List.cons_append, weight, ← cap_succ, ih]
    congr 2
    omega

theorem partWeight (ws : List Nat) (positive : ∀ x ∈ ws, 0 < x) (s : Mask) :
    weight s 0 (encodeParts ws) =
      (if bit (readParts s ws) 4 then (-1 : Int)^ws.length else 0) := by
  induction ws generalizing s with
  | nil => simp [encodeParts, weight, readParts]
  | cons v ws ih =>
    have hp : 0 < v := positive _ (by simp)
    have rest : ∀ x ∈ ws, 0 < x := fun x hx => positive x (by simp [hx])
    change weight s (cap 0) (List.replicate (v-1) false ++ (true :: encodeParts ws)) = _
    rw [skipUnits, Nat.zero_add]
    simp only [weight, ← cap_succ, show v-1+1 = v by omega, ih rest, readParts,
      List.length_cons, pow_succ]
    split <;> simp

def state (s : Mask) (r : LengthCode) : Fin 160 := ⟨16*s.val+r.val, by omega⟩
def before (v : Fin 160) : Mask := ⟨v.val/16, by omega⟩
def progress (v : Fin 160) : LengthCode := ⟨v.val%16, Nat.mod_lt _ (by decide)⟩
abbrev Table := Vector Int 160

def update (a : Table) := Vector.ofFn (fun v : Fin 160 =>
  let s := before v
  let r := bump (progress v)
  a[state s r] - a[state (nextMask s r) 0])

def counts : Nat → Table
  | 0 => Vector.ofFn (fun v : Fin 160 => if progress v = 0 ∧ bit (before v) 4 = true then 1 else 0)
  | n+1 => update (counts n)

private theorem decode : ∀ s r, before (state s r) = s ∧ progress (state s r) = r := by native_decide

private theorem counts_mass (n : Nat) (s : Mask) (r : LengthCode) :
    (counts n)[state s r] = mass n s r := by
  induction n generalizing s r with
  | zero => simp [counts, mass, (decode s r).1, (decode s r).2]
  | succ n ih => simp [counts, update, mass, (decode s r).1, (decode s r).2, ih]

def coeff (n : Nat) := (counts n)[state 0 0]
private theorem periodic (d : Nat) : counts (17+d+24) = counts (17+d) := by
  induction d with
  | zero => native_decide
  | succ d ih =>
    have eqn : 17+(d+1)+24 = (17+d+24)+1 := by omega
    rw [eqn]
    exact congrArg update ih

private theorem coeffPeriod (n : Nat) (h : 17 ≤ n) : coeff (n+24) = coeff n := by
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le h
  exact congrArg (fun t : Table => t[state 0 0]) (periodic d)

def shift (n d : Nat) : Int := if d ≤ n then coeff (n-d) else 0
def residual (n : Nat) := coeff n + shift n 2 + 2 * shift n 4 + shift n 6 + shift n 8

/-- This is the coefficient identity (1+t²+2t⁴+t⁶+t⁸)F = -t²⁴. -/
theorem identity (n : Nat) : residual n = if n = 24 then -1 else 0 := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases small : n < 49
    · have table : ∀ i : Fin 49, residual i = if i.val = 24 then -1 else 0 := by native_decide
      exact table ⟨n,small⟩
    · let m := n-24
      have hm : 25 ≤ m := by omega
      have ne : n = m+24 := by omega
      have delay (d : Nat) (hd : d ≤ 8) : shift (m+24) d = shift m d := by
        have h₁ : d ≤ m+24 := by omega
        have h₂ : d ≤ m := by omega
        have h₃ : m+24-d = m-d+24 := by omega
        simp [shift, h₁, h₂, h₃, coeffPeriod (m-d) (by omega)]
      have eqn : residual n = residual m := by
        rw [ne]
        simp only [residual, coeffPeriod m (by omega), delay 2 (by decide),
          delay 4 (by decide), delay 6 (by decide), delay 8 (by decide)]
      rw [eqn, ih m (by omega)]
      simp [show m ≠ 24 by omega, show n ≠ 24 by omega]

def denom {R : Type*} [CommRing R] (t : R) := 1+t^2+2*t^4+t^6+t^8

open Polynomial in
theorem reduced : IsCoprime (denom (X : Polynomial ℚ)) (-(X^24)) := by
  have h : IsCoprime (denom (X : Polynomial ℚ)) X :=
    ⟨1, -(X+2*X^3+X^5+X^7), by unfold denom; ring⟩
  exact (h.pow_right (n := 24)).neg_right

def geom (u : Nat) : Nat → Nat
  | 0 => 0
  | m+1 => geom u m + u^m

private theorem ones (m : Nat) : geom 1 m = m := by induction m <;> simp_all [geom]

def atFour (ms : List Nat) := (ms.map (geom 4)).prod
def allowed (p v : Nat) : Prop :=
  (p=1 ∧ v=1) ∨ (p=2 ∧ v=5) ∨ (p=3 ∧ v=21) ∨ (p=6 ∧ (v=105 ∨ v=1365))

instance (p v : Nat) : Decidable (allowed p v) := by unfold allowed; infer_instance

private theorem evaluate (ms : List Nat) (divides : ms.prod ∣ 6) : allowed ms.prod (atFour ms) := by
  induction ms with
  | nil => decide
  | cons m ms ih =>
    change m * ms.prod ∣ 6 at divides
    have left : m ∣ 6 := (dvd_mul_right m ms.prod).trans divides
    have right : ms.prod ∣ 6 := (dvd_mul_left ms.prod m).trans divides
    have prev := ih right
    have hp := Nat.le_of_dvd (by decide : 0 < 6) right
    have hm := Nat.le_of_dvd (by decide : 0 < 6) left
    have hv : atFour ms ≤ 1365 := by unfold allowed at prev; omega
    have rule : ∀ (m p : Fin 7) (v : Fin 1366), allowed p v → m.val*p.val ∣ 6 →
        allowed (m.val*p.val) (geom 4 m.val * v.val) := by unfold allowed; native_decide
    exact rule ⟨m,by omega⟩ ⟨ms.prod,by omega⟩ ⟨atFour ms,by omega⟩ prev divides

/-- Evaluate a proposed product of even-period blocks at t=1 and t=2. -/
theorem noBlocks : ¬ ∃ ms : List Nat, ∀ t : Nat,
    1+t^2+2*t^4+t^6+t^8 = (ms.map (geom (t^2))).prod := by
  rintro ⟨ms, rep⟩
  have allOnes : geom 1 = id := funext ones
  have e : ms.prod = 6 := by simpa [allOnes] using (rep 1).symm
  have f : atFour ms = 357 := by simpa [atFour] using (rep 2).symm
  have actual := evaluate ms (by rw [e])
  rw [e,f] at actual
  exact (by decide : ¬ allowed 6 357) actual

end Shapiro

open Shapiro Polynomial

theorem counterexample : anchored composition ∧
    (∀ s w j, bit (readParts s w) j = true ↔ ∃ i, bit s i = true ∧ Realizes i w j) ∧
    (∀ v, cap (v+1) = bump (cap v)) ∧
    (∀ w, (∀ x ∈ w, 0 < x) → ∀ s, weight s 0 (encodeParts w) =
      (if bit (readParts s w) 4 then (-1 : Int)^w.length else 0)) ∧
    (∀ n, coeff n = ((cutWords n).map (weight 0 0)).sum) ∧
    (∀ n, coeff n = mass n 0 0 ∧ residual n = if n = 24 then -1 else 0) ∧
    IsCoprime (denom (X : Polynomial ℚ)) (-(X^24)) ∧
    ¬ (∃ ms : List Nat, ∀ t : Nat, 1+t^2+2*t^4+t^6+t^8 = (ms.map (geom (t^2))).prod) := by
  exact ⟨by unfold anchored composition; decide, accepts, cap_succ, partWeight,
    fun n => (counts_mass n 0 0).trans (sumWords n 0 0), fun n =>
    ⟨counts_mass n 0 0, identity n⟩, reduced, noBlocks⟩
