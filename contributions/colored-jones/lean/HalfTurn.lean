import Mathlib.Algebra.Module.Equiv.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-!
# The reflection for a single Jones equality

The geometry gives a reduced Hermitian pairing on five matchings.
The variable d is the loop value. The calculation uses no inverse
of d^2 - 1 in the coefficient ring.
-/

namespace Jones.HalfTurn

variable {R M : Type*} [CommRing R] [IsDomain R] [AddCommGroup M] [Module R M]

omit [IsDomain R] in
/-- The conjugate coefficients of the difference are x, three middle
entries summing to s, and c. Use y for any chosen middle entry. -/
theorem integralRow (d x y s c : R) (hw : d^2*x + d*s + c = d^2-1) :
    x + d*s + d^2*c = (d^2-1)*(1+c-x) ∧
    d*(x+c) + s + (d^2-1)*y = (d^2-1)*(d-d*x-s+y) := by
  constructor
  · linear_combination hw
  · linear_combination d * hw

/-- Pair F is linear in its second variable. -/
structure Form (R M : Type*) [CommRing R] [AddCommGroup M] [Module R M] where
  bar : R →+* R
  pair : M → M →ₗ[R] R
  flip : ∀ x y, pair x y = bar (pair y x)
  sub : ∀ x y z, pair (x-y) z = pair x z - pair y z

variable (F : Form R M) {w v : M} {D : R} {l : M →ₗ[R] R}

/-- The reflection written directly using its integral row. -/
def swap (w v : M) (l : M →ₗ[R] R) (x : M) : M := x - l x • (w - v)

theorem ends (d0 : D ≠ 0) (ww : F.pair w w = D+1) (vv : F.pair v v = D+1)
    (wv : F.pair w v = 1) (row : ∀ x, F.pair (w-v) x = D * l x) :
    l w = 1 ∧ l v = -1 := by
  have vw : F.pair v w = 1 := by rw [F.flip, wv, map_one]
  constructor
  · apply mul_left_cancel₀ d0
    rw [← row, F.sub, ww, vw]; ring
  · apply mul_left_cancel₀ d0
    rw [← row, F.sub, wv, vv]; ring

omit [IsDomain R] in
theorem involution (lw : l w = 1) (lv : l v = -1) :
    swap w v l w = v ∧ swap w v l v = w ∧ Function.Involutive (swap w v l) := by
  refine ⟨by simp [swap, lw], by simp [swap, lv], ?_⟩
  intro x
  unfold swap
  have hx : l (x - l x • (w-v)) = -l x := by
    rw [map_sub, map_smul, map_sub, lw, lv, smul_eq_mul]; ring
  rw [hx, neg_smul, sub_neg_eq_add, sub_add_cancel]

omit [IsDomain R] in
theorem isometry (db : F.bar D = D) (lw : l w = 1) (lv : l v = -1)
    (row : ∀ x, F.pair (w-v) x = D * l x) (x y : M) :
    F.pair (swap w v l x) (swap w v l y) = F.pair x y := by
  have aux (a : M) : F.pair a (w-v) = D * F.bar (l a) := by
    rw [F.flip, row, map_mul, db]
  have hx : l (swap w v l x) = -l x := by
    rw [swap, map_sub, map_smul, map_sub, lw, lv, smul_eq_mul]; ring
  have hy : F.pair (swap w v l x) y =
      F.pair x y - F.bar (l x) * (D * l y) := by
    rw [F.flip, swap, map_sub, map_smul, smul_eq_mul, map_sub, map_mul,
        ← F.flip x y, ← F.flip (w-v) y, row]
  change F.pair (swap w v l x) (y - l y • (w - v)) = _
  rw [map_sub, map_smul, smul_eq_mul, aux, hx, map_neg, hy]
  ring

theorem transport (G : M ≃ₗ[R] M) (unitary : ∀ x y, F.pair (G x) (G y) = F.pair x y)
    (d0 : D ≠ 0) (row : ∀ x, F.pair (w-v) x = D * l x)
    (r : M →ₗ[R] R) (second : ∀ x, F.pair (G w - G v) x = D * r x) (x : M) :
    G (swap w v l x) = swap (G w) (G v) r (G x) := by
  have eq : l x = r (G x) := by
    apply mul_left_cancel₀ d0
    rw [← row, ← second, ← map_sub, unitary]
  rw [swap, swap, map_sub, map_smul, map_sub, eq]

theorem unitTest (d0 : D ≠ 0) (db : F.bar D = D)
    (row : ∀ x, F.pair (w-v) x = D * l x)
    (a : M) (norm : F.pair a a = D+1) :
    F.pair a (swap w v l a) = 1 ↔ l a * F.bar (l a) = 1 := by
  have aux : F.pair a (w-v) = D * F.bar (l a) := by
    rw [F.flip, row, map_mul, db]
  rw [swap, map_sub, map_smul, smul_eq_mul, norm, aux]
  constructor
  · intro h
    apply mul_left_cancel₀ d0
    linear_combination -h
  · intro h
    linear_combination -D * h

end Jones.HalfTurn

#print axioms Jones.HalfTurn.integralRow
#print axioms Jones.HalfTurn.ends
#print axioms Jones.HalfTurn.involution
#print axioms Jones.HalfTurn.isometry
#print axioms Jones.HalfTurn.transport
#print axioms Jones.HalfTurn.unitTest
