import Mathlib.Algebra.Group.Hom.End
import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Abel

/-! Algebra for binary color detection on the polynomial tree lattice. -/
namespace Jones.ColorTransport

section Differential
variable {M : Type*} [AddCommGroup M]
variable (binary : ∀ x : M, x+x=0)
include binary

/-- The derivative of the deformation cancels its square. -/
theorem correctedSquare (d l q : M →+ M)
    (d2 : ∀ x, d (d x) = 0) (q2 : ∀ x, q (q x) = 0)
    (dl : ∀ x, d (l x) = l (d x)) (dq : ∀ x, d (q x) = q (d x))
    (ql : ∀ x, q (l x) = l (q x) + l (l x)) (x : M) :
    (d+l+q) ((d+l+q) x) = 0 := by
  simp only [AddMonoidHom.add_apply, map_add, d2, q2, dl, dq, ql]
  refine Eq.trans ?_ (binary (l (d x) + q (d x) + (l (l x) + l (q x))))
  abel

omit binary in
/-- A free crossing has a reverse arrow. With the polynomial differential
the linear switching term and its derivative must both be retained. -/
theorem switch (p r z : M →+ M)
    (zr : ∀ x, r (z x) = z (r x))
    (dp : ∀ x, p (r x) = r (p x) + x)
    (dz : ∀ x, p (z x) = z (p x) + z (z x)) (x : M) :
    p (x + z (r x)) = (p x + z x) + z (r (p x + z x)) := by
  rw [map_add, dz, dp, map_add, map_add r, zr, map_add z]
  abel

theorem roundTrip (r z : M →+ M)
    (sq : ∀ x, r (r x) = 0) (zr : ∀ x, r (z x) = z (r x)) (x : M) :
    x + z (r x) + z (r (x + z (r x))) = x := by
  rw [map_add r, zr, sq, map_zero, add_zero, add_assoc, binary, add_zero]

theorem exchangeDerivative (q d e : M →+ M)
    (d2 : ∀ x, d (d x) = 0)
    (comm : ∀ x, q (d x) = d (q x) + e x) (x : M) :
    d (e x) = e (d x) := by
  have hv := comm (d x)
  rw [d2, map_zero, comm, map_add, d2, zero_add] at hv
  exact add_right_cancel (hv.symm.trans (binary (e (d x))).symm)

end Differential

section Poles
variable {K : Type*} [Field K]

theorem reciprocal (x : K) (hx : x ≠ 0) :
    -x^2 / x^2 = -1 := by field_simp

theorem splitSquare (s t p q : K) (h : s*p+t*q=0) (e : K) :
    s*p*e+t*q*e=0 := by rw [← add_mul, h, zero_mul]

theorem segre (a b c d : K) (binary : ∀ x : K, x+x=0) :
    (a*c)*(b*d)+(a*d)*(b*c)=0 := by
  rw [show a*c*(b*d)=a*d*(b*c) by ring, binary]
end Poles

/-- A single positive degree transfer, including the polynomial degree. -/
theorem oneTerm (i a d i' a' d' j m n k : Int)
    (s : a-i = -d) (t : a'-i' = -d')
    (height : i'=i+1) (quantum : a'=a+k) (level : d'=d+j)
    (hj : 0 ≤ j) (hk : 0 ≤ k)
    (arrows : m+n ≤ j+k) (nonempty : 0 < m+n) :
    m+n=1 ∧ ((k=0 ∧ j=1) ∨ (k=1 ∧ j=0)) := by omega

/-- Clearing up to tree height removes the saddle part of a vertical arrow. -/
theorem clear (i low tree : Int) (support : low ≥ tree)
    (raise : i=low+1) : i > tree := by omega

theorem untwistedPairs (j : Nat) (hj : j ≠ 0) :
    (∃ m, j=2*m+1) ∨ (∃ m, j=2*m+2) := by
  by_cases h : j % 2 = 1
  · left; exact ⟨j/2, by omega⟩
  · right; exact ⟨(j-2)/2, by omega⟩

theorem twistedPairs (j : Nat) :
    (∃ m, j=2*m) ∨ (∃ m, j=2*m+1) := by
  by_cases h : j%2=0
  · left; exact ⟨j/2, by omega⟩
  · right; exact ⟨j/2, by omega⟩

end Jones.ColorTransport

#print axioms Jones.ColorTransport.correctedSquare
#print axioms Jones.ColorTransport.switch
#print axioms Jones.ColorTransport.roundTrip
#print axioms Jones.ColorTransport.exchangeDerivative
#print axioms Jones.ColorTransport.reciprocal
#print axioms Jones.ColorTransport.splitSquare
#print axioms Jones.ColorTransport.segre
#print axioms Jones.ColorTransport.oneTerm
#print axioms Jones.ColorTransport.clear
#print axioms Jones.ColorTransport.untwistedPairs
#print axioms Jones.ColorTransport.twistedPairs
