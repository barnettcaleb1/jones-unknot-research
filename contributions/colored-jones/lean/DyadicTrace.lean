import Mathlib.Tactic.Ring
import Mathlib.Algebra.Group.Hom.Defs
import Mathlib.Algebra.Ring.Defs

/-!
# Interchanging two actual powers and separating their third-color traces

The ordinary calculation takes the linear expression for the last power as
a hypothesis. The other calculation takes three permutation weights in a
splitting ring. Units, the descent to the base ring and realization by
string links are proved separately.
-/
namespace Jones.DyadicTrace

section
variable {S : Type*} [Ring S] {B : Type*} [AddCommMonoid B]

/-- A cyclic additive trace. Only the middle power needs a two-term expansion. -/
theorem exchange (tr : S →+ B) (cyc : ∀ a b, tr (a * b) = tr (b * a))
    (P Q T U a b : S) (expand : U = a + b * Q)
    (hPT : P*T = T*P)
    (haP : a*P = P*a) (haT : a*T = T*a)
    (hbQ : b*Q = Q*b) (hbT : b*T = T*b) :
    tr (P * Q * T * U) = tr (P * U * T * Q) := by
  subst U
  rw [mul_add, mul_add P, add_mul, add_mul, map_add, map_add]
  have first : tr (P * Q * T * a) = tr (P * a * T * Q) := by
    rw [mul_assoc (P*Q), cyc (P*Q), ← mul_assoc (T*a), mul_assoc T a,
        haP, ← mul_assoc T, ← hPT, mul_assoc P T, ← haT, ← mul_assoc]
  have second : P * Q * T * (b * Q) = P * (b * Q) * T * Q := by
    rw [← mul_assoc, mul_assoc (P*Q) T, ← hbT, ← mul_assoc (P*Q),
        mul_assoc P Q, ← hbQ]
  rw [first, second]
end

variable {R : Type*} [CommRing R]

theorem cycle_difference (a b c ia ib ic : R)
    (ha : a * ia = 1) (hb : b * ib = 1) (hc : c * ic = 1) :
    (a*b*c) * ((a^2*ib + b^2*ic + c^2*ia) -
      (a^2*ic + b^2*ia + c^2*ib)) =
        (a-b)*(b-c)*(c-a)*(a+b+c) := by
  calc
    _ = a^3 * ((b*ib)*c - (c*ic)*b) +
        b^3 * ((c*ic)*a - (a*ia)*c) + c^3 * ((a*ia)*b - (b*ib)*a) := by ring
    _ = _ := by rw [ha, hb, hc]; ring

def weight (t a b x y : R) := (1-x-y)*t + x*a + y*b

def den (t a b : R) := (a-b)*(a+b-2*t)

def coord (t a b r s : R) := (a-t)*(r-t) - (b-t)*(s-t)

theorem recover (t a b x y : R) :
    coord t a b (weight t a b x y) (weight t b a x y) = den t a b * x ∧
    coord t a b (weight t b a x y) (weight t a b x y) = den t a b * y := by
  unfold coord weight den
  constructor <;> ring

/-- A unique pair over any commutative splitting algebra where the determinant
is invertible. Uniqueness is needed for the descent under the involution. -/
theorem paired (t a b w : R) (unit : w * den t a b = 1) (r s : R) :
    ∃! p : R × R, weight t a b p.1 p.2 = r ∧ weight t b a p.1 p.2 = s := by
  refine ⟨(w * coord t a b r s, w * coord t a b s r), ?_, ?_⟩
  · change weight _ _ _ _ _ = _ ∧ weight _ _ _ _ _ = _
    dsimp only
    constructor
    · calc
        _ = t + (w * den t a b) * (r-t) := by unfold weight coord den; ring
        _ = r := by rw [unit]; ring
    · calc
        _ = t + (w * den t a b) * (s-t) := by unfold weight coord den; ring
        _ = s := by rw [unit]; ring
  · rintro ⟨x,y⟩ ⟨hx,hy⟩
    dsimp only at hx hy
    obtain ⟨h₁,h₂⟩ := recover t a b x y
    rw [hx,hy] at h₁ h₂
    rw [h₁,h₂,← mul_assoc,← mul_assoc,unit,one_mul,one_mul]

#print axioms exchange
#print axioms cycle_difference
#print axioms recover
#print axioms paired
end Jones.DyadicTrace
