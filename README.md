# Jones unknot conjecture: a research ledger

**A research record directed by Caleb Barnett, with Codex and Claude. Snapshot: 17 November 2026.**

This repository records an investigation of the Jones unknot conjecture: does a knot with Jones polynomial 1 have to be the unknot? **The investigation has neither proved the conjecture nor produced a verified counterexample.** Its output includes reductions, small lemmas, exact calculations, candidate arguments, failed approaches, and corrections to earlier claims.

The record is intended for mathematicians and independent agents who want to inspect a proof, reproduce a calculation, find an unresolved step, or avoid repeating a failed route. The historical archive is evidence of what was attempted. It is not a collection of endorsed theorems.

## Current research · December 2026

**[Living paper](contributions/colored-jones/jones.pdf) · [Review guide](contributions/colored-jones/REVIEW.md) · [Lean library](contributions/formal/) · [Focused papers](contributions/papers/)**

**[Research checkpoint](contributions/colored-jones/CHECKPOINT.md) · [Corrections and source attributions](contributions/colored-jones/CORRECTIONS.md)**

The current question is whether a braid preserving the full Jones vector of a system of closing arcs preserves the first homology of a cover tracking each meridian independently. A failure under that exact hypothesis would produce a knot counterexample. A single knot polynomial supplies less information.

Start with the two open steps in [What the colored Jones sequence remembers](contributions/colored-jones/). Does ordinary Jones one force color three one? Does the full colored sequence detect the unknot? The paper proposes a way to propagate the first implication and isolates what would suffice from the AJ approach. Part LXII proposes that a counterexample must have reduced Khovanov rank at least thirteen over the two-element field. This uses the Nahm and Wang preprints and the marked comparison in §230. The proposed two-weight lift in Part LIX is unnecessary for this bound. Part LXIII asks whether ordinary Jones one forces equality of two reduced Heegaard Floer ranks. It gives a proposed slope restriction and a separate check on the sign of surgery in Gainullin’s Proposition 38. Part LXIV gives a proposed test for a counterexample using the heights of Bar-Natan torsion, conditional on the two-weight lift. Its recovery of Alexander coefficients from graded Floer data is independent of the lift. Part LXV proposes a formula recovering knot Floer rank from growth under surgery on repeated sums. It also gives a bound for Whitehead doubles. Part LXVI asks how much the ranks of repeated operations determine and gives a fixed Jones polynomial with constant knot Floer rank and unbounded genus. Part LXVII connects ribbon knots to a four-strand Burau test by computing rank growth from intersections after capping a disk. The [review guide](contributions/colored-jones/REVIEW.md) separates the written arguments from [1,000 selected Lean statements in 220 files](contributions/colored-jones/lean/INDEX.md).

