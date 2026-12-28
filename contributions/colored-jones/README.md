# What the colored Jones sequence remembers

**[Read the paper](jones.pdf) · [Review questions](REVIEW.md) · [Lean source](lean/) · [Axiom report](lean/audit.txt)**

Working paper 01, 28 December 2026. Project directed by Caleb Barnett. Codex wrote the arguments and formalizations with AI-assisted internal checks. No external specialist review or priority assessment has taken place. **The Jones unknot conjecture is open in this work.**

## What can one ordinary polynomial tell us?

Write $J_n$ for the reduced, zero-framed colored Jones polynomial in dimension $n$. Then $J_1=1$ and $J_2=V$. We separate two questions.

1. Does $J_2(K)=1$ force $J_3(K)=1$ for every knot?
2. If every $J_n(K)=1$, must $K$ be the unknot?

The paper argues that together these suffice. The ordinary polynomial of an untwisted Whitehead double tests color three of its companion. If the first implication held universally, we could repeat it. Sections 3–4 show why repeated ordinary observations would then recover agreement in every color. A suitable divisibility statement for the classical curve could settle the second question. The first implication remains a separate problem.

## A proposed quantitative result

Start two knots with different colored sequences. At each step take untwisted Whitehead doubles with the same clasp sign on the two sides. The sign can change at every step. Stage zero counts. Across all dimensions $n$ let the first nonzero Taylor coefficient of their initial difference at $q=1$ be $p(n^2)$, with $k=\deg p$.

**At most $k-1$ distinct pairs of stage and even dimension can agree. Across all dimensions $n\ge 2$ the proposed upper bound is $\max(3k-4,0)$.** Each agreement here means equality as Laurent polynomials. For instance, when $k=2$ and the initial ordinary polynomials agree, every dimension above one at every later stage must distinguish the sequences. This leaves room for the very first agreement.

[Section 4](sections/whitehead-all.tex) also gives a finite test when an annihilating recurrence for the **difference** is known. Its sharpness statement is for a vector space of formal expansions. Realization of arbitrary vectors by knots is not asserted.

## How much can a test at a root certify?

[Section 30](sections/dubrovnik-ideal.tex) proposes that the full ordinary polynomial determines the value of $J_3$ for all knots at exactly the complex roots of orders $1,2,4,5,6,10$. One equal-Jones pair from Kwon makes the ideal bound sharp. The argument identifies the extra bivariate factor needed for propagation on the unknot fiber.

[Section 31](sections/root-commutator.tex) constructs a different obstruction. Fix $r=3p$ with $p$ a sufficiently large prime. Even at bridge number at most three one can match the unknot in the ordinary color to any prescribed finite Taylor order at every root of order less than $3r$, while keeping the next color separated from one at $\exp(2\pi i/r)$. A variant has unknotting number one. **All these knots have nontrivial ordinary Jones polynomials.** The unresolved issue is what exact equality would impose.

## What reciprocal surgery can test

A knot can be replaced by a solid torus in many different ways. In each resulting homology sphere, consider the quantum invariants of parallel copies of the new core circle. Regard each invariant as a function of the root of unity used in its evaluation. How many such functions are independent over the rational functions?

