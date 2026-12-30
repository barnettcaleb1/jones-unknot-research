import Mathlib.LinearAlgebra.Trace
import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.Tactic.Ring

/-!
# Trace transport through a short exact sequence

The arrows are genuinely injective/exact/surjective; an equivariant
splitting is not assumed. The final density statement makes the sign
of the second block explicit. Differential-geometric identifications
of traces with divergences remain outside this algebraic module.
-/
namespace Jones.TraceTransport

variable {K D A B X V : Type*} [Field K]
  [AddCommGroup D] [Module K D]
  [AddCommGroup A] [Module K A]
  [AddCommGroup B] [Module K B]
  [AddCommGroup X] [Module K X]
  [AddCommGroup V] [Module K V]

/-- A short exact sequence of vector spaces admits compatible splitting maps. -/
theorem split_short_exact (i : D →ₗ[K] V) (p : V →ₗ[K] X)
    (hi : Function.Injective i) (hp : Function.Surjective p)
    (hexact : LinearMap.range i = LinearMap.ker p) :
    ∃ (r : V →ₗ[K] D) (s : X →ₗ[K] V),
      r.comp i = LinearMap.id ∧ p.comp s = LinearMap.id ∧
        i.comp r + s.comp p = LinearMap.id := by
  obtain ⟨l, hl⟩ := i.exists_leftInverse_of_injective (LinearMap.ker_eq_bot.mpr hi)
  obtain ⟨s, hs⟩ := p.exists_rightInverse_of_surjective (LinearMap.range_eq_top.mpr hp)
  let r : V →ₗ[K] D := l.comp (LinearMap.id - s.comp p)
  have hl_apply : ∀ d, l (i d) = d := fun d => LinearMap.congr_fun hl d
  have hs_apply : ∀ x, p (s x) = x := fun x => LinearMap.congr_fun hs x
  have hpi : ∀ d, p (i d) = 0 := by
    intro d
    apply LinearMap.mem_ker.mp
    rw [← hexact]
    exact ⟨d, rfl⟩
  refine ⟨r, s, ?_, hs, ?_⟩
  · ext d
    change l (i d - s (p (i d))) = d
    rw [hpi, map_zero, sub_zero, hl_apply]
  · ext v
    change i (l (v - s (p v))) + s (p v) = v
    have hmem : v - s (p v) ∈ LinearMap.range i := by
      rw [hexact, LinearMap.mem_ker]
      simp only [map_sub, hs_apply, sub_self]
    obtain ⟨d, hd⟩ := hmem
    rw [← hd, hl_apply, hd, sub_add_cancel]

section Finite

variable [FiniteDimensional K D] [FiniteDimensional K V] [FiniteDimensional K X]

