import Mathlib.Algebra.Module.LinearMap.Basic
import Mathlib.Algebra.Module.Pi
import Mathlib.Tactic.Abel

/-!
# Dot constraints from a two-component traversal

Work with jets of D = d + u a. A page r arrow is represented by a jet whose
image under D vanishes below r. An output reached one step earlier vanishes
on this page. All translates of the filtration are allowed. The input to the
algebraic result is a sequence of signed visits satisfying the local identities
below. The diagram, its grading, the identifications with the link splitting
sequence, and the cable exchange are outside this file.
-/
namespace Jones.DotConnection

variable {R V : Type*} [CommRing R] [AddCommGroup V] [Module R V]

/-- The coefficient of u^n in (d + u a)v. -/
def jetD (d a : V →ₗ[R] V) (v : ℕ → V) : ℕ → V
  | 0 => d (v 0)
  | n + 1 => d (v (n + 1)) + a (v n)

/-- The coefficient of u^n in (2x ∂ᵤ + c)v. -/
def nabla (x c : V →ₗ[R] V) (v : ℕ → V) (n : ℕ) : V :=
  (2 * (n + 1)) • x (v (n + 1)) + c (v n)

/-- A lift with leading input b and possible output y at depth r. -/
def Arrow (d a : V →ₗ[R] V) (r : ℕ) (b y : V) : Prop :=
  ∃ v : ℕ → V, v 0 = b ∧ (∀ j < r, jetD d a v j = 0) ∧ jetD d a v r = y

/-- At page k+1 an earlier boundary has a representative at depth k.
Shallower boundaries can be padded on the left with zeros. -/
def Earlier (d a : V →ₗ[R] V) (k : ℕ) (y : V) : Prop :=
  ∃ b, Arrow d a k b y

/-- Dot sliding and the commutator identity of the quadratic traversal. -/
structure DotData (d a x c : V →ₗ[R] V) : Prop where
  dx : ∀ b, d (x b) = x (d b)
  ax : ∀ b, a (x b) = x (a b)
  ac : ∀ b, a (c b) = c (a b)
  dc : ∀ b, d (c b) = c (d b) + (2 : ℕ) • x (a b)

variable {d a x c : V →ₗ[R] V} {k : ℕ} {b y : V}

theorem commute_jet (H : DotData d a x c) (v : ℕ → V) (n : ℕ) :
    jetD d a (nabla x c v) n = nabla x c (jetD d a v) n := by
  cases n with
  | zero =>
    simp only [jetD, nabla, map_add, map_nsmul, H.dx, H.dc, Nat.zero_add,
      mul_one, smul_add]
    abel
  | succ n =>
    simp only [jetD, nabla, map_add, map_nsmul, H.dx, H.ax, H.ac, H.dc, smul_add]
    rw [show 2 * (n + 1 + 1) = 2 * (n + 1) + 2 by rw [Nat.mul_add, Nat.mul_one]]
    simp only [add_smul]
    abel

theorem dot_arrow (H : DotData d a x c) (r : ℕ) (h : Arrow d a r b y) :
    Arrow d a r (x b) (x y) := by
  obtain ⟨v, hv, hz, hy⟩ := h
  have e (j : ℕ) : jetD d a (x ∘ v) j = x (jetD d a v j) := by
    cases j <;> simp only [jetD, Function.comp_apply, H.dx, H.ax, map_add]
  refine ⟨x ∘ v, congrArg x hv, fun j hj => ?_, ?_⟩
  · rw [e, hz j hj, map_zero]
  · rw [e, hy]

/-- Integral earlier-boundary identity at every positive page. -/
theorem earlier_multiple (H : DotData d a x c) (h : Arrow d a (k + 1) b y) :
    Earlier d a k ((2 * (k + 1)) • x y) := by
  obtain ⟨v, _, hz, hy⟩ := h
  refine ⟨_, nabla x c v, rfl, fun j hj => ?_, ?_⟩
  · rw [commute_jet H, nabla, hz (j + 1) (Nat.succ_lt_succ hj),
      hz j (Nat.lt_succ_of_lt hj), map_zero, map_zero, smul_zero, add_zero]
  · rw [commute_jet H, nabla, hy, hz k (Nat.lt_succ_self k), map_zero, add_zero]

/-- An earlier boundary is exactly an ambiguity of a zero-input lift. -/
theorem earlier_iff : Earlier d a k y ↔ Arrow d a (k + 1) 0 y := by
  constructor
  · rintro ⟨_, v, _, hz, hy⟩
    let w : ℕ → V := fun j => Nat.casesOn (motive := fun _ => V) j 0 v
    have e (j : ℕ) : jetD d a w (j+1) = jetD d a v j := by
      cases j <;> simp [jetD, w]
    refine ⟨w, rfl, fun j hj => ?_, (e k).trans hy⟩
    cases j with
    | zero => exact map_zero d
    | succ j => exact (e j).trans (hz j (Nat.lt_of_succ_lt_succ hj))
  · rintro ⟨v, hv, hz, hy⟩
    let w : ℕ → V := fun j => v (j+1)
    have e (j : ℕ) : jetD d a w j = jetD d a v (j+1) := by
      cases j <;> simp [jetD, w, hv]
    exact ⟨_, w, rfl, fun j hj => (e j).trans (hz _ (Nat.succ_lt_succ hj)),
      (e k).trans hy⟩


