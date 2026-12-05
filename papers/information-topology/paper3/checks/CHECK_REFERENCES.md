# Paper III reference check

Checker: `claude-sonnet-5.5-refs@claude-code`. Read date for every web source: 2026-12-05.
Subject: `papers/information-topology/paper3/` at `3036c33` (46 pp.). The paper was not edited.
Scope: all 33 entries of `paper3_references.bib` and all 72 `\cite` commands in the `.tex` files.
Of the 33 entries, 23 are cited and print in the PDF. 10 are never cited and do not print.

Downloaded files are in `/Volumes/WD_BLACK/Downloads/paper3-check-refs/<name>/<name>.pdf`.
They were only read with `pdftotext`, never run. The text extractions are in `/Users/akari_hayami_64/plab-figures/paper3-check/` (`refs/` subfolder).

## 0. Summary

**Blocks publication (fix before release):**

- **R1. Missing literature on the same exponents.** Barber, *Small sums of five roots of unity*, Bull. LMS 55 (2023) 1890–1906, arXiv:2104.15057, proves `f(5,n)≤C n^{-4/3}` for every `n` and `f(5,n)≤C n^{-7/3}` infinitely often.
  Here `f(5,n)` is the smallest nonzero modulus of a sum of five `n`-th roots of unity.
  These are the exponents 4/3 and 7/3 of Paper III's strict-convexity and curvature–tangent-cancellation theorems.
  Barber's witnesses `z5(α,β)=1+e(1/5+α)+e(−1/5−α)+e(2/5+β)+e(−2/5−β)=1+2c(1/5+α)+2c(2/5+β)` have the symmetric form of `G` up to the shift in §3 (N1).
  Whether they transfer to `g(N)` for every `N` is **not shown here** (parity of `N`; the grid of `α`, `β`).
  Paper III does not cite Barber, Cheng (2026), Habegger (2018) or Kalogirou (2026).
  The open-problem sentence "Only the exponential bound … is known" (`p3_sec3_congruence.tex:725`) needs qualifying (§3, items N1–N3).
  Blocks as a **missing citation and a missing statement of the relation**; I do not claim that the theorems are not new.
- **R2. Attribution to Farber, and a gap behind "resolves completely".**
  (a) Section 2 defines "Farber's deformed de Rham complex" `(Ω[[t]], d+2πi t ω∧)` and says its normalization "in [farber-2001]" is `d+tω∧`.
  In arXiv v1 of that paper there is **no deformation of the de Rham complex** (the paper is about closed 1-forms, but its deformation complex is a cochain complex built by cutting `X` along a codimension-one submanifold, for an integral class `ξ`; §2, C-F1, C-F2).
  (b) **GAP for the proof checkers.** I grepped `p3_sec2_spectral.tex` for any step that identifies the paper's `t`-adic spectral sequence (`d+2πi tω∧`, or the cellular `δ_t`) with Farber's §9.3 sequence (`δ_0+tδ_1`, monodromy `a^ξ` with `a=1+t`).
  I found none. The comparison in Prop. `p3-farber-sullivan` is with the paper's own `d+2πi tω∧`.
  A reparametrization `t↦e^{2πis}−1` (an automorphism of `C[[·]]`, so it keeps exponents) plus integral `ξ` would probably supply it, but it is not written.
  Until it is, "settles the conjecture of Paper II" about **Farber's** sequence (`sec2:5`, `214`) is not supported by the text. So R2 blocks.

**Fix before release, but does not change any mathematics:**

- **R3. Three wrong DOIs** in the `.bib` (`farber-2001`, `myerson-1986`, `rynne-1998`). `plain` style does not print DOIs, so the PDF is unaffected. `rynne-1998` is an uncited, mixed-up entry.
- **R4. Wrong or missing sources for tools that the proofs use:** `hatcher` is cited for Fox derivatives (it has none). Chim–Pink–Ziegler is used (`sec3:244`) but is not in the bibliography.
  The formality definition for non-nilpotent spaces and the Kähler-formality fact have no citation (DGMS 1975; DPS reference [18] is DGMS and is cited there for "compact Kähler manifolds [are] formal"; DGMS itself was not read, metadata only).
- **R5. Theorem labels cited by name, not number** (`Theorem "Koszul torus"`, etc.). The numbers exist in the deposited PDFs and are listed in §2.
- **R6. "Conjectures" and "fourth open problem"** are not what Papers I and II say (§2.1, rows sec2:5 and sec1:15).

**Fine:** 22 of the 23 cited entries exist with correct authors, title, venue, year and pages (R3 aside). For `titchmarsh-1986` the 1986 second edition was not verified online. The deposited PDFs of Papers I and II match the Zenodo checksums. Every cited Paper I and Paper II item exists at the quoted number and says what Paper III says, except where §2 lists a fix.

## 1. Entry check (metadata)

Barber's journal data (Bull. LMS 55(4) 1890–1906, 2023) was confirmed by a Crossref lookup: doi 10.1112/blms.12826.
Method: DOI → Crossref API (`api.crossref.org/works/<doi>`); arXiv → arXiv API and abs/pdf; Zenodo → REST API; books → Crossref book records and reviews.
"OK" means author, title, venue, year, volume and pages all match.

