import Mathlib.Tactic.Ring
import Mathlib.Logic.Relation
import Mathlib.Order.WellFounded

/-!
# A test on grids with Jones polynomial one

The topology supplies the vertices, the interpretation of swaps and the
unknot implications. No bound on intermediate vertex heights is needed.
-/
namespace Jones.GridExchange

def cost (n k : ℤ) : ℤ := k * (n - k)

/-- Both reconnections of two interleaved chords. -/
theorem gaps (p q r s : ℤ) :
    let n := p + q + r + s
    let w := cost n (p+q) + cost n (q+r)
    w - (cost n p + cost n r) = 2*q*s ∧
    w - (cost n q + cost n s) = 2*p*r := by
  dsimp [cost]
  constructor <;> ring

theorem drift (n k : ℤ) :
    cost n (k-1) + cost n (k+1) - 2 * cost n k = -2 := by
  unfold cost
  ring

/-- The analogous savings for the exponential cost, writing the four
powers of the base in cyclic order. -/
theorem exponential (a b c d : ℤ) :
    a + b*c*d + c + d*a*b - (a*b + c*d + b*c + d*a) =
      (a+c)*(b-1)*(d-1) := by ring

/-- After resolution each of the four incident ends still occurs at
both positions, once in each of the two orders taken together. -/
theorem mean (u v a b c d e f g h : ℤ) :
    let old := u + a + b + g + h
    let swapped := u + e + f + c + d
    let left := v + a + c + f + h
    let right := v + e + g + b + d
    left + right = old + swapped - 2*(u-v) := by
  dsimp
  ring

theorem cheaper {old swapped left right drop : ℤ}
    (avg : left + right = old + swapped - 2*drop)
    (gain : 0 < drop) (down : swapped ≤ old) :
    min left right < old := by omega

variable {G : Type*}

/-- Vertices are taken only from the successful grids at a fixed size.
A switch comes with a third vertex for its cheaper knot smoothing. -/
structure Table (G : Type*) where
  height : G → ℕ
  exit : G → Prop
  free : G → G → Prop
  tri : G → G → G → Prop

namespace Table
variable (T : Table G)

def edge (e : ℕ) (x y : G) : Prop :=
  T.free x y ∨ ∃ z, T.tri x y z ∧ T.height z < e

def escapes (x : G) : Prop :=
  ∃ y, Relation.ReflTransGen (T.edge (T.height x)) x y ∧
    (T.exit y ∨ T.height y < T.height x)

theorem propagate (safe : G → Prop) {e : ℕ}
    (low : ∀ z, T.height z < e → safe z)
    (move : ∀ x y, T.free x y → safe y → safe x)
    (two : ∀ x y z, T.tri x y z → safe z → safe y → safe x)
    {x y : G} (path : Relation.ReflTransGen (T.edge e) x y) :
    safe y → safe x := by
  induction path with
  | refl => exact id
  | @tail y z _ step ih =>
    intro hz
    apply ih
    rcases step with ordinary | ⟨w, tri, small⟩
    · exact move y z ordinary hz
    · exact two y z w tri (low w small) hz

/-- At fixed size the boundary assumption uses detection at smaller sizes.
The last hypothesis uses ordinary exchanges only. -/
theorem criterion (safe : G → Prop)
    (boundary : ∀ y, T.exit y → safe y)
    (move : ∀ x y, T.free x y → safe y → safe x)
    (two : ∀ x y z, T.tri x y z → safe z → safe y → safe x)
    (simple : ∀ x, safe x → ∃ y, Relation.ReflTransGen T.free x y ∧ T.exit y) :
    (∀ x, T.escapes x) ↔ (∀ x, safe x) := by
  constructor
  · intro allx x
    induction x using (measure T.height).wf.induction with
    | h x ih =>
      obtain ⟨y, path, finish⟩ := allx x
      apply T.propagate safe (e := T.height x) (fun z h => ih z h) move two path
      exact finish.elim (boundary y) (ih y)
  · intro allx x
    obtain ⟨y, path, finish⟩ := simple x (allx x)
    refine ⟨y, ?_, Or.inl finish⟩
    clear finish
    induction path with
    | refl => exact .refl
    | tail _ step ih => exact ih.tail (Or.inl step)

theorem no_drop (safe : G → Prop)
    (two : ∀ x y z, T.tri x y z → safe z → safe y → safe x)
    {x y z : G} (bad : ¬ safe x)
    (low : ∀ z, T.height z < T.height x → safe z)
    (tri : T.tri x y z)
    (avg : 2 * T.height z < T.height x + T.height y) :
    T.height x ≤ T.height y := by
  by_contra h
  exact bad (two x y z tri (low z (by omega)) (low y (by omega)))

end Table
end Jones.GridExchange

#print axioms Jones.GridExchange.gaps
#print axioms Jones.GridExchange.drift
#print axioms Jones.GridExchange.exponential
#print axioms Jones.GridExchange.mean
#print axioms Jones.GridExchange.cheaper
#print axioms Jones.GridExchange.Table.propagate
#print axioms Jones.GridExchange.Table.criterion
#print axioms Jones.GridExchange.Table.no_drop
