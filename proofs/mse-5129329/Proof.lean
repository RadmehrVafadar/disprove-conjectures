import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Nat.Sqrt
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

open Finset

namespace LatticeTown

abbrev Point := ℤ × ℤ
abbrev Config (n : Nat) := Fin n → Point

def squared (p q : Point) : ℕ := ((p.1-q.1)^2 + (p.2-q.2)^2).toNat
noncomputable def dist (p q : Point) := Real.sqrt (squared p q)

def pairs {n} {α : Type*} [AddCommMonoid α] (g : Point → Point → α) (s : Config n) : α :=
  ∑ i : Fin n, ∑ j : Fin n, if i < j then g (s i) (s j) else 0

noncomputable def cost {n} (s : Config n) : ℝ := pairs dist s

def replace {n} (s : Config n) (i : Fin n) (q : Point) : Config n :=
  fun j => if j = i then q else s j

def rectangle (i : Fin 12) : Point := (i.val / 3, i.val % 3)
def cross (i : Fin 12) : Point :=
  [(0,1),(0,2),(1,0),(1,1),(1,2),(1,3),(2,0),(2,1),(2,2),(2,3),(3,1),(3,2)][i.val]!

def lower (p q : Point) := Nat.sqrt (1000000 * squared p q)
def upper (p q : Point) := lower p q + 1

