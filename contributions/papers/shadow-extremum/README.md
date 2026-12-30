# A 43-crossing counterexample in the random knot model

[Four-page note](shadow-extremum.pdf) · [TeX](main.tex) · [Lean entry point](../../formal/Jones/Shadow/Extreme.lean) · [Rebuild the proofs](../../formal/)

For two shadows with 43 crossings, a lower bound for the rival exceeds an upper bound for the proposed maximizer by **11,497,939,448 assignments**. The nonempty summands inside and outside the nested curls prevent a loop of length one. Separating crossings are allowed by [Ducharme and Peters, Definitions 3.3–3.4](https://msp.org/involve/2020/13-4/involve-v13-n4-p08-p.pdf#page=9).

The claim addressed is [journal Conjecture 5.8](https://msp.org/involve/2020/13-4/involve-v13-n4-p08-p.pdf#page=21), numbered [5.6 in preprint v2](https://arxiv.org/pdf/1912.06286v2#page=31). The paper distinguishes this from the 75% bound, a prime-only question, and Jones detection. It accompanies [§53 of the working paper](../../colored-jones/sections/shadow-majority.tex).

Lean proves the comparison for the presented diagram moves, and for predicates satisfying two stated implications. Section 4 identifies the topological inputs. Inspect the port correspondence on page 3 and the innermost-first order of the moves on page 2. Internal AI-assisted checks only. Priority and external review remain open.

Build with a current TeX Live distribution in this directory.

```sh
pdflatex -halt-on-error -jobname=shadow-extremum main.tex
pdflatex -halt-on-error -jobname=shadow-extremum main.tex
```
