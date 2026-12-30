import Mathlib.Algebra.Module.LinearMap.Prod
import Mathlib.Tactic.Abel

/-!
# A cap with two copies of a complex

Use pairs for the through space V and the return space W. The three blocks
of the cap are V, W and bW. All checks are equations in a module over a
commutative ring. No realization by a tangle is assumed.
-/

namespace Jones.CapBlock

abbrev Row (H : Type*) := H × H
abbrev Cap (H : Type*) := Row H × Row H × Row H

variable {R H : Type*} [CommRing R] [AddCommGroup H] [Module R H]

def through (δ : H →ₗ[R] H) (x : Row H) : Row H := (δ x.1, -δ x.2)

def M (x : Row H) : Row H := (x.1, 0)
def N (w : Row H) : Row H := (0, w.2)
def B (w : Row H) : Row H := (0, w.1)

def L (δ : H →ₗ[R] H) (u : R) (w : Row H) : Row H :=
  (-δ w.1 + u • w.2, δ w.2)

def dot (z : R) (c : Cap H) : Cap H := (0, 0, c.2.1 - (2*z) • c.2.2)

def d (δ : H →ₗ[R] H) (u z : R) (c : Cap H) : Cap H :=
  (through δ c.1 + N c.2.1, (2*z) • M c.1 + L δ u c.2.1,
    M c.1 + B c.2.1 + L δ u c.2.2 - (2*z) • B c.2.2)

variable (δ : H →ₗ[R] H) (u z v : R)

theorem dot_square (c : Cap H) : dot z (dot z c) = -(2*z) • dot z c := by
  simp [dot, neg_smul]

theorem commutes (c : Cap H) : d δ u z (dot z c) = dot z (d δ u z c) := by
  ext <;> simp [d, dot, through, L, M, N, B, smul_sub, smul_add,
    smul_comm u (2*z)] <;> abel

theorem curvature (sq : ∀ x, δ (δ x) = 0) (c : Cap H) :
    d δ u z (d δ u z c) = u • dot z c := by
  ext <;> simp [d, dot, through, L, M, N, B, sq, smul_sub, smul_add,
    smul_comm u (2*z)] <;> abel

def capHomotopy (c : Cap H) : Cap H :=
  ((c.2.2.1, 0), (c.2.2.2, c.1.2), 0)

theorem origin (c : Cap H) :
    d δ 0 0 (capHomotopy c) + capHomotopy (d δ 0 0 c) = c := by
  ext <;> simp [d, capHomotopy, through, L, M, N, B]

theorem B_square (w : Row H) : B (B w) = 0 := rfl

theorem inverse (w : Row H) :
    (w + v • B w) - v • B (w + v • B w) = w ∧
    (w - v • B w) + v • B (w - v • B w) = w := by
  constructor <;> ext <;> simp [B]

def transfer (δ : H →ₗ[R] H) (v : R) (x : Row H) : Row H :=
  through δ x + v • N (M x + v • B (M x))

theorem transfer_formula (x : Row H) :
    transfer δ v x = through δ x + v^2 • B x := by
  ext <;> simp [transfer, B, M, N, sq, mul_smul]

theorem transfer_square (sq : ∀ x, δ (δ x) = 0) (x : Row H) :
    transfer δ v (transfer δ v x) = 0 := by
  ext <;> simp [transfer_formula, through, B, sq]

def reverse (x : Row H) : Row H := (x.2, 0)

theorem transfer_homotopy (x : Row H) :
    transfer δ v (reverse x) + reverse (transfer δ v x) = v^2 • x := by
  ext <;> simp [transfer_formula, reverse, through, B]

#print axioms dot_square
#print axioms commutes
#print axioms curvature
#print axioms origin
#print axioms B_square
#print axioms inverse
#print axioms transfer_formula
#print axioms transfer_square
#print axioms transfer_homotopy

end Jones.CapBlock