| key | cited? | result | URL / note |
|---|---|---|---|
| hayami-paper1-2026 | yes | OK. Title matches. Zenodo lists two creators (Hayami, Huang); the bib lists one. The repo PDF md5 `6c249c8e…` equals the Zenodo file md5. | zenodo.org/api/records/24719014 |
| hayami-paper2-2026 | yes | OK. Same remarks. md5 `e61415e1…` matches. | zenodo.org/api/records/24719021 |
| baker-wustholz-1993 | yes | OK. Crelle 442, 19–62 (Crossref record has no author field). | doi.org/10.1515/crll.1993.442.19 |
| beresnevich-velani-mtp | yes | OK. Ann. Math. 164(3) 971–992. arXiv version is math/0412141. | doi 10.4007/annals.2006.164.971 |
| beresnevich-velani-slicing | no | OK. | doi 10.1155/IMRN/2006/48794 |
| binyamini-novikov | no | arXiv:2009.02082 OK. **Published** as Arnold Math. J. 7(3) 419–430 (2021), doi 10.1007/s40598-021-00176-w. The bib says "Preprint". | |
| bovey-dodson | no | OK. | doi 10.4064/aa-45-4-337-358 |
| budur-wang-2015 | no | OK. | doi 10.24033/asens.2242 |
| conway-jones-1976 | no | OK. | doi 10.4064/aa-30-3-229-240 |
| coste-2005 | yes | OK. The URL returns a 36-page PDF (ICTP SMR1671, title page "March 23, 2005"). The printed entry repeats the year: "Lecture notes, March 23, 2005, 2005". | the bib URL |
| dimca-papadima-suciu-2009 | yes | OK. arXiv:0902.1250 (41 pp.). | doi 10.1215/00127094-2009-030 |
| dimitrov-habegger-2024 | yes | OK. arXiv:1909.06051v2. | doi 10.2140/ant.2024.18.1945 |
| **farber-2001** | yes | Title, pages and arXiv number OK. **DOI is wrong**: `10.1016/S0040-9383(99)00077-4` is Lück–Oliver, Topology 40(3) 585–616. Correct: `10.1016/S0040-9383(99)00059-2` (Topology 40(2) 235–258). | arXiv math/9811173 |
| farber-2004 | yes | OK (AMS Surveys & Monographs 108). | doi 10.1090/surv/108 |
| graham-kolesnik-1991 | yes | OK (LMS LN 126, CUP 1991). | doi 10.1017/CBO9780511661976 |
| hatcher | yes | OK (CUP 2002; PEMS 46(2) 2003 review lists it). Free PDF at `pi.math.cornell.edu/~hatcher/AT/AT.pdf` read. | |
| horn-johnson-1991 | yes | OK. | doi 10.1017/CBO9780511840371 |
| kuipers-niederreiter-1974 | yes | OK (Wiley 1974; SIAM Review 19(1) review; Open Library). | |
| kurdyka-spodzieja-szlachcinska | no | OK. | doi 10.1007/s00454-016-9776-4 |
| laurent-1984 | yes | OK. Inventiones 78(2) 299–327. | doi 10.1007/BF01388597 |
| laurent-mignotte-nesterenko-1995 | yes | OK. JNT 55(2) 285–321. | doi 10.1006/jnth.1995.1141 |
| le-2014 | yes | OK. arXiv:1010.4199v3. | doi 10.4171/CMH/332 |
| lott-1992 | no | OK. | doi 10.4310/jdg/1214448084 |
| mann-1965 | yes | OK. Mathematika 12(2) 107–117. | doi 10.1112/S0025579300005210 |
| mirsky-1960 | yes | OK. QJM 11(1) 50–59. | doi 10.1093/qmath/11.1.50 |
| **myerson-1986** | yes | Title, authors, pages OK. **DOI is wrong**: `…11971856` is Benavides, pp. 464–466. Correct: `10.1080/00029890.1986.11971853` (AMM 93(6) 457–459). Kalogirou's reference list files it as an "Unsolved Problems" item. | |
| papadima-suciu-2010 | yes | OK. arXiv:0708.4262v3; TAMS 362(5) 2685–2721. | doi 10.1090/S0002-9947-09-05041-7 |
| **rynne-1998** | no | **Broken.** Title belongs to J. Number Theory 71(2) 166–171 (doi 10.1006/jnth.1998.2253). Venue, volume, pages (Bull. LMS 30(4) 365–376) belong to Rynne, *Hausdorff dimension and generalized simultaneous Diophantine approximation* (doi 10.1112/S0024609398004536). The DOI given is Dwyer–Wilkerson. Delete it or repair it; it is never cited. | |
| silver-williams-2002 | yes | OK. arXiv:math/0003127. | doi 10.1016/S0040-9383(01)00014-3 |
| sullivan-1977 | yes | OK. Scan of the Publ. IHÉS 47 article read (numdam, 8 MB). | doi 10.1007/BF02684341 |
| titchmarsh-1986 | yes | Not found in Crossref. Open Library lists the 1951 first edition only. 2nd edition (Heath-Brown, OUP 1986) **not verified online**. | |
| wang-2016 | no | arXiv:1304.0239 OK (B. Wang, 2013). The key says 2016, the year field says 2013. | |
| wang-wu-2021 | no | OK. Math. Ann. 381 (2021) 243–317. | doi 10.1007/s00208-021-02187-6 |

