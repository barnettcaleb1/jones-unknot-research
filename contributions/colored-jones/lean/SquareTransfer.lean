import Mathlib.Tactic.NoncommRing
import Mathlib.Algebra.CharP.Basic

/-!
# Transfer of the square under deformation and projection

Use additive endomorphisms so the exchange can be semilinear.
The derivative commutators and the existence of the contraction are inputs.
-/
namespace Jones.SquareTransfer
variable {R : Type*} [Ring R]

theorem twice [CharP R 2] (x : R) : x + x = 0 := by
  rw [← two_mul, show (2:R) = 0 by simpa using CharP.cast_eq_zero R 2, zero_mul]

def bd (d a : R) := d*a + a*d

theorem bd_add (d a b : R) : bd d (a+b) = bd d a + bd d b := by
  unfold bd
  noncomm_ring

theorem bd_left {d a : R} (ha : d*a = a*d) (b : R) :
    bd d (a*b) = a * bd d b := by
  unfold bd
  rw [← mul_assoc, ha, mul_assoc, mul_assoc, mul_add]

theorem bd_right {d b : R} (hb : d*b = b*d) (a : R) :
    bd d (a*b) = bd d a * b := by
  unfold bd
  rw [add_mul, mul_assoc, mul_assoc, mul_assoc, hb]

theorem deform [CharP R 2] {d I Φ Ψ P Q H u v : R}
    (square : I*I = 1 + Φ*Ψ + bd d H)
    (du : bd d u = Φ + P) (dv : bd d v = Ψ + Q)
    (cd : d*Ψ = Ψ*d) (cp : d*P = P*d) :
    I*I = 1 + P*Q + bd d (H + u*Ψ + P*v) := by
  rw [square, bd_add, bd_add, bd_right cd, bd_left cp, du, dv, add_mul, mul_add]
  rw [show 1 + P*Q + (bd d H + (Φ*Ψ + P*Ψ) + (P*Ψ + P*Q)) =
    1 + Φ*Ψ + bd d H + (P*Ψ + P*Ψ) + (P*Q + P*Q) by ac_rfl,
    twice, twice, add_zero, add_zero]

theorem compress {d I s H e w : R}
    (square : I*I = 1 + w + bd d H)
    (cut : I*e*I = I*I + bd d s)
    (ce : d*e = e*d) (ee : e*e = e) (cw : w*e = e*w) :
    (e*I*e)*(e*I*e) = e + e*w + bd d (e*(H+s)*e) := by
  rw [show e*I*e*(e*I*e) = e*(I*(e*e)*I)*e by simp only [mul_assoc], ee, cut, square,
      bd_right ce, bd_left ce, bd_add]
  simp only [mul_add, add_mul, mul_one, ee]
  rw [mul_assoc e w, cw, ← mul_assoc e e w, ee, add_assoc (e+e*w)]

theorem contractCut {d I s e : R} (chain : d*I = I*d) (he : e = 1 + bd d s) :
    I*e*I = I*I + bd d (I*s*I) := by
  rw [he, bd_right chain, bd_left chain, mul_add, mul_one, add_mul]


/-- Compress after removing a line. It is enough that the projection
onto the line intertwine exchange up to homotopy. -/
theorem complement [CharP R 2] {d I H e w z : R}
    (square : I*I = 1 + w + bd d H) (chain : d*I = I*d)
    (ce : d*e = e*d) (ee : e*e = e) (cw : w*e = e*w)
    (out : (1+e)*I*e = bd d z) :
    (e*I*e)*(e*I*e) = e + e*w + bd d (e*H*e + e*I*z) := by
  have hp : d*(e*I) = e*I*d := by rw [← mul_assoc, ce, mul_assoc, chain, mul_assoc]
  have split : e*I*((1+e)*I*e) = e*I*I*e + e*I*e*(e*I*e) := by
    rw [show e*I*e*(e*I*e) = e*I*(e*e)*I*e by simp only [mul_assoc], ee]
    noncomm_ring
  have main : e*I*I*e = e + e*w + bd d (e*H*e) := by
    rw [mul_assoc e I, square, bd_right ce, bd_left ce]
    simp only [mul_add, add_mul, mul_one, ee]
    rw [mul_assoc e w, cw, ← mul_assoc e e w, ee]
  rw [out, main, ← bd_left hp] at split
  rw [bd_add, split]
  set a := e + e*w
  rw [← add_assoc, ← add_assoc, twice, zero_add]

/-- The full operator identity on the image of a contraction. -/
theorem transferred [CharP R 2] {d I Φ Ψ P Q H u v s e : R}
    (square : I*I = 1 + Φ*Ψ + bd d H)
    (du : bd d u = Φ + P) (dv : bd d v = Ψ + Q)
    (cd : d*Ψ = Ψ*d) (cp : d*P = P*d) (chain : d*I = I*d)
    (he : e = 1 + bd d s) (ce : d*e = e*d) (ee : e*e = e)
    (cw : P*Q*e = e*(P*Q)) :
    (e*I*e)*(e*I*e) = e + e*(P*Q) + bd d (e*(H+u*Ψ+P*v+I*s*I)*e) :=
  compress (deform square du dv cd cp) (contractCut chain he) ce ee cw


/-- In characteristic two the correction terminates after the square. -/
theorem cubeInverse [CharP R 2] (x : R) (zero : x*x*x = 0) :
    (1+x)*(1+x+x*x) = 1 ∧ (1+x+x*x)*(1+x) = 1 := by
  have h : 1 + (x+x) + (x*x+x*x) + x*x*x = 1 := by
    rw [zero, twice, twice, add_zero, add_zero, add_zero]
  constructor
  · calc
      _ = 1 + (x+x) + (x*x+x*x) + x*x*x := by noncomm_ring
      _ = 1 := h
  · calc
      _ = 1 + (x+x) + (x*x+x*x) + x*x*x := by noncomm_ring
      _ = 1 := h

/-- Derivative of the intertwining relation for two differentials.
The derivative of the inclusion is the homotopy for the marked action. -/
theorem action [CharP R 2] (δ : R → R)
    (prod : ∀ a b, δ (a*b) = δ a*b + a*δ b)
    {D d i : R} (chain : D*i = i*d) :
    δ D*i + i*δ d = D*δ i + δ i*d := by
  have h := congrArg δ chain
  rw [prod, prod] at h
  refine add_right_cancel (show _ + D*δ i = _ + D*δ i from ?_)
  calc
    _ = δ D*i + D*δ i + i*δ d := by ac_rfl
    _ = δ i*d + (i*δ d + i*δ d) := by rw [h, add_assoc]
    _ = D*δ i + δ i*d + D*δ i := by
      rw [twice, add_zero, add_comm (D*δ i), add_assoc, twice, add_zero]

#print axioms cubeInverse
#print axioms action

#print axioms complement
#print axioms transferred

#print axioms twice
#print axioms bd_add
#print axioms bd_left
#print axioms bd_right
#print axioms deform
#print axioms compress
#print axioms contractCut
end Jones.SquareTransfer
