import Std

/-!
# Descent for repeated ordinary Jones observations

Lean checks the polynomial evaluation, the descent estimate, the bound on
exact agreements, eventual affine growth, and a conditional detection argument.
The knot-theoretic transform and the valuation estimates are inputs. See
"One ordinary polynomial at each stage", sections 3 and 4.

At each stage clear the rational denominators in both leading vectors by
the same nonzero integer. This keeps their zeros and last nonzero index.
The vector r below is D w, before the nonzero row rescaling of D.
-/
namespace Jones.Iteration

/-- B_a(4) for B_a(x) = 4^a times the product of x-b² for b from 1 to a. -/
def B : Nat → Int
  | 0 => 1
  | j+1 => B j * 4 * (4 - ((j+1 : Nat) : Int)^2)

/-- C_a(4) for C_a(x) = product of x-(2b-1)² for b from 1 to a. -/
def C : Nat → Int
  | 0 => 1
  | j+1 => C j * (4 - ((2*j+1 : Nat) : Int)^2)

theorem B_zero (j : Nat) : B (j+2) = 0 := by
  induction j with
  | zero => decide
  | succ j ih => rw [B, ih, Int.zero_mul, Int.zero_mul]

theorem C_nonzero (j : Nat) : C j ≠ 0 := by
  induction j with
  | zero => decide
  | succ j ih =>
    rw [C]
    apply Int.mul_ne_zero ih
    cases j with
    | zero => decide
    | succ k =>
      have lo : (3 : Int) ≤ ((2*(k+1)+1 : Nat) : Int) := by omega
      have hi := Int.mul_le_mul_of_nonneg_left lo (show (0 : Int) ≤ 3 by decide)
      have hh := Int.mul_le_mul_of_nonneg_right lo (show (0 : Int) ≤ ((2*(k+1)+1 : Nat) : Int) by omega)
      rw [Int.pow_succ, Int.pow_one]
      omega

/-- Pair the first k positive coordinates against weights p. -/
def eval (v p : Nat → Int) : Nat → Int
  | 0 => 0
  | k+1 => eval v p k + v (k+1) * p (k+1)

theorem eval_zero (v p : Nat → Int) (k : Nat)
    (h : ∀ i, 0 < i → i ≤ k → v i * p i = 0) : eval v p k = 0 := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [eval, h _ (by omega) (by omega), Int.add_zero]
    exact ih (fun i hi hle => h i hi (by omega))

theorem eval_B_zero {w : Nat → Int} {k : Nat} (h : w 1 = 0) :
    eval w B k = 0 := by
  apply eval_zero
  intro i hi _
  match i with
  | 0 => omega
  | 1 => rw [h, Int.zero_mul]
  | n+2 => rw [B_zero, Int.mul_zero]

/-- If w₁ vanishes, the transformed leading vector has a nonzero coordinate
strictly below its last index. This bypasses any matrix inverse in Lean. -/
theorem earlier_coordinate {w r : Nat → Int} {k : Nat}
    (balance : eval w B k = eval r C k)
    (last : r k ≠ 0) (pos : 0 < k) (invisible : w 1 = 0) :
    ∃ i, 0 < i ∧ i < k ∧ r i ≠ 0 := by
  cases k with
  | zero => omega
  | succ k =>
    apply Classical.byContradiction
    intro hn
    have hz : eval r C k = 0 := by
      apply eval_zero
      intro i hi hle
      have hv : r i = 0 := by
        apply Classical.byContradiction
        intro h
        exact hn ⟨i, hi, by omega, h⟩
      rw [hv, Int.zero_mul]
    rw [eval_B_zero invisible, eval, hz, Int.zero_add] at balance
    exact Int.mul_ne_zero last (C_nonzero _) balance.symm

/-- Input for a comparison of two initially distinct colored sequences along
common clasp choices. Here ordinary n = none means exact ordinary agreement.
Some d denotes first ordinary disagreement of Taylor order d at stage n.
The valuation bounds compare the new minimum μ with each leading coordinate. -/
structure Tower where
  k : Nat → Nat
  μ : Nat → Nat
  w : Nat → Nat → Int
  r : Nat → Nat → Int
  ordinary : Nat → Option Nat
  initial : 2 * k 0 ≤ μ 0
  positive : ∀ n, 0 < k n
  balance : ∀ n, eval (w n) B (k n) = eval (r n) C (k n)
  last : ∀ n, r n (k n) ≠ 0
  lower : ∀ n, μ n + k (n+1) ≤ μ (n+1)
  upper : ∀ n i, 0 < i → i ≤ k n → r n i ≠ 0 → μ (n+1) ≤ μ n + i
  visible : ∀ n, w n 1 ≠ 0 → ordinary n = some (μ n)

namespace Tower
variable (T : Tower)

theorem upper_last (n : Nat) : T.μ (n+1) ≤ T.μ n + T.k n :=
  T.upper n (T.k n) (T.positive n) (Nat.le_refl _) (T.last n)

theorem decrease (n : Nat) : T.k (n+1) ≤ T.k n := by
  have := T.lower n
  have := T.upper_last n
  omega

theorem strict (n : Nat) (h : T.w n 1 = 0) : T.k (n+1) < T.k n := by
  obtain ⟨i, hi, hlt, hn⟩ :=
    earlier_coordinate (T.balance n) (T.last n) (T.positive n) h
  have := T.lower n
  have := T.upper n i hi (by omega) hn
  omega

