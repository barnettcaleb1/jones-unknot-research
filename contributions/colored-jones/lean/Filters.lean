import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Ring
import Mathlib.Algebra.BigOperators.Group.List.Basic

/-! Transfer a scalar recurrence through an arbitrary finite shift filter.
An input sequence can be restricted to the nonnegative indices starting at
any fixed integer. The paper treats a vector sequence one coordinate at a time. -/

namespace Jones.Filters

variable {F : Type} [Field F] {m d : ℕ}

def shiftSum (p : Fin m → F) (x : ℕ → F) (j : ℕ) : F :=
  ∑ i, p i * x (j+i.val)

def freq (a : F) (x : ℕ → F) (j : ℕ) : F := a^j * x j

def scale (z : F) (p : Fin m → F) (i : Fin m) : F := p i * z^i.val

theorem commute (p : Fin m → F) (r : Fin d → F) (x : ℕ → F) :
    shiftSum p (shiftSum r x) = shiftSum r (shiftSum p x) := by
  funext j
  simp only [shiftSum, Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro k _
  rw [Nat.add_right_comm]
  ring

theorem through (a z : F) (r : Fin m → F) (x : ℕ → F) :
    shiftSum (scale z r) (freq a x) = freq a (shiftSum (scale (a*z) r) x) := by
  funext j
  simp only [shiftSum, freq, scale, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro k _
  rw [pow_add, mul_pow]
  ring

def chain (a : F) (r : Fin m → F) : List F → (ℕ → F) → (ℕ → F)
  | [], x => x
  | b :: l, x => shiftSum (scale (a*b⁻¹) r) (chain a r l x)

theorem slide (a : F) (r : Fin m → F) (l : List F) (x : ℕ → F) :
    chain 1 r l (freq a x) = freq a (chain a r l x) := by
  induction l with
  | nil => rfl
  | cons b l ih => rw [chain, ih, chain, one_mul, through]

theorem across (a : F) (r : Fin m → F) (l : List F) (x : ℕ → F) (p : Fin d → F) :
    chain a r l (shiftSum p x) = shiftSum p (chain a r l x) := by
  induction l with
  | nil => rfl
  | cons b l ih => rw [chain, ih, chain, commute]

variable [DecidableEq F]

theorem extract (a : F) (r : Fin m → F) (l : List F) (x : ℕ → F)
    (nz : a ≠ 0) (mem : a ∈ l) :
    chain a r l x = chain a r (l.erase a) (shiftSum r x) := by
  induction l with
  | nil => simp at mem
  | cons b l ih =>
    by_cases h : b = a
    · subst b
      have hs : scale (a*a⁻¹) r = r := by ext; simp [scale, nz]
      rw [chain, hs, List.erase_cons_head, across]
    · rw [List.erase_cons_tail (by simpa using h), chain, chain]
      rw [ih (by simpa [Ne.symm h] using mem)]

def rowSum (p : F → Fin d → F) (x : ℕ → F) (l : List F) : ℕ → F :=
  (l.map (fun a ↦ freq a (shiftSum (p a) x))).sum

omit [DecidableEq F] in
theorem distributes (r : Fin m → F) (l : List F) (x y : ℕ → F) :
    chain 1 r l (x+y) = chain 1 r l x + chain 1 r l y := by
  induction l with
  | nil => rfl
  | cons b l ih =>
    rw [chain, ih, chain, chain]
    ext
    simp [shiftSum, mul_add, Finset.sum_add_distrib]

omit [DecidableEq F] in
theorem chain_zero (r : Fin m → F) (l : List F) : chain 1 r l 0 = 0 := by
  induction l with
  | nil => rfl
  | cons b l ih =>
    rw [chain, ih]
    ext
    simp [shiftSum]

/-- Each transformed row omits its own frequency, so uses only g-1 factors. -/
theorem transfer (p : F → Fin d → F) (r : Fin m → F) (x : ℕ → F)
    (l : List F) (nz : ∀ a ∈ l, a ≠ 0) (eqn : rowSum p x l = 0) :
    (l.map fun a ↦ freq a
      (chain a r (l.erase a) (shiftSum (p a) (shiftSum r x)))).sum = 0 := by
  have h : ∀ s : List F, (∀ a ∈ s, a ∈ l) →
      (s.map fun a ↦ freq a
        (chain a r (l.erase a) (shiftSum (p a) (shiftSum r x)))).sum =
      chain 1 r l (rowSum p x s) := by
    intro s
    induction s with
    | nil =>
      intro _
      simp [rowSum, chain_zero]
    | cons a s ih =>
      intro sub
      have ha := sub a List.mem_cons_self
      rw [List.map_cons, List.sum_cons, ih (fun z hz ↦ sub z (List.mem_cons_of_mem _ hz))]
      unfold rowSum
      rw [List.map_cons, List.sum_cons, distributes, slide, extract a r l _ (nz a ha) ha,
        commute r (p a)]
  rw [h l (fun _ hm ↦ hm), eqn, chain_zero]

#print axioms through
#print axioms extract
#print axioms transfer
end Jones.Filters
