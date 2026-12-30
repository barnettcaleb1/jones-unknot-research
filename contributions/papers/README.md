# Focused papers and verification status

The [living paper](../colored-jones/jones.pdf) carries the full argument and open steps. This folder holds short, independently readable papers drawn from it. The [shared Lean library](../formal/) keeps the formal sources in one place.

| Result | Paper and sources | Formal boundary |
|---|---|---|
| Random knot diagrams, Ducharme–Peters Conjecture 5.8 as printed | [43-crossing counterexample](shadow-extremum/) | [Diagram theorem](../formal/Jones/Shadow/Extreme.lean) checked. Identification with Figure 11 and classical topology are on paper. |
| Two-strand braid detection, an elementary calibration | [Proof and dependencies](../formal/) | [Laurent polynomial and diagram reduction](../formal/Jones/Polynomial.lean) checked for all signed words. The interpretation in three-space is on paper. |

## Candidate work that still needs formalization

The following are entry points for review. They are at different stages and have no claim of external verification.

- [Genus and the recurrence curve](../colored-jones/sections/aj-genus.tex) treats [Garoufalidis and Sun, Question 5](https://arxiv.org/pdf/math/0504305#page=27). Check the monic normalization and the passage to the function field before formalizing the genus argument.
- [Periodicity and zero surgery](../colored-jones/sections/gal-cgp.tex) treats [Beliakova and Hikami, Conjecture 2.5](https://arxiv.org/pdf/2009.13285v1#page=4) in the stated genus-one setting. Isolate the exact external ADO degree and specialization hypotheses.
- [Two parallel copies](../colored-jones/sections/cable-threshold.tex) concerns the two-strand case of [Ren, thesis Conjecture 1.6.6(1)](https://web.stanford.edu/~qren18/papers/Khovanov_homology_and_smooth_4_manifolds__thesis_.pdf#page=31). The general number of strands remains open here.
- [Rational tangle equations](../../archive/work/paper/sikora-uniqueness/main.tex) is a separate November draft. A full formalization needs actual filling identifications and the Floer inputs. The algebra of two closures by itself cannot supply these.

Each focused release should say which original question it addresses, link the source version, expose its dependencies and separate the exact Lean statement from the topological interpretation. The current goal remains Jones unknot detection in the three-sphere.
