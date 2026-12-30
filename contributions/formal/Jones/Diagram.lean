import Mathlib.Algebra.Group.Defs
import Mathlib.Tactic.Abel

/-! Fox colourings of unoriented Morse diagrams. Rows are read from left to right.
The predicate also remembers nonzero colours hidden in the interior of a composite. -/
namespace Shadow

inductive Diagram where
  | wire
  | cup
  | cap
  | cross (positive : Bool)
  | seq (d e : Diagram)
  | par (d e : Diagram)
  deriving Repr, DecidableEq

open Diagram
variable {A : Type} [AddCommGroup A]

def Paint : Diagram → List A → List A → Prop → Prop
  | wire, i, o, nz => ∃ x, i = [x] ∧ o = [x] ∧ (nz ↔ x ≠ 0)
  | cup, i, o, nz => ∃ x, i = [] ∧ o = [x,x] ∧ (nz ↔ x ≠ 0)
  | cap, i, o, nz => ∃ x, i = [x,x] ∧ o = [] ∧ (nz ↔ x ≠ 0)
  | cross b, i, o, nz => ∃ x y, i = [x,y] ∧
      o = (if b then [x+x-y,x] else [y,y+y-x]) ∧ (nz ↔ x ≠ 0 ∨ y ≠ 0)
  | seq d e, i, o, nz => ∃ (m : List A) (p q : Prop),
      Paint d i m p ∧ Paint e m o q ∧ (nz ↔ p ∨ q)
  | par d e, i, o, nz => ∃ (i₁ i₂ o₁ o₂ : List A) (p q : Prop),
      Paint d i₁ o₁ p ∧ Paint e i₂ o₂ q ∧ i = i₁ ++ i₂ ∧ o = o₁ ++ o₂ ∧ (nz ↔ p ∨ q)

/-- Boundary sizes. In the raw syntax even a mismatched composite has
exterior end counts. -/
def Diagram.ins : Diagram → Nat
  | wire => 1
  | cup => 0
  | cap | cross _ => 2
  | seq d _ => d.ins
  | par d e => d.ins + e.ins

def Diagram.outs : Diagram → Nat
  | wire => 1
  | cap => 0
  | cup | cross _ => 2
  | seq _ e => e.outs
  | par d e => d.outs + e.outs

def Diagram.wf : Diagram → Prop
  | seq d e => d.wf ∧ e.wf ∧ d.outs = e.ins
  | par d e => d.wf ∧ e.wf
  | _ => True

/-- A nonempty forest of straight wires, parenthesized arbitrarily. -/
inductive IdentityRow : Diagram → Prop where
  | wire : IdentityRow .wire
  | par {d e} : IdentityRow d → IdentityRow e → IdentityRow (d.par e)

theorem Paint.lengths {d : Diagram} {i o : List A} {nz : Prop} (h : Paint d i o nz) :
    i.length = d.ins ∧ o.length = d.outs := by
  induction d generalizing i o nz with
  | wire => obtain ⟨x,rfl,rfl,_⟩ := h; exact ⟨rfl,rfl⟩
  | cup => obtain ⟨x,rfl,rfl,_⟩ := h; exact ⟨rfl,rfl⟩
  | cap => obtain ⟨x,rfl,rfl,_⟩ := h; exact ⟨rfl,rfl⟩
  | cross b =>
    obtain ⟨x,y,rfl,rfl,_⟩ := h
    cases b <;> exact ⟨rfl,rfl⟩
  | seq d e ih ik =>
    obtain ⟨m,p,q,h,k,_⟩ := h
    exact ⟨(ih h).1,(ik k).2⟩
  | par d e ih ik =>
    obtain ⟨_,_,_,_,p,q,h,k,rfl,rfl,_⟩ := h
    exact ⟨List.length_append.trans (congrArg₂ Nat.add (ih h).1 (ik k).1),
      List.length_append.trans (congrArg₂ Nat.add (ih h).2 (ik k).2)⟩

