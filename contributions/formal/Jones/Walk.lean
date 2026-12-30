import Jones.Diagram

/-! The two pieces at each crossing carry a common label.
Removing each visited piece also detects extra crossing-free components. -/
namespace Shadow.Diagram

structure Piece where
  left : Nat
  right : Nat
  tag : Option Nat
  deriving Repr

def room : Diagram → Nat
  | wire | cup | cap => 0
  | cross _ => 1
  | seq d e => d.outs + d.room + e.room
  | par d e => d.room + e.room

/-- Consecutive port numbers run from left to right along each cut. -/
def edges : Diagram → Nat → Nat → Nat → List Piece
  | wire, i, o, _ => [⟨i,o,none⟩]
  | cup, _, o, _ => [⟨o,o+1,none⟩]
  | cap, i, _, _ => [⟨i,i+1,none⟩]
  | cross _, i, o, k => [⟨i,o+1,some k⟩,⟨i+1,o,some k⟩]
  | seq d e, i, o, k => d.edges i k (k+d.outs) ++ e.edges k o (k+d.outs+d.room)
  | par d e, i, o, k => d.edges i o k ++ e.edges (i+d.ins) (o+d.outs) (k+d.room)

def takeAt (p : Nat) : List Piece → Option (Nat × Option Nat × List Piece)
  | [] => none
  | e :: es =>
    if p == e.left then some (e.right,e.tag,es)
    else if p == e.right then some (e.left,e.tag,es)
    else match takeAt p es with
      | none => none
      | some (q,w,rest) => some (q,w,e::rest)

def walk : Nat → Nat → List Piece → Option (List Nat)
  | 0,p,es => if es.isEmpty && p == 1 then some [] else none
  | k+1,p,es =>
    match takeAt p es with
    | none => none
    | some (q,w,rest) =>
      match walk k q rest with
      | none => none
      | some ws => some (match w with | none => ws | some x => x::ws)

def visits (d : Diagram) : Option (List Nat) :=
  let es := d.edges 0 1 2
  walk es.length 0 es

def noLoop (w : List Nat) : Bool :=
  (w.zip (w.drop 1 ++ w.take 1)).all fun p => p.1 != p.2

def checks : Diagram → Bool
  | seq d e => checks d && checks e && d.outs == e.ins
  | par d e => checks d && checks e
  | _ => true

def minimalKnot (d : Diagram) (n : Nat) : Bool :=
  d.checks && d.ins == 1 && d.outs == 1 &&
    match d.visits with
    | none => false
    | some w => w.length == 2*n && noLoop w

end Shadow.Diagram
