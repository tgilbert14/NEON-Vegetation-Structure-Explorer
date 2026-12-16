# Build–Test handoff

This is the release boundary for Vegetation Structure. A local render, a green
build, a Connect deployment log, and a semantically healthy public app are
different receipts. Release requires all of them on the same reviewed bytes.

## Pass 4 working receipt — 2026-07-19

**Outcome: IN PROGRESS / SCIENCE HOLD / NO DRIVER BYTE CHANGE.** Governance,
source-receipt, deterministic validation, staged official-release refresh, and
Living Poster receipt surfaces were established. The current 42-site legacy
family is not release-certified because it lacks complete upstream provenance and
discarded event/stem and sampling-opportunity identity. No current-source Driver
promotion is authorized.

### Candidate lineage and publication identity

- Working branch: `agent/vegetation-pass4`.
- Starting commit and `origin/main`: `a9e7fb4c54b85e0d0f47ed45aa687345abb8374c`.
- Watched publication branch: `main`.
- Public Pages: <https://tgilbert14.github.io/NEON-Vegetation-Structure-Explorer/>.
- Connect content: `019ee110-8fd3-abae-aee3-02ea8e4274c8`.
- Public app: <https://019ee110-8fd3-abae-aee3-02ea8e4274c8.share.connect.posit.cloud/>.
- This entry is not a promotion receipt. Final PR, merge, Actions, Connect, Pages,
  semantic-health, export, and responsive receipts remain pending.

### Baseline bytes and inventory

- Legacy source family: 42 site bundles, introduced together by
  `6b758f993acb09b9a90425391213b26e2320d0ca` on 2026-06-19.
- Legacy source-family SHA-256:
  `b00197f2069c7f537a2e7736e33a3786853151cf55e7918eb910efcc2a7a670c`.
- Baseline `data/site_index.rds` SHA-256:
  `c3c8a698eaffc9d8a820880601a842f9eff371a3a96649e7a54bedbffbb45d10`.
- Baseline `data/search_index.rds` SHA-256:
  `c97d9a1e6dccd67b01a140017155a168e54b6a441dd8fedca1683d6d760ad9b8`.
- Baseline `manifest.json` SHA-256:
  `8296161efb608e1d0dcffd6acaa72e8e751b89820f942aa36c81b906e5aca191`.
- Baseline manifest: R 4.5.2, 91 packages, 56 runtime files.
- Current observation years in bundles: 2014–2024. Original build date, official
  release, query cutoff, raw digest, and fetch runtime are `NA`.

### Findings that block legacy promotion

1. The legacy canonical bundle discarded published source `uid`, event and
   temporary-stem locator fields, and complete per-plot/per-year sampling
   opportunity source rows.
2. WOOD contains qualifying live woody measurement rows, but its 14 unique
   measurement plot IDs match zero of 36 denominator plot IDs. Legacy
   `stand_site()` returning `NULL` is an unmatched-denominator state, not evidence
   of no woody vegetation.
3. Eight runtime files had MD5 drift relative to the committed manifest at the
   opening audit: `global.R`, `R/site_metadata.R`, `R/veg_helpers.R`, `server.R`,
   `ui.R`, `www/app.js`, `www/pincards.js`, and `www/veg.css`.
4. The old search-index builder stamped `Sys.Date()`, preventing byte-identical
   rebuilds.
5. The old refresh deleted production bundles before fetching, accepted a
   30-of-42 floor, and pushed directly to `main`. Scheduled runs could miss the
   first-Saturday gate after runner/time-zone delay.
6. The old social image was an 849-byte white placeholder. The Pass 4 social
   image is a nonblank exact 1200×630 composition.

### Governance and release work added

- Repository instructions, source receipt, draft science contract, Driver
  package, suite handoff, release checklist, and art provenance.
- Pinned ordinary validation for source/static/browser/helper/bundle/index/
  manifest/offline-boot contracts.
- Exact 42-site inventory and source-family guard.
- Official-release refresh targeting `RELEASE-2026` and DOI
  <https://doi.org/10.48443/pypa-qf12> with token-protected, empty raw staging.
- Two isolated candidate builds, exact-byte comparison, durable raw/bundle
  ledgers, read-only artifact publication, and no direct `main` push.
- A repository-owner-only `build-vegetation-candidate` PR label path that builds
  `vegetation-release-candidate-<head_sha>-<run_id>` from the exact
  same-repository PR head. Manual and scheduled runs upload diagnostic artifacts
  but cannot create a branch, open a PR, or publish data.
- A single monthly cron trigger with no second wall-clock calendar gate.
- A deterministic 84-row data-quality audit (42 sites × `tree_dbh` and
  `shrub_sapling_basal`) that inventories every support state, explicit
  absence, held reason, invalid required metric, preserved `dataQF`, non-ok tag
  status, changed measurement location, and exact source/contract receipt. The
  verifier regenerates it byte-for-byte and checks its dedicated SHA-256 ledger.
- A separate exact 84-row site × physical-channel network index. The national
  map keeps one deterministic default view, while species/threshold search and
  the in-app channel switch preserve every supported secondary channel.
- Analysis-ready tree exports now retain the registered mapping and measurement
  review fields, and both the data and QC dictionaries fail when any emitted
  column is undocumented.

### Cover and art receipt

- Living Poster source and both exact copies: 1672×941 RGB PNG, SHA-256
  `d972a85d5f790dbba2ec4f4f74fa4046b4d4c2b2a905b17341bf13d8eb9da860`.
- Social source `docs/social-card.html` SHA-256:
  `5815e16f29122fb7f82758761150974121c3977338b143ea4d1425f98f2db9dd`.
- `docs/og-image.png`: 1200×630 RGB PNG, SHA-256
  `4c572308daaa8c60e9c51658772b2b4adf996bf8d9c9bce0f405cf9326c87cae`.
- Full provider, prompt, disclosure, accessibility, and evidence boundary are in
  [IMAGE-PROVENANCE.md](IMAGE-PROVENANCE.md).

### Execution environment and checks so far

- Closeout snapshot recorded at `2026-07-19 11:49 MST`
  (`America/Phoenix`) from macOS workspace branch `agent/vegetation-pass4`.
- Read-only inventory/hash/history checks used `git`, `rg`, `find`, `md5sum`,
  `sha256sum`, `file`, and Python 3.
- Static worktree checks used `git diff --check` and Node 24 syntax/cover checks.
- Release/process subpass at `2026-07-19 13:21 MST`: Ruby/Psych parsed both
  workflow YAML files; pinned actionlint 1.7.7 reported no findings; the Living
  Poster and browser-contract Node checks passed; and `git diff --check` passed.
  The first linter invocation used an invalid `-color never` CLI form, made no
  repository change, and was rerun successfully with `-color=false`.
- Final local preflight at `2026-07-19 13:54 MST`: pinned actionlint 1.7.7,
  Ruby/Psych YAML parsing, Node cover/browser contracts, shell syntax,
  `git diff --check`, and tree-sitter parsing of all 23 R files passed after the
  artifact allowlist, species-resolution, dual-channel search, supported-zero,
  and export-completeness fixes. All eight pinned geographic source URLs,
  including `wk 0.9.5`, returned HTTP 200.
- No local R executable was available. Authoritative R parsing, package restore,
  helper/science fixtures, two-build determinism, manifest generation, offline
  boot, and exact committed-byte equality must run in pinned GitHub Actions.
- At the initial 13:54 working receipt the validation/refresh workflows were
  unrun. The exact later attempts and their non-green outcomes are appended
  below; none is a release receipt.

### Exact PR/candidate execution update — 2026-07-19 16:29 MST

- Draft PR: <https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/pull/4>;
  reviewed remote head at the start of this subpass:
  `e9b8913230255ce35d7dcbc695676506aea34d9f`.
- Exact-head ordinary validation run `29706628148` passed the synthetic
  event-keyed science fixtures, then failed the expected committed-byte gate:
  the still-unpromoted legacy HARV bundle does not carry v2 support fields. This
  is not a green release receipt and did not mutate repository data.
- Exact labeled candidate run `29706634767` fetched all 42 official
  RELEASE-2026 sites successfully. Raw artifact `8448250381`,
  `vegetation-raw-e9b8913230255ce35d7dcbc695676506aea34d9f-29706634767`,
  records DOI `10.48443/pypa-qf12`, full-release selection,
  `neonUtilities 4.0.1`, and raw family SHA-256
  `02751f43d42898996dd0f54c916e545cf60e1cba96a9ca6df40e00a215a3623c`.
  The build stopped at CLBJ because its first discovered measurement key lacked
  a matching `vst_perplotperyear` row; no candidate artifact was emitted or
  promoted.
- Full-family comparison of that raw artifact against the preceding fetch found
  zero semantic table differences across all 42 sites × three required tables.
  The byte differences were API row-order noise. Source staging now materializes
  portable vectors, validates unique nonblank published `uid`, sorts in UID byte
  order, resets row names, and records the normalization before pinned RDS v3
  serialization.
- The full RELEASE-2026 join audit found 49 measurement-only `plotID × eventID`
  keys across 11 sites, preserving 4,365 apparent-individual rows. The working
  contract keeps every measurement row, marks records and contexts with
  `opportunity_source_missing = TRUE`, assigns both channels
  `held_opportunity_source_missing`, retains separately named
  measurement-sourced count/date-range fields, and invents no opportunity UID,
  date/year, effort, presence, design, coordinates, area, absence, or
  denominator. Published `opportunity_source` remains source-exact.
- Earlier failed/cancelled attempts retained for audit: candidate run
  `29704097876` exposed apparent-individual locator collisions; manual run
  `29706519086` was cancelled before fetch because the owner-label PR route is
  mandatory; labeled run `29706575984` exposed the species-rank-without-name
  fixture and was cancelled after diagnosis.
- Local post-change checks at this receipt: `git diff --check` passed and
  tree-sitter parsed all 23 R files with no syntax errors. No local R executable
  exists, so the expanded science/DQA/verifier fixtures remain unclaimed until a
  new exact labeled Actions candidate runs on the next pushed head.

### UI release-gate closeout — 2026-07-19 18:19 MST

**Outcome: STATIC PASS / LIVE BROWSER PENDING / SCIENCE HOLD UNCHANGED / NO
DRIVER BYTE CHANGE.** This subpass retained the approved Living Poster art, hook,
promise, and CTA while changing the in-app evidence, navigation, map, Plant
Career, responsive styling, and their static browser contract. It does not
authorize source promotion or publication.

- The in-app poster no longer carries the three-item metric/trust strip above the
  fold. Its 42-place scope now appears only after the `Pick a place` CTA in the
  gateway, and the browser contract rejects any return of that poster strip.
- The hero and structure summary now surface one site-wide coverage note for
  every recorded plant form, explicitly separate those counts from the active
  tree-DBH or shrub/sapling-basal view, and state that unmatched measurement rows
  are neither zero nor plant absence. The note links to an exact plot-event CSV
  ledger; the existing full-data ZIP remains the path to every preserved matching
  measurement row.
- Multi-stem shrub/sapling careers now agree internally: supported measurements
  are labeled `Measured · stems not aligned for change`, the card reports `0/N`
  comparable events, and the app explains why current structure remains useful
  while no change line or rate is shown.
- The 340 px Plant Career export source now shrinks safely inside a 320 px
  viewport, the threshold-search row can wrap without overflow, normal green text
  uses an AA-safe token, and dark-mode comparable/held evidence chips have explicit
  high-contrast surfaces.
- Low-risk gateway, overflow-menu, tour, download, evidence-info, pin open/close/
  resize, and chart toolbar targets are at least 44 px. The national site map keeps
  its visual marker sizes while adding invisible 44 px minimum hit circles, a
  plain-language solid/dashed/dotted measurement-view key, and a clear statement
  that held means unknown rather than zero.
- Help now begins with a three-step non-scientist path—pick a place, choose a
  story, check the evidence—with comparison methods behind a progressive
  disclosure. Stale instructions that referred to a removed sidebar now point to
  the plant picker above.
- Changed implementation surfaces in this subpass: `server.R`, `ui.R`,
  `R/map_picker.R`, `www/styles.css`, `www/veg.css`, and
  `scripts/check_browser_contracts.mjs`. This handoff entry is the only
  documentation surface intentionally added by this UI closeout.
- `git diff --check`, `node scripts/check_cover.mjs`,
  `node scripts/check_browser_contracts.mjs`, `node --check www/app.js`,
  `node --check www/pincards.js`, and `node --check
  scripts/check_browser_contracts.mjs` passed. Tree-sitter parsed all 26 current R
  files without syntax errors.
- No local R executable or attached browser surface was available in this
  workspace. Runtime R fixtures and live desktop plus 390/375/361/360/320 px QA,
  including PNG export inspection, keyboard order, dark mode, and map taps, remain
  explicit release gates on the exact candidate bytes.

### Runtime and derived-family trust hardening — 2026-07-19

**Outcome: IMPLEMENTED / PINNED R EXECUTION PENDING / SCIENCE HOLD UNCHANGED / NO
DRIVER BYTE CHANGE.** This subpass closes two pre-release review gaps without
changing source data, candidate bytes, UI, or publication state.

