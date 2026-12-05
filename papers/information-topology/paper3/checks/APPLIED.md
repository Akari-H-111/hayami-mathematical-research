# Paper III: corrections applied from the four checks

Applier: `claude-opus-5.5-p3fix@claude-code`, 2026-12-05, branch `research/paper3-fixes`.
Reports: `CHECK_SOL.md` (SOL), `CHECK_TERRA.md` (TERRA), `CHECK_LEAN.md` (LEAN), `CHECK_REFERENCES.md` (REFS).
Paths are relative to `papers/information-topology/paper3/` unless they start with `companions/`.
Line numbers refer to the files as committed with this record.

## Decisions

- **Farber.** The identification with Farber's cut-open model is stated as *not established* (Remark 2.5),
  and "settles"/"resolve completely" language is removed. Reason: see the first row of "Not applied".
- **Conflicts.** TERRA item 1 and LEAN F1 give two texts for the same bullet; LEAN F1 is used, as instructed.
  SOL's boundary-2 sentence presupposes the Farber identification, while REFS R2(b) calls that identification a
  gap; the narrower reading is used. The task's "Fig. 3(a)/(b) running record levels" is SOL's record-claim item,
  which concerns Fig. 2(b) (legend) and Fig. 4 (envelopes); it was applied there.
- **Figures.** All six figure files were rebuilt. Fig. 5 is now a PDF (the PNG is removed; the manifest still has
  22 entries). Both builders assert selected caption numbers (wording corrected in round 2) and write no creation date; two rebuilds give the same bytes.

## Applied