theorem Paint.zero_ports {d : Diagram} {i o : List A} {nz : Prop} (h : Paint d i o nz)
    (v : ¬nz) : (∀ x ∈ i, x = 0) ∧ (∀ x ∈ o, x = 0) := by
  induction d generalizing i o nz with
  | wire =>
    obtain ⟨x,rfl,rfl,hx⟩ := h
    have : x = 0 := Classical.byContradiction fun he => v (hx.mpr he)
    simp [this]
  | cup =>
    obtain ⟨x,rfl,rfl,hx⟩ := h
    have : x = 0 := Classical.byContradiction fun he => v (hx.mpr he)
    simp [this]
  | cap =>
    obtain ⟨x,rfl,rfl,hx⟩ := h
    have : x = 0 := Classical.byContradiction fun he => v (hx.mpr he)
    simp [this]
  | cross b =>
    obtain ⟨x,y,rfl,rfl,hx⟩ := h
    have x0 : x = 0 := Classical.byContradiction fun he => v (hx.mpr (.inl he))
    have y0 : y = 0 := Classical.byContradiction fun he => v (hx.mpr (.inr he))
    cases b <;> simp [x0,y0]
  | seq d e ih ik =>
    obtain ⟨m,p,q,h,k,hz⟩ := h
    exact ⟨(ih h (fun he => v (hz.mpr (.inl he)))).1,
      (ik k (fun he => v (hz.mpr (.inr he)))).2⟩
  | par d e ih ik =>
    obtain ⟨_,_,_,_,p,q,h,k,rfl,rfl,hz⟩ := h
    have h₁ := ih h (fun he => v (hz.mpr (.inl he)))
    have h₂ := ik k (fun he => v (hz.mpr (.inr he)))
    refine ⟨fun x hx => ?_,fun x hx => ?_⟩
    · exact (List.mem_append.mp hx).elim (h₁.1 x) (h₂.1 x)
    · exact (List.mem_append.mp hx).elim (h₁.2 x) (h₂.2 x)

theorem IdentityRow.same {d : Diagram} (hd : IdentityRow d) {i o : List A} {nz : Prop}
    (h : Paint d i o nz) : i = o ∧ (nz → ∃ x ∈ i, x ≠ 0) := by
  induction hd generalizing i o nz with
  | wire =>
    obtain ⟨x,rfl,rfl,hx⟩ := h
    exact ⟨rfl,fun v => ⟨x,by simp,hx.mp v⟩⟩
  | par _ _ ih ik =>
    obtain ⟨_,_,_,_,_,_,u,v,rfl,rfl,hz⟩ := h
    refine ⟨congrArg₂ List.append (ih u).1 (ik v).1, fun w => ?_⟩
    rcases hz.mp w with hp|hq
    · obtain ⟨x,hx,he⟩ := (ih u).2 hp
      exact ⟨x,List.mem_append.mpr (.inl hx),he⟩
    · obtain ⟨x,hx,he⟩ := (ik v).2 hq
      exact ⟨x,List.mem_append.mpr (.inr hx),he⟩

theorem IdentityRow.exists_paint {d : Diagram} (hd : IdentityRow d)
    (i : List A) (hi : i.length = d.ins) : ∃ p, Paint d i i p := by
  induction hd generalizing i with
  | wire =>
    obtain ⟨x,rfl⟩ := List.length_eq_one_iff.mp hi
    exact ⟨x ≠ 0, x, rfl, rfl, Iff.rfl⟩
  | @par d e _ _ ih ik =>
    change i.length = d.ins + e.ins at hi
    have hle : d.ins ≤ i.length := hi ▸ Nat.le_add_right _ _
    obtain ⟨p,hp⟩ := ih (i.take d.ins) (by simp [Nat.min_eq_left hle])
    obtain ⟨q,hq⟩ := ik (i.drop d.ins) (by simp [hi])
    exact ⟨p ∨ q,_,_,_,_,p,q,hp,hq,(List.take_append_drop ..).symm,
      (List.take_append_drop ..).symm,Iff.rfl⟩