- The deployed `global.R` gate now independently reconstructs normalized tree and
  shrub presence, channel record counts, invalid required-metric counts, protocol
  identity-conflict counts, support-state precedence, exact support reasons,
  supported flags, and event keys from preserved measurement/opportunity rows.
  It no longer checks only the special opportunity-source-missing status.
- `scripts/derived_parity.R` uses the deployed `R/veg_helpers.R` consumer path—not
  the builder's embedded summary functions—to reconstruct each site's two
  physical-channel summaries, taxon rows, deterministic presentation channel,
  canonical site row, 84-row channel grid, and network search rows.
  `scripts/verify_derived_parity.R` applies that gate to the exact actual 42-site
  family after `scripts/verify_bundle.R` has independently certified support.
- Synthetic positive and corrupted site/channel/taxon/search-summary fixtures are
  part of `scripts/validation/test_bundle_contract.R`. A separate actual-family
  runtime fixture accepts an untouched bundle and rejects valid-vocabulary status,
  reason, and record-count mutations.
- Candidate and ordinary CI run both gates. The official refresh workflow no
  longer exposes bounded query inputs, and release/runtime verification requires
  `FULL_RELEASE` at both receipt bounds. The fetch script retains closed-month
  inputs only for non-promotable local diagnostics.
- Local static closeout passed `git diff --check`, Ruby workflow parsing, shell
  syntax for every workflow `run:` block, actionlint 1.7.10, tree-sitter parsing
  of all 26 R files, both Node cover/browser contracts and JavaScript syntax,
  exact workflow-wiring assertions, and the legacy 42-site source-family hash
  guard. These checks do not make the legacy data family release-eligible.
- No local R executable is available. The new consumer parity, runtime mutation
  fixture, 42-site numerical comparison, and exact candidate build remain
  unclaimed until the next pinned R 4.5.2 Actions run.

### Final science-audit corrections — 2026-07-19

**Outcome: IMPLEMENTED / PINNED R EXECUTION PENDING / SCIENCE HOLD UNCHANGED / NO
DRIVER BYTE CHANGE.** A final independent audit found one RELEASE-2026 presence
blocker and three traceability/parity gaps; the working implementation now closes
them without promoting any candidate bytes.

- Builder, deployed runtime, release verifier, and DQA independently normalize
  exact `Y`/`Yes` to present and `N`/`No` to absent. Synthetic fixtures cover
  sampled absence plus both conflict directions (`N` with records and `Y`
  without records).
- The canonical basal measurement-height field now accepts the actual published
  `basalStemDiameterMsrmntHeight` source column, with a raw-to-canonical fixture.
- Selected plot events are tested as atomic multi-stem units when source-row
  dates differ or are missing; no stem may be filtered out after event selection.
- Runtime, verifier, DQA, and consumer parity now independently reject stored
  `live`, year, taxonomy derivations, permanence, composite keys, mapping-match
  state, and taxonomy resolution that disagree with their preserved lower-level
  fields. Fixtures rebuild embedded summaries after corrupting rows to prove a
  coherent row-plus-summary mutation cannot pass.
- Mapping/tagging UIDs are required and preserved as `mapping_source_uid`.
  Multiple rows tied at the latest created timestamp for one physical plant fail
  before joining, rather than receiving an arbitrary UID/row-order/taxon winner.
- No local R executable was available. Static parsing and diff checks are local
  prerequisites only; all synthetic fixtures and the complete actual-family
  runtime/verifier/DQA/parity path remain mandatory on pinned R 4.5.2.

### Final release and accessibility corrections — 2026-07-19

**Outcome: IMPLEMENTED / EXACT CANDIDATE PENDING / SCIENCE HOLD UNCHANGED / NO
DRIVER BYTE CHANGE.** Independent release and UX audits found no static P0, but
closed the following issues before the candidate was allowed to run:

- Ordinary pull-request validation now checks out and proves the exact
  `pull_request.head.sha`; it no longer certifies GitHub's synthetic merge ref
  while describing the receipt as an exact reviewed-head check.
- Manual refresh dispatch is restricted to the repository owner on the default
  branch. The owner-labeled same-repository PR route remains the only way to
  build a source-refresh candidate for a feature head.
- Bright canopy controls, overview doors, popover/modal headers, DataTables
  inputs, hover/selected rows, and modal details use explicit readable dark-mode
  foregrounds and surfaces.
- Pinned cards clamp their complete rendered rectangle after creation, drag,
  scale, and viewport change. Resize also caps its scale to the chart bounds, so
  Close/Open/Resize controls cannot be stranded off-chart.
- Both Living Poster surfaces retain the canonical 1672×941 PNG fallback but now
  serve 317 KB full and 90 KB compact WebP variants through responsive `srcset`;
  their exact provenance, sizes, hashes, and byte budgets are contracted.
- The Pages skip target is programmatically focusable for reliable focus transfer.
- Promotion remains manual but is a hard release procedure: artifact identity
  must equal the labeled candidate head/run; the independent inspector and
  checksum ledger must pass; the promotion commit's parent must equal that head;
  and its changed paths must equal the ledger allowlist before exact promoted-head
  CI can authorize merge.
- Local preflight at `2026-07-19 19:31 MST` passed diff whitespace, cover and
  browser contracts, JavaScript syntax, source-family hash, YAML parsing,
  actionlint, shell syntax for repository scripts and every workflow `run:`
  block, CSS structure, all 26 R files through tree-sitter, and exact responsive
  WebP dimensions/copies. These remain static prerequisites, not an R/candidate
  or public-deployment receipt.

### Exact pinned-R correction receipt — 2026-07-19

- Exact-head ordinary run
  [29712763894](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29712763894)
  proved checkout SHA `6f0783020edb100f6b81b1726d0745f6f6b6fbf2`, restored the
  pinned runtime, passed deterministic numeric and all static contracts, then
  stopped in the synthetic helper gate before any byte promotion.
- The failure printed equal calendar dates while `identical()` also compared an
  implementation-only vector attribute. The fixture now requires `Date`
  inheritance and compares the exact underlying day values, retaining the
  scientific type/value contract without coupling it to lookup-vector names.
- Labeled candidate run
  [29712779229](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29712779229)
  completed the official 42-site fetch for the superseded head. It was cancelled
  before the redundant build after the exact-head fixture failure was diagnosed;
  it is diagnostic evidence only and cannot authorize promotion.
- Follow-up exact-head run
  [29713397503](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29713397503)
  proved the corrected scalar Date fixture, then exposed the same
  implementation-only names on row-aligned numeric summary vectors inside the
  independent DQA reconstruction. Runtime, verifier, and DQA now normalize away
  vector names only after validating exact integer/Date types and before comparing
  row-ordered values; DQA/verifier failures also identify the exact differing
  component (`record_count`, `date_min`, `date_max`, or `date_distinct_n`).
- Its paired candidate
  [29713408161](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29713408161)
  was cancelled during fetch as soon as that superseding correction was required.
  It emitted no candidate artifact and authorized no promotion.
- Diagnostic exact-head run
  [29713740519](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29713740519)
  confirmed that every stored/reconstructed date value and `NA` position agreed;
  only the one-dimensional `tapply()` array attribute differed. Runtime, verifier,
  and DQA now coerce the keyed lookup to a plain row-aligned numeric vector before
  exact comparison. This changes no calendar value, row order, or release byte;
  it removes only an internal array shape from independent validation input.
- Exact-head run
  [29713915212](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29713915212)
  proved that positive measurement count/date summary parity now passes on pinned
  R 4.5.2. Its following negative fixture deliberately changed the `E7` maximum
  date from `2024-08-15` to `2024-08-16`; DQA rejected that corruption with the
  new component-specific message, but the fixture still required its superseded
  generic wording. The fixture now matches the stable DQA message prefix. This is
  a test-expectation correction only: no science rule, source row, or release byte
  changed.
- Exact-head ordinary run
  [29714123262](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29714123262)
  passed the complete event-keyed fixture suite and then stopped, as intended,
  when the legacy committed HARV bundle could not satisfy the new live-DBH
  contract. Candidate run
  [29714226156](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29714226156)
  then fetched all 42 official sites and passed source-family, denominator, DQA,
  derived parity, event-key, helper, export-dictionary, runtime-mutation, and
  manifest gates on two isolated builds. It stopped while sourcing the complete
  app because the new Living Poster used an unqualified `figure()` tag helper.
  The UI now calls `tags$figure()`. No validated artifact was uploaded and no
  candidate byte from that superseded head was promoted.

### Failed/unsafe paths closed

- The previous direct-to-main refresh path is removed.
- The old delete-before-fetch and partial-success behavior is removed from the
  release design; candidate building occurs under runner staging.
- The first-Saturday wall-clock gate is removed.
- No manifest or source/data byte was regenerated or repaired locally. The exact
  validator artifact was promoted only after its head/run identity, 55-file
  inventory, 54-path ledger, and every payload checksum passed independently.
- Existing parallel app/UI changes were preserved and remain owned by the Pass 4
  implementation work.

### Residual risks and next exact action

- Exact-head candidate run
  [29715249829](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29715249829)
  passed both jobs and uploaded validated artifact `8450700945` (28,378,366
  bytes) for builder head `a8ccb56e95f643ba9343ca13d176782ebc050017`.
  Two isolated builds matched byte-for-byte after all 42-site source, science,
  DQA, parity, helper, export, runtime-mutation, manifest, and complete-app-source
  gates passed.
- Independent inspector SHA-256
  `819eca6d2f9a9b0663b8ad075796b0c558c5af07f740d3f5aa780826257416c5`
  passed the exact 55-file artifact / 54-file payload / 42-site inventory. It
  confirmed 68 runtime files, 91 packages, R 4.5.2, raw family
  `e8d78dd776fa4188c3f237548b7d2ab185eb5c03bc7b220991d03753ebca3e29`,
  bundle family
  `3e62514de12b0d7b11cbe8aa53dde76d9f05f65c0174418a3df64e1261a88ffb`,
  and the exact 49 plot-events / 4,365 rows / 11 sites source gap.
- The external inspector initially retained the retired workstation manifest
  locale `en_US` and omitted its validated source-gap object from the printable
  summary. Posit manifests accept a client-locale string; the immutable Linux
  validator reproducibly emits `C`. The inspector now requires `C`, prints the
  source-gap receipt, and fails closed. Repository manifest generation and
  verification also pin that locale explicitly.
- Promotion commit `800bd5ea64d5aa4f2eab194c1b16dcbee5a0638e` has direct
  parent equal to the labeled candidate head. Its changed paths are exactly the
  54 checksum-ledger payload paths, including seven new `data/source/` ledgers;
  all committed blobs independently match the candidate checksums.
- The NEON token remained secret and entered no release artifact. Public
  app/cover deployment still points to pre-Pass-4 bytes until merge and
  republish.

Next: push the promotion and locale-contract commits, require green exact-head
CI, merge, verify Pages and Connect at the merged revision, then append the
production receipt and update the Driver central learning records. Stop before
Ground Beetle Pass 5.

## Pass 4 production closeout receipt — 2026-07-19 MST / 2026-07-20 UTC

**Outcome: OFFICIAL-RELEASE BYTES PROMOTED / PRS #4–#8 PUBLISHED / #59 RESET,
RESPONSIVE, REPEATED-CLICK, AND SPLIT-LOG PASS / RUNTIME PRODUCTION VERIFIED /
DOCS-ONLY AND CENTRAL DRIVER PUBLICATION PENDING / DRIVER HOLD / CONTEXT ONLY /
NO DRIVER DATA BYTE CHANGE.** This entry
supersedes the working receipt's publication status and next action. It does not
rewrite the historical diagnostic and failure record above.

### Official source and candidate

- Exact candidate builder head:
  `a8ccb56e95f643ba9343ca13d176782ebc050017`.
- Exact owner-labelled candidate run:
  [29715249829](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29715249829),
  successful on pinned Ubuntu 22.04 / R 4.5.2 / dated Jammy packages / one-thread
  Haswell OpenBLAS.
- Validated candidate artifact: `8450700945`, 28,378,366 bytes. Retained raw
  artifact: `8450530222`, 29,782,052 bytes.
- Source: official `RELEASE-2026`, provisional data excluded, DOI
  `10.48443/pypa-qf12`, all 42 registered sites.
- Raw family SHA-256:
  `e8d78dd776fa4188c3f237548b7d2ab185eb5c03bc7b220991d03753ebca3e29`.
- Bundle family SHA-256:
  `3e62514de12b0d7b11cbe8aa53dde76d9f05f65c0174418a3df64e1261a88ffb`.
- Candidate inspector SHA-256:
  `819eca6d2f9a9b0663b8ad075796b0c558c5af07f740d3f5aa780826257416c5`.
  The tracked, CI-enforced inspector at
  `scripts/validation/inspect_vegetation_candidate.py` proved the 55-file
  artifact, 54 allowlisted payload paths, 42-site inventory, and exact
  49-event / 4,365-row / 11-site opportunity-source gap.
- Promotion commit:
  `800bd5ea64d5aa4f2eab194c1b16dcbee5a0638e`. Its direct parent is the
  candidate head; its changed paths equal the checksum-ledger payload exactly.
