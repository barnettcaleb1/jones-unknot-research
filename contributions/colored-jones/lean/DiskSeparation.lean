import Mathlib.Topology.Separation.Hausdorff

/-!
# Linear separation of two families of sets

The compact space, the closed relation and the dynamical hypotheses are inputs.
A path is a sequence with an edge at each index below its specified length.
No identification of points with curves or of an initial set with disks is made.
-/

namespace Jones.DiskSeparation

open Set

variable {X : Type*} {E : X → X → Prop} {U D : Set X}

/-- Above a suitable neighborhood of `p`, all edges end in `interior U`. -/
theorem neighbor_control [TopologicalSpace X] [CompactSpace X] [T2Space X]
    (closed : IsClosed {z : X × X | E z.1 z.2}) {p : X}
    (unique : ∀ y, E p y → y = p) (hp : p ∈ interior U) :
    ∃ V : Set X, IsOpen V ∧ p ∈ V ∧ ∀ x ∈ V, ∀ y, E x y → y ∈ interior U := by
  let bad := {z : X × X | E z.1 z.2} ∩ (Prod.snd ⁻¹' (interior U)ᶜ)
  have hc : IsClosed bad :=
    closed.inter (isOpen_interior.isClosed_compl.preimage continuous_snd)
  have hproj : IsClosed (Prod.fst '' bad) :=
    (hc.isCompact.image continuous_fst).isClosed
  refine ⟨(Prod.fst '' bad)ᶜ, hproj.isOpen_compl, ?_, ?_⟩
  · rintro ⟨⟨x, y⟩, ⟨he, hout⟩, rfl⟩
    exact hout (show y ∈ interior U from (unique y he).symm ▸ hp)
  · intro x hx y he
    by_contra hout
    exact hx ⟨(x, y), ⟨he, hout⟩, rfl⟩

/-- An edge starting in the image of `U` after `ℓ * M` iterations can
be pulled back through all but the last block of `M` iterations.
Applying this at each step keeps the endpoint of an `ℓ`-edge path in `U`. -/
theorem stay_inside {f : X → X} (onto : Function.Surjective f)
    (pull : ∀ x y, E (f x) (f y) → E x y)
    {M : ℕ} (step : ∀ x ∈ U, ∀ y, E (f^[M] x) y → y ∈ U)
    (ℓ : ℕ) (w : ℕ → X) (edges : ∀ i < ℓ, E (w i) (w (i+1)))
    (start : w 0 ∈ f^[ℓ * M] '' U) : w ℓ ∈ U := by
  have back (m : ℕ) (x y : X) : E (f^[m] x) (f^[m] y) → E x y := by
    induction m with
    | zero => exact id
    | succ m ih =>
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
      exact fun he => ih (pull _ _ he)
  induction ℓ generalizing w with
  | zero => simpa using start
  | succ ℓ ih =>
    obtain ⟨x, hx, hstart⟩ := start
    rw [Nat.succ_mul, Function.iterate_add_apply] at hstart
    obtain ⟨y, hy⟩ := onto.iterate (ℓ * M) (w 1)
    have he := edges 0 (Nat.zero_lt_succ ℓ)
    rw [← hstart, ← hy] at he
    have hmem := step x hx y (back (ℓ * M) _ _ he)
    exact ih (fun i => w (i+1)) (fun i hi => edges (i+1) (Nat.succ_lt_succ hi))
      ⟨y, hmem, hy⟩

/-- The same positive block size and entrance time work at every depth.
Only the reverse implications for edges under the two homeomorphisms are used. -/
theorem linear_separation [TopologicalSpace X] [CompactSpace X] [T2Space X]
    (closed : IsClosed {z : X × X | E z.1 z.2}) (symm : ∀ x y, E x y → E y x)
    (f J : X ≃ₜ X) (pull : ∀ x y, E (f x) (f y) → E x y)
    (pullJ : ∀ x y, E (J x) (J y) → E x y)
    {p : X} (unique : ∀ y, E p y → y = p) (hp : p ∈ interior U)
    (sep : Disjoint U (J '' U))
    (enter : ∃ N : ℕ, ∀ n ≥ N, f^[n] '' D ⊆ U)
    (attract : ∀ V : Set X, IsOpen V → p ∈ V → ∃ m : ℕ, ∀ n ≥ m, f^[n] '' U ⊆ V) :
    ∃ M N : ℕ, 0 < M ∧ ∀ k n : ℕ, N + k * M ≤ n →
      ∀ (ℓ : ℕ) (w : ℕ → X), (∀ i < ℓ, E (w i) (w (i+1))) →
      w 0 ∈ f^[n] '' D → w ℓ ∈ J '' (f^[n] '' D) → 2 * k + 1 ≤ ℓ := by
  obtain ⟨V, hV, hpV, control⟩ := neighbor_control closed unique hp
  obtain ⟨m, hm⟩ := attract V hV hpV
  let M := m + 1
  have step : ∀ x ∈ U, ∀ y, E (f^[M] x) y → y ∈ U := by
    intro x hx y he
    exact interior_subset (control _ (hm M (Nat.le_succ m) ⟨x, hx, rfl⟩) y he)
  obtain ⟨N, hN⟩ := enter
  refine ⟨M, N, Nat.succ_pos m, ?_⟩
  intro k n hn ℓ w edges start finish
  have layer (s : ℕ) (hs : s ≤ k) : f^[n] '' D ⊆ f^[s * M] '' U := by
    have hmul := Nat.mul_le_mul_right M hs
    rintro _ ⟨x, hx, rfl⟩
    refine ⟨f^[n - s * M] x, hN (n - s * M) (by omega) ⟨x, hx, rfl⟩, ?_⟩
    rw [← Function.iterate_add_apply, Nat.add_sub_of_le (by omega : s * M ≤ n)]
  by_contra short
  let a := min k ℓ
  let b := ℓ - a
  have ha : a ≤ k := min_le_left _ _
  have hb : b ≤ k := by unfold b a; omega
  have hleft : w a ∈ U :=
    stay_inside f.surjective pull step a w
      (fun i hi => edges i (lt_of_lt_of_le hi (min_le_right _ _))) (layer a ha start)
  let v := fun i => J.symm (w (ℓ - i))
  have vedges : ∀ i < b, E (v i) (v (i+1)) := by
    intro i hi
    have hi' : i < ℓ := lt_of_lt_of_le hi (Nat.sub_le _ _)
    apply pullJ
    simp only [v, J.apply_symm_apply]
    have he := edges (ℓ - (i+1)) (by omega)
    rw [show ℓ - (i+1) + 1 = ℓ - i by omega] at he
    exact symm _ _ he
  have vstart : v 0 ∈ f^[n] '' D := by
    obtain ⟨y, hy, hfin⟩ := finish
    simpa only [v, Nat.sub_zero, ← hfin, J.symm_apply_apply] using hy
  have hright := stay_inside f.surjective pull step b v vedges (layer b hb vstart)
  apply disjoint_left.mp sep hleft
  refine ⟨v b, hright, ?_⟩
  simp only [v, J.apply_symm_apply, show ℓ - b = a by unfold b a; omega]

#print axioms neighbor_control
#print axioms stay_inside
#print axioms linear_separation

end Jones.DiskSeparation
