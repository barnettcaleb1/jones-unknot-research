import Mathlib.LinearAlgebra.Matrix.Adjugate
import Mathlib.Tactic.Ring
import Minor
import Scale
import Paths

/-! Apply the proved determinant and scaling identities to the linear
bound. The valuation assumptions are explicit fields of Jones.Paths.Tower. -/
namespace Jones.Certificate
open Matrix Paths

def weight (a : ℕ) := (4:ℤ)^a * ↑(Nat.factorial (2*a+1))
def chooseEntry (n a : ℕ) : ℤ := ↑((n+a).choose (2*a+1))

theorem weight_ne (a : ℕ) : weight a ≠ 0 :=
  mul_ne_zero (pow_ne_zero _ (by decide))
    (Int.ofNat_ne_zero.mpr (Nat.factorial_ne_zero _))

theorem sum_fin (v : ℕ → ℤ) (r : ℕ) : Paths.sum v r = ∑ i : Fin r, v i.val := by
  rw [← Finset.sum_range v]
  induction r with
  | zero => simp [Paths.sum]
  | succ r ih => rw [Paths.sum, ih, Finset.sum_range_succ]

def table {r : ℕ} (n a : ℕ → ℕ) : Matrix (Fin r) (Fin r) ℤ :=
  Matrix.of fun i j => chooseEntry (n i) (a j)

theorem positive (r : ℕ) (n a : ℕ → ℕ) (ha : increasing a r) (hn : increasing n r)
    (hits : ∀ j, j < r → 0 < a j ∧ a j < n j) : 0 < (table (r := r) n a).det := by
  let s : Fin r → ℕ := fun j => a j + 1
  let h : Fin r → ℕ := fun j => 2*a j + 1
  let x : Fin r → ℕ := fun i => n i
  have hs : StrictMono s := by
    intro i j hij
    exact Nat.succ_lt_succ (ha _ _ hij j.isLt)
  have hh : StrictMono h := by
    intro i j hij
    have := ha i j hij j.isLt
    unfold h
    omega
  have hx : StrictMono x := fun i j hij => hn _ _ hij j.isLt
  have he : table (r := r) n a = Minor.M s h x := by
    ext i j
    simp only [table, Minor.M, Matrix.of_apply, chooseEntry, Minor.bin, s, h, x]
    split
    · rw [show n i - (a j + 1) + (2*a j + 1) = n i + a j by omega]
    · rw [Nat.choose_eq_zero_of_lt (by omega), Nat.cast_zero]
  rw [he]
  exact Minor.positive s h x hs hh hx (fun i => (hits i i.isLt).2)

theorem pathMinors : PathMinors := by
  intro r a n v _ ha hn hits van i hi
  let T := table (r := r) n a
  let c : Fin r → ℤ := fun j => weight (a j) * v j
  have nz : T.det ≠ 0 := ne_of_gt (positive r n a ha hn hits)
  have ker : T *ᵥ c = 0 := by
    funext j
    have hh := van j.val j.isLt
    rw [sum_fin] at hh
    change (∑ k : Fin r, chooseEntry (n j) (a k) * (weight (a k) * v k)) = 0
    rw [← mul_zero (↑(n j):ℤ), ← hh, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro k _
    rw [show (↑(n j) : ℤ) * (v k * entry (n j) (a k)) =
      v k * ((↑(n j) : ℤ) * entry (n j) (a k)) by ring, Scale.entry_bin]
    unfold chooseEntry weight
    ring
  have eq := congrArg (fun z => T.adjugate *ᵥ z) ker
  rw [mulVec_mulVec, adjugate_mul, smul_mulVec, one_mulVec, mulVec_zero] at eq
  have pt : T.det * (weight (a i) * v i) = 0 := congrFun eq ⟨i, hi⟩
  exact (mul_eq_zero.mp ((mul_eq_zero.mp pt).resolve_left nz)).resolve_left (weight_ne _)

theorem linear (T : Paths.Tower) (N : ℕ) :
    T.total N ≤ 3 * T.k 0 - 4 := by
  obtain ⟨h,g⟩ := T.linear_saved pathMinors N
  exact h.trans g

#print axioms pathMinors
#print axioms linear
end Jones.Certificate
