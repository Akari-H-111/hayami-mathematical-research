# Paper III confirmation: HOLD

Reviewer `gpt-6.2-sol@codex`. Revision `f6935e66b96bbc6317d8d5124cc24cbb73892823`. Checked diff `1f69162..f6935e6`.

## Publication blockers

| Location | Required correction |
|---|---|
| §3 Remark 3.11, `p3_sec3_congruence.tex:615–622` | For odd N, specify the coset (1/2,1/2) + T²[N] inside T²[2N], disjoint from `T²[N]`. For the even-`N` transfer, explain why the witnesses are nonzero for large `N`. Distinguish Barber's cubic truncation from the manuscript's exact chord root. See derivation below. |
| §2 Remark 2.5, `p3_sec2_spectral.tex:242–248` | State Farber's signed first differential and identify his higher differentials as his own repeated-class operations. Specify $a^{-ξ}$ in the monodromy convention, with `a−1` the parameter at the trivial character. Maintain the open status of the comparison. See source details below. |
| Abstract, main TeX lines 17 and 21 | Add homogeneous Diophantine avoidance to Kronecker-genericity, as in §1 and Paper I's Mahler-law theorem. State that the de Rham comparison here uses a closed smooth manifold with a smooth triangulation. Integration maps from forms to twisted cochains. |
| §1, `p3_sec1_intro.tex:60–61` | Add `n₀ ∣ N` and “sufficiently large” to the grid-window claim. State that cancellation occurs at a comparable scale outside the sufficiently small window. The window's lower-bound proof makes the linear term dominate throughout that window. See §3 lines 502–507, 518–524 and 547–599. |
| §3 open item 1, `p3_sec3_congruence.tex:767–771` | Put absolute-value bars around Cheng's cosine sum. Specify `N ≥ 2`, the count at conductor `2N` for odd `N`, and that exact zeros count as exceptions. Specify that Habegger already bounds the whole grid at nonexceptional primes. |
| Figure 2(a), `build_p3_figures.py:114–129,148,203` and `p3_sec3_congruence.tex:713` | The builder skips `N=3`, and the axis hides levels below 5. Include the missing minimum `g(3)=3`, assert the full level sequence, and show the claimed range. Alternatively, state the displayed range and apply the same range to the completeness assertion. |

## Applied rows

Line numbers in the first column refer to [APPLIED.md](APPLIED.md). Section and script locations refer to the reviewed revision.