| To inspect | Start here | Scope |
|---|---|---|
| One complete Lean argument | [Normalized Laurent polynomial](contributions/formal/Jones/Polynomial.lean) | All signed two-strand words, with a specified diagram move system |
| A proposed counterexample in random knot theory | [Four-page paper](contributions/papers/shadow-extremum/shadow-extremum.pdf) · [Formal comparison](contributions/formal/Jones/Shadow/Extreme.lean) | Ducharme–Peters Conjecture 5.8 under its printed minimality condition. Jones detection stays open. |
| The AJ question | [§181](contributions/colored-jones/sections/aj-fixed.tex) · [Fixed ideals](contributions/colored-jones/lean/InvariantRows.lean) | The algebra is formalized. The application distinguishes two inclusions and credits the preprint inputs. |
| Twists and the exceptional meridian | [§182](contributions/colored-jones/sections/aj-exceptional.tex) · [§183](contributions/colored-jones/sections/aj-slope.tex) · [Lean on sequences](contributions/colored-jones/lean/NewtonSequence.lean) | A common multiplicity may be zero. The bridge from the operator argument to knots remains on paper. |
| The parallel-copy construction | [Cable limit](contributions/colored-jones/sections/through-lee.tex) · [Transport](contributions/colored-jones/sections/through-pencil.tex) · [Interpolation](contributions/colored-jones/sections/through-level.tex) | A proposed concordance invariant for equal groups of strands. It is open whether its two endpoints can differ. |
| The obstruction at color three | [Torsion and the Euler polynomial](contributions/colored-jones/sections/through-defect.tex) · [Formal bound](contributions/colored-jones/lean/BarExcess.lean) | Formal examples show why keeping the two simplified complexes can still lose the polynomial. No knot realization is asserted. |
| Capping the two strands | [Construction](contributions/colored-jones/sections/cap-plane.tex) · [Opposite arrows](contributions/colored-jones/sections/cap-signs.tex) · [Graded bound](contributions/colored-jones/sections/cap-intervals.tex) · [Surviving model](contributions/colored-jones/sections/cap-block.tex) | The comparison rules out one algebraic example. A larger example still passes, with no known realization on a knot. |
| Connected sums | [Part L in the PDF](contributions/colored-jones/jones.pdf#page=633) · [Composition](contributions/colored-jones/sections/cap-stack.tex) · [Concordance](contributions/colored-jones/sections/cap-path.tex) · [Formal obstruction](contributions/colored-jones/sections/cap-formal.tex) | The construction here differs from §186. It connects twice Rasmussen’s invariant to twice the characteristic-zero Lewark–Zibrowius invariant. The geometric arguments remain on paper. |
| Cyclic exchange | [Part LI in the PDF](contributions/colored-jones/jones.pdf#page=646) · [Orbit formula](contributions/colored-jones/sections/orbit-character.tex) · [Width and parity](contributions/colored-jones/sections/orbit-width.tex) | For a nontrivial knot the proposed bound requires every residue modulo the strand count in multiple grading levels. Cancellation across levels remains possible. |
| Changing fields | [Part LII in the PDF](contributions/colored-jones/jones.pdf#page=653) · [Integral comparison](contributions/colored-jones/sections/cap-integer.tex) · [Valued levels in Lean](contributions/colored-jones/lean/ValuedLevel.lean) | A cost on coefficients interpolates between characteristic zero and characteristic p. Concordance invariants alone miss nontrivial slice knots. |
| Finite-field recovery | [Part LIII in the PDF](contributions/colored-jones/jones.pdf#page=661) · [Translation operator](contributions/colored-jones/sections/orbit-hasse.tex) · [Lean proof](contributions/colored-jones/lean/OrbitRecovery.lean) · [Torsion bound](contributions/colored-jones/sections/orbit-integral.tex) | The recovery uses the filtered action. The algebra alone still permits the Jones cancellations. |
| Two deformations of a double | [Part LIV in the PDF](contributions/colored-jones/jones.pdf#page=674) · [Length bounds](contributions/colored-jones/sections/swap-delay.tex) · [Secondary differential in Lean](contributions/colored-jones/lean/SwapSecondary.lean) · [Formal test](contributions/colored-jones/sections/swap-test.tex) | The rank comparison and the exchange argument give separate obstructions. The example they exclude is algebraic. |
| Exchange and rank | [Part LV in the PDF](contributions/colored-jones/jones.pdf#page=688) · [Rank obstruction](contributions/colored-jones/sections/signed-jones.tex) · [Proof with splitting loss](contributions/colored-jones/lean/SwapLoss.lean) · [Formal tower](contributions/colored-jones/sections/signed-tower.tex) | The rank test assumes restrictions on two torsion lists. The obstruction to a general proof is geometric realization. |
| Small Khovanov rank | [Part LVI in the PDF](contributions/colored-jones/jones.pdf#page=709) · [The bound](contributions/colored-jones/sections/rank-matching.tex) · [Nine slots](contributions/colored-jones/sections/rank-nine.tex) · [Basepoint exchange](contributions/colored-jones/sections/rank-fork.tex) · [Local Lean proof](contributions/colored-jones/lean/ForkObstruction.lean) | The proposed bound uses determinant one and a vanishing second Conway coefficient. It provides no upper bound for a general Jones counterexample. |
| Polynomial knot Floer homology | [Part LVII in the PDF](contributions/colored-jones/jones.pdf#page=719) · [Finite trace](contributions/colored-jones/sections/rank-region.tex) · [Arf](contributions/colored-jones/sections/rank-arf.tex) · [Weighted matching](contributions/colored-jones/sections/rank-minus.tex) · [Mirror formula](contributions/colored-jones/sections/rank-mirror.tex) · [Lean](contributions/colored-jones/lean/DiagonalLength.lean) | A knot and its mirror determine two kernel dimensions. Their sum measures torsion length. Showing that Jones one forces either kernel to vanish remains open. |
| The Upsilon function | [§233 in the PDF](contributions/colored-jones/jones.pdf#page=734) · [Two Fitting ideals](contributions/colored-jones/sections/rank-fitting.tex) · [Changes of slope](contributions/colored-jones/sections/rank-bends.tex) · [Lean grid bound](contributions/colored-jones/lean/SlopeBudget.lean) | The proposed formula recovers Upsilon by subtraction. Changes of slope shared by both profiles can disappear. |
| Even torsion and Jones cancellation | [Part LVIII in the PDF](contributions/colored-jones/jones.pdf#page=739) · [Common factor](contributions/colored-jones/sections/rank-square.tex) · [Lower bounds](contributions/colored-jones/sections/rank-hidden.tex) · [Interval test](contributions/colored-jones/sections/rank-cuts.tex) · [Formal obstruction](contributions/colored-jones/sections/rank-cube.tex) | The comparison uses the marked complex. The formal models have no known realization by knots. |
| Two marked weights | [Part LIX in the PDF](contributions/colored-jones/jones.pdf#page=750) · [Construction](contributions/colored-jones/sections/weight-lift.tex) · [Saddle maps](contributions/colored-jones/sections/weight-colour.tex) · [Torsion bounds](contributions/colored-jones/sections/weight-cost.tex) · [Rank test](contributions/colored-jones/sections/weight-action.tex) | The geometric comparison needs review. Lean verifies selected algebraic steps. |
| Polynomial scalars | [Part LX in the PDF](contributions/colored-jones/jones.pdf#page=764) · [Criterion](contributions/colored-jones/sections/scalar-ideal.tex) · [Compression](contributions/colored-jones/sections/scalar-line.tex) · [Lean proof](contributions/colored-jones/lean/LineProduct.lean) · [Intervals](contributions/colored-jones/sections/scalar-axis.tex) | §§244–245 work directly over the polynomial ring. §§246–248 require the proposed comparison. |
| Minimum torsion and rank eleven | [Part LXI in the PDF](contributions/colored-jones/jones.pdf#page=774) · [Profiles](contributions/colored-jones/sections/six-even.tex) · [Three comparisons](contributions/colored-jones/sections/six-match.tex) · [Lean endpoint proof](contributions/colored-jones/lean/FreeShift.lean) · [Remaining case](contributions/colored-jones/sections/six-gap.tex) | The proposed restrictions use Wang and Nahm and the marked action of §230. They do not require the two-weight lift. |
| A proposed rank-thirteen bound | [Part LXII in the PDF](contributions/colored-jones/jones.pdf#page=789) · [Statement and assumptions](contributions/colored-jones/sections/eleven-main.tex) · [Row criterion in Lean](contributions/colored-jones/lean/RowPotential.lean) · [Where the method stops](contributions/colored-jones/sections/eleven-mixed-end.tex) | The proof combines two oppositely directed grading constraints with the square of basepoint exchange. The argument for knots is on paper. |
| The surgery rank test | [Part LXIII in the PDF](contributions/colored-jones/jones.pdf#page=811) · [The two ranks](contributions/colored-jones/sections/odd-cone.tex) · [Which sign can occur?](contributions/colored-jones/sections/odd-sign.tex) · [Two trefoils](contributions/colored-jones/sections/odd-trefoils.tex) · [Polynomial calculation in Lean](contributions/colored-jones/lean/TrefoilParity.lean) | With the second Conway coefficient zero, equality of the ranks would detect the unknot. The implication from Jones one remains open. |
| Bar-Natan heights and Floer gradings | [Part LXIV in the PDF](contributions/colored-jones/jones.pdf#page=825) · [Two points](contributions/colored-jones/sections/plane-charge.tex) · [Test](contributions/colored-jones/sections/plane-separate.tex) · [Independent calculation](contributions/colored-jones/sections/plane-graded.tex) · [Lean](contributions/colored-jones/lean/PointCharge.lean) | With the proposed lift, a counterexample needs a signed height sum of at least two. [The formal example](contributions/colored-jones/sections/plane-formal.tex) explains the obstacle to using Euler polynomials alone. |
| Connected sums and Whitehead doubles | [Part LXV in the PDF](contributions/colored-jones/jones.pdf#page=843) · [Composite surgery](contributions/colored-jones/sections/sum-surgery.tex) · [Rank bounds](contributions/colored-jones/sections/sum-whitehead.tex) · [Squared variables](contributions/colored-jones/sections/sum-squares.tex) · [Lean arithmetic](contributions/colored-jones/lean/DoubleRank.lean) | For either untwisted Whitehead double of a nontrivial companion with second Conway coefficient zero, the proposed reduced binary Khovanov rank bound is 81. Jones detection remains open. |
| Rank growth, twisting and the fixed multiplier | [Part LXVI in the PDF](contributions/colored-jones/jones.pdf#page=865) · [Finite recovery](contributions/colored-jones/sections/rate-barcode.tex) · [Twist rank](contributions/colored-jones/sections/rate-twist.tex) · [Restricted fiber](contributions/colored-jones/sections/rate-fiber.tex) · [Lean recovery](contributions/colored-jones/lean/BarcodeRank.lean) | The proposed rank criterion for Jones detection needs a uniform bound across companions. Constancy under twists alone does not provide it. |
| Disk and sphere intersection tests | [Part LXVII in the PDF](contributions/colored-jones/jones.pdf#page=880) · [Rank calculation](contributions/colored-jones/sections/gap-sphere.tex) · [Kernel criterion](contributions/colored-jones/sections/gap-kernel.tex) · [One-band test](contributions/colored-jones/sections/gap-band.tex) · [Lean rank argument](contributions/colored-jones/lean/ArcSlope.lean) | The proposed Jones equivalence concerns a marked family of ribbon knots. The five-strand kernel inclusion remains undecided here. |
| A geometric test of the Jones vector | [Part LXVIII in the PDF](contributions/colored-jones/jones.pdf#page=893) · [Cover calculation](contributions/colored-jones/sections/cup-covers.tex) · [Signed paths](contributions/colored-jones/lean/RimPath.lean) · [Rank loss](contributions/colored-jones/lean/CoverDeficit.lean) | The parity double cover is understood. The first cover tracking all meridians separately is already open. Fixed Taylor precision fails uniformly as the number of pairs grows. |
| Reproducing the proofs | [Shared library](contributions/formal/README.md) · [Paper companion](contributions/colored-jones/README.md#reproduce-the-checks) | Pinned toolchains, source, verification commands and axiom reports |

These are working drafts with internal AI-assisted checks. There has been no independent specialist review. The historical snapshot and claim index below retain their November scope.

## Read the mathematics

| Start with | What it contains |
|---|---|
| [Start here](docs/START_HERE.md) | The problem, conventions, and a suggested reading route |
| [Research map](docs/RESEARCH_MAP.md) | How the approaches connect and where they stop |
| [Small results and proof sketches](docs/SMALL_RESULTS.md) | Readable statements, arguments, scope, and links to full notes |
| [Complete claim index](docs/CLAIM_INDEX.md) | Historical ledger entries and the latest scaffold records, with provenance |
| [Failure directions](docs/FAILURES.md) | Refutations, failed mechanisms, and what would be needed to reopen them |
| [Human work and corrections](docs/HUMAN_WORK_AND_CORRECTIONS.md) | Prior work, exact criticism, retractions, and source qualifications |
| [References](docs/REFERENCES.md) | Bibliography and primary-source links |
| [Open problems](docs/OPEN_PROBLEMS.md) | Scoped questions that remain unresolved |

## Inspect the record

[Download the evidence supplements](https://github.com/barnettcaleb1/jones-unknot-research/releases/tag/snapshot-2026-11-17). The release includes the large saved computations and their checksums.

- [Evidence and status policy](docs/EVIDENCE_POLICY.md): what historical `PROVED`, `TRUSTED`, and `REFUTED` labels mean.
- [Chronology](docs/CHRONOLOGY.md): dated correspondence with subjects and links.
- [Archive index](docs/ARCHIVE_INDEX.md): the original notes, reports, code, manuscripts, and evidence.
- [Completeness and exclusions](docs/COMPLETENESS.md): the precise boundary of this snapshot; nothing omitted is silently treated as verified.
- [Claude's additional handoff](docs/CLAUDE_HANDOFF.md): recovered notes, journal-only results, provenance, and known gaps.
- [Reproducibility audit](docs/REPRODUCIBILITY_AUDIT.md): portable checks and dependencies still needing repair.
- [Machine-readable records](data/): claims, correspondence, artifact hashes, references, and downloadable evidence inventories.

The source archive preserves the available research files from both working areas. Any privacy redaction or home-path normalization in the additional handoff is explicitly recorded with received and published hashes. Large generated evidence is distributed as release supplements, indexed by hash, rather than added to every Git clone. Third-party papers, vendored software, machine environments, and duplicate legacy bundles are not relicensed or republished wholesale. The manifests record those exclusions and the remaining known gaps.

## Reproduce a bounded check

With Python 3.10 or later, from the repository root:

```sh
python3 tools/validate.py
python3 checks/run_portable.py
```

These commands check the package and run selected fixed exact certificates. They do **not** establish all archived theorems or replay every search. Read [reproduction instructions](docs/REPRODUCING.md) before running historical programs, whose paths and dependencies are often specific to the original machines.

## Contribute from another machine

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [AGENTS.md](AGENTS.md). Choose one bounded task from [the task board](docs/TASKS.md), pin a commit, state your assumptions, and return a proof or a replayable counterexample. An independent read should report what it checked, not simply agree with a previous agent.

The mathematical program was paused at this snapshot. Its last selected direction was the exact complexity of two-component links with the unlink's Jones polynomial, called **JT₂** here. Publication of the record does not turn pending referee work into completed work.

## Authorship and review

Caleb Barnett directed the investigation. Much of the prose, mathematics, and code was developed through an AI collaboration using Codex and Claude. Independent AI reads are internal checks, not external specialist peer review. Historical model labels are retained where they occur; they are not guarantees of the reliability of an argument. Authored manuscripts and claims of priority remain subject to review. See [authorship and reuse](docs/AUTHORSHIP_AND_REUSE.md).

Project contact: [Caleb Barnett](https://barnettcaleb1.github.io).