**Uncited entries (10):** beresnevich-velani-slicing, binyamini-novikov, bovey-dodson, budur-wang-2015, conway-jones-1976, kurdyka-spodzieja-szlachcinska, lott-1992, rynne-1998, wang-2016, wang-wu-2021.
They are a copy of Paper II's list (plus a few) and are unused here. They do not print under `\bibliographystyle{plain}`.
Recommendation: delete them, or add each where it is used. `wang-wu-2021` is the natural comparison for the intro claim "need no fixed-axis rectangle mass transference" (§3, N6).

**Cross-paper inconsistency (not editable here):** Paper II (sealed) lists Farber as "Topology of closed one-forms. Topology, 40(5):931–965, 2001. Preprint arXiv math/9811173".
Paper III has the correct volume, issue and pages (40(2) 235–258) and the correct title.

## 2. Citation-by-citation verdicts

Verdicts: SUPPORTED, FIX (exact replacement), UNSUPPORTED, UNREADABLE (reason).
"p3:n" = line n of the cited section file (`sec1` = `p3_sec1_intro.tex`, `sec2` = `p3_sec2_spectral.tex`, and so on).

### 2.1 Papers I and II (Zenodo PDFs, md5-identical to the repo copies)

Numbers below are from the PDFs `paper1_twisted_graph_filling.pdf` and `paper2_higher_degree_filling_spectra.pdf`.

| where | cited item | verdict |
|---|---|---|
| sec1:7 | Paper II content: Hausdorff formula `min{d, s+(c+1)/(1+τ)}` (II Thm 2.1); distinct filling spectra on `X_m` (Thm 3.1); non-1-formality via DPS (Thm 7.6); `Θ(N)` and `Θ(N²)` (Thm 8.3) | SUPPORTED |
| sec1:4 | Paper I content: `d_op` (Thm 3.4), dimension `(d+1)/(1+α)` (Cor 3.3), log ergodic Mahler law (Thm 6.2) | SUPPORTED. Cor 3.3 states `(d+1)/(1+α)` for `α>1/d`; the `min{d,…}` form is from Paper II's abstract. |
| sec1:9 | "Section 8.2 of Paper II left three explicit open problems" | SUPPORTED for items 1–3 of II §8.2 (anisotropic, Farber, uniformity). §8.2 also lists Lean scope and 3D figures, which are not problems. The order differs from the paper's list. |
| sec1:15 | "A fourth structural problem remained open in the broader series: … higher-degree … bridge" | **UNSUPPORTED.** Papers I and II never pose it. I searched both for "bi-Lipschitz", "metric" and "open"; Paper I Remark 3.6 and §7 only state a degree-0 scope. **FIX:** "A fourth question, which Papers I and II did not address, is whether …". |
| sec2:5, sec2:214 (C-P2a) | "[Paper II] conjectures that `r_k(ξ;0)≥2` records the page…" and "settles the conjecture of Paper II" | **FIX.** II §7 says: "We expect that the higher exponents… This matching is open; we do not use it." and §8.2 item 2 says "is open". Replace "conjectures" by "asks whether" and "settles the conjecture of" by "answers the question of". |
| sec3:8, sec3:28 | II Thm 8.3; II Def 6.1 | SUPPORTED |
| sec3:31 | II Thm 7.1 (Ray theorem): integers `0≤e_1≤…≤e_ρξ` | SUPPORTED |
| sec3:36, sec2:286 | II Lemma 8.2 (Fourier splitting, `Fill_k(Y_N)=max M_{X,k}`) | SUPPORTED |
| sec3:16, 47, 458 | II Example 3.2 (`G=2cos+2cos−1`) and Eq. (3.1) | SUPPORTED. Eq. (3.1) is the distance condition. |
| sec3:48, 400, 459, 626, 647 | II Thm 3.1 (`Fill=(Σ|F_i|^{2m})^{-1/2}`, needs `k>max{d,1}`) | SUPPORTED for `d=2,k=3`. |
| sec3:167 | II Lemma 6.2 (`P` sum of squared minors, not identically zero) | SUPPORTED. It is in the proof of 6.2(1). |
| sec3:298 | "This is the cost `Fill^{(1)}` of II Thm 5.1" (for `5_2`) | SUPPORTED with a caveat. The value `1/(√2|Δ|)` is in the **proof** of II Thm 5.1 (singular value `√2|f_K|`), not in its statement. II's `5_2` has `f_K=2t²−3t+2` ✓. Paper III's relator `aw=wb` is written differently from II's `w a w^{-1} b^{-1}`. I did not check that they define the same group with the same word `w`; the §3 checkers should. |
| sec2:4 | exponents `e_j`, `r_k=e_{ρ_ξ}` (II Thm 7.1) | SUPPORTED |
| sec2:14 | notation `D_j(y)`, `Λ`, marked complex | SUPPORTED (II §6 introduction, "Dj(y)") |
| sec2:146 | `r_k=e_{ρ_ξ}` if `ρ_ξ>0`, `r_k=0` if `ρ_ξ=0` | SUPPORTED. II after Thm 7.1: "Here we set rk = 0 when ρξ = 0." |
| sec2:168 | "cellular and simplicial approximation (as in Paper II)": finite simplicial `K`, cellular homotopy equivalence `h:K→X` respecting the marking | SUPPORTED. II proof of Thm 7.3, Step 3: finite CW complex is homotopy equivalent to a finite simplicial complex `Y` (Hatcher §2.C), cellular `h:Y→X`, marking `ϑ∘h_*`. |
| sec2:230, 284, 330, 365 | non-formality criterion (II Thm 7.6 needs `ϑ*ξ≠0` and `r_1(ξ;0)≥2`) | SUPPORTED |
| sec2:325 | Ray theorem ⇒ `M_{X,1}=O(N)` along the torsion ray | SUPPORTED (II Thm 7.1) |
| sec5:4 | Paper I, degree-zero metric on loopless graph | SUPPORTED (I Thm 3.4) |
| sec5:332 | Ray theorem: `c|t|^{-r}≤F_k≤C|t|^{-r}` on `0<|t|<t_0` | SUPPORTED. This is II Thm 7.1 in `F_k` form (valid if the ray is not in `D_k`). |
| sec5:361 | "non-formality theorem of Paper II ⇒ `π_1(X)` not 1-formal" | SUPPORTED (II Thm 7.6; the extra hypothesis "ray not in `D_1`" is harmless) |
| sec5:521 | Mann's theorem for the 20 torsion zeros | same as sec3:341: UNREADABLE (see 2.2) |
| sec5:41, 297 | `Paper I [Theorem "Intrinsic bi-Lipschitz bridge"]` | SUPPORTED: **Thm 3.4**. Hypotheses: finite connected loopless multigraph with labelled edges, surjective `ϑ_G`. Paper III checks exactly these. **FIX (R5):** write `Theorem 3.4`. |
| sec5:230, 349 | `Paper II [Theorem "Koszul torus"]` | SUPPORTED: **Thm 6.6**; positive singular values equal `b_1(y)`, rank `C(d−1,k)`, `F_k=1/b_1`. FIX: write `Theorem 6.6`. |
| sec5:235, 344 | `Paper II [Theorem "Heisenberg 2-complex"]` | SUPPORTED: **Thm 8.1** (`b_1^{-2}<F_1≤√17 b_1^{-2}`, `r_1(ξ;0)=2`). FIX: `Theorem 8.1`. |
| sec5:332 | `Paper II [Theorem "Ray theorem"]` | SUPPORTED: **Thm 7.1**. FIX: `Theorem 7.1`. |

