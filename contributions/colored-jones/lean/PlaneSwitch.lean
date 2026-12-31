import Mathlib.Algebra.Ring.Basic
import Mathlib.Algebra.Ring.Hom.Defs
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NoncommRing

/-!
Local algebra for the signed plane comparison.
Square and chain equations are inputs. No Floer construction is assumed in Lean.
-/
namespace Jones.PlaneSwitch

/-- A switch X and a stay U commute up to homotopy and have equal
    squares up to homotopy. V is the filtered inverse of U. -/
theorem normalize {R : Type} [Ring R] (X U V d H K : R)
    (vx : V * U = 1) (uv : U * V = 1)
    (xd : X * d = d * X) (vd : V * d = d * V)
    (sq : X * X - U * U = d * H + H * d)
    (cross : U * X - X * U = d * K + K * d) :
    (X * V) * (X * V) - 1 =
      d * ((H - X * V * K) * V * V) + ((H - X * V * K) * V * V) * d := by
  have xd' : d * (X * V) = X * V * d := by
    rw [← mul_assoc, ← xd, mul_assoc, ← vd, mul_assoc]
  calc
    _ = ((X * X - U * U) - X * V * (U * X - X * U)) * V * V := by
      simp only [mul_sub, sub_mul, mul_assoc]
      rw [← mul_assoc U V V, uv, one_mul, uv, ← mul_assoc V U, vx, one_mul]
      noncomm_ring
    _ = _ := by
      rw [sq, cross]
      have vd' : V * V * d = d * (V * V) := by
        rw [mul_assoc, vd, ← mul_assoc, vd, mul_assoc]
      rw [mul_assoc (H - _), mul_assoc (H - _), vd']
      have h : d * (H - X * V * K) = d * H - X * V * d * K := by
        rw [mul_sub, ← mul_assoc d, xd']
      rw [← mul_assoc d (H - _), h]
      noncomm_ring

#print axioms normalize

/-- A local square obstruction. u,v are two consecutive upper steps,
    p the second lower step, a and b two plane pivots. The signs at
    the last two positions are opposite. The equation at distance two
    has already been reduced modulo two. -/
theorem single {R k : Type} [CommRing R] [IsDomain R] [CommRing k] [IsDomain k]
    (f : R →+* k) (two : (2 : R) ≠ 0)
    {u v p a b r s H : R}
    (ha : f a ≠ 0) (hb : f b ≠ 0)
    (comm : f b * f u = f p * f a)
    (step : r * v - p * s = 2 * b ∨ r * v - p * s = -(2 * b))
    (top : H * s = 0) (bottom : r * H = 0)
    (skip : f v * f u = f H * f a) :
    ¬ (f v ≠ 0 ∧ f p ≠ 0) := by
  rintro ⟨hv,hp⟩
  have hu : f u ≠ 0 := by
    intro h
    rw [h, mul_zero] at comm
    exact mul_ne_zero hp ha comm.symm
  have nz : H ≠ 0 := by
    intro h
    rw [h, map_zero, zero_mul] at skip
    exact mul_ne_zero hv hu skip
  have nb : b ≠ 0 := fun h => hb (by rw [h, map_zero])
  rw [(mul_eq_zero.mp top).resolve_left nz,
      (mul_eq_zero.mp bottom).resolve_right nz, zero_mul, mul_zero, sub_zero] at step
  rcases step with he|he
  · exact mul_ne_zero two nb he.symm
  · exact neg_ne_zero.mpr (mul_ne_zero two nb) he.symm

#print axioms single

/-- Prefix sums of the divided chain equation recover the parity of
    every occupied index. w is the normalized product of the diagonal
    with the incoming upper step. -/
theorem parity {k : Type} [CommRing k] (w e : ℕ → k) (init : w 0 = e 0)
    (step : ∀ i, w (i+1) + w i = e (i+1) + e i) :
    ∀ i, w i = e i := by
  intro i
  induction i with
  | zero => exact init
  | succ j ih =>
    have h := step j
    rw [ih] at h
    exact add_right_cancel h

#print axioms parity

/-- When the incoming odd-index step has a nonzero product, the
    competing shape is excluded by the preceding square obstruction. -/
theorem select {k : Type} [CommRing k] [IsDomain k] {r s u v : k}
    (unique : ¬ (v ≠ 0 ∧ u ≠ 0)) (odd : r*v ≠ 0 ∨ s*u ≠ 0) :
    (v ≠ 0 ↔ r*v ≠ 0) ∧ (u ≠ 0 ↔ s*u ≠ 0) := by
  constructor
  · constructor
    · intro hv
      exact odd.resolve_right (fun h => unique ⟨hv,right_ne_zero_of_mul h⟩)
    · exact right_ne_zero_of_mul
  · constructor
    · intro hu
      exact odd.resolve_left (fun h => unique ⟨right_ne_zero_of_mul h,hu⟩)
    · exact right_ne_zero_of_mul

#print axioms select

/-- A height-one arrow b starts only at even height. B has odd jump.
    A square b then B cannot be completed if b and B commute. -/
theorem stop_square {M : Type} [Zero M] (b B : M → M) (x : M)
    (even : M → Prop) (bzero : b 0 = 0)
    (starts : ∀ y, b y ≠ 0 → even y)
    (flips : B x ≠ 0 → even x → ¬even (B x))
    (comm : b (B x) = B (b x)) (hits : b x ≠ 0) :
    B (b x) = 0 := by
  by_contra h
  have bb : b (B x) ≠ 0 := by rw [comm]; exact h
  have nz : B x ≠ 0 := fun h' => bb (by rw [h', bzero])
  exact flips nz (starts x hits) (starts (B x) bb)

#print axioms stop_square

/-- At the first available upper position x, a survivor would need
    x = c for the height filtration, and x+1 = 3c for the other
    filtration. Both alternative incoming conditions are explicit.
    The upper diagonal is c. Inputs live on the graded vector space. -/
theorem upper_test {M : Type} [Zero M] (b B : M → M) (x c : ℤ)
    (v : M) (even : M → Prop) (bzero : b 0 = 0)
    (starts : ∀ y, b y ≠ 0 → even y)
    (flips : B v ≠ 0 → even v → ¬even (B v))
    (comm : b (B v) = B (b v))
    (bn : x ≠ c → b v ≠ 0)
    (height : b v ≠ 0 → x + 1 ≠ 3*c → B (b v) ≠ 0)
    (first : x = 0 ∧ c ≠ 0 ∨ 0 < x ∧ c = 0) : False := by
  have hits := bn (by omega)
  exact height hits (by omega) (stop_square b B v even bzero starts flips comm hits)

#print axioms upper_test

/-- A page-two test at a pair of adjacent positions. Halving the
    diagonal entries in the integral equation is done before reduction. -/
theorem divide_step {R : Type} [CommRing R] [IsDomain R] (two : (2 : R) ≠ 0)
    (r s u v p q : R) (h : 2*r*v - p*(2*s) = (2*q)*u) :
    r*v - p*s = q*u := by
  apply mul_left_cancel₀ two
  calc
    _ = 2*r*v - p*(2*s) := by ring
    _ = _ := by rw [h, mul_assoc]

#print axioms divide_step

end Jones.PlaneSwitch
