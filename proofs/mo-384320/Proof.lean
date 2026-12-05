import Std

namespace IntegerOrbits

structure Row where
  a : Int
  b : Int
  c : Int
  d : Int

def input (r : Row) (n : Nat) : Int := r.a + r.b*n
def output (r : Row) (n : Nat) : Int := r.c + r.d*n

def iterate (f : Int → Int) : Nat → Int → Int
  | 0, x => x
  | k+1, x => f (iterate f k x)

/-- A set of integers is finite exactly when some finite list covers it. -/
def finiteOrbit (f : Int → Int) (x : Int) : Prop :=
  ∃ support : List Int, ∀ k, iterate f k x ∈ support

/-- For b ≠ d, the strict product inequality is equivalent to positivity
    of the rational quotient (a-c)/(b-d). -/
def hypotheses {I : Type} (r : I → Row) (f : Int → Int) : Prop :=
  (∀ x : Int, ∃ i n, x = input (r i) n) ∧
  (∀ y : Int, ∃ i n, y = output (r i) n) ∧
  (∀ i n, f (input (r i) n) = output (r i) n) ∧
  (∀ i, 0 ≤ (r i).a*(r i).b ∧ 0 ≤ (r i).c*(r i).d ∧
    ((r i).b ≠ (r i).d → 0 < ((r i).a-(r i).c)*((r i).b-(r i).d))) ∧
  ∀ i, finiteOrbit f (r i).a

inductive Branch where
  | negSeven | negThree | negOne | even | positive

def rows : Branch → Row
  | .negSeven => ⟨-7,-8,-5,-8⟩
  | .negThree => ⟨-3,-8,-2,-2⟩
  | .negOne => ⟨-1,-4,0,1⟩
  | .even => ⟨0,-2,-3,-4⟩
  | .positive => ⟨1,1,-1,-8⟩

def f (x : Int) : Int :=
  if 0 < x then 7-8*x
  else if x%2 = 0 then 2*x-3
  else if x%4 = 3 then (-1-x)/4
  else if x%8 = 1 then x+2
  else (x+3)/4-2

def inverse (y : Int) : Int :=
  if 0 ≤ y then -1-4*y
  else if y%2 = 0 then 4*y+5
  else if y%4 = 1 then (y+3)/2
  else if y%8 = 3 then y-2
  else (7-y)/8

private theorem alongRows (i : Branch) (n : Nat) : f (input (rows i) n) = output (rows i) n := by
  cases i <;> simp only [rows, input, output, f] <;> repeat' split <;> omega

private theorem backRows (i : Branch) (n : Nat) : inverse (output (rows i) n) = input (rows i) n := by
  cases i <;> simp only [rows, input, output, inverse] <;> repeat' split <;> omega

private theorem inputsCover (x : Int) : ∃ i n, x = input (rows i) n := by
  by_cases hp : 0 < x
  · exact ⟨.positive, (x-1).toNat, by simp only [rows, input]; omega⟩
  by_cases he : x%2 = 0
  · exact ⟨.even, (-x/2).toNat, by simp only [rows, input]; omega⟩
  by_cases h4 : x%4 = 3
  · exact ⟨.negOne, ((-1-x)/4).toNat, by simp only [rows, input]; omega⟩
  by_cases h8 : x%8 = 1
  · exact ⟨.negSeven, ((-7-x)/8).toNat, by simp only [rows, input]; omega⟩
  · exact ⟨.negThree, ((-3-x)/8).toNat, by simp only [rows, input]; omega⟩

private theorem outputsCover (y : Int) : ∃ i n, y = output (rows i) n := by
  by_cases hp : 0 ≤ y
  · exact ⟨.negOne, y.toNat, by simp only [rows, output]; omega⟩
  by_cases he : y%2 = 0
  · exact ⟨.negThree, ((-2-y)/2).toNat, by simp only [rows, output]; omega⟩
  by_cases h4 : y%4 = 1
  · exact ⟨.even, ((-3-y)/4).toNat, by simp only [rows, output]; omega⟩
  by_cases h8 : y%8 = 3
  · exact ⟨.negSeven, ((-5-y)/8).toNat, by simp only [rows, output]; omega⟩
  · exact ⟨.positive, ((-1-y)/8).toNat, by simp only [rows, output]; omega⟩

private def cycle : List Int := [1,-1,0,-3,-2,-7,-5]

private theorem staysOnCycle {x : Int} (hx : x ∈ cycle) : f x ∈ cycle := by
  simp [cycle] at hx
  rcases hx with h|h|h|h|h|h|h <;> subst x <;> decide

private theorem heads (i : Branch) : finiteOrbit f (rows i).a := by
  refine ⟨cycle, ?_⟩
  intro k
  induction k with
  | zero => cases i <;> decide
  | succ k ih => exact staysOnCycle ih

private theorem twoSteps {x : Int} (hx : 0 < x) : f (f x) = 2*x-2 := by
  rw [show f x = 7-8*x by simp [f,hx]]
  simp only [f]
  repeat' split <;> omega

theorem orbitFormula (k : Nat) : iterate f (2*k) 3 = 2+((2^k : Nat) : Int) := by
  induction k with
  | zero => decide
  | succ k ih =>
    rw [show 2*(k+1) = 2*k+1+1 by omega]
    simp only [iterate, ih]
    have pos (t : Nat) : (0 : Int) < 2+(t : Int) := by omega
    rw [twoSteps (pos (2^k)), Nat.pow_succ, Int.natCast_mul]
    omega

private theorem growth (k : Nat) : k+1 ≤ 2^k := by
  induction k with
  | zero => decide
  | succ k ih => rw [Nat.pow_succ]; omega

private theorem listBound (s : List Int) : ∃ b : Int, ∀ x ∈ s, x ≤ b := by
  induction s with
  | nil => exact ⟨0, by simp⟩
  | cons a s ih =>
    obtain ⟨b, bound⟩ := ih
    refine ⟨max a b, ?_⟩
    intro x hx
    rcases List.mem_cons.mp hx with rfl | mem
    · omega
    · have h := bound x mem
      omega

private theorem escapes : ¬ finiteOrbit f 3 := by
  intro ⟨s, contained⟩
  obtain ⟨b, bound⟩ := listBound s
  have upper := bound _ (contained (2*b.toNat))
  rw [orbitFormula] at upper
  have lower := growth b.toNat
  omega

end IntegerOrbits

open IntegerOrbits

theorem counterexample :
    hypotheses rows f ∧ (∀ x, inverse (f x) = x) ∧ (∀ y, f (inverse y) = y) ∧
    ¬ finiteOrbit f 3 ∧
    ¬ (∀ (I : Type) (r : I → Row) (g : Int → Int), hypotheses r g → ∀ x, finiteOrbit g x) := by
  have good : hypotheses rows f := ⟨IntegerOrbits.inputsCover, IntegerOrbits.outputsCover,
    IntegerOrbits.alongRows, by intro i; cases i <;> decide, IntegerOrbits.heads⟩
  refine ⟨good, ?_, ?_, IntegerOrbits.escapes, fun h => IntegerOrbits.escapes (h _ _ _ good 3)⟩
  · intro x
    obtain ⟨i,n,rfl⟩ := IntegerOrbits.inputsCover x
    rw [IntegerOrbits.alongRows, IntegerOrbits.backRows]
  · intro y
    obtain ⟨i,n,rfl⟩ := IntegerOrbits.outputsCover y
    rw [IntegerOrbits.backRows, IntegerOrbits.alongRows]