theorem Paint.wf {d : Diagram} {i o : List A} {nz : Prop} (h : Paint d i o nz) : d.wf := by
  induction d generalizing i o nz with
  | wire | cup | cap | cross => trivial
  | seq d e ih ik =>
    obtain ⟨m,p,q,h,k,_⟩ := h
    exact ⟨ih h,ik k,h.lengths.2.symm.trans k.lengths.1⟩
  | par d e ih ik =>
    obtain ⟨_,_,_,_,_,_,u,v,_,_,_⟩ := h
    exact ⟨ih u,ik v⟩

theorem Diagram.zero_paint {d : Diagram} (h : d.wf) :
    Paint d (List.replicate d.ins (0 : A)) (List.replicate d.outs 0) False := by
  induction d with
  | wire => exact ⟨0,rfl,rfl,by simp⟩
  | cup => exact ⟨0,rfl,rfl,by simp⟩
  | cap => exact ⟨0,rfl,rfl,by simp⟩
  | cross b => exact ⟨0,0,rfl,by cases b <;> simp [Diagram.outs],by simp⟩
  | seq d e ih ik =>
    obtain ⟨hd,he,hm⟩ := h
    refine ⟨_,False,False,ih hd,?_,by simp⟩
    rw [hm]
    exact ik he
  | par d e ih ik =>
    obtain ⟨hd,he⟩ := h
    exact ⟨_,_,_,_,False,False,ih hd,ik he,List.replicate_append_replicate.symm,List.replicate_append_replicate.symm,by simp⟩

/-- Presented diagram moves. Vertical composition runs from input to output. -/
inductive Equiv : Diagram → Diagram → Prop where
  | refl (d) : Equiv d d
  | symm {d e} : Equiv d e → Equiv e d
  | trans {d e f} : Equiv d e → Equiv e f → Equiv d f
  | seq {d e f g} : Equiv d e → Equiv f g → Equiv (d.seq f) (e.seq g)
  | par {d e f g} : Equiv d e → Equiv f g → Equiv (d.par f) (e.par g)
  | seq_assoc (d e f : Diagram) : Equiv ((d.seq e).seq f) (d.seq (e.seq f))
  | par_assoc (d e f : Diagram) : Equiv ((d.par e).par f) (d.par (e.par f))
  | trivLeft (b) : Equiv ((wire.par wire).seq (cross b)) (cross b)
  | trivRight (b) : Equiv ((cross b).seq (wire.par wire)) (cross b)
  | trivCap : Equiv ((wire.par (wire.par wire)).seq (wire.par cap)) (wire.par cap)
  | trivWire : Equiv (wire.seq wire) wire
  | snake : Equiv ((wire.par cup).seq (cap.par wire)) wire
  | snake' : Equiv ((cup.par wire).seq (wire.par cap)) wire
  | r1cup (b) : Equiv (cup.seq (cross b)) cup
  | r1cap (b) : Equiv ((cross b).seq cap) cap
  | r1clasp (b) : Equiv ((wire.par cup).seq (((cross b).par wire).seq (wire.par cap))) wire
  | r1clasp' (b) : Equiv ((cup.par wire).seq ((wire.par (cross b)).seq (cap.par wire))) wire
  | r2 (b) : Equiv ((cross b).seq (cross (!b))) (wire.par wire)
  | r3 (b) :
      Equiv (((cross b).par wire).seq ((wire.par (cross b)).seq ((cross b).par wire)))
        ((wire.par (cross b)).seq (((cross b).par wire).seq (wire.par (cross b))))
  | slideCup (b) :
      Equiv ((cup.par wire).seq (wire.par (cross b)))
        ((wire.par cup).seq ((cross (!b)).par wire))
  | slideCap (b) :
      Equiv ((wire.par (cross b)).seq (cap.par wire))
        (((cross (!b)).par wire).seq (wire.par cap))
  | left_unit {u d : Diagram} (hu : IdentityRow u) (h : u.ins = d.ins) : Equiv (u.seq d) d
  | right_unit {u d : Diagram} (hu : IdentityRow u) (h : u.ins = d.outs) : Equiv (d.seq u) d
  | interchange {d e f g : Diagram} (h : d.outs = f.ins) (k : e.outs = g.ins) :
      Equiv ((d.par e).seq (f.par g)) ((d.seq f).par (e.seq g))

