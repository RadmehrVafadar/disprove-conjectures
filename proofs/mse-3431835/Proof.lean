import Std

namespace OrthantEllipsoid

open Std Lean.Grind

-- All arithmetic below works in any linearly ordered field, including the reals.
variable {F : Type} [Field F] [LE F] [LT F] [LawfulOrderLT F] [IsLinearOrder F] [OrderedRing F]

inductive Axis | a | b | c | d deriving DecidableEq, Repr
open Axis
abbrev Vector (K : Type) := Axis → K
abbrev Matrix (K : Type) := Axis → Axis → K

def dot (u v : Vector F) := u a*v a + u b*v b + u c*v c + u d*v d
def quadratic (A : Matrix F) (v : Vector F) := dot v (fun i => dot (A i) v)

def Correlation (A : Matrix F) : Prop :=
  (∀ i j, A i j = A j i) ∧ (∀ i, A i i = 1) ∧
    ∀ v, (∃ i, v i ≠ 0) → 0 < quadratic A v

def matrix (i j : Axis) : F :=
  if i = j then 1 else if i = d ∨ j = d then 0 else -(1/3)

theorem admissible : Correlation (matrix : Matrix F) := by
  refine ⟨?_, ?_, ?_⟩
  · intro i j; cases i <;> cases j <;> rfl
  · intro i; simp [matrix]
  · intro v nonzero
    have form : 3 * quadratic matrix v =
        v a^2 + v b^2 + v c^2 + (v a-v b)^2 + (v a-v c)^2 + (v b-v c)^2 + 3*v d^2 := by
      simp [quadratic, dot, matrix]
      grind
    have ha := OrderedRing.sq_nonneg (a := v a)
    have hb := OrderedRing.sq_nonneg (a := v b)
    have hc := OrderedRing.sq_nonneg (a := v c)
    have hd := OrderedRing.sq_nonneg (a := v d)
    have hab := OrderedRing.sq_nonneg (a := v a-v b)
    have hac := OrderedRing.sq_nonneg (a := v a-v c)
    have hbc := OrderedRing.sq_nonneg (a := v b-v c)
    obtain ⟨i,hi⟩ := nonzero
    have positive := OrderedRing.sq_pos hi
    cases i <;> grind

def signed (s : Bool) (x : F) : F := if s then x else -x

/-- Numerators in a chosen orthant, divided by a common denominator of 23. -/
def point (s : Vector Bool) (i : Axis) : F :=
  let z : F := match i with
    | a => if s a = s b ∨ s a = s c then 72 else 24
    | b => if s a = s b then 48 else if s b = s c then 72 else 24
    | c => if s a = s b then 24 else 48
    | d => if s a = s b ∧ s b = s c then 68 else 28
  signed (s i) (z/23)

def beyond (s : Vector Bool) (v : Vector F) : Prop :=
  ∀ i, if s i then 1 < v i else v i < -1

def eligible (s : Vector Bool) (v : Vector F) : Prop :=
  ∀ i, if s i then 1 ≤ v i else v i ≤ -1

theorem rationalPoints (s : Vector Bool) :
    beyond s (point s : Vector F) ∧ quadratic matrix (point s : Vector F) = 16 ∧
    16 < dot (point s : Vector F) (point s) := by
  have scale : (529 : F) * (23 : F)⁻¹^2 = 1 := by
    have cancel : (23 : F)*(23 : F)⁻¹ = 1 := by grind
    have squared := congrArg (fun x : F => x*x) cancel
    grind
  cases ha : s a <;> cases hb : s b <;> cases hc : s c <;> cases hd : s d <;>
    refine ⟨?_, ?_, ?_⟩
  all_goals first
    | intro i; cases i <;> simp [point, signed, ha, hb, hc, hd] <;> grind
    | simp [quadratic, dot, matrix, point, signed, ha, hb, hc, hd] <;> grind

def OrthantConjecture (K : Type) [Field K] [LE K] [LT K] : Prop :=
  ∀ A : Matrix K, Correlation A → ∃ s : Vector Bool, ∀ x : Vector K,
    eligible s x → quadratic A x = 16 → dot x x ≤ 16

end OrthantEllipsoid

open Std Lean.Grind OrthantEllipsoid

theorem counterexample (F : Type) [Field F] [LE F] [LT F] [LawfulOrderLT F]
    [IsLinearOrder F] [OrderedRing F] :
    Correlation (matrix : Matrix F) ∧
    (∀ s, beyond s (point s : Vector F) ∧ quadratic matrix (point s : Vector F) = 16 ∧
      16 < dot (point s : Vector F) (point s)) ∧ ¬ OrthantConjecture F := by
  refine ⟨admissible, rationalPoints, ?_⟩
  intro h
  obtain ⟨s, good⟩ := h matrix admissible
  obtain ⟨strict, eqn, large⟩ := rationalPoints (F := F) s
  have usable : eligible s (point s : Vector F) := by
    intro i
    have hx := strict i
    cases e : s i <;> simp [e] at hx ⊢ <;> exact Std.le_of_lt hx
  have upper := good _ usable eqn
  grind
