import IslandTrace

/-!
# Reflection on a homogeneous region over the square-zero variables

The named coordinates are coefficients of 1, P, Q and PQ. Only the top
coefficient equation of the deformed homotopy square is needed here.
Isolation and the existence of the transferred matrices are paper inputs.
-/

namespace Jones.ReflectionParity
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

structure Jet (ι : Type*) where
  base : Matrix ι ι (ZMod 2)
  p : Matrix ι ι (ZMod 2)
  q : Matrix ι ι (ZMod 2)
  pq : Matrix ι ι (ZMod 2)

def swap (x : Jet ι) : Jet ι := ⟨x.base, x.q, x.p, x.pq⟩

def top (x y : Jet ι) : Matrix ι ι (ZMod 2) :=
  x.base * y.pq + x.p * y.q + x.q * y.p + x.pq * y.base

/-- No shift of the Alexander lattice is allowed. In a shifted lattice
of half-integers the diagonal of p or q can be nonzero. -/
theorem even_region (A : ι → ℤ) (T D H : Jet ι)
    (p : ∀ i j, T.p i j ≠ 0 → A i + A j = -1)
    (q : ∀ i j, T.q i j ≠ 0 → A i + A j = 1)
    (square : top T (swap T) = 1 + top D H + top H D) :
    Even (Fintype.card ι) := by
  apply IslandTrace.even_of_island T.base T.p T.q T.pq D.base D.p D.q D.pq H.base H.p H.q H.pq
  · intro i
    by_contra h
    have := p i i h
    omega
  · intro i
    by_contra h
    have := q i i h
    omega
  · calc
      _ = top T (swap T) := by unfold top swap; dsimp; ac_rfl
      _ = _ := by rw [square]; unfold top; ac_rfl

/-- The graded Euler comparison supplies the equality in ZMod 2. -/
theorem zero_of_length (A : ι → ℤ) (T D H : Jet ι)
    (p : ∀ i j, T.p i j ≠ 0 → A i + A j = -1)
    (q : ∀ i j, T.q i j ≠ 0 → A i + A j = 1)
    (square : top T (swap T) = 1 + top D H + top H D)
    (a : ZMod 2) (euler : a = (Fintype.card ι : ZMod 2)) : a = 0 :=
  euler.trans (ZMod.natCast_eq_zero_iff_even.mpr (even_region A T D H p q square))

#print axioms even_region
#print axioms zero_of_length
end Jones.ReflectionParity
