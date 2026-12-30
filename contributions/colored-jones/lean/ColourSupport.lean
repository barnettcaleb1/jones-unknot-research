import Mathlib.LinearAlgebra.Matrix.Adjugate

/-!
# From one acyclic fibre to an annihilator on the original complex

A contraction modulo a maximal ideal is represented by any lift H.
Using the *square* of a determinant makes the argument work even in
the presence of zero divisors. The polygon balancing rule that lets
this scalar act on a matrix coefficient is an independent input.
-/
namespace Jones.ColourSupport
open Matrix
variable {R k S n : Type*} [CommRing R] [Field k] [CommRing S]
    [IsDomain S] [DecidableEq n] [Fintype n]

theorem det_homotopy (D H : Matrix n n R) (sq : D*D = 0) :
    ∃ K : Matrix n n R, D*K + K*D = (D*H + H*D).det ^ 2 • (1 : Matrix n n R) := by
  let A := D*H + H*D
  let B := A.adjugate
  have ab : A*B = A.det • (1 : Matrix n n R) := A.mul_adjugate
  have ba : B*A = A.det • (1 : Matrix n n R) := A.adjugate_mul
  have comm : A*D = D*A := by
    dsimp [A]
    rw [add_mul, mul_add, mul_assoc H, ← mul_assoc D D, sq, zero_mul, mul_zero,
        zero_add, add_zero, mul_assoc]
  have rel : A.det • (D*B) = A.det • (B*D) := by
    calc
      _ = B*A*(D*B) := by rw [ba, Matrix.smul_mul, one_mul]
      _ = B*(D*(A*B)) := by rw [mul_assoc B, ← mul_assoc A, comm, mul_assoc D]
      _ = _ := by rw [ab, Matrix.mul_smul, mul_one, Matrix.mul_smul]
  refine ⟨A.det • (H*B), ?_⟩
  calc
    _ = A.det • (D*H*B) + H*(A.det • (B*D)) := by
      rw [Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_smul, mul_assoc, mul_assoc]
    _ = A.det • (A*B) := by
      rw [← rel, Matrix.mul_smul, ← smul_add, ← mul_assoc H]
      exact congrArg (A.det • ·) (add_mul (D*H) (H*D) B).symm
    _ = _ := by rw [ab, smul_smul, ← pow_two]

theorem lifted (D H : Matrix n n R) (sq : D*D = 0) (π : R →+* k)
    (res : π.mapMatrix D * π.mapMatrix H + π.mapMatrix H * π.mapMatrix D = 1) :
    ∃ s : R, π s = 1 ∧ ∃ K : Matrix n n R, D*K + K*D = s • (1 : Matrix n n R) := by
  refine ⟨(D*H + H*D).det ^ 2, ?_, det_homotopy D H sq⟩
  rw [map_pow, RingHom.map_det, map_add, map_mul, map_mul, res, det_one, one_pow]

/-- An entry killed by every null-homotopic scalar vanishes on a
family of characters passing through the chosen point. -/
theorem vanish (D H : Matrix n n R) (sq : D*D = 0)
    (family : R →+* S) (point : S →+* k)
    (res : let π := point.comp family
           π.mapMatrix D * π.mapMatrix H + π.mapMatrix H * π.mapMatrix D = 1)
    (v : S) (balance : ∀ s : R, ∀ K : Matrix n n R,
      D*K + K*D = s • (1 : Matrix n n R) → family s * v = 0) :
    v = 0 := by
  obtain ⟨s, h, K, hK⟩ := lifted D H sq (point.comp family) res
  refine (mul_eq_zero.mp (balance s K hK)).resolve_left ?_
  intro bad
  rw [RingHom.comp_apply, bad, map_zero] at h
  exact zero_ne_one h

#print axioms det_homotopy
#print axioms lifted
#print axioms vanish
end Jones.ColourSupport