| Report | Item | Verdict | What changed | Where |
|---|---|---|---|---|
| SOL | §2 36–77 PID splitting | VALID WITH A FIX | Multiplicity is `rank_{R/(t)}(D_{k+1} mod t)`; the direct sum runs over `k ∈ ℤ`. | `sections/p3_sec2_spectral.tex:42`, `sections/p3_sec2_spectral.tex:62` |
| SOL | §2 173–212 comparison | VALID WITH A FIX | Cocycle `φ(e)=⟨ξ,g_e⟩` defined through chosen vertex lifts; pages named "Bockstein pages for multiplication by t" (Prop. 2.4(3) and proof of Thm. 2.9). | `sections/p3_sec2_spectral.tex:176`, `sections/p3_sec2_spectral.tex:189`, `sections/p3_sec2_spectral.tex:371` |
| SOL | §2 154–157, 214–215 Farber identification | GAP | **Decision: not established.** Comparison is stated for the formal de Rham and polynomial-form deformations only; "resolve completely"/"settles" removed; new Remark 2.5 says what a comparison with Farber's cut-open model would need. SOL's proposed paragraph (cut-open mapping cone) was not added as a proof. Attribution at line 157 corrected. | `sections/p3_sec2_spectral.tex:6`, `sections/p3_sec2_spectral.tex:161`, `sections/p3_sec2_spectral.tex:222`, `sections/p3_sec2_spectral.tex:241` |
| SOL | §2 216–218 boundary 1 | VALID WITH A FIX | Replaced by SOL's three sentences. | `sections/p3_sec2_spectral.tex:226` |
| SOL | §2 219–221 boundary 2 | VALID WITH A FIX | SOL's sentence applied, narrowed: it says the operation *has the form* of Farber's Massey operations and that the two spectral sequences are not proved equal (SOL's wording presupposed the Farber identification; R2(b) is the narrower report). | `sections/p3_sec2_spectral.tex:230`, `sections/p3_sec2_spectral.tex:232` |
| SOL | §2 243–292 cover theorem item 2 | BROKEN | "for all sufficiently large N divisible by n₀"; the sentence "Adjusting c>0 covers the finitely many smaller multiples" deleted. | `sections/p3_sec2_spectral.tex:282` |
| SOL | §2 294–313 X₆ and Fig. 1 | VALID WITH A FIX | Line 296 replaced (normalized SVD samples; ≍N² from Thm. 3.3 for large N); caption and axis label say "presentation complex X". | `sections/p3_sec2_spectral.tex:318`, `sections/p3_sec2_spectral.tex:326`, `scripts/build_p3_extra_figures.py:179` |
| SOL | §2 333–361 Sullivan obstruction | VALID WITH A FIX | "commutative differential graded algebra" and "CDGA"; formality over ℂ defined in the text (R4). | `sections/p3_sec2_spectral.tex:374`, `sections/p3_sec2_spectral.tex:360` |
| SOL | §2 363–368 higher-degree witness | VALID WITH A FIX | Attachment module and the Massey-operation wording replaced. | `sections/p3_sec2_spectral.tex:391`, `sections/p3_sec2_spectral.tex:395` |
| SOL | §2 381–383 Whitehead, filiform | VALID WITH A FIX | Normalized longitude `wa^{-1}` identified; Nomizu/invariant-model sentences added; "Chevalley–Eilenberg Farber complex" renamed "deformation complex". | `sections/p3_sec2_spectral.tex:413`, `sections/p3_sec2_spectral.tex:418` |
| SOL | §2 384–385 wedge | VALID WITH A FIX | Replaced by SOL's text (block diagonal for j≥2; common target of D₁). | `sections/p3_sec2_spectral.tex:421` |
| SOL | §3 76–157 Thm 3.2 item 2 | VALID WITH A FIX | `ξ ∈ ℤ^d∖{0}`; witness of positive ray rank and "sufficiently large multiples" added. | `sections/p3_sec3_congruence.tex:90`, `sections/p3_sec3_congruence.tex:92` |
| SOL | §3 12–15 synopsis | BROKEN | Oscillation stated exactly: `max r_θ μ(θ) > h_c`. (SOL's note on line 12 is a justification, no text change.) | `sections/p3_sec3_congruence.tex:15` |
| SOL | §3 278–287 LMN remark | VALID WITH A FIX | "In the formulation of their Corollary 2, for multiplicatively independent positive real algebraic numbers". | `sections/p3_sec3_congruence.tex:284` |
| SOL | §3 289–324 5₂ example | VALID WITH A FIX | "in this finite scan". | `sections/p3_sec3_congruence.tex:312` |
| SOL | §3 494–540 windows | VALID WITH A FIX | "The N^{-2} order is attained". | `sections/p3_sec3_congruence.tex:510` |
| SOL | §3 542–603 chord theorem | VALID WITH A FIX | Line 567 (unoriented lines) and line 587 (Taylor applied to f_w′) replaced. | `sections/p3_sec3_congruence.tex:572`, `sections/p3_sec3_congruence.tex:592` |
| SOL | §3 609–623 ray-exponent lemma | VALID WITH A FIX | "Among torsion base points and nonzero integer directions …"; note on real irrational tangents. | `sections/p3_sec3_congruence.tex:634` |
| SOL | §3 625–658 separation item 1 | BROKEN | Lower bound along all sufficiently large multiples of n₀ (statement and proof); "every sufficiently large level". | `sections/p3_sec3_congruence.tex:654`, `sections/p3_sec3_congruence.tex:659`, `sections/p3_sec3_congruence.tex:679` |
| SOL | §3 723–728 open item 1 | VALID WITH A FIX | SOL's text plus Habegger Thm 7, Cheng Thm 2.1 (with the half-period shift and the 2N-grid for odd N), "essentially atoral" (R-refs §2.2). | `sections/p3_sec3_congruence.tex:762`, `sections/p3_sec3_congruence.tex:767` |
| SOL | §3 729–734 open item 2 | VALID WITH A FIX | Line 733 replaced. | `sections/p3_sec3_congruence.tex:779` |
| SOL | §3 739–742 open item 4 | GAP | Replaced by "The rounding argument gives 7/3 …". | `sections/p3_sec3_congruence.tex:788` |
| SOL | Prior work and novelty (Barber) | BROKEN (omission) | Barber cited in abstract, §1 headline 1 and Table 1, §3 (convexity, chord intro, new Remark 3.11 with the parity/coset statement and the three additions), Fig. 4 caption. | `paper3_congruence_anisotropic_filling.tex:30`, `sections/p3_sec1_intro.tex:62`, `sections/p3_sec3_congruence.tex:612`, `sections/p3_sec3_congruence.tex:466`, `sections/p3_sec3_congruence.tex:738` |
| SOL | Figure record claim 684–687 | BROKEN | Fig. 2(b) legend "Running record levels"; caption says records need not be convergents (17 between 9 and 26) and convergent denominators give quadratic growth; Fig. 4 envelopes qualified as comparisons along the plotted convergent directions. The task's "Fig. 3(a)/(b)" refers to these loci (no record legend exists in Fig. 3). | `sections/p3_sec3_congruence.tex:717`, `scripts/build_p3_figures.py:210`, `sections/p3_sec3_congruence.tex:740` |
| SOL | §1 intro 4–7 | VALID WITH A FIX | Paper I clause and Paper II target hypothesis. | `sections/p3_sec1_intro.tex:5`, `sections/p3_sec1_intro.tex:7` |
| SOL | §1 intro 9–19 | VALID WITH A FIX | "resolves" → "addresses"; Farber qualified. | `sections/p3_sec1_intro.tex:17` |
| SOL | §1 intro 21–23 | VALID WITH A FIX | Line 22 replaced by SOL's three sentences. | `sections/p3_sec1_intro.tex:25` |
| SOL | §1 roadmap 36 | VALID WITH A FIX | "40 finite exact and numerical checks"; comparison renamed. | `sections/p3_sec1_intro.tex:41` |
| SOL | §1 roadmap 38 | VALID WITH A FIX | "strict convexity and N^{4m/3} at every sufficiently large level"; SOL's verification cell. | `sections/p3_sec1_intro.tex:43` |
| SOL | §1 headline 1, 49–60 | VALID WITH A FIX | Line 54 window sentence; line 60 flat loci specified; Barber attribution. | `sections/p3_sec1_intro.tex:60`, `sections/p3_sec1_intro.tex:70` |
| SOL | Abstract 17–23 | VALID WITH A FIX | Averaging orbit qualified; formal de Rham model distinguished from Farber's cut-open construction. | `paper3_congruence_anisotropic_filling.tex:17`, `paper3_congruence_anisotropic_filling.tex:22` |
| SOL | Abstract 24–27 | VALID WITH A FIX | "integer torsion ray of positive generic rank", "all sufficiently large multiples", flat comparison qualified, Barber cited, "unconditional" removed. | `paper3_congruence_anisotropic_filling.tex:26`, `paper3_congruence_anisotropic_filling.tex:29` |
| SOL | Verification text, §2 372–373 | FIX | SOL's text; scope sentence (no proof of dictionary, quasi-isomorphism or formality; no PL integration). | `sections/p3_sec2_spectral.tex:400`, `sections/p3_sec2_spectral.tex:404` |
| SOL | Verification text, §3 380, 666–678 | FIX | Screen-then-exact wording, 552 certified zeros, exhaustive Φ₃₀/Φ₆₀ enumerations, numerical gap/norm, no certified interval for g(N), "observed maximum 46.734, asserted cap 50", explicit window levels. | `sections/p3_sec3_congruence.tex:383`, `sections/p3_sec3_congruence.tex:692`, `sections/p3_sec3_congruence.tex:703`, `sections/p3_sec3_congruence.tex:704` |
| SOL | Verification text, what is not established | FIX | Sentence added in §3.7 and §6.3. | `sections/p3_sec3_congruence.tex:707`, `sections/p3_sec5_nogo_and_lean.tex:536` |
| TERRA | 1 Lean statement sec5:408 | VALID WITH A FIX | Applied with CHECK_LEAN F1's text (adds `heisS2_le_eight`), as instructed. | `sections/p3_sec5_nogo_and_lean.tex:410` |
| TERRA | 2 Fig. 6(a) | VALID WITH A FIX | `min{2, 1+2/(1+α)}` in caption and legend; the cap and both transitions are asserted exactly. | `sections/p3_sec4_anisotropic.tex:505`, `scripts/build_p3_figures.py:490` |
| TERRA | 3 Fig. 2(a) caption | VALID WITH A FIX | Terra's opening; second cue added (dots for 3∤N, crosses for 3|N). | `sections/p3_sec3_congruence.tex:713`, `scripts/build_p3_figures.py:187` |
| TERRA | 4 Fig. 5 caption | VALID WITH A FIX | Terra's sentence (clipped display, floor 10⁻¹², M=0 at zeros). | `sections/p3_sec4_anisotropic.tex:227` |
| TERRA | §5 intro claim (Hölder) | VALID WITH A FIX | "the inverse estimate d_T ≤ Cδ^θ fails for every θ > 1/r". | `sections/p3_sec1_intro.tex:85` |
| TERRA | Verification: 37-row Lean audit OPEN | OPEN | Closed by CHECK_LEAN (no paper change from this item). | — |
| TERRA | Fig. 1 visual replay OPEN | OPEN | Rebuilt and inspected in colour and grey; numbers asserted by the builder. | `scripts/build_p3_extra_figures.py:128` |
| TERRA | Fig. 2 tone-only groups | known issue | Marker cue added (see item 3). | `scripts/build_p3_figures.py:186` |
| TERRA | Fig. 3 cap 46.0 vs 46.8 | known issue | Line drawn at the verifier's observed maximum 46.734 (608 chords; asserted cap 50), computed by importing `chord_scan()`; caption says where it comes from. | `scripts/build_p3_figures.py:232`, `sections/p3_sec3_congruence.tex:729`, `scripts/verify_p3_congruence.py:334` |
| TERRA | Fig. 4 608 quoted, not asserted | OPEN | Builder now runs `chord_scan()` and asserts 608 chords and 46.734; band ±46.734. | `scripts/build_p3_extra_figures.py:224`, `sections/p3_sec3_congruence.tex:749` |
| TERRA | Fig. 5 coarse ridge | known issue | Surface on a ray mesh with a node on G=0 on every ray and geometric clustering; vector PDF with rasterized surface (283 KB) replaces the 821 KB PNG; ridge resolution asserted. | `scripts/build_p3_figures.py:354`, `sections/p3_sec4_anisotropic.tex:226` |
| TERRA | Fig. 7 visual inspection OPEN | OPEN | Inspected in the rebuilt PDF (p. 39); no change needed. | — |
| TERRA | Build: PDF creation date | known issue | `metadata={"CreationDate": None, "ModDate": None}` in both builders; two rebuilds give identical hashes. | `scripts/build_p3_figures.py:44` |
| TERRA | Build: §6.4 builder attribution | known issue | §6.4 lists both builders and the figure each function writes. | `sections/p3_sec5_nogo_and_lean.tex:568` |
| LEAN | F1 sec5:408 | FIX (blocks) | CHECK_LEAN's replacement bullet. | `sections/p3_sec5_nogo_and_lean.tex:410` |
| LEAN | F2 sec5:522 and coverage | FIX | Replacement sentences in the paper and in LEAN_COVERAGE.md. | `sections/p3_sec5_nogo_and_lean.tex:524`, `companions/lean/information-topology/LEAN_COVERAGE.md:356` |
| LEAN | F3 coverage and GaugeNoGo docstring | FIX | Coverage sentence replaced; module docstring reworded (comment only); `verify_lean.py` rerun: PASS, 126 theorems, 13 modules. | `companions/lean/information-topology/LEAN_COVERAGE.md:354`, `companions/lean/information-topology/InfoTop/GaugeNoGo.lean:23` |
| LEAN | F4 sec5:405 | wording | "for every y there are diagonal unitaries U (2×2) and V (1×1)". | `sections/p3_sec5_nogo_and_lean.tex:407` |
| LEAN | F5 sec1:42 (and rows 38, 40) | wording | Cells name `GaugeNoGo`, `HeisenbergSpectrum` and `CurvedLocus`; column widened (no overfull box). | `sections/p3_sec1_intro.tex:47`, `sections/p3_sec1_intro.tex:45` |
| LEAN | F6 sec5:386 | optional | "at one character and in one direction". | `sections/p3_sec5_nogo_and_lean.tex:388` |
| LEAN | F7 sec4:171 | wording | "For its Lean counterpart". | `sections/p3_sec4_anisotropic.tex:171` |
| LEAN | F8 coverage:243, main:31, README:55, coverage:34 | wording | Field exception added; "declarations" → "theorems" (abstract says "37 theorems added"); README "126 theorems"; import sentence corrected. | `companions/lean/information-topology/LEAN_COVERAGE.md:243`, `paper3_congruence_anisotropic_filling.tex:34`, `README.md:55`, `companions/lean/information-topology/LEAN_COVERAGE.md:34` |
| REFS | R1 Barber and related work | blocks | Barber, Cheng, Habegger, Kalogirou added and cited; relation stated (Remark 3.11, open item 1, abstract, §1). | `paper3_references.bib:259`, `paper3_references.bib:271`, `paper3_references.bib:313`, `paper3_references.bib:325` |
| REFS | R2(a) C-F1 attribution | UNSUPPORTED | `d+2πitω∧` now called the formal de Rham deformation, not Farber's; Farber cited for his cut-open construction only. | `sections/p3_sec2_spectral.tex:157` |
| REFS | R2(b) gap behind "settles" | GAP | Not established (see SOL §2 154–157); "settles"/"resolve" removed everywhere (abstract, §1, §2, README, board). | `sections/p3_sec2_spectral.tex:241` |
| REFS | R3 wrong DOIs | FIX | farber-2001 → 10.1016/S0040-9383(99)00059-2; myerson-1986 → …11971853; rynne-1998 deleted (uncited). | `paper3_references.bib:85`, `paper3_references.bib:192` |
| REFS | R4 tools without sources | FIX | Fox (1953) replaces Hatcher for Fox derivatives; Chim–Pink–Ziegler added; DGMS cited for Kähler formality (with DPS §2.3 and Sullivan for 1-formality); formality over ℂ defined in the text, so the zigzag definition is not attributed to DGMS (not read). | `sections/p3_sec2_spectral.tex:402`, `sections/p3_sec3_congruence.tex:247`, `sections/p3_sec2_spectral.tex:346` |
| REFS | R5 theorem labels | FIX | Paper I Thm 3.4; Paper II Thms 6.6, 7.1, 8.1. | `sections/p3_sec5_nogo_and_lean.tex:334` |
| REFS | R6 / sec2:5 "conjectures" | FIX | "asks whether"; "answers the question". | `sections/p3_sec2_spectral.tex:5` |
| REFS | R6 / N8 sec1:15 fourth problem | UNSUPPORTED | "A fourth question, which Papers I and II did not address, …". | `sections/p3_sec1_intro.tex:15` |
| REFS | §1 uncited entries | recommendation | All 9 uncited entries deleted (beresnevich-velani-slicing, binyamini-novikov, bovey-dodson, budur-wang-2015, conway-jones-1976, kurdyka-spodzieja-szlachcinska, lott-1992, rynne-1998, wang-2016); wang-wu-2021 now cited (N6); farber-2004 (unreadable, used for nothing checkable) uncited and deleted; coste duplicate year removed. | `paper3_references.bib:48` |
| REFS | §2.2 Sullivan wording | FIX | "integration map on polynomial forms [Thm 7.1]". | `sections/p3_sec2_spectral.tex:205` |
| REFS | §2.2 Dimitrov–Habegger "toral" | FIX | "not essentially atoral in the sense of [DH, §1.1] …"; equidistribution caveat. | `sections/p3_sec3_congruence.tex:773` |
| REFS | §2.2 C-F2 integral ξ | scope | Remark 2.5: Farber's construction is for integral ξ; real ξ uses only the deformations of this paper. | `sections/p3_sec2_spectral.tex:248` |
| REFS | §2.2 Hatcher sec5:301 | FIX | `[Proposition 1.26(a)]{hatcher}` with the extra sentence. | `sections/p3_sec5_nogo_and_lean.tex:303` |
| REFS | §2.2 uncited results (a) Roth, (b) Gelfond–Schneider, (d) Kähler covers | not blocking | (a), (b) cite Baker, *Transcendental Number Theory* (1975); (d) one-line reason (pullback of the Kähler form). (c) knot groups: argued directly in the text; unchanged. | `sections/p3_sec3_congruence.tex:324`, `sections/p3_sec2_spectral.tex:345` |
| REFS | §3 N1–N3 | related / incomplete | Remark 3.11 (parity: Barber's Theorem 1 witnesses lie on T²[N] exactly for even N, checked numerically for n<400; F_c family; sixteen points with credit to Barber §6), open item 1 (Habegger, Cheng). | `sections/p3_sec3_congruence.tex:619` |
| REFS | §3 N4 Myerson | SUPPORTED + note | "sum of k roots"; k=5 is Barber's case. | `sections/p3_sec3_congruence.tex:764` |
| REFS | §3 N6 Wang–Wu | method claim | Headline reworded; Wang–Wu cited for the rectangle principle that the proof does not use. | `sections/p3_sec1_intro.tex:80` |
| REFS | §3 N7 "resolves" | see R2 | Weakened (see above). | `sections/p3_sec1_intro.tex:17` |

## Not applied

| Report | Item | Why |
|---|---|---|
| SOL | Farber identification paragraph ("For the Farber identification, add …") | Not added as a proof: it is a sketch ("by the cylinder gluing construction"), CHECK_REFERENCES R2(b) records the same point as a gap, and rule 5 picks the narrower report. Writing it as a proof needs a filtered quasi-isomorphism over ℂ[[t]] from Farber's cut-open cone (9-19) to the local-system complex, a k[t]-versus-ℂ[[t]] Bockstein comparison and the sign convention of his (6-7) (`a^{-ξ}`); that is new mathematics. The identification is stated as not established (Remark 2.5). |
| SOL | §2 line 12 note; Paper II dependency; Sources for §3 | Confirmations, no text change requested. |
| REFS | N5 (compare record exponent with Barber's table) | Optional comparison, not a fix. |
| REFS | Coste: a textbook would be stronger; Baker–Wüstholz book as primary reference | Suggestions; the cited sources were checked by the reports and are kept. |
| REFS | binyamini-novikov publication data; wang-2016 key | Moot: both entries were uncited and are deleted. |
| REFS | UNREADABLE items (Baker–Wüstholz original, LMN, Laurent, Mann, Mirsky, Titchmarsh 2nd ed.) | No fix requested; nothing changed. |
| TERRA | VALID rows of §§4–5 | No change requested. |

## Round 2

Applier: `claude-opus-5.5-p3fix@claude-code`, 2026-12-05. Report: `CONFIRM_SOL.md` (verdict HOLD). Above this section,
only line 17 changed (reworded in place), so CONFIRM_SOL's line references into this file still hold. `file:line` refers to the files as
committed with this section; `RESEARCH_BOARD.md` is at the repository root. Sol's derivations were checked before use: Barber (arXiv:2104.15057v2) §§4–6, Lemma 7 and
Fig. 7; Farber (math/9811173v1) (5-1), (5-3), (6-6), (6-7), (9-19), (9-20); Cheng Theorem 2.1. A scratch script checked
in exact rationals that Barber's Theorem 1 witnesses land on `T²[N]` exactly for even `N`, and on
`(1/2,1/2)+T²[N] = (1/(2N),1/(2N))+T²[N] ⊂ T²[2N]` for odd `N` (5 ≤ N < 3000). It also checked the identities
`G(P+(−β,−α)) = −z₅`, `G(1/4−β,1/6−α) = −z_{3,±i}`, `G(−β,1/3−α) = −z_{3,±1}`, and the value 15.2934 at `N = 47240`. The script is kept at
`/Users/akari_hayami_64/plab-figures/paper3-fix/r2/check_barber.py` (run with the arithscope Python, `-I -B`).
Rows of CONFIRM_SOL marked APPLIED AS MEANT with no requested correction have no line here.

| CONFIRM_SOL item | What changed | Where |
|---|---|---|
| Blocker: Remark 3.11 (Barber) | Odd-`N` coset `(1/2,1/2)+T²[N] = (1/(2N),1/(2N))+T²[N] ⊂ T²[2N]`, disjoint from `T²[N]`. Nonzero witnesses at large even `N`: `|a|,|b| ≍ N^{1/3}`, translate within `O(N^{−2/3})` of `P`, Mann list, then `g(N) ≤ 3` for small even levels. Barber's cubic truncation, quadratic numerator, root `n₀ ≍ |a|³`, rounding to `5ℤ`, `O(a²)` and `O(a⁴/n⁴)`, versus the exact chord root. Parity and the golden direction framed as a transfer of his bounds and examples. | `sections/p3_sec3_congruence.tex:612`, `:624`, `:627`, `:633`, `:649` |
| Blocker: Remark 2.5 (Farber) | `d₁(v) = (−1)^{i+1} v ⌣ ξ` (5-1); higher `d_r = (−1)^{i+1}⟨v,ξ,…,ξ⟩` as operations in his own model, (5-3), (9-20); `τ = a` gives `a^{−ξ}` (6-7); `t_F = a − 1` at the trivial character (9-19); `t_F = e^{−2πit} − 1` for monodromy `e^{2πit⟨ξ,γ⟩}`, opposite sign for the inverse convention; filtered quasi-isomorphism over `ℂ[[t]]` named as one sufficient way, which also carries the pages (Prop. 2.4(2)). Comparison stays open. | `sections/p3_sec2_spectral.tex:245`, `:246`, `:252`, `:255` |
| Blocker: abstract | Homogeneous Diophantine avoidance added; closed smooth manifold with smooth triangulation; integration maps forms → twisted cochains; `A_PL` on a simplicial replacement. | `paper3_congruence_anisotropic_filling.tex:17`, `:21` |
| Blocker: §1 window | `n₀ ∣ N`, "sufficiently large `N`", "sufficiently small window" (Prop. 3.9); the linear term dominates in the window; cancellation at lattice distance comparable to `N^{1/3}` outside it. Matching sentence at the start of §3.5. | `sections/p3_sec1_intro.tex:60`, `:62`; `sections/p3_sec3_congruence.tex:476` |
| Blocker: open item 1 (Cheng) | Absolute value bars, `N ≥ 2`, exact zeros counted, conductor `2N` with `log 4N` for odd `N`, even `N` at `N`; Habegger "for each fixed ε" and controls the whole grid at nonexceptional primes (checked against Theorem 7 in arXiv:1608.04547v1, HTML version); the sentence about the whole grid being uncontrolled replaced. | `sections/p3_sec3_congruence.tex:802`, `:803`, `:807`, `:808` |
| Blocker: Fig. 2(a), `N = 3` | Builder enumerates the whole half grid at every level, removes the classified zeros by exact membership, and asserts the full sequence `2,…,2000`, `g(2) = 1`, `g(3) = 3` (brute force), and that the axes contain every point; x-axis from 1.8. Caption says every level is plotted. | `scripts/build_p3_figures.py:101`, `:144`, `:205`; `sections/p3_sec3_congruence.tex:744` |
| NOT row 42 (open item 1) | See the Cheng blocker. | `sections/p3_sec3_congruence.tex:803` |
| NOT row 45 (Barber attribution) | See the Remark 3.11 blocker. | `sections/p3_sec3_congruence.tex:624` |
| NOT row 52 (first headline) | See the §1 window blocker. | `sections/p3_sec1_intro.tex:60` |
| NOT row 53 (first abstract block) | See the abstract blocker. | `paper3_congruence_anisotropic_filling.tex:17` |
| NOT row 55 (§2 verification) | Fox only for the presentation complexes; direct matrices for `(T²∨S³)∪e⁴`; lifted matrices for `X₆`; invariant Chevalley–Eilenberg matrices for `M₅`. **Deviation:** Sol lists the wedge among the directly assembled complexes; `heis_vee_t2` is a presentation and goes through `presentation_complex` (Fox), so the text says that. Sol's "wedge" fits `T²∨S³`, which is now named. | `sections/p3_sec2_spectral.tex:412` |
| NOT row 80 (REFS R1) | See the Barber and Cheng blockers. | `sections/p3_sec3_congruence.tex:612` |
| NOT row 94 (REFS N1–N3) | Odd coset, Barber's rounding and Cheng's absolute value: see the blockers. | `sections/p3_sec3_congruence.tex:633` |
| Row 25 (Farber gap) | See the Remark 2.5 blocker; boundary 2 now compares only the form of `⟨x₀,ξ,…,ξ⟩` and points to Remark 2.5. | `sections/p3_sec2_spectral.tex:231` |
| Row 32 / filiform | Malcev's criterion and Nomizu's theorem cited (entries checked against MathNet and the Annals DOI); closed invariant representative; mod-`t` quasi-isomorphism carries the later pages; unit rescaling of the parameter. | `sections/p3_sec2_spectral.tex:431`, `:435`; `paper3_references.bib:334`, `:346` |
| Row 60 (TERRA 3) | See the Fig. 2(a) blocker. | `scripts/build_p3_figures.py:144` |
| Row 61 / Fig. 5 | z-label is now "height, clipped at 6.2" (a `ln(1+M)` label would be wrong on the oval, where `M = 0`); caption applies the clipped expression to (a, b) only and says (c) uses raw `σ`. | `scripts/build_p3_figures.py:418`, `sections/p3_sec4_anisotropic.tex:229` |
| Row 62 / no-go overview | Abstract, §1 headline 4 and board A1 tied to `y₀ ∈ D_k` and a ray through `y₀` not contained in `D_k` (Thm 5.4(3–4)); `r` defined; "on every neighborhood". The board row is outside the round-1 owned list; the edit is minimal. | `paper3_congruence_anisotropic_filling.tex:34`, `sections/p3_sec1_intro.tex:84`, `:87`, `RESEARCH_BOARD.md:16` |
| Row 69 / Fig. 7 | "asymptotic log–log slope 1 / 2 at `t = 0`"; only the flat distance is an exact power on the interval. | `sections/p3_sec5_nogo_and_lean.tex:192` |
| Row 71 and decision 16–17, "every caption number" | §6.4, Fig. 1 and Fig. 4 captions (Fig. 1 builder now also asserts the 18 × 12 shape), both builder docstrings and the README now say "selected" or "computed" numbers; the Barber range is a quoted input. | `sections/p3_sec5_nogo_and_lean.tex:582`, `sections/p3_sec2_spectral.tex:344`, `sections/p3_sec3_congruence.tex:783`, `scripts/build_p3_figures.py:15`, `scripts/build_p3_extra_figures.py:12`, `README.md:37` |
| Barber: identity and direction | Identity derived in the remark; `g ≥ f(5,N)` stated as a lower bound only. | `sections/p3_sec3_congruence.tex:612` |
| Barber: Theorem 1 witnesses | Coset and parity, as above. | `sections/p3_sec3_congruence.tex:624` |
| Barber: nonzero, every even level | As above, with `G(0,0) = 3`. | `sections/p3_sec3_congruence.tex:627` |
| Barber: Theorem 2 rounding | As above; Lemma 7 for other residues; rounding to `10ℤ` keeps `O(a²)` (checked: `|γ| ≤ 5`, `A = Θ(1/a)`, `n₀ = Θ(a³)`, `B = Θ(a²)`); Mann list for nonzero. | `sections/p3_sec3_congruence.tex:633`, `:637` |
| Barber: Fig. 7 and §6 | Fig. 7 plots `f(5,n)` and `log f(5,n)` for multiples of 5 in `[46500, 48000]`, dip attributed to `z₅(13/n,−21/n)`; §6 proposal of `z_{3,±i}` with `√3/2` (Theorem 1 analogue needs a Lemma 7 version); `(1/4−β, 1/6−α)`; `z_{3,±1}` gives the order-3 zeros and his `O(n^{−2})` for `6 ∣ n`. Fig. 4 caption reworded the same way. | `sections/p3_sec3_congruence.tex:640`, `:643`, `:770`, `:772` |
| Barber: additions | Convexity proof differs; exact chord root at all 16 zeros with orders; order 10 recovers his exponent by a variant; order 12 proves his proposed analogue; filling consequences use `X_m`, the Fourier maximum and the distance hypothesis. | `sections/p3_sec3_congruence.tex:649` |
| Farber: proved comparison | Abstract now states the direction and the hypotheses; §2 already did. | `paper3_congruence_anisotropic_filling.tex:21` |
| Farber: his statements | See the Remark 2.5 blocker. | `sections/p3_sec2_spectral.tex:245` |
| Farber: parameter | See the Remark 2.5 blocker. | `sections/p3_sec2_spectral.tex:252` |
| Farber: scope scan | Confirmation; no change needed. | — |
| Other: Habegger and Cheng | See the Cheng blocker. | `sections/p3_sec3_congruence.tex:802` |
| Other: essential atorality, Kalogirou | Confirmation; no change needed. | — |
| Other: filiform | See row 32. | `sections/p3_sec2_spectral.tex:431` |
| Other: no-go overview | See row 62. | `sections/p3_sec1_intro.tex:84` |
| Other: verification wording (§6 grid sizes; coverage guide) | §6: "for the tested grid sizes `n = 1, 2, 3`"; every `n ≥ 2` comes from the surface argument. Coverage-guide note: confirmation, no change. | `sections/p3_sec5_nogo_and_lean.tex:560` |
| Other: scope of surrounding changes | Page count is now 50 (new text); updated in both READMEs, the Paper III guide and the board. | `README.md:5` (Paper III guide), `RESEARCH_BOARD.md:15` |
| Figure spot-check 1, 3, 6 | No change needed; PDFs byte-identical to the manifest. | — |
| Figure spot-check 2 | See the Fig. 2(a) blocker. | `scripts/build_p3_figures.py:101` |
| Figure spot-check 4 | Caption states the 68,776 plotted lattice steps and the 64,567 values above `10²`; the builder asserts both counts (PDF unchanged). | `sections/p3_sec3_congruence.tex:772`, `scripts/build_p3_extra_figures.py:85`, `:344` |
| Figure spot-check 5 | See row 61. | `sections/p3_sec4_anisotropic.tex:229` |
| Figure spot-check 7 | See row 69. | `sections/p3_sec5_nogo_and_lean.tex:192` |
| Replay | No change requested. Rerun here: verifiers 40/40, 26/26, 75,835, 2,015 (77,916); figures built twice, byte-identical; manifest 22/22; navigation PASS. | — |

Not applied in round 2: none. Partly different from Sol's text: row 55 (the wedge `Heis∨T²` goes through Fox, see above).
