import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Algebra.Ring.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.NoncommRing

/-!
Chain calculations for the two parameter symmetries.
Ordinary commutators give the binary formulas in characteristic two.
All geometric and grading identifications are external inputs.
-/
namespace Jones.OppositeShears

section Transfer
variable {C V : Type} [AddCommGroup C] [AddCommGroup V]

/-- The correction for transferring a product. -/
theorem product (p : C →+ V) (i : V →+ C) (D K F Y : C →+ C) (d : V →+ V)
    (split : ∀ z, i (p z) = z + D (K z) + K (D z))
    (proj : ∀ z, p (D z) = d (p z))
    (incl : ∀ x, D (i x) = i (d x))
    (cf : ∀ z, F (D z) = D (F z))
    (cy : ∀ z, D (Y z) = Y (D z)) (x : V) :
    p (F (i (p (Y (i x))))) = p (F (Y (i x))) +
    d (p (F (K (Y (i x))))) + p (F (K (Y (i (d x))))) := by
  rw [split]
  simp only [map_add, cf, cy, incl, proj]

/-- The homotopy for the transferred bracket. -/
theorem bracket (p : C →+ V) (i : V →+ C) (D K F Y L : C →+ C) (d : V →+ V)
    (split : ∀ z, i (p z) = z + D (K z) + K (D z))
    (proj : ∀ z, p (D z) = d (p z))
    (incl : ∀ x, D (i x) = i (d x))
    (cf : ∀ z, F (D z) = D (F z))
    (cy : ∀ z, Y (D z) = D (Y z))
    (null : ∀ z, F (Y z) - Y (F z) = D (L z) + L (D z)) (x : V) :
    p (F (i (p (Y (i x))))) - p (Y (i (p (F (i x))))) =
      d (p (L (i x) + F (K (Y (i x))) - Y (K (F (i x))))) +
      p (L (i (d x)) + F (K (Y (i (d x)))) - Y (K (F (i (d x))))) := by
  rw [product p i D K F Y d split proj incl cf (fun z => (cy z).symm),
      product p i D K Y F d split proj incl cy (fun z => (cf z).symm)]
  have h := congrArg p (null (i x))
  rw [map_sub, map_add, proj, incl] at h
  rw [sub_eq_iff_eq_add.mp h]
  simp only [map_sub, map_add]
  abel
end Transfer

section Parameter
variable {R : Type} [Ring R]

/-- Divide off one copy of the second parameter in the chain equation. -/
theorem divide (d h v E W : R) (cancel : ∀ x y, v * x = v * y → x = y)
    (dh : d * h = h * d) (dv : d * v = v * d) (de : d * E = E * d)
    (symm : d * (h * E + v * W) = (h * E + v * W) * d) : d * W = W * d := by
  apply cancel
  rw [mul_add, add_mul, ← mul_assoc, dh, mul_assoc, de, ← mul_assoc,
      ← mul_assoc d v, dv, mul_assoc v d, mul_assoc v W] at symm
  exact add_left_cancel symm

/-- The inhomogeneous term is exactly the grading operator E. -/
theorem grading (h v E W X P : R)
    (cancel : ∀ x y, v * x = v * y → x = y)
    (xh : X * h = h * X + v) (xv : X * v = v * X) (xe : X * E = E * X)
    (rel : (h * E + v * W) * X - X * (h * E + v * W) = v * P) :
    W * X - X * W = E + P := by
  apply cancel
  rw [add_mul, mul_add, ← mul_assoc X h, xh, add_mul, mul_assoc h X, xe,
      ← mul_assoc X v, xv, mul_assoc v X, mul_assoc h E, mul_assoc v W] at rel
  rw [mul_sub, mul_add, ← rel]
  abel
end Parameter

section Consequences
variable {K : Type} [AddCommGroup K]

/-- A contraction on the odd part, with no assumption on the upper square. -/
theorem contract (N W : K →+ K) {x : K} (odd : W (N x) + N (W x) = x)
    (cycle : N x = 0) : N (W x) = x := by
  simpa only [cycle, map_zero, zero_add] using odd

theorem normalize (N W : K →+ K) (nil : ∀ z, N (N z) = 0)
    (odd : ∀ z, W (N z) + N (W z) = z) (x : K) :
    W (N (W (N x))) + N (W (N (W x))) = x ∧ W (N (W (W (N (W x))))) = 0 := by
  have nwn (y : K) := contract N W (odd (N y)) (nil y)
  have nwwn (y : K) : N (W (W (N y))) = 0 := by
    have h := odd (W (N y))
    rw [nwn] at h
    exact add_left_cancel (h.trans (add_zero _).symm)
  constructor
  · rw [nwn, nwn, odd]
  · rw [nwwn, map_zero]

/-- The parity of the domain of b is inherited by B. -/
theorem parity (b B W : K →+ K) (s : K → Prop) (stable : ∀ z, s z → s (W z))
    (kill : ∀ z, s z → b z = 0) (up : ∀ z, B z = b (W z) + W (b z))
    {x : K} (h : s x) : B x = 0 := by
  rw [up, kill _ (stable _ h), kill _ h, map_zero, add_zero]

/-- Each reverse arrow on the even part must extend at one end. -/
theorem extend (N W U : K →+ K) {x : K} (even : W (U x) + U (W x) = N x)
    (nz : N x ≠ 0) : U x ≠ 0 ∨ W x ≠ 0 := by
  by_cases h : U x = 0
  · right
    intro g
    rw [g, h, map_zero, map_zero, add_zero] at even
    exact nz even.symm
  · exact Or.inl h

/-- In the coefficient sequence the second parameter Bockstein
    is represented by dividing the differential by h². -/
theorem second (D M N H : K →+ K) (inj : Function.Injective H)
    (rel : ∀ x, D (M x) = M (D x) + H (N x))
    (lin : ∀ z, M (H z) = H (M z))
    {x y w : K} (lift : D x = H y) (other : D (M x) = H w) :
    w = M y + N x := by
  apply inj
  rw [← other, rel, lift, lin, map_add]
end Consequences

end Jones.OppositeShears

#print axioms Jones.OppositeShears.product
#print axioms Jones.OppositeShears.bracket
#print axioms Jones.OppositeShears.divide
#print axioms Jones.OppositeShears.grading
#print axioms Jones.OppositeShears.contract
#print axioms Jones.OppositeShears.normalize
#print axioms Jones.OppositeShears.parity
#print axioms Jones.OppositeShears.extend
#print axioms Jones.OppositeShears.second
