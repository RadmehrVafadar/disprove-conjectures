import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

open Set Filter
open scoped Topology

namespace Sottocornola

noncomputable def r : ℝ := 1 / 5
noncomputable def left (x : ℝ) := 1 - 25 / 9 * x ^ 2
noncomputable def right (x : ℝ) := 10 / 9 * (1 - x)
noncomputable def f (x : ℝ) := if x ≤ r then left x else right x
noncomputable def slope (x : ℝ) := if x ≤ r then -(50 / 9) * x else -(10 / 9)

private theorem leftDeriv (x : ℝ) : HasDerivAt left (-(50 / 9) * x) x := by
  convert (hasDerivAt_const x (1 : ℝ)).sub
    (((hasDerivAt_id x).fun_pow 2).const_mul (25 / 9 : ℝ)) using 1
  simp
  ring

private theorem rightDeriv (x : ℝ) : HasDerivAt right (-(10 / 9)) x := by
  convert ((hasDerivAt_const x (1 : ℝ)).sub (hasDerivAt_id x)).const_mul (10 / 9 : ℝ)
    using 1
  simp

private theorem rightSide {x : ℝ} (hx : r ≤ x) : f x = right x := by
  rcases hx.eq_or_lt with h | h
  · subst x
    norm_num [f, left, right, r]
  · simp [f, not_le.mpr h]

theorem derivative (x : ℝ) : HasDerivAt f (slope x) x := by
  rcases lt_trichotomy x r with hx | hx | hx
  · rw [slope, if_pos hx.le]
    apply (leftDeriv x).congr_of_eventuallyEq
    filter_upwards [Iio_mem_nhds hx] with y hy using if_pos (le_of_lt hy)
  · subst x
    have dl : HasDerivWithinAt f (-(10 / 9)) (Iic r) r := by
      have h := (leftDeriv r).hasDerivWithinAt (s := Iic r)
      have e : -(50 / 9) * r = -(10 / 9 : ℝ) := by norm_num [r]
      rw [e] at h
      exact h.congr_of_mem (fun _ hy => if_pos hy) (by simp)
    have dr : HasDerivWithinAt f (-(10 / 9)) (Ici r) r :=
      (rightDeriv r).hasDerivWithinAt.congr_of_mem (fun _ hy => rightSide hy) (by simp)
    have h := dl.union dr
    rw [Iic_union_Ici, hasDerivWithinAt_univ] at h
    convert h using 1
    norm_num [slope, r]
  · rw [slope, if_neg (not_le.mpr hx)]
    apply (rightDeriv x).congr_of_eventuallyEq
    filter_upwards [Ioi_mem_nhds hx] with y hy using rightSide (le_of_lt hy)

theorem decreasing : StrictAntiOn f (Icc 0 1) := by
  intro x hx y hy hxy
  rcases hx with ⟨hx, _⟩
  rcases hy with ⟨hy, _⟩
  by_cases h : y ≤ r
  · simp only [f, if_pos h, if_pos (le_trans hxy.le h), left]
    nlinarith [sq_lt_sq' (by linarith : -y < x) hxy]
  · by_cases hx' : x ≤ r
    · rw [f, if_neg h, f, if_pos hx']
      have hsq := mul_nonneg (sub_nonneg.mpr hx') (by linarith [show 0 < r by norm_num [r]] : 0 ≤ r + x)
      dsimp [left, right, r] at *
      nlinarith
    · simp only [f, if_neg h, if_neg hx', right]
      linarith

noncomputable def G (x y : ℝ) :=
  (f x - x * deriv f x) * (f y - y * deriv f y) - 2*x*y*deriv f x*deriv f y

private theorem symmG (x y : ℝ) : G x y = G y x := by unfold G; ring

private theorem sides {y : ℝ} (hy : y ∈ Icc (0 : ℝ) 1) :
    G 0 y ≤ 10 / 9 ∧ G 1 y ≤ 10 / 9 := by
  obtain ⟨hy0, hy1⟩ := hy
  unfold G
  simp only [(derivative _).deriv]
  by_cases h : y ≤ r
  · have hsq := mul_nonneg (sub_nonneg.mpr h) (by linarith [show 0 < r by norm_num [r]] : 0 ≤ r + y)
    unfold r at h hsq
    norm_num [f, slope, left, right, h, r] at *
    constructor <;> nlinarith [sq_nonneg y]
  · norm_num [f, slope, left, right, r, show ¬ y ≤ 1 / 5 from h]
    change ¬ y ≤ 1 / 5 at h
    constructor <;> linarith

def Boundary (x y : ℝ) : Prop := x ∈ Icc (0 : ℝ) 1 ∧ y ∈ Icc (0 : ℝ) 1 ∧
  (x = 0 ∨ x = 1 ∨ y = 0 ∨ y = 1)

theorem boundaryBound {x y : ℝ} (h : Boundary x y) : G x y ≤ 10 / 9 := by
  obtain ⟨hx, hy, e | e | e | e⟩ := h
  · subst x; exact (sides hy).1
  · subst x; exact (sides hy).2
  · subst y; rw [symmG]; exact (sides hx).1
  · subst y; rw [symmG]; exact (sides hx).2

end Sottocornola

open Sottocornola

/-- This globally differentiable extension has the required endpoint values and is
    strictly decreasing on the interval. One interior value exceeds every boundary value. -/
theorem counterexample : Differentiable ℝ f ∧ StrictAntiOn f (Icc 0 1) ∧
    f 0 = 1 ∧ f 1 = 0 ∧ r ∈ Ioo (0 : ℝ) 1 ∧ G r r = 92 / 81 ∧
    G 0 r = 10 / 9 ∧ ∀ x y, Boundary x y → G x y < G r r := by
  have atR : G r r = 92 / 81 := by
    norm_num [G, (derivative _).deriv, f, slope, left, r]
  refine ⟨fun x => (derivative x).differentiableAt, decreasing, ?_, ?_, ?_, atR, ?_, ?_⟩
  · norm_num [f, left, r]
  · norm_num [f, right, r]
  · constructor <;> norm_num [r]
  · norm_num [G, (derivative _).deriv, f, slope, left, r]
  · intro x y h
    linarith [boundaryBound h]
