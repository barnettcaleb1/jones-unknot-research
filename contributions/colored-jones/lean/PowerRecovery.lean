import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# One weighted relation recovers each channel

K is the constant field inside the function field L. We isolate the
geometric bounds needed on minimal relations and the independence of
the closure weights. The curve and the tangle are inputs to the proof.
-/
namespace Jones.PowerRecovery

/-- H is projective height. G is the degree of the canonical divisor.
Loss bounds r(r-2), D is the order of the Wronskian differential,
B bounds the pole cost per sheet, N counts possible ratios. -/
theorem height_bound {q H d G D B N loss : ℤ}
    (hp : 0 < H) (nn : 0 ≤ D) (bn : 0 ≤ B)
    (sheets : d ≤ N*H) (ram : G ≤ 2*N*(N-1)*H)
    (wr : (q-loss)*H - B*d ≤ D*G) :
    q ≤ loss + 2*D*N*(N-1) + B*N := by
  by_contra! bad
  linarith only [mul_le_mul_of_nonneg_left ram nn,
    mul_le_mul_of_nonneg_left sheets bn, wr, mul_lt_mul_of_pos_right bad hp]

variable {K L ι : Type*} [Field K] [Field L]
variable (σ : K →+* L)

def eval (s : Finset ι) (x : ι → L) (c : ι → K) : L :=
  ∑ i ∈ s, σ (c i) * x i

def Minimal (s : Finset ι) (x : ι → L) : Prop :=
  ∀ b : ι → K, eval σ s x b = 0 → (∃ i ∈ s, b i ≠ 0) → ∀ j ∈ s, b j ≠ 0

private theorem elim_eq (s : Finset ι) (x : ι → L) (b c : ι → K) (i : ι) :
    eval σ s x (fun j => b i * c j - c i * b j) =
      σ (b i) * eval σ s x c - σ (c i) * eval σ s x b := by
  simp only [eval, map_sub, map_mul, sub_mul, mul_assoc, Finset.sum_sub_distrib,
    Finset.mul_sum]

/-- If a test passes on every circuit then it passes on every relation. -/
theorem of_minimal (inj : Function.Injective σ) (S : Finset ι) (x y : ι → L)
    (test : ∀ s ⊆ S, Minimal σ s x →
      ∀ c, eval σ s x c = 0 → eval σ s y c = 0)
    (c : ι → K) (eq : eval σ S x c = 0) : eval σ S y c = 0 := by
  classical
  induction S using Finset.strongInductionOn generalizing c with
  | _ s ih =>
    by_cases h : Minimal σ s x
    · exact test s (by exact fun _ a => a) h c eq
    unfold Minimal at h
    push Not at h
    obtain ⟨b,hb,⟨i,hi,bi⟩,j,hj,bj⟩ := h
    have drop (u : ι → K) (a : ι) (ha : a ∈ s) (ua : u a = 0)
        (hu : eval σ s x u = 0) : eval σ s y u = 0 := by
      have e (z : ι → L) : eval σ s z u = eval σ (s.erase a) z u := by
        unfold eval
        rw [← Finset.sum_erase_add _ _ ha, ua, map_zero, zero_mul, add_zero]
      rw [e] at hu ⊢
      exact ih _ (Finset.erase_ssubset ha)
        (fun t ht => test t (ht.trans (Finset.erase_subset a s))) u hu
    have h₁ := drop b j hj bj hb
    have h₂ := drop (fun k => b i * c k - c i * b k) i hi (by ring)
      (by rw [elim_eq, hb, eq, mul_zero, mul_zero, sub_zero])
    rw [elim_eq, h₁, mul_zero, sub_zero] at h₂
    exact (mul_eq_zero.mp h₂).resolve_left (fun hz => bi (inj (hz.trans (map_zero σ).symm)))

/-- The geometric alternative for a minimal dependence with two
nonproportional bases. All values are integers, including the possibly
negative canonical degree. -/
def Bounds (q loss D B N : ℤ) : Prop :=
  ∃ H d G : ℤ, 0 < H ∧ d ≤ N*H ∧ G ≤ 2*N*(N-1)*H ∧
    (q-loss)*H - B*d ≤ D*G

/-- The weights w can be replaced by v if all constant-linear relations
on the w's are respected by v, and unequal projective bases in a
circuit would supply the displayed curve inequalities. Apply with v
the indicator of a single through number to read off its power trace. -/
theorem recover (inj : Function.Injective σ)
    (S : Finset ι) (w v f : ι → L) (q : ℕ) (loss D B N : ℤ)
    (nn : 0 ≤ D) (bn : 0 ≤ B)
    (large : loss + 2*D*N*(N-1) + B*N < ↑q)
    (weights : ∀ s ⊆ S, ∀ c, eval σ s w c = 0 → eval σ s v c = 0)
    (curve : ∀ s ⊆ S, Minimal σ s (fun i => w i * f i ^ q) →
      ∀ c, eval σ s (fun i => w i * f i ^ q) c = 0 → (∃ i ∈ s, c i ≠ 0) →
      (∃ (a : L) (z : ι → K), a ≠ 0 ∧ ∀ i ∈ s, f i = σ (z i) * a) ∨
        Bounds q loss D B N)
    (c : ι → K) (eq : eval σ S (fun i => w i * f i ^ q) c = 0) :
    eval σ S (fun i => v i * f i ^ q) c = 0 := by
  refine of_minimal σ inj S _ _ ?_ c eq
  intro s sub h b hb
  by_cases live : ∃ i ∈ s, b i ≠ 0
  · rcases curve s sub h b hb live with ⟨a,z,ha,hz⟩ | ⟨H,d,G,hp,hd,hg,hw⟩
    · have factor (y : ι → L) :
          eval σ s (fun i => y i * f i ^ q) b =
            eval σ s y (fun i => b i * z i ^ q) * a^q := by
        unfold eval
        rw [Finset.sum_mul]
        refine Finset.sum_congr rfl ?_
        intro i hi
        change σ (b i) * (y i * f i ^ q) = σ (b i * z i ^ q) * y i * a ^ q
        rw [hz i hi, mul_pow, map_mul, map_pow]
        ring
      rw [factor] at hb ⊢
      rw [weights s sub _ ((mul_eq_zero.mp hb).resolve_right (pow_ne_zero q ha)), zero_mul]
    · exact False.elim ((not_le.mpr large) (height_bound hp nn bn hd hg hw))
  · push Not at live
    exact Finset.sum_eq_zero (fun i hi => by rw [live i hi, map_zero, zero_mul])

#print axioms height_bound
#print axioms of_minimal
#print axioms recover
end Jones.PowerRecovery
