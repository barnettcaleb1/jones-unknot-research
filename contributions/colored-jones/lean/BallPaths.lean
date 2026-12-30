import DiskSeparation

/-!
# Separation from a base point and the cost of a word

The topology and dynamics are hypotheses. We use directed edges towards
the base point, so reflexivity and symmetry are unnecessary. A letter can
have cost zero if it fixes that point. Words act with their rightmost
letter first. There is no finiteness assumption on the alphabet.
-/

namespace Jones.BallPaths

open Set Jones.DiskSeparation

variable {X : Type*} {E : X → X → Prop} {o x y z : X} {U D : Set X}

/-- A walk with exactly the indicated number of edges, allowing repeated vertices. -/
def Walk (E : X → X → Prop) (x y : X) (m : ℕ) : Prop :=
  ∃ w : ℕ → X, (∀ i < m, E (w i) (w (i+1))) ∧ w 0 = x ∧ w m = y

/-- Only the implication pulling edges back by `f` is required.
The same block size and entrance time work for all path lengths. -/
theorem base_separation [TopologicalSpace X] [CompactSpace X] [T2Space X]
    (closed : IsClosed {z : X × X | E z.1 z.2})
    (f : X ≃ₜ X) (pull : ∀ x y, E (f x) (f y) → E x y)
    {p : X} (unique : ∀ y, E p y → y = p) (hp : p ∈ interior U)
    (outside : o ∉ U)
    (enter : ∃ N : ℕ, ∀ n ≥ N, f^[n] '' D ⊆ U)
    (attract : ∀ V : Set X, IsOpen V → p ∈ V → ∃ m : ℕ, ∀ n ≥ m, f^[n] '' U ⊆ V) :
    ∃ M N : ℕ, 0 < M ∧ ∀ k n : ℕ, N + k * M ≤ n →
      ∀ x ∈ f^[n] '' D, ∀ ℓ, Walk E x o ℓ → k < ℓ := by
  obtain ⟨V, hV, hpV, control⟩ := neighbor_control closed unique hp
  obtain ⟨m, hm⟩ := attract V hV hpV
  let M := m + 1
  have step : ∀ x ∈ U, ∀ y, E (f^[M] x) y → y ∈ U := by
    intro x hx y he
    exact interior_subset (control _ (hm M (Nat.le_succ m) ⟨x, hx, rfl⟩) y he)
  obtain ⟨N, hN⟩ := enter
  refine ⟨M, N, Nat.succ_pos m, ?_⟩
  rintro k n hn _ ⟨x, hx, rfl⟩ ℓ ⟨w, edges, start, finish⟩
  by_contra! short
  have hmul := Nat.mul_le_mul_right M short
  apply outside
  rw [← finish]
  apply stay_inside f.surjective pull step ℓ w edges
  refine ⟨f^[n - ℓ * M] x, hN (n - ℓ * M) (by omega) ⟨x, hx, rfl⟩, ?_⟩
  rw [← Function.iterate_add_apply, Nat.add_sub_of_le (by omega : ℓ * M ≤ n), start]

theorem Walk.zero (x : X) : Walk E x x 0 :=
  ⟨fun _ => x, fun _ h => (Nat.not_lt_zero _ h).elim, rfl, rfl⟩

theorem Walk.one (h : E x y) : Walk E x y 1 := by
  refine ⟨fun i => if i = 0 then x else y, ?_, rfl, rfl⟩
  intro i hi
  have : i = 0 := by omega
  subst i
  exact h

theorem Walk.join {m n : ℕ} (a : Walk E x y m) (b : Walk E y z n) :
    Walk E x z (m+n) := by
  obtain ⟨u, hu, hu0, hum⟩ := a
  obtain ⟨v, hv, hv0, hvn⟩ := b
  let w := fun i => if i ≤ m then u i else v (i-m)
  have left (i : ℕ) (hi : i ≤ m) : w i = u i := ite_eq_left hi
  have right (i : ℕ) (hi : m ≤ i) : w i = v (i-m) := by
    by_cases h : i ≤ m
    · have : i = m := by omega
      subst i
      rw [left m le_rfl, Nat.sub_self, hum, hv0]
    exact ite_eq_right h
  refine ⟨w, ?_, (left 0 (Nat.zero_le m)).trans hu0, ?_⟩
  · intro i hi
    by_cases h : i < m
    · rw [left i h.le, left (i+1) h]
      exact hu i h
    rw [right i (by omega), right (i+1) (by omega),
      show i + 1 - m = i - m + 1 by omega]
    exact hv _ (by omega)
  · rw [right (m+n) (by omega), Nat.add_sub_cancel_left, hvn]

