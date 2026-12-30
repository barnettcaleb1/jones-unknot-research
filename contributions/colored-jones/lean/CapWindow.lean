import Std

/-!
# A finite window in a cap degeneration

A split arrow on a graded polynomial module has source degree f and sends
the source to v^r times a target of degree f+1-r. We include the unit
arrows (r = 0), which carry no torsion but affect every truncated complex.
The input to the comparison is rank semicontinuity for the split fibers.
-/
namespace Jones.CapWindow

structure Arrow where
  f : Int
  r : Nat

/-- The degree-i contribution of a split arrow modulo v^m.
Both its source monomial and its image must survive truncation. -/
def active (i : Int) (m : Nat) (a : Arrow) : Int :=
  if 0 ≤ i-a.f ∧ i-a.f < m ∧ i-a.f+a.r < m then 1 else 0

def inside (lo hi : Int) (a : Arrow) : Int :=
  if 0 < a.r ∧ lo ≤ a.f+1-a.r ∧ a.f ≤ hi then 1 else 0

def cut (lo hi : Int) (a : Arrow) : Int :=
  if a.r = 0 ∧ lo-1 ≤ a.f ∧ a.f ≤ hi then 1 else 0

theorem arrow_window (i : Int) (m : Nat) (a : Arrow) :
    active i m a = inside (i+2-m) i a + cut (i+2-m) i a := by
  unfold active inside cut
  repeat' split
  all_goals omega

def rankAt (s : List Arrow) (i : Int) (m : Nat) := (s.map (active i m)).sum
def bars (s : List Arrow) (lo hi : Int) := (s.map (inside lo hi)).sum
def cuts (s : List Arrow) (lo hi : Int) := (s.map (cut lo hi)).sum

theorem rank_window (s : List Arrow) (i : Int) (m : Nat) :
    rankAt s i m = bars s (i+2-m) i + cuts s (i+2-m) i := by
  unfold rankAt bars cuts
  induction s with
  | nil => simp
  | cons a s ih =>
    simp only [List.map_cons, List.sum_cons, ih, arrow_window i m a]
    omega

def RankComparison (s g : List Arrow) : Prop :=
  ∀ (i : Int) (m : Nat), 0 < m → rankAt s i m ≤ rankAt g i m

/-- The empty window lo = hi+1 records just the unit arrows in degree hi. -/
theorem windows (s g : List Arrow) :
    RankComparison s g ↔ ∀ lo hi : Int, lo ≤ hi+1 →
      bars s lo hi + cuts s lo hi ≤ bars g lo hi + cuts g lo hi := by
  constructor
  · intro h lo hi range
    have eq := h hi (hi+2-lo).toNat (by omega)
    rw [rank_window, rank_window, show hi+2-↑(hi+2-lo).toNat = lo by omega] at eq
    exact eq
  · intro h i m hm
    rw [rank_window, rank_window]
    exact h _ _ (by omega)

theorem minimal (s g : List Arrow) (hm : ∀ a ∈ s, 0 < a.r)
    (h : RankComparison s g) (lo hi : Int) (range : lo ≤ hi+1) :
    bars s lo hi ≤ bars g lo hi + cuts g lo hi := by
  have hz : cuts s lo hi = 0 := by
    clear h
    unfold cuts
    induction s with
    | nil => simp
    | cons a s ih =>
      have ha := hm a (by simp)
      have hv : cut lo hi a = 0 := by unfold cut; split <;> omega
      rw [List.map_cons, List.sum_cons, hv, ih (fun b hb => hm b (by simp [hb]))]
      rfl
  have hw := (windows s g).mp h lo hi range
  omega

#print axioms arrow_window
#print axioms rank_window
#print axioms windows
#print axioms minimal
end Jones.CapWindow
