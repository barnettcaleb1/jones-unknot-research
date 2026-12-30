import Mathlib.LinearAlgebra.Matrix.CharP
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FinCases

/-!
# A coefficient of the reciprocal of 1 + 4s + s² in prime characteristic

We work with the recurrence for the coefficients. Raising the shifted
companion matrix to the p-th power avoids a splitting field.
-/
namespace Jones.TrefoilResidue
open Matrix
variable {K : Type*} [Field K]

def A : Matrix (Fin 2) (Fin 2) K := !![-4, -1; 1, 0]

def Rec (c : ℕ → K) : Prop :=
  c 0 = 1 ∧ c 1 = -4 ∧ ∀ n, c (n+2) = -4 * c (n+1) - c n

theorem first_column {c : ℕ → K} (hc : Rec c) (n : ℕ) :
    (A ^ (n+1)) 0 0 = c (n+1) ∧ (A ^ (n+1)) 1 0 = c n := by
  obtain ⟨h₀,h₁,hrec⟩ := hc
  induction n with
  | zero => simp [A,h₀,h₁]
  | succ n ih =>
    rw [pow_succ' A (n+1)]
    simp only [Matrix.mul_apply, Fin.sum_univ_two, ih.1, ih.2]
    simp [A,hrec,sub_eq_add_neg]

theorem square_shift :
    (A (K := K) + 2)^2 = Matrix.scalar (Fin 2) 3 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [pow_two,A,Matrix.mul_apply,Fin.sum_univ_two,Matrix.ofNat_apply,
      Matrix.scalar_apply] <;> ring

variable {p : ℕ} [Fact p.Prime] [CharP K p]

omit [Fact p.Prime] in
private theorem three_ne_zero (hp : 5 ≤ p) : (3 : K) ≠ 0 := by
  intro h
  have hd := (CharP.cast_eq_zero_iff K p 3).mp (by simpa using h)
  have := Nat.le_of_dvd (by decide : 0 < 3) hd
  omega

private theorem odd_split (hp : 5 ≤ p) : p = 2*((p-1)/2)+1 := by
  obtain ⟨k,hk⟩ := (Fact.out : p.Prime).odd_of_ne_two (by omega)
  omega

theorem prime_coefficient {c : ℕ → K} (hc : Rec c) (hp : 5 ≤ p) :
    c (p-1) = 3^((p-1)/2) := by
  have h₂ : (2 : Matrix (Fin 2) (Fin 2) K) ^ p = 2 := by
    simpa only [one_add_one_eq_two,one_pow] using
      (add_pow_char_of_commute (R := Matrix (Fin 2) (Fin 2) K) p (Commute.one_right 1))
  have hm : (A (K := K) ^ p + 2) =
      Matrix.scalar (Fin 2) (3^((p-1)/2)) * (A (K := K) + 2) := by
    calc
      _ = (A (K := K) + 2)^p := by
        rw [add_pow_char_of_commute (R := Matrix (Fin 2) (Fin 2) K) p (Commute.ofNat_right A 2),h₂]
      _ = (A (K := K) + 2)^(2*((p-1)/2)+1) := by rw [← odd_split hp]
      _ = _ := by rw [pow_succ,pow_mul,square_shift,map_pow]
  have he := congrArg (fun M : Matrix (Fin 2) (Fin 2) K ↦ M 1 0) hm
  have hn := (first_column hc (p-1)).2
  rw [Nat.sub_add_cancel (show 1 ≤ p by omega)] at hn
  simp only [Matrix.add_apply,hn] at he
  simpa [A, Matrix.scalar_apply, Matrix.mul_apply, Fin.sum_univ_two,
    Matrix.ofNat_apply, Matrix.diagonal_apply] using he

theorem discriminant {c : ℕ → K} (hc : Rec c) (hp : 5 ≤ p) :
    c (p-1) = 12^((p-1)/2) := by
  have h₂ : (2 : K) ^ p = 2 := by
    rw [← one_add_one_eq_two,add_pow_char]
    simp
  have hn : (2 : K) ≠ 0 := by
    intro h
    have hd := (CharP.cast_eq_zero_iff K p 2).mp (by simpa using h)
    have := Nat.le_of_dvd (by decide : 0 < 2) hd
    omega
  have he : ((2 : K)^2)^((p-1)/2) = 1 := by
    apply mul_right_cancel₀ hn
    rw [← pow_mul,← pow_succ,← odd_split hp,h₂,one_mul]
  rw [prime_coefficient hc hp, show (12 : K) = 2^2 * 3 by ring, mul_pow,he,one_mul]

theorem nonzero {c : ℕ → K} (hc : Rec c) (hp : 5 ≤ p) : c (p-1) ≠ 0 := by
  rw [prime_coefficient hc hp]
  exact pow_ne_zero _ (three_ne_zero hp)

#print axioms first_column
#print axioms square_shift
#print axioms prime_coefficient
#print axioms discriminant
#print axioms nonzero
end Jones.TrefoilResidue
