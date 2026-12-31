import Mathlib.Data.Int.Basic

/-!
Numerical consequences of the proposed elliptic cube. The geometric
identification, rank one, and the comparison over the field are inputs.
a denotes half quantum degree and d denotes a minus homological height.
-/
namespace Jones.EllipticCube

theorem normalization (n f r v A C : ℤ) (hc : 2 * A = n + f + r - 3 * v)
    (ht : C = A - f + v) (p m s j k i a d l t : ℤ)
    (height : i = f - p + m - v)
    (letters : l = j + p + m - s - k)
    (quantum : 2 * a = n + i - 2 * v + (r + p + m - 2 * s) - 2 * l)
    (diag : d = a - i) (total : t = m + j - k) :
    a - A = -j + k - p ∧ t = C - d := by
  constructor <;> omega

theorem shift (a i a' i' n : ℤ) (h : i' = i + n)
    (coh : a' - i' = a - i - 1) (character : a' % 3 = a % 3)
    (later : 2 ≤ n) :
    a' - a = n - 1 ∧ n % 3 = 1 ∧ 4 ≤ n := by
  refine ⟨?_, ?_, ?_⟩ <;> omega

def AtMostTwo (S : ℤ → ℤ → Prop) : Prop :=
  ∀ a b c x y z, S a x → S b y → S c z →
    a % 3 = b % 3 → b % 3 = c % 3 → x = y ∨ y = z ∨ x = z

def Out (S : ℤ → ℤ → Prop) (a d : ℤ) : Prop :=
  ∃ a', S a' (d - 1) ∧ a + 3 ≤ a' ∧ a' % 3 = a % 3

structure Conditions (S : ℤ → ℤ → Prop) where
  boundedBelow : ∃ l, ∀ a d, S a d → l ≤ a
  sameColumn : ∀ a d, S a d → a ≠ 0 → ∃ e, S a e ∧ d ≠ e
  elliptic : ∀ a d, S a d → a % 3 ≠ 0 →
    Out S a d ∨ ∃ b, S b (d + 1) ∧ b + 3 ≤ a ∧ b % 3 = a % 3

variable {S : ℤ → ℤ → Prop}

theorem twoSources (small : AtMostTwo S) (a x y : ℤ) (hx : S a x)
    (hy : S a y) (ne : x ≠ y) (ox : Out S a x) (oy : Out S a y) : False := by
  obtain ⟨b, hb, _, cb⟩ := ox
  obtain ⟨c, hc, _, cc⟩ := oy
  have p := small a a b x y (x - 1) hx hy hb rfl cb.symm
  have q := small a a c x y (y - 1) hx hy hc rfl cc.symm
  omega

theorem descent (h : Conditions S) (small : AtMostTwo S)
    (a d : ℤ) (ha : S a d) (hn : a % 3 ≠ 0) :
    ∃ b e, S b e ∧ b + 3 ≤ a ∧ b % 3 ≠ 0 := by
  obtain ⟨e, he, ne⟩ := h.sameColumn a d ha (by omega)
  rcases h.elliptic a d ha hn with p | ⟨b, hb, le, eq⟩
  · rcases h.elliptic a e he hn with q | ⟨c, hc, le, eq⟩
    · exact (twoSources small a d e ha he ne p q).elim
    · exact ⟨c, _, hc, le, by omega⟩
  · exact ⟨b, _, hb, le, by omega⟩

theorem onlyZeroResidue (h : Conditions S) (small : AtMostTwo S)
    (a d : ℤ) (ha : S a d) : a % 3 = 0 := by
  obtain ⟨l, hl⟩ := h.boundedBelow
  suffices ∀ n : ℕ, ∀ b e, S b e → b < l + n → b % 3 = 0 from
    this (a - l + 1).toNat a d ha (by omega)
  intro n
  induction n with
  | zero =>
    intro b e hb le
    have := hl b e hb
    omega
  | succ n ih =>
    intro b e hb le
    by_cases p : b % 3 = 0
    · exact p
    · obtain ⟨c, z, hc, lt, ne⟩ := descent h small b e hb p
      exact (ne (ih c z hc (by omega))).elim

/-- If both rank-one comparisons have a cancellation, some
residue must contain at least three distinct diagonals. -/
theorem supportTest (h : Conditions S) (small : AtMostTwo S)
    (planePair : ∃ a x, S a x ∧ Out S a x)
    (bnPair : ∃ b y k, S b y ∧ S (b + k) (y + k - 1) ∧ 1 ≤ k) :
    False := by
  obtain ⟨a, x, ha, c, hc, _, eq⟩ := planePair
  obtain ⟨b, y, k, hb, hd, pos⟩ := bnPair
  have za := onlyZeroResidue h small a x ha
  have zb := onlyZeroResidue h small b y hb
  have zd := onlyZeroResidue h small _ _ hd
  have p := small a c b x (x - 1) y ha hc hb eq.symm (by omega)
  have q := small a c (b + k) x (x - 1) (y + k - 1) ha hc hd eq.symm (by omega)
  omega

/-- With three diagonals, a lowest-row slot off residue zero
requires a sufficiently early middle-row slot. -/
theorem bottom (h : Conditions S) (a d : ℤ) (ha : S a d)
    (low : ∀ b, ¬ S b (d - 1)) (hn : a % 3 ≠ 0) :
    ∃ b, S b (d + 1) ∧ b + 3 ≤ a ∧ b % 3 = a % 3 := by
  rcases h.elliptic a d ha hn with ⟨b, hb, _, _⟩ | e
  · exact (low b hb).elim
  · exact e

end Jones.EllipticCube

#print axioms Jones.EllipticCube.normalization
#print axioms Jones.EllipticCube.shift
#print axioms Jones.EllipticCube.twoSources
#print axioms Jones.EllipticCube.descent
#print axioms Jones.EllipticCube.onlyZeroResidue
#print axioms Jones.EllipticCube.supportTest
#print axioms Jones.EllipticCube.bottom
