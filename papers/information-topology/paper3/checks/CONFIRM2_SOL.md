# Paper III round 2 — READY

Reviewer `gpt-6.2-sol@codex`. Revision `6c7c3d2e972db4a8f36bd3d45555c706c470579b`. Diff `70c7da3..6c7c3d2`.

All six publication blockers in [CONFIRM_SOL.md](CONFIRM_SOL.md) are closed.

## Prior blockers

| Item | Verdict | Evidence |
|---|---|---|
| Remark 3.11, Barber | APPLIED AS MEANT | §3 gives the half-period coset in the `2N` grid for odd `N` and proves disjointness from the `N` grid. It gives the large even-level nonzero argument from the finite torsion-zero list, then absorbs the small even levels using `G(0,0)=3`. The inequality `g(N) ≥ f(5,N)` has the correct direction. The proof of Barber's Theorem 2 rounds a root of the quadratic numerator of a cubic truncation. The bounded rounding displacement at multiples of 10 preserves the power. Paper III rounds the reciprocal of an exact second intersection. Fig. 7 reports minima and their logs, and §6 supplies the order-12 proposal. The new remark scopes the all-`c` convexity proof, all 16 exact chord constructions and the filling consequences. [Barber, §§4–6](https://arxiv.org/abs/2104.15057v2) |
| Remark 2.5, Farber | APPLIED AS MEANT | The first differential has sign `(-1)^(i+1)` on `v ∪ ξ`. Higher operations belong to Farber's model and use `r` copies of `ξ`. Specialization at `a` gives monodromy `a^(−⟨ξ,γ⟩)`. Completion at `a−1=0` and substitution `a−1=e^(−2πit)−1` match the stated target convention. The remark gives a sufficient filtered comparison and keeps the identification open. [Farber, (5-1), (5-3), (6-7), (9-19), (9-20)](https://arxiv.org/abs/math/9811173v1) |
| Abstract | APPLIED AS MEANT | Homogeneous Diophantine avoidance is explicit. The de Rham source requires a closed smooth manifold with a smooth triangulation. The map goes from forms to twisted cochains. The polynomial-form case uses a simplicial replacement. |
| §1 grid window | APPLIED AS MEANT | The minimum is of order `N^(−4/3)` for sufficiently large multiples of `n₀` in a sufficiently small window. The linear term dominates there. The introduction and §3 place possible cancellation at comparable lattice distance outside that window. |
| §3 open item 1 | APPLIED AS MEANT | Cheng's count uses the absolute value at `N ≥ 2` and includes zeros. The half-period shift gives the `N` bound at even levels and the conductor-`2N` bound with `log(4N)` at odd levels. Habegger's coefficient choice gives the bound for all nonzero values on each nonexceptional prime grid. [Cheng, Theorem 2.1](https://arxiv.org/abs/2610.27231) · [Habegger, Theorem 7](https://arxiv.org/abs/1608.04547) |
| Figure 2(a) | APPLIED AS MEANT | Full half-grid enumeration removes the classified zeros by rational membership. The builder asserts all 1,999 levels `2,…,2000` and bounds both axes around the data. At `N=2`, the exact values of `G` are `3,−1,−5`, so `g(2)=1`. At `N=3` they are `3,0,−3`, so `g(3)=3`. Both points appear in the committed PDF on p. 27. |

## Applied rows

Row numbers refer to [APPLIED.md](APPLIED.md), as in the prior confirmation. Each row in a grouped entry has the listed verdict.

| Row | Verdict | Evidence |
|---|---|---|
| 25, 27, 82, 91 | APPLIED AS MEANT | The revised differential and parameter agree with Remark 2.5. Boundary 2 compares the form of the operations. The identification remains open in the abstract, §2, guides and board. |
| 29, 64 | APPLIED AS MEANT | Figure 1's builder now asserts the `18 × 12` cover shape. Its direct SVD still agrees with the six Fourier blocks at the 41 sampled characters. |
| 32 | APPLIED AS MEANT | §2 cites Malcev and Nomizu and supplies the filtered inclusion on the invariant filiform model. See the bibliography check below. |
| 42, 45, 52, 53, 60, 80, 94 | APPLIED AS MEANT | Closed by the corresponding blockers above. |
| 46, 65, 67 | APPLIED AS MEANT | Figure 2 retains the two marker groups and the running-record interpretation. Figure 4 retains the convergent references and states the 68,776 total lattice steps and 64,567 above the displayed limit. The builder checks both counts. |
| 55, 84 | APPLIED AS MEANT | Accept the row 55 departure. `heis_vee_t2` returns a presentation. `block_heis_vee_t2` calls `presentation_complex`, which forms `D₂` with `fox` at `verify_p3_spectral.py:120–124,647–674`. The higher-cell attachment uses direct matrices. The cover uses lifted matrices and `M₅` uses Chevalley–Eilenberg matrices. The Fox citation has the right scope. |
| 57 | APPLIED AS MEANT | §6 gives the finite scope of the verifiers. The grid check now specifies `n=1,2,3` and cites Theorem 5.4(2c) for the general statement. |
| 61, 68 | APPLIED AS MEANT | Figure 5(a) reads “height, clipped at 6.2”. The caption assigns the clipped formula and denominator floor to (a,b) and the raw `σ` thresholds `0.08, 0.015, 0.002` to (c). It preserves `M=0` at exact zeros. Checked the builder and p. 32. |
| 62 | APPLIED AS MEANT | Accept the single-sentence A1 edit at `RESEARCH_BOARD.md:16`. It states the same rank-drop-point and escaping-ray hypotheses as Theorem 5.4(3–4), with `rₖ ≥ 2`. The abstract and §1 use that scope. §1 defines `r` and states failure above `1/r` on every neighborhood of `y₀`. |
| 69 | APPLIED AS MEANT | Figure 7's caption gives asymptotic log–log slopes 1 and 2 at `t=0`. Only the flat curve is an exact power on the full interval. |
| 70, 71 | APPLIED AS MEANT | Both builders omit PDF dates. All six outputs match the manifest after replay. §6.4 and the guides describe selected checks. The range from Barber's Figure 7 is a quoted input. |
| 23–24, 26, 28, 30–31, 33–41, 43–44, 47–51, 54, 56, 58–59, 63, 66, 72–79, 81, 83, 85–90, 92–93, 95–97 | APPLIED AS MEANT | Prior findings carried forward. The diff preserves the statements previously confirmed in these rows. |

## Remaining items from the prior confirmation

| Item | Verdict | Evidence |
|---|---|---|
| Decisions at APPLIED lines 10–15 and 103–109 | APPLIED AS MEANT | The cut-open comparison stays open. The scope of boundary 2, the LEAN F1 choice, the running-record interpretation and the documented omissions stand. |
| Decision at APPLIED lines 16–17 | APPLIED AS MEANT | The revised wording describes selected assertions. The new Figure 2 completeness assertion closes the interior-level gap. |
| Barber and Farber derivations and scope scan | APPLIED AS MEANT | Remark 3.11 and Remark 2.5 implement the requested changes. The formal deformation comparison retains its original scope. |
| Habegger and Cheng | APPLIED AS MEANT | See §3 open item 1 above. |
| Essential atorality and Kalogirou | APPLIED AS MEANT | Prior finding carried forward. |
| Filiform example | APPLIED AS MEANT | The references and the invariant-model comparison cover the requested changes. |
| No-go overview | APPLIED AS MEANT | See row 62. |
| Verification wording | APPLIED AS MEANT | See row 57 for tested grid sizes. Prior Lean coverage finding carried forward. |
| Guides, board and PDF | APPLIED AS MEANT | The PDF has 50 pages, as recorded in the guides and board. Comparison scope and Barber attribution agree with the manuscript. |
| Figure spot-checks 1–7 | APPLIED AS MEANT | Figures 1, 3 and 6 match their previous PDFs byte for byte. Figures 2, 4, 5 and 7 are covered above. The Figure 4 standalone PDF also matches its previous bytes. |
| Replay | APPLIED AS MEANT | Results below. |

## Bibliography and use

| Entry | Verdict | Evidence |
|---|---|---|
| Malcev (1949) | APPLIED AS MEANT | `13(1):9–32` and the translated title match Math-Net. AMS Translation No. 39 (1951) matches the translation record. Rational structure constants for the simply connected nilpotent group give a cocompact lattice by Malcev's criterion. [Original record](https://www.mathnet.ru/eng/im3161) · [AMS translation record](https://books.google.com/books/about/On_a_Class_of_Homogeneous_Spaces.html?id=RJArAAAAYAAJ) |
| Nomizu (1954) | APPLIED AS MEANT | *Annals of Mathematics* (2), `59(3):531–538`, DOI `10.2307/1969716`. The inclusion of invariant forms in the de Rham complex of the compact nilmanifold is a quasi-isomorphism. A closed invariant representative makes the inclusion a map of the deformations. Its reduction modulo `t` identifies the first Bockstein page and therefore all later pages. The unit rescaling preserves the exponent calculation. [Article](https://www.jstor.org/stable/1969716) · [Issue contents](https://www.jstor.org/stable/i307268) |

Both citations resolve in §2 and appear as [24] and [28] on PDF p. 50. The Nomizu DOI is in the BibTeX source. The `plain` bibliography style omits the DOI in the PDF.

## Replay at 6c7c3d2

| Check | Result |
|---|---|
| Four Python verifiers, `~/mamba/envs/arithscope/bin/python -B` | Spectral 40/40, congruence 26/26, anisotropic 75,835, no-go 2,015. Total 77,916 finite checks. |
| Both figure builders | Six rebuilt PDFs match the committed bytes. |
| `shasum -a 256 -c SHA256SUMS.txt` and `verification/verify_navigation.py` | Paper III 22/22 hashes. Navigation PASS, including 291 local links and 35 legacy plus 31 renewal-v1 hashes. |
| PDF and scratch TeX replay | `qpdf --check` PASS. Clean-directory pdfLaTeX and BibTeX replay gives 50 pages and identical layout-extracted text. The final log has zero LaTeX or package warnings and zero overfull boxes. It has four underfull boxes and an ignored glue-shrinkage diagnostic. The affected pages were legible on inspection. |
| Scope | Round 2 diff, finite replay and the cited comparisons. Lean execution was outside this replay. |
| Scratch | `/Users/akari_hayami_64/plab-figures/paper3-confirm/round2/` |
