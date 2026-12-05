import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Tactic.NormNum

namespace Delanoy

/-- The two entries at time t have indices t+1 and t+2 in the question. -/
def orbit {F : Type*} [Field F] (x : F) : Nat → F × F
  | 0 => (2, x)
  | t+1 =>
    let p := orbit x t
    (p.2, 1 / p.1 + 1 / p.2)

noncomputable def f (x : ℝ) : Nat → ℝ
  | 0 => 0
  | 1 => 2
  | t+2 => (orbit x t).2

def Conjecture : Prop := ∀ n, 2 ≤ n → ∀ x : ℝ, 7/6 ≤ x → x ≤ 3/2 →
  min (f (7/6) n) (f (3/2) n) ≤ f x n

def scale : Nat := 10^36
abbrev Interval := Nat × Nat
def value (n : Nat) : ℚ := n / (scale : ℚ)
def Inside (s : Interval) (x : ℚ) := value s.1 ≤ x ∧ x ≤ value s.2
def ceilDiv (a b : Nat) := (a + b - 1) / b

def next (s t : Interval) : Interval :=
  (scale^2 * (s.2+t.2) / (s.2*t.2), ceilDiv (scale^2 * (s.1+t.1)) (s.1*t.1))

def boxes (a b : Nat) : Nat → Interval × Interval
  | 0 => ((2*scale,2*scale), (a*scale/b, ceilDiv (a*scale) b))
  | t+1 =>
    let p := boxes a b t
    (p.2, next p.1 p.2)

def StepOK (s t u : Interval) : Prop :=
  0 < value s.1 ∧ 0 < value t.1 ∧
  value u.1 ≤ 1/value s.2 + 1/value t.2 ∧
  1/value s.1 + 1/value t.1 ≤ value u.2

private theorem stepSound {s t u : Interval} {x y : ℚ}
    (check : StepOK s t u) (hx : Inside s x) (hy : Inside t y) :
    Inside u (1/x + 1/y) := by
  obtain ⟨hs,ht,lo,hi⟩ := check
  exact ⟨lo.trans (add_le_add (one_div_le_one_div_of_le (hs.trans_le hx.1) hx.2)
      (one_div_le_one_div_of_le (ht.trans_le hy.1) hy.2)),
    (add_le_add (one_div_le_one_div_of_le hs hx.1) (one_div_le_one_div_of_le ht hy.1)).trans hi⟩

def Certificate (a b : Nat) : Prop :=
  Inside (boxes a b 0).1 2 ∧ Inside (boxes a b 0).2 (a/(b : ℚ)) ∧
  ∀ i : Fin 181, StepOK (boxes a b i).1 (boxes a b i).2 (boxes a b (i.val+1)).2

private theorem enclosed (a b : Nat) (ok : Certificate a b) (t : Nat) (ht : t ≤ 181) :
    Inside (boxes a b t).1 (orbit (a/(b : ℚ)) t).1 ∧
    Inside (boxes a b t).2 (orbit (a/(b : ℚ)) t).2 := by
  induction t with
  | zero => exact ⟨ok.1, ok.2.1⟩
  | succ t ih =>
    obtain ⟨prev, current⟩ := ih (by omega)
    exact ⟨current, stepSound (ok.2.2 ⟨t, by omega⟩) prev current⟩

private theorem castOrbit (x : ℚ) (t : Nat) :
    (((orbit x t).1 : ℝ) = (orbit (x : ℝ) t).1) ∧
    (((orbit x t).2 : ℝ) = (orbit (x : ℝ) t).2) := by
  induction t with
  | zero => simp [orbit]
  | succ t ih => simp [orbit, ih.1, ih.2]

theorem belowBoth : f (5/4) 183 < f (7/6) 183 ∧ f (5/4) 183 < f (3/2) 183 := by
  have certs : Certificate 7 6 ∧ Certificate 5 4 ∧ Certificate 3 2 := by
    unfold Certificate Inside StepOK
    native_decide
  have sep : value (boxes 5 4 181).2.2 < value (boxes 7 6 181).2.1 ∧
      value (boxes 5 4 181).2.2 < value (boxes 3 2 181).2.1 := by native_decide
  have left := (enclosed 7 6 certs.1 181 (by decide)).2.1
  have mid := (enclosed 5 4 certs.2.1 181 (by decide)).2.2
  have right := (enclosed 3 2 certs.2.2 181 (by decide)).2.1
  have a := (mid.trans_lt sep.1).trans_le left
  have b := (mid.trans_lt sep.2).trans_le right
  have castlt (x y : ℚ) (h : (orbit x 181).2 < (orbit y 181).2) :
      f (x : ℝ) 183 < f (y : ℝ) 183 := by
    change (orbit (x : ℝ) 181).2 < (orbit (y : ℝ) 181).2
    rw [← (castOrbit x 181).2, ← (castOrbit y 181).2]
    exact_mod_cast h
  simpa using And.intro (castlt _ _ a) (castlt _ _ b)

end Delanoy

open Delanoy

theorem counterexample : (7/6 : ℝ) < 5/4 ∧ (5/4 : ℝ) < 3/2 ∧
    f (5/4) 183 < min (f (7/6) 183) (f (3/2) 183) ∧ ¬ Conjecture := by
  have lower : (7/6 : ℝ) < 5/4 := by norm_num
  have upper : (5/4 : ℝ) < 3/2 := by norm_num
  have violated := lt_min belowBoth.1 belowBoth.2
  exact ⟨lower, upper, violated, fun h => (not_le_of_gt violated)
    (h 183 (by decide) _ lower.le upper.le)⟩