variable {d e f g u : Diagram}

private theorem left_unit_paint (hu : IdentityRow u) (h : u.ins = d.ins)
    (i o : List A) (z : Prop) : Paint (u.seq d) i o z ↔ Paint d i o z := by
  constructor
  · rintro ⟨m,p,q,hp,hq,hz⟩
    obtain ⟨rfl,k⟩ := hu.same hp
    have hpq : p → q := by
      intro v
      obtain ⟨x,hx,ne⟩ := k v
      exact Classical.byContradiction fun hn => ne ((hq.zero_ports hn).1 x hx)
    have eq : z = q := propext (hz.trans ⟨fun v => v.elim hpq id, .inr⟩)
    exact eq.symm ▸ hq
  · intro hz
    obtain ⟨p,hp⟩ := hu.exists_paint i (hz.lengths.1.trans h.symm)
    refine ⟨i,p,z,hp,hz,⟨.inr,fun v => v.elim ?_ id⟩⟩
    intro v
    obtain ⟨x,hx,ne⟩ := (hu.same hp).2 v
    exact Classical.byContradiction fun hn => ne ((hz.zero_ports hn).1 x hx)

private theorem right_unit_paint (hu : IdentityRow u) (h : u.ins = d.outs)
    (i o : List A) (z : Prop) : Paint (d.seq u) i o z ↔ Paint d i o z := by
  constructor
  · rintro ⟨m,p,q,hp,hq,hz⟩
    obtain ⟨rfl,k⟩ := hu.same hq
    have hqp : q → p := by
      intro v
      obtain ⟨x,hx,ne⟩ := k v
      exact Classical.byContradiction fun hn => ne ((hp.zero_ports hn).2 x hx)
    have eq : z = p := propext (hz.trans ⟨fun v => v.elim id hqp, .inl⟩)
    exact eq.symm ▸ hp
  · intro hz
    obtain ⟨p,hp⟩ := hu.exists_paint o (hz.lengths.2.trans h.symm)
    refine ⟨o,z,p,hz,hp,⟨.inl,fun v => v.elim id ?_⟩⟩
    intro v
    obtain ⟨x,hx,ne⟩ := (hu.same hp).2 v
    exact Classical.byContradiction fun hn => ne ((hz.zero_ports hn).2 x hx)

private theorem interchange_paint (h : d.outs = f.ins) (i o : List A) (z : Prop) :
    Paint ((d.par e).seq (f.par g)) i o z ↔ Paint ((d.seq f).par (e.seq g)) i o z := by
  simp only [Paint]
  constructor
  · rintro ⟨m,p,q,⟨a,b,l,r,u,v,hd,he,rfl,rfl,hp⟩,⟨c,t,w,y,s,k,hf,hg,hmid,rfl,hq⟩,hz⟩
    have len : l.length = c.length := hd.lengths.2.trans (h.trans hf.lengths.1.symm)
    obtain ⟨rfl,rfl⟩ := List.append_inj hmid len
    exact ⟨a,b,w,y,u ∨ s,v ∨ k,⟨l,u,s,hd,hf,Iff.rfl⟩,⟨r,v,k,he,hg,Iff.rfl⟩,
      rfl,rfl,by rw [hz,hp,hq]; simp [or_left_comm,or_comm]⟩
  · rintro ⟨a,b,w,y,p,q,⟨l,u,s,hd,hf,hp⟩,⟨r,v,k,he,hg,hq⟩,rfl,rfl,hz⟩
    exact ⟨l++r,u ∨ v,s ∨ k,⟨a,b,l,r,u,v,hd,he,rfl,rfl,Iff.rfl⟩,
      ⟨l,r,w,y,s,k,hf,hg,rfl,rfl,Iff.rfl⟩,by rw [hz,hp,hq]; simp [or_left_comm,or_comm]⟩