### 2.2 External sources

**Farber (2001).** Read arXiv:math/9811173v1 (21 pp.). The journal version was not read.

- **C-F1 (sec2:154, 157), Farber's deformed de Rham complex `(Ω[[t]], d+2πi tω∧)`, "the normalization `d+tω∧` in [farber-2001]": UNSUPPORTED.**
  I searched the text for "de Rham", "differential form" and "ω∧": no hits. (The paper is about closed 1-forms; what is absent is a deformation of the de Rham complex.)
  Farber's deformation complex (§6.3, §9.3) is `(C^*(N)⊕C^{*-1}(V), δ_t=δ_0+tδ_1)` on cochains, built by cutting `X` along a codimension-one submanifold `V`; §9.1 calls it a "linear deformation".
  The spectral sequence is built for an integral class `ξ∈H^1(X;Z)` over an algebraically closed field `k` (§2.1, §2.2: "suppose for simplicity that the class ξ is integral").
  The `d+tω∧` form may be in Farber's 2004 book (UNREADABLE, not open) or in other work; I did not find it in the cited paper.
  **FIX:** state it as the paper's own construction: "Following Farber [farber-2001, §9], we use the deformation `d+2πi tω∧` of the de Rham complex (our normalization)", or cite the place where `d+tω∧` occurs.
  See also R2(b): the identification of the two sequences is a gap, not only an attribution.
- **C-F2 (sec2:5, 214, 219; sec1:11), Farber's spectral sequence, `d_r` as `(r+1)`-fold Massey products:** SUPPORTED, with a limit on scope. §5.1: `d_r(v)=(−1)^{i+1}⟨v,ξ,…,ξ⟩` with `r` copies of `ξ`, i.e. `r+1` entries. `E_1=H^*(X;k)`, `d_1=` cup product with `ξ`, and `dim E_∞^i=dim H^i(X;a^ξ)` for generic `a` (§9.3).
  Paper III writes the product as `⟨u_ξ,…,u_ξ,[x_0]⟩` (class last); Farber puts `v` first. Farber assumes `ξ` integral (his `Z`-class), so the claim for real `ξ` (which the paper uses) is an extension, not Farber's statement.
- **C-F3 (sec2:154), farber-2004 book:** UNREADABLE (AMS book, no open copy). Not used to support anything I could check.

**Dimca–Papadima–Suciu (arXiv:0902.1250).**

- sec1:7, sec2:230, 284, 330, "germ isomorphism" / `[Theorem A]`: SUPPORTED. Theorem A: "Let G be a finitely generated, 1-formal group" and the exponential map induces an analytic isomorphism of germs `(R_k(G),0)→(V_k(G),1)` for every `k≥1`.
  Footnote 1: higher degrees are "forthcoming". This supports "applies only to degree `k=1`" (sec2:330).
  DPS §1.3 also lists knot groups and Kähler groups as 1-formal, which supports sec2 Example 8_20 and Cor. `tower-1-formal` (the paper gives no citation for those; see R4).

