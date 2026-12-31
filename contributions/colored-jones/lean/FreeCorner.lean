import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Tactic.Abel

/-!
The local argument works in any additive group with the indicated
operator relations. The positions in the second part use half quantum
degree. Inputs about the three comparisons are separate from this file.
-/
namespace Jones.FreeCorner

variable {V : Type*} [AddCommGroup V]

structure Ops (V : Type*) [AddCommGroup V] where
  b : V →+ V
  B : V →+ V
  W : V →+ V
  bb : ∀ v, b (b v) = 0
  BB : ∀ v, B (B v) = 0
  sq : ∀ v, W (W v) = B (b v)
  com : ∀ v, b (B v) = B (b v)
  gen : ∀ v, B v = W (b v) + b (W v)
  cent : ∀ v, B (W v) = W (B v)

variable (o : Ops V)

/-- The middle class is B-closed when b kills it. -/
theorem closed (v : V) (kill : o.b (o.W v) = 0) :
    o.B (o.W v) = 0 := by
  rw [o.cent, o.gen v, kill, add_zero, o.sq, o.bb, map_zero]

theorem middle (v : V) (surv : o.B (o.b v) ≠ 0) :
    o.W v ≠ 0 := by
  intro h
  apply surv
  rw [← o.sq, h, map_zero]

theorem simple (v : V) (nz : o.B (o.b v) ≠ 0)
    (line : o.b (o.W v) ≠ 0 → o.b (o.W v) = o.B v) :
    o.W v ≠ 0 ∧ o.B (o.W v) = 0 := by
  refine ⟨middle o v nz, closed o v ?_⟩
  by_contra h
  apply nz
  rw [← o.com, ← line h, o.bb]

/-- The top product can be tested by exactness in just one slot. -/
theorem top (v : V) (nz : o.B (o.b v) ≠ 0)
    (inj : o.B (o.W v) = 0 → o.W v = 0)
    (bound : ∀ z, o.B z = 0 → z = o.b (o.W v) →
        ∃ x, o.B x = z ∧ (o.B (o.b x) = 0 → x = 0)) :
    o.W (o.b (o.B v)) ≠ 0 := by
  intro h
  have e : o.B (o.b (o.W v)) = 0 := by
    have e' := o.gen (o.B v)
    rw [o.BB, h, zero_add, ← o.cent, o.com] at e'
    exact e'.symm
  obtain ⟨x, hx, ix⟩ := bound _ e rfl
  have z : x = 0 := ix (by rw [← o.com, hx, o.bb])
  rw [z, map_zero] at hx
  exact middle o v nz (inj (closed o v hx.symm))


/-- Prefix count after Euler cancellation, with the lower prefix
strictly below a denoted by l. -/
theorem prefixBound (a : ℤ) (l u k : ℕ)
    (euler : u = l + if 0 < a then 1 else 0)
    (matched : l + k ≤ u) :
    k ≤ 1 ∧ (a ≤ 0 → k = 0) := by
  split at euler <;> omega

/-- U a v says v is in the upper position a. The two implications
about b and B are what the absence of an earlier available source
and of any higher row give in the corresponding sequences. -/
theorem corner (U : ℤ → V → Prop) (x c : ℤ)
    (start : (x = 0 ∧ c ≠ 0) ∨ (x > 0 ∧ c = 0))
    (v : V) (atX : U x v) (live : v ≠ 0)
    (shiftb : ∀ a y, U a y → U (a+1) (o.b y))
    (shiftW : ∀ a y, U a y → U (a+2) (o.W y))
    (shiftB : ∀ a y, U a y → U (a+3) (o.B y))
    (unique : ∀ y z, U (x+3) y → U (x+3) z → y ≠ 0 → z ≠ 0 → y = z)
    (bn : ∀ y, U x y → y ≠ 0 → o.b y = 0 → x = c)
    (ht : ∀ a y, x ≤ a → a < x+3 → U a y → y ≠ 0 → o.B y = 0 → a = 3*c) :
    False := by
  have hb : o.b v ≠ 0 := by
    intro h
    have := bn v atX live h
    omega
  have hBb : o.B (o.b v) ≠ 0 := by
    intro h
    have := ht _ _ (by show x ≤ x+1; omega) (by omega) (shiftb x v atX) hb h
    omega
  have hB : o.B v ≠ 0 := by
    intro h
    apply hBb
    rw [← o.com, h, map_zero]
  have line : o.b (o.W v) ≠ 0 → o.b (o.W v) = o.B v := by
    intro h
    apply unique _ _ _ (shiftB x v atX) h hB
    rw [show x+3 = x+2+1 by omega]
    exact shiftb _ _ (shiftW _ _ atX)
  obtain ⟨hy, kill⟩ := simple o v hBb line
  have := ht (x+2) _ (by omega) (by omega) (shiftW x v atX) hy kill
  omega

end Jones.FreeCorner

#print axioms Jones.FreeCorner.closed
#print axioms Jones.FreeCorner.middle
#print axioms Jones.FreeCorner.simple
#print axioms Jones.FreeCorner.top
#print axioms Jones.FreeCorner.prefixBound
#print axioms Jones.FreeCorner.corner