| Line | Item | Verdict | Check or correction |
|---:|---|---|---|
| 23 | SOL PID splitting | APPLIED AS MEANT | §2 lines 42, 62 use residue-field rank and sum over all integer degrees. |
| 24 | SOL comparison | APPLIED AS MEANT | §2 lines 174–177 define the lift cocycle. Lines 189 and 371 specify the multiplication-by-`t` Bockstein. |
| 25 | SOL Farber gap | APPLIED AS MEANT | The identification is explicitly open. Correct the new description of Farber's differential and parameter as above. |
| 26 | SOL comparison boundary 1 | APPLIED AS MEANT | §2 lines 226–228 give the two differential types and the gauge/Stokes transfer. |
| 27 | SOL comparison boundary 2 | APPLIED AS MEANT | §2 lines 229–234 use the last lift coefficient and qualify the resemblance to Farber. |
| 28 | SOL cover quantifier | APPLIED AS MEANT | §2 lines 282, 308–313 restrict the estimate to large multiples. The small-level extension is gone. |
| 29 | SOL `X₆` and Fig. 1 | APPLIED AS MEANT | §2 lines 318–328 separate SVD samples from Theorem 3.3 and identify the presentation complex. |
| 30 | SOL Sullivan obstruction | APPLIED AS MEANT | §2 lines 360 and 374–375 give the complex CDGA definition and use CDGA quasi-isomorphisms. |
| 31 | SOL higher-degree witness | APPLIED AS MEANT | §2 lines 391 and 395 give the sphere module and the page-2 operation on the dual class. |
| 32 | SOL Whitehead and filiform | APPLIED AS MEANT | §2 lines 413–420 specify the normalized longitude and invariant deformation. Add sources for the lattice criterion and Nomizu's theorem. |
| 33 | SOL wedge | APPLIED AS MEANT | §2 lines 421–424 give the shared degree-zero target and the degree-`≥2` block splitting. |
| 34 | SOL Theorem 3.2(2) | APPLIED AS MEANT | §3 lines 90–94 exclude the zero vector and give a positive-rank witness and the large-level quantifier. |
| 35 | SOL synopsis | APPLIED AS MEANT | §3 lines 14–16 give the criterion for distinct liminf and limsup exponents. |
| 36 | SOL LMN | APPLIED AS MEANT | §3 lines 284–289 give the positive real, multiplicatively independent scope of the stated version. |
| 37 | SOL `5₂` | APPLIED AS MEANT | §3 line 312 bounds the reported interval to the finite scan. |
| 38 | SOL window attainment | APPLIED AS MEANT | §3 line 510 specifies order attainment. |
| 39 | SOL chord proof | APPLIED AS MEANT | §3 lines 572 and 592 use unoriented lines and Taylor on the derivative. |
| 40 | SOL ray-exponent lemma | APPLIED AS MEANT | §3 lines 633–636 distinguish integer directions at torsion points from real tangents. |
| 41 | SOL separation quantifier | APPLIED AS MEANT | §3 lines 654, 659 and 675–681 give the corrected range. |
| 42 | SOL open item 1 | NOT | §3 line 769 omits absolute value in Cheng's count. Add it and specify where the two results control the grid. |
| 43 | SOL open item 2 | APPLIED AS MEANT | §3 lines 779–781 distinguish limsup and liminf bounds. Habegger with `0<ε<1` leaves infinitely many good primes. |
| 44 | SOL beyond `7/3` | APPLIED AS MEANT | §3 lines 788–789 state the rounding limit of the argument and the information needed to improve it. |
| 45 | SOL Barber attribution | NOT | All requested loci cite Barber. Correct the odd-`N` coset and complete the witness transfer in Remark 3.11. |
| 46 | SOL records and envelopes | APPLIED AS MEANT | Fig. 2(b) uses running record levels, including 17 between 9 and 26. Fig. 4(a) limits the reference curves to convergent directions. |
| 47 | SOL Paper I and II summary | APPLIED AS MEANT | §1 lines 5 and 7 include homogeneous avoidance and positive codimension with a nonempty compact semialgebraic target. |
| 48 | SOL structural questions | APPLIED AS MEANT | §1 lines 17–20 qualify the comparison and preserve the cover formula. |
| 49 | SOL averaging and maximum | APPLIED AS MEANT | §1 lines 25–27 distinguish the orbit, torsion-data averages and the grid maximum. |
| 50 | SOL §2 roadmap | APPLIED AS MEANT | §1 line 41 gives 40 finite exact and numerical checks and names the proved comparison. |
| 51 | SOL §3 roadmap | APPLIED AS MEANT | §1 line 43 gives the large-level bound and describes the finite and Lean checks. |
| 52 | SOL first headline | NOT | The flat-locus scope and attribution are in place. Add the Proposition 3.9 window quantifier at §1 line 60 and distinguish the small window from the cancellation scale at line 61. |
| 53 | SOL first abstract block | NOT | Main TeX line 17 gives Kronecker-genericity alone. Add homogeneous Diophantine avoidance. Farber's identification is explicitly open. Qualify the smooth comparison and state the map direction at line 21. |
| 54 | SOL second abstract block | APPLIED AS MEANT | Main TeX lines 26–30 specify positive generic rank, sufficiently large multiples, the shared flat-locus hypotheses and Barber's precedents. |
| 55 | SOL §2 verification | NOT | The scope sentences are present. At §2 line 402, limit Fox computation to the presentations. The verifier assembles the wedge and higher-cell attachment matrices directly and uses invariant Chevalley–Eilenberg matrices for the closed filiform manifold. |
| 56 | SOL §3 verification | APPLIED AS MEANT | §3 lines 383–384 and 690–705 distinguish screening, exact tests, exhaustive finite enumerations and numerical minima. They give 552 zeros, the observed 46.734, cap 50 and the 20 sampled levels. |
| 57 | SOL verifier limits | APPLIED AS MEANT | §3 line 707 and §6 line 536 exclude general or asymptotic claims from finite verification. |
| 58 | TERRA 1, Lean hypothesis | APPLIED AS MEANT | §6 uses the LEAN F1 text by the recorded conflict decision. |
| 59 | TERRA 2, Fig. 6(a) | APPLIED AS MEANT | Caption, PDF and builder use the capped isotropic formula. Exact rational checks cover the stated breakpoints. |
| 60 | TERRA 3, Fig. 2(a) | APPLIED AS MEANT | The requested domain and marker cue appear. The stated range still needs the builder and axis correction above. |
| 61 | TERRA 4, Fig. 5 | APPLIED AS MEANT | The requested clip, floor and zero-set convention appear. Limit the clipped-height description to panels (a,b). Panel (c) contours raw `σ`. |
| 62 | TERRA Hölder wording | APPLIED AS MEANT | §1 line 85 states failure above `1/r` and gives the attained Heisenberg case. Restore Theorem 5.4's ray hypothesis in the overview, as noted below. |
| 63 | TERRA 37-row audit | APPLIED AS MEANT | CHECK_LEAN compares all 37 theorems with the coverage and manuscript rows. |
| 64 | TERRA Fig. 1 replay | APPLIED AS MEANT | Visual check and two scratch builder runs confirm the stated spectra and direct SVD comparison. |
| 65 | TERRA Fig. 2 marker cue | APPLIED AS MEANT | Dots and crosses match both legends and caption. |
| 66 | TERRA Fig. 3 cap | APPLIED AS MEANT | Builder obtains the actual maximum from `chord_scan()`. The line displays 46.734. The caption gives the sample count and asserted cap. |
| 67 | TERRA Fig. 4 count and band | APPLIED AS MEANT | The extra builder checks the 608 chords and observed maximum. It plots a band of ±46.734 to displayed precision. |
| 68 | TERRA Fig. 5 ridge | APPLIED AS MEANT | A 721 × 141 ray mesh clusters around the zero oval. Checks cover the central near-zero nodes and clipped plateau. The PDF keeps the axes and labels as vectors. |
| 69 | TERRA Fig. 7 inspection | APPLIED AS MEANT | Rendered p. 39 checked against TikZ and pgfplots. Clarify the slope wording noted below. |
| 70 | TERRA deterministic PDF metadata | APPLIED AS MEANT | Both builders omit creation and modification dates. The six standalone PDFs are byte-identical across two local replays and match the manifest. |
| 71 | TERRA builder attribution | APPLIED AS MEANT | §6 lines 568–580 map all six PDFs to the two builders. Restrict the blanket caption assertion at line 581. |
| 72 | LEAN F1 | APPLIED AS MEANT | §5 line 410 restores `0≤s²≤8` and cites `heisS2_le_eight` on the unit torus. |
| 73 | LEAN F2 | APPLIED AS MEANT | §6 line 524 and coverage lines 356–358 limit the identity to the stated proof steps and the Heisenberg transpose. |
| 74 | LEAN F3 | APPLIED AS MEANT | Coverage lines 354–356 and GaugeNoGo lines 18–23 distinguish `FillsWith` from the pseudoinverse cost. The Lean diff is comment-only. |
| 75 | LEAN F4 | APPLIED AS MEANT | §5 line 407 gives the existential diagonal unitaries and sizes. |
| 76 | LEAN F5 | APPLIED AS MEANT | §1 lines 43, 45 and 47 name the supporting modules without assigning all 37 new theorems to §5. |
| 77 | LEAN F6 | APPLIED AS MEANT | §5 line 388 limits the comparison to one character and one direction. |
| 78 | LEAN F7 | APPLIED AS MEANT | §4 line 171 uses “For its Lean counterpart”. |
| 79 | LEAN F8 | APPLIED AS MEANT | Coverage lines 34 and 243–244 fix imports and field scope. The abstract and guide count theorems. |
| 80 | REFS R1 | NOT | All four references appear and are cited. Remark 3.11 and the statement of Cheng's theorem still need the corrections above. |
| 81 | REFS R2(a) | APPLIED AS MEANT | §2 lines 156–161 attribute the cut-open construction to Farber and call the displayed model the formal de Rham deformation. |
| 82 | REFS R2(b) | APPLIED AS MEANT | The abstract, §§1–2, verification section, guides and board preserve the open identification. |
| 83 | REFS R3 | APPLIED AS MEANT | Both DOI corrections match the report. The unused Rynne entry is deleted. |
| 84 | REFS R4 | APPLIED AS MEANT | Fox, Chim–Pink–Ziegler and DGMS are cited for the requested results. The CDGA zigzag defines formality in the text. |
| 85 | REFS R5 | APPLIED AS MEANT | §5 replaces the descriptive labels by I Theorem 3.4 and II Theorems 6.6, 7.1 and 8.1. |
| 86 | REFS R6, “conjectures” | APPLIED AS MEANT | §2 line 5 says “asks whether”. Lines 6 and 222 limit the answer to the displayed models. |
| 87 | REFS R6/N8, fourth question | APPLIED AS MEANT | §1 line 15 gives the requested scope. |
| 88 | REFS uncited entries | APPLIED AS MEANT | All nine listed entries and the unused Farber book are deleted. Wang–Wu is cited. The Coste duplicate year is removed. |
| 89 | REFS Sullivan | APPLIED AS MEANT | §2 line 205 names integration on polynomial forms and cites Theorem 7.1. |
| 90 | REFS Dimitrov–Habegger | APPLIED AS MEANT | §3 lines 772–774 use essential atorality and describe the average. |
| 91 | REFS C-F2 | APPLIED AS MEANT | Remark 2.5 limits Farber's displayed construction to integral classes. |
| 92 | REFS Hatcher | APPLIED AS MEANT | §5 lines 301–303 supply the punctured-surface argument with Proposition 1.26(a). |
| 93 | REFS uncited results | APPLIED AS MEANT | §3 lines 324–326 add Baker for the two transcendence theorems. §2 line 345 gives the cover argument. The knot group argument stays direct. |
| 94 | REFS N1–N3 | NOT | Parity, all-`c` convexity, the 16-point theorem and prior work are addressed. Correct the odd coset, the Barber rounding description and Cheng's absolute value. |
| 95 | REFS N4 | APPLIED AS MEANT | §3 lines 763–764 name Myerson's general `k` and Barber's even-level specialization. The odd-level embedding has conductor `2N`. |
| 96 | REFS N6 | APPLIED AS MEANT | §1 lines 77–80 state the 1D method and cite Wang–Wu for rectangle mass transference. |
| 97 | REFS N7 | APPLIED AS MEANT | §1 lines 17–19 distinguish the problem from the comparison actually proved. |

