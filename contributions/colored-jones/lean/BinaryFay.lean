import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Tactic.Ring

/-! Chord identities over binary coefficient rings without
any reducedness assumption. -/
namespace Jones.BinaryFay

section Chord
variable {R : Type*} [CommRing R] [CharP R 2]

private theorem twice (x : R) : x+x=0 := by
  have hz : (2:R) = 0 := by simpa using (CharP.cast_eq_zero R 2)
  rw [←two_mul, hz, zero_mul]

theorem cubic (u c : R) : u^3+c^2*u=(u+c)^2*u := by
  have h : (u+c)^2=u^2+c^2 := map_add (frobenius R 2) u c
  rw [h]
  ring

omit [CharP R 2] in
theorem line (a b c z k : R) (h : a*b+b*c+c*a=k) :
    (z+a)*(z+b)*(z+c) = z^3+(a+b+c)*z^2+k*z+a*b*c := by
  rw [← h]
  ring

theorem chord (a b c k : R) (h : a*b+b*c+c*a=k) :
    (a+b)*c = a*b+k := by
  rw [← h, ←add_assoc, ←add_assoc, twice, zero_add]
  ring

theorem parameter (a b c k : R) (h : a*b+b*c+c*a=k) :
    c*((a^2+k)*(b^2+k)) = (a*(b^2+k)+b*(a^2+k))*(c^2+k) := by
  have ha : a^2+k=(a+b)*(a+c) := by rw [←h]; ring
  have hb : b^2+k=(a+b)*(b+c) := by rw [←h]; ring
  have hc : c^2+k=(a+c)*(b+c) := by rw [←h]; ring
  rw [ha, hb, hc]
  have he : a*(b+c)+b*(a+c)=c*(a+b) := by
    calc
      _ = (a*b+a*b)+c*(a+b) := by ring
      _ = _ := by rw [twice, zero_add]
  calc
    _ = (a+b)^2*(a+c)*(b+c)*c := by ring
    _ = (a+b)*(c*(a+b))*((a+c)*(b+c)) := by ring
    _ = _ := by rw [←he]; ring

theorem inverseSeries (w u v k : R) (hu : w*u=u^2+k)
    (hv : w*v=v^2+k) : (w+u+v)*(u+v)=0 := by
  calc
    _ = (w*u+u^2)+(w*v+v^2)+(u*v+u*v) := by ring
    _ = (u^2+u^2)+(v^2+v^2)+(k+k)+(u*v+u*v) := by rw [hu, hv]; ring
    _ = 0 := by simp only [twice]

end Chord

section Transport
variable {R : Type*} [Monoid R]

theorem compare (d d' e' t w z r : R)
    (frame : d*t=t*d') (shift : d'*w=w*e')
    (const : e'*z=z*r) : d*(t*w*z)=t*w*z*r := by
  rw [← mul_assoc, ← mul_assoc, frame, mul_assoc t, shift, ← mul_assoc,
    mul_assoc _ e', const, ← mul_assoc]

end Transport
end Jones.BinaryFay

#print axioms Jones.BinaryFay.cubic
#print axioms Jones.BinaryFay.line
#print axioms Jones.BinaryFay.chord
#print axioms Jones.BinaryFay.parameter
#print axioms Jones.BinaryFay.inverseSeries
#print axioms Jones.BinaryFay.compare
