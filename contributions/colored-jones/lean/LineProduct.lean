import StableScalar

/-!
# Compressing two factorizations to a line

The outer product identities are inputs. In the application they
come from the generic line and the integrality of both sets of
coordinates. Rectangular matrices allow unrelated intermediate ranks.
-/
namespace Jones.LineProduct
open Matrix
variable {R I J K : Type*} [CommRing R] [Fintype I] [DecidableEq I]
  [Fintype J] [Fintype K]

theorem compose (D S T : Matrix I I R) (a b : R)
    (F : Matrix J I R) (G : Matrix I J R) (L : Matrix K I R) (M : Matrix I K R)
    (cyc : D * G = 0) (cocyc : F * D = 0)
    (ha : a • (1 : Matrix I I R) = G * F + D * S + S * D)
    (hb : b • (1 : Matrix I I R) = M * L + D * T + T * D) :
    let W := b • S + G * F * T
    (a*b) • (1 : Matrix I I R) = G * F * (M * L) + D * W + W * D := by
  have eq : b • (G * F) = G * F * (M * L) + G * F * T * D := by
    have h := congrArg (G * F * ·) hb
    rw [Matrix.mul_smul, Matrix.mul_one, Matrix.mul_add, Matrix.mul_add,
      ← Matrix.mul_assoc (G * F) D, Matrix.mul_assoc G F D, cocyc,
      Matrix.mul_zero, Matrix.zero_mul, add_zero, ← Matrix.mul_assoc (G*F) T] at h
    exact h
  dsimp only
  rw [mul_comm a b, ← smul_smul, ha, smul_add, smul_add, eq,
    Matrix.mul_add D, Matrix.add_mul, Matrix.mul_smul, Matrix.smul_mul,
    ← Matrix.mul_assoc D (G*F), ← Matrix.mul_assoc D G, cyc, Matrix.zero_mul,
    Matrix.zero_mul, add_zero]
  simp only [add_assoc, add_left_comm, add_comm]

/-- The reverse composite on the line is exact. -/
theorem compress (D S T : Matrix I I R) (a b : R)
    (F : Matrix J I R) (G : Matrix I J R) (L : Matrix K I R) (M : Matrix I K R)
    (cyc : D * G = 0) (cocyc : F * D = 0) (cocyc' : L * D = 0)
    (ha : a • (1 : Matrix I I R) = G * F + D * S + S * D)
    (hb : b • (1 : Matrix I I R) = M * L + D * T + T * D)
    (p : Matrix J Unit R) (q : Matrix Unit J R)
    (u : Matrix K Unit R) (v : Matrix Unit K R)
    (pq : F * M = p * v) (uv : L * G = u * q)
    (one : q * p = a • (1 : Matrix Unit Unit R))
    (two : v * u = b • (1 : Matrix Unit Unit R)) :
    ∃ (f : Matrix Unit I R) (g : Matrix I Unit R) (W : Matrix I I R),
      f * D = 0 ∧ D * g = 0 ∧ f * g = (a*b) • (1 : Matrix Unit Unit R) ∧
      (a*b) • (1 : Matrix I I R) = g * f + D * W + W * D := by
  refine ⟨v * L, G * p, b • S + G * F * T, ?_, ?_, ?_, ?_⟩
  · rw [Matrix.mul_assoc, cocyc', Matrix.mul_zero]
  · rw [← Matrix.mul_assoc, cyc, Matrix.zero_mul]
  · rw [Matrix.mul_assoc, ← Matrix.mul_assoc L, uv, Matrix.mul_assoc u,
      one, Matrix.mul_smul, Matrix.mul_one, Matrix.mul_smul, two, smul_smul]
  · have h := compose D S T a b F G L M cyc cocyc ha hb
    dsimp only at h
    rw [Matrix.mul_assoc G F (M * L), ← Matrix.mul_assoc F M L, pq,
      Matrix.mul_assoc p v, ← Matrix.mul_assoc G p] at h
    exact h

/-- Only a lift on the columns of G is required here. The equation
for the reverse product is obtained on homology in the application. -/
theorem mixed (D S : Matrix I I R) (a b : R)
    (F : Matrix J I R) (G : Matrix I J R)
    (g : Matrix I Unit R) (l : Matrix Unit J R) (T : Matrix I J R)
    (cyc : D * g = 0) (cocyc : F * D = 0)
    (ha : a • (1 : Matrix I I R) = G * F + D * S + S * D)
    (lift : b • G = g * l + D * T)
    (rev : l * (F * g) = (a*b) • (1 : Matrix Unit Unit R)) :
    let f := l * F
    let W := b • S + T * F
    f * D = 0 ∧ D * g = 0 ∧ f * g = (a*b) • (1 : Matrix Unit Unit R) ∧
      (a*b) • (1 : Matrix I I R) = g * f + D * W + W * D := by
  refine ⟨?_, cyc, ?_, ?_⟩
  · rw [Matrix.mul_assoc, cocyc, Matrix.mul_zero]
  · rw [Matrix.mul_assoc, rev]
  · rw [mul_comm a b, ← smul_smul, ha, smul_add, smul_add,
        ← Matrix.smul_mul b G, lift, Matrix.add_mul, Matrix.mul_add D,
        Matrix.add_mul, Matrix.mul_smul, Matrix.smul_mul,
        Matrix.mul_assoc T F D, cocyc, Matrix.mul_zero, add_zero]
    simp only [Matrix.mul_assoc, add_comm, add_left_comm, add_assoc]

#print axioms mixed
#print axioms compose
#print axioms compress
end Jones.LineProduct