**Papadima–Suciu (arXiv:0708.4262v3).** sec2:221 "I-adic spectral sequence on the group ring, a multivariable augmentation filtration": SUPPORTED. Abstract: "filtration by powers of the augmentation ideal on the (twisted) equivariant chain complex". "Multivariable" is the paper's gloss; their group is `π_1(X)`, not only `Z^d`.

**Sullivan (1977), numdam scan.**

- sec2:169, 197, 331, 335, polynomial forms and integration: SUPPORTED. §7 (i) "polynomial forms" with integration over simplices; Thm 7.1: "form cohomology is isomorphic to ordinary cohomology". Over any field containing `Q`.
  Wording FIX: "Sullivan's piecewise-linear integration map" → "Sullivan's integration map on polynomial forms [Thm 7.1]". Sullivan's §7 calls them "polynomial forms". The symbol `A_PL` does not occur in my text extraction of the article (searched "A_PL", "piecewise"); I believe it is from later literature but did not check where it was introduced.
- sec2:331, 335, Sullivan formality (C-S1): **FIX.** Sullivan §12 defines "formal" for nilpotent minimal algebras, and Thm 12.1 shows independence of the ground field there.
  Theorem `all-degree Sullivan non-formality` takes an arbitrary finite CW complex, with formality defined by a zigzag of dga quasi-isomorphisms through `A_PL`.
  I recall that this zigzag definition comes from Deligne–Griffiths–Morgan–Sullivan, *Real homotopy theory of Kähler manifolds*, Invent. Math. 29 (1975) 245–274, doi 10.1007/BF01389853 (Crossref metadata only; **not read**, and not in the bibliography).
  DPS §2.3 (read) says that formality "was introduced by D. Sullivan [74]", that compact Kähler manifolds are formal "[18]" (= DGMS), and that "π_1(M) is 1-formal whenever M is formal" (Sullivan [74]).
  That supports the Kähler/1-formality chain in Cor. `tower-1-formal` (sec2:316) with DGMS as the Kähler source. **FIX:** cite DGMS there; for the zigzag definition either cite DGMS (after reading it) or define formality in the text.

**Beresnevich–Velani MTP (arXiv math/0412141v3, read; journal numbering not checked).**

- sec1:69, sec4:339: SUPPORTED. "Theorem 2 (Mass Transference Principle)" for balls in `R^k`, `r(B_i)→0`, `f` with `x^{-k}f(x)` monotone, `H^k(B∩limsup B_i^f)=H^k(B)` ⇒ `H^f(B∩limsup B_i)=H^f(B)`. The paper's use (`k=1`, `f(r)=r^η`, `η∈(0,1)`, translates `|n|≤p²`) matches.

**Coste (ICTP lecture notes).** sec4:85, `[Theorem 1.15]`: SUPPORTED. "Theorem 1.15 (Analytic curve selection)": Nash curve `γ` with `γ(0)=x`, `γ((0,1))⊂A`. The Puiseux remark precedes it, as the paper says. (A lecture-notes source; a standard textbook such as Bochnak–Coste–Roy would be stronger.)

**Silver–Williams (arXiv math/0003127) and Lê (arXiv 1010.4199).** sec1:22: SUPPORTED. Abstracts: torsion growth of `H_1` of abelian covers "is equal to the Mahler measure of Δ" (SW); Lê generalizes it. "`L^0` logarithmic average" is the paper's own label.

**Dimitrov–Habegger (arXiv 1909.06051).** sec3:727: SUPPORTED for the sentence "studied Galois orbits of torsion points near the zero sets of atoral polynomials".
- sec3:728 "Our `F` is toral in their sense … their results do not cover this case": **FIX.** DH never defines "toral". Their condition is "essentially atoral" (§1.1: the Zariski closure of the unitary zero set is a finite union of codimension-≥2 sets and proper torsion cosets).
  `F=0` on `T²` is a curve that is not a torsion coset, so `F` is not essentially atoral. Replace with: "`F` is not essentially atoral in the sense of [DH, §1.1], because the Zariski closure of its zero set on `T²` is the curve `F=0`, which has codimension 1 and is not a torsion coset."
  Note also that DH Thm 1.1 is an equidistribution statement (average of `log|P(ζ^σ)|`), not a lower bound for the minimum, so it does not address `g(N)` either way.

**Baker–Wüstholz (Crelle 442).** sec3:243–260: UNREADABLE for the original (`doi.org/10.1515/crll.1993.442.19` returned a bot-check page, HTTP 202, empty). Not worked around.
The paper says it uses the restatement in Chim–Pink–Ziegler, arXiv:1604.04719, Theorem 2, and "checked this restatement but not the original". I checked that restatement:

