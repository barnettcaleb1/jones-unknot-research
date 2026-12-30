# Jones in Lean

Start with [Jones.lean](Jones.lean). This is the shared diagram and skein library. The [companion proofs for the long manuscript](../colored-jones/lean/) use the same Lean and Mathlib pins and have a separate audit. The [proof guide](../colored-jones/REVIEW.md) identifies their mathematical inputs.

## A complete path through the library

The theorem [Jones.TL₂.polynomial_detection](Jones/Polynomial.lean) takes **any signed two-strand word**. Its conclusion is

```lean
polynomial w = 1 ↔ Shadow.Equiv (Shadow.clasp (Shadow.row w)) Shadow.Diagram.wire
```

On the left is a Laurent polynomial over the integers, computed from the signed word by the bracket and writhe formula. On the right we close the second strand, leaving the first open, and ask for a derivation in the presented move system. No assumption about the exponent, orientation choices at individual crossings, or number of components enters this theorem.

1. [TwoStrand](Jones/TwoStrand.lean) works over any commutative ring. It constructs the algebra with $e^2=\delta e$, the two normalized closures, the inverse crossing and the curl identities. Equality of both closures detects the identity element precisely when multiplication by $\delta^2-1$ is injective.
2. [BraidPower](Jones/BraidPower.lean) treats integer powers. At $\delta=0$ the turnback squares to zero and the eighth power of the trace is the eighth power of the exponent.
3. [TraceColor](Jones/TraceColor.lean) connects the same word to a Fox coloring of the row. [Diagram](Jones/Diagram.lean) preserves the interior nonzero-color flag under the moves. [Reduction](Jones/Reduction.lean) cancels opposite neighbors and removes the final curl.
4. [Detection](Jones/Detection.lean) closes the row and combines those directions. [Polynomial](Jones/Polynomial.lean) evaluates an actual Laurent indeterminate in a tower with $i^2=-1$ and $A^2=i$. It proves that a polynomial equal to one forces exponent $\pm1$, then derives the converse.

This is a formalization of the elementary two-strand case, with a fixed braid orientation and normalization. The identification of this formula with the topological Jones polynomial uses [Kauffman's bracket construction](https://doi.org/10.1016/0040-9383\(87\)90009-7). The library does not yet implement ambient isotopy of knots in the three-sphere, prove a presentation theorem for arbitrary diagrams, or establish unknot detection in general.

## The random-diagram application

[Shadow.Extreme](Jones/Shadow/Extreme.lean) checks the two 43-crossing unsigned diagrams, the full resolution sets and the strict inequality for the move predicate. Its `comparison_of_bounds` takes just the two implications used in the [companion paper](../papers/shadow-extremum/). [Walk](Jones/Walk.lean) implements the traversal. [Assignments](Jones/Shadow/Assignments.lean) proves that the parametrizations count every assignment once. [Counts](Jones/Shadow/Counts.lean), [Twist](Jones/Shadow/Twist.lean) and [Rival](Jones/Shadow/Rival.lean) supply the bounds and the concrete colorings and reductions.

## Reproduce and extend

Use the [pinned Lean toolchain](lean-toolchain) with elan, Python 3 and the [pinned Mathlib revision](lakefile.toml). Run from this directory.

```sh
lake update
lake exe cache get
lake env python3 -B check.py
```

The checker compiles from the umbrella import into a fresh temporary directory, rejects unreachable sources and treats warnings as errors. It compares 94 printed axiom reports against [audit.txt](audit.txt) and permits only `propext`, `Classical.choice` and `Quot.sound`. The number counts selected declarations, including supporting lemmas. It is not a count of research results.

Import `Jones` or an individual module. Add new files under `Jones/`, include them through the umbrella import, and print the axiom dependencies of each public result. Inspect any new hypotheses and run `lake env python3 -B check.py --record` to regenerate the transcript, then repeat the ordinary check. Cite the corresponding note and spell out any interpretation of algebra as topology. The next objective is to define composition and closure for arbitrary boundary matchings so that the diagram and skein interfaces work beyond two strands.
