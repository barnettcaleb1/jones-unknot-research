import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Algebra.Ring.Basic
import Mathlib.Tactic.Ring

/-!
Local checks for the cut and two-diagonal arguments. The constructions
of the spectral sequences and their grading bounds remain on paper.
-/
namespace Jones.SignedCuts

section Twist
variable {R : Type} [CommRing R] (h x : R)

/-- Merge after changing one of the two labels by X ↦ X+h.
    The two expressions come from the splits of 1 and X. -/
theorem switched_split (two : (2 : R) = 0) (rel : x^2 = h*x) :
    (x+h) + x + h = 0 ∧ (x+h)*x = 0 := by
  constructor
  · calc
      _ = 2 * (x+h) := by ring
      _ = 0 := by rw [two, zero_mul]
  · calc
      _ = (x^2 - h*x) + 2 * (h*x) := by ring
      _ = 0 := by rw [rel, sub_self, two, zero_mul, add_zero]

/-- A positive bridge between trees colored s and t at its ends.
    In characteristic two, s+t records whether a flip is needed. -/
theorem edge_value (rel : x^2 = h*x) (s t : R) :
    x*(x+(s+t)*h) = h*((1+s+t)*x) := by
  calc
    _ = x^2 + (s+t)*h*x := by ring
    _ = _ := by rw [rel]; ring

end Twist

/-- k = parts, s = negative edges between parts, t = deleted positives,
    w = weight across the partition, r = rank increment,
    l = discarded positives internal to a part. -/
theorem tight_partition {k s t w r l : ℕ}
    (rank : k + r = 1 + t) (account : w + s + l = t)
    (cuts : 2*k ≤ 2*w) :
    s + 1 ≤ r ∧ (r = s+1 ↔ w = k ∧ l = 0) := by
  omega

/-- Prefix counts before cancellation of the plane pairs. -/
theorem prefix_bound {up low mult extra : ℕ}
    (euler : up = low + extra) (plane : low + mult ≤ up) :
    mult ≤ extra := by omega

/-- At a cut j, a = even sources starting there and b = odd
targets ending at j+1. An interval counted twice is a page-two
arrow. m,p,n are the minority counts on the three cuts. -/
theorem cut_cost {a b D m p n E O s t i k R : ℕ}
    (adjacent : a+b ≤ t+p+D)
    (even : E ≤ a+m+s) (odd : O ≤ b+n) (base : t+s ≤ 1)
    (off : k = 1 → t+s = 0)
    (extra : k ≤ 1)
    (src : R+i ≤ 2*E) (tgt : R ≤ 2*O+k) :
    R ≤ D+m+p+n+1 ∧ R ≤ 2*(D+m+p+n) := by
  by_cases h : k = 1
  · have := off h
    omega
  · omega

/-- Difference of the two fluxes across a cut. The indicator of the
    origin is an Euler surplus. The survivor has even diagonal. -/
theorem flux {internalEven internalOdd even odd up down origin survivor : ℕ}
    (start : even = internalEven + internalOdd + up + survivor)
    (finish : odd = internalEven + internalOdd + down)
    (unit : even = odd + origin) :
    up + survivor = down + origin := by omega

#print axioms cut_cost
#print axioms flux

theorem commute {M : Type} [AddCommGroup M] (B N b : M →+ M)
    (comm : ∀ x, b x = B (N x) + N (B x)) (sq : ∀ x, B (B x) = 0) (x : M) :
    b (B x) = B (b x) := by
  rw [comm, comm, map_add, sq, map_zero, sq, add_zero, zero_add]

/-- On simple positive weights, u and l are first differentials
    within rows and cross goes up two weights from the lower row. -/