private theorem seq_iff
    (he : ∀ i o : List A, ∀ z, Paint d i o z ↔ Paint e i o z)
    (hf : ∀ i o : List A, ∀ z, Paint f i o z ↔ Paint g i o z)
    (i o : List A) (z : Prop) : Paint (d.seq f) i o z ↔ Paint (e.seq g) i o z := by
  simp only [Paint, he, hf]

private theorem par_iff
    (he : ∀ i o : List A, ∀ z, Paint d i o z ↔ Paint e i o z)
    (hf : ∀ i o : List A, ∀ z, Paint f i o z ↔ Paint g i o z)
    (i o : List A) (z : Prop) : Paint (d.par f) i o z ↔ Paint (e.par g) i o z := by
  simp only [Paint, he, hf]

private theorem seq_assoc_iff (i o : List A) (z : Prop) :
    Paint ((d.seq e).seq f) i o z ↔ Paint (d.seq (e.seq f)) i o z := by
  simp only [Paint]
  constructor
  · rintro ⟨n, u, r, ⟨m,p,q,hd,he,hu⟩, hf, hz⟩
    exact ⟨m,p,q ∨ r,hd,⟨n,q,r,he,hf,Iff.rfl⟩,by rw [hz, hu, or_assoc]⟩
  · rintro ⟨m,p,u,hd,⟨n,q,r,he,hf,hu⟩,hz⟩
    exact ⟨n,p ∨ q,r,⟨m,p,q,hd,he,Iff.rfl⟩,hf,by rw [hz, hu, or_assoc]⟩

private theorem par_assoc_iff (i o : List A) (z : Prop) :
    Paint ((d.par e).par f) i o z ↔ Paint (d.par (e.par f)) i o z := by
  simp only [Paint]
  constructor
  · rintro ⟨_,c,_,w,u,r,⟨a,b,v,t,p,q,hd,he,rfl,rfl,hu⟩,hf,rfl,rfl,hz⟩
    exact ⟨a,b++c,v,t++w,p,q ∨ r,hd,⟨b,c,t,w,q,r,he,hf,rfl,rfl,Iff.rfl⟩,
      List.append_assoc ..,List.append_assoc ..,by rw [hz,hu,or_assoc]⟩
  · rintro ⟨a,_,v,_,p,u,hd,⟨b,c,t,w,q,r,he,hf,rfl,rfl,hu⟩,rfl,rfl,hz⟩
    exact ⟨a++b,c,v++t,w,p ∨ q,r,⟨a,b,v,t,p,q,hd,he,rfl,rfl,Iff.rfl⟩,hf,
      (List.append_assoc ..).symm,(List.append_assoc ..).symm,by rw [hz,hu,or_assoc]⟩


private theorem triple (x y z : A) :
    x+x-y+(x+x-y)-(x+x-z) = x+x-(y+y-z) := by abel

private theorem nz_cross (x y : A) :
    ((¬ x = 0 ∨ ¬ y = 0) ∨ ¬ x+x-y = 0 ∨ ¬ x = 0) = (¬ x = 0 ∨ ¬ y = 0) := by
  by_cases h : x = 0 <;> simp [h]

private theorem nz_cross' (x y : A) :
    ((¬ x = 0 ∨ ¬ y = 0) ∨ ¬ y = 0 ∨ ¬ y+y-x = 0) = (¬ x = 0 ∨ ¬ y = 0) := by
  by_cases h : y = 0 <;> simp [h]


