import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# The strict estimate and the return to a zero translation

The input is the descent on dual null vectors at the cubic Jones root.
No claim about the monodromy representation is used in this file.
-/
namespace Jones.CuspReturn

def gap (x D : ℝ) : ℝ := (D+x)^2 - 3*x*(D+1)

private theorem increase {x D E : ℝ} (h : D ≤ E) (k : x ≤ D+E) :
    gap x D ≤ gap x E := by
  unfold gap
  nlinarith only [mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr k)]

/-- Two horizontal lengths squared are y and x in increasing order.
S is the real part before translating. T+1 is the squared length
of the complex center for the six translations by units. -/
theorem terminal {x y S T : ℝ} (h : 2/3 ≤ y) (le : y ≤ x)
    (prod : x*y < 1) (av : 2*S = x+y) (lo : 0 ≤ T) (hi : T ≤ S^2+S) :
    gap x T < 0 := by
  have pos : 0 < x := by linarith
  have small : x < 3/2 := by nlinarith
  have s0 : 2/3 ≤ S := by linarith
  have sd : x ≤ S^2+S := by nlinarith [sq_nonneg (S-1)]
  apply lt_of_le_of_lt (increase hi (by linarith))
  by_cases c : x < 1
  · have sub : S^2+S ≤ x^2+x := by nlinarith
    apply lt_of_le_of_lt (increase sub (by nlinarith))
    unfold gap
    have eq : (x^2+x+x)^2 - 3*x*(x^2+x+1) =
        x*(x-1)*(x^2+2*x+3) := by ring
    rw [eq]
    exact mul_neg_of_neg_of_pos (mul_neg_of_pos_of_neg pos (by linarith))
      (by nlinarith)
  · have near : S < 1 + (x-1)/6 := by
      apply lt_of_mul_lt_mul_left _ pos.le
      nlinarith only [prod,congrArg (x * ·) av,
        mul_nonpos_of_nonneg_of_nonpos (show 0 ≤ x-1 by linarith)
          (show 2*x-3 ≤ 0 by linarith)]
    have top : S^2+S < 2 + 2*(x-1)/3 := by
      nlinarith [mul_pos (show 0 < 1+(x-1)/6-S by linarith)
        (show 0 < 1+(x-1)/6+S+1 by linarith)]
    have strict : gap x (S^2+S) < gap x (2+2*(x-1)/3) := by
      unfold gap
      nlinarith only [mul_pos (sub_pos.mpr top)
        (show 0 < S^2+S+(2+2*(x-1)/3)-x by linarith)]
    apply lt_of_lt_of_le strict
    unfold gap
    nlinarith [mul_nonpos_of_nonneg_of_nonpos (show 0 ≤ x-1 by linarith)
      (show x-3/2 ≤ 0 by linarith)]

def margin (s k t : ℝ) : ℝ := t^2*(1-t)^2 - k*(1+t^2-2*s)

/-- It is enough to certify the right endpoint. The left endpoint
follows from AM-GM and the interior needs no polynomial certificate. -/
theorem interval {s m M k : ℝ} (s0 : 0 ≤ s) (sm : s ≤ m)
    (mu : m ≤ M) (top : M ≤ 3/4) (k0 : 0 ≤ k) (am : k ≤ s^2)
    (cert : 0 ≤ margin s k M) : 0 ≤ margin s k m := by
  let f := (1-m)*(1-2*m)-k
  have m0 : 0 ≤ m := by linarith
  by_cases h : 0 < f
  · have t : m ≤ 1/2 := by
      unfold f at h
      by_contra! big
      nlinarith
    have w : 0 ≤ 2*s+m-(s+m)^2 := by
      nlinarith [mul_nonneg (show 0 ≤ s+m by linarith)
        (show 0 ≤ 1-(s+m) by linarith)]
    have id : margin s k m = (s^2-k)*(1-s)^2 +
        (m-s)*((s+m)*f+(m-s)*(2*s+m-(s+m)^2)) := by
      unfold margin f
      ring
    rw [id]
    exact add_nonneg (mul_nonneg (sub_nonneg.mpr am) (sq_nonneg _))
      (mul_nonneg (sub_nonneg.mpr sm)
        (add_nonneg (mul_nonneg (add_nonneg s0 m0) h.le)
          (mul_nonneg (sub_nonneg.mpr sm) w)))
  · have w : 0 ≤ m+2*M-(m+M)^2 := by
      nlinarith [mul_nonneg (show 0 ≤ m+M by linarith)
        (show 0 ≤ 3/2-(m+M) by linarith)]
    have id : margin s k m = margin s k M +
        (M-m)*((m+M)*(-f)+(M-m)*(m+2*M-(m+M)^2)) := by
      unfold margin f
      ring
    rw [id]
    exact add_nonneg cert (mul_nonneg (sub_nonneg.mpr mu)
      (add_nonneg (mul_nonneg (by linarith) (neg_nonneg.mpr (le_of_not_gt h)))
        (mul_nonneg (sub_nonneg.mpr mu) w)))

