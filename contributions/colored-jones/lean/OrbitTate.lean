import Mathlib.Algebra.Field.ZMod
import Mathlib.LinearAlgebra.Isomorphisms

/-!
# Tate classes of prime cyclic word rotations

Take coefficients in a field of characteristic p. In a word basis
permuted by translation, the degree-zero Tate quotient is canonically
identified, for that basis, by restriction to the constant words.
On any free orbit signs may be removed before applying this model.
The geometric action and its sign normalization are separate inputs.
-/
noncomputable section
namespace Jones.OrbitTate
variable {p : ℕ} [Fact p.Prime] {α K : Type*} [Field K]

abbrev Word (p : ℕ) (α : Type*) := ZMod p → α

def constWord (p : ℕ) (a : α) : Word p α := fun _ => a

def rot (i : ZMod p) (w : Word p α) : Word p α := fun j => w (j+i)

theorem rot_zero (w : Word p α) : rot 0 w = w := by
  funext j
  simp [rot]

theorem rot_add (i j : ZMod p) (w : Word p α) :
    rot i (rot j w) = rot (i+j) w := by
  funext a
  simp [rot, add_assoc]

/-- Any nonzero period forces a word to be constant. -/
theorem periodic {i : ZMod p} {w : Word p α} (hi : i ≠ 0) (h : rot i w = w) :
    w = constWord p (w 0) := by
  have hn (n : ℕ) : w (n * i) = w 0 := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Nat.cast_succ, add_mul, one_mul]
      exact (congrFun h (n*i)).trans ih
  funext j
  have hj := hn (j/i).val
  rw [ZMod.natCast_zmod_val, div_mul_cancel₀ j hi] at hj
  exact hj

theorem free {w : Word p α} (h : w ≠ constWord p (w 0)) :
    Function.Injective fun i => rot i w := by
  intro i j e
  by_contra hj
  apply h
  apply periodic (sub_ne_zero.mpr hj)
  rw [sub_eq_neg_add, ← rot_add, show rot i w = rot j w from e, rot_add, neg_add_cancel,
    rot_zero]

def fixed (p : ℕ) [Fact p.Prime] (α K : Type*) [Field K] :
    Submodule K (Word p α → K) where
  carrier := {x | ∀ i w, x (rot i w) = x w}
  add_mem' {x y} hx hy i w := by simp only [Pi.add_apply, hx i w, hy i w]
  zero_mem' := fun _ _ => rfl
  smul_mem' c x hx i w := by simp only [Pi.smul_apply, hx i w]

/-- Invariance under the generator suffices. -/
theorem mem_fixed {x : Word p α → K} (h : ∀ w, x (rot 1 w) = x w) :
    x ∈ fixed p α K := by
  intro i w
  have hn (n : ℕ) : x (rot n w) = x w := by
    induction n with
    | zero => simp [rot_zero]
    | succ n ih => rw [Nat.cast_succ, add_comm, ← rot_add, h, ih]
  simpa only [ZMod.natCast_zmod_val] using hn i.val

def norm (p : ℕ) [Fact p.Prime] (α K : Type*) [Field K] :
    (Word p α → K) →ₗ[K] fixed p α K where
  toFun x := ⟨fun w => ∑ i, x (rot i w), by
    intro j w
    exact Fintype.sum_equiv (Equiv.addRight j)
      (fun i => x (rot i (rot j w))) (fun i => x (rot i w))
      (fun i => by simp [rot_add])⟩
  map_add' x y := by ext w; simp [Finset.sum_add_distrib]
  map_smul' c x := by ext w; simp [Finset.mul_sum]

def diagonal (p : ℕ) [Fact p.Prime] (α K : Type*) [Field K] :
    fixed p α K →ₗ[K] (α → K) where
  toFun x a := x.val (constWord p a)
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

theorem onto : Function.Surjective (diagonal p α K) := by
  classical
  intro f
  let x (w : Word p α) := if w = constWord p (w 0) then f (w 0) else 0
  have hx : x ∈ fixed p α K := by
    intro i w
    by_cases hw : w = constWord p (w 0)
    · rw [show rot i w = w by rw [hw]; rfl]
    · have hr : rot i w ≠ constWord p (rot i w 0) := by
        intro e
        have eq := congrArg (rot (-i)) e
        rw [rot_add, neg_add_cancel, rot_zero] at eq
        exact hw (by rw [eq]; rfl)
      simp [x, hw, hr]
  exact ⟨⟨x,hx⟩, by funext a; change x (constWord p a) = _; simp [x, constWord]⟩

def orbit (w : Word p α) : Set (Word p α) := Set.range fun i => rot i w

def rep (w : Word p α) := (show (orbit w).Nonempty from ⟨_, 0, rfl⟩).choose

