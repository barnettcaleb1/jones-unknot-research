import Mathlib.Tactic.Ring

/-!
Clearing the Laurent denominator in the spin-one specialization of the
Dubrovnik difference ideal. R may have zero divisors. The skein identities,
divisibility in the parity ring and knot witness are supplied on paper.
-/
namespace Jones.Difference
variable {R : Type*} [CommRing R]

def factor (u z : R) := u * (u-z) * (u^2 - (z^3+3*z)^2)

def cycl (q : R) :=
  (q^2-1)^4 * (q^2+1) * (q^4+q^3+q^2+q+1) *
    (q^2-q+1) * (q^4-q^3+q^2-q+1)

theorem image (q y : R) (inv : q*y=1) :
    q^10 * factor (y^2-q^2) (y-q) = -cycl q := by
  have u : q^2*(y^2-q^2) = 1-q^4 := by
    calc _ = (q*y)^2-q^4 := by ring
         _ = _ := by rw [inv]; ring
  have z : q*(y-q) = 1-q^2 := by
    rw [mul_sub, inv, pow_two]
  let U := y^2-q^2
  let Z := y-q
  calc
    _ = (q^2*U) * (q^2*U - q*(q*Z)) *
       ((q*(q^2*U))^2 - ((q*Z)^3+3*q^2*(q*Z))^2) := by
          unfold factor
          ring
    _ = _ := by
      dsimp only [U,Z]
      rw [u,z]
      unfold cycl
      ring

/-- Every pair agrees after specialization exactly when the displayed
obstruction vanishes. The witness has the sign of the 8_9 difference. -/
theorem determined {K : Type*} {same : K → K → Prop} (J : K → R)
    (q y : R) (inv : q*y=1)
    (bound : ∀ a b, same a b → ∃ t, J a - J b = factor (y^2-q^2) (y-q) * t)
    (hit : ∃ a b, same a b ∧ J a - J b = -factor (y^2-q^2) (y-q)) :
    (∀ a b, same a b → J a = J b) ↔ cycl q = 0 := by
  have im := image q y inv
  constructor
  · intro h
    obtain ⟨a,b,e,w⟩ := hit
    rw [h a b e, sub_self, eq_comm, neg_eq_zero] at w
    rw [w,mul_zero,eq_comm,neg_eq_zero] at im
    exact im
  · intro h a b e
    obtain ⟨t,ht⟩ := bound a b e
    have vanish : factor (y^2-q^2) (y-q) = 0 := by
      calc
        _ = (q*y)^10 * factor (y^2-q^2) (y-q) := by rw [inv,one_pow,one_mul]
        _ = y^10 * (q^10 * factor (y^2-q^2) (y-q)) := by ring
        _ = 0 := by rw [im,h,neg_zero,mul_zero]
    rw [vanish,zero_mul,sub_eq_zero] at ht
    exact ht

#print axioms Jones.Difference.image
#print axioms Jones.Difference.determined
end Jones.Difference