/-- Additivity of trace for an endomorphism of an actual short exact sequence. -/
theorem trace_short_exact (i : D →ₗ[K] V) (p : V →ₗ[K] X)
    (hi : Function.Injective i) (hp : Function.Surjective p)
    (hexact : LinearMap.range i = LinearMap.ker p)
    (d : D →ₗ[K] D) (t : V →ₗ[K] V) (x : X →ₗ[K] X)
    (hin : t.comp i = i.comp d) (hout : p.comp t = x.comp p) :
    LinearMap.trace K V t = LinearMap.trace K D d + LinearMap.trace K X x := by
  obtain ⟨r, s, hri, hps, hsplit⟩ := split_short_exact i p hi hp hexact
  have hd : (r.comp t).comp i = d := by
    rw [LinearMap.comp_assoc, hin, ← LinearMap.comp_assoc, hri, LinearMap.id_comp]
  have hx : (p.comp t).comp s = x := by
    rw [hout, LinearMap.comp_assoc, hps, LinearMap.comp_id]
  calc
    LinearMap.trace K V t =
        LinearMap.trace K V ((i.comp r + s.comp p).comp t) := by
      rw [hsplit, LinearMap.id_comp]
    _ = LinearMap.trace K V (i.comp (r.comp t)) +
        LinearMap.trace K V (s.comp (p.comp t)) := by
      rw [LinearMap.add_comp, map_add]
      simp only [LinearMap.comp_assoc]
    _ = LinearMap.trace K D ((r.comp t).comp i) +
        LinearMap.trace K X ((p.comp t).comp s) := by
      rw [LinearMap.trace_comp_comm' (r.comp t) i,
        LinearMap.trace_comp_comm' (p.comp t) s]
    _ = _ := by rw [hd, hx]

end Finite

section Blocks

variable [FiniteDimensional K D] [FiniteDimensional K A]
  [FiniteDimensional K B] [FiniteDimensional K X]

/-- The middle map is block diagonal on `A × B`; no split of the
short exact sequence is supplied as a hypothesis. -/
theorem trace_block_short_exact (i : D →ₗ[K] A × B) (p : A × B →ₗ[K] X)
    (hi : Function.Injective i) (hp : Function.Surjective p)
    (hexact : LinearMap.range i = LinearMap.ker p)
    (d : D →ₗ[K] D) (a : A →ₗ[K] A) (b : B →ₗ[K] B) (x : X →ₗ[K] X)
    (hin : (LinearMap.prodMap a b).comp i = i.comp d)
    (hout : p.comp (LinearMap.prodMap a b) = x.comp p) :
    LinearMap.trace K D d = LinearMap.trace K A a + LinearMap.trace K B b -
      LinearMap.trace K X x := by
  have h := trace_short_exact i p hi hp hexact d (LinearMap.prodMap a b) x hin hout
  rw [LinearMap.trace_prodMap'] at h
  exact (eq_sub_iff_add_eq).mpr h.symm

/-- Reversing the second block reverses its trace contribution. -/
theorem trace_signed_short_exact (i : D →ₗ[K] A × B) (p : A × B →ₗ[K] X)
    (hi : Function.Injective i) (hp : Function.Surjective p)
    (hexact : LinearMap.range i = LinearMap.ker p)
    (d : D →ₗ[K] D) (a : A →ₗ[K] A) (b : B →ₗ[K] B) (x : X →ₗ[K] X)
    (hin : (LinearMap.prodMap a (-b)).comp i = i.comp d)
    (hout : p.comp (LinearMap.prodMap a (-b)) = x.comp p) :
    LinearMap.trace K D d = LinearMap.trace K A a - LinearMap.trace K B b -
      LinearMap.trace K X x := by
  simpa only [map_neg, sub_eq_add_neg] using
    trace_block_short_exact i p hi hp hexact d a (-b) x hin hout

/-- Algebraic density consequence with the second block carrying the
opposite transport sign. The primes in the names denote supplied scalars,
not analytically formalized derivatives. -/
theorem transverse_density (i : D →ₗ[K] A × B) (p : A × B →ₗ[K] X)
    (hi : Function.Injective i) (hp : Function.Surjective p)
    (hexact : LinearMap.range i = LinearMap.ker p)
    (d : D →ₗ[K] D) (a : A →ₗ[K] A) (b : B →ₗ[K] B) (x : X →ₗ[K] X)
    (hin : (LinearMap.prodMap a (-b)).comp i = i.comp d)
    (hout : p.comp (LinearMap.prodMap a (-b)) = x.comp p)
    (a' b' f' : K) (hf : f' = a' + b')
    (ha : 2 * a' = -LinearMap.trace K A a)
    (hb : 2 * b' = LinearMap.trace K B b)
    (hx : LinearMap.trace K X x = 0) :
    -2 * f' = LinearMap.trace K D d := by
  rw [trace_signed_short_exact i p hi hp hexact d a b x hin hout, hx]
  calc
    -2 * f' = -(2 * a') - 2 * b' := by rw [hf]; ring
    _ = _ := by rw [ha, hb]; ring

end Blocks

#print axioms split_short_exact
#print axioms trace_short_exact
#print axioms trace_block_short_exact
#print axioms trace_signed_short_exact
#print axioms transverse_density

end Jones.TraceTransport
