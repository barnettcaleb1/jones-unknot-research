import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.Tactic.Linarith

/-!
# Cross-multiplied interpolation on a rectangular grid

All entries of the table are prescribed independently. The two polynomials
may vanish together at some nodes. The conclusion guarantees a nonzero
coefficient vector for the denominator, so the fraction exists over the
function field.
-/

namespace Jones.GridInterpolation

/-- Monomials of degree less than n in each variable. -/
abbrev Coeff (K : Type*) (n : ℕ) := Fin n × Fin n → K

variable {K : Type*} [Field K] {n m : ℕ}

/-- Evaluation is linear in the two-dimensional array of coefficients. -/
def eval (x y : K) : Coeff K n →ₗ[K] K where
  toFun P := ∑ i : Fin n, x ^ (i : ℕ) * ∑ j : Fin n, y ^ (j : ℕ) * P (i, j)
  map_add' P Q := by simp [mul_add, Finset.sum_add_distrib]
  map_smul' c P := by
    simp only [Pi.smul_apply, RingHom.id_apply, smul_eq_mul]
    simp_rw [mul_left_comm _ c, ← Finset.mul_sum, mul_left_comm _ c, ← Finset.mul_sum]

/-- Restrict to n distinct sample points before applying Vandermonde. -/
theorem line_zero {x : Fin m → K} (hx : Function.Injective x)
    (size : n ≤ m) (a : Fin n → K)
    (vanish : ∀ u, (∑ i : Fin n, x u ^ (i : ℕ) * a i) = 0) : a = 0 := by
  let f : Fin n → K := fun i => x (Fin.castLE size i)
  have hf : Function.Injective f := by
    intro i j h
    exact Fin.ext (congrArg (@Fin.val m) (hx h))
  exact Matrix.eq_zero_of_forall_index_sum_pow_mul_eq_zero hf
    (fun u => vanish (Fin.castLE size u))

/-- Successive univariate interpolation detects the zero coefficient array. -/
theorem grid_zero {x y : Fin m → K} (hx : Function.Injective x)
    (hy : Function.Injective y) (size : n ≤ m) (P : Coeff K n)
    (vanish : ∀ u v, eval (x u) (y v) P = 0) : P = 0 := by
  have row (v : Fin m) :
      (fun i : Fin n => ∑ j : Fin n, y v ^ (j : ℕ) * P (i, j)) = 0 :=
    line_zero hx size _ (fun u => vanish u v)
  have col (i : Fin n) : (fun j => P (i, j)) = 0 :=
    line_zero hy size _ (fun v => congrFun (row v) i)
  funext ⟨i, j⟩
  exact congrFun (col i) j

/-- One homogeneous equation at each pair of nodes. -/
def residual (x y : Fin m → K) (R : Fin m → Fin m → K) :
    Coeff K n × Coeff K n →ₗ[K] Coeff K m where
  toFun z u := eval (x u.1) (y u.2) z.1 - R u.1 u.2 * eval (x u.1) (y u.2) z.2
  map_add' a b := by
    funext u
    simp only [Prod.fst_add, Prod.snd_add, map_add, mul_add, Pi.add_apply]
    exact add_sub_add_comm _ _ _ _
  map_smul' c a := by
    funext u
    simp [mul_sub, mul_left_comm]

theorem interpolate {x y : Fin m → K} (hx : Function.Injective x)
    (hy : Function.Injective y) (size : n ≤ m) (free : m * m < n * n + n * n)
    (R : Fin m → Fin m → K) :
    ∃ P Q : Coeff K n, Q ≠ 0 ∧
      ∀ u v, eval (x u) (y v) P = R u v * eval (x u) (y v) Q := by
  have h : Module.finrank K (Coeff K m) <
      Module.finrank K (Coeff K n × Coeff K n) := by
    simpa only [Coeff, Module.finrank_prod, Module.finrank_pi, Fintype.card_prod,
      Fintype.card_fin] using free
  have hker := LinearMap.ker_ne_bot_of_finrank_lt (f := residual x y R) h
  obtain ⟨⟨P, Q⟩, heq, hn⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hker
  have eqs (u v) : eval (x u) (y v) P = R u v * eval (x u) (y v) Q :=
    sub_eq_zero.mp (congrFun (LinearMap.mem_ker.mp heq) (u, v))
  refine ⟨P, Q, ?_, eqs⟩
  intro hQ
  have hP := grid_zero hx hy size P (fun u v => by simpa [hQ] using eqs u v)
  exact hn (Prod.ext hP hQ)

/-- Bidegree at most (4D,4D) suffices for the (5D+1) by (5D+1) table. -/
theorem grid (D : ℕ) {x y : Fin (5 * D + 1) → K} (hx : Function.Injective x)
    (hy : Function.Injective y) (R : Fin (5 * D + 1) → Fin (5 * D + 1) → K) :
    ∃ P Q : Coeff K (4 * D + 1), Q ≠ 0 ∧
      ∀ u v, eval (x u) (y v) P = R u v * eval (x u) (y v) Q := by
  exact interpolate hx hy (by omega) (by nlinarith [Nat.zero_le D]) R

#print axioms line_zero
#print axioms grid_zero
#print axioms interpolate
#print axioms grid

end Jones.GridInterpolation
