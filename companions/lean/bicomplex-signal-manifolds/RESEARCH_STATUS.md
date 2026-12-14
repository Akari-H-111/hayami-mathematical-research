# Bicomplex research status

## Update of 14 December 2026

Local commit e790e1b (not pushed). `python3 -B verify_lean.py` prints
`PASS 172 public named theorems; build/status/full axiom audit/proof-hole scan`.
Batches 3 to 7 add 40 theorems about the standard Whitney cross-cap.
The new results are **formal proofs (standard coordinates)**: zero capacity of
the standard cross-cap at its pinch point, in source coordinates, for test
functions that are C-infinity there. They do not say that a general Whitney germ
has zero capacity. General Whitney germs and density of the punctured-domain
form core are **open**. `COVERAGE.md` lists every theorem.
The older sections below keep their historical counts.

## Selected written-result extension, 2026-10-16

Working-tree scope: **partial coverage of 105 selected statements**, adding 72
public named theorems to the preserved 33. Serial module builds and the full
project verifier passed. `COVERAGE.md` lists every theorem,
its hypotheses, paper label and remaining written/external obligations.

Required command, from this project: `python3 -B verify_lean.py`.

```text
PASS 105 public named theorems; build/status/full axiom audit/proof-hole scan
```

The 33-theorem baseline, both successor-paper consistency/exact/finite replays,
and repository navigation also passed. Every new public theorem is imported,
status-checked and audited; only `propext`, `Classical.choice`, `Quot.sound`
are permitted. This is same-host pinned cache reuse. Separate full dependency
audits (224 Ruled / 258 Stokes) and independent-host replay were not repeated.

Paper 1 additions cover one-sided endpoint obstructions, the actual affine
sphere no-go, phase/density-matrix edge obstructions, analytic curves/lines and
actual-edge rigidity, and the stated integral windows and modulus limit.
The printed all-real-frequency decay claim needs delta nonzero; zero frequency
is handled separately and has a formal counterexample to the printed bound.

Paper 2 additions cover the actual Roman differential/tangent rank set and
normalized-chart jets, the signed-coordinate finite action and invariant
matrix spectral blocks, the actual Hermitian boundary-plane shear argument,
and the logarithmic cutoff model energy integral/limit. Spectral block
dimensions 1,2,3 remain valid when eigenvalues coincide; exact eigenspace
multiplicities then merge. B_eta's analytic construction/invariance, operator
extensions and Whitney recognition stay written or external. At this
2026-10-16 checkpoint smoothing and zero capacity were also written; for the
standard cross-cap in source coordinates they are now formal proofs (see the
update of 14 December 2026). Neither paper is Lean-formalized.

The published software 1.0 and paper 1 Appendix D retain their 33-statement
checkpoint. Papers, PDFs, releases, receipts, manifests, sibling companions and
toolchain/configuration files are unchanged. No commit or external action is
part of this work. The older sections below retain their historical status.

## Successor publication (2026-10-02 to 2026-10-03)

Status: the two successor papers and the software companion 1.0 are published (see
`papers/legacy-geometry/bicomplex-signal-manifolds/README.md`, “Start here”). The
`PUBLICATION HOLD` labels in the sections below describe their own dates. No theorem was
added: the own inventory is still 33. A fresh in-place `verify_lean.py` run passed on
2026-10-02 (33 theorems; build, status, full axiom audit, proof-hole scan); the 224 and 258
dependency audits were not re-run. Open obligations are unchanged (singular Dirac / Pin
problem; Lean coverage of the analytic and operator proofs); see `COVERAGE.md`.

## Active continuation 0.03

