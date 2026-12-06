# Reviewed bundle release pattern

This app uses committed `.rds` files as an immutable, read-only runtime store.
That makes the public app fast and independent of the NEON API, but only when the
complete bundle family is built and promoted as one reviewed release unit.

## Runtime boundary

- The Shiny process reads committed bundles only (`VST_LIVE=0`).
- A missing, corrupt, legacy, or contract-incompatible bundle fails closed. The
  app must show an unavailable/HOLD state; it must not fetch live data as a
  fallback.
- `global.R` independently recomputes opportunity presence, channel record and
  invalid-metric counts, identity conflicts, support states, exact reasons, and
  supported flags from preserved rows before a site bundle can load. It does not
  source or trust the candidate builder's stored decisions.
- Runtime, release verifier, DQA, and consumer parity also independently validate
  row-derived live/year/taxonomy/permanence/composite-key fields against their
  preserved lower-level inputs; a coordinated row-plus-summary mutation cannot
  certify itself.
- `data/site_index.rds`, `data/search_index.rds`, and `manifest.json` are derived
  release bytes. The search index contains both the canonical 42-site default
  view and an exact 84-row site × physical-channel grid. They are generated in
  the pinned Linux validator and never hand-edited.
- The manifest records the eight native geographic dependencies and Plotly 4.12.0
  from their exact retained source tarball URLs. Canonicalization removes only
  those nine packages' non-semantic source-build clocks and supplies the reviewed
  Connect deployment lane: absolute CRAN for the geographic closure and the exact
  dated Jammy snapshot for Plotly. It never invents package versions or
  `RemoteSha`, and it rejects moving `cran.rstudio.com` provenance before any
  rewrite. Every other dependency must remain `Source=CRAN` on the exact dated
  Jammy snapshot.
- Raw downloads and tokens never ship with the app. `NEON_TOKEN` exists only in
  the read-only fetch job.

The absence of a runtime network request is an availability feature and a
scientific guarantee: one user cannot silently see a different source vintage
from another user.

## Official-release refresh

The release workflow selects one explicit official NEON release and then:

1. creates an empty raw staging directory;
2. fetches all 42 registered sites and required tables;
3. records the official release, DOI, explicit full-release selection, fetch
   runtime, and per-file
   plus aggregate SHA-256 receipts after portable-vector materialization,
   published-UID ordering, and row-name reset;
4. fails the whole build when any expected site, table, identity key,
   unaccounted observation/opportunity key, or source receipt is missing;
5. creates two isolated candidates from the same source revision and raw family;
6. rebuilds site bundles, demo data, both indexes, source ledgers, and manifest;
7. runs schema, science, source-family, manifest, and offline-boot checks,
   including an independent consumer recomputation of all 42 embedded site/taxon/
   channel summaries and both network indexes; and
8. requires byte-identical candidate inventories before uploading an artifact.

A measurement key without a published `vst_perplotperyear` row is not deleted
and does not become a synthetic opportunity. It is release-eligible only as a
registered measurement-only audit context: every source row is preserved and
flagged, both channels are `held_opportunity_source_missing`, published
opportunity fields remain `NA`, and exact source-backed/missing key algebra
passes. Such rows never contribute zeros, denominators, or derived summaries.

There is no release-grade "skip what already exists," reduced-success threshold,
or per-site `tryCatch` that converts a failed fetch into a smaller family. Those
techniques can be useful for disposable exploration, but not for a promoted
scientific source family.

The fetch script still accepts a closed month range for local diagnostic work,
but the release workflow exposes no bounded-query input and runtime/verifier
gates require `FULL_RELEASE` at both receipt bounds. A bounded diagnostic can
never be promoted by satisfying only the observed row-count floors.

## Candidate identity and review

The first reviewed candidate is built from an existing same-repository pull
request. The repository owner applies the `build-vegetation-candidate` label to
that exact PR head. A successful refresh run uploads:

`vegetation-release-candidate-<head_sha>-<run_id>`

Scheduled and manual runs are read-only diagnostics that upload the same form of
artifact. Manual dispatch is restricted to the repository owner on the default
branch. Neither route creates a branch, opens a pull request, modifies the
invoking branch, or publishes data.

Before promotion, download the exact artifact and verify
`CANDIDATE-SHA256SUMS.txt`. Require the artifact head/run identity to match the
labeled build, then promote every path named by that ledger and no unlisted
artifact-root file onto the same reviewed PR branch. The promotion commit's
parent must equal the labeled candidate head and its changed-path set must equal
the ledger payload set. Re-run ordinary CI on that exact promoted head, inspect
the source/science/empirical receipts, and merge only after every gate is green.
Never push generated data directly to `main`.

The independent inspector used for the first promoted official-release family
had SHA-256
`819eca6d2f9a9b0663b8ad075796b0c558c5af07f740d3f5aa780826257416c5`.
The current tracked inspector at
`scripts/validation/inspect_vegetation_candidate.py` also enforces the retained
2026-07-15 source provenance, including exact Plotly 4.12.0, and has SHA-256
`be307798c4bfc813f4866b05f2d10d944d44e48112cb62210bccc8f11a08fe5b`;
CI pins those exact current bytes. Since the 2026-12 climate card the candidate
also carries `data/annual_signals.rds` (rebuilt from the candidate's bundles)
and the two shared climate files `data/climate.rds` and
`data/driver_priors.csv` (unchanged from the builder commit), all three in
`CANDIDATE-SHA256SUMS.txt`, and the runtime inventory adds `R/climate.R`,
`R/annual_signals.R` and `R/sampling_notes.R`. Keep its log outside the
extracted candidate root so the fail-closed 58-file inventory is not changed
(an artifact built before that change has 55 files and fails this inspector):

```bash
VEG_AUDIT_ROOT=$(mktemp -d)
VEG_AUDIT_LOG=$(mktemp)
gh run download 29715249829 \
  --name vegetation-release-candidate-a8ccb56e95f643ba9343ca13d176782ebc050017-29715249829 \
  --dir "$VEG_AUDIT_ROOT"
python3 -B scripts/validation/inspect_vegetation_candidate.py \
  "$VEG_AUDIT_ROOT" | tee "$VEG_AUDIT_LOG"
```

The archived file intentionally preserves the original promotion-time docstring,
including its former `work/` invocation. The tracked command above supersedes
that path without changing the audited source bytes; ordinary CI also fails if
the tracked file no longer matches the recorded SHA-256.

## Safe replacement

Candidate construction may clear files only inside its isolated runner staging
directory. It must never delete or overwrite the committed valid family in
place. The old public family remains recoverable until the complete replacement
has passed review and merge.

`skip_download=true` is intentionally narrow: it revalidates a previously
promoted v3 family while preserving that family's exact source receipt. It
rejects the legacy family and must not stamp a new vintage, release, DOI, or
source digest.

## Publication receipt

A merge is publication intent, not proof. Release closes only when the same
reviewed bytes have:

- green exact-head and merge checks;
- matching committed candidate checksums and manifest;
- a matching Connect-deployed commit and healthy bundle-only app;
- a matching GitHub Pages Living Poster;
- inspected app exports and held/zero behavior; and
- desktop plus required narrow-width public QA.

Record those identities in `docs/BUILD-TEST-HANDOFF.md`. Do not describe the
candidate as current or validated until the empirical run and public receipts
actually exist.
