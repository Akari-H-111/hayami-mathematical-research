# Verification guide

[Home](../README.md) · [Research board](../RESEARCH_BOARD.md)

Run checks from the repository root unless a section says otherwise. Use Python
without `-O`. No one command proves every paper: source hashes, exact algebra,
seeded numerical diagnostics, written proofs, external theorems and Lean modules
have distinct scopes. Commands below may need dependencies or build artifacts
listed by the linked workstream guides.

## Navigation and imported sources (Python standard library)

```sh
python3 -B verification/verify_navigation.py
```

Checks local Markdown destinations and fragments in the reader-facing guides
(including the research index and the two independent-study guides), the
nine-paper catalogue, legacy imported source hashes, renewal v1 hashes and
required TeX inputs. It does not test live DOI endpoints or certify mathematics.

## Information Topology renewal v1 (current flagship papers)

```sh
python3 -B papers/information-topology/renewal-v1/scripts/verify_paper1.py
python3 -B papers/information-topology/renewal-v1/scripts/verify_paper2_sol.py
python3 -B papers/information-topology/renewal-v1/scripts/verify_paper2_opus.py
python3 -B companions/lean/information-topology/verify_lean.py
(cd papers/information-topology/renewal-v1 && shasum -a 256 -c SHA256SUMS.txt)
```

The [renewal v1 guide](../papers/information-topology/renewal-v1/README.md)
lists the exact scope of each check. The Python scripts verify finite algebraic
identities, counterexamples and sampled diagnostics (24 checks for Paper I;
65 checks plus symbolic/numerical diagnostics for Paper II); they do not prove
infinitely-often membership, Hausdorff dimension or asymptotic limits. The Lean
4.34.0 companion compiles 89 named theorems across 9 modules (70 for Paper I,
19 for Paper II; zero `sorry`, standard axioms only) as mapped in
[LEAN_COVERAGE.md](../companions/lean/information-topology/LEAN_COVERAGE.md).

## Information Topology (archived legacy drafts, NumPy and SymPy)

```sh
cd papers/information-topology
python3 -B scripts/verify_restructured_series.py
python3 -B scripts/build_series_plot_data.py --check
```

The [series guide](../papers/information-topology/README.md) records the tested
runtime and compile commands. Default finite replay: 6,633 checks, seed
`20260916`, samples `32`. Infinite limsup and Hausdorff-dimension statements are
outside this verifier's scope.

## Legacy geometry exact baseline (SymPy)

```sh
python3 -m venv local/cache/python/legacy-reconstruction-venv
local/cache/python/legacy-reconstruction-venv/bin/python -m pip install -r verification/legacy-reconstruction/requirements.txt
local/cache/python/legacy-reconstruction-venv/bin/python -B verification/legacy-reconstruction/verify_all.py
```

This checks historical PDF hashes and reconstructed finite/exact statements.
Expected counterexamples and boundary-scope findings are preserved; a passing
baseline does not validate every historical claim.

## Geometry extensions of 12 December 2026

Use [the current replay sequence](../research/geometry-extensions/README.md#replay)
for the closed Ruled classification, the odd Stokes identities, and Bicomplex
realization and operator statements. Run the three sibling projects in order.
The versioned replays below describe earlier checkpoints.

## Bicomplex successors

```sh
python3 -B papers/legacy-geometry/bicomplex-signal-manifolds/verification/verify_successor_paper1.py
python3 -B papers/legacy-geometry/bicomplex-signal-manifolds/verification/verify_successor_paper2.py
```

The [Bicomplex guide](../papers/legacy-geometry/bicomplex-signal-manifolds/README.md)
provides the runtime and PDF replay table. The root-level Lean project and the
software ZIP both need sibling Ruled and Stokes projects. Public Ruled sources
are in the sealed source package, so prepare an isolated layout from a fresh
checkout (use a new empty destination if this one already exists):

```sh
mkdir -p local/replay/lean
cp -R companions/lean/bicomplex-signal-manifolds local/replay/lean/
cp -R companions/lean/stokes-caustic-v5 local/replay/lean/
cp -R releases/current/ruled-surface-v5-source-v0.03/companions/lean/ruled-surface-v5 local/replay/lean/
python3 -B local/replay/lean/bicomplex-signal-manifolds/verify_lean.py
```

This requires the pinned Lean/Lake toolchain. The working-tree extension has
partial coverage of 105 selected statements: `python3 -B verify_lean.py` passed
the build/status/full axiom audit/proof-hole scan on 2026-10-16, reusing pinned
same-host caches. The published checkpoint retains 33. Separate dependency
audits and independent-host replay were not repeated. See the
[theorem/hypothesis table](../companions/lean/bicomplex-signal-manifolds/COVERAGE.md).
Written and external operator/PDE proofs are not certified by the finite scripts.

## Ruled and Stokes Lean companions

```sh
python3 -B releases/current/ruled-surface-v5-source-v0.03/companions/lean/ruled-surface-v5/verify_lean.py
python3 -B companions/lean/stokes-caustic-v5/verify_lean.py
```

Requires the project-pinned Lean/Lake toolchains and dependencies. Read the
[Ruled coverage map](../releases/current/ruled-surface-v5-source-v0.03/companions/lean/ruled-surface-v5/COVERAGE.md) (224 own public
theorems, 258 separately audited dependencies) and the
[Stokes coverage map](../companions/lean/stokes-caustic-v5/FULL_PAPER_COVERAGE.md)
(258 public named theorems). These counts concern the mapped asserted results,
not unresolved research questions or physical interpretations.

The Stokes v0.04 complete package replay is:

```sh
python3 -B releases/candidates/stokes-caustic-v5-v0.04/verify.py
```

Historical v0.02 remains in `releases/current/stokes-caustic-v5/`; historical
v0.03 is criterion-level. Their sealed scopes never inherit v0.04 results.

## Independent research Lean layers

The two independent `research/` workstreams have local replay scripts. They
require the prepared Mathlib checkout described in each `Lean/README.md`.

```sh
sh research/heegner-golden-level-five/Lean/replay.sh
sh research/zero-strip-height-quotients/verification/replay.sh
```

The Heegner replay checks 13 named theorems (13 axiom reports). The zero-strip
replay also runs 330 exact checks and compiles 34 named theorems in four
modules. These are bounded layers, not whole-paper proofs. A passing replay
does not certify the CM value, q-product enclosure, Sturm counts, xi divisor
construction, or Riemann–von Mangoldt; the explicit boundaries are in
[research/heegner-golden-level-five/FORMALIZATION.md](../research/heegner-golden-level-five/FORMALIZATION.md)
and [research/zero-strip-height-quotients/FORMALIZATION.md](../research/zero-strip-height-quotients/FORMALIZATION.md).

## Inverse-Leibniz illustrated releases

```sh
python3 -B releases/current/paper-01-illustrated-v0.09/verify_integrated.py
python3 -B releases/current/paper-02-illustrated-v0.09/verify_evidence.py
python3 -B releases/current/paper-02-illustrated-v0.09/verify_integrated.py
python3 -B releases/current/paper-03-illustrated-v0.09/verify_evidence.py
python3 -B releases/current/paper-03-illustrated-v0.09/verify_integrated.py
```

These also need the PDF tools, Python packages and build/evidence logs specified
in each [release guide](../papers/inverse-leibniz/README.md). Run evidence replay
before the corresponding integrated checks. Use each release's existing
`SHA256SUMS.txt`; never regenerate a sealed manifest to make a mismatch pass.