2026-10-02. The new six-page actual Whitney Green proof note and the originality/
ancestral-v12/current gap audit are written. Actual logarithmic normalization,
corrected A* geometric coefficients and Green pairing, Markov/reference-length
uniqueness, global reflection and limiting scalar sheet parity now have
written/external proofs. Native compilation, six-page visual QA and exact
matrix/radial/shear identities passed. Full old front/seam and actual singular
Dirac/Pin domains are not certified. Historical moment compatibility and novelty
priority remain open. Lean sources/configuration/verifiers are unchanged;
33/224/258 audits retain their 0.02 hash-bound evidence, not a fresh build.
Local working four-PDF/33-page isolated rebuild and original/ZIP replay passed,
with 180 payload files / 181 ZIP members / CRC and final source/PDF/log bindings.
Receipt: `releases/candidates/bicomplex-green-v0.03-receipt.json`
(repository-relative). Six pages were newly inspected; prior pages remain
hash-bound and all render rebuilds agree. No new Lean theorem or fresh build.

## Preserved continuation 0.02 checkpoint

2026-10-01. Six added quadrature/Bloch/actual metric-energy theorems passed the
complete own build/status/axiom/proof-hole audit: **33** own named theorems.
Independent continuation exact replay passed. The seven-page research note
passed native compilation, three-pass export and pagewise visual inspection.
2026-10-02 complete working/original/ZIP replays passed: 33 own / 224 Ruled /
258 Stokes audits, three PDFs / 27 pages, isolated three-pass rebuild, full
text and page-render equality. Manifest 167 payload files / ZIP 168 members /
CRC passed. Receipt: `releases/candidates/bicomplex-continuation-v0.02-receipt.json`
(repository-relative). Same-host pinned package/build cache reuse is disclosed;
earlier evidence remains scoped to immutable checkpoint 0.01.

Written plus external scalar PDE arguments establish actual point traces,
the corrected (2,2)/U(2) restriction, actual Green resolvent domains and Krein
kernel dimension two. Explicit logarithmic normalization and singular Dirac/Pin
domains remain open. No operator/PDE proof is promoted to Lean coverage.

## Preserved checkpoint 0.01

2026-10-01. `LOCAL CHECKPOINT VERIFIED / PARTIAL LEAN COVERAGE / PUBLICATION HOLD`.

- Historical authority hash and full legacy baseline: PASS.
- All 66 named final-v12 blocks: page-pinned audited map, with concrete repairs
  and explicit written/external/formal/open scopes.
- New actual derivative/metric/jet/adjoint/counterexample exact replay: PASS.
- Own 27-theorem build/status/full axiom audit/proof-hole scan: PASS.
- Separate dependency full audits: Stokes 258 PASS; Ruled 224 PASS.
- Native source compilation, three-pass PDF export and all-page visual QA:
  PASS (17 manuscript pages and 3 companion pages), source/PDF/render hashes bound.
- Complete working-tree replay, including independent three-pass PDF rebuild,
  full-text and all-page render equality: PASS.
- Frozen candidate original/ZIP replay and manifest/CRC acceptance are recorded
  separately in `releases/candidates/bicomplex-v13-working-v0.01-receipt.json`.
  This same-host receipt is authoritative for the package acceptance status.
- Frozen original candidate and ZIP extraction complete replays: PASS.
  Manifest 155 payload files, ZIP inventory 156 members and CRC: PASS.
  Final receipt/log/manifest/ZIP/source/PDF hashes were rechecked. Same-host
  cache reuse is disclosed; this is not independent-host verification.
  The frozen source/configuration inventory stays unchanged.

Written analysis now includes all-five-point zero capacity, actual compact
form embedding and a positive Dirichlet gap. The actual compact-core minimum
has infinitely many outer-boundary deficiency/harmonic modes; its reduced
positive Krein spectrum and buckling correspondence use verified abstract
hypotheses. At that checkpoint, a different finite point restriction was conditional on actual
graph-continuous traces. Continuation 0.02 now proves these traces and the
corrected scalar resolvent classification; logarithmic and Dirac/Pin data remain
open. This is not full-paper Lean formalization or publication approval.

Failed attempts are preserved under `local/cache/bicomplex-audit/`: first exact
replay had a scalar/Matrix assertion mismatch; first two Lean builds had proof/API
errors. PDF export rejected overfull long formulas/hash before their repair;
the rejected snapshots are retained. Repairs passed the later build. No mathematical failure is relabeled
as a pass. The first spectral page range was stale and corrected to physical
and printed pages 14–16.
