import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Tactic.Abel
import Mathlib.Algebra.Ring.Basic
import Mathlib.Tactic.Ring

/-! Algebra of the odd-index lifting test. Degrees and cube inputs are external. -/
namespace Jones.OddIndex

variable {K H : Type} [AddCommGroup K] [AddCommGroup H]

structure Lift (K H : Type) [AddCommGroup K] [AddCommGroup H] where
  b : K →+ K
  B : K →+ K
  M : K →+ K
  d : H →+ H
  m : H →+ H
  incl : K →+ H
  proj : H →+ K
  first : ∀ x, b x = 0 → ∃ z, proj z = x
  middle : ∀ z, proj z = 0 → ∃ x, incl x = z
  last : ∀ x, incl x = 0 → ∃ y, b y = x
  dProj : ∀ z, proj (d z) = B (proj z)
  mProj : ∀ z, proj (m z) = M (proj z)
  dIncl : ∀ x, d (incl x) = incl (B x)
  mIncl : ∀ x, m (incl x) = incl (M x)
  odd : K → Prop
  eqn : ∀ z, odd (proj z) → d (m z) + m (d z) = incl (proj z)

variable (L : Lift K H)

/-- An isolated, simultaneous cycle at an odd index is impossible. -/
theorem odd_hit (x : K) (par : L.odd x) (hb : L.b x = 0)
    (hB : L.B x = 0) (hM : L.M x = 0) :
    ∃ u v w, x = L.B u + L.M v + L.b w := by
  obtain ⟨z,hz⟩ := L.first x hb
  obtain ⟨u,hu⟩ := L.middle (L.m z) (by rw [L.mProj, hz, hM])
  obtain ⟨v,hv⟩ := L.middle (L.d z) (by rw [L.dProj, hz, hB])
  have he : L.incl (x - (L.B u + L.M v)) = 0 := by
    rw [map_sub, map_add, ← L.dIncl, ← L.mIncl, hu, hv,
        L.eqn z (by rw [hz]; exact par), hz, sub_self]
  obtain ⟨w,hw⟩ := L.last _ he
  exact ⟨u,v,w,by rw [hw]; abel⟩

#print axioms odd_hit

/-- A coordinate functional extracts the component of an image at x.
    keep isolates the only possible source of M there. If that
    source comes via N from a space killed by M, there is no hit. -/
theorem blocked (x : K) (par : L.odd x) (hb : L.b x = 0)
    (hB : L.B x = 0) (hM : L.M x = 0)
    (coord N : K →+ K) (keep : K → K)
    (test : coord x ≠ 0)
    (noB : ∀ u, coord (L.B u) = 0)
    (nob : ∀ u, coord (L.b u) = 0)
    (onlyM : ∀ v, coord (L.M v) = coord (L.M (keep v)))
    (viaN : ∀ v, ∃ w, N w = keep v ∧ L.M w = 0)
    (comm : ∀ w, L.M (N w) = N (L.M w)) : False := by
  obtain ⟨u,v,w,hw⟩ := odd_hit L x par hb hB hM
  obtain ⟨z,hz,hzero⟩ := viaN v
  apply test
  rw [hw, map_add, map_add, noB, nob, onlyM, ← hz, comm, hzero, map_zero, map_zero]
  simp

#print axioms blocked

/-- If a subspace contains the image of a defect map and is stable
    under the raising operator, the entire range of the comparison
    lies there. The field can have any characteristic, with the
    appropriate sign absorbed by the defect. -/