/-- A descent step after reducing the two horizontal coordinates.
The parameter u is the next norm of W. The size t is the translation
term in the triangle inequality. -/
def Step (w u : ℝ) : Prop :=
  ∃ s m M k t : ℝ, 0 ≤ s ∧ s ≤ m ∧ m ≤ M ∧ M ≤ 3/4 ∧
    0 ≤ k ∧ k ≤ s^2 ∧ 0 ≤ margin s k M ∧ 0 < m ∧
    (m*t)^2 = k*(1+m^2-2*s) ∧ w ≤ m*u + t

theorem strict {w u : ℝ} (step : Step w u) (hu : u < 1) : w < 1 := by
  obtain ⟨s,m,M,k,t,s0,sm,mu,top,k0,am,cert,mp,eq,ineq⟩ := step
  have h := interval s0 sm mu top k0 am cert
  unfold margin at h
  have abs : m*t ≤ m*(1-m) := by
    by_contra! bad
    have pos : 0 < m*(1-m) := mul_pos mp (by linarith)
    nlinarith only [h, eq, mul_pos (sub_pos.mpr bad) (show 0 < m*t + m*(1-m) by linarith)]
  have b : t ≤ 1-m := le_of_mul_le_mul_left abs mp
  linarith [mul_lt_mul_of_pos_left hu mp]

/-- A positive minimum for the second orbit would force the six
direction inequalities. The decreasing first orbit bound rules
this out, so the second orbit must reach height zero. -/
theorem zero_return {α : Type*} (ht : α → ℕ) (W : α → ℝ)
    (down : ∀ i, W i = 0 ∨ ∃ j, ht j < ht i ∧ Step (W i) (W j))
    (P : α → Prop) (base : ∃ i, P i)
    (six : ∀ i, P i → 0 < ht i → (∀ j, P j → ht i ≤ ht j) →
      ∃ x y S T : ℝ, 2/3 ≤ y ∧ y ≤ x ∧ x*y = (W i)^2 ∧
        0 ≤ W i ∧ 2*S = x+y ∧ 0 ≤ T ∧ T ≤ S^2+S ∧ 0 ≤ gap x T) :
    ∃ i, P i ∧ ht i = 0 := by
  have bound (n : ℕ) : ∀ i, ht i = n → W i < 1 := by
    induction n using Nat.strongRecOn with
    | ind n ih =>
      rintro i rfl
      rcases down i with h | ⟨j, lt, step⟩
      · linarith
      · exact strict step (ih (ht j) lt j rfl)
  have finish (n : ℕ) : ∀ i, ht i = n → P i → ∃ j, P j ∧ ht j = 0 := by
    induction n using Nat.strongRecOn with
    | ind n ih =>
      rintro i rfl hi
      by_cases hz : ht i = 0
      · exact ⟨i,hi,hz⟩
      by_cases smaller : ∃ j, P j ∧ ht j < ht i
      · obtain ⟨j,hj,lt⟩ := smaller
        exact ih (ht j) lt j rfl hj
      obtain ⟨x,y,S,T,h,le,eq,nn,av,lo,high,rad⟩ :=
        six i hi (Nat.pos_of_ne_zero hz)
          (fun j hj => le_of_not_gt (fun hlt => smaller ⟨j,hj,hlt⟩))
      have prod : x*y < 1 := by nlinarith [bound (ht i) i rfl]
      exact False.elim ((not_lt.mpr rad) (terminal h le prod av lo high))
  obtain ⟨i,hi⟩ := base
  exact finish (ht i) i rfl hi

/-- Each index i is a motion. The column is the image of zero under
its inverse. The final predicate is the equation of the parabolic
orbit. Hitting that graph from the incidence condition uses both
descents and no word-length bound. -/
theorem image {α K : Type*} [CommRing K] (ht : α → ℕ) (W : α → ℝ)
    (B₁ B₂ B₃ C : α → K)
    (down : ∀ i, W i = 0 ∨ ∃ j, ht j < ht i ∧ Step (W i) (W j))
    (parabolic : ∀ j, ht j = 0 → C j = B₁ j * B₂ j)
    (six : ∀ i, B₃ i = C i → 0 < ht i →
      (∀ j, B₁ j = B₁ i → B₂ j = B₂ i → B₃ j = B₃ i → C j = C i →
        ht i ≤ ht j) →
      ∃ x y S T : ℝ, 2/3 ≤ y ∧ y ≤ x ∧ x*y = (W i)^2 ∧ 0 ≤ W i ∧
        2*S = x+y ∧ 0 ≤ T ∧ T ≤ S^2+S ∧ 0 ≤ gap x T)
    (i : α) (eq : B₃ i = C i) : C i = B₁ i * B₂ i := by
  let P := fun j => B₁ j = B₁ i ∧ B₂ j = B₂ i ∧ B₃ j = B₃ i ∧ C j = C i
  have p : ∃ j, P j := ⟨i,rfl,rfl,rfl,rfl⟩
  have h := zero_return ht W down P p (by
    intro a ha hp hm
    obtain ⟨a1,a2,a3,a4⟩ := ha
    refine six a (by rw [a3, a4, eq]) hp ?_
    intro j j1 j2 j3 j4
    exact hm j ⟨j1.trans a1, j2.trans a2, j3.trans a3, j4.trans a4⟩)
  obtain ⟨j,⟨a,b,_,c⟩,h0⟩ := h
  rw [← c, parabolic j h0, a, b]

#print axioms terminal
#print axioms interval
#print axioms strict
#print axioms zero_return
#print axioms image
end Jones.CuspReturn