## Decisions and omissions

| APPLIED.md lines | Decision | Assessment |
|---:|---|---|
| 10–11, 13–14, 103 | Leave the cut-open comparison open and narrow SOL's second boundary. | Sound. The cylinder sketch needs a cochain comparison over the formal parameter, agreement of the resulting Bockstein pages, and a consistent monodromy sign. Pointwise specialization in Farber (6-7) alone supplies none of those identifications over the completed ring. |
| 12 | Use LEAN F1 for the shared F1/TERRA item. | Sound. It includes the proof of the needed numerical hypothesis on the unit torus. |
| 14–15 | Interpret the record issue as Fig. 2(b) and Fig. 4(a). | Sound. Those panels contain the running records and the convergent references, respectively. |
| 16–17 | Rebuild all six standalone figures and replace the Fig. 5 PNG. | Confirmed with the manifest and scratch builds. Correct “every caption number”: the builders assert selected numerical checks and prescribed values. For example, the Barber interval is a fixed external input at `build_p3_extra_figures.py:79,227–230`. The Fig. 2 endpoints assertion at line 148 missed an absent interior level. |
| 104 | Explanatory confirmations in SOL. | Sound. The line-12 note supplies an existence argument. The Paper II and source checks confirm dependencies. |
| 105 | Optional comparison with Barber's data. | Sound. His `f(5,N)` and the restricted `g(N)` measure different minima. |
| 106 | Keep Coste and the checked Baker–Wüstholz restatement. | Sound. Coste Theorem 1.15 supplies the required Nash-arc selection. The cited Chim–Pink–Ziegler Theorem 2 supplies the log-form statement used. |
| 107 | Delete both uncited entries. | Sound. The metadata corrections become moot. |
| 108 | Retain the cited results whose originals the report could not read. | Sound for application of the report. This does not verify those original editions. |
| 109 | Leave TERRA's valid §§4–5 results as written. | Sound. The Lean correction and all figure changes are accounted for separately. |