private theorem r1eq (x y : A) : (x+x-y = x) ↔ x = y := by
  rw [sub_eq_iff_eq_add, add_right_inj]

private theorem r1eq' (x y : A) : (x = x+x-y) ↔ y = x := by
  rw [eq_sub_iff_add_eq, add_right_inj]

private theorem nz_swap (x y : A) :
    (¬ x = 0 ∨ ¬ y = 0) = (¬ y = 0 ∨ ¬ y+y-x = 0) := by
  by_cases h : y = 0 <;> simp [h]


private theorem snake_paint (i o : List A) (z : Prop) :
    Paint ((wire.par cup).seq (cap.par wire)) i o z ↔ Paint wire i o z := by
  simp [Paint, iff_iff_eq, -eq_iff_iff]

private theorem snake'_paint (i o : List A) (z : Prop) :
    Paint ((cup.par wire).seq (wire.par cap)) i o z ↔ Paint wire i o z := by
  simp [Paint, iff_iff_eq, -eq_iff_iff]

private theorem r1cup_paint (i o : List A) (z : Prop) (b : Bool) :
    Paint (cup.seq (cross b)) i o z ↔ Paint cup i o z := by
  cases b <;> simp [Paint, iff_iff_eq, -eq_iff_iff]

private theorem r1cap_paint (i o : List A) (z : Prop) (b : Bool) :
    Paint ((cross b).seq cap) i o z ↔ Paint cap i o z := by
  cases b <;> simp [Paint, iff_iff_eq, -eq_iff_iff, r1eq', r1eq]

private theorem r1clasp_paint (i o : List A) (z : Prop) (b : Bool) :
    Paint ((wire.par cup).seq (((cross b).par wire).seq (wire.par cap))) i o z ↔ Paint wire i o z := by
  cases b <;> simp [Paint, iff_iff_eq, -eq_iff_iff, r1eq']

private theorem r1clasp'_paint (i o : List A) (z : Prop) (b : Bool) :
    Paint ((cup.par wire).seq ((wire.par (cross b)).seq (cap.par wire))) i o z ↔ Paint wire i o z := by
  cases b <;> simp [Paint, iff_iff_eq, -eq_iff_iff, r1eq']

private theorem r2_paint (i o : List A) (z : Prop) (b : Bool) :
  Paint ((cross b).seq (cross (!b))) i o z ↔ Paint (wire.par wire) i o z := by
  cases b <;> simp [Paint, iff_iff_eq, -eq_iff_iff, nz_cross, nz_cross']

private theorem r3_paint (i o : List A) (z : Prop) (b : Bool) :
  Paint (((cross b).par wire).seq ((wire.par (cross b)).seq ((cross b).par wire))) i o z ↔
  Paint ((wire.par (cross b)).seq (((cross b).par wire).seq (wire.par (cross b)))) i o z := by
  cases b <;> simp [Paint, iff_iff_eq, -eq_iff_iff, triple]
  all_goals
    apply propext
    refine exists_congr fun x => exists_congr fun y => exists_congr fun v => ?_
    by_cases hx : x = 0 <;> by_cases hy : y = 0 <;> by_cases hv : v = 0 <;>
      simp [hx,hy,hv]

private theorem slideCup_paint (i o : List A) (z : Prop) (b : Bool) :
  Paint ((cup.par wire).seq (wire.par (cross b))) i o z ↔
  Paint ((wire.par cup).seq ((cross (!b)).par wire)) i o z := by
  cases b <;> simp [Paint, iff_iff_eq, -eq_iff_iff]
  · apply propext
    constructor
    · rintro ⟨x,y,rfl,rfl,rfl⟩
      exact ⟨y,rfl,y+y-x,by simp, nz_swap x y⟩
    · rintro ⟨y,rfl,v,rfl,rfl⟩
      exact ⟨y+y-v,y,rfl,by simp, by rw [nz_swap (y+y-v) y]; simp⟩
  · apply propext
    constructor
    · rintro ⟨x,y,rfl,rfl,rfl⟩
      exact ⟨y,rfl,x,rfl,propext or_comm⟩
    · rintro ⟨y,rfl,x,rfl,rfl⟩
      exact ⟨x,y,rfl,rfl,propext or_comm⟩

private theorem slideCap_paint (i o : List A) (z : Prop) (b : Bool) :
  Paint ((wire.par (cross b)).seq (cap.par wire)) i o z ↔
  Paint (((cross (!b)).par wire).seq (wire.par cap)) i o z := by
  cases b <;> simp [Paint, iff_iff_eq, -eq_iff_iff]
  · simp [or_left_comm, or_comm]
  · apply propext
    constructor
    · rintro ⟨x,y,rfl,rfl,rfl⟩
      exact ⟨x+x-y,x, by simp, rfl, by simp [or_left_comm,or_comm]⟩
    · rintro ⟨y,x,rfl,rfl,rfl⟩
      exact ⟨x,x+x-y, by simp, rfl, by simp [or_left_comm,or_comm]⟩

/-- Reidemeister and structural moves preserve the colouring fibre including
the bit recording nonzero interior colour. -/
theorem Equiv.paint (h : Equiv d e) (i o : List A) (nz : Prop) :
    Paint d i o nz ↔ Paint e i o nz := by
  induction h generalizing i o nz with
  | refl => exact Iff.rfl
  | symm _ ih => exact (ih i o nz).symm
  | trans _ _ ih ik => exact (ih i o nz).trans (ik i o nz)
  | seq _ _ ih ik => exact seq_iff ih ik i o nz
  | par _ _ ih ik => exact par_iff ih ik i o nz
  | seq_assoc => exact seq_assoc_iff i o nz
  | par_assoc => exact par_assoc_iff i o nz
  | left_unit hu h => exact left_unit_paint hu h i o nz
  | right_unit hu h => exact right_unit_paint hu h i o nz
  | interchange h _ => exact interchange_paint h i o nz
  | trivWire => exact left_unit_paint .wire rfl i o nz
  | trivLeft b => exact left_unit_paint (d := cross b) (.par .wire .wire) rfl i o nz
  | trivRight b => exact right_unit_paint (d := cross b) (.par .wire .wire) rfl i o nz
  | trivCap => exact left_unit_paint (d := wire.par cap) (.par .wire (.par .wire .wire)) rfl i o nz
  | snake => exact snake_paint i o nz
  | snake' => exact snake'_paint i o nz
  | r1cup b => exact r1cup_paint i o nz b
  | r1cap b => exact r1cap_paint i o nz b
  | r1clasp b => exact r1clasp_paint i o nz b
  | r1clasp' b => exact r1clasp'_paint i o nz b
  | r2 b => exact r2_paint i o nz b
  | r3 b => exact r3_paint i o nz b
  | slideCup b => exact slideCup_paint i o nz b
  | slideCap b => exact slideCap_paint i o nz b


/-- One colour group suffices to recover the boundary sizes of any well-formed
presentation, even when an equivalence is given in the untyped syntax. -/
theorem Equiv.ports (h : Equiv d e) (hd : d.wf) :
    e.wf ∧ d.ins = e.ins ∧ d.outs = e.outs := by
  have p := (h.paint _ _ _).mp (Diagram.zero_paint (A := Int) hd)
  exact ⟨p.wf, List.length_replicate.symm.trans p.lengths.1,
    List.length_replicate.symm.trans p.lengths.2⟩

theorem Equiv.wf (h : Equiv d e) : d.wf ↔ e.wf :=
  ⟨fun hd => (h.ports hd).1,fun he => (h.symm.ports he).1⟩

#print axioms Equiv.paint
#print axioms Equiv.ports
#print axioms Equiv.wf

end Shadow