theorem forward {V : Type} [AddCommGroup V] (A e T Z : V →+ V)
    (Tonto : Function.Surjective T)
    (eqn : ∀ x, e (T x) = A (e x) + Z x)
    (P : V → Prop) (zero : P 0) (add : ∀ x y, P x → P y → P (x+y))
    (stable : ∀ x, P x → P (A x)) (hit : ∀ x, P (Z x))
    (n : ℕ) (nil : ∀ x, (A^[n]) x = 0) :
    ∀ x, P (e x) := by
  have aux : ∀ j : ℕ, ∀ x, ∃ y z, P z ∧ e x = (A^[j]) (e y) + z := by
    intro j
    induction j with
    | zero => exact fun x => ⟨x,0,zero,by simp⟩
    | succ j ih =>
      intro x
      obtain ⟨w,rfl⟩ := Tonto x
      obtain ⟨y,z,hz,h⟩ := ih w
      exact ⟨y,A z + Z w,add _ _ (stable _ hz) (hit w),by
         rw [eqn,h,map_add,add_assoc,Function.iterate_succ_apply']⟩
  intro x
  obtain ⟨_,z,hz,h⟩ := aux n x
  rwa [h,nil,zero_add]

#print axioms forward

/-- Local signed matrix check for the simultaneous formal model.
    p and q are consecutive parity bits. -/
theorem signed_bits {R : Type} [CommRing R] (p q : R)
    (hp : p*p=p) (hq : q*q=q) :
    (-2*q)*q - p*(-2*p) = (1-2*q) - (1-2*p) ∧
    ((1-2*q)+(1-2*p))*q = (q*p)*(-2*p) ∧
    ((1-2*q)+(1-2*p))*p = (-2*q)*(q*p) ∧
    (1-2*q)^2 = 1 := by
  have pp : p^2 = p := by rw [pow_two,hp]
  have qq : q^2 = q := by rw [pow_two,hq]
  refine ⟨?_,?_,?_,?_⟩
  all_goals ring_nf
  all_goals simp only [pp,qq]
  all_goals ring

#print axioms signed_bits

/-- m counts diagonal pivots. D is a primitive of r-m, where r
    is the capacity of a shifted block. -/
def leftCount (m D : ℕ → ℤ) : ℕ → ℤ
  | 0 => m 0
  | n+1 => min (m (n+1)) (leftCount m D n + D (n+1) - D n)

/-- Each running minimum is attained at a definite left endpoint. -/
theorem attained (m D : ℕ → ℤ) (n : ℕ) :
    ∃ p, p ≤ n ∧ leftCount m D n = m p + D n - D p := by
  induction n with
  | zero => exact ⟨0,le_rfl,by rw [leftCount]; omega⟩
  | succ n ih =>
    obtain ⟨p,hp,h⟩ := ih
    rw [leftCount, h]
    by_cases c : m (n+1) ≤ m p + D n - D p + D (n+1) - D n
    · exact ⟨n+1,le_rfl,by omega⟩
    · exact ⟨p,by omega,by omega⟩

#print axioms attained

/-- The diagonal-minor inequalities yield a feasible split of each
    rank between chains attached at the left and at the right. -/
theorem attach (m D k u : ℕ → ℤ)
    (cuts : ∀ p q, p ≤ q → 0 ≤ m p + D q - D p)
    (cap : ∀ n, D (n+1) - D n =
       min (m n + k n) (m (n+1) + u (n+1)) - m n) (n : ℕ) :
    let x := leftCount m D
    0 ≤ x n ∧ x n ≤ m n ∧ x (n+1) ≤ x n + k n ∧
      m n - x n ≤ m (n+1) - x (n+1) + u (n+1) := by
  dsimp only
  obtain ⟨p,hp,h⟩ := attained m D n
  have low := cuts p n hp
  have high : leftCount m D n ≤ m n := by
    cases n with
    | zero => exact le_rfl
    | succ j => rw [leftCount]; omega
  have c := cap n
  have step : leftCount m D (n+1) = min (m (n+1)) (leftCount m D n + D (n+1) - D n) := rfl
  omega

#print axioms attach

/-- An odd endpoint cannot be served by either torsion slot of its own
    length-one pair. The source index is a, and x is the free index. -/
theorem away {a x j : ℤ} (hj : 1 ≤ j) (odd : x % 2 = 1)
    (edge : x = a-1+4*j ∨ x = a+1+4*j ∨
            x = a-1+1-4*j ∨ x = a+1+1-4*j) :
    (a % 2 = 0 ∧ a+1 < x) ∨ (a % 2 = 1 ∧ x < a) := by
  omega

#print axioms away

/-- At a cut the two halves are bounded by the earlier source slots
    and later target slots. Split off equal diagonal ranks. -/
theorem cut {before middle after left right rank : ℕ}
    (major : before + middle + after ≤ rank)
    (minor : rank ≤ before + left + after + right) :
    middle ≤ left + right := by omega

#print axioms cut

end Jones.OddIndex