private theorem distBounds (p q : Point) :
    (lower p q : ℝ) ≤ 1000 * dist p q ∧ 1000 * dist p q ≤ (upper p q : ℝ) := by
  let d := squared p q
  let l := Nat.sqrt (1000000*d)
  have h₁ : (l : ℝ)^2 ≤ 1000000 * (d : ℝ) := by
    exact_mod_cast Nat.sqrt_le' (1000000*d)
  have h₂ : 1000000 * (d : ℝ) ≤ (↑(l+1) : ℝ)^2 := by
    exact_mod_cast (Nat.lt_succ_sqrt' (1000000*d)).le
  have sqr : (Real.sqrt (d : ℝ))^2 = (d : ℝ) := Real.sq_sqrt (by positivity)
  change (l : ℝ) ≤ 1000 * Real.sqrt (d : ℝ) ∧ 1000 * Real.sqrt (d : ℝ) ≤ (↑(l+1) : ℝ)
  constructor
  · apply (sq_le_sq₀ (by positivity) (by positivity)).mp
    nlinarith
  · apply (sq_le_sq₀ (by positivity) (by positivity)).mp
    nlinarith

private theorem pairs_mono {n} (s : Config n) (a b : Point → Point → ℝ)
    (h : ∀ i j, a (s i) (s j) ≤ b (s i) (s j)) : pairs a s ≤ pairs b s := by
  apply sum_le_sum; intro i _
  apply sum_le_sum; intro j _
  by_cases hij : i < j <;> simp [hij, h]

private theorem costBounds {n} (s : Config n) :
    ((pairs lower s : ℕ) : ℝ) ≤ 1000 * cost s ∧ 1000 * cost s ≤ ((pairs upper s : ℕ) : ℝ) := by
  have scaled : 1000 * cost s = pairs (fun p q => 1000 * dist p q) s := by
    simp [cost, pairs, Finset.mul_sum, mul_ite]
  rw [scaled]
  have castPairs (f : Point → Point → ℕ) :
      ((pairs f s : ℕ) : ℝ) = pairs (fun p q => (f p q : ℝ)) s := by simp [pairs, apply_ite]
  rw [castPairs, castPairs]
  exact ⟨pairs_mono s _ _ (fun i j => (distBounds (s i) (s j)).1),
    pairs_mono s _ _ (fun i j => (distBounds (s i) (s j)).2)⟩

def clip (lo hi x : ℤ) := max lo (min hi x)
def project (q : Point) : Point := (clip (-1) 4 q.1, clip (-1) 3 q.2)

private theorem clippedSquare {lo hi z : ℤ} (hl : lo ≤ z) (hh : z ≤ hi) (x : ℤ) :
    (clip lo hi x-z)^2 ≤ (x-z)^2 := by
  by_cases a : x < lo
  · have b : x ≤ hi := by omega
    simp only [clip, min_eq_right b, max_eq_left a.le]
    nlinarith [mul_nonneg (show 0 ≤ lo-x by omega) (show 0 ≤ 2*z-lo-x by omega)]
  by_cases b : hi < x
  · have h : lo ≤ hi := by omega
    simp only [clip, min_eq_left b.le, max_eq_right h]
    nlinarith [mul_nonneg (show 0 ≤ x-hi by omega) (show 0 ≤ x+hi-2*z by omega)]
  · simp [clip, min_eq_right (show x ≤ hi by omega), max_eq_right (show lo ≤ x by omega)]

private theorem sites (i : Fin 12) :
    0 ≤ (rectangle i).1 ∧ (rectangle i).1 ≤ 3 ∧ 0 ≤ (rectangle i).2 ∧ (rectangle i).2 ≤ 2 := by
  have allSites : ∀ j : Fin 12, 0 ≤ (rectangle j).1 ∧ (rectangle j).1 ≤ 3 ∧
      0 ≤ (rectangle j).2 ∧ (rectangle j).2 ≤ 2 := by native_decide
  exact allSites i

private theorem distProject (i : Fin 12) (q : Point) :
    dist (project q) (rectangle i) ≤ dist q (rectangle i) := by
  apply Real.sqrt_le_sqrt
  exact_mod_cast Int.toNat_le_toNat (add_le_add
    (clippedSquare (lo := -1) (hi := 4) (z := (rectangle i).1) (by have := sites i; omega)
      (by have := sites i; omega) q.1)
    (clippedSquare (lo := -1) (hi := 3) (z := (rectangle i).2) (by have := sites i; omega)
      (by have := sites i; omega) q.2))

private theorem distComm (p q : Point) : dist p q = dist q p := by
  have eqn : (p.1-q.1)^2 + (p.2-q.2)^2 = (q.1-p.1)^2 + (q.2-p.2)^2 := by ring
  simp only [dist, squared, eqn]

private theorem projectCost (i : Fin 12) (q : Point) :
    cost (replace rectangle i (project q)) ≤ cost (replace rectangle i q) := by
  unfold cost pairs
  apply sum_le_sum; intro j _
  apply sum_le_sum; intro l _
  by_cases ord : j < l
  · simp only [if_pos ord]
    by_cases a : j = i
    · have b : l ≠ i := by omega
      simpa [replace, a, b] using distProject l q
    by_cases b : l = i
    · simpa [replace, a, b, distComm (rectangle j)] using distProject j q
    · simp [replace, a, b]
  · simp [ord]

def border (x : Fin 6) (y : Fin 5) : Point := ((x.val : ℤ)-1, (y.val : ℤ)-1)

private theorem strictlyLocal (i : Fin 12) (q : Point) (out : ∀ j, rectangle j ≠ q) :
    cost rectangle < cost (replace rectangle i q) := by
  have between (lo hi x : ℤ) (lh : lo ≤ hi) : lo ≤ clip lo hi x ∧ clip lo hi x ≤ hi := by
    exact ⟨le_max_left _ _, max_le lh (min_le_left _ _)⟩
  have hx := between (-1) 4 q.1 (by decide)
  have hy := between (-1) 3 q.2 (by decide)
  let x : Fin 6 := ⟨((project q).1+1).toNat, by change (clip (-1) 4 q.1 + 1).toNat < 6; omega⟩
  let y : Fin 5 := ⟨((project q).2+1).toNat, by change (clip (-1) 3 q.2 + 1).toNat < 5; omega⟩
  have eqn : border x y = project q := by
    apply Prod.ext <;> simp [border, project, x, y] <;> omega
  have stillOutside : ∀ j, rectangle j ≠ border x y := by
    intro j e
    rw [eqn] at e
    have hx' := congrArg Prod.fst e
    have hy' := congrArg Prod.snd e
    have bounds := sites j
    simp only [project, clip] at hx' hy'
    apply out j
    apply Prod.ext <;> omega
  have finiteCheck : ∀ (i : Fin 12) (x : Fin 6) (y : Fin 5),
      (∀ j, rectangle j ≠ border x y) →
      pairs upper rectangle < pairs lower (replace rectangle i (border x y)) := by native_decide
  have calcNat := finiteCheck i x y stillOutside
  rw [eqn] at calcNat
  have calcReal : ((pairs upper rectangle : ℕ) : ℝ) <
      ((pairs lower (replace rectangle i (project q)) : ℕ) : ℝ) := by exact_mod_cast calcNat
  have high := (costBounds rectangle).2
  have low := (costBounds (replace rectangle i (project q))).1
  have reduced := projectCost i q
  linarith

def DescentConjecture : Prop := ∀ (n : Nat) (s : Config n), 0 < n → Function.Injective s →
  (∃ t : Config n, Function.Injective t ∧ cost t < cost s) →
  ∃ (i : Fin n) (q : Point), (∀ j, s j ≠ q) ∧ cost (replace s i q) < cost s

end LatticeTown

open LatticeTown

theorem counterexample : Function.Injective rectangle ∧ Function.Injective cross ∧
    cost cross < cost rectangle ∧
    (∀ i q, (∀ j, rectangle j ≠ q) → cost rectangle < cost (replace rectangle i q)) ∧
    ¬ DescentConjecture := by
  have ir : Function.Injective rectangle := by unfold Function.Injective; native_decide
  have ic : Function.Injective cross := by unfold Function.Injective; native_decide
  have exactGap : pairs upper cross < pairs lower rectangle := by native_decide
  have realGap : ((pairs upper cross : ℕ) : ℝ) < ((pairs lower rectangle : ℕ) : ℝ) := by
    exact_mod_cast exactGap
  have gap : cost cross < cost rectangle := by
    have upper := (costBounds cross).2
    have lower := (costBounds rectangle).1
    linarith
  refine ⟨ir, ic, gap, strictlyLocal, ?_⟩
  intro h
  obtain ⟨i,q,out,improves⟩ := h 12 rectangle (by decide) ir ⟨cross,ic,gap⟩
  exact (not_lt_of_gt (strictlyLocal i q out)) improves