## Barber, Remark 3.11

- **Identity and direction of inequality.** Write $x=1/5+\alpha$, $z=2/5+\beta$. The translated point is $(1/2-z,1/2-x)$. The identity follows from $\cos(2\pi(1/2-u))=-\cos(2\pi u)$. If $N$ is even, $-1$ is an $N$-th root, so every nonzero $G$ value on $\mathbb T^2[N]$ is admissible for $f(5,N)$ and $g(N)\ge f(5,N)$.
- **Theorem 1 witnesses.** Barber §4 uses $\alpha=a/(5N)$ and $\beta=b/(5N)$ with $a\equiv-N$ and $b\equiv-2N\bmod 5$. Thus $x=(N+a)/(5N)$ and $z=(2N+b)/(5N)$ lie in $\mathbb T[N]$. The translated point belongs to $\mathbb T^2[N]$ exactly when $N$ is even, independently of the witness. For odd $N$ the translate is $(1/2,1/2)+\mathbb T^2[N]=(1/(2N),1/(2N))+\mathbb T^2[N]$. This is a subset of $\mathbb T^2[2N]$. The two cosets agree because $(N-1)/(2N)$ is an integer multiple of $1/N$.
- **Nonzero and every even level.** The witnesses in §4 have $|a|,|b|\asymp N^{1/3}$. Their translates approach $P$ as $O(N^{-2/3})$ and differ from $P$ for large $N$. Paper III's finite torsion-zero list excludes any other torsion zero sufficiently near $P$. This gives $0<|G|\le C N^{-4/3}$ on the even grid for large $N$. Enlarge $C$ over finitely many even levels, using $G(0,0)=3$. This transfer uses the actual witnesses. The inequality between minima has the opposite direction.
- **Theorem 2 rounding.** Barber's §5 first compares the linear and quadratic terms and observes that their cancellation leaves a larger cubic error. The proof finds a positive root of the quadratic numerator of the **cubic** Taylor truncation at real $n\asymp |a|^3$. It rounds to the nearest multiple of 5, then bounds the rounded numerator by $O(a^2)$ and the fourth-order remainder by $O(a^4/n^4)$. Barber also states that Lemma 7 adapts the argument to other residues modulo 5. Rounding to multiples of 10 instead would keep the rounding error bounded and preserve the same power. Paper III rounds the reciprocal of an **exact** second curve intersection.
- **Barber Fig. 7 and §6.** Figure 7 uses multiples of 5 in $46500\le n\le48000$ and cites $z_5(13/n,-21/n)$ for the dip. Its direction in Paper III is $w=(21,-13)$, and $47240$ is in that range. At the representative of order 12 the corresponding change of coordinates is $(1/4-\beta,1/6-\alpha)$ for Barber's $z_{3,\pm i}(\alpha,\beta)$. His §6 proposes this triangle-plus-opposite-pair family using approximants to $\sqrt3/2$. His proposed Theorem 1 analogue calls for a version of Lemma 7. His other symmetric triangle-plus-pair configuration gives the order-3 orbit after the same half-period shift and coordinate symmetries. Describe Fig. 7 as illustrating the dip attributed to the witness, with minima and their logarithms as the plotted quantities.
- **Additions.** The every-large-level statement for the full $F_c$ family uses a different proof from Barber's. The exact chord-root argument covers the 16 torsion zeros with irrational tangents and tracks their orders. At order 10 it recovers Barber's exponent by a variant of his mechanism. At order 12 it proves the Theorem 2 analogue that he proposed. The filling consequence and the ray and flat-locus comparisons follow from the scalar realization, Fourier maximum and the stated distance hypothesis. These contributions support the list at §3 lines 624–627. Parity and the golden direction should be presented as the transfer of Barber's bounds and examples.

