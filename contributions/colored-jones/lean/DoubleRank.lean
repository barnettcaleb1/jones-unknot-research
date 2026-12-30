import BarPairing

/-!
# Rank bounds for the two-copy surgery

The surgery projection and finite-module estimates are inputs.
The arithmetic uses both target parities, including their overlap.
-/
namespace Jones.DoubleRank
open Finset Jones.BarPairing
variable {ι : Type*} [Fintype ι]

theorem sq_lower (x : ℤ) (hx : 0 ≤ x) : x ≤ x*x := by
  by_cases h : x = 0
  · simp [h]
  · have h' : 1 ≤ x := by omega
    simpa using mul_le_mul_of_nonneg_left h' hx

theorem diagonal (a : Tails ι) (he : ∀ i, 0 ≤ a.e i) (ho : ∀ i, 0 ≤ a.o i) :
    a.total ≤ a.same a := by
  exact sum_le_sum (fun i _ => add_le_add (sq_lower _ (he i)) (sq_lower _ (ho i)))

theorem overlap (x y : ι → ℤ) (hx : ∀ i, 0 ≤ x i) (h : 2 ≤ ∑ i, x i)
    (nest : ∀ i, x i ≠ 0 → 1 ≤ y i) : 2 ≤ ∑ i, x i * y i := by
  refine le_trans h (sum_le_sum fun i _ => ?_)
  by_cases hi : x i = 0
  · simp [hi]
  · simpa using mul_le_mul_of_nonneg_left (nest i hi) (hx i)

theorem opposite (a : Tails ι) (he : ∀ i, 0 ≤ a.e i) (ho : ∀ i, 0 ≤ a.o i)
    (le : 2 ≤ ∑ i, a.e i) (lo : 2 ≤ ∑ i, a.o i)
    (nest : (∀ i, a.e i ≠ 0 → 1 ≤ a.o i) ∨ (∀ i, a.o i ≠ 0 → 1 ≤ a.e i)) :
    4 ≤ a.opp a := by
  unfold Tails.opp
  rw [sum_add_distrib]
  have eq : (∑ i, a.e i * a.o i) = ∑ i, a.o i * a.e i :=
    sum_congr rfl (fun i _ => mul_comm _ _)
  rcases nest with h | h
  · have := overlap a.e a.o he le h
    omega
  · have := overlap a.o a.e ho lo h
    omega

theorem sharpen (e o om T E O Om d r j full : ℤ)
    (he : 2 ≤ e) (ho : 0 ≤ o) (hm : 2 ≤ max o om) (ht : 6 ≤ T)
    (hE : 2*e+T ≤ E) (hO : 2*o+4 ≤ O) (hmix : Om-O = 2*(om-o))
    (length : 4 ≤ Om-O → 10 ≤ j) (euler : O+j ≤ full)
    (hr : 0 ≤ r) (gap : full-E ≤ r*(r+1)) (hd : E+O+r ≤ d) : 16 ≤ d := by
  by_contra bad
  have := length (by omega)
  have small : r = 0 ∨ r = 1 := by omega
  rcases small with h | h <;> rw [h] at gap <;> omega

theorem rank_bound (a : Tails ι) (e o om E O Om d r j full hf kh : ℤ)
    (ae : ∀ i, 0 ≤ a.e i) (ao : ∀ i, 0 ≤ a.o i)
    (le : 2 ≤ ∑ i, a.e i) (lo : 2 ≤ ∑ i, a.o i)
    (nest : (∀ i, a.e i ≠ 0 → 1 ≤ a.o i) ∨ (∀ i, a.o i ≠ 0 → 1 ≤ a.e i))
    (he : 2 ≤ e) (ho : 0 ≤ o) (hm : 2 ≤ max o om) (ht : 6 ≤ a.total)
    (hE : E = 2*e + a.same a) (hO : O = 2*o + a.opp a) (hM : Om = 2*om + a.opp a)
    (length : 4 ≤ Om-O → 10 ≤ j) (euler : O+j ≤ full)
    (hr : 0 ≤ r) (gap : full-E ≤ r*(r+1)) (hd : E+O+r ≤ d)
    (surgery : 1+4*d ≤ hf) (cover : hf ≤ kh) : 65 ≤ hf ∧ 65 ≤ kh := by
  have same := diagonal a ae ao
  have opp := opposite a ae ao le lo nest
  have := sharpen e o om a.total E O Om d r j full he ho hm ht
    (by omega) (by omega) (by omega) length euler hr gap hd
  omega