- PR #6 checkpoint derived-byte checksums after its manifest-only promotion:
  `data/site_index.rds`
  `bfead31cb5ed516c8604f11b781979b4c4e2ced20d5b242708fa4ca8f9ffc7f9`,
  `data/search_index.rds`
  `c4d145046d9486d7c7cf2c85339200ba1eaad3cf7e0de22bb2e378c7c944fc4b`,
  and `manifest.json`
  `c9356c29aaa1f6bf869442ceb44eca81c5128c86c9352a1256fbae8c374fac6b`.

The supported verification path remains:

```bash
python3 -B scripts/validation/inspect_vegetation_candidate.py "$VEG_AUDIT_ROOT"
shasum -a 256 data/site_index.rds data/search_index.rds manifest.json \
  scripts/validation/inspect_vegetation_candidate.py
```

`VEG_AUDIT_ROOT` must be a clean extraction of the exact candidate artifact;
the complete download command and external-log rule are in
[data-bundling-pattern.md](data-bundling-pattern.md).

### PR #4 — official family and core app release

- PR: <https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/pull/4>.
- Promotion line: `800bd5e`; final reviewed head
  `5c7456b16abae2569d037bb3b731a9e5065b0906`; exact-head CI
  [29716974286](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29716974286).
- Merge: `987c102b84de98f18c11dd98de6c8113ab7f4c8c`.
- Post-merge CI
  [29717225014](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29717225014)
  and Pages
  [29717224521](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29717224521)
  passed; Connect deployment #55 published the core release.
- Core public export QA inspected the PDF, whole-site ZIP, and species CSV.

### PR #5 — initial site-state Plotly guard (#56 inspected clean)

- PR: <https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/pull/5>.
- Run
  [29717387935](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29717387935)
  failed the expected stale-manifest equality gate and authorized no merge.
- Exact fix head: `5baa6a023a9763d03e15d2341985b8d492e36755`.
  Exact-head CI
  [29718292956](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29718292956)
  passed and emitted artifact `8451426404` (92,308 bytes).
- Merge: `91a7814c9e1275c5a890aed4a9c186485f614e60`.
  Post-merge CI
  [29718542229](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29718542229)
  passed with artifact `8451506471` (92,308 bytes); Pages run
  [29718541621](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29718541621)
  passed.
- Connect deployment #56 reported exact merge `91a7814`, R 4.5.2, and all 91
  packages. Fresh landing and repeated chart clicks produced no Plotly
  `event_data()` warning; only benign package-built-under-R-4.5.3 warnings
  remained. This is a bounded #56 receipt, not proof that the site-state guard
  covered every later first-chart render; #58 ultimately showed that it did not.

### PR #6 — production accessibility, exports, and keyboard controls

- PR: <https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/pull/6>.
- Implementation head: `7c1ced5c68e2ab32bb698f2f1a913f22a46541f9`.
  It adds a real loading-dialog focus boundary and restore path, reduced-motion
  tour behavior, one active-channel plot-summary source shared by standalone
  CSV and ZIP, a Size Lab-local eligible-plant selector, and keyboard
  create/move/resize/close behavior for named pinned cards.
- First exact-head run
  [29719846128](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29719846128)
  passed every science, runtime, source, export, search, and browser gate, then
  failed only committed-manifest equality as expected after runtime source
  changes. Artifact `8452015013` (92,307 bytes) was diagnostic only. Its search
  index was byte-identical to the committed index at
  `c4d145046d9486d7c7cf2c85339200ba1eaad3cf7e0de22bb2e378c7c944fc4b`.
- Only the validator's five changed runtime checksums were promoted. Resulting
  manifest SHA-256:
  `c9356c29aaa1f6bf869442ceb44eca81c5128c86c9352a1256fbae8c374fac6b`;
  promotion head: `e5a12add8b1227453a904ff14741b92a5a435759`.
- Exact-head rerun
  [29720142868](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29720142868)
  passed every step. Artifact `8452100740`,
  `vegetation-structure-derived-e5a12add8b1227453a904ff14741b92a5a435759-29720142868`,
  is 92,307 bytes; archive SHA-256 is
  `6eb1b916e029c7c61d8e25b83a2b09c9cbfff3aa2962bcf5e50e2b0dfb4083cc`.
- Merge: `433bbd25acbe48224a75368c9edd6504e55271bd`.
  Post-merge CI
  [29720341082](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29720341082)
  passed. Artifact `8452189687`,
  `vegetation-structure-derived-433bbd25acbe48224a75368c9edd6504e55271bd-29720341082`,
  is 92,307 bytes with SHA-256
  `c4c84cf70f069fab6d086738e35b6c95c117244a0b9833fcfb5e78b717aa7d49`.
- Pages run
  [29720340743](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29720340743)
  passed. Artifact `8452121645` (`github-pages`) is 3,889,241 bytes with
  SHA-256
  `32bec54bb78b1e190d7369fe77e444c0041d638650c7ae61c663db6647be5675`;
  deployment ID is `5517445662`.
- Connect deployment #57 successfully published exact `433bbd25` under R 4.5.2
  with all 91 packages. Logs inspected before the final interaction sweep show
  only benign `plotly`/`shinyjs` built-under-R-4.5.3 warnings.

### PR #7 — searchable place reset follow-up (published; reset proof passed)

- PR:
  <https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/pull/7>;
  branch `agent/vegetation-site-picker-reset`; implementation head
  `3835451f6945b25eca4ef31b4d0882b6406c07ae`.
- The #57 public sweep found a real reset-path defect after a successful first
  site visit. Returning to Places cleared the visible selection, but the
  server-backed Selectize data object was not re-registered. The picker still
  showed its placeholder while remote search had no site choices, so a second
  place could not be searched and opened.
- The fix defines one `site_picker_choices()` source over the validated site
  table and one `refresh_site_picker()` updater. Session initialization, site
  load, and `reset_to_places()` all call that updater, so selection state and
  remote choices cannot diverge.
- `scripts/check_browser_contracts.mjs` now requires exactly one direct
  `updateSelectizeInput()` implementation, the centralized choice source, and
  both initialization and reset registrations. The implementation head changes
  only `server.R` and that static contract; it changes no source family, bundle,
  index, estimator, support state, or Driver byte.
- Initial exact-head run
  [29722029052](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29722029052)
  passed every preceding source, science, parity, runtime, offline-source,
  search, and browser contract, then failed only committed derived-byte equality
  as expected. Artifact `8452805523`,
  `vegetation-structure-derived-3835451f6945b25eca4ef31b4d0882b6406c07ae-29722029052`,
  is 92,307 bytes with artifact digest
  `sha256:da06e1829f6d6c0a7c597f1240b2a7391ee183419388c4431278f432be4e8365`.
- The generated search index remained byte-identical at
  `c4d145046d9486d7c7cf2c85339200ba1eaad3cf7e0de22bb2e378c7c944fc4b`.
  The only generated manifest change was `server.R` MD5
  `fa51b4efead150f06706232045d443b2`; generated manifest SHA-256 is
  `4fca84d313623f045e0d425b6c9f0464629f12d82ff6a115deb79341fc44ed21`.
- Promotion commit/current head
  `8389c9c2d1a723b03f0e1ab88f64732fe454a134` changes only that exact manifest
  checksum. Exact-head run
  [29722349642](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29722349642)
  passed every `release_contracts` gate. Artifact `8452911612`,
  `vegetation-structure-derived-8389c9c2d1a723b03f0e1ab88f64732fe454a134-29722349642`,
  is 92,307 bytes with artifact digest
  `sha256:dde4ae1bac76051758abdd2f70a8d620c562949a907d6e2ed1b631992457af8d`.
- PR #7 merged at `2026-07-20T06:46:19Z` as
  `0709bd021c7c9f142b1f280aa83b2cf3afd49f30`.
- Pages run
  [29722613509](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29722613509)
  passed. Artifact `8452933484` (`github-pages`) is 3,889,240 bytes with digest
  `sha256:8de384a248795a09547d248e6353f83f2303f4c04291d5531f38ffe7a2ba92f7`;
  successful deployment ID `5517850060` serves the unchanged public URL.
- Main CI run
  [29722614074](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29722614074)
  passed. Artifact `8453019545`,
  `vegetation-structure-derived-0709bd021c7c9f142b1f280aa83b2cf3afd49f30-29722614074`,
  is 92,307 bytes with digest
  `sha256:337816a4e4171b9e629119186979c6bd962d30b5daa33aff8fb601af122300a0`.
- Connect deployment #58 reports exact merge `0709bd0`, R 4.5.2, and all 91
  packages.

### Science-edge and active-channel export QA established on #57

- JORN `tree_dbh` latest plot-summary export contains exactly 50 contexts: 25
  supported `sampled_absence` zeros and 25 `held_sampling_impractical`
  contexts. The UI reports 25 supported sampled plots, zero live plants, stems,
  and species, zero cross-sectional area and stem density, and unavailable QMD,
  height, and biggest-plant metrics. Plant selectors/actions are disabled; the
  supported zero does not offer an invalid plant record.
- WOOD remains on the place splash with an explicit held-not-zero warning. Both
  physical channels carry exactly 50 contexts: 14
  `held_opportunity_source_missing` plus 36 `held_opportunity_unknown`, and zero
  supported contexts. The shrub/sapling channel preserves 452 measurement rows,
  411 live, without converting any row to a denominator or a zero.
- BART carried the selected physical channel correctly. Its shrub/sapling view
  showed 995 live plants, 12 identified species, 2.7 m tallest, 4.1 cm biggest
  basal stem, 35 supported plots, 1,084 stems/ha, 0.2 m²/ha shrub/sapling
  stem-base cross-section, and QMD 1.6 cm. Its tree view showed 922 live trees,
  16 identified species, 29.1 m tallest, 79.2 cm biggest DBH, 24 supported
  plots, 725 stems/ha, 47.3 m²/ha tree-bole DBH cross-section, and QMD 28.5 cm.
- BART's active `shrub_sapling_basal` standalone plot-summary download,
  downloaded as
  `NEON-VegStructure_BART_shrub_sapling_basal_plot-summary_20260720 (1).csv`,
  is 20,791 bytes with SHA-256
  `fddca062b6e9a69ed72dd7f00b27725adc45d773755878fb39f3ec8614259a7e`.
  ZIP download `NEON-VegStructure_BART_data_20260720 (1).zip` is 1,320,874
  bytes; its `plot_summary_latest.csv` member has the same SHA-256 and is
  byte-identical to the standalone CSV.
- The BART ZIP contains exactly eight files: `trees_long.csv`,
  `plot_summary_latest.csv`, `plot_event_contexts_all.csv`,
  `plot_opportunity_source.csv`, `data_dictionary.csv`, `qc_report.csv`,
  `qc_dictionary.csv`, and `README.txt`.
- Manual export inspection also opened a valid one-page letter PDF, the full
  QC/flag CSV, a plant CSV, and the Plant, QC, Size Lab, and Growth PNG exports.
  These established checks do not replace a final deployment smoke after PR #8.

### #58 reset, responsive, and split-log receipt

- The regression path passed on exact #58: BART → Change site → JORN appeared
  as a searchable option → JORN loaded successfully. At loaded BART, Change and
  Plant navigation also passed at both 390 px and 320 px.
- Fresh 390/375/361/360/320 px sessions each showed zero horizontal overflow,
  a visible H1, CTA, Quick tour control, and searchable picker, with no visible
  error or disconnect. Loaded BART at 390 px and 320 px also retained zero
  horizontal overflow.
- The exact #58 browser log stream contained 71 entries and zero warning, error,
  suspect, or disconnect entries. This proves browser-side cleanliness only.
- The Connect worker's server logs separately recorded fresh-load `baBar`
  registration warnings at 23:48:50, 23:53:51, and 23:54:27 MST. Therefore #58
  passes the reset and responsive gates but fails the production clean-server-
  log gate. A browser console with zero warnings is not evidence that the Shiny
  worker emitted none.

### PR #8 — Plotly 4.12 registration lifecycle follow-up

Status: **PUBLISHED / PRODUCTION VERIFIED / CLEAN SPLIT-LOG PASS**.

- PR:
  <https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/pull/8>;
  branch `agent/vegetation-plotly-registration-final`; implementation head
  `4ce0cb7b3a7125780a5c7ca60c28a3eae71a88f5`.
- `event_register("plotly_click")` remains on every rendered `baBar` widget.
  The server now observes raw Shiny input `plotly_click-baBar` and calls
  `plotly::event_data(..., priority = "event")` only inside that emitted-click
  observer. A raw click proves the widget has rendered and registered its event;
  loaded site state alone does not.
- The browser contract requires event registration in the render block, the raw
  click observer around `event_data()`, and removal of the eager intermediate
  reactive. Repeated identical clicks retain event priority.
- First implementation-head CI
  [29723373295](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29723373295)
  passed every preceding source, science, parity, runtime, offline-source,
  search, and browser contract, then failed closed only at committed
  derived-byte equality. Artifact `8453312072`,
  `vegetation-structure-derived-4ce0cb7b3a7125780a5c7ca60c28a3eae71a88f5-29723373295`,
  is 92,307 bytes with digest
  `sha256:986bd3f29a16cd945dedb97f2dc2e26ab750e215a4283c164b066417778d0f72`.
