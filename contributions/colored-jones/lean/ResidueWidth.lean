import Mathlib.Algebra.Group.Basic

/-! Rank and support deductions for the two comparisons.
    The spectral sequences and identification of their operators are paper inputs. -/
namespace Jones.ResidueWidth

theorem equalRanks (p q r u v w : ℕ)
    (x : p+r=u+w) (y : p+q=u+v) (z : q+r=v+w) :
    p=u ∧ q=v ∧ r=w := by omega

theorem short (p q r s : ℕ) (sp : s ≤ p) (sq : s ≤ q)
    (source target : ℤ) (src : source = s - (p:ℤ))
    (tgt : target = q - (s:ℤ)) (jump : target=source-2*(r:ℤ)) :
    r=0 ∧ p=s ∧ q=s := by omega

theorem single (a : ℤ) (res : a%3=1) (odd : a%2=0)
    (left : -7 ≤ a) (right : a+6 ≤ 7) : a= -2 := by omega

theorem double (a b : ℤ) (r : a%3=1) (s : b%3=2)
    (left : -7 ≤ a) (right : b+6 ≤ 7)
    (w : a+6 ≤ b+7) (w' : b+6 ≤ a+7) :
    b=a+1 ∧ (a= -5 ∨ a= -2) := by omega

theorem moment (p q j : ℤ) (large : p=q+1 ∨ q=p+1)
    (lower : p=q+1 → 0=q+j) (upper : q=p+1 → 1= -p+j) :
    (p=q+1 ∧ j= -q) ∨ (q=p+1 ∧ j=q) := by omega

theorem shiftZero (f : ℤ → ℕ) (finite : ∃ b, ∀ j < b, f j=0)
    (shift : ∀ j, f (j-1)=f (j-2)) (x : ℤ) : f x=0 := by
  obtain ⟨b, hb⟩ := finite
  have h : ∀ n : ℕ, f x = f (x-(n:ℤ)) := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [ih]
      have ht := shift (x-n+1)
      rw [show x-(n:ℤ)+1-1=x-n by omega,
          show x-(n:ℤ)+1-2=x-((n+1:ℕ):ℤ) by omega] at ht
      exact ht
  rw [h (x-b+1).toNat]
  exact hb _ (by omega)

theorem orderFour (a : ℤ) (lo : -2 ≤ a) (hi : a ≤ 5)
    (ne : a ≠ -2) (r : (a+2)%4=0) : a=2 := by omega

theorem noGap (m t : ℤ) (s : ℕ) (next : m+3 ≤ t) :
    m+2 < t+(s:ℤ) := by omega

theorem pairRequired (g : ℤ → ℕ) (m : ℤ)
    (left : g (m-1)+g m=0) (right : g (m+1)+g (m+2)=0) :
    g m+g (m+1)=0 := by omega

theorem lastColumn (q m : ℤ) (pos : 0<q) (row : m= -q ∨ m=1) : 5-m ≠ 0 := by omega

end Jones.ResidueWidth

#print axioms Jones.ResidueWidth.equalRanks
#print axioms Jones.ResidueWidth.short
#print axioms Jones.ResidueWidth.single
#print axioms Jones.ResidueWidth.double
#print axioms Jones.ResidueWidth.moment
#print axioms Jones.ResidueWidth.shiftZero
#print axioms Jones.ResidueWidth.orderFour
#print axioms Jones.ResidueWidth.noGap
#print axioms Jones.ResidueWidth.pairRequired
#print axioms Jones.ResidueWidth.lastColumn
