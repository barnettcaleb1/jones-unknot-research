import Mathlib.Algebra.Ring.Basic
import Mathlib.Tactic.Abel
import Mathlib.Algebra.Group.Hom.Basic

/-!
Square and Cartan calculations.  The identities for the lifted vertices
and their homology are paper inputs.
-/
namespace Jones.AscendingSquare

section Transfer
variable {C V : Type} [AddCommGroup C] [AddCommGroup V]

theorem transfer (p : C →+ V) (i : V →+ C) (T r F L : C →+ C) (d : V →+ V)
    (split : ∀ z, i (p z) = z + T (r z) + r (T z))
    (proj : ∀ z, p (T z) = d (p z)) (incl : ∀ x, T (i x) = i (d x))
    (symm : ∀ z, F (T z) = T (F z))
    (sq : ∀ z, F (F z) = T (L z) + L (T z)) (x : V) :
    p (F (i (p (F (i x))))) =
    d (p (L (i x) + F (r (F (i x))))) + p (L (i (d x)) + F (r (F (i (d x))))) := by
  rw [split, map_add F, map_add F, sq, symm, ← symm (i x), incl]
  simp only [map_add, proj]
  ac_rfl

theorem middle (W : V →+ V) (b B : V →+ V) (x : V)
    (sq : W (W x) = b (B x)) (nz : b (B x) ≠ 0) : W x ≠ 0 := by
  intro h
  rw [h, map_zero] at sq
  exact nz sq.symm
end Transfer

section Operators
variable {R : Type} [Ring R]

/-- The coefficient of the transferred square, after specialization. -/
theorem square (W b B e : R) (comm : B * b = b * B)
    (par : B * e + e * B = B)
    (mixed : W * W = B * (b * e) + b * e * B) : W * W = b * B := by
  rw [mixed, ← mul_assoc B, comm, mul_assoc, mul_assoc, ← mul_add, par]

theorem adem (W b B e : R) (comm : B * b = b * B)
    (par : B * e + e * B = B)
    (mixed : W * W = B * (b * e) + b * e * B)
    (prim : B = W * b + b * W) (nil : b * b = 0) : W * W = b * W * b := by
  rw [square W b B e comm par mixed, prim, mul_add, ← mul_assoc b b, nil,
      zero_mul, add_zero, mul_assoc]

theorem fourth (W b B : R) (sq : W * W = b * B) (comm : B * b = b * B)
    (nil : b * b = 0) : W ^ 4 = 0 := by
  rw [show (4 : ℕ) = 2 + 2 from rfl, pow_add, pow_two, sq, mul_assoc, ← mul_assoc B,
      comm, ← mul_assoc, ← mul_assoc, nil, zero_mul, zero_mul]

/-- The two Cartan cross terms come from the failure of b and W to commute. -/
theorem cartan (W V b c B G : R) (two : ∀ x : R, x + x = 0)
    (sq : W * W = b * B) (sq' : V * V = c * G)
    (prim : B = W * b + b * W) (prim' : G = V * c + c * V)
    (nil : b * b = 0) (wv : V * W = W * V)
    (cw : c * W = W * c) (vb : V * b = b * V) (cb : c * b = b * c) :
    (W + V + b * c) * (W + V + b * c) = (b + c) * (B + G) := by
  rw [add_mul, add_mul]
  simp only [mul_add, sq, sq', wv, mul_assoc, cw, add_mul]
  rw [← mul_assoc c b c, cb, mul_assoc b c c, ← mul_assoc b b, nil, zero_mul,
      ← mul_assoc V b c, vb, mul_assoc b V c, show c * B = B * c by
      rw [prim, mul_add, ← mul_assoc c W, cw, mul_assoc, cb, ← mul_assoc c b, cb,
          mul_assoc b c, cw, add_mul, mul_assoc, mul_assoc]]
  rw [prim, prim']
  have h := two (W * V)
  simp only [mul_add, add_mul, mul_assoc]
  calc
    _ = W * V + W * V + (b * (W * b) + b * (b * W) + (W * (b * c) + b * (W * c)) +
        (b * (V * c) + b * (c * V)) + (c * (V * c) + c * (c * V))) := by abel
    _ = _ := by rw [h, zero_add]; abel

end Operators

end Jones.AscendingSquare

#print axioms Jones.AscendingSquare.transfer
#print axioms Jones.AscendingSquare.middle
#print axioms Jones.AscendingSquare.square
#print axioms Jones.AscendingSquare.adem
#print axioms Jones.AscendingSquare.fourth
#print axioms Jones.AscendingSquare.cartan
