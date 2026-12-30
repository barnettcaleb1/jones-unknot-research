import ForkSquare
import FloerSpacing

/-!
# A local obstruction from the square of a basepoint exchange

Specialize U and V to one *after* taking the two formal derivatives P
and Q. Only columns which can participate in the square are required.
The active optional pair Z,Z' is allowed to mediate a correction to the
triangular action. Neither the knot complex nor its transfer from a
diagram is constructed here.
-/
namespace Jones.ForkObstruction

variable {k M : Type*} [CommRing k] [Nontrivial k] [AddCommGroup M] [Module k M]

structure LocalData (k M : Type*) [CommRing k] [AddCommGroup M] [Module k M] where
  X : M
  X' : M
  Y : M
  Y' : M
  Z : M
  Z' : M
  R : M
  C : M
  D : M →ₗ[k] M
  F : M →ₗ[k] M
  P : M →ₗ[k] M
  Q : M →ₗ[k] M
  H : M →ₗ[k] M
  a : k
  a' : k
  b : k
  b' : k
  c : k
  c' : k
  h : k
  ind : ∀ x y : k, x • Z + y • C = 0 → x = 0 ∧ y = 0
  square : ∀ v, F (F v) = v + P (Q v) + (D (H v) + H (D v))
  dy : D Y = X + R
  dy' : D Y' = X' + R
  qy : Q Y = 0
  qy' : Q Y' = X'
  px' : P X' = C
  hy : H Y = 0
  hy' : H Y' = 0
  hx : H X = 0
  hx' : H X' = 0
  hr : H R = h • C
  fc : F C = C
  fy : F Y = Y' + a • Z' + b • C
  fy' : F Y' = Y + a' • Z + b' • C
  mid : (a = 0 ∧ a' = 0) ∨
    (F Z = Z' + c • C ∧ F Z' = Z + c' • C ∧ D Z = 0 ∧ Q Z = 0 ∧ H Z = 0)

theorem impossible (u : LocalData k M) : False := by
  apply ForkSquare.noForkSquare u.F u.Y u.Y' u.Z u.Z' u.C u.a u.a' u.b u.b' u.c u.c' u.h
    u.ind u.fc u.fy u.fy'
  · simp only [u.square u.Y, u.qy, u.dy, u.hy, map_zero, map_add, u.hx, u.hr,
      add_zero, zero_add]
  · simp only [u.square u.Y', u.qy', u.px', u.dy', u.hy', map_zero, map_add,
      u.hx', u.hr, zero_add, add_smul, one_smul, add_assoc]
  · rcases u.mid with off | ⟨a,b,d,q,h⟩
    · exact Or.inl off
    · refine Or.inr ⟨a,b,?_⟩
      simp only [u.square u.Z, q, d, h, map_zero, add_zero]

/-- In the single-extra-pair case the moment and the central slot cost
force the genus where the local calculation applies. Identification of
the columns in this residual case is the remaining input. -/
theorem no_single_pair {g b e : ℤ} (hg : 2 ≤ g) (hb : 0 < b) (top : b < g)
    (bb : b%2 = 1) (eq : b^2 = 2*g-1) (side : e = 1 ∨ e = -1)
    (cost : FloerSpacing.far (g-2) + FloerSpacing.far (e+b-1) +
      FloerSpacing.far (e-b+1) ≤ 2)
    (identify : g = 5 → b = 3 → Nonempty (LocalData k M)) : False := by
  obtain ⟨h₁,h₂⟩ := FloerSpacing.last_genus hg hb top bb eq side cost
  obtain ⟨u⟩ := identify h₁ h₂
  exact impossible u

#print axioms impossible
#print axioms no_single_pair
end Jones.ForkObstruction
