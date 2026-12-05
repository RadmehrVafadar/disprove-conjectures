import Std

namespace Hunt.Rook

abbrev Cell (m n : Nat) := Fin m × Fin n

def Adj {m n} (u v : Cell m n) : Prop := u ≠ v ∧ (u.1 = v.1 ∨ u.2 = v.2)

def distance {m n} (u v : Cell m n) : Nat :=
  if u = v then 0 else if u.1 = v.1 ∨ u.2 = v.2 then 1 else 2

inductive Walk {m n} : Cell m n → Cell m n → Nat → Prop
  | stay (u) : Walk u u 0
  | step {u v w l} : Adj u v → Walk v w l → Walk u w (l+1)

theorem shortest {m n} (u v : Cell m n) :
    Walk u v (distance u v) ∧ ∀ l, Walk u v l → distance u v ≤ l := by
  constructor
  · by_cases same : u = v
    · subst v; simpa [distance] using Walk.stay u
    · by_cases line : u.1 = v.1 ∨ u.2 = v.2
      · simpa [distance, same, line] using Walk.step ⟨same,line⟩ (Walk.stay v)
      · let w : Cell m n := (u.1,v.2)
        have first : Adj u w := ⟨fun e => line (.inr (by simpa [w] using congrArg Prod.snd e)), .inl rfl⟩
        have last : Adj w v := ⟨fun e => line (.inl (by simpa [w] using congrArg Prod.fst e)), .inr rfl⟩
        simpa [distance, same, line] using Walk.step first (Walk.step last (Walk.stay v))
  · intro l h
    match l, h with
    | 0, .stay _ => simp [distance]
    | 1, .step edge (.stay _) => simp [distance, edge.1, edge.2]
    | _+2, _ => unfold distance; split <;> first | omega | split <;> omega

def LineHas {m n k} (c : Cell m n → Fin k) (v : Cell m n) (a : Fin k) : Prop :=
  (∃ j, c (v.1,j) = a) ∨ ∃ i, c (i,v.2) = a

instance {m n k} (c : Cell m n → Fin k) (v : Cell m n) (a : Fin k) :
    Decidable (LineHas c v a) := by unfold LineHas; infer_instance

def code {m n k} (c : Cell m n → Fin k) (v : Cell m n) (a : Fin k) : Nat :=
  if c v = a then 0 else if LineHas c v a then 1 else 2

/-- The computed code is attained and is the minimum graph distance to the color class. -/
theorem code_minimum {m n k} {c : Cell m n → Fin k} (v : Cell m n) (a : Fin k)
    (used : ∃ w, c w = a) :
    (∃ w, c w = a ∧ distance v w = code c v a) ∧
    ∀ w, c w = a → code c v a ≤ distance v w := by
  by_cases atV : c v = a
  · exact ⟨⟨v,atV,by simp [distance, code, atV]⟩, by simp [code, atV]⟩
  have diff : ∀ w, c w = a → v ≠ w := fun w hw e => atV (e ▸ hw)
  have incident : ∀ w, c w = a → v.1 = w.1 ∨ v.2 = w.2 → LineHas c v a := by
    rintro ⟨i,j⟩ hw (hi | hj)
    · exact .inl ⟨j,by simpa [hi] using hw⟩
    · exact .inr ⟨i,by simpa [hj] using hw⟩
  by_cases h : LineHas c v a
  · constructor
    · rcases h with ⟨j,hj⟩ | ⟨i,hi⟩
      · refine ⟨(v.1,j),hj,?_⟩
        have line : LineHas c v a := .inl ⟨j,hj⟩
        simp [distance, diff _ hj, code, atV, line]
      · refine ⟨(i,v.2),hi,?_⟩
        have line : LineHas c v a := .inr ⟨i,hi⟩
        simp [distance, diff _ hi, code, atV, line]
    · intro w hw
      simp only [code, atV, h, if_false, if_true, distance, diff _ hw]
      split <;> decide
  · have allFar : ∀ w, c w = a → distance v w = 2 := by
      intro w hw
      have apart : ¬(v.1 = w.1 ∨ v.2 = w.2) := fun e => h (incident _ hw e)
      simp [distance, diff _ hw, apart]
    obtain ⟨w, hw⟩ := used
    exact ⟨⟨w,hw,by simp [allFar _ hw, code, atV, h]⟩,
      fun z hz => by simp [allFar _ hz, code, atV, h]⟩

def Locating {m n k} (c : Cell m n → Fin k) : Prop :=
  (∀ a, ∃ v, c v = a) ∧ (∀ u v, Adj u v → c u ≠ c v) ∧
    ∀ u v, (∀ a, code c u a = code c v a) → u = v

def HasColoring (m n k : Nat) : Prop := ∃ c : Cell m n → Fin k, Locating c

def IsMinimum (m n k : Nat) : Prop :=
  HasColoring m n k ∧ ∀ j, HasColoring m n j → k ≤ j

end Hunt.Rook