structure Band where
  U : ℕ → Prop
  L : ℕ → Prop
  u : ℕ → Prop
  l : ℕ → Prop
  cross : ℕ → Prop
  origin : U 0
  noLower : ¬ L 0
  equal : ∀ i, L (i+1) ↔ U (i+1)
  upper : ∀ i, u i → U (i+1)
  lower : ∀ i, l i → L (i+1)
  fromLower : ∀ i, (l i ∨ cross i) → L i
  disjoint : ∀ i, u i → ¬ u (i+1)
  later : ∀ i, cross i → ¬ u (i+2)
  coverU : ∀ i, i < 3 → U i →
    u i ∨ (∃ j, i = j+1 ∧ u j) ∨ (∃ j, i = j+2 ∧ cross j)
  coverL : L 1 → l 1 ∨ l 0 ∨ cross 1

theorem obstruction (D : Band) (third : D.u 0 → D.u 3) : False := by
  have h0 : D.u 0 := by
    rcases D.coverU 0 (by decide) D.origin with h | ⟨j,h,_⟩ | ⟨j,h,_⟩
    · exact h
    · omega
    · omega
  have h3 := third h0
  have l1 : D.l 1 := by
    rcases D.coverL ((D.equal 0).mpr (D.upper _ h0)) with h | h | h
    · exact h
    · exact False.elim (D.noLower (D.fromLower _ (.inl h)))
    · exact False.elim (D.later 1 h h3)
  have u2 := (D.equal 1).mp (D.lower _ l1)
  rcases D.coverU 2 (by decide) u2 with h | ⟨j,h,hj⟩ | ⟨j,h,hj⟩
  · exact D.disjoint 2 h h3
  · have : j = 1 := by omega
    subst j
    exact D.disjoint 0 h0 hj
  · have : j = 0 := by omega
    subst j
    exact D.noLower (D.fromLower 0 (.inr hj))

/-- The nonzero B-image of b applied to the top generator forces the
    second horizontal arrow that obstructs the Bar-Natan matching. -/
theorem two_rows (D : Band) {M : Type} [AddCommGroup M] (B N b : M →+ M)
    (comm : ∀ x, b x = B (N x) + N (B x)) (sq : ∀ x, B (B x) = 0)
    (v : M) (first : D.u 0 → b v ≠ 0) (injective : b v ≠ 0 → B (b v) ≠ 0)
    (target : b (B v) ≠ 0 → D.u 3) : False := by
  apply obstruction D
  intro h
  apply target
  rw [commute B N b comm sq]
  exact injective (first h)

#print axioms switched_split
#print axioms edge_value
#print axioms tight_partition
#print axioms prefix_bound
#print axioms commute
#print axioms obstruction
#print axioms two_rows

/-- Reduction of four entries of the signed comparison. a and z
    are the outer pivot coefficients, b and y the inner ones.
    u,v,w are upper entries and l,r are lower entries.
    t and s come from halving the first two diagonal coefficients. -/
theorem incompatible {k : Type} [CommRing k] [IsDomain k]
    {a b y z u v w l r t s h : k}
    (ha : a ≠ 0) (hl : l ≠ 0) (hv : v ≠ 0) (hr : r ≠ 0) (hy : y ≠ 0)
    (left : b*u = l*a) (right : z*w = r*y)
    (first : u ≠ 0 → t*u = -a)
    (second : u ≠ 0 → s*v = b+l*t)
    (square : u ≠ 0 → w = h*s) : False := by
  have hu : u ≠ 0 := by
    intro he
    rw [he, mul_zero] at left
    exact mul_ne_zero hl ha left.symm
  have nz := mul_ne_zero hr hy
  rw [← right, square hu] at nz
  have prod : s*v*u = 0 := by
    rw [second hu, add_mul, left, mul_assoc l, first hu, mul_neg, add_neg_cancel]
  have hs : s = 0 := by
    by_contra ne
    exact mul_ne_zero (mul_ne_zero ne hv) hu prod
  rw [hs, mul_zero, mul_zero] at nz
  exact nz rfl

#print axioms incompatible

end Jones.SignedCuts
