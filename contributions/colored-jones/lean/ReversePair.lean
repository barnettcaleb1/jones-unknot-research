import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Tactic.Abel

/-!
The commutator on length-three lifts.  The map p only has to have the
specified properties on representatives.  One can extend the map to
the quotient from its subspace of representatives by linear splitting.
-/
namespace Jones.ReversePair

variable {C H : Type} [AddCommGroup C] [AddCommGroup H]

structure Cube (C : Type) [AddCommGroup C] where
  Q : C →+ C
  D : C →+ C
  N : C →+ C
  Z : C →+ C
  R : C →+ C
  two (x : C) : x + x = 0
  closed (x : C) : Q (N x) = N (Q x)
  first (x : C) : D (N x) + N (D x) = Q (Z x) + Z (Q x)
  second (x : C) : D (Z x) + Z (D x) = R x

variable (L : Cube C)

/-- The three equations specifying a lift through order two. -/
def Lift (x y z : C) : Prop :=
  L.Q x = 0 ∧ L.Q y = L.D x ∧ L.Q z = L.D y

theorem transport {x y z w : C} (h : Lift L x y z) (r : L.Q w = L.R x) :
    Lift L (L.N x) (L.N y + L.Z x) (L.N z + L.Z y + w) := by
  have move (v : C) : L.D (L.N v) = L.N (L.D v) + L.Q (L.Z v) + L.Z (L.Q v) := by
    calc
      _ = (L.D (L.N v) + L.N (L.D v)) + L.N (L.D v) := by
          rw [add_assoc, L.two, add_zero]
      _ = _ := by rw [L.first]; abel
  refine ⟨by rw [L.closed, h.1, map_zero], ?_, ?_⟩
  · rw [map_add, L.closed, h.2.1, move, h.1, map_zero, add_zero]
  · rw [map_add, map_add, map_add, L.closed, h.2.2, r, ← L.second, move, h.2.1]
    abel

theorem output {y z w : C} (e : L.Q z = L.D y) :
    L.D (L.N z + L.Z y + w) + L.N (L.D z) =
      (L.D w + L.R y) + L.Q (L.Z z) := by
  rw [map_add, map_add, ← L.second, ← e]
  calc
    _ = L.D w + L.D (L.Z y) + (L.D (L.N z) + L.N (L.D z)) := by abel
    _ = _ := by rw [L.first]; abel

/-- The assumptions on B record its definition on lifts.  The expression
for the connecting class on the left is the first perturbation in h. -/
theorem commutator (p : C →+ H) (B N : H →+ H)
    (boundary : ∀ v, p (L.Q v) = 0)
    (third : ∀ x y z, Lift L x y z → p (L.D z) = B (p x))
    {x y z w : C} (h : Lift L x y z) (r : L.Q w = L.R x)
    (onx : p (L.N x) = N (p x)) (onB : p (L.N (L.D z)) = N (p (L.D z))) :
    p (L.D w + L.R y) = B (N (p x)) + N (B (p x)) := by
  have k := congrArg p (output L (w := w) h.2.2)
  rw [map_add, map_add p (L.D w + L.R y), boundary, add_zero,
      third _ _ _ (transport L h r), onx, onB, third x y z h] at k
  exact k.symm

theorem detects (p : C →+ H) (B N : H →+ H)
    (boundary : ∀ v, p (L.Q v) = 0)
    (third : ∀ x y z, Lift L x y z → p (L.D z) = B (p x))
    {x y z w : C} (h : Lift L x y z) (r : L.Q w = L.R x)
    (onx : p (L.N x) = N (p x)) (onB : p (L.N (L.D z)) = N (p (L.D z)))
    (nonzero : p (L.D w + L.R y) ≠ 0) : N ≠ 0 ∧ B ≠ 0 := by
  rw [commutator L p B N boundary third h r onx onB] at nonzero
  constructor <;> intro eq <;> simp [eq] at nonzero

end Jones.ReversePair

#print axioms Jones.ReversePair.transport
#print axioms Jones.ReversePair.output
#print axioms Jones.ReversePair.commutator
#print axioms Jones.ReversePair.detects
