import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.Data.Nat.Choose.Sum

namespace Jones.Minor
open Matrix Finset

/-!
Strict positivity of the admissible binomial path minors. We work with
the transpose, indexed by a target n on the row and a source (s,h) on the
column. The induction uses differences of consecutive rows and the
multilinearity of the determinant. The application has s=a+1 and h=2a+1.
-/

def bin (s h x : ℕ) : ℤ :=
  if s ≤ x then ↑((x-s+h).choose h) else 0

lemma bin_sum (s h x : ℕ) : ∑ y ∈ range (x+1), bin s h y = bin s (h+1) x := by
  induction x with
  | zero =>
    by_cases e : s = 0
    · simp [e, bin]
    · simp [bin, show ¬s ≤ 0 by omega]
  | succ x ih =>
    rw [sum_range_succ, ih]
    by_cases h1 : s ≤ x
    · have h2 : s ≤ x+1 := by omega
      simp only [bin, ite_eq_left h1, ite_eq_left h2]
      rw [show x+1-s+(h+1) = (x-s+(h+1))+1 by omega, Nat.choose_succ_succ,
        show x+1-s+h = x-s+(h+1) by omega, Nat.cast_add, add_comm]
    · by_cases h2 : s ≤ x+1
      · have e : s = x+1 := by omega
        simp [bin, e]
      · simp [bin, h1, h2]

variable {r : ℕ}

def M (s h n : Fin r → ℕ) : Matrix (Fin r) (Fin r) ℤ :=
  Matrix.of fun i j => bin (s j) (h j) (n i)

def predIdx (i : Fin r) : Fin r := ⟨i.val-1, by omega⟩

def start (n : Fin r → ℕ) (i : Fin r) :=
  if 0 < i.val then n (predIdx i) + 1 else 0

def D (r : ℕ) : Matrix (Fin r) (Fin r) ℤ :=
  1 - Matrix.of (fun i j => if 0 < i.val ∧ j = predIdx i then 1 else 0)

lemma det_D : (D r).det = 1 := by
  rw [Matrix.det_of_isLowerTriangular]
  · have hn : ∀ i : Fin r, ¬(0 < i.val ∧ i = predIdx i) := by
      intro i
      simp only [Fin.ext_iff, predIdx]
      omega
    simp [D, hn]
  · intro i j h
    change i < j at h
    have hn : ¬(0 < i.val ∧ j = predIdx i) := by
      simp only [Fin.ext_iff, predIdx]
      omega
    simp [D, hn, ne_of_lt h]

lemma diff (A : Matrix (Fin r) (Fin r) ℤ) (i j : Fin r) :
    (D r * A) i j = A i j - (if 0 < i.val then A (predIdx i) j else 0) := by
  rw [D, sub_mul, one_mul, Matrix.sub_apply, Matrix.mul_apply]
  by_cases hi : 0 < i.val <;> simp [hi]

lemma le_start {n : Fin r → ℕ} (hn : StrictMono n) {i j : Fin r} (h : i < j) :
    n i < start n j := by
  have h0 : 0 < j.val := by omega
  have h1 : i ≤ predIdx j := by change i.val ≤ j.val-1; omega
  rw [start, ite_eq_left h0]
  exact Nat.lt_succ_of_le (hn.monotone h1)

lemma start_le {n : Fin r → ℕ} (hn : StrictMono n) (i : Fin r) :
    start n i ≤ n i := by
  rw [start]
  split
  · exact hn (by change i.val-1 < i.val; omega)
  · omega

lemma entry_diff {s h n : Fin r → ℕ} (hn : StrictMono n) (i j : Fin r) (hj : 0 < h j) :
    (D r * M s h n) i j =
      ∑ x ∈ Ico (start n i) (n i + 1), bin (s j) (h j - 1) x := by
  rw [diff, sum_Ico_eq_sub _ (Nat.le_succ_of_le (start_le hn i)), bin_sum,
    Nat.sub_add_cancel hj]
  unfold start
  split <;> simp [bin_sum, Nat.sub_add_cancel hj, M]


def Good (x : ℤ) (P : Prop) := 0 ≤ x ∧ (P → 0 < x)

lemma sums_good (A : Matrix (Fin r) (Fin r) ℤ) (s h n lo : Fin r → ℕ)
    (interval : ∀ i, lo i ≤ n i)
    (apart : ∀ i j, i < j → n i < lo j)
    (rows : ∀ i j, A i j = ∑ x ∈ Ico (lo i) (n i + 1), bin (s j) (h j) x)
    (ih : ∀ x, StrictMono x → Good (M s h x).det (∀ i, s i ≤ x i)) :
    Good A.det (∀ i, s i ≤ n i) := by
  let K (i : Fin r) := Ico (lo i) (n i + 1)
  let f (_ : Fin r) (x : ℕ) (j : Fin r) := bin (s j) (h j) x
  have eq : A.det = ∑ x ∈ Fintype.piFinset K, (M s h x).det := by
    have e : A = Matrix.of (fun i => ∑ x ∈ K i, f i x) := by
      ext i j
      simp only [Matrix.of_apply, Finset.sum_apply]
      exact rows i j
    rw [e]
    exact Matrix.detRowAlternating.toMultilinearMap.map_sum_finset f K
  rw [eq]
  have ok (x : Fin r → ℕ) (hx : x ∈ Fintype.piFinset K) : StrictMono x := by
    intro i j hij
    have hb := Fintype.mem_piFinset.mp hx
    have hu := mem_Ico.mp (hb i)
    have hl := mem_Ico.mp (hb j)
    have := apart i j hij
    omega
  have nn : ∀ x ∈ Fintype.piFinset K, 0 ≤ (M s h x).det :=
    fun x hx => (ih x (ok x hx)).1
  refine ⟨sum_nonneg nn, ?_⟩
  intro hits
  have hn : n ∈ Fintype.piFinset K := Fintype.mem_piFinset.mpr
    (fun i => mem_Ico.mpr ⟨interval i, Nat.lt_succ_self _⟩)
  exact sum_pos' nn ⟨n, hn, (ih n (ok n hn)).2 hits⟩