- The generated search index remained byte-identical at
  `c4d145046d9486d7c7cf2c85339200ba1eaad3cf7e0de22bb2e378c7c944fc4b`.
  The only generated manifest change was `server.R` MD5
  `855a7c350c2f79bc9546db2ce20fbdaf`; generated manifest SHA-256 is
  `b497f2e9f4228d772745b220da3f2ba6e9da00b8af4fec61af4272103d2e330c`.
- Promotion commit/current reviewed head
  `06904fe227119c2b87f80c9dc8334f19f7f79b05` changes only that exact manifest
  checksum. Exact-head run
  [29723718100](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29723718100)
  passed every `release_contracts` CI gate. Artifact `8453460662`,
  `vegetation-structure-derived-06904fe227119c2b87f80c9dc8334f19f7f79b05-29723718100`,
  is 92,307 bytes with digest
  `sha256:a37b64aa7bff81a4f963142ee9e19bb2737a5758697d29c222d92e4356229871`.
- PR #8 merged as
  `d566b30ec8eb52ae984325da402cadfec3f18bc9`.
- Main CI
  [29724062900](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29724062900)
  passed. Artifact `8453599842`,
  `vegetation-structure-derived-d566b30ec8eb52ae984325da402cadfec3f18bc9-29724062900`,
  is 92,307 bytes with digest
  `sha256:cf0fb363314e40004036652bd8968f8849196e51f9f626492c49e6bc08104f5f`.
  Its downloaded `manifest.json` and `data/search_index.rds` are byte-identical
  to the promoted files at SHA-256
  `b497f2e9f4228d772745b220da3f2ba6e9da00b8af4fec61af4272103d2e330c`
  and `c4d145046d9486d7c7cf2c85339200ba1eaad3cf7e0de22bb2e378c7c944fc4b`,
  respectively.
- Pages run
  [29724062095](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29724062095)
  passed. Artifact `8453482888` (`github-pages`) is 3,889,230 bytes with digest
  `sha256:24dda716e7d739d288cbacac2e958ffb587b86cc999ddb0b4e0072f0ac23cba1`;
  deployment `5518123037` succeeded.
- Connect deployment #59 published exact merge `d566b30`, R 4.5.2, and all 91
  packages in four seconds.

### Expected versus actual, failures, and rollback

- Expected: a source refresh would reveal unsupported observation/opportunity
  relationships rather than synthesize zeros. Actual: 49 measurement-only
  events / 4,365 rows / 11 sites are preserved and held, with no invented
  opportunity field or denominator.
- Expected: source-code changes would make the generated manifest differ on the
  first PR #5–#8 implementation run. Actual: each run failed closed; only exact
  validator-derived checksums were promoted, and each promoted exact-head run
  passed.
- Expected: public chart clicks would not create server-side registration
  warnings. Actual: #56's inspected landing/repeated-click window was clean, but
  #58 fresh-load worker logs exposed the remaining Plotly 4.12 lifecycle race.
  Guarding `event_data()` only on loaded site state was insufficient because the
  server could read during the first chart flush before `event_register()` had
  prepared the widget. PR #8 waits for the emitted raw click input instead; #59
  repeated the same first click twice without a worker warning.
- Expected: returning to Places would restore an empty selection backed by the
  complete validated search choices. Actual on #57: only the visible selection
  reset. PR #7 head `3835451` fixed both halves through one updater and a static
  regression contract; #58 proved the complete second-site path.
- No failed artifact became release authority. No PR #5–#8 source-family,
  bundle-family, index, or Driver data byte changed; PR #8 exact-head validation
  preserved those exact families.
- Runtime rollback target for PR #8 is merge `0709bd0` / Connect #58; earlier
  rollback targets remain `433bbd2` / #57 and `91a7814` / #56. The official
  RELEASE-2026 data family is identical across #55–#59 and the promoted PR #8
  head.

### Final #59 live matrix and remaining closeout

- BART shrub/sapling retained 995 live plants, 12 identified species, 2.7 m
  tallest, 4.1 cm biggest basal stem, 35 supported plots, 1,084 stems/ha,
  0.2 m²/ha shrub/sapling stem-base cross-section, and QMD 1.6 cm.
- The first `baBar` point remained *Fagus grandifolia* at 529. Clicking that
  same point twice opened the detail modal twice, proving repeated identical
  events remain observable.
- BART → reset restored the validated picker; typing JORN produced exactly one
  JORN choice, and JORN loaded. Its tree channel retained the exact supported-
  zero state: zero live plants, zero species, 25 supported plots, zero stems/ha,
  0.0 m²/ha tree-bole DBH cross-section, unavailable QMD, and disabled
  plant/highlight actions.
- WOOD remained on the place splash with tabs hidden and the exact held-not-zero
  notice; unsupported observations did not become an ecological zero.
- At exact viewport widths 390/375/361/360/320 px, the cover had zero horizontal
  overflow; H1, CTA, tour control, and picker remained horizontally in bounds;
  the splash stayed visible, tabs stayed hidden, and no visible failure appeared.
  Loaded BART at 320 and 390 px also had zero overflow, visible app main, hidden
  splash, and no failure. Change and Plant selected successfully at 320 px.
- The #59 browser-log slice from `07:18:54Z` through `07:23:16Z` contained 33
  entries, all level `log`, with zero warning, error, `baBar`, `event_data`,
  `undefined`, or disconnect entry.
- Refreshed #59 manager logs after all interactions remained limited to startup
  plus the two benign package-built-under-R-4.5.3 warnings for `plotly` and
  `shinyjs`. They contained zero `baBar`, `event_data`, source-not-registered,
  `undefined`, or Shiny error; clean interactions emitted no new server line.
- The earlier manual plant/QC/PDF/PNG receipts remain release authority because
  PR #8 changed only the Plotly event observer/static contract and the #59 main
  artifact preserved the exact promoted manifest/search bytes.

### PR #9 — docs-only publication receipt