/- The next input expresses the residue classes of a module pulled back
along x = U^2, y = V^2. -/
theorem squares (x y z w d : ℤ) (dx : w ≤ x) (dy : w ≤ y)
    (dz : w ≤ z) (residue : d = x+y+z) : 3*(2*w) ≤ 2*d := by omega

theorem small_gap (r gap : ℤ) (hr : 0 ≤ r) (hb : gap ≤ r*(r+1)) :
    (3 ≤ gap → 2 ≤ r) ∧ (7 ≤ gap → 3 ≤ r) := by
  by_cases h : 3 ≤ r
  · omega
  have small : r = 0 ∨ r = 1 ∨ r = 2 := by omega
  rcases small with h | h | h <;> rw [h] at hb <;> omega

set_option maxHeartbeats 620000 in
/-- The last four hypotheses use the cyclic presentation and its
square-variable descent. All counts are integers. -/
theorem twenty (a b c A B P F W d r diff : ℤ)
    (ha : 2 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hm : 2 ≤ max b c)
    (hA : 1 ≤ A) (hB : 1 ≤ B) (hP : a + min b c ≤ P)
    (hh : 2 ≤ A → 2 = a → b = 0 → c = 2 → 3 ≤ P)
    (hF : 0 ≤ F) (ht : 3 ≤ A+B → 2 ≤ F)
    (hw : W = 4*a + 3*b + c + 2*P + F)
    (hr : 0 ≤ r) (hd : W+r ≤ d) (hgap : diff ≤ r*(r+1))
    (h4 : 2 ≤ c-b → 10+4*b+4*P-W ≤ diff)
    (h6 : 3 ≤ c-b → 21+4*b+4*P-W ≤ diff)
    (tiny : a = 2 → A+B = 2 → b ≠ 1 ∧ c ≠ 1)
    (square : a = 2 → A+B = 2 → b = 0 → c = 2)
    (left : a = 2 → A = 1 → b = 0 → c = 2 → 3*W ≤ 2*d)
    (right : a = 2 → B = 1 → c = 0 → b = 2 → 3*W ≤ 2*d) : 20 ≤ d := by
  obtain ⟨g2,g3⟩ := small_gap _ _ hr hgap
  by_contra bad
  have a2 : a = 2 := by
    clear hh ht h4 h6 tiny square left right g2 g3
    omega
  by_cases hb0 : b = 0
  · clear tiny right
    by_cases hc2 : c = 2
    · clear h6 square g3
      by_cases ha1 : A = 1
      · have h := left a2 ha1 hb0 hc2
        clear hh ht h4 left g2
        omega
      · clear left
        have h1 := hh (by omega) a2.symm hb0 hc2
        have h2 := ht (by omega)
        have h3 := h4 (by omega)
        clear hh ht h4
        omega
    · clear left hh h4 g2
      have h3 := h6 (by omega)
      have h1 := square a2
      clear h6 square
      omega
  · clear hh h4 h6 left square g2 g3
    have h1 := tiny a2
    have h2 := right a2
    clear tiny right
    omega

theorem eighty_one (d hf kh : ℤ) (hd : 20 ≤ d)
    (surgery : 1+4*d ≤ hf) (cover : hf ≤ kh) : 81 ≤ hf ∧ 81 ≤ kh := by omega

#print axioms squares
#print axioms small_gap
#print axioms twenty
#print axioms eighty_one

#print axioms sq_lower
#print axioms diagonal
#print axioms overlap
#print axioms opposite
#print axioms sharpen
#print axioms rank_bound
end Jones.DoubleRank