Source: Barber, arXiv:2104.15057v2, pp. 7–13, especially Lemma 7, §§4–6 and Fig. 7. [Source](https://arxiv.org/abs/2104.15057v2)

## Farber, Remark 2.5

- **Proved comparison.** At the trivial character and for a nonzero real direction, twisted integration goes from the formal de Rham or polynomial-form complex to the twisted simplicial cochains. The de Rham case uses a closed smooth manifold with a smooth triangulation. A marked simplicial replacement handles a finite CW complex in the polynomial-form case. Stokes gives the chain map, reduction modulo $t$ gives the first Bockstein page, and the finite truncations and inverse limit give the quasi-isomorphism. The $A_{\rm PL}$ page identification with cellular cochains uses the marked chain homotopy equivalence. These arguments do not use Farber's cut-open cone.
- **Farber's statements.** In (5-1), for $v\in H^i(M;k)$ the first differential is $d_1(v)=(-1)^{i+1}v\smile\xi$. The higher differentials in (5-3) and (9-20) use $v$ followed by $r$ copies of $\xi$, with Farber's sign convention. At §2 line 244, give the formula and identify these as the operations in Farber's model. Boundary 2 can retain the comparison of their form.
- **Parameter.** Farber (6-6) uses the cylinder differential with coefficient $\tau$ and (9-19) uses $1+t_{\rm F}$. In (6-7) the specialization $\tau=a$ has monodromy $a^{-\langle\xi,\gamma\rangle}$. At the trivial character the parameter is $t_{\rm F}=\tau-1$. A future comparison can complete there and set $\tau=a$ to the exponential that matches the cellular convention. For target monodromy $e^{2\pi i t\langle\xi,\gamma\rangle}$ take $t_{\rm F}=e^{-2\pi i t}-1$. The inverse-monodromy convention gives the opposite sign. The comparison must also transport the deformation pages. Phrase a filtered quasi-isomorphism over $\mathbb C[[t]]$ as a sufficient way to establish the identification.
- **Scope scan.** The abstract, introduction, §§2 and 6, root README, Paper III guide, series guide and board do not claim the cut-open identification. The paper PDF agrees. The language about answering Paper II is scoped to the formal deformations.

Source: Farber, arXiv:math/9811173v1, §§5.1, 6.3, 9.1 and 9.3–9.4. [Source](https://arxiv.org/abs/math/9811173v1)

## Other changed claims and verification text

- **Habegger and Cheng.** Habegger Theorem 7 accepts the complex coefficient vector $(-1,1,1,1,1)$ and counts primes at most $T$ with a nonzero sum below the threshold. For any fixed $\epsilon>0$ it gives constants $c,\lambda$ and at most $cT^\epsilon$ exceptions. Cheng Theorem 2.1 bounds the count where $|1+2\cos(2\pi x)+2\cos(2\pi y)|<\exp(-C(\log(2N))^{13})$ by $A(\log(2N))^{11}$, including zeros. For odd $N$ the translated grid injects into the $2N$ grid, giving threshold $\exp(-C(\log(4N))^{13})$ and bound $A(\log(4N))^{11}$. The signed inequality includes a neighborhood of $(1/2,1/2)$, where the sum is negative, and hence order $N^2$ grid points. At even levels Cheng's bound applies at $N$ itself. [Habegger](https://arxiv.org/abs/1608.04547) · [Cheng](https://arxiv.org/abs/2610.27231)
- **Essential atorality.** For $c=1$ the discriminant of the quadratic in $t_2$ is $(1-t_1-t_1^{-1})^2-4$. It has four simple zeros in $\mathbb C^*$, given by $t_1+t_1^{-1}=3,-1$. Thus the curve is irreducible. The infinite real oval is Zariski dense in it, and strict curvature excludes a torsion coset. The addition at §3 lines 772–774 follows. Kalogirou's Theorem 2 gives upper bounds for $f(k,N)$, as cited. [Dimitrov–Habegger](https://arxiv.org/abs/1909.06051) · [Kalogirou](https://arxiv.org/abs/2607.06098)
- **Filiform example.** Rational structure constants give a lattice by Malcev's criterion. A closed invariant representative deforms the inclusion of invariant forms into all forms. Nomizu gives the quasi-isomorphism modulo $t$, and that suffices for the subsequent Bockstein pages. Add both references at §2 lines 417–419. The computed exponents use the invariant complex and a unit rescaling of the parameter.
- **No-go overview.** Tie §1 lines 84–85, abstract line 33 and the board's A1 entry to $y_0\in\mathcal D_k$ and a ray through $y_0$ that is not contained in $\mathcal D_k$, as in Theorem 5.4(3–4). The changed inverse-Hölder sentence fixes the endpoint wording. A version for contained rays would need a separate continuity argument at non-isolated rank-drop points.
- **Verification wording.** At §6 line 559 specify tested grid sizes $n=1,2,3$. The general grid statement follows from the surface argument, and the exact test only instantiates those sizes. In the coverage guide the 126-theorem count and December 5 Lean replay are supported by the prior audit record and the comment-only diff. This confirmation did not run Lean independently.
- **Scope of surrounding changes.** The revised comparison and Barber credit in the root and Paper III guides and the board agree with the scoped manuscript claims, subject to the corrections above. The PDF page count is 49. The “zero TeX warnings / overfull boxes” claim was inherited. This review rendered the committed PDF and did not rerun TeX.

## Figure spot-check

| Figure / PDF page | Result |
|---|---|
| 1 / 13 | The base exponents, two quadratic collapses and 12 singular values agree with the caption. The builder compares direct 18 × 12 SVD against the six Fourier blocks at 41 sampled characters. Presentation-complex label present. |
| 2 / 26 | Both marker groups and the running-record legend match. Independent half-grid enumeration with the classified exact zeros excluded agrees at every level returned by the builder (1,998 levels, maximum absolute difference $2.3\cdot10^{-16}$). At $N=3$ the pairwise values are $3,0,-3$. The builder's candidate minimum is zero for every target row and its early exit discards the level before it checks neighbors. Apply the range fix above. |
| 3 / 27 | The left panel shows the three orbits with counts 4, 8, 8 and the stated tangents. The right panel distinguishes the two bases. The reference line corresponds to the separate 608-chord scan, whose observed maximum is 46.733532 to six decimals. |
| 4 / 27 | Builder replay gives $N=47240$, $w=(21,-13)$, crossing 24.68, $s^*/s_0=1.000489$ and rescaled absolute value 15.2934. The signed panel and ±46.734 band match. Panel (a) sends 68,776 lattice values to the axes, of which 64,567 are above the displayed upper limit of $10^2$. Disclose this clipping in the caption. |
| 5 / 31 | The continuous clipped ridge, map and local contour levels match the source. The relief's vertical label $\ln(1+M)$ overstates the data on and near the ridge. Use a clipped-height label. Apply the clipped expression only to panels (a,b). Panel (c) uses the raw $\sigma$ thresholds 0.08, 0.015 and 0.002. |
| 6 / 34 | The isotropic cap and the $\ell=2,3$ transitions match the plotted formulas and the exact builder checks. The shell profiles increase, stay flat and decrease for $\alpha=2,3,5$. |
| 7 / 39 | The dual graph panels and the three Heisenberg curves agree with the TikZ and pgfplots source. In the caption, call 1 and 2 the asymptotic log–log slopes at $t=0$. Only the plotted flat distance is an exact power on the whole interval. |

## Replay

| Check | Result |
|---|---|
| Python, arithscope with -B | Spectral 40/40, congruence 26/26, anisotropic 75,835, no-go 2,015. Total 77,916. |
| Figure builders | Both run twice from scratch copies. All six PDF pairs match byte for byte and match the six committed PDFs. |
| PDF inspection | Six standalone figures and manuscript pp. 13, 26–27, 31, 34 and 39 rendered to PNG on the internal disk. Figures 1–2 were also checked in grayscale. Barber's Fig. 7 was checked against the source PDF. |
| Integrity | Paper III manifest 22/22. Navigation verifies 291 links and the 35 legacy and 31 renewal-v1 hashes. |
| Scratch | /Users/akari_hayami_64/plab-figures/paper3-confirm/ |