- Docs-only PR
  [#9](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/pull/9)
  changed only `README.md` and eight app-local documentation files. Exact head
  `68497de328b2723aa997e7016397bfd266e22337` passed PR CI
  [29724891796](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29724891796).
  Validator artifact `8453930434` is 92,307 bytes with digest
  `sha256:f92b5a9fc3d7eb1e9dbb70b894bed6882eff9c94d22a5907d3ec0207225684ce`.
- PR #9 merged as `3391e702e7be80a3f049c905782661f043be8db8`.
  Main CI
  [29725238531](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29725238531)
  passed. Artifact `8454053110`,
  `vegetation-structure-derived-3391e702e7be80a3f049c905782661f043be8db8-29725238531`,
  is 92,307 bytes with digest
  `sha256:71ec40bdfe63c2e2987a622c0759ad6c31bf3a749ef6c10a008a82afc1b9ef7f`.
  Downloaded `manifest.json` and `data/search_index.rds` are byte-identical to
  the PR #8 release at SHA-256
  `b497f2e9f4228d772745b220da3f2ba6e9da00b8af4fec61af4272103d2e330c`
  and `c4d145046d9486d7c7cf2c85339200ba1eaad3cf7e0de22bb2e378c7c944fc4b`.
- Pages run
  [29725237988](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/29725237988)
  passed. Artifact `8453952616` is 3,902,344 bytes with digest
  `sha256:d871b82ae790998f03d8228981bcce3921be5724a97b52eabd27d72ee0948265`;
  deployment `5518345576` succeeded.
- Connect #60 published exact docs merge `3391e70`, R 4.5.2, and all 91
  packages in four seconds. Its logs retain only the two benign
  package-built-under-R-4.5.3 warnings and contain no `baBar`, `event_data`,
  source-not-registered, `undefined`, or Shiny error.
- Fresh public smoke proved the Pages Living Poster still had its artistic H1,
  Connect CTA, Driver suite link, illustration disclosure, and zero overflow.
  The Connect landing retained the artistic H1, CTA, searchable picker, splash,
  hidden tabs, zero overflow, and no visible failure.

The app-local runtime and documentation closeout is complete. Publish the
central Driver learning record as its own documentation-only identity.

Stop before the next companion app. The scientific disposition remains **HOLD /
CONTEXT ONLY / NO DRIVER DATA BYTE CHANGE** throughout.

### Scheduled refresh source-retention repair — 2026-08-03 08:45 EDT / [Codex]

**Outcome: IMPLEMENTED LOCALLY / STATIC PASS / PINNED MANIFEST REGENERATION
PENDING / READ-ONLY CANDIDATE SHAPE PRESERVED / NO DRIVER DATA BYTE CHANGE.**

- **Starting state:** fetched current `origin/main` and created isolated worktree
  branch `codex/vegetation-refresh-retention-fix` at exact default head
  `b84c8b15cd4eccdf6d72724865e9742e207f2d86`. The watched branch remains `main`;
  Pages, Connect content `019ee110-8fd3-abae-aee3-02ea8e4274c8`, and the official
  RELEASE-2026 source/data receipts remain unchanged. The source checkout was clean,
  and the existing local Plotly follow-up branch was not changed.
- **Failure diagnosis/objective:** the validator depended on moving CRAN-main source
  paths that do not retain historical package tarballs. Preserve every exact package
  version while moving the seven non-terra install inputs to a dated source store and
  keeping scheduled/manual refresh strictly diagnostic and artifact-only.
- **Dependency repair:** `sf 1.1-1`, `s2 1.1.11`, `units 1.0-1`, `wk 0.9.5`,
  `classInt 0.4-11`, `raster 3.6-32`, and `sp 2.2-1` now resolve from the immutable
  `https://packagemanager.posit.co/cran/2026-07-15/src/contrib/` source snapshot in
  CI, refresh, manual derived-byte regeneration, the manifest writer, independent
  manifest verifier, and external candidate inspector. `terra 1.8-50` remains on its
  exact CRAN archive URL. All three dependency caches moved from v2 to v3.
- **Inspector identity:** the retained-source expectation changes the tracked
  inspector to SHA-256
  `119b124f364e6da00db3169845eecffad6b292b1f1b5957306349a4bd091fec0`.
  CI pins that exact current file; the earlier
  `819eca6d2f9a9b0663b8ad075796b0c558c5af07f740d3f5aa780826257416c5`
  remains the historical receipt for the first promoted official-release family.
- **Release boundary:** `.github/workflows/refresh-data.yml` gained no write permission,
  publisher job, branch creation, PR creation, push, or source-receipt mutation. Its
  scheduled/manual path still uploads read-only candidate artifacts only, and
  `skip_download` semantics are unchanged.
- **Static/source results (PASS):** `git diff --check`; Ruby/Psych parsing of CI,
  refresh, and regeneration YAML; parse of all 24 R files under local R 4.5.3;
  Python parse of the candidate inspector; cover/browser contracts; stale URL/cache/
  publisher scans; and exact checks that `manifest.json` was not modified all passed.
  `scripts/test_build_script_portability.R` passed. HTTPS HEAD probes returned 200 for
  the retained terra archive and all seven dated Posit source tarballs.
- **Runtime results (expected BLOCKED):** `scripts/verify_manifest.R` rejected exactly
  the seven old `RemotePkgRef` values in the intentionally unchanged committed
  manifest and printed each required dated replacement. That fail-closed result is
  expected until the pinned validator produces promotion bytes. This local R library
  lacks `dplyr` and `rsconnect`, so the complete pinned R 4.5.2 science, bundle,
  parity, deterministic search/manifest, and offline-source ladder remains unclaimed.
- **Changed/classification:** modified `.github/workflows/ci.yml`,
  `.github/workflows/refresh-data.yml`, `.github/workflows/regenerate-manifest.yml`,
  `scripts/write_manifest.R`, `scripts/verify_manifest.R`,
  `scripts/validation/inspect_vegetation_candidate.py`, and this handoff. Classification
  is `suite-platform` plus `app-local` release maintenance. No source family, site
  bundle, index, manifest, app/runtime/science byte, Pages/Connect state, or Driver
  artifact changed.
- **Failures/cleanup/ownership:** sandboxed URL probes initially failed DNS and were
  rerun read-only with network access; all eight returned 200. At audit time no
  temporary repository artifact, candidate, commit, push, PR, dispatch, or deployment
  had been created. Publication still requires the exact receipts below.
- **Driver implication:** **NONE / HOLD / CONTEXT ONLY / NO DRIVER DATA BYTE CHANGE**.
  The denominator-integrity contract and official RELEASE-2026 bytes are untouched.
- **Residual risk and next action:** pinned Ubuntu 22.04/R 4.5.2 must compile the
  closure and generate the exact new manifest provenance. Review and publish this
  focused branch, run CI, promote only the validator-derived manifest/search artifact,
  require green exact-head checks, and merge without dispatching a write-enabled data
  refresh or adding publisher behavior.

### Plotly snapshot-provenance follow-up — 2026-08-03 / Codex

**Outcome: UNSAFE CANDIDATE HELD / EXACT PLOTLY PIN PREPARED / PRODUCTION
UNCHANGED / NO DRIVER DATA BYTE CHANGE.**

- Manual promotion run `30818826326` completed its generator and publisher and
  created direct-child candidate `fa09cfcae532db9d661b952523ce790b8ef4058f`
  from repair head `ae41d8bd3f2eb1ea2935eb27ee5f810445cd947c`.
  The search index was byte-identical; the candidate commit changed only
  `manifest.json`.
- Human provenance review held that candidate. Its geospatial closure and R
  4.5.2 platform were correct, but Plotly drifted from 4.12.0 to 4.12.1. The
  latter was published after the declared 2026-07-15 snapshot, and its generated
  record carried a 2026-08-03 `Built` clock. A green generator cannot make those
  bytes snapshot-derived. Automated PR run `30824038627` was `action_required`
  with zero jobs and supplies no validation evidence.
- CI, scheduled refresh, and manual regeneration now install Plotly 4.12.0 from
  its exact retained 2026-07-15 source URL. The manifest writer, independent R
  verifier, and external Python inspector require that version, URL
  `RemotePkgRef`, reviewed deployment lane, and absence of a source-build clock.
  Dependency caches move to v4 and CI pins the updated inspector hash
  `064aec63ecf06ab7a8f9b03d0faedbc23d997ffae10202b935e3ac8851fabee8`.
- This repair changes workflow, validation, writer, and documentation bytes only.
  It does not change site bundles, search/runtime/science bytes, Pages, Connect,
  or Driver artifacts. Candidate `fa09cfca` is diagnostic evidence and must not
  be merged.

Next action: publish this focused commit onto the repair PR, rerun the restricted
manifest promotion from its exact head, independently inspect the replacement
direct-child candidate, and require literal-head CI before merge.

## Permanent release gates

The detailed checklist is [RELEASE-CHECKLIST.md](RELEASE-CHECKLIST.md). In brief:

1. exact official source/identity/opportunity receipts;
2. hard science fixtures and app/export parity;
3. deterministic search/manifest/candidate bytes;
4. green exact PR head and merge;
5. matching Connect and Pages release identity;
6. semantic app/site readiness, inspected exports, and desktop plus
   390/375/361/360/320 public QA;
7. app-local and central Driver/suite handoff with an explicit disposition.

### 2026-08-05 19:31 MST - visible illustration-badge removal candidate / [Codex]

**Outcome: IMPLEMENTED LOCALLY / STATIC + PAGES RESPONSIVE PASS / PINNED DERIVED
BYTES PENDING / NO SCIENCE OR DRIVER DATA BYTE CHANGE.**

- **Source/scope:** isolated branch `codex/remove-visible-art-badge` starts at
  GitHub-verified default `main`
  `d2b7ef08ee24c6a6378596271d89de7ac47210d4`. Removed only the visible Pages and
  in-app illustration `figcaption` plus dead `.art-note` / `.lpa-art figcaption`
  styling. Hook, promise, CTA, all responsive image bytes and hashes, descriptive
  alt text, provenance, 42-place/DPID framing, sampled-plot honesty, slow-structure
  limits, source family, estimators, exports, and Driver `HOLD / CONTEXT ONLY`
  disposition are unchanged. Historical release receipts above remain untouched.
- **Executable policy:** `check_cover.mjs` and `check_browser_contracts.mjs` now
  fail if the badge sentence, markup, or CSS returns on either entry surface.
  Current AGENTS, provenance, release checklist, suite handoff, and app playbook
  carry editorial-art status through visible styling, meaningful alt text, and
  durable provenance while keeping scientific limits in live HTML.
- **Static/local results (PASS):** all 26 R files parsed under local R 4.5.3;
  JavaScript syntax, `check_cover.mjs`, `check_browser_contracts.mjs`, the Python
  inspector help path, `check_source_family.sh` (42 sites; SHA-256
  `3e62514de12b0d7b11cbe8aa53dde76d9f05f65c0174418a3df64e1261a88ffb`),
  `test_build_script_portability.R`, and `git diff --check` passed. The local
  library lacks `dplyr`, so the bundle/helper/parity/runtime/offline ladder remains
  pinned-validator evidence only.
- **Focused visual/accessibility result (PASS):** read-only local Pages renders at
  1280×900, 390×844, and 320×720 retained the approved crop, art-first compact
  order, unchanged alt, zero badge nodes, 52 px CTA inside the first viewport, root
  client/scroll equality of 375/375 and 305/305, and no console warning/error.
  Keyboard order is Skip → Driver → CTA with a 3 px visible outline. This is not an
  in-app or public deployment receipt.
- **Expected manifest gate (BLOCKED pending pinned regeneration):**
  `Rscript --vanilla scripts/verify_manifest.R` failed closed on exactly `ui.R`
  and `www/veg.css`. Their committed/new MD5 values are
  `c6c8badbe5b7f1bdd11666a9f8d20f45` →
  `bfd3b2824d031063bd49cd0a6b00e525` and
  `155fdbf086b04639384d328edcb92b7b` →
  `f2a839a2998e28feb758c9a546de97ac`. Do not hand-edit either derived file or use
  the noncanonical local runtime.
- **Exact derived-byte route:** after pushing the source commit to a non-`main`
  review branch, dispatch **`Regenerate derived bytes (manual)`** on that branch
  (no custom inputs). The pinned Ubuntu 22.04/R 4.5.2 validator regenerates both
  `data/search_index.rds` and `manifest.json` twice, uploads
  `vegetation-derived-promotion-<source-sha>`, and the restricted publisher commits
  only the verified artifact if the branch is still the exact source SHA. Ordinary
  CI separately uploads `vegetation-structure-derived-<source-sha>-<run-id>`.
- **Post-merge publication/health route:** Connect content
  `019ee110-8fd3-abae-aee3-02ea8e4274c8` is git-backed to watched `main`; a reviewed
  merge is the automatic Connect publication trigger, with signed-in Connect UI
  republish only if the deployed revision lags. Unlike Small Mammal and Ground
  Beetle, this exact default contains **no** `post-deploy` workflow, smoke script,
  or `ddl-app-ready` marker. The current semantic production gate is therefore the
  documented manual signed-in app/site interaction plus separate browser and
  Connect worker-log review. That gap must not be represented as automated health.
- **Writes/cleanup/residual risk:** no push, PR, workflow dispatch, derived-byte
  promotion, manifest/index edit, Connect action, Pages deployment, production
  probe, bundle/science change, or Driver write occurred. Temporary preview server
  and browser tab were closed. Exact manifest/search bytes, complete pinned R
  contracts, in-app runtime geometry, merge/Connect identities, and semantic public
  health remain unclaimed.
- **Next action:** commit this source candidate locally. When publication is
  authorized, push to a review branch, dispatch the exact derived-byte workflow,
  inspect its bot direct child and unchanged search index, require literal-head CI,
  merge intentionally, then confirm the exact Connect revision and complete the
  manual app/site, logs, export, and 1280/390/320 production sweep.

### 2026-08-05 19:50 MST - bslib moving-repository repair / [Codex]

- **Failed-run evidence (FAIL, production unchanged):** manual **Regenerate
  derived bytes (manual)** run
  [`31066393645`](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/31066393645),
  generate job
  [`92504894967`](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/31066393645/job/92504894967),
  passed every prior dispatch, checkout, pinned-R, dependency-setup, and source
  gate. Manifest generation then failed closed because the versionless `bslib`
  request resolved `0.12.0` from moving repository `https://cran.rstudio.com`;
  committed `manifest.json` records reviewed `bslib` `0.11.0` from the dated Jammy
  snapshot.
- **Root cause and repair:** the PR/push CI `release_contracts`, official refresh
  `build_candidate`, and manual derived regeneration `generate` dependency lanes
  all left `bslib` versionless. Each now requests `bslib@0.11.0`, and each rolls
  `vegetation-geo-closure-v4` → `vegetation-geo-closure-v5`, preventing restoration
  of the stale/moving closure. The fetch-only refresh job is not a manifest producer,
  has no `bslib`, and correctly retains its independent fetch cache.
- **Provenance boundary:** the moving-repository gate in
  `scripts/write_manifest.R`, the independent R verifier, and the external Python
  inspector are unchanged. This repair changes what the pinned validator installs;
  it does not relabel a generated package or weaken any provenance check.
- **Local result (PASS):** Ruby/Psych parsed CI, refresh, and manual-regeneration
  workflows; an independent exact-count audit proved one `bslib@0.11.0` and one
  `vegetation-geo-closure-v5` per manifest-producing lane; cover/browser contracts,
  the 42-site source-family check, refresh/build portability, and
  `git diff --check` passed. The local macOS/R 4.5.3 library lacks `dplyr`, so no
  authoritative Ubuntu 22.04/R 4.5.2 derived-byte or bundle PASS is claimed.
- **Writes/classification:** three workflow inputs plus this append-only receipt;
  classification `suite-platform / release determinism`. No app/science/source/
  search/manifest/Driver byte, push, dispatch, restricted publisher, Connect,
  Pages, or production state changed.
- **Next action:** commit this repair locally, then push only when authorized and
  redispatch **Regenerate derived bytes (manual)** from the exact new review head.
  Treat the rolled cache as a cold closure; require generated `bslib` `0.11.0` with
  dated snapshot provenance and no moving `RemoteRepos`, verify the unchanged
  search-index bytes, inspect the immutable artifact/direct-child bot commit, and
  require literal-head CI before merge.

### 2026-10-21 MST - suite audit Wave 2: shell batch and app-side item 14 / [Claude]

- **Scope:** branch `claude/veg-shell-wave2` (this PR). Shell: `<title>` and `lang` via
  `page_fillable(title=, lang=)`; SRER preselected at boot (`DEFAULT_SITE`), `DEMO_META` on SRER;
  About suite registry (`.SIBLINGS`, nine siblings, Response Atlas hub); `keepInView = FALSE`;
  keyboard contracts. Item 14, app side only: shared size screen `R/size_plausibility.R`
  (size-screen-v1) on the size extremes plus a warn-level `size_spike` QC flag and two trees_long
  columns; mortality banner states plot count and the real hold reason (pre-2020
  samplingImpractical, identity conflicts) instead of "needs ≥2 censuses"; zip export drops
  measuredBy/recordedBy.
- **No bundle byte changed.** Network ranking and map popups still read the bundled site index
  (TALL 85.6 m) until contract v3 is rebuilt (stacked branch `claude/veg-contract-v3`).
- **Rule choices that differ from cedar's memo:** ratio rule from DBH >= 10 cm (71 of 78 live
  sub-10 ratio flags were secondary boles carrying the whole tree height); height spikes compare live
  records only (snapped boles produced dozens of false spikes at HARV).
- **Local PASS (macOS, R 4.5.2, not the pinned Ubuntu closure):** browser and cover contracts,
  source family, portability, test_bundle_contract, test_helpers, search index rebuilt byte-identical,
  verify_bundle, verify_derived_parity, runtime gate, app source with 42 bundles ready; browser check of
  title/lang, SRER preselect, registry, Enter on a QC flag, TALL hero 37.0 m, SRER banner; PDF report renders with the screened biggest list.
  `manifest.json` from the manual derived-bytes workflow on this branch.
- **Independent review (Opus 5.5 at max; Fable limit reached):** applied. The screen is per measure
  (a bad height leaves the tallest extremes only, a bad diameter the biggest only, the ratio rule both);
  heights compare intact live records only ("broken" and "physically damaged" statuses excluded);
  size_spike rows carry the other-event reference median; the candidate inspector lists
  `R/size_plausibility.R` as a runtime file (hash re-pinned); banner copy says "is blank on these
  pre-March-2020 records", "two or more" and "mostly" only for a true majority. Network: 297 flagged
  rows of 527,000 (244 live).
- **Interim:** until v3 is rebuilt, the network ranking, threshold search and map popups still read the
  bundled index (TALL 85.6 m first) while the TALL hero shows 37.0 m.
- **Next action:** Tim reviews and merges this branch after exact-head CI is green; then the stacked
  `claude/veg-contract-v3` PR, once its official v3 candidate is promoted.

### 2026-10-21 MST - contract v3: multi-bole Option A, size screen in bundles, no personnel fields / [Claude]

- **Scope:** branch `claude/veg-contract-v3`, stacked on #18 (`claude/veg-shell-wave2`). Contract
  `NEON-VST-DP1.10098.001-v3`: a lettered tree-form bole whose parent tag has a bole >= 10 cm DBH in
  the same plotID x eventID no longer holds the plot-event (independent copies in the builder,
  `global.R`, `verify_bundle.R`, `write_data_quality_audit.R`). Option A keeps every tree-channel
  estimand on boles >= 10 cm (basal area, density, QMD, growth, mortality cohort, status snapshot).
  The shared size screen sets `tallest_m` / `biggest_diam_cm` per measure in the builder and
  `derived_parity.R`; `opportunity_source` drops measuredBy/recordedBy; the demo sample is SRER; the
  taxa index tests `is_species` row-wise (lint L13).
- **Code only.** The committed family is still v2, so CI on this branch is red by design and it must
  not merge before an official v3 candidate is promoted onto it (the runtime gate would HOLD production).
- **Local smoke:** a v3 family re-derived from the committed v2 rows passes every gate except the
  three checksum ledgers only the official build writes. Before -> after: STEI tree BA 8.18 (n=5) ->
  17.49 (n=17), mortality 0.00 %/yr (2 plots) -> 0.44 [0, 0.90] (7 plots); GUAN held_metric_invalid
  46 -> 1, sampled 10 -> 55, BA 2.81 -> 5.06; HARV tree mortality 1.29 %/yr (2 plots) -> 3.70
  [0.50, 6.89] (5 plots); TALL tallest 85.6 -> 37.2 m, network top WREF 60.5 m; tree_supported
  plot-events 1163 -> 1580.
