import Std

/-!
# Graded comparison under a cap degeneration

In each even bar count every other occupied position, beginning at its lower
endpoint. The difference of the Hilbert functions includes the two free tails.
Use the rank-drop equations on both a complex and its dual. Inputs and outputs
are integer sequences indexed by the degree h-q.
-/
namespace Jones.CapIntervals

abbrev Seq := Int → Int
def BoundedLeft (f : Seq) : Prop := ∃ m, ∀ i, i < m → f i = 0

/-- A falling free-line correction, with positions of one parity marked. -/
def mark (lo hi i : Int) : Int :=
  if lo ≤ i ∧ i < hi ∧ (i-lo) % 2 = 0 then 1 else 0

theorem two (lo hi i : Int) (he : (hi-lo) % 2 = 0) (h : lo ≤ hi) :
    mark lo hi i + mark lo hi (i-1) =
      (if lo ≤ i then (1:Int) else 0) - (if hi ≤ i then (1:Int) else 0) := by
  unfold mark
  repeat' split
  all_goals omega

theorem cancel (f g : Seq) (h : ∀ i, f i + f (i-1) = g i + g (i-1))
    (m : Int) (hm : ∀ i, i < m → f i = g i) : f = g := by
  funext i
  by_cases hi : i < m
  · exact hm i hi
  have step : ∀ n : Nat, f (m+n) = g (m+n) := by
    intro n
    induction n with
    | zero =>
      simp
      have eq := h m
      rw [hm (m-1) (by omega)] at eq
      omega
    | succ n ih =>
      have eq := h (m + ↑(n+1))
      rw [show m + ↑(n+1) - 1 = m + ↑n by omega, ih] at eq
      omega
  have := step (i-m).toNat
  rwa [show m + ↑(i-m).toNat = i by omega] at this

def RankDrop (special generic drop : Seq) (p q : Int) : Prop :=
  ∀ i, special i + special (i-1) - generic i - generic (i-1) +
    (if p ≤ i then 1 else 0) - (if q ≤ i then 1 else 0) =
    drop i + drop (i-1)

theorem compare (a b r : Seq) (ha : BoundedLeft a) (hb : BoundedLeft b)
    (hr : BoundedLeft r) (p q : Int) (hp : q ≤ p) (he : (p-q)%2 = 0)
    (hd : RankDrop a b r p q) :
    ∀ i, a i = b i + r i + mark q p i := by
  obtain ⟨x,hx⟩ := ha
  obtain ⟨y,hy⟩ := hb
  obtain ⟨z,hz⟩ := hr
  suffices a = (fun i => b i + r i + mark q p i) by
    intro i
    exact congrFun this i
  apply cancel _ _ _ (min q (min x (min y z)))
  · intro i hi
    rw [hx i (by omega), hy i (by omega), hz i (by omega)]
    simp [mark, show ¬q ≤ i by omega]
  · intro i
    have := hd i
    have := two q p i he hp
    omega

/-- Duality reflects the whole interval, hence its alternating selection
starts one step after reflection. The dual drops are already reflected here. -/
def DualDrop (a b r : Seq) (p q : Int) : Prop :=
  ∀ i, a i + a (i-1) - b i - b (i-1) +
    (if i ≤ p then 1 else 0) - (if i ≤ q then 1 else 0) =
    r i + r (i-1)

theorem graded_bound (a b r s : Seq) (ha : BoundedLeft a) (hb : BoundedLeft b)
    (hr : BoundedLeft r) (hs : BoundedLeft s)
    (nr : ∀ i, 0 ≤ r i) (ns : ∀ i, 0 ≤ s i)
    (p q : Int) (he : (p-q)%2 = 0)
    (hd : RankDrop a b r p q) (hd' : DualDrop a b s p q) (i : Int) :
    b i + (if q ≤ p then mark q p i else mark (p+1) (q+1) i) ≤ a i := by
  split
  next h =>
    rw [compare a b r ha hb hr p q h he hd i]
    have := nr i
    omega
  next h =>
    have rev : RankDrop a b s (q+1) (p+1) := by
      intro j
      have := hd' j
      repeat' split at *
      all_goals omega
    rw [compare a b s ha hb hs (q+1) (p+1) (by omega) (by omega) rev i]
    have := ns i
    omega

#print axioms two
#print axioms cancel
#print axioms compare
#print axioms graded_bound
end Jones.CapIntervals