theorem strict_of_agreement (n : Nat) (h : T.ordinary n = none) :
    T.k (n+1) < T.k n := by
  apply T.strict
  apply Classical.byContradiction
  intro hv
  have := T.visible n hv
  rw [h] at this
  contradiction

/-- Number of ordinary agreements in [0,N). -/
def agreements : Nat → Nat
  | 0 => 0
  | N+1 => agreements N + (if T.ordinary N = none then 1 else 0)

theorem budget (N : Nat) : T.agreements N + T.k N ≤ T.k 0 := by
  induction N with
  | zero => simp [agreements]
  | succ N ih =>
    rw [agreements]
    split
    · rename_i h
      have := T.strict_of_agreement N h
      omega
    · have := T.decrease N
      omega

/-- The bound applies to every prefix, counting nonconsecutive exact agreements. -/
theorem observation_bound (N : Nat) :
    T.agreements N ≤ T.μ 0 / 2 - 1 := by
  have := T.initial
  have := T.budget N
  have := T.positive N
  omega

private theorem stabilizes (n : Nat) :
    ∃ N, ∀ i, T.k (N+i) = T.k N := by
  suffices aux : ∀ m, ∀ j, T.k j = m → ∃ N, ∀ i, T.k (N+i) = T.k N from
    aux (T.k n) n rfl
  intro m
  induction m using Nat.strongRecOn with
  | ind m ih =>
    intro j hj
    by_cases drops : ∃ i, T.k (j+i) < m
    · obtain ⟨i, hi⟩ := drops
      exact ih _ hi _ rfl
    · refine ⟨j, ?_⟩
      intro i
      induction i with
      | zero => rfl
      | succ i hi =>
        have hlo : ¬ T.k (j+(i+1)) < m := fun h => drops ⟨i+1,h⟩
        have hh := T.decrease (j+i)
        rw [Nat.add_assoc] at hh
        omega

/-- On a final interval, ordinary orders are affine with a strictly positive slope. -/
theorem eventual_affine :
    ∃ N d, 1 ≤ d ∧ d ≤ T.μ 0 / 2 ∧
      ∀ j, T.ordinary (N+j) = some (T.μ N + d*j) := by
  obtain ⟨N,hN⟩ := T.stabilizes 0
  have hp := T.positive N
  have hb := T.budget N
  have hi := T.initial
  refine ⟨N,T.k N, by omega, by omega, ?_⟩
  have aff : ∀ i, T.μ (N+i) = T.μ N + T.k N * i := by
    intro i
    induction i with
    | zero => simp
    | succ i ih =>
      have hl := T.lower (N+i)
      have hu := T.upper_last (N+i)
      rw [Nat.add_assoc] at hu
      simp only [Nat.add_assoc] at hl
      have := hN i
      have := hN (i+1)
      rw [Nat.mul_succ]
      omega
  intro j
  rw [← aff]
  apply T.visible
  intro hz
  have hh := T.strict (N+j) hz
  rw [Nat.add_assoc] at hh
  have := hN j
  have := hN (j+1)
  omega

end Tower

/-- Common iteration of one chosen operation. -/
def iter {K : Type} (W : K → K) (x : K) : Nat → K
  | 0 => x
  | n+1 => W (iter W x n)

/-- If third-color triviality follows from ordinary triviality, all colors
are trivial. The geometric hypotheses are one-step transfer and the
existence of the above data whenever the original colored sequence differs
from the unknot's. No detection hypothesis is needed for this step. -/
theorem propagate {K : Type} (W : K → K) (unit₂ unit₃ allUnit : K → Prop)
    (oneStep : ∀ x, unit₃ x → unit₂ (W x))
    (towers : ∀ x, ¬ allUnit x →
      ∃ T : Tower, ∀ n, unit₂ (iter W x n) → T.ordinary n = none)
    (openStep : ∀ x, unit₂ x → unit₃ x) :
    ∀ x, unit₂ x → allUnit x := by
  intro x hx
  have every : ∀ n, unit₂ (iter W x n) := by
    intro n
    induction n with
    | zero => exact hx
    | succ n ih => exact oneStep _ (openStep _ ih)
  apply Classical.byContradiction
  intro hd
  obtain ⟨T, obs⟩ := towers x hd
  obtain ⟨N,d,_,_,h⟩ := T.eventual_affine
  have he := h 0
  rw [obs _ (every _)] at he
  contradiction

/-- The two unresolved inputs are separated from the transfer hypotheses. -/
theorem conditional_detection {K : Type} (W : K → K)
    (unit₂ unit₃ allUnit unknot : K → Prop)
    (oneStep : ∀ x, unit₃ x → unit₂ (W x))
    (towers : ∀ x, ¬ allUnit x →
      ∃ T : Tower, ∀ n, unit₂ (iter W x n) → T.ordinary n = none)
    (openStep : ∀ x, unit₂ x → unit₃ x)
    (allDetect : ∀ x, allUnit x → unknot x) :
    ∀ x, unit₂ x → unknot x :=
  fun x h => allDetect x (propagate W unit₂ unit₃ allUnit oneStep towers openStep x h)

#print axioms earlier_coordinate
#print axioms Tower.observation_bound
#print axioms Tower.eventual_affine
#print axioms propagate
#print axioms conditional_detection

end Jones.Iteration
