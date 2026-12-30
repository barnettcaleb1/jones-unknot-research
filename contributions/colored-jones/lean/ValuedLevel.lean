import SpectralLevel

/-!
# Normalized spectral levels over an additively valued field

The intended cost is λ times the p-adic order. Zero coefficients are ignored,
even at λ = 0. Representatives are normalized to a fixed class, not an arbitrary
nonzero multiple. A primal cycle and a normalized dual cocycle certify its maximum
without a hypothesis about filtration of the differential. Tensor products use
the signed differential from SpectralLevel.
-/
namespace Jones.ValuedLevel
open Jones.SpectralLevel
variable {F I J : Type*} [Field F]

structure Cost (F : Type*) [Field F] where
  val : F → ℝ
  one : val 1 = 0
  mul : ∀ x y, x ≠ 0 → y ≠ 0 → val (x*y) = val x + val y
  add : ∀ x y, x ≠ 0 → y ≠ 0 → x+y ≠ 0 → min (val x) (val y) ≤ val (x+y)

variable (c : Cost F)

def Reach (w : I → ℝ) (r : ℝ) (x : I → F) : Prop :=
  ∀ i, x i ≠ 0 → r ≤ w i + c.val (x i)

theorem sum_bound (f : I → F) (s : Finset I) (r : ℝ)
    (h : ∀ i ∈ s, f i ≠ 0 → r ≤ c.val (f i)) :
    ∑ i ∈ s, f i ≠ 0 → r ≤ c.val (∑ i ∈ s, f i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
    rw [Finset.sum_insert hi]
    intro hn
    have hi' := h i (Finset.mem_insert_self i s)
    have hs := ih fun j hj => h j (Finset.mem_insert_of_mem hj)
    by_cases a : f i = 0
    · rw [a, zero_add] at hn ⊢
      exact hs hn
    by_cases b : ∑ j ∈ s, f j = 0
    · rw [b, add_zero]
      exact hi' a
    exact (le_min (hi' a) (hs b)).trans (c.add _ _ a b hn)

variable [Fintype I]

theorem matrix_bound (M : Matrix J I F) (w : I → ℝ) (v : J → ℝ)
    (h : ∀ j i, M j i ≠ 0 → w i ≤ v j + c.val (M j i))
    {x : I → F} {r : ℝ} (hx : Reach c w r x) :
    Reach c v r (M.mulVec x) := by
  intro j hn
  apply sub_le_iff_le_add'.mp
  refine sum_bound c (fun i => M j i * x i) Finset.univ _ ?_ hn
  intro i _ hi
  have ⟨hm,he⟩ := mul_ne_zero_iff.mp hi
  rw [c.mul _ _ hm he]
  linarith [h j i hm, hx i he]

/-- The coefficients of a linear functional, written as a row. -/
def row (f : I → F) : Module.Dual F (I → F) where
  toFun x := ∑ i, f i * x i
  map_add' := by intros; simp [mul_add, Finset.sum_add_distrib]
  map_smul' := by
    intro a x
    simp [Finset.mul_sum, mul_left_comm a]

structure Cert (d : Diff F I) (w : I → ℝ) (r : ℝ) (x f : I → F) : Prop where
  cycle : d x = 0
  reach : Reach c w r x
  normalize : row f x = 1
  cocycle : ∀ z, row f (d z) = 0
  bound : ∀ i, f i ≠ 0 → w i ≤ r + c.val (f i)

variable {c} {d : Diff F I} {e : Diff F J} {w : I → ℝ} {v : J → ℝ}
  {x f : I → F} {y g : J → F} {r s : ℝ}

theorem Cert.upper (h : Cert c d w r x f) (z : I → F)
    (hz : Reach c w s (x - d z)) : s ≤ r := by
  have hu : ∑ i, f i * (x - d z) i = 1 := by
    change row f (x - d z) = 1
    rw [map_sub, h.normalize, h.cocycle, sub_zero]
  have hsum : s - r ≤ c.val (∑ i, f i * (x - d z) i) := by
    refine sum_bound c _ _ _ ?_ (by rw [hu]; exact one_ne_zero)
    intro i _ hi
    have ⟨hf,hxi⟩ := mul_ne_zero_iff.mp hi
    rw [c.mul _ _ hf hxi]
    linarith [h.bound i hf, hz i hxi]
  rw [hu, c.one] at hsum
  exact sub_nonpos.mp hsum

theorem Cert.maximum (h : Cert c d w r x f) :
    IsGreatest {s | ∃ z, Reach c w s (x - d z)} r := by
  refine ⟨⟨0, by simpa using h.reach⟩, ?_⟩
  rintro s ⟨z,hz⟩
  exact h.upper z hz


/-- A filtration-preserving elimination of the boundaries. -/
structure Reduction (c : Cost F) (d : Diff F I) (w : I → ℝ) (P : Diff F I) : Prop where
  kill : ∀ z, P (d z) = 0
  homologous : ∀ z, ∃ b, P z = z - d b
  filtered : ∀ z r, Reach c w r z → Reach c w r (P z)

theorem pivot {x : I → F} (c : Cost F) (w : I → ℝ) (ne : x ≠ 0) :
    ∃ j, x j ≠ 0 ∧ Reach c w (w j + c.val (x j)) x := by
  classical
  have h : (Finset.univ.filter (fun i => x i ≠ 0)).Nonempty := by
    by_contra hn
    apply ne
    ext i
    by_contra hc
    exact hn ⟨i, Finset.mem_filter.mpr ⟨Finset.mem_univ i, hc⟩⟩
  obtain ⟨j,hj,hmin⟩ := Finset.exists_min_image _
    (fun i => w i + c.val (x i)) h
  exact ⟨j, (Finset.mem_filter.mp hj).2,
    fun i hi => hmin i (Finset.mem_filter.mpr ⟨Finset.mem_univ i,hi⟩)⟩

theorem Cost.div (c : Cost F) {a b : F} (ha : a ≠ 0) (hb : b ≠ 0) :
    c.val (a / b) = c.val a - c.val b := by
  have h := c.mul _ _ (div_ne_zero ha hb) hb
  rw [div_mul_cancel₀ _ hb] at h
  linarith

/-- The normalized functional reads the least-cost surviving coordinate. -/
theorem Reduction.certificate {P : Diff F I} (h : Reduction c d w P)
    (sq : ∀ z, d (d z) = 0) (cy : d x = 0) (ne : ∀ z, x ≠ d z) :
    ∃ r f, Cert c d w r (P x) f := by
  classical
  obtain ⟨b,hb⟩ := h.homologous x
  have hx : P x ≠ 0 := by rw [hb]; exact sub_ne_zero.mpr (ne b)
  obtain ⟨j,hj,hmin⟩ := pivot c w hx
  let f : I → F := fun i => P (Pi.single i 1) j / P x j
  have eval (z : I → F) : row f z = P z j / P x j := by
    have hz : z = ∑ i, z i • Pi.single i (1 : F) := by
      ext k
      simp [Finset.sum_apply, Pi.single_apply]
    conv => rhs; rw [hz]
    change (∑ i, f i * z i) = _
    simp only [f, map_sum, Finset.sum_apply, map_smul, Pi.smul_apply, smul_eq_mul,
      div_eq_mul_inv, Finset.sum_mul]
    apply Finset.sum_congr rfl
    intros
    ring
  refine ⟨_,f, ?_,hmin,?_,?_,?_⟩
  · rw [hb, map_sub, cy, sq, sub_zero]
  · have hp : P (P x) = P x := by rw [congrArg P hb, map_sub, h.kill, sub_zero]
    rw [eval, hp, div_self hj]
  · intro z
    rw [eval, h.kill]
    simp
  · intro i hi
    have he : Reach c w (w i) (Pi.single i 1) := by
      intro k hk
      by_cases hh : k = i
      · subst k
        simp [c.one]
      · simp [hh] at hk
    have hn : P (Pi.single i 1) j ≠ 0 := by
      intro hz
      exact hi (by simp [f, hz])
    dsimp [f]
    rw [c.div hn hj]
    linarith [h.filtered _ _ he j hn]


private theorem minus_cost (c : Cost F) : c.val (-1) = 0 := by
  have h := c.mul _ _ (neg_ne_zero.mpr one_ne_zero) (neg_ne_zero.mpr one_ne_zero)
  rw [neg_mul_neg, one_mul, c.one] at h
  linarith

omit [Fintype I] in
private theorem elim_bound (hx : Reach c w r x) {j : I} (hj : f j ≠ 0)
    (hm : Reach c w (w j + c.val (f j)) f) :
    Reach c w r (x - (x j / f j) • f) := by
  by_cases hz : x j = 0
  · simpa [hz] using hx
  intro i hi
  change x i - x j / f j * f i ≠ 0 at hi
  change r ≤ w i + c.val (x i - x j / f j * f i)
  by_cases hf : f i = 0
  · rw [hf,mul_zero,sub_zero] at hi ⊢
    exact hx i hi
  rw [sub_eq_add_neg, ← neg_one_mul (x j / f j * f i)] at hi ⊢
  have hd := div_ne_zero hz hj
  have hneg := mul_ne_zero (neg_ne_zero.mpr one_ne_zero) (mul_ne_zero hd hf)
  have hl : r ≤ w i + c.val (-1 * (x j / f j * f i)) := by
    rw [c.mul _ _ (neg_ne_zero.mpr one_ne_zero) (mul_ne_zero hd hf), minus_cost,
        c.mul _ _ hd hf, c.div hz hj]
    linarith [hx j hz, hm i hf]
  by_cases hx' : x i = 0
  · rwa [hx',zero_add]
  have le := c.add _ _ hx' hneg hi
  rcases le_total (c.val (x i)) (c.val (-1 * (x j / f j * f i))) with hh | hh
  · rw [min_eq_left hh] at le
    linarith [hx i hx']
  · rw [min_eq_right hh] at le
    linarith

/-- Clear one least-cost coordinate of each new boundary. -/
theorem reduction (c : Cost F) (d : Diff F I) (w : I → ℝ) :
    ∃ P, Reduction c d w P := by
  classical
  have step (s : Finset I) : ∃ P : Diff F I,
      (∀ i ∈ s, P (d (Pi.single i 1)) = 0) ∧
      (∀ z, ∃ b, P z = z - d b) ∧
      (∀ z r, Reach c w r z → Reach c w r (P z)) := by
    induction s using Finset.induction_on with
    | empty =>
      exact ⟨LinearMap.id, by simp,fun z => ⟨0,by simp⟩, fun _ _ h => h⟩
    | @insert i s _ ih =>
      obtain ⟨P,hp,hb,hf⟩ := ih
      let a : I → F := Pi.single i (1 : F)
      let y := P (d a)
      by_cases hy : y = 0
      · refine ⟨P, ?_, hb,hf⟩
        intro j hj
        rcases Finset.mem_insert.mp hj with rfl | hh
        · exact hy
        exact hp j hh
      obtain ⟨j,hj,hm⟩ := pivot c w hy
      let f : Module.Dual F (I → F) :=
        (y j)⁻¹ • (LinearMap.proj j).comp P
      let Q := P - f.smulRight y
      have eq (z : I → F) : Q z = P z - (P z j / y j) • y := by
        change P z - ((y j)⁻¹ * P z j) • y = _
        rw [div_eq_mul_inv,mul_comm]
      refine ⟨Q, ?_, ?_, fun z r h => by rw [eq]; exact elim_bound (hf z r h) hj hm⟩
      · intro k hk
        rw [eq]
        rcases Finset.mem_insert.mp hk with rfl | hh
        · change y - (y j / y j) • y = 0
          rw [div_self hj,one_smul,sub_self]
        rw [hp k hh]
        simp
      · intro z
        obtain ⟨u,hu⟩ := hb z
        obtain ⟨t,ht⟩ := hb (d a)
        have hd : y = d (a-t) := by rw [map_sub]; exact ht
        refine ⟨u + (P z j / y j) • (a-t), ?_⟩
        rw [eq,map_add,map_smul,← hd,hu,sub_add_eq_sub_sub]
  obtain ⟨P,hp,hb,hf⟩ := step Finset.univ
  refine ⟨P,?_,hb,hf⟩
  intro z
  have hz : z = ∑ i, z i • Pi.single i (1 : F) := by
    ext k
    simp [Finset.sum_apply, Pi.single_apply]
  rw [hz]
  simp only [map_sum,map_smul, fun i => hp i (Finset.mem_univ i), smul_zero,
    Finset.sum_const_zero]

theorem exists_certificate (c : Cost F) (w : I → ℝ)
    (sq : ∀ z, d (d z) = 0) (cy : d x = 0) (ne : ∀ z, x ≠ d z) :
    ∃ b r f, Cert c d w r (x - d b) f := by
  obtain ⟨P,h⟩ := reduction c d w
  obtain ⟨b,hb⟩ := h.homologous x
  refine ⟨b, ?_⟩
  rw [← hb]
  exact h.certificate sq cy ne

theorem normalized_maximum (c : Cost F) (w : I → ℝ)
    (sq : ∀ z, d (d z) = 0) (cy : d x = 0) (ne : ∀ z, x ≠ d z) :
    ∃ r, IsGreatest {s | ∃ z, Reach c w s (x - d z)} r := by
  obtain ⟨b,r,_,h⟩ := exists_certificate c w sq cy ne
  refine ⟨r, ⟨b,h.reach⟩, ?_⟩
  rintro s ⟨z,hz⟩
  apply h.upper (z-b)
  rw [map_sub, sub_sub_sub_cancel_right]
  exact hz

#print axioms normalized_maximum
#print axioms exists_certificate

variable [Fintype J]

theorem row_tensor (f : I → F) (g : J → F) (z : I × J → F) :
    row (tensor f g) z = pair (row f) (row g) z := by
  change (∑ ij : I × J, f ij.1 * g ij.2 * z ij) =
    ∑ i, f i * ∑ j, g j * z (i,j)
  simp only [Fintype.sum_prod_type, Finset.mul_sum, mul_assoc]

theorem Cert.product (hx : Cert c d w r x f) (hy : Cert c e v s y g)
    (sgn : I → F) : Cert c (total d e sgn) (fun ij => w ij.1 + v ij.2)
      (r+s) (tensor x y) (tensor f g) := by
  refine ⟨tensor_cycle hx.cycle hy.cycle sgn, ?_, ?_, ?_, ?_⟩
  · intro ⟨i,j⟩ hn
    have ⟨hi,hj⟩ := mul_ne_zero_iff.mp hn
    change r + s ≤ w i + v j + c.val (x i * y j)
    rw [c.mul _ _ hi hj]
    linarith [hx.reach i hi, hy.reach j hj]
  · rw [row_tensor]
    have eq : (fun i => row g (x i • y)) = x := by
      ext i
      simp [hy.normalize]
    change row f (fun i => row g (x i • y)) = 1
    rw [eq, hx.normalize]
  · intro z
    rw [row_tensor]
    exact pair_boundary hx.cocycle hy.cocycle sgn z
  · intro ⟨i,j⟩ hn
    have ⟨hi,hj⟩ := mul_ne_zero_iff.mp hn
    change w i + v j ≤ r + s + c.val (f i * g j)
    rw [c.mul _ _ hi hj]
    linarith [hx.bound i hi, hy.bound j hj]

theorem Cert.tensor_maximum (hx : Cert c d w r x f) (hy : Cert c e v s y g)
    (sgn : I → F) :
    IsGreatest {a | ∃ z, Reach c (fun ij : I × J => w ij.1 + v ij.2) a
      (tensor x y - total d e sgn z)} (r+s) :=
  (hx.product hy sgn).maximum

#print axioms Reduction.certificate
#print axioms matrix_bound
#print axioms Cert.maximum
#print axioms Cert.product
#print axioms Cert.tensor_maximum

end Jones.ValuedLevel