- CPZ Thm 2: `log|Λ| ≥ −C(k,d)h'(α_1)…h'(α_k)h'(L)`, `C(k,d)=18(k+1)!k^{k+1}(32d)^{k+2}log(2kd)`, `h'(α)=(1/d)max{h(α),|log α|,1}`, `h'(L)≤log B`, `B=max{|b_j|,e}`. SUPPORTED: matches eq. (`p3-bw`).
- Application in `prop:p3-baker` (`n=2`, `α_2=−1`, `h'(−1)=π/D`, `B≤2N`, `Λ=2π i(Nθ−p)`) is consistent with that statement.
- **FIX (R4):** CPZ is cited by arXiv number only in running text. Add a bib entry: K. C. Chim, I. Pink, V. Ziegler, *On a variant of Pillai's problem*, Int. J. Number Theory 13 (2017) 1711–1727, doi 10.1142/S1793042117500981, and cite it.
  The 1993 theorem is also restated in Baker–Wüstholz, *Logarithmic Forms and Diophantine Geometry* (CUP 2007), which would be the better primary reference (not read).

**Laurent–Mignotte–Nesterenko (JNT 55).** sec3:280, `[Corollary 2]`: UNREADABLE (the DOI redirect returned a 2.7 KB interstitial page; no open copy). Paper III gives only a "shape" with an unspecified constant `C'`; I could not check the argument of `max{log b',21/D,1/2}` against the paper.

**Laurent (1984).** sec3:130, 451: UNREADABLE (Springer landing page only, paywalled full text). The statement quoted (torsion points of a subvariety lie in finitely many torsion cosets contained in it) is the standard Manin–Mumford theorem for tori, and DH §1 refers to it by that name; the use is correct for the curve.

**Mann (1965).** sec3:341: UNREADABLE (403). The statement in the paper is the standard formulation, and the application (`k≤5` ⇒ `M | 30`; sizes `5` or `2+3`) is consistent with it. The classification of the 20 zeros belongs to the §3 proof checkers and was not rechecked here.

**Titchmarsh Thm 5.9; Graham–Kolesnik Thm 2.2; Kuipers–Niederreiter Ch. 2 Thm 2.5.** sec3:427, 432: UNREADABLE (books). The displayed inequalities are the standard second-derivative test (`λ≤|f''|≤hλ`) and Erdős–Turán; the algebra between them is correct: `Σ_{j≤L}j^{-1}(j/N)^{1/2}≪(L/N)^{1/2}`, and `L=N^{1/3}` gives `N^{-1/3}`.

**Mirsky (1960); Horn–Johnson.** sec5:201: UNREADABLE (403 / book). Not load-bearing: Lemma `p3-weyl` is proved in full for the operator norm (the Courant–Fischer proof is correct). Weyl's own 1912 paper is not cited.

**Hatcher.**

- sec2:373 "the script computes the Fox differentials [hatcher]": **UNSUPPORTED.** Hatcher's book has no Fox calculus (searched the full text for "Fox", "free differential"). **FIX:** cite R. H. Fox, *Free differential calculus. I*, Ann. of Math. 57 (1953) 547–560, doi 10.2307/1969736 (Crossref record checked).
- sec5:301 "removing finitely many points from a surface keeps `π_1` surjective [hatcher]": **FIX.** Hatcher has no statement about punctured surfaces. Prop. 1.26(a) (attaching 2-cells gives a surjection on `π_1`) gives it after one more step: a closed surface is the punctured surface (deformation-retracted to a complement of open discs) with 2-cells attached. Hatcher's Exercise 1.2.6 is about `R^n`, `n≥3`, not surfaces. **FIX:** cite `[Prop.~1.26(a)]{hatcher}` and add that sentence.

**Results that the paper uses with no citation:**
(a) Roth's theorem (sec3:323);
(b) transcendence of `θ=arccos(3/4)/(2π)` (sec3:323; follows from Gelfond–Schneider, since `e^{2πiθ}=(3+i√7)/4` is algebraic and `θ` is irrational);
(c) "every knot group is 1-formal" (sec2, Example `8_20`, argued directly from `H_1=Z`, `H_2=0`; DPS §1.3 lists "knot groups [74]" as 1-formal, which agrees);
(d) Kähler finite covers are Kähler (Cor. `tower-1-formal`).
Add a citation for (a), (b), (d). Not blocking.

## 3. Priority and novelty claims

Sources checked are named. "Math not checked" means that the claim is the paper's own result and belongs to the proof checkers.