lemma col_zero (A : Matrix (Fin (r+1)) (Fin (r+1)) ℤ)
    (one : A 0 0 = 1) (rest : ∀ i, i ≠ 0 → A i 0 = 0) :
    A.det = (A.submatrix Fin.succ Fin.succ).det := by
  rw [Matrix.det_succ_column_zero, sum_eq_single 0]
  · simp [one]
  · intro b _ hb
    simp [rest b hb]
  · simp

/-- Nonnegativity for all ordered data and strict positivity on the
admissible chart, by induction on a strict bound on the heights. -/
theorem good_aux (H : ℕ) {r : ℕ} {s h n : Fin r → ℕ}
    (cap : ∀ j, h j < H) (hs : StrictMono s) (hh : StrictMono h) (hn : StrictMono n) :
    Good (M s h n).det (∀ i, s i ≤ n i) := by
  induction H generalizing r with
  | zero =>
    cases r with
    | zero => simp [Good, Matrix.det_fin_zero]
    | succ r => exact False.elim ((Nat.not_lt_zero _) (cap 0))
  | succ H ih =>
    cases r with
    | zero => simp [Good, Matrix.det_fin_zero]
    | succ r =>
      by_cases hit : s 0 ≤ n 0
      · have de : (D (r+1) * M s h n).det = (M s h n).det := by
          rw [Matrix.det_mul, det_D, one_mul]
        rw [← de]
        by_cases a : h 0 = 0
        · have one : (D (r+1) * M s h n) 0 0 = 1 := by
            rw [diff]
            simp [M, bin, a, hit]
          have rest (i : Fin (r+1)) (hi : i ≠ 0) : (D (r+1) * M s h n) i 0 = 0 := by
            have hi' : 0 < i.val := by
              apply Nat.pos_of_ne_zero
              exact fun e => hi (Fin.ext e)
            have h1 := hit.trans (hn.monotone (Fin.zero_le i))
            have h2 := hit.trans (hn.monotone (Fin.zero_le (predIdx i)))
            rw [diff, ite_eq_left hi']
            simp [M, bin, a, h1, h2]
          rw [col_zero _ one rest]
          have pos (j : Fin r) : 0 < h j.succ :=
            a ▸ hh (Fin.succ_pos j)
          let f (j : Fin r) := s j.succ
          let g (j : Fin r) := h j.succ - 1
          have sf : StrictMono f := hs.comp Fin.strictMono_succ
          have sg : StrictMono g := by
            intro i j hij
            have h1 := hh (Fin.strictMono_succ hij)
            have h2 := pos i
            unfold g
            omega
          have bg (i : Fin r) : g i < H := by
            have := cap i.succ
            have := pos i
            unfold g
            omega
          have use := sums_good ((D (r+1) * M s h n).submatrix Fin.succ Fin.succ)
            f g (fun i => n i.succ) (fun i => start n i.succ)
            (fun i => start_le hn i.succ) (fun _ _ e => le_start hn (Fin.strictMono_succ e))
            (fun i j => entry_diff hn i.succ j.succ (pos j))
            (fun _ hu => ih bg sf sg hu)
          exact ⟨use.1, fun ht => use.2 (fun i => ht i.succ)⟩
        · have pos (j : Fin (r+1)) : 0 < h j :=
            lt_of_lt_of_le (Nat.pos_of_ne_zero a) (hh.monotone (Fin.zero_le j))
          let g (j : Fin (r+1)) := h j - 1
          have sg : StrictMono g := by
            intro i j hij
            have h1 := hh hij
            have h2 := pos i
            unfold g
            omega
          have bg (i : Fin (r+1)) : g i < H := by
            have := cap i
            have := pos i
            unfold g
            omega
          exact sums_good _ s g n (start n)
            (start_le hn) (fun _ _ e => le_start hn e)
            (fun i j => entry_diff hn i j (pos j))
            (fun _ hu => ih bg hs sg hu)
      · have e : (M s h n).det = 0 := by
          apply Matrix.det_eq_zero_of_row_eq_zero 0
          intro j
          have na : ¬s j ≤ n 0 := fun e => hit ((hs.monotone (Fin.zero_le j)).trans e)
          simp [M, bin, na]
        rw [e]
        exact ⟨le_refl _, fun ht => False.elim (hit (ht 0))⟩


theorem nonnegative {r : ℕ} (s h n : Fin r → ℕ)
    (hs : StrictMono s) (hh : StrictMono h) (hn : StrictMono n) :
    0 ≤ (M s h n).det :=
  (good_aux (univ.sup h + 1)
    (fun j => Nat.lt_succ_of_le (le_sup (f := h) (mem_univ j))) hs hh hn).1

theorem positive {r : ℕ} (s h n : Fin r → ℕ)
    (hs : StrictMono s) (hh : StrictMono h) (hn : StrictMono n)
    (hits : ∀ i, s i ≤ n i) : 0 < (M s h n).det :=
  (good_aux (univ.sup h + 1)
    (fun j => Nat.lt_succ_of_le (le_sup (f := h) (mem_univ j))) hs hh hn).2 hits

#print axioms nonnegative
#print axioms positive

end Jones.Minor