- **Review:** independent review on Opus 5.5 at max (Fable limit reached); its findings are applied
  here and in #18.
- **Rebuild route:** owner labels the PR `build-vegetation-candidate`; run
  `scripts/validation/inspect_vegetation_candidate.py` on the `vegetation-release-candidate-<sha>-<run>`
  artifact; promote its allowlisted payload byte-for-byte with the CI-required review surfaces (cover,
  social card, og-image, receipts, science docs) in one push; exact-head CI; Tim merges after #18.
- **Owner decisions left open:** Option B (2.5-10 cm secondary boles in basal area);
  `supported_legacy_schema` for pre-2020 events (growth and mortality only); rewriting git history to
  remove the committed measuredBy/recordedBy values.
- **Next action:** label this PR, inspect and promote the validated v3 candidate, merge after #18.

### 2026-10-26 MST - contract v3 complete: cedar's rulings, official candidate promoted / [Claude]

- **Scope:** PR #19 (`claude/veg-contract-v3` to `main`, rebased after #18 merged). Adds cedar's
  2026-10-26 rulings to v3: `supported_legacy_schema` (pre-2020-03-10 blank-field events, change
  history only), 57 reviewed partial events and 47 reviewed disturbance remarks
  (`scripts/curation/`, build stops on a missing, stale or orphan row), superseded and duplicate rows
  skipped by every estimate, `plant_id` parent-tag plant identity, the 5 cm measuring-point rule, the
  tree-first default channel, held-plot and cacti disclosures, and growthForm carried forward to
  status-only rows. Independent copies: `global.R`, `verify_bundle.R` (also plant_id, S4, curation
  cross-checks and a size-extremes oracle), the audit (schema v3, `n_supported_legacy_schema`), the
  inspector (re-pinned) and `derived_parity.R`.
- **Candidate:** refresh run `40360523712` on `99fd0a2` (probe_token, fetch_raw and build_candidate green;
  the two isolated candidates byte-identical). Artifact
  `vegetation-release-candidate-99fd0a29b18a4db9e2908257e66e9a0fc374a919-40360523712` passed
  `inspect_vegetation_candidate.py` (55 files, 54 payload paths, audit schema v3, manifest R 4.5.2 with
  91 packages and 71 runtime files, terra 1.8-50). Its 54 payload paths are promoted byte for byte:
  bundle family SHA-256 `6e538d472b43e949911d5775a665f4fc1993dfd82a2f06f0da3db83167462fa1`, raw
  digest `e8d78dd7...3e29` unchanged.
- **Numbers (official family):** default channels 31 tree / 6 shrub / 5 unavailable (v2: 19 / 18 / 5);
  supported tree plot-events 1,621 (v2: 1,163); legacy-schema events 2,071 tree and 2,454 shrub; TALL
  tallest 37.2 m (network top WREF 60.5 m); GUAN tree BA 5.06 ± 0.58 m²/ha (38 plots); STEI 17.49 ± 3.07
  (17 plots); HARV tree mortality 2.47 %/yr (95% interval 1.79 to 3.31, 40 plots); SRER shrub mortality
  0.69 %/yr (0.05 to 2.86, 11 plots); JERC tree plots 10 to 20, OSBS 20 to 30; SJER 111 to 51 plants.
- **Review:** one final review on Opus 5.5 at max (Fable limit); nine findings, all applied in `648bc66`: mortality back to every-row-dead,
  reviewed partial events never legacy, cacti counted at each plot's latest visit, held-plot copy and
  visit-conflict wording, species plants per taxon, plant-card chips, the verifier's empty-CSV crash,
  and two codebook rows. JERC shrub mortality reads 9.6 %/yr after the first fix (36.96 before).
- **Merge order:** after the Atlas adds v3 adapter support (note left for cass); normal merge commit.
- **Next action:** Tim merges #19 after the Atlas v3 support lands; then confirm the post-deploy
  revision check and the SRER, TALL and HARV live numbers.

### 2026-12-04 MST - December polish: snapshot-only CRAN, L13, em dashes, walk fixes, README / [Claude]

- **Scope:** branch `polish/2026-12-cleanup` from `main` `ac3a2b1`, opened as a draft PR for the lead
  to merge. No bundle, statistic, estimator, QC rule or data schema changed. `terra` stays 1.8-50 and
  `neonUtilities` stays out of `manifest.json`, which changes only through the CI promotion below.
- **Refresh failure:** scheduled run `47115893633` (2026-12-03) passed `probe_token` and `fetch_raw`,
  then failed in `build_candidate` at the moving-repository gate: the bare names `shiny` and
  `rsconnect` resolved 1.15.0 and 1.12.0 from `https://cran.rstudio.com` instead of the 2026-07-15
  snapshot, because `setup-r` adds a moving CRAN mirror beside the dated snapshot. Per the suite
  ruling (proven on Small Mammal #102), every `setup-r` step in CI, both refresh lanes and the manual
  regeneration now sets `cran:` to the 2026-07-15 snapshot, and the cache keys roll
  (`vegetation-geo-closure-v7`, `vegetation-release-fetch-r452-2026-07-15-v2`). This branch first
  pinned every direct package instead (`11e6cd5`); `7354f40` drops those pins and restores main's
  package lists. There is no December candidate. The schedule pins
  RELEASE-2026, so the missed run would have rebuilt the same release and no data is lost; the next
  scheduled run is 2027-01-03 13:17 UTC, or the lead dispatches one after this merges.
- **Refresh contract (unchanged):** artifact-only. Every job reads only; there is no review branch,
  notify job or keepalive, and data reaches `main` only through a PR labelled
  `build-vegetation-candidate`. This differs from the suite's review-branch publisher; changing it is
  the lead's decision.
- **Lint L13 (`scripts/bundle_veg_data.R:802`, `vst_taxa_index()`):** the pattern is real and has no
  effect on the committed data. Rebuilding every bundle's taxa index with the old and the reordered
  function gives identical results at 42 of 42 sites (1,275 taxon rows, 1,192 species-level), equal to
  the index stored in each bundle. Reordered with the same hunk as #19.
- **Copy:** no em dash is left on the cover, in any app string, in the PDF report, in `DEPLOY.md` or in
  the check scripts (the ones left in `R/` and `www/` are code comments). Missing values show an en
  dash. The cover gate fails on any em dash. One event reads "1 event".
- **Walk fixes:** the story list, the post-load scroll position, the QC report download (it sat in a
  popover Shiny never binds), Sites by size opening on "0 of 74", double download icons, the champion
  pill double ring, off-centre search radios, three-line quick-pick chips, the basal-area bar labels,
  and HTML escaping of data names in popups.
- **Removed (one reference each, its own definition):** `valid_source_receipt`, `valid_site_index`,
  `valid_search_index`, `valid_veg_bundle`, `fmt_int`, `state_choices`, `sites_in_state`,
  `site_label`, `state_names`, `vst_size_plausible`. `classify_structure` stays until #19 lands.
- **Local PASS (macOS, R 4.5.2, not the pinned Ubuntu closure):** every CI step except the OpenBLAS
  check and the manifest regeneration, which need CI's closure: parse, `node --check` on the four
  scripts, the candidate inspector's help and hash, `check_cover.mjs`, `check_browser_contracts.mjs`,
  build-script portability, the source family (`3e62514d`, 42 sites), the bundle contract fixtures,
  `test_helpers.R`, the search index rebuilt twice byte-identical and equal to the committed file
  (`c4d14504`), `verify_bundle.R`, `verify_derived_parity.R`, the runtime bundle gate, the offline app
  source with 42 bundles, `verify_manifest.R` on the promoted manifest (69 files, 91 packages), and
  `git diff --check`. Suite lint on this worktree: 0 red, 3 yellow (L10, no copied-code header on the
  three shared chrome files), down from 11 yellow on `main`; L6, L13 and L14 are cleared.
- **Headless walk (Playwright Chromium, 1440x900 and 375x812, final code):** SRER and SJER through
  the picker and HARV through its map card, with every tab and the main interactions on each: no
  console error, page error, output error, horizontal overflow, visible em dash or zero-width widget,
  and 52 of 52 downloads produced valid files (CSV, ZIP, PDF, PNG). NOGP, which has no supported
  census, shows "No supported census is available for this site; that is held, not zero." and keeps
  the picker in view.
- **Live app (one load, `main` at `ac3a2b1`):** HTTP 200, title and `lang="en"`, SRER loads with one
  tap on Load and shows the same four numbers as this branch (318 live shrubs and saplings, 16 species,
  7.4 m, 73.5 cm). The live first screen still shows two em dashes; this branch removes them.
- **Reported, not changed (needs cedar or the lead):** `plantStatus` "Lost, presumed dead" (3,814 rows
  at 36 sites) matches both `grepl("Dead")` and `grepl("Lost")` in `R/veg_helpers.R` (lines 503-504,
  686, 1147-1149, 1182-1184, 1380-1381), so it counts as a death although `docs/SCIENCE-CONTRACT.md`
  censors lost fates. Censoring it would move three shrub-channel mortality rates (HEAL 2.34 to 2.22,
  MLBS 3.38 to 2.83, WREF 3.51 to 3.33 percent per year) and three status snapshots (CLBJ, HEAL,
  MLBS); SRER and the resurrection flags (189) do not change. The plant card counts raw visits
  ("2 events" for SRER.02851) while Champions counts supported events ("1 event" for the same plant).
- **CI on PR #21:** run `47462746976` (head `745998a`) installed the closure from the 2026-07-15
  snapshot only and failed only at "Require committed derived bytes to match the validator", as
  expected. `f41b2fe` promotes that run's validated `manifest.json` byte for byte (sha256
  `bf2e850d...79af`). Against the old manifest, only these change: the 10 runtime-file checksums,
  glue 1.8.1's `Built` stamp and pak install metadata on bslib 0.11.0. The 91 package versions,
  sources and repositories are the same, `terra` is 1.8-50 and `neonUtilities` is absent. Run
  `47464297825` on `f41b2fe` passed every step, and its log never names `cran.rstudio.com`. The
  refresh lanes have not run since the fix.
- **Fetch lane (`fetch_raw`, R 4.5.2):** CI and `skip_download` never reach it, so it was checked on
  paper. Its whole hard closure (46 packages) resolves from the 2026-07-15 jammy PACKAGES index
  alone. That gives neonUtilities 4.0.1 (the token floor, and the version
  `data/source/vegetation-fetch-runtime.txt` records) and arrow 24.0.0, and the highest R floor is
  4.2 (duckdb). The 2026-12-03 fetch instead built neonUtilities 4.1.1 and arrow 26.0.1.1 from
  `cran.rstudio.com` and saved them to the `-v1` fetch cache on `main`. `build_candidate` likewise
  saved shiny 1.15.0 to `geo-closure-v5`. The key roll leaves both caches unused. neonUtilities NEWS
  after 4.0.1 changes nothing in authentication or signed URLs.
- **Next action (lead):** mark #21 ready and merge it before about 2026-12-21, when the 60-day
  schedule cliff counts from `main`'s last commit. Then dispatch `refresh-data.yml` once to prove
  `fetch_raw` and `build_candidate` under `cran:`. Then rebase #19: five hunks (`server.R` 4,
  `ui.R` 1), `README.md`, and an append-only clash at the end of this log. Take #19's side in each
  code hunk, carry its v3 changes into the README metrics table, and drop its `neonUtilities@4.0.2`
  pin in `fetch_raw`: the 2026-07-15 snapshot holds 4.0.1, which meets the token floor.

### 2026-12-04 MST - suite `check` and `live` workflows / [Claude]

- `ci.yml` and `regenerate-manifest.yml` are replaced by the suite's `check.yml` (job `check`) and
  `live.yml` (job `live`). The app's own steps are in `ci/test.sh`, settings in `ci/app.conf` and
  `ci/packages.txt` (the same 26 packages, snapshot, R 4.5.2 and cache key `vegetation-geo-closure-v7`).
- `manifest.json` is no longer compared byte for byte with a rebuild. File checksums are checked
  against the files (`node ci/manifest.mjs fix` repairs them); package names, versions and sources
  are compared with a fresh build. `scripts/verify_manifest.R` still runs on the committed file.
- `data/search_index.rds` is compared with a rebuild as R objects, not bytes.
- Dropped: the OpenBLAS probe, the exact-revision proof, the build-twice steps, the offline source
  step (the shared step starts the app instead), `git diff --check` and the derived-bytes artifact.
  `scripts/test_build_script_portability.R` no longer reads `ci.yml`.
- `live` has no build identity to read, so it compares the `www/` files Connect serves with
  `manifest.json` (16 files matched on 2026-12-04). A failure opens "Production health: Vegetation
  Structure post-deploy check failed".
- `refresh-data.yml` is unchanged.

### 2026-12-04 MST - `live` proves the served revision / [Claude]

- The first page now carries `<meta name="neon-app-revision">` with the md5 of `manifest.json`
  (`APP_REVISION` in `global.R`, the tag in `ui.R`), as Mosquito Pulse does. `ci/app.conf` sets
  `REVISION_META=neon-app-revision`, so `live` fails until Connect serves the merged commit's
  manifest, not only its `www/` files. This supersedes the "no build identity" line in the entry above.

