import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
Spectral derivatives and the two projection kernels. The final equivalence
uses only an anisotropic diagonal metric, self-adjointness of a matrix, and
the diagonal identity for its square. The Jones expansion and the geometric
interpretation of the projections are separate.
-/
namespace Jones.JonesTangent
open Finset

section Scalar
variable {K : Type*} [Field K]
theorem edgeQuad (a b X Y Z q : K)
    (af : a=Z*(1-X)) (bf : b=Z*(1-Y)) (prod : X*Y=q) :
    (1-q)*Z^2-(a+b)*Z+a*b=0 := by
  rw [af,bf,← prod]
  ring

theorem otherRoot (D X q : K) (ratio : D*(X-q)=X*(1-X)) :
    X^2+(D-1)*X-q*D=0 := by
  calc
    _ = D*(X-q)-X*(1-X) := by ring
    _ = _ := by rw [ratio,sub_self]

theorem correctedMinor (a b c d k : K) (unit : d ≠ 0) (fact : a*d=b*c) :
    (a+k)-b*c/d=k := by rw [← fact,mul_div_cancel_right₀ _ unit]; ring

end Scalar

section Weighted
variable {I K : Type*} [Fintype I] [Field K]
variable (two : ∀ x : K, x+x=0)

omit [Fintype I] in
include two in
theorem sqsum (f : I → K) (s : Finset I) :
    (∑ i ∈ s, f i)^2 = ∑ i ∈ s, (f i)^2 := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
    rw [sum_insert hi, sum_insert hi]
    calc
      _ = (f i)^2 + (∑ j ∈ s, f j)^2 +
        (f i*(∑ j ∈ s, f j) + f i*(∑ j ∈ s, f j)) := by ring
      _ = _ := by rw [two, add_zero, ih]

variable (B : I → I → K) (z : I → K)
    (adj : ∀ i j, z i * B i j = z j * B j i)
    (diag : ∀ j, ∑ i, B j i*B i j=B j j)

include adj diag in
theorem column (j : I) : ∑ i, z i * (B i j)^2=z j*B j j := by
  calc
    _ = ∑ i, z j*(B j i*B i j) := by
      apply sum_congr rfl
      intro i _
      rw [pow_two, ← mul_assoc, adj, mul_assoc]
    _ = _ := by rw [← mul_sum,diag]

include two adj diag in
theorem measured (x : I → K) :
    ∑ i, z i * (∑ j, B i j*x j)^2 = ∑ j, z j * B j j * x j^2 := by
  simp only [sqsum two, mul_sum, mul_pow, ← mul_assoc]
  rw [sum_comm]
  apply sum_congr rfl
  intro j _
  rw [← sum_mul, column B z adj diag]

include two adj diag in
theorem kernel (x : I → K)
    (faith : ∀ y : I → K, (∑ j, z j*y j^2)=0 → ∀ j, y j=0) :
    (∑ j, z j * B j j * x j^2)=0 ↔ ∀ i, ∑ j, B i j*x j=0 := by
  rw [← measured two B z adj diag x]
  exact ⟨faith _, fun h => by simp [h]⟩
end Weighted

section Projection
variable {V : Type*} [AddCommGroup V]
theorem both (E D : V →+ V) (p : ∀ x, E (E x)=E x) (x : V) :
    E x=D x ↔ E (D x)=D x ∧ E (x-D x)=0 := by
  rw [map_sub]
  constructor
  · intro h
    rw [← h,p,sub_self]
    exact ⟨rfl,rfl⟩
  · rintro ⟨a,b⟩
    exact (sub_eq_zero.mp b).trans a
end Projection

end Jones.JonesTangent

#print axioms Jones.JonesTangent.edgeQuad
#print axioms Jones.JonesTangent.otherRoot
#print axioms Jones.JonesTangent.correctedMinor
#print axioms Jones.JonesTangent.sqsum
#print axioms Jones.JonesTangent.column
#print axioms Jones.JonesTangent.measured
#print axioms Jones.JonesTangent.kernel
#print axioms Jones.JonesTangent.both
