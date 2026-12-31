import Mathlib.Tactic.Ring

/-!
Integer consequences of the normalized evaluation line.
The line, its specialization and the determinant comparison are geometric inputs.
-/
namespace Jones.NodalMoment

theorem signedDegree (n r f v A C : ℤ)
    (ha : 2*A = n+r+f-3*v) (hc : C = A-f+v) :
    2*A - 2*(f-v) + (2*f-n-(f-v)) = r ∧
    2*f-n-(f-v)=r-2*C := by
  omega

theorem negativeTheta (upole t eva : ℤ) (hs : upole=2*t)
    (hm : eva+t = upole) : eva=t := by omega

theorem stabilizedOrder (r p m x : ℤ)
    (h : p+m=r+2) (ev : x+1+1=p+m) : x=r := by omega

theorem periodicDegree (r a b : ℤ)
    (tar : a = r) (van : a-b=r) : b=0 := by omega

def moment : List (ℤ × ℤ) → ℤ
  | [] => 0
  | (s,w) :: xs => s*w + moment xs

def ends : List (ℤ × ℤ × ℤ) → List (ℤ × ℤ)
  | [] => []
  | (s,w,l) :: xs => (-s,w) :: (s,w+l) :: ends xs

def signedLength : List (ℤ × ℤ × ℤ) → ℤ
  | [] => 0
  | (s,_,l) :: xs => s*l + signedLength xs

theorem pairMoment (xs : List (ℤ × ℤ × ℤ)) :
    moment (ends xs) = signedLength xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    obtain ⟨s,w,l⟩ := x
    simp only [ends, moment, signedLength, ih]
    ring

theorem weightedQuotient (weight val : ℤ) (fixed : 0=weight-val) :
    val=weight := by omega

theorem derivativeFromDegree (w j free p : ℤ)
    (xs : List (ℤ × ℤ × ℤ))
    (order : free = (6+3*6)*w)
    (detline : -2*j = free+(6+3*6)*signedLength xs)
    (Euler : p = moment ((1,w) :: ends xs)) :
    -j = 12*p := by
  rw [moment, pairMoment] at Euler
  omega

theorem parity (xs : List (ℤ × ℤ))
    (h : ∀ a ∈ xs, a.2 = 0 ∨ 2 ∣ a.1) : 2 ∣ moment xs := by
  induction xs with
  | nil => exact dvd_zero 2
  | cons x xs ih =>
    obtain ⟨s,w⟩ := x
    rw [moment]
    obtain ⟨b,hb⟩ := ih (fun a ha => h a (List.mem_cons_of_mem _ ha))
    rcases h (s,w) (by simp) with hw|hs
    · change w=0 at hw
      exact ⟨b, by rw [hw,hb]; ring⟩
    · change 2 ∣ s at hs
      obtain ⟨c,hc⟩ := hs
      exact ⟨c*w+b, by rw [hc,hb]; ring⟩

theorem endpoint (w even odd : ℤ) (det : w+even-odd=0)
    (top : 0 ≤ w) : even ≤ odd := by omega

theorem concentrated (w even : ℤ) (det : w+even=0)
    (top : 0 ≤ w) (len : 0 ≤ even) : w=0 ∧ even=0 := by omega

end Jones.NodalMoment

#print axioms Jones.NodalMoment.signedDegree
#print axioms Jones.NodalMoment.negativeTheta
#print axioms Jones.NodalMoment.stabilizedOrder
#print axioms Jones.NodalMoment.periodicDegree
#print axioms Jones.NodalMoment.pairMoment
#print axioms Jones.NodalMoment.weightedQuotient
#print axioms Jones.NodalMoment.derivativeFromDegree
#print axioms Jones.NodalMoment.parity
#print axioms Jones.NodalMoment.endpoint
#print axioms Jones.NodalMoment.concentrated