### 2026-12-04 MST - #19 merged with `main` (suite CI, README, MIT) / [Claude]

- **Scope:** merge commit of `origin/main` (`402f4da`) into `claude/veg-contract-v3` at the promotion
  commit `9340869`, so the promoted family keeps its validated parent. No bundle, index, ledger,
  curation file or estimator changed; `data/` and `data-sample/` are byte-identical to `9340869`.
- **CI:** `main`'s files win. `ci.yml` stays deleted; the PR's `post-deploy.yml` is dropped because
  `live.yml` checks the served revision (the `ddl-build-digest` meta and `scripts/check_build_digest.py`
  stay for a manual check). Every file under `ci/` and `.github/workflows/` equals `origin/main` except
  `ci/test.sh` (the inspector hash re-pinned to `c5193f55…11d4`, as the PR did in `ci.yml`) and
  `refresh-data.yml` (the `skip_download` contract id and its description read v3). The PR's fetch
  summary step, 35-day retention and `neonUtilities@4.0.2` fetch pin are not carried: the fetch lane now
  resolves from the 2026-07-15 snapshot, which holds 4.0.1, the token floor. The next official
  candidate will record `neonUtilities=4.0.1` in its fetch runtime; the raw digest is the check.
- **Code:** `server.R` (4 hunks) and `ui.R` (2) take the v3 side, which already carries main's em-dash
  fixes; `ui.R` keeps both meta tags (`ddl-build-digest` and `neon-app-revision`).
- **Docs:** README is main's version with the v3 rules folded into "How the numbers work", the
  walkthrough's HARV and SRER change numbers, the v3 build in "Data" and the contract rule in deploys.
  DEPLOY, RELEASE-CHECKLIST, project-status and data-bundling-pattern name `live`, `check` and
  `ci/test.sh` instead of the removed workflows. `manifest.json` is main's with `node ci/manifest.mjs fix`
  (packages identical to main; adds `R/build_receipt.R` and `R/neon_issue_log.R`; terra 1.8-50,
  no neonUtilities).
- **Verified (this Mac, R 4.5.2, 2026-12-04):** `bash ci/local.sh` passes on the merge. The app on
  port 7416 loaded SRER, HARV and STEI on all nine tabs at 1440 and 390 px with zero console errors,
  no Shiny error and no horizontal overflow. The PR's v3 numbers reproduce from the merged tree, except
  GUAN's "1" held-invalid tree event, which is 1 after 2020-03-10 and 5 in all events. Main's committed
  v2 index defaults 4 tree / 33 shrub / 5 unavailable, not the PR's 19 / 18 / 5. The Atlas adapter on
  `master` (`b2cf4de`) reads the v3 family and gives the same `veg_ba_ha` as on v2 at all 41 Atlas sites.
- **Open, not fixed here:** `tree_growth()`, `tree_qc_flags()` and `tree_qc_site()` still test
  `grepl("Dead|Downed")`, which matches "Lost, presumed dead" (resurrection and QC paths; mortality uses
  the exact-token map). SOAP has no disturbance label, so its 6.06 %/yr tree mortality (2015 to 2023)
  includes the 2020 Creek Fire without a note.
- **Next action:** the lead decides when #19 merges.

### 2026-12-04 MST - sampling-effort disclosure (runtime only) / [Claude]

- **Scope:** branch `effort/2026-12` from `main` at `29063f2`. No change under `data/`, `data-sample/`,
  `scripts/curation/`, `scripts/validation/`, the builder, the index builders or workflows.
- **Changed:** `R/sampling_notes.R` (`SAMPLING_NOTES`, `sampling_notes_for()`,
  `sampling_effort_table()`); one "How this site was sampled" modal reached from the density, growth and
  mortality banners and the network chart; the density banner keeps one plot-base sentence; growth and
  mortality name their plot base and census span; `VEG_GROWTH_MIN_PLOTS` 3 to 5; one exact-token
  plantStatus map (`VEG_STATUS_MAP`) replaces the three `grepl("Dead|Downed")` calls (closes the open item
  above); hero counts carry their plots and measured stems; map dots sized by `density_ha`; the network
  chart compares same-default-channel sites with plot counts; Growth tab phone fixes; PDF page 2 and
  `sampling_notes.csv` / `sampling_effort_by_year.csv` in the zip. SOAP, JERC and OSBS carry disturbance
  notes, and SOAP a second one saying its mortality spans the fire (closes the SOAP item above).
- **Verified (this Mac, R 4.5.2):** `bash ci/local.sh` passes (search index rebuild identical,
  derived parity, bundle and runtime gates, manifest 72 files). Before/after over all 42 sites x 2
  channels: no stand, mortality or status-snapshot number moves; growth moves at TEAK, DELA and KONZ
  (default channel) and seven non-default channels; KONZ tree growth is withheld by the 5-plot floor.
  Playwright at 1440 and 390 on SRER, SOAP, STEI, HARV: zero console errors, no page-level horizontal
  overflow, no 0-width widget.
- **Next action:** the lead reviews draft PR `effort/2026-12`; consider per-channel dot scaling on the
  map (shrub stems/ha dwarf tree stems/ha).

### 2026-12-05 MST - climate card and yearly growth feed (shared layer 2026-12-2) / [Claude]

- **Scope:** branch `drivers/2026-12-2` from `main` at `b53af40`. No change to the site bundles,
  `data-sample/`, the builder, curation or the fetch lane.
- **Layer:** `R/climate.R`, `data/driver_priors.csv`, `data/climate.rds` and `scripts/test_climate.R`
  copied byte for byte from `climate-v2/` (md5s as in its SYNC.md section 1). The table marks
  `veg_dbh_increment` testable "no", so no card returns r or p and the app draws no scatter.
