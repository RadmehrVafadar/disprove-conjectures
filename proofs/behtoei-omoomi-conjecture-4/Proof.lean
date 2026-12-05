import Hunt.Rook
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod

open Finset Hunt.Rook

namespace RookSixtyFour

set_option maxRecDepth 4000

abbrev Index := Fin 64
abbrev Square := Cell 64 64

inductive CompleteWalk : Index → Index → Nat → Prop
  | stay (u) : CompleteWalk u u 0
  | step {u v w l} : u ≠ v → CompleteWalk v w l → CompleteWalk u w (l + 1)

theorem factorConnected (u v : Index) : ∃ l, CompleteWalk u v l := by
  by_cases e : u = v
  · subst v; exact ⟨_, .stay u⟩
  · exact ⟨_, .step e (.stay v)⟩

variable {k : Nat}

def missing (line : Index → Fin k) : Finset (Fin k) := univ \ univ.image line

private theorem fewMissing (line : Index → Fin k) (inj : Function.Injective line)
    (hk : k ≤ 67) : (missing line).card ≤ 3 := by
  rw [missing, card_sdiff_of_subset (subset_univ _), card_image_of_injective _ inj]
  simpa using (show k - 64 ≤ 3 by omega)

def row (c : Square → Fin k) (i : Index) := missing (fun j => c (i, j))
def col (c : Square → Fin k) (j : Index) := missing (fun i => c (i, j))
def pattern (c : Square → Fin k) (v : Square) := row c v.1 ∩ col c v.2

private theorem absent (c : Square → Fin k) (v : Square) (a : Fin k) :
    a ∈ pattern c v ↔ ¬ LineHas c v a := by
  simp [pattern, row, col, missing, LineHas]

private theorem determined {c : Square → Fin k} (h : Locating c) {u v : Square}
    (hp : pattern c u = pattern c v) (hc : c u = c v) : u = v := by
  apply h.2.2 u v
  intro a
  have ha : LineHas c u a ↔ LineHas c v a := by
    have : (¬ LineHas c u a) ↔ (¬ LineHas c v a) := by
      rw [← absent, ← absent, hp]
    exact not_iff_not.mp this
  simp only [code, hc, ha]

def lines (omitted : Index → Finset (Fin k)) (p : Finset (Fin k)) :=
  univ.filter (fun i => p ⊆ omitted i)

private theorem atMostSeven (s : Finset (Fin k)) (h : s.card ≤ 3) :
    (s.powerset.erase ∅).card ≤ 7 := by
  rw [card_erase_of_mem (empty_mem_powerset _), card_powerset]
  have hpow : 2 ^ s.card ≤ 2 ^ 3 := Nat.pow_le_pow_right (by decide) h
  omega

private theorem incidenceBound (omitted : Index → Finset (Fin k))
    (small : ∀ i, (omitted i).card ≤ 3) :
    ∑ p ∈ (univ : Finset (Finset (Fin k))).erase ∅, (lines omitted p).card ≤ 448 := by
  classical
  let pats := (univ : Finset (Finset (Fin k))).erase ∅
  have filterEq (i : Index) :
      pats.filter (fun p => p ⊆ omitted i) = (omitted i).powerset.erase ∅ := by
    ext p
    simp [pats, and_comm]
  calc
    _ = ∑ p ∈ pats, ∑ i : Index, if p ⊆ omitted i then 1 else 0 := by
      apply sum_congr rfl
      intro p _
      rw [← sum_filter]
      simp [lines]
    _ = ∑ i : Index, ∑ p ∈ pats, if p ⊆ omitted i then 1 else 0 := by rw [sum_comm]
    _ = ∑ i : Index, ((omitted i).powerset.erase ∅).card := by
      apply sum_congr rfl
      intro i _
      rw [← sum_filter, filterEq]
      simp
    _ ≤ ∑ _ : Index, 7 := sum_le_sum (fun i _ => atMostSeven _ (small i))
    _ = 448 := by simp

private theorem scalar (a b : Nat) (ha : a ≤ 64) (hb : b ≤ 64) :
    min 67 (a*b) ≤ 4*(a+b) := by
  have test : ∀ x y : Fin 65, min 67 (x.val*y.val) ≤ 4*(x.val+y.val) := by native_decide
  exact test ⟨a, by omega⟩ ⟨b, by omega⟩

