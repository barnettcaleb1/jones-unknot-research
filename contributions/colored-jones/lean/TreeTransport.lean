import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Algebra.Ring.Basic
import Mathlib.Tactic.Abel

/-!
Tree transport. The arguments with additive maps also apply to parameter
derivatives, which are not linear over the function field. The construction
of the tree spaces and the interpretation of the gradings are external.
-/
namespace Jones.TreeTransport
section Gauge
variable {R : Type} [Ring R]

/-- Affine change of the twist in the crossing coordinate. -/
theorem conjugate (D X H : R)
    (comm : H*D + D*H = X) (kill : X*H = 0) (sq : H*H = 0) :
    (1+H)*D*(1+H) = D+X := by
  have cross : H*D*H = 0 := by
    rw [← comm, add_mul, mul_assoc D H, sq, mul_zero, add_zero] at kill
    exact kill
  rw [add_mul, one_mul, mul_add, mul_one, add_mul, cross, add_zero, ← comm]
  abel

/-- A one-coordinate upper triangular comparison has a constant change
of basis. The two-step term vanishes by the direction of the bit. -/
theorem triangular (U T : R) (cross : U*T*U = 0) :
    (1+U)*T*(1+U) = T + (U*T + T*U) := by
  rw [add_mul, one_mul, mul_add, mul_one, add_mul, cross, add_zero]
  abel

theorem combine (U T S : R) (square : U*U = 0) (two : U + U = 0) :
    ((1+U)*T*(1+U))*((1+U)*S*(1+U)) = (1+U)*(T*S)*(1+U) := by
  have invol : (1+U)*(1+U) = 1 := by
    rw [add_mul, one_mul, mul_add, mul_one, square, add_zero, add_assoc, two, add_zero]
  simp only [← mul_assoc]
  rw [mul_assoc _ (1+U) (1+U), invol, mul_one]
end Gauge

section Retract
variable {C V : Type} [AddCommGroup C] [AddCommGroup V]
variable (p : C →+ V) (i : V →+ C) (s D : C →+ C) (d : V →+ V)
    (hp : ∀ x, p (D x) = d (p x)) (hi : ∀ y, D (i y) = i (d y))
    (retract : ∀ x, i (p x) = x + D (s x) + s (D x))

include hp hi in
theorem descend (A : C →+ C) (ha : ∀ x, A (D x) = D (A x)) (y : V) :
    p (A (i (d y))) = d (p (A (i y))) := by
  rw [← hi, ha, hp]

include retract in
/-- The error in composing two comparisons factors through a homotopy
at the intermediate parameter. -/
theorem compose (A B : C →+ C) (src dst : C →+ C)
    (ha : ∀ x, A (D x) = dst (A x)) (hb : ∀ x, D (B x) = B (src x))
    (x : C) :
    A (i (p (B x))) = A (B x) + dst (A (s (B x))) + A (s (B (src x))) := by
  rw [retract, map_add, map_add, ha, hb]

include hp hi retract in
theorem curve (A B : C →+ C)
    (ha : ∀ x, A (D x) = D (A x)) (hb : ∀ x, B (D x) = D (B x))
    (comm : ∀ x, A (B x) = B (A x)) (y : V) :
    p (A (i (p (B (i y))))) - p (B (i (p (A (i y))))) =
        d (p (A (s (B (i y)))) - p (B (s (A (i y))))) +
        (p (A (s (B (i (d y))))) - p (B (s (A (i (d y)))))) := by
  rw [compose p i s D retract A B D D ha (fun x => (hb x).symm),
      compose p i s D retract B A D D hb (fun x => (ha x).symm)]
  simp only [map_add, map_sub, hp, hi, comm]
  abel

end Retract

section Radial
variable {C V : Type} [AddCommGroup C] [AddCommGroup V]

/-- Radial transport is the projected conjugate of the original weights. -/
theorem scale (p p' : C →+ V) (i : V →+ C) (G G' L : C →+ C) (W : V →+ V)
    (mult : ∀ x, L (G' x) = G (L x)) (compat : ∀ x, W (p' x) = p (L x))
    (y : V) :
    W (p' (G' (G (i y)))) = p (G (L (G (i y)))) := by
  rw [compat, mult]

/-- The scaling identity on a cycle up to one explicit boundary. -/
theorem cycle (p : C →+ V) (i : V →+ C) (G L s D : C →+ C) (d : V →+ V)
    (retract : ∀ x, i (p x) = x + D (s x) + s (D x))
    (proj : ∀ x, p (G (L (G (D x)))) = d (p (G (L (G x)))))
    (x : C) (hx : D x = 0) :
    p (G (L (G (i (p x))))) = p (G (L (G x))) + d (p (G (L (G (s x))))) := by
  rw [retract, hx, map_zero, add_zero, map_add, map_add, map_add, map_add, proj]