- **Card:** top of the Change tab, above the growth row, as wide as the growth column from 768 px up.
  It prints the layer's lines from `climate_driver_test(CLIM, site, "veg_dbh_increment", y)`, with y
  the feed's non-thin years on the latest plot set; SOAP adds one Creek Fire line. "Why this driver,
  and the years behind it" opens the reason and source, why a tape step is too coarse for a yearly
  test, the years per plot set and the Daymet source. Over 42 sites: 14 "Not tested in this release"
  (13 "n of 6 years so far", SERC "6 years on file") and 28 with no stated driver (27 with a "Waiting
  for" line; PUUM's table row has no waiting text).
- **Feed:** `scripts/build_annual_signals.R` writes `data/annual_signals.rds`
  (`neon-annual-signals-v1`) from the committed bundles: 210 rows, 30 sites, 2016 to 2024, 73 thin,
  each note "context only, not tested against weather". No rows at GUAN, JORN, LAJA, MOAB, ONAQ and
  SRER (no honest yearly series) or at CPER, DCFS, DSNY, NOGP, SOAP and WOOD (no tree pair a year
  apart; SOAP's 141 pairs are all 2015 to 2023). `tree_growth()` and the feed share `.growth_events()`.
- **Publish list and CI:** `data/driver_priors.csv` in `veg_app_files()` and `ci/app.conf`; manifest by
  `node ci/manifest.mjs fix` (77 files, terra 1.8-50, no neonUtilities). `ci/test.sh` rebuilds the feed
  and requires the committed bytes, then runs `check_annual_signals.R`, `test_annual_signals.R`,
  `test_climate.R` and `climate_ci_check()`. `refresh-data.yml` rebuilds the feed in each candidate,
  runs the same two climate lines and lists the feed and both climate files in `expected_paths`, so
  they are in `CANDIDATE-SHA256SUMS.txt`. The candidate inspector lists them too, plus
  `R/sampling_notes.R`, which it had missed since the sampling-effort pass; its pin moved in
  `ci/test.sh` and `docs/data-bundling-pattern.md`.
- **Verified (this Mac, R 4.5.2):** `bash ci/test.sh` and `BOOT_PORT=7451 bash ci/local.sh` pass
  (manifest 77 files). A local stand-in for the refresh's skip_download build (two candidates from
  `git archive HEAD`; the workflow's build steps, leaving out `write_manifest.R` and the gates
  `ci/test.sh` already runs) matched the workflow's 57-path inventory in both candidates, gave
  identical sha256 lists, and kept the committed bytes of the feed, the climate files, both indexes
  and the manifest. Playwright at 1440 and 390 px on SRER, SOAP, HARV and SERC: zero console errors, no
  overflow.
- **Not verified:** the workflow on GitHub (not dispatched), `write_manifest.R` on the pinned runner, the
  Connect deploy, dark mode.
- **Next action:** the lead reviews the draft PR and settles the open items in its body.

### 2026-12-05 MST - shared climate layer 2026-12-3 re-copied into the draft / [Claude]

- **Scope:** the same branch, `drivers/2026-12-2`, draft PR #26. A re-copy only; the entry above stays as
  the record of the first build on 2026-12-2, which never merged.
- **Copied byte for byte** from `climate-v3/`: `R/climate.R` (md5 `bb8fc3a7`), `data/driver_priors.csv`
  (`1d82047d`) and its test as `scripts/test_climate.R` (`bd4ad47a`). `data/climate.rds` is unchanged
  (`7996ccc3`). The version comments in `global.R` and `ci/test.sh` follow; `node ci/manifest.mjs fix`
  changed three checksums (the two layer files and `global.R`).
- **Cards:** no tier change; 18 cards change. 14 state an expectation (13 read "n of 6 years so far",
  SERC "6 years on file") and 28 state none, each now saying what it waits for, PUUM included ("Waiting
  for a dated list of droughts and storms, to set against growth between readings."). The table's
  reasons name no site: SOAP's reads "No annual remeasure reaches 6 years.", and the app's own line still
  names the Creek Fire. RMNP and YELL wait for "a tree-ring or growth study that gives the sign at this
  elevation". No app test pinned the old sentences; `scripts/test_annual_signals.R` passes unchanged.
- **Verified (this Mac, R 4.5.2):** `BOOT_PORT=7451 bash ci/local.sh` passes: 86 climate checks with 5
  skipped, `climate_ci_check` ok, the feed matches a rebuild, manifest 77 files. Playwright at 1440 and
  390 px on SRER, HARV, PUUM, SOAP and RMNP: zero console errors, no overflow, every card in view; shots
  in `neon-polish-2026-12/shots/drivers-v3/veg/`.
- **Not verified:** the refresh workflow on GitHub (not dispatched) and the Connect deploy.
- **Next action:** the lead reviews draft PR #26.

### 2026-12-05 MST - ready after the flush, the picker after a ?site= link, the About site code / [Claude]

- **Scope:** branch `fix/ready-after-flush` from `main` at `9d025b8`, a draft PR to `main`. Runtime:
  `server.R`, `www/app.js`, `www/styles.css`. Checks: `scripts/test_ready_signal.R` (new, run by
  `ci/test.sh`), `scripts/check_tab_after_load.mjs` (new, run against a started app) and two contracts
  in `scripts/check_browser_contracts.mjs`. `node ci/manifest.mjs fix` changed three checksums. No
  change under `data/`, `data-sample/`, the builder, curation, validation or workflows, and the refresh
  inventory (`expected_paths`, the pinned inspector) names no file this adds.
- **Ready after the flush:** `ingest()` sent `countUp` and `loadDone` on the same line as
  `nav_select("tabs", "overview")`. A custom message goes out at once and the tab switch waits for the
  end of the flush, so "ready" reached the browser first: the overlay lifted, focus moved, and a tab
  chosen in that moment was switched back to Overview when the flush landed. Both messages now go from
  `session$onFlushed(..., once = TRUE)`, and `animateCount()` no longer calls `smtLoadDone()` (the hero
  renders partway through that same flush). Refused loads keep their early `loadDone`; they queue no
  tab switch.
- **Picker after a ?site= link:** the picker's first render reached the map while it was hidden, and
  the leaflet widget holds such a render until its own `resize()` runs. A window resize does not call
  it, so "change site" showed the zoom buttons and nothing else. The `kickMaps` handler now also calls
  the widget's `resize()` once the map has a width.
- **About dialog site code:** `.si-code` (used only in that dialog's title, `server.R:433`) takes the
  title bar's own text colour. Measured on the rendered SRER dialog with composited backgrounds: light
  1.11:1 (`#5a6a82` on `#256f41`) before and 6.12:1 after; dark 1.28:1 (`#a4c0aa` on `#4eb86a`) before
  and 6.96:1 after, the same as the title beside it.
- **Verified (this Mac, R 4.5.2, Playwright 1.62.1 with Chromium 151, port 7432):** before is a
  `git archive` of `main` at `9d025b8`, after is the branch's runtime files. Another tab is clicked in a
  microtask right after the ready routine runs, then read 2 s later.

  | | before | after |
  |---|---|---|
  | cold `?site=` SRER, HARV, KONZ x 3: tab kept | 0 of 9 | 9 of 9 |
  | site changes in one session: tab kept | 0 of 3 (started from the bare address: after a `?site=` link the picker was blank) | 3 of 3 (started from a `?site=` link) |
  | ready before the hero names the site | 9 of 9 cold, 3 of 3 changes | 0 of 9, 0 of 3 |
  | count-ups at their targets when read | 9 of 12 (the 3 HARV cold runs read 0 to 6 of 1,383: the values came about 1.7 s after ready) | 12 of 12 |
  | `?site=` kept in the address | 12 of 12 | 12 of 12 |
  | focus at ready | the page body on cold loads (no overlay, nothing to restore); the Overview tab link in main on site changes | the same |
  | console errors | 0 at 1440 px | 0 at 1440 px and 0 at 390 px (390: 9 of 9 and 3 of 3 kept) |

  On `main` the tab switch landed 440 to 1,778 ms after ready on cold loads and 37 to 61 ms after it on
  site changes. `scripts/check_tab_after_load.mjs` fails 4 of 4 on `main` (3 cold loads switched back;
  the picker blank after a `?site=` link: 0 layers, 0 tiles, 1092 px wide) and passes 7 of 7 on the
  branch (the picker has 50 layers and 10 tiles after the link, 52 and 20 after HARV).
  `scripts/test_ready_signal.R` fails 6 of its 7 checks on `main`'s files, and the two new browser
  contracts fail there too. `BOOT_PORT=7432 bash ci/local.sh` passes: 7 ready-signal checks, the browser
  contracts, the bundle, parity and runtime gates, manifest 77 files, 86 climate checks with 5 skipped,
  boot ok.
- **Not verified:** the deployed app, GitHub CI on the pull request, WebKit and Firefox, a person's own
  click timing on a slow network (the check clicks in a microtask, the tightest case it can make), dark
  mode outside the About dialog.
- **Next action:** the lead reviews the draft PR.

### 2026-12-06 MST - the loading overlay's safety net / [Claude]

- **Scope:** the same branch, `fix/ready-after-flush`, draft PR #27, on the lead's decision after the
  entry above. The hero count-up no longer lifts the overlay, so a load path that never sends `loadDone`
  would hold the page until a reload.
- **Changed:** `smtLoadStart()` in `www/app.js` keeps its 25 s note, adds a second note at 90 s ("Still
  working after 90 seconds. This notice closes in 5 seconds; if the place has not opened, choose it
  again.") and calls `smtLoadDone` 5 s later. Each step is stored in `smtSafetyTimer`, which
  `smtLoadDone()` and the next `smtLoadStart()` clear first, so an earlier load's lift cannot close a
  later load's overlay. Small Mammal's own net (`www/app.js:220` there) leaves its 5 s step untracked.
  `scripts/check_browser_contracts.mjs` had forbidden any timer that lifts the overlay; that rule came in
  with `c63a65b` (2026-07-19), which also removed the old 4 s net while the count-up still lifted the
  overlay. It is replaced by a rule that requires this net and allows no other timed lift. The wording of
  check 6 in `scripts/test_ready_signal.R` follows. `scripts/check_tab_after_load.mjs` gains a safety-net
  section on Playwright's clock, because the app has no test hook for its timers.
- **Verified (this Mac, R 4.5.2, Chromium 151, port 7432):** the browser check passes 11 of 11 on the
  branch: the 7 tab and picker checks, and the overlay up at 89 s with the 25 s note, up at 91 s with the
  90 s note, down with the page usable at 96 s, and a start right after a `loadDone` at 92 s still up 10 s
  later. It fails 2 of 5 on the previous head `2d47fcf` (still up at 96 s) and 1 of 5 on a copy with the
  lift step untracked (the second start's overlay lifted early). The new contract rule fails all 8
  mutations tried and passes the branch. `BOOT_PORT=7432 bash ci/local.sh` passes; `node ci/manifest.mjs
  fix` changed one checksum (`www/app.js`).
- **Not verified:** the deployed app, and a real load that runs past 95 s (the net was driven by calling
  `smtLoadStart()` with no load behind it).
- **Next action:** the lead reviews draft PR #27.

### 2026-12-06 MST - climate layer 2026-12-4, `climate_nbsp()` on the climate card, the CI template's setter scan and phone session / [Claude]

- **Scope:** branch `layer/2026-12-4` from `main` at `ef0c11b` in its own worktree, a draft PR to `main`,
  following `neon-polish-2026-12/BATCH-2026-12-06-RULES.md` and the 2026-12-4 rollout brief. Runtime:
  `R/climate.R`, `data/driver_priors.csv`, `R/annual_signals.R`. Checks: `scripts/test_climate.R` (the
  release's test) and `scripts/test_annual_signals.R`. From the suite CI template at TG-Data-Apps
  `990deec`: `.github/workflows/check.yml` (one step name), `ci/README.md`, `ci/local.sh`, `ci/parse.R`,
  the new `ci/phone.mjs`, `ci/setter-priority.R` and `ci/setter-priority.allow` (empty), and the phone
  lines in `ci/app.conf`. `node ci/manifest.mjs fix` changed three checksums (the two layer files and
  `R/annual_signals.R`). No change to the bundles, `data-sample/`, the builder, curation, validation or
  the refresh workflow; no NEON request.
- **Copied byte for byte** from the 2026-12-4 release: `R/climate.R` (md5 `e30e92d5`),
  `data/driver_priors.csv` (`97cccfda`) and its test as `scripts/test_climate.R` (`14b198e3`).
  `data/climate.rds` is unchanged (`7996ccc3`). The release is wording only and changes no tree-growth
  row, so no card here changes its text. The version comments and docs that name 2026-12-3
  (`global.R:63`, `ci/test.sh:82`, `README.md:151` and `:181`, `docs/SCIENCE-CONTRACT.md:233` and `:241`)
  stay: the rollout brief changes only a pin a test needs, and none here does.
- **`climate_nbsp()`** puts a no-break space beside the "=" in "r = " and "p = " and before a degrees C
  value. In `R/annual_signals.R`: the `line()` helper (`:363`), which writes every card line (setting,
  driver, caveat, note, pixel caveat and the app's own site note), and the detail's setting line
  (`:439`). Not the line under "Why this driver" or "A test waits for" (table text). No card or detail at
  the 42 sites prints an r or a p (tree growth is not tested in this release); 8 setting lines hold a
  degrees C value: DELA, DSNY, GUAN, JERC, LAJA, LENO, OSBS and TALL. The app's own statistics stay as
  they were: the scatter hover text "Spearman r = ..., p = ..." (`server.R:1024`) and the screen rule in
  `ui.R:194`.
- **Checks:** a new section in `scripts/test_annual_signals.R`, "A degree value stays on one line of the
  page", with four checks: the `line()` helper's text goes through `climate_nbsp(x)`; the detail's
  setting line goes through it and nothing else in the detail does; the card and detail of the 8
  degree-value sites hold each value bound by U+00A0 and none with a plain space; `banned()` still finds
  an r or a p that `climate_nbsp()` has bound. With `main`'s `R/annual_signals.R` (the new layer and test
  beside it) the section stops at its first check, exit 1. `banned()` now reads U+00A0 as a space: R's
  `\s` and `[[:space:]]` do not match U+00A0, so a bound "r = " would otherwise slip past the "no card or
  detail has an r, a p" check. With that fold removed the guard check fails, exit 1.
- **Measured (this Mac, macOS 27.2.1 arm64, R 4.5.2, shiny 1.14.0, Playwright 1.62.1 Chromium; `main`
  from `git archive`; `VST_LIVE=0`, no token):** for each line on screen in the card and the open detail
  that holds a degrees C value, a DOM Range from the number to the end of "°C" and the line boxes
  `Range.getClientRects()` returns. At 375 and 1440 px, 0 of 14 values broke at 7 sites on `main` and on
  the branch; the branch holds U+00A0 in all 14. A width scan from 320 to 480 px in 4 px steps broke 7 of
  574 on `main` (GUAN's "3 °C": the card at 332 to 344 px, the detail at 320 to 328 px) and 0 of 574 on
  the branch. 0 console errors.
- **LAJA, outside this change:** a `?site=LAJA` load never names LAJA in the hero band within 120 s, on
  `main` and on the branch alike: the site input reads LAJA, with no notice and no console error. Not
  looked into; LAJA's degree value is covered by the rendered check above, not in a browser.
- **Refresh inventory:** the layer adds no file. `data/` and `data-sample/` hold the same paths as
  `main`; the manifest's 77 keys are `main`'s and equal the inspector's `EXPECTED_RUNTIME_FILES` and
  `veg_app_files()`; `expected_paths` in `refresh-data.yml`, `scripts/validation/inspect_vegetation_candidate.py`
  and its sha256 pin in `ci/test.sh` are unchanged, and no committed receipt or digest pins the bytes of
  `R/annual_signals.R`. Nothing there needed a change.
- **CI template:** `ci/parse.R` runs `ci/setter-priority.R`: "setters ok: 38 observers in 13 R files".
  The 15 shared files equal the template byte for byte; the allow list stays empty.
- **Local:** `BOOT_PORT=7771 bash ci/local.sh` passed (2 min 26 s): 90 climate checks with 6 skipped,
  the annual-signal and climate-card checks, the bundle gates, boot ok, "phone ok: ?site=SRER, then HARV
  through the picker, at 390 px; the band named HARV 1330 ms after Explore; no update refused", manifest
  77 files. `NODE_PATH=/nonexistent BOOT_PORT=7773 bash ci/local.sh` passed (2 min 17 s) with the one
  line "phone check skipped: Playwright cannot be imported".
- **Not verified:** the pull request's CI at the time of this entry, WebKit and Firefox, a real phone, the
  deployed app, LAJA in a browser, the refresh workflow on GitHub (not dispatched).
- **Next action:** the lead reviews the draft PR.

### 2026-12-09 MST - dialog focus returns to the opener / [Claude]

- `www/dialog-focus.js`, the shared suite block (version 4, byte copy, md5
  `8f62d373fa194fc91c31a124a2ef33ed`), loaded in `ui.R` right after `pincards.js` with `asset_url()`;
  it joins the inspector's runtime list (new sha256 pin in `ci/test.sh`). The phone session checks it
  through `DIALOG_OPENERS` in `ci/app.conf` (template `ci/phone.mjs` md5
  `e36cabf38645d40ddc859727a9320336`). **Next action:** the lead reviews the draft PR.

### 2026-12-15 MST - climate layer of 2026-12-15, and the size screen's p kept on one line / [Claude]

- **Scope:** branch `fix/stat-line-breaks` from `main` at `4f146c0` in its own worktree, a draft PR to
  `main`, following `neon-polish-2026-12/BATCH-2026-12-15-BRIEF.md`; a bounded worker for the lead.
- **Copied byte for byte** from `LAYER-2026-12-15`: `R/climate.R` (md5 `846fe21e`) and its test as
  `scripts/test_climate.R` (`7d518b0a`). `climate_nbsp()` now also binds <, >, and the two or-equal
  signs (typed or as HTML names) beside r and p. No card line changes: the old and new
  `climate_nbsp()` give the same text for all 268 card lines the layer test builds, and no card or
  detail here prints an r or a p.
- **The Size vs growth popover** on the Change tab: its screen sentence now passes through
  `climate_nbsp()` (`ui.R:195`), so "p < 0.05" stays on one line. The growth chart's title
  ("Spearman r = ..., p = ...", `server.R:1024`) stays as it is: Plotly draws it as one line of SVG,
  and the PNG download keeps it.
- **Check:** a new section in `scripts/test_annual_signals.R`, "A statistic in the app's own page
  text stays on one line", reads the parse trees of `global.R`, `ui.R`, `server.R` and `R/*.R` (not
  the layer) and fails on any string with an r or a p and a spaced sign that does not pass through
  `climate_nbsp()`, the chart title aside. With `main`'s `ui.R` and the new layer and test beside it,
  it stops there, exit 1.
- **Measured** (this Mac, Playwright 1.62.1 Chromium, mobile viewport with touch, `VST_LIVE=0`, no
  NEON token, outside requests refused; `main` from `git archive`): SRER, HARV and SCBI at 320, 375
  and 390 px; the Change tab, the climate detail and the Size vs growth popover. A statistic is split
  when its characters sit on more than one line box.
  - r or p with a sign: `main` 9 read, 6 split (after the p at 375 and 390 px, all three sites), 9
    with a plain space; here 9 read, 0 split, 0 with a plain space.
  - "|Spearman r| ≥ 0.15" in the same sentence: 3 of 9 split at 320 px on `main` and here.
    `climate_nbsp()` binds a sign after "r" and a space, not after "r|"; left for the lead.
  - Statistic text the same once a no-break space reads as a space; no console or page errors.
- **Refresh inventory:** no file added. `node ci/manifest.mjs fix` changed two checksums
  (`R/climate.R`, `ui.R`), 78 files. The inspector, its sha256 pin in `ci/test.sh` and
  `expected_paths` in `refresh-data.yml` are unchanged.
- **Local:** `BOOT_PORT=8410 bash ci/local.sh` passed (3 min 10 s): 91 climate checks with 6 skipped,
  the annual-signal checks with the new one, boot ok, "phone ok: ?site=SRER, then HARV through the
  picker, at 390 px", manifest 78 files.
- **Not verified:** WebKit, Firefox and a real phone; widths other than 320, 375 and 390 px; text
  Plotly draws as SVG; the deployed app; the refresh workflow (not dispatched).
- **Next action:** the lead reviews the draft PR and decides on "|Spearman r| ≥ 0.15".