/-- Subtracting two finite lifts preserves the arrow relation. -/
theorem arrow_sub {b' y' : V} (h : Arrow d a k b y) (h' : Arrow d a k b' y') :
    Arrow d a k (b - b') (y - y') := by
  obtain ⟨v, hv, hz, hy⟩ := h
  obtain ⟨v', hv', hz', hy'⟩ := h'
  let w : ℕ → V := fun j => v j - v' j
  have e (j : ℕ) : jetD d a w j = jetD d a v j - jetD d a v' j := by
    cases j <;> simp only [jetD, w, map_sub]
    abel
  refine ⟨w, congrArg₂ (· - ·) hv hv', fun j hj => ?_, ?_⟩
  · rw [e, hz j hj, hz' j hj, sub_self]
  · rw [e, hy, hy']

/-- For a square-zero deformation, any earlier boundary has a lift with zero
output. Take the tail of an actual D-boundary after its zero coefficients. -/
theorem earlier_zero (sq : ∀ v j, jetD d a (jetD d a v) j = 0)
    (h : Earlier d a k y) : Arrow d a (k+1) y 0 := by
  obtain ⟨_, v, _, hz, hy⟩ := h
  let w : ℕ → V := fun j => jetD d a v (k+j)
  have e (j : ℕ) : jetD d a w j = 0 := by
    cases j with
    | zero =>
      change d (jetD d a v k) = 0
      cases k with
      | zero => exact sq v 0
      | succ m =>
        have z := sq v (m+1)
        rw [jetD, hz m (Nat.lt_succ_self m), map_zero, add_zero] at z
        exact z
    | succ j =>
      exact sq v (k+j+1)
  exact ⟨w, hy, fun j _ => e j, e _⟩

/-- Earlier-boundary equivalence on inputs implies the same equivalence on
outputs for any two choices of lifts, by subtracting three arrows. -/
theorem page_descent (sq : ∀ v j, jetD d a (jetD d a v) j = 0)
    {b' y' : V} (h : Arrow d a (k+1) b y) (h' : Arrow d a (k+1) b' y')
    (hb : Earlier d a k (b - b')) : Earlier d a k (y - y') := by
  have z := arrow_sub (arrow_sub h h') (earlier_zero sq hb)
  rw [sub_self, sub_zero] at z
  exact earlier_iff.mpr z

/-- Linear sum of the signed reverse saddles for one component. -/
def linearWord (w : List (V →ₗ[R] V)) : V →ₗ[R] V := w.sum

/-- Ordered sum of the length-two subwords, with composition in list order. -/
def quadratic : List (V →ₗ[R] V) → (V →ₗ[R] V)
  | [] => 0
  | v :: w => v.comp (linearWord w) + quadratic w

/-- Along a traversal a visit v takes the current signed dot x to the next
signed dot z. The first relation is neck cutting, the second is dot sliding,
and the third is anticommutation with the reverse-saddle sum a. -/
inductive Walk (d a : V →ₗ[R] V) :
    (V →ₗ[R] V) → List (V →ₗ[R] V) → (V →ₗ[R] V) → Prop
  | nil (x : V →ₗ[R] V) : Walk d a x [] x
  | step {x z y v : V →ₗ[R] V} {w : List (V →ₗ[R] V)}
      (neck : ∀ b, d (v b) + v (d b) = x b - z b)
      (slide : ∀ b, x (v b) + v (z b) = 0)
      (anti : ∀ b, a (v b) + v (a b) = 0)
      (tail : Walk d a z w y) : Walk d a x (v :: w) y

theorem traversal {z : V →ₗ[R] V} {w : List (V →ₗ[R] V)} (L : Walk d a x w z) :
    (∀ b, d (linearWord w b) + linearWord w (d b) = x b - z b) ∧
    (∀ b, a (linearWord w b) + linearWord w (a b) = 0) ∧
    (∀ b, a (quadratic w b) = quadratic w (a b)) ∧
    (∀ b, d (quadratic w b) = quadratic w (d b) + x (linearWord w b) + linearWord w (z b)) := by
  induction L with
  | nil x => simp [linearWord, quadratic]
  | @step x z y v w neck slide anti _ ih =>
    obtain ⟨lin, av, aq, dq⟩ := ih
    have l (b : V) : linearWord (v :: w) b = v b + linearWord w b := by
      simp [linearWord]
    have q (b : V) : quadratic (v :: w) b = v (linearWord w b) + quadratic w b := by
      simp [quadratic]
    refine ⟨fun b => ?_, fun b => ?_, fun b => ?_, fun b => ?_⟩
    · rw [l, l, map_add, add_add_add_comm,
        neck, lin]
      abel
    · rw [l, l, map_add, add_add_add_comm, anti, av, add_zero]
    · rw [q, q, map_add, aq, eq_neg_of_add_eq_zero_left (anti _),
        eq_neg_of_add_eq_zero_left (av _), map_neg, neg_neg]
    · have n (t : V) : d (v t) = x t - z t - v (d t) := eq_sub_of_add_eq (neck t)
      have m (t : V) : d (linearWord w t) = z t - y t - linearWord w (d t) :=
        eq_sub_of_add_eq (lin t)
      rw [q, q, l, l, map_add, n, m, dq, map_sub, map_sub, map_add,
        eq_neg_of_add_eq_zero_left (slide b)]
      abel

/-- The local signed-visit relations produce the input for the jet argument.
If the visit sum is -a rather than a, negate every visit and signed dot. -/
theorem closed_walk_data {w : List (V →ₗ[R] V)} (L : Walk d a x w x)
    (hs : linearWord w = a)
    (dx : ∀ b, d (x b) = x (d b)) (ax : ∀ b, a (x b) = x (a b)) :
    DotData d a x (quadratic w) := by
  obtain ⟨_, _, ac, dc⟩ := traversal L
  refine ⟨dx, ax, ac, fun b => ?_⟩
  rw [dc, hs, ax, two_smul, add_assoc]

section Rational
variable {F : Type*} [Field F] [CharZero F] [Module F V]
variable {d a x c : V →ₗ[F] V}

/-- Both orders of the dot and the page differential have earlier-boundary
output. The dot on the source is represented by the pointwise dot on a lift. -/
theorem dot_page (H : DotData d a x c) (h : Arrow d a (k + 1) b y) :
    Arrow d a (k + 1) (x b) (x y) ∧ Earlier d a k (x y) := by
  refine ⟨dot_arrow H _ h, ?_⟩
  obtain ⟨_, v, _, hz, hy⟩ := earlier_multiple H h
  let m : F := ((2 * (k + 1) : ℕ) : F)
  have hm : m ≠ 0 := Nat.cast_ne_zero.mpr (Nat.mul_ne_zero (by decide) (Nat.succ_ne_zero k))
  let w : ℕ → V := fun j => m⁻¹ • v j
  have e (j : ℕ) : jetD d a w j = m⁻¹ • jetD d a v j := by
    cases j <;> simp only [jetD, w, map_smul, smul_add]
  refine ⟨_, w, rfl, fun j hj => ?_, ?_⟩
  · rw [e, hz j hj, smul_zero]
  · rw [e, hy, ← Nat.cast_smul_eq_nsmul F]
    exact inv_smul_smul₀ hm (x y)


/-- With a closed word the ordinary square-zero identity for d yields the one
for the full jets. The linear and quadratic coefficients follow from the walk. -/
theorem closed_square {w : List (V →ₗ[F] V)} (L : Walk d a x w x)
    (hs : linearWord w = a) (dd : ∀ z, d (d z) = 0) (v : ℕ → V) (j : ℕ) :
    jetD d a (jetD d a v) j = 0 := by
  obtain ⟨da, aa, _⟩ := traversal L
  simp only [hs, sub_self] at da aa
  have az (z : V) : a (a z) = 0 := by
    have t : (2 : F) • a (a z) = 0 := by rw [two_smul, aa]
    have hn : (2 : F) ≠ 0 := by simp
    have h := congrArg ((2 : F)⁻¹ • ·) t
    rwa [inv_smul_smul₀ hn, smul_zero] at h
  match j with
  | 0 => exact dd _
  | 1 => simp only [jetD, map_add, dd, zero_add, da]
  | n + 2 => simp only [jetD, map_add, dd, az, zero_add, add_zero, da]

/-- At every page, the dotted output is an earlier boundary and any arrow
out of a representative of the dotted input has earlier-boundary output. -/
theorem closed_walk_page {w : List (V →ₗ[F] V)} (L : Walk d a x w x)
    (hs : linearWord w = a) (dd : ∀ z, d (d z) = 0)
    (dx : ∀ z, d (x z) = x (d z)) (ax : ∀ z, a (x z) = x (a z))
    (h : Arrow d a (k+1) b y) :
    Earlier d a k (x y) ∧
    ∀ b' y', Arrow d a (k+1) b' y' → Earlier d a k (b' - x b) → Earlier d a k y' := by
  obtain ⟨hd, hz⟩ := dot_page (closed_walk_data L hs dx ax) h
  refine ⟨hz, fun b' y' h' hb => ?_⟩
  have hz' := arrow_sub hd (earlier_iff.mp hz)
  rw [sub_zero, sub_self] at hz'
  have hh := page_descent (closed_square L hs dd) h' hz' hb
  rwa [sub_zero] at hh
end Rational

#print axioms commute_jet
#print axioms dot_arrow
#print axioms earlier_multiple
#print axioms earlier_iff
#print axioms arrow_sub
#print axioms earlier_zero
#print axioms page_descent
#print axioms traversal
#print axioms closed_walk_data
#print axioms dot_page
#print axioms closed_square
#print axioms closed_walk_page
end Jones.DotConnection
