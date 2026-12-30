import Mathlib.Tactic.Ring
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.Hom.Defs

/-!
# Observing a companion through twists
The geometric input is the colored annular expansion. The first lemma
protects the diagonal term against removal of identically zero subsums.
The remaining statements concern a three-term expansion on consecutive
twists. They do not assume that the three companion polynomials are distinct.
-/
namespace Jones.PrimeChannels
variable {R S : Type*} [CommRing R] [CommRing S]

theorem retain {ι : Type*} (d : ι) (e : R →+* S) [Nontrivial S]
    (terms : ι → R) (one : e (terms d) = 1)
    (zero : ∀ i, i ≠ d → e (terms i) = 0)
    (s : Finset ι) (h : ∑ i ∈ s, terms i = 0) : d ∉ s := by
  intro hd
  have hs := congrArg e h
  rw [map_sum, map_zero, Finset.sum_eq_single_of_mem d hd
    (fun i _ hi => zero i hi), one] at hs
  exact one_ne_zero hs

def observe (a b c x y : R) (i : ℕ) := a + b*x^i + c*y^i

def hankel (f : ℕ → R) :=
  f 0 * (f 2 * f 4 - f 3 * f 3) -
  f 1 * (f 1 * f 4 - f 2 * f 3) +
  f 2 * (f 1 * f 3 - f 2 * f 2)

theorem isolate (a b c x y : R) :
    observe a b c x y 2 - (x+y)*observe a b c x y 1 +
      x*y*observe a b c x y 0 = (1-x)*(1-y)*a := by
  unfold observe
  ring

set_option maxHeartbeats 800000 in
theorem factor (a b c x y : R) :
    hankel (observe a b c x y) =
    a*b*c*((1-x)*(1-y)*(x-y))^2 := by
  unfold hankel observe
  ring

theorem companion_power (a b c x y p q s : R) (r : ℕ) :
    hankel (observe (a*p^r) (b*q^r) (c*s^r) x y) =
    hankel (observe a b c x y) * (p*q*s)^r := by
  rw [factor, factor, mul_pow, mul_pow]
  ring

end Jones.PrimeChannels

#print axioms Jones.PrimeChannels.retain
#print axioms Jones.PrimeChannels.isolate
#print axioms Jones.PrimeChannels.factor
#print axioms Jones.PrimeChannels.companion_power