private theorem impossible {k : Nat} (hk : k ≤ 67) (c : Square → Fin k) (h : Locating c) :
    False := by
  classical
  have rowInj (i : Index) : Function.Injective (fun j => c (i, j)) := by
    intro j l he
    by_contra hj
    exact h.2.1 (i,j) (i,l) ⟨fun e => hj (congrArg Prod.snd e), Or.inl rfl⟩ he
  have colInj (j : Index) : Function.Injective (fun i => c (i, j)) := by
    intro i l he
    by_contra hi
    exact h.2.1 (i,j) (l,j) ⟨fun e => hi (congrArg Prod.fst e), Or.inr rfl⟩ he
  let group := fun p : Finset (Fin k) => univ.filter (fun v : Square => pattern c v = p)
  have palette (p) : (group p).card ≤ 67 := by
    have bound : (group p).card ≤ (univ : Finset (Fin k)).card :=
      card_le_card_of_injOn c (by intro u _; simp) (by
        intro u hu v hv hc
        have hpu : pattern c u = p := by simpa [group] using hu
        have hpv : pattern c v = p := by simpa [group] using hv
        exact determined h (hpu.trans hpv.symm) hc)
    exact (show (group p).card ≤ k by simpa using bound).trans hk
  have cellBound (p) : (group p).card ≤ 4*((lines (row c) p).card + (lines (col c) p).card) := by
    have inside : group p ⊆ (lines (row c) p) ×ˢ (lines (col c) p) := by
      intro v hv
      have eqn : pattern c v = p := by simpa [group] using hv
      rw [← eqn]
      simp [lines, pattern]
    have prodBound := card_le_card inside
    rw [card_product] at prodBound
    apply (le_min (palette p) prodBound).trans
    exact scalar _ _ (by simpa using (lines (row c) p).card_le_univ)
      (by simpa using (lines (col c) p).card_le_univ)
  let pats := (univ : Finset (Finset (Fin k))).erase ∅
  have size : 4096 = (group ∅).card + ∑ p ∈ pats, (group p).card := by
    have part := card_eq_sum_card_fiberwise (s := (univ : Finset Square))
      (t := (univ : Finset (Finset (Fin k)))) (f := pattern c) (by intro v _; simp)
    have remove := add_sum_erase (univ : Finset (Finset (Fin k)))
      (fun p => (group p).card) (mem_univ (∅ : Finset (Fin k)))
    calc
      4096 = ∑ p, (group p).card := by simpa [group] using part
      _ = _ := remove.symm
  have rest : ∑ p ∈ pats, (group p).card ≤
      4 * ((∑ p ∈ pats, (lines (row c) p).card) + ∑ p ∈ pats, (lines (col c) p).card) := by
    calc
      _ ≤ ∑ p ∈ pats, 4*((lines (row c) p).card + (lines (col c) p).card) :=
        sum_le_sum (fun p _ => cellBound p)
      _ = _ := by rw [← Finset.mul_sum, Finset.sum_add_distrib]
  have rows := incidenceBound (row c) (fun i => fewMissing _ (rowInj i) hk)
  have cols := incidenceBound (col c) (fun j => fewMissing _ (colInj j) hk)
  have emptyBound := palette ∅
  change (∑ p ∈ pats, _) ≤ 448 at rows cols
  omega

def FactorLocating {n q : Nat} (c : Fin n → Fin q) : Prop :=
  Function.Surjective c ∧ (∀ u v, u ≠ v → c u ≠ c v) ∧
    ∀ u v, (∀ a, (if c u = a then 0 else 1 : Nat) = (if c v = a then 0 else 1)) → u = v

theorem completeMinimum : (∃ c : Index → Fin 64, FactorLocating c) ∧
    ∀ k, (∃ c : Index → Fin k, FactorLocating c) → 64 ≤ k := by
  refine ⟨⟨id, Function.surjective_id, fun _ _ => id, ?_⟩, ?_⟩
  · intro u v hv
    by_contra h
    simpa [h, Ne.symm h] using hv u
  · intro k ⟨c, hc⟩
    have hinj : Function.Injective c := fun {u v} eqn => by
      by_contra h
      exact hc.2.1 u v h eqn
    simpa using Fintype.card_le_of_injective c hinj

end RookSixtyFour

open RookSixtyFour

theorem counterexample :
    (∀ u v : Index, ∃ l, CompleteWalk u v l) ∧
    (∀ u v : Square, ∃ l, Walk u v l) ∧
    ((∃ c : Index → Fin 64, FactorLocating c) ∧
      ∀ k, (∃ c : Index → Fin k, FactorLocating c) → 64 ≤ k) ∧
    (∀ k, k ≤ max 64 64 + 3 → ¬ HasColoring 64 64 k) := by
  exact ⟨factorConnected, fun u v => ⟨_, (shortest u v).1⟩,
    completeMinimum, fun _ hk ⟨c, hc⟩ => impossible hk c hc⟩