end Radial
section Harmonic
variable {V K : Type*} [AddCommGroup V] [AddCommGroup K]

/-- Anisotropy is enough for the kernel equality, including in
characteristic two. No positivity or ordering is needed. -/
theorem harmonic (B : V → V →+ K) (D Q : V →+ V)
    (aniso : ∀ x, B x x = 0 → x = 0)
    (adj : ∀ x y, B (D x) y = B x (Q y))
    (symm : ∀ x y, B x y = B y x)
    (sq : ∀ x, D (D x) = 0) (x : V) :
    D x + Q x = 0 ↔ D x = 0 ∧ Q x = 0 := by
  constructor
  · intro h
    have dx : D x = 0 := by
      apply aniso
      have hh := congrArg (B (D x)) h
      rw [map_add, map_zero] at hh
      have z : B (D x) (Q x) = 0 := by
        rw [← adj, sq]
        rw [symm, map_zero]
      rwa [z, add_zero] at hh
    rw [dx, zero_add] at h
    exact ⟨dx, h⟩
  · rintro ⟨dx, qx⟩
    rw [dx, qx, add_zero]

/-- A square-zero adjoint pair gives the same test via its
anticommutator. -/
theorem laplace (B : V → V →+ K) (D Q : V →+ V)
    (aniso : ∀ x, B x x = 0 → x = 0)
    (adj : ∀ x y, B (D x) y = B x (Q y))
    (symm : ∀ x y, B x y = B y x)
    (d2 : ∀ x, D (D x) = 0) (q2 : ∀ x, Q (Q x) = 0)
    (x : V) :
    D (Q x) + Q (D x) = 0 ↔ D x = 0 ∧ Q x = 0 := by
  let H := D + Q
  have hz (u v : V) : B (H u) v = B u (H v) := by
    change B (D u + Q u) v = B u (D v + Q v)
    rw [symm, map_add, map_add, symm v (D u), adj, ← adj v u, symm (D v), add_comm]
  have he : D (Q x) + Q (D x) = H (H x) := by
    simp only [H, AddMonoidHom.add_apply, map_add, d2, q2, zero_add, add_zero]
    exact add_comm _ _
  rw [he, ← harmonic B D Q aniso adj symm d2 x]
  change H (H x) = 0 ↔ H x = 0
  exact ⟨fun h => aniso _ (by rw [hz, h, map_zero]), fun h => by rw [h, map_zero]⟩

end Harmonic

section Splitting
variable {V : Type*} [AddCommGroup V]

/-- Restrict a projection to a coordinate summand. The kernel of its
off-block is exactly the sum of the two intersection spaces. -/
theorem split_kernel (P E : V →+ V) (sq : ∀ y, P (P y) = P y)
    {x : V} (ex : E x = x) :
    E (P x) = P x ↔ ∃ u v, x = u + v ∧ E u = u ∧ E v = v ∧
                              P u = u ∧ P v = 0 := by
  constructor
  · intro h
    refine ⟨P x, x - P x, ?_, h, ?_, sq x, ?_⟩
    · abel
    · rw [map_sub, ex, h]
    · rw [map_sub, sq, sub_self]
  · rintro ⟨u, v, rfl, hu, _, fu, fv⟩
    rw [map_add, fu, fv, add_zero, hu]

/-- For a pair shifting the level in opposite directions, a nonzero vector
in one coordinate class can be tested at every finer level separately. -/
theorem slice (D Q J K K₂ : V →+ V)
    (low : ∀ x, D (J x) = K (D x)) (high : ∀ x, Q (J x) = K₂ (Q x))
    {x : V} (dx : D x = 0) (qx : Q x = 0) :
    D (J x) = 0 ∧ Q (J x) = 0 := by
  rw [low, high, dx, qx, map_zero, map_zero]
  exact ⟨rfl, rfl⟩
end Splitting

end Jones.TreeTransport

#print axioms Jones.TreeTransport.conjugate
#print axioms Jones.TreeTransport.triangular
#print axioms Jones.TreeTransport.combine
#print axioms Jones.TreeTransport.descend
#print axioms Jones.TreeTransport.compose
#print axioms Jones.TreeTransport.curve
#print axioms Jones.TreeTransport.scale
#print axioms Jones.TreeTransport.cycle
#print axioms Jones.TreeTransport.harmonic
#print axioms Jones.TreeTransport.laplace
#print axioms Jones.TreeTransport.split_kernel
#print axioms Jones.TreeTransport.slice
