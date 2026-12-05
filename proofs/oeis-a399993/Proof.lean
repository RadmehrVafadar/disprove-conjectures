import Std.Tactic

namespace A399993

/-- Positive divisors of r² occur in pairs (d, r²/d), one below r and
    one above r. The unique unpaired positive divisor is r itself. -/
def squareDivisors (r : Nat) : Nat := Id.run do
  if r == 0 then return 0
  let sq := r*r
  let mut count := 1
  for d in [1:r] do
    if sq % d == 0 then count := count + 2
  return count

def scale (n m : Nat) : Bool :=
  m > 0 && Nat.gcd m (7*13*17) == 1 && squareDivisors m == 2*n-1

def admissible (n a b c : Nat) : Prop :=
  0 < a ∧ a < b ∧ b < c ∧ a*a + c*c = 2*(b*b) ∧
  squareDivisors a = 6*n-3 ∧ squareDivisors b = 6*n-3 ∧ squareDivisors c = 6*n-3

/-- The proposed square (13m)² is an admissible minimum, with m the least scale. -/
def formula (n : Nat) : Prop :=
  ∃ m, scale n m = true ∧ (∀ k, scale n k = true → m ≤ k) ∧
    (∃ a c, admissible n a (13*m) c) ∧
    (∀ a b c, admissible n a b c → (13*m)*(13*m) ≤ b*b)

private theorem witness : admissible 365 240240 583440 789360 := by
  unfold admissible
  native_decide

private theorem noSmallerScale :
    (List.range 50160).all (fun m => !(scale 365 m)) = true := by native_decide

theorem refutation : ¬ formula 365 := by
  rintro ⟨m, hm, _, _, hleast⟩
  have lower : 50160 ≤ m := by
    by_cases small : m < 50160
    · have h := List.all_eq_true.mp noSmallerScale m (List.mem_range.mpr small)
      simp [hm] at h
    · omega
  have hroot : 13*50160 ≤ 13*m := by omega
  have hsq := Nat.mul_le_mul hroot hroot
  have hleast' := hleast 240240 583440 789360 witness
  omega

end A399993

theorem counterexample : 0 < (365 : Nat) ∧
    A399993.admissible 365 240240 583440 789360 ∧ ¬ A399993.formula 365 :=
  ⟨by decide, A399993.witness, A399993.refutation⟩
