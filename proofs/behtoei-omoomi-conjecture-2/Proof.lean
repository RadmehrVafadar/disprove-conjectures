import Hunt.Rook

open Hunt.Rook

namespace RookFive

def board : List (List (Fin 7)) :=
  [[0,1,2,3,4], [1,3,4,0,6], [2,0,1,6,5], [3,6,0,5,1], [5,2,6,4,0]]

def coloring (v : Cell 5 5) : Fin 7 := board[v.1.val]![v.2.val]!

theorem valid : Locating coloring := by
  unfold Locating Adj
  simp only [Prod.forall, Prod.exists]
  native_decide

def Conjecture : Prop :=
  ∀ m n, (n+4)/2 < m → m ≤ n → IsMinimum m n (n+3)

end RookFive

theorem counterexample :
    (5+4)/2 < 5 ∧ (5 : Nat) ≤ 5 ∧ HasColoring 5 5 7 ∧ ¬ IsMinimum 5 5 8 ∧ ¬ RookFive.Conjecture := by
  have seven : HasColoring 5 5 7 := ⟨RookFive.coloring,RookFive.valid⟩
  have refute : ¬ IsMinimum 5 5 8 := fun h => (by decide : ¬ (8 : Nat) ≤ 7) (h.2 7 seven)
  exact ⟨by decide, by decide, seven, refute, fun h => refute (h 5 5 (by decide) (by decide))⟩