| id | claim (location) | what the sources say | verdict |
|---|---|---|---|
| **N1** | `g(N)≤C N^{-4/3}` for every `N` (strict convexity, "unconditional every-level bound"; abstract; sec1:54; Thm `p3-convex`) | Barber (2023) Thm 1: "uniform bound of O(n^{-4/3}) by perturbing the vertices of a regular pentagon", for `f(5,n)`, the minimum over **all** five-term sums of `n`-th roots. His witness `z5(α,β)=1+e(1/5+α)+e(−1/5−α)+e(2/5+β)+e(−2/5−β)=1+2c(1/5+α)+2c(2/5+β)` is symmetric, of the form `B(x,y)=1+2cos2πx+2cos2πy`. Paper III's `G(x+½,y+½)=−B(x,y)`. | **Related, same exponent, not cited.** Three points are open and I did not settle them: (i) For even `N` the shift by `(½,½)` preserves the `N`-grid, so `g(N)=min|B|` on that grid; for odd `N` it moves to a coset of the `2N`-grid, so `g(N)` is not a five-term sum of `N`-th roots. (ii) Barber's `α=a/5n` parametrization depends on `n mod 5`; whether every `n` gives a witness in the symmetric form on the `n`-grid needs his §3–5, which I did not read. (iii) Paper III's convexity theorem covers all `F_c`, `0<c<4`; Barber's covers one polynomial. So I do **not** say "not new". I say: Barber's theorem must be cited, and the paper must state what its Theorem adds (for example the `F_c` family, the `Fill_3` consequence, the proof by strict convexity). |
| **N2** | `g(N_j)≤C N_j^{-7/3}` infinitely often (curvature–tangent cancellation, golden zero; abstract, sec1:54–58) | Barber Thm 2: "improving to O(n^{-7/3}) infinitely often". His abstract ties this to "close rational approximations"; his §6 mentions the golden ratio `φ` for the other configuration. I did not read §4–5. | Same exponent. **Not cited.** The same three open points as N1. Whether Paper III's chord argument is a new proof of the symmetric case is for the math checkers. |
| **N3** | "Only the exponential bound of Thm (4) is known" (sec3:725; also sec3:159 "the only general lower bound … that we can prove") | Myerson: `k^{-N}≤f(k,N)` (exponential). Konyagin–Lev: `k^{-N/4}` for prime `N`. Cheng (2026, arXiv:2610.27231): "quasipolynomial separation outside polylogarithmically many embeddings" for exactly `1+2cos(2πx)+2cos(2πy)`. Cheng on Habegger [Selecta 24 (2018)]: "obtained polynomial lower bounds for fixed-length sums simultaneously outside a sparse set of prime orders". | Correct for a bound valid at every `N` and every grid point. **Incomplete:** add the two partial results and say that they leave the every-`N` question open. |
| N4 | "This is a two-variable case of Myerson's question" (sec3:726) | Barber and Kalogirou state Myerson's question as the smallest nonzero `|sum of k N-th roots|`, `f(k,N)`. With `k=5`, `G` is a five-term sum. | SUPPORTED as a description (Myerson's paper itself UNREADABLE). The sentence also should say that Myerson's question is for all `k`; `k=5` is Barber's case. |
| N5 | "The record exponent 2.8438 at `N=1249` is consistent with the model" (sec3:734) | Barber computed `f(5,n)` for all `n≤221000` and plots slopes −2 and −3 (Fig. 2). | Not a priority claim. The comparison with Barber's table would be natural. |
| N6 | "Variable-width curved tubes need no fixed-axis rectangle mass transference" (sec1:67) | Wang–Wu (Math. Ann. 381, 2021) is in the bib but never cited or discussed. | Method claim about a theorem that the paper does not state. Math not checked; the comparison with Wang–Wu should be made or the entry deleted. |
| N7 | "resolves these four questions" / "settles the conjecture" (sec1:17, sec2:214) | Paper II: the Farber question is "open" (not a conjecture). Farber 2001 does not contain a ray/divisor theory, so nothing in it conflicts. No other source claims it. | See rows sec2:5, C-F2 and R2(b) (a gap). Qualify "Farber's spectral sequence" as "for integral `ξ`" or state that real `ξ` is the paper's extension. Math not checked. |
| N8 | "fourth structural problem remained open in the broader series" (sec1:15) | Not in Paper I or Paper II. | UNSUPPORTED (see §2.1). |
| N9 | "classical torsion-growth theorems … study the `L^0` average" (sec1:22) | SW and Lê state torsion growth equals the Mahler measure. | SUPPORTED. |
| N10 | "exact Hausdorff dimension … no intermediate scale exceeds max(collar, bulge)" (sec1:69, abstract) | No external source asserts or denies it. | Own result; not checked. |

## 4. Sources read (all via public pages, read 2026-12-05)

| name | source | note |
|---|---|---|
| Crossref | `api.crossref.org/works/<doi>` and `…/works?query.bibliographic=` | the 22 DOI entries; the 3 wrong DOIs found here |
| arXiv | `export.arxiv.org/api/query`, `arxiv.org/pdf/<id>` | math/9811173v1, 0902.1250v1, 0708.4262v3, 1909.06051v2, math/0412141v3, 1010.4199v3, math/0003127v3, 1604.04719v1, 2104.15057v2, 2610.27231, 2607.06098 |
| Zenodo | `zenodo.org/api/records/24719014`, `…/24719021` | md5 of PDFs match the repo |
| Coste notes | `indico.ictp.it/event/a04204/…/0.pdf` | HTTP 200, 36 pp. |
| Hatcher | `pi.math.cornell.edu/~hatcher/AT/AT.pdf` | 200 |
| Sullivan | `numdam.org/item/10.1007/BF02684341.pdf` | 200, scan with OCR text |
| Barber | arXiv:2104.15057v2 | Bull. LMS 55 (2023) 1890–1906 per Cheng's list |
| UNREADABLE | Baker–Wüstholz (HTTP 202 empty), LMN (interstitial), Mann, Mirsky, Myerson (HTTP 403), Laurent (landing page only) | not worked around |

## 5. Fix list (exact replacements)

