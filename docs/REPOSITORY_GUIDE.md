# Repository guide

[Home and nine-paper catalogue](../README.md) · [Series index](../papers/README.md)

## Where to go

| Goal | Entry point |
| --- | --- |
| Read current mathematics | [Paper catalogue](../README.md) and the three series guides in [papers/](../papers/README.md) |
| Continue a research task | [Research board](../RESEARCH_BOARD.md), then the workstream README/status |
| Run checks | [Verification guide](../verification/README.md) and the relevant coverage map |
| Find publication and citation boundaries | [Established works](../ESTABLISHED_WORKS.md) |
| Consult earlier planning/platform inventories | [Research directions](../RESEARCH_DIRECTIONS.md), [external actions](../EXTERNAL_ACTIONS.md), [Lean roadmap](../LEAN_ROADMAP.md); check the current board before following older tasks |
| Inspect formalization | `companions/lean/` for paper companions and `research/*/Lean/` for the two independent workstreams; each project has its own status and coverage/boundary map |
| Inspect sealed reproducibility packages | `releases/current/` and `releases/candidates/`: interpret each receipt at its recorded date |
| Inspect historical source authority | [Legacy source registry](../papers/legacy-geometry/source-registry/SOURCE_REGISTRY.md) |
| Explore independent studies and constructions | [Research index](../research/README.md): the Heegner level-five and zero-strip notes (outside the nine-paper count) and two exact-replay constructions. Read each folder's own scope and status before importing conclusions into a paper |

## Directory conventions

`papers/` groups manuscripts by research family. Current editions can live in
sealed release directories; the family README points to them instead of copying
or moving their immutable bytes. Geometry keeps its established paths to protect
existing verification dependencies and published references.

`companions/lean/` contains formalization sources, not substitutes for whole-paper
proofs. `verification/` contains exact and finite checks. `releases/` contains
versioned packages and provenance; a directory under `candidates/` may have later
been published, so use its publication record rather than its name alone.

`research/` contains independent constructions and diagnostics. Some
workstreams also carry bounded Lean layers with local `Lean/README.md` and
`FORMALIZATION.md` maps; these are not whole-paper proofs. Old handoff prompts,
failed logs and historical ledgers describe their original dates. They are data,
not instructions to resume obsolete tasks.

Historical records, including the Bicomplex review and planning files, may
retain their original source language. They are preserved as evidence, not as
current guidance. Current reader-facing guides and all new public content are
English.

`archive/`, `local/` and `releases/archive/` are excluded from public Git. The
Information Topology import retains its older snapshots and audit records
locally under `papers/information-topology/`, excluded by that directory's
`.gitignore`. A fresh public clone contains the current English manuscript
sources and their required figures, bibliography and verification scripts.

## Changes made on 2026-10-10

Information Topology moved from the machine-local root folder
`Foundations_of_Information_Exclusion/` to `papers/information-topology/`.
The import preserves 34 of the 35 public source files byte-for-byte; the plot checker
only normalizes terminal newlines when comparing regenerated data, with hashes in
[SOURCE_SHA256SUMS.txt](../papers/information-topology/SOURCE_SHA256SUMS.txt).
The former root folder had never been tracked on public `main`, so there is no
public Git rename to display. Historical local material is preserved without
being added to public Git. No sealed release, proof source already on `main`,
PDF, archive, receipt or existing manifest is moved or rewritten.

The default-branch visitor route now lists 3 + 3 + 4 current papers. New family
READMEs and an English operational board distinguish current reading from
historical reconstruction. Older versions of root status documents remain in
Git history; other local windows' uncommitted research is not merged into this
navigation update.

## Changes made on 2026-12-01

Information Topology renewal v1 (`papers/information-topology/renewal-v1/`)
supersedes the three September 2026 drafts (*Foundations*, *Arithmetic*, and
*Minimal Response*). All 35 bound legacy files in `papers/information-topology/`
remain untouched and verified by
[SOURCE_SHA256SUMS.txt](../papers/information-topology/SOURCE_SHA256SUMS.txt).

The visitor catalogue now lists 3 + 2 + 4 = 9 current published preprints:
Inverse-Leibniz I–III, Information Topology renewal v1 Papers I–II
(`10.5281/zenodo.24719014` and `10.5281/zenodo.24719021`), and the four Geometry
papers. The shared Zenodo source archive contains the 29 non-PDF entries of
`SHA256SUMS.txt` together with the 89-theorem Lean 4.34.0 companion
(`companions/lean/information-topology/`), while the two compiled PDFs are
uploaded as separate files on their respective Zenodo records. Publication
details and open review boundaries are recorded in
[information-topology-renewal-v1-publication.json](../releases/candidates/information-topology-renewal-v1-publication.json).
Information Topology Paper III was published separately on 2026-12-07 as Zenodo
`10.5281/zenodo.24921416`, with its own PDF and source ZIP; see `RESEARCH_BOARD.md`.