variable {A : Type*} [TopologicalSpace X]

/-- Each letter transports the previous walk and adds its own walk back to `o`. -/
theorem word_walk (g : A → X ≃ₜ X) (cost : A → ℕ)
    (push : ∀ a x y, E x y → E (g a x) (g a y))
    (move : ∀ a, Walk E (g a o) o (cost a))
    (hy : E y o) (w : List A) :
    Walk E (w.foldr (fun a x => g a x) y) o ((w.map cost).sum + 1) := by
  induction w with
  | nil => exact Walk.one hy
  | cons a w ih =>
    let m := (w.map cost).sum + 1
    obtain ⟨u, edges, start, finish⟩ := ih
    have moved : Walk E (g a (w.foldr (fun b x => g b x) y)) (g a o) m :=
      ⟨fun i => g a (u i), fun i hi => push a _ _ (edges i hi),
        congrArg (g a) start, congrArg (g a) finish⟩
    rw [List.foldr_cons, List.map_cons, List.sum_cons,
      show cost a + (w.map cost).sum + 1 = m + cost a by unfold m; omega]
    exact moved.join (move a)

/-- A letter sending `o` to a neighbor can be charged one.
A letter fixing `o` can instead be charged zero via `Walk.zero`. -/
theorem unit_word_walk (g : A → X ≃ₜ X)
    (push : ∀ a x y, E x y → E (g a x) (g a y))
    (move : ∀ a, E (g a o) o)
    (hy : E y o) (w : List A) :
    Walk E (w.foldr (fun a x => g a x) y) o (w.length + 1) := by
  have count : (w.map (fun _ => (1 : ℕ))).sum = w.length := by simp
  rw [← count]
  exact word_walk g (fun _ => 1) push (fun a => Walk.one (move a)) hy w

/-- Both constants are independent of the choice of generators, costs,
word and initial neighbor. The extra edge from that neighbor is included. -/
theorem word_separation [CompactSpace X] [T2Space X]
    (closed : IsClosed {z : X × X | E z.1 z.2})
    (f : X ≃ₜ X) (pull : ∀ x y, E (f x) (f y) → E x y)
    {p : X} (unique : ∀ y, E p y → y = p) (hp : p ∈ interior U)
    (outside : o ∉ U)
    (enter : ∃ N : ℕ, ∀ n ≥ N, f^[n] '' D ⊆ U)
    (attract : ∀ V : Set X, IsOpen V → p ∈ V → ∃ m : ℕ, ∀ n ≥ m, f^[n] '' U ⊆ V) :
    ∃ M N : ℕ, 0 < M ∧ ∀ k n : ℕ, N + k * M ≤ n →
      ∀ (g : A → X ≃ₜ X) (cost : A → ℕ),
      (∀ a x y, E x y → E (g a x) (g a y)) →
      (∀ a, Walk E (g a o) o (cost a)) →
      ∀ y, E y o → ∀ w : List A, w.foldr (fun a x => g a x) y ∈ f^[n] '' D →
      k ≤ (w.map cost).sum := by
  obtain ⟨M, N, hM, bound⟩ := base_separation closed f pull unique hp outside enter attract
  refine ⟨M, N, hM, ?_⟩
  intro k n hn g cost push move y hy w hit
  exact Nat.le_of_lt_succ (bound k n hn _ hit _ (word_walk g cost push move hy w))

#print axioms base_separation
#print axioms Walk.zero
#print axioms Walk.one
#print axioms Walk.join
#print axioms word_walk
#print axioms unit_word_walk
#print axioms word_separation

end Jones.BallPaths