1. `paper3_references.bib`: `farber-2001` doi → `10.1016/S0040-9383(99)00059-2`; `myerson-1986` doi → `10.1080/00029890.1986.11971853`; delete `rynne-1998` (or replace by doi `10.1112/S0024609398004536` with its real title and Bull. LMS 30(4) 365–376); update `binyamini-novikov` to Arnold Math. J. 7(3) 419–430 (2021) or delete; rename `wang-2016` → `wang-2013`; delete the other uncited entries unless they get cited; `coste-2005`: drop the duplicate year in `howpublished`.
2. Add bib entries: Barber (2023), Cheng (2026, arXiv:2610.27231), Habegger (2018), Chim–Pink–Ziegler (2017), Fox (1953), DGMS (1975); Kalogirou (2026, arXiv:2607.06098) and Konyagin–Lev if the related-work sentence is expanded.
3. `sec3:725–727`: add Barber and the partial results; replace "toral in their sense" as in §2.2 (DH).
4. `sec2:154–157`: attribute `d+2πi tω∧` correctly (§2.2, C-F1). `sec2:5`, `sec2:214`: "conjectures"/"settles the conjecture" → "asks whether"/"answers the question".
5. `sec2:373`: `\cite{hatcher}` → `\cite{fox-1953}`. `sec5:301`: `\cite[Prop.~1.26(a)]{hatcher}`.
6. `sec2:169, 197, 331, 335`: cite DGMS for the Kähler fact (and for the zigzag definition once read), or define formality in the text; "piecewise-linear integration" → "integration of polynomial forms".
7. `sec1:15`: remove "remained open in the broader series" or give the place where it was posed.
8. Paper I/II theorem labels: `Theorem 3.4` (I); `Theorem 6.6`, `7.1`, `8.1` (II).

## Applied

Appended by `claude-opus-5.5-p3fix@claude-code` on 2026-12-05. The full item list is in [APPLIED.md](APPLIED.md).
Metadata of every new or corrected bibliography entry was fetched by the applier on 2026-12-05 (read date for all rows).

| key | source fetched | metadata used |
|---|---|---|
| barber-2023 | https://api.crossref.org/works/10.1112/blms.12826 and https://export.arxiv.org/api/query?id_list=2104.15057 | Barber, Ben; Small sums of five roots of unity; Bull. London Math. Soc. 55(4) 1890–1906, 2023; arXiv v2 updated 2023-02-16 |
| cheng-2026 | https://export.arxiv.org/api/query?id_list=2610.27231 | Cheng, Qi; Small sums of roots of unity: polylogarithmic exceptional sets and conditional separation; arXiv:2610.27231v1, 2026-10-19 |
| habegger-2018 | https://api.crossref.org/works/10.1007/s00029-017-0378-7 and https://export.arxiv.org/api/query?id_list=1608.04547 | Habegger, P.; Diophantine approximations on definable sets; Selecta Math. 24(2) 1633–1675, print 2018-04 (online 2017-12-21) |
| kalogirou-2026 | https://export.arxiv.org/api/query?id_list=2607.06098 | Kalogirou, Alexandros; Small sums of roots of unity; arXiv:2607.06098v1, 2026-07-07 |
| chim-pink-ziegler-2017 | https://api.crossref.org/works/10.1142/S1793042117500981 | Chim, Pink, Ziegler; On a variant of Pillai's problem; Int. J. Number Theory 13(7) 1711–1727, 2017 |
| fox-1953 | https://api.crossref.org/works/10.2307/1969736 (first page only) and https://api.zbmath.org/v1/document/_search (zbMATH 0050.25602, pages 547–560) | Fox, Ralph H.; Free differential calculus. I. Derivation in the free group ring; Ann. of Math. 57(3) 547–560, 1953 |
| dgms-1975 | https://api.crossref.org/works/10.1007/BF01389853 | Deligne, Griffiths, Morgan, Sullivan; Real homotopy theory of Kähler manifolds; Invent. Math. 29(3) 245–274, 1975 (metadata only; the article was not read, and it is cited only for "compact Kähler manifolds are formal") |
| baker-1975 | https://api.crossref.org/works/10.1017/CBO9780511565977 | Baker, Alan; Transcendental Number Theory; Cambridge University Press, 1975 (cited for the Gelfond–Schneider and Roth theorems; no chapter numbers given because the book was not read) |
| farber-2001 (DOI) | https://api.crossref.org/works/10.1016/S0040-9383(99)00059-2 | Farber; Topology of closed 1-forms and their critical points; Topology 40(2) 235–258, 2001 |
| myerson-1986 (DOI) | https://api.crossref.org/works/10.1080/00029890.1986.11971853 | Myerson; How small can a sum of roots of unity be?; Amer. Math. Monthly 93(6) 457–459, 1986 |

Statements used from these sources, with the local text read (no PDF copied into the repository):
Barber Theorems 1–2, the proof of Theorem 1 (`α=a/5n`, `a≡−n mod 5`), the proof of Theorem 2 (nearest multiple of 5), Figure 7 and Section 6 (`z_{3,±i}`, "could be used in its place");
Habegger Theorem 7 (coefficients `a_0,…,a_n ≠ 0`, prime orders, exceptional set `≤ cT^ε`);
Cheng Theorem 2.1 (grid count `≤ A(log 2N)^11` below `exp(−C(log 2N)^13)`, zeros included);
Kalogirou Theorems 1–2 (upper bounds for general k).
The parity statement of Remark 3.11 (Barber's Theorem 1 witnesses lie on `T²[N]` exactly when N is even) was checked numerically for `2 ≤ n < 400`, `|a|,|b| ≤ 20`.