[Section 32](sections/core-growth.tex) proposes a dichotomy. If the colored sequence has recurrence order one, the rank is one for every filling of slope $1/n$. In every other case it grows at least as a positive constant times $|n|^{1/3}$. This gives a lower bound in the setting of [Garoufalidis and Lê, Question 1.4](https://arxiv.org/pdf/2307.09135v2#page=4). It does not decide independence of an arbitrary prescribed set.

[Section 33](sections/core-kernel.tex) compares this rank with the dimension before evaluation. A classical curve missed by the recurrence under the stated assumptions produces a linear number of independent classes killed by evaluation. To use this for detection we still need an upper bound on how many such classes can disappear.

[Section 34](sections/core-symmetry.tex) gives a proposed negative answer to the first part of [Garoufalidis and Lê, Question 1.2](https://arxiv.org/pdf/2307.09135v2#page=4). On some hyperbolic integral homology spheres the unified map has arbitrarily large kernel rank. Long fillings of a fixed hyperbolic knot have a distinguished core whose parallel span escapes this symmetry argument.

[Section 35](sections/core-grid.tex) proves independence before evaluation for a rectangular array of mixed parallels, including fillings whose denominators grow at different rates. A consequence for the geometric component of a hyperbolic exterior survives clearing scalar torsion in skein relations. An annihilator of a sequence of numbers need not automatically give such a relation.

[Section 36](sections/core-mutation.tex) proposes a stronger example for Question 1.2. The two cores cannot be exchanged by an orientation-preserving homeomorphism. The unified invariant still gives the same value when the numbers of parallels are exchanged. This produces a quadratic lower bound on the lost dimension even after imposing symmetry relations. The finite generation part of the question is untouched.

[Section 37](sections/core-pattern.tex) returns to one knot. Fix a polynomial in parallels of a single core. Allow both the reciprocal filling and an additional test color to vary. The proposed result says there are only finitely many pairs at which its unified value vanishes, unless it vanishes at every pair. For the pattern $z+t^2+t^{-2}$ the very first test at the original filling is exactly $V_K=1$. The missing step is to propagate that one zero. The proof gives an explicit upper bound if propagation fails.

## How far can finite congruences go?

[Section 38](sections/power-local.tex) asks a question about matrices over Laurent polynomials. Suppose different integer parameters pass every finite list of tests. Under the hypotheses there, integer solutions approximate each simultaneous profinite solution. [Section 39](sections/power-knots.tex) applies this to a fixed diagram with variable powers of fixed braids. If a discrepancy at one specified finite evaluation of color three survives every finite list of ordinary tests against the unknot, some knot in the diagram has exactly that discrepancy and $V_K=1$ identically. In the absence of such a knot, one finite ring rules the discrepancy out throughout that diagram.

Changing the order of the choices changes the answer. [Section 40](sections/power-three.tex) constructs closed three-braids that pass any specified finite list of ordinary tests while taking any prescribed color-three value at a fixed point over the field of order 23. For a prescribed value different from one, all these knots have $V_K\ne1$. [Section 41](sections/power-volume.tex) shows that their complements must become hyperbolic with volume tending to infinity as the ordinary tests become exhaustive.

[Section 42](sections/power-state.tex) replaces the fixed diagram by a bound on the number of independent cycles of a smoothing graph. Within each bound we give a finite procedure to decide whether **any** knot violates $J_2=1\Rightarrow J_3=1$. We also bound how long a nonidentity ordinary polynomial can agree with one in a Taylor expansion, using a face coloring. These results give neither a bound on the first possible failure nor a proof of the unrestricted implication.

## Reading routes

| Question | Start in the paper | Follow up |
|---|---|---|
| How does the count work? | §§1–5 | The determinant also has an independent proof on the second verification page. |
| Can one transport the minimal recurrence? | §§6–10 | Check the localization and the distinction between the two cyclotomic normalizations in §8. |
| Which classical factors survive twisting? | §§11–16 | Read the formal argument in §12 before the knot applications. |
| What can satellites measure at roots of unity? | §§17–21 | Compare cancellation before division with actual knot observations. |
| Can a recurrence lose initial data? | §§22–24 | Contrast the formal edit in §23 with the recovery hypothesis in §24. |
| How much surface geometry can all colors see? | §§25–29 | Check the mutant examples and the lower bound for cables. |
| What survives the passage between colors? | §§30–31 | Separate equality on arbitrary pairs, exact equality with the unknot, and finite Taylor agreement. |
| How can the recurrence be tested by surgery? | §§32–37 | Compare the rank of the values with the rank of the skeins producing them. |
| Which finite tests control polynomial identities? | §§38–42 | Compare a fixed diagram, unrestricted three-strand words and bounded state surfaces. |

The [contents](outline.tex), [conclusion and verification record](closing.tex) and [source versions](references.tex) are included in the PDF. The November ledger remains the historical record of separate approaches and failed arguments.

## Reproduce the checks

The source is self-contained apart from the listed build tools. From this directory with Python 3, PyMuPDF (tested with the `fitz` import), and a full TeX Live installation including the fonts in [main.tex](main.tex), run

```sh
python3 -B build.py --check
```

This compiles three times, checks for missing references and overfull boxes, tests the internal links, and compares the text, bookmarks and section starts to the saved PDF. TeX versions can change page breaks. Omit `--check` to replace the PDF after review. The script counts external links without requesting them.

To check the two scalar witnesses in §30, run `python3 -B checks/color_ideal.py` with Python 3.9 or later. The calculation uses the four fixed braid words printed there and only the standard library. The two quotients should be $-1$ and $q^{-11}(q^2-1)$.

For §40, run `python3 -B checks/three_strands.py`. The planar matching calculation should give projected dimensions 1, 3, 2, 1 and the two displayed matrices over the field of order 23. Lean takes those matrices as input.

With [elan](https://github.com/leanprover/elan) and the pinned toolchain, the first command below checks five modules without Mathlib. The last command checks the full suite. The middle two commands fetch dependencies on a fresh installation.

```sh
cd lean
python3 -B check.py --std
lake update
lake exe cache get
lake env python3 -B check.py
```

The check uses fresh local compiled files and treats Lean warnings as errors. It inspects the axiom reports for selected declarations and accepts only `propext`, `Classical.choice` and `Quot.sound`. It rejects proof holes and several explicit trust escapes in these sources. A full run also compares the saved transcript. The current record covers 85 declarations across 25 files. The initial check used a local Mathlib cache at the pinned revision. This is a check on the recorded Lean statements. Their correspondence with the mathematics and the unformalized hypotheses require review.

## Keep the paper and formalizations together

For each substantial result, include the precise claim in a section, update the relevant introduction or conclusion, and record dependencies and limitations in [REVIEW.md](REVIEW.md). Formalize a reusable step alongside the prose where feasible. Write remaining assumptions as explicit hypotheses. For a new module add it to `lean/lakefile.toml` and `lean/check.py`, include `#print axioms` on the entry points and rerun the full check with `--record`. If adding a section, keep `plan.json`, `body.tex` and `outline.tex` in sync. Preserve corrections and failed routes. Rebuild and read the affected pages before updating this draft.

Original exposition and data are available under CC BY 4.0. Original code is available under MIT. Third-party sources retain their own terms.
