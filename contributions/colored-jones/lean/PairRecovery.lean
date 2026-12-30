import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# Recovering a move on one pair

The real inputs are ratios s/(2-s) at the roots in u + 1/u.
The matrix part takes the two columns in an orthogonal frame as inputs.
The application supplies the factorization and geometry.
-/

namespace Jones.PairRecovery

def boundary (xs : List ℝ) : ℝ := (xs.map (fun x => 1 + 2*x)).prod

theorem product_bound (x : ℝ) (xs : List ℝ)
    (hp : ∀ a ∈ x :: xs, 0 < a) :
    0 < (x :: xs).prod ∧ 1 + 2 * (x :: xs).prod ≤ boundary (x :: xs) ∧
    (xs ≠ [] → 1 + 2 * (x :: xs).prod < boundary (x :: xs)) := by
  induction xs generalizing x with
  | nil => simpa [boundary] using hp x (by simp)
  | cons y ys ih =>
    have hx := hp x (by simp)
    have ht : ∀ a ∈ y :: ys, 0 < a := fun a ha => hp a (List.mem_cons_of_mem x ha)
    obtain ⟨hpos, hu, _⟩ := ih y ht
    have h : 1 + 2 * (x :: y :: ys).prod < boundary (x :: y :: ys) := by
      rw [List.prod_cons, show boundary (x :: y :: ys) = (1+2*x)*boundary (y :: ys) by
        simp only [boundary, List.map_cons, List.prod_cons]]
      nlinarith [mul_pos hx hpos, mul_le_mul_of_nonneg_left hu hx.le]
    exact ⟨by rw [List.prod_cons]; exact mul_pos hx hpos, h.le, fun _ => h⟩

theorem isolated (xs : List ℝ) (hp : ∀ a ∈ xs, 0 < a)
    (h₁ : xs.prod = 1) (h₃ : boundary xs = 3) : xs = [1] := by
  cases xs with
  | nil => norm_num [boundary] at h₃
  | cons x xs =>
    have hem : xs = [] := by
      by_contra hne
      have hlt := (product_bound x xs hp).2.2 hne
      linarith
    subst xs
    simp at h₁
    rw [h₁]

section Matrices
variable {K : Type*} [CommRing K]

theorem recover (p q r s B C Bd Cd F Fd L δ : K)
    (h₁ : p*B + q*C = 1) (h₂ : r*B + s*C = F)
    (h₃ : p*(L*Cd) + q*Bd = δ*(L*Fd)) (h₄ : r*(L*Cd) + s*Bd = δ) :
    let R := B*Bd - L*C*Cd
    R*p = Bd - δ*L*Fd*C ∧ R*q = -L*Cd + δ*L*Fd*B ∧
    R*r = F*Bd - δ*C ∧ R*s = -L*F*Cd + δ*B := by
  dsimp only
  rw [← h₂, ← h₄]
  rw [← h₄] at h₃
  constructor
  · have ht : (B*Bd - L*C*Cd)*p =
        (p*B + q*C)*Bd - (p*(L*Cd) + q*Bd)*C := by ring
    rw [ht, h₁, h₃]
    ring
  refine ⟨?_, by ring, by ring⟩
  have ht : (B*Bd - L*C*Cd)*q =
      -(p*B + q*C)*L*Cd + (p*(L*Cd) + q*Bd)*B := by ring
  rw [ht, h₁, h₃]
  ring

/-- Evaluate the last row at any norm zero. -/
theorem phase [IsDomain K] (B C X Y δ ε : K) (hn : B ≠ 0 ∨ C ≠ 0)
    (hδ : X - δ*C = 0 ∧ -Y + δ*B = 0)
    (hε : X - ε*C = 0 ∧ -Y + ε*B = 0) : δ = ε := by
  rcases hn with hb | hc
  · exact mul_right_cancel₀ hb ((neg_add_eq_zero.mp hδ.2).symm.trans
      (neg_add_eq_zero.mp hε.2))
  · exact mul_right_cancel₀ hc ((sub_eq_zero.mp hδ.1).symm.trans (sub_eq_zero.mp hε.1))
end Matrices

/- In an undirected move graph, if at most one neighbor has height
no larger, a path ending at the unique height zero can be shortened
to a descending path. This statement permits loops and equal heights. -/
section Peak

variable {α : Type*}

inductive Walk (E : α → α → Prop) : α → α → Prop
  | stay (x : α) : Walk E x x
  | step {x y z : α} : E x y → Walk E y z → Walk E x z

def down (E : α → α → Prop) (h : α → ℕ) (x y : α) := E x y ∧ h y < h x

theorem descend {E : α → α → Prop} (h : α → ℕ)
    (symm : ∀ {x y}, E x y → E y x)
    (one : ∀ {x y z}, E x y → E x z → h y ≤ h x → h z ≤ h x → y = z)
    (ref : α) (zero : ∀ x, h x = 0 ↔ x = ref)
    {x : α} (path : Walk E x ref) : Walk (down E h) x ref := by
  suffices ∀ a b, Walk E a b → b = ref → Walk (down E h) a b from this x ref path rfl
  intro a b w
  induction w with
  | stay a => exact fun _ => .stay a
  | @step a b c e _ ih =>
    intro hc
    have t := ih hc
    by_cases dec : h b < h a
    · exact .step ⟨e, dec⟩ t
    cases t with
    | stay =>
      have he : h b = 0 := (zero b).mpr hc
      have ha : h a = 0 := by omega
      rw [(zero a).mp ha, hc]
      exact .stay ref
    | step f tail =>
      have eq := one (symm e) f.1 (le_of_not_gt dec) f.2.le
      exact eq.symm ▸ tail
end Peak

end Jones.PairRecovery

#print axioms Jones.PairRecovery.product_bound
#print axioms Jones.PairRecovery.isolated
#print axioms Jones.PairRecovery.recover
#print axioms Jones.PairRecovery.phase
#print axioms Jones.PairRecovery.descend
