import Std

/-!
# Degree support at the genus-five fork

A column lists triples (target, exponent of U, exponent of V). These
are exactly the entries permitted by the two bidegree equations and
reduction, independently of any chain or homotopy equations. The grading
profile itself and the topological hypotheses are external inputs.
-/

namespace Jones.ForkDegrees

inductive Slot where
  | X | Y | X' | Y' | Z | Z' | R | C | L
  deriving DecidableEq

inductive Op where
  | d | iota | H
  deriving DecidableEq

open Slot Op

def alex : Slot → Int
  | X => 5
  | Y => 4
  | X' => -5
  | Y' => -4
  | Z => 3
  | Z' => -3
  | R | C | L => 0

def level (e : Int) : Slot → Int
  | X | Y | X' | Y' => 0
  | Z | Z' => e
  | R => 3
  | C => 4
  | L => -e

def shift : Op → Int
  | d => -1
  | iota => 0
  | H => 1

def total (e : Int) (f : Op) (x y : Slot) : Int :=
  level e y - level e x - shift f

def diff (f : Op) (x y : Slot) : Int :=
  if f = iota then alex y + alex x else alex y - alex x

/-- Only iota is skew. Only the differential excludes a constant entry. -/
def Allowed (e : Int) (f : Op) (x y : Slot) (k l : Nat) : Prop :=
  (k : Int) + l = total e f x y ∧
  (k : Int) - l = diff f x y ∧ (f = d → 0 < k+l)

instance (e : Int) (f : Op) (x y : Slot) (k l : Nat) :
    Decidable (Allowed e f x y k l) := by
  unfold Allowed
  infer_instance

abbrev Entry := Slot × Nat × Nat

/-- For each target the equations force a unique candidate. The final
test rejects a nonintegral, negative or unreduced solution. -/
def entry (e : Int) (f : Op) (x y : Slot) : Option Entry :=
  let k := (total e f x y + diff f x y).toNat / 2
  let l := (total e f x y - diff f x y).toNat / 2
  if Allowed e f x y k l then some (y,k,l) else none

def column (e : Int) (f : Op) (x : Slot) : List Entry :=
  [X,Y,X',Y',Z,Z',R,C,L].filterMap (entry e f x)

/-- No bound on k or l is imposed. -/
theorem mem_column (e : Int) (f : Op) (x y : Slot) (k l : Nat) :
    (y,k,l) ∈ column e f x ↔ Allowed e f x y k l := by
  rw [column, List.mem_filterMap]
  constructor
  · rintro ⟨z, _, hz⟩
    simp only [entry] at hz
    split at hz
    · cases hz
      assumption
    · contradiction
  · intro h
    have hk : (total e f x y + diff f x y).toNat / 2 = k := by
      unfold Allowed at h
      omega
    have hl : (total e f x y - diff f x y).toNat / 2 = l := by
      unfold Allowed at h
      omega
    refine ⟨y, by cases y <;> simp, ?_⟩
    simp [entry, hk, hl, h]

/-- The first parameter is true for e = 1 and false for e = −1. -/
def table : Bool → Op → Slot → List Entry
  | true,  d, X  => [(Y,0,1), (Z,0,2), (C,0,5)]
  | false, d, X  => [(Y,0,1), (C,0,5)]
  | true,  d, X' => [(Y',1,0), (Z',2,0), (C,5,0)]
  | false, d, X' => [(Y',1,0), (C,5,0)]
  | _,     d, Y  => [(X,1,0), (R,0,4)]
  | _,     d, Y' => [(X',0,1), (R,4,0)]
  | true,  d, Z  => [(R,0,3)]
  | false, d, Z  => [(X,2,0), (R,1,4), (L,0,3)]
  | true,  d, Z' => [(R,3,0)]
  | false, d, Z' => [(X',0,2), (R,4,1), (L,3,0)]
  | _,     d, R  => [(C,1,1)]
  | _,     d, C  => []
  | true,  d, L  => [(Z,3,0), (Z',0,3), (C,3,3)]
  | false, d, L  => [(C,2,2)]
  | _,     iota, X  => [(X',0,0)]
  | _,     iota, X' => [(X,0,0)]
  | true,  iota, Y  => [(Y',0,0), (Z',1,0), (C,4,0)]
  | false, iota, Y  => [(Y',0,0), (C,4,0)]
  | true,  iota, Y' => [(Y,0,0), (Z,0,1), (C,0,4)]
  | false, iota, Y' => [(Y,0,0), (C,0,4)]
  | true,  iota, Z  => [(Z',0,0), (C,3,0)]
  | false, iota, Z  => [(Y',0,1), (Z',0,0), (C,4,1)]
  | true,  iota, Z' => [(Z,0,0), (C,0,3)]
  | false, iota, Z' => [(Y,1,0), (Z,0,0), (C,1,4)]
  | _,     iota, R  => [(R,0,0)]
  | _,     iota, C  => [(C,0,0)]
  | true,  iota, L  => [(R,2,2), (L,0,0)]
  | false, iota, L  => [(R,1,1), (L,0,0)]
  | _,     H, R  => [(C,0,0)]
  | false, H, Z  => [(R,0,3)]
  | false, H, Z' => [(R,3,0)]
  | true,  H, L  => [(C,2,2)]
  | false, H, L  => [(C,1,1)]
  | _,     H, _  => []

theorem table_eq {e : Int} (he : e = 1 ∨ e = -1) (f : Op) (x : Slot) :
    table (e == 1) f x = column e f x := by
  rcases he with rfl | rfl <;> cases f <;> cases x <;> rfl

theorem exact_support {e : Int} (he : e = 1 ∨ e = -1)
    (f : Op) (x y : Slot) (k l : Nat) :
    (y,k,l) ∈ table (e == 1) f x ↔ Allowed e f x y k l := by
  rw [table_eq he, mem_column]

end Jones.ForkDegrees

#print axioms Jones.ForkDegrees.mem_column
#print axioms Jones.ForkDegrees.table_eq
#print axioms Jones.ForkDegrees.exact_support