theorem rep_rot (i : ZMod p) (w : Word p α) : rep (rot i w) = rep w := by
  have eq : orbit (rot i w) = orbit w := by
    ext y
    constructor
    · rintro ⟨j,rfl⟩
      exact ⟨j+i, (rot_add j i w).symm⟩
    · rintro ⟨j,rfl⟩
      exact ⟨j-i, by simp only [rot_add, sub_add_cancel]⟩
  unfold rep
  congr 1

theorem norm_diagonal [CharP K p] (x : Word p α → K) :
    diagonal p α K (norm p α K x) = 0 := by
  funext a
  change (∑ _ : ZMod p, x (constWord p a)) = 0
  simp [ZMod.card, nsmul_eq_mul]

/-- A representative-supported preimage on every free orbit. -/
theorem lift {x : fixed p α K} (z : diagonal p α K x = 0) :
    x ∈ LinearMap.range (norm p α K) := by
  classical
  let y (w : Word p α) := if w = rep w then x.val w else 0
  refine ⟨y, Subtype.ext ?_⟩
  funext w
  change (∑ i, y (rot i w)) = x.val w
  by_cases hw : w = constWord p (w 0)
  · have hx : x.val w = 0 := by
      rw [hw]
      exact congrFun z (w 0)
    rw [hx]
    exact Finset.sum_eq_zero (fun i _ => by simp [y, x.property i w, hx])
  obtain ⟨i, hi⟩ : rep w ∈ orbit w := (show (orbit w).Nonempty from ⟨_,0,rfl⟩).choose_spec
  change rot i w = rep w at hi
  rw [Finset.sum_eq_single_of_mem i (Finset.mem_univ i)]
  · simp only [y, rep_rot, ite_eq_left hi, x.property i w]
  · intro j _ hj
    have ne : rot j w ≠ rep w := fun h => hj (free hw (h.trans hi.symm))
    simp only [y, rep_rot, ne, ↓reduceIte]

theorem kernel [CharP K p] :
    LinearMap.ker (diagonal p α K) = LinearMap.range (norm p α K) := by
  ext x
  constructor
  · exact lift
  · rintro ⟨y,rfl⟩
    exact norm_diagonal y

def quotient [CharP K p] :
    (fixed p α K ⧸ LinearMap.range (norm p α K)) ≃ₗ[K] (α → K) := by
  rw [← kernel]
  exact LinearMap.quotKerEquivOfSurjective (diagonal p α K) onto

/-- Tensored vectors are fixed, and restriction gives the Frobenius
coordinates for the tensor-power map into the Tate quotient. -/
def tensorPower (p : ℕ) [Fact p.Prime] (v : α → K) : fixed p α K := by
  refine ⟨fun w => ∏ i, v (w i), ?_⟩
  intro j w
  exact Fintype.prod_equiv (Equiv.addRight j) _ _ (by intro i; rfl)

theorem diagonal_power (v : α → K) :
    diagonal p α K (tensorPower p v) = fun a => v a ^ p := by
  funext a
  change (∏ _ : ZMod p, v a) = v a ^ p
  simp [ZMod.card]

/-- Two fixed representatives are equal in the quotient if and only
if their restrictions to constant words agree. -/
theorem same_class [CharP K p] (x y : fixed p α K) :
    x - y ∈ LinearMap.range (norm p α K) ↔
      diagonal p α K x = diagonal p α K y := by
  rw [← kernel, LinearMap.mem_ker, map_sub, sub_eq_zero]

/-- A dilation of positions may be accompanied by any scalar per
word, provided the resulting action preserves the fixed subspace. -/
theorem dilation (g : ZMod p) (s : Word p α → K)
    (A : fixed p α K →ₗ[K] fixed p α K)
    (act : ∀ x w, (A x).val w = s w * x.val (fun i => w (g*i)))
    (x : fixed p α K) (a : α) :
    diagonal p α K (A x) a = s (constWord p a) * diagonal p α K x a :=
  act x (constWord p a)

theorem dilation_descends [CharP K p] (g : ZMod p) (s : Word p α → K)
    (A : fixed p α K →ₗ[K] fixed p α K)
    (act : ∀ x w, (A x).val w = s w * x.val (fun i => w (g*i)))
    (x : fixed p α K) (hx : x ∈ LinearMap.range (norm p α K)) :
    A x ∈ LinearMap.range (norm p α K) := by
  rw [← kernel, LinearMap.mem_ker] at hx ⊢
  funext a
  rw [dilation g s A act, hx, Pi.zero_apply, mul_zero]

#print axioms dilation
#print axioms dilation_descends
#print axioms tensorPower
#print axioms diagonal_power
#print axioms same_class
#print axioms periodic
#print axioms free
#print axioms mem_fixed
#print axioms onto
#print axioms norm_diagonal
#print axioms lift
#print axioms kernel
#print axioms quotient
end Jones.OrbitTate
