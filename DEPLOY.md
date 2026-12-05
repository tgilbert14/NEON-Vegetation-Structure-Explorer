# Deploy and release entry point

The app has two public surfaces:

- GitHub Pages serves the Living Poster from `docs/`.
- Posit Connect Cloud serves the bundle-only Shiny app from `main` using the
  committed `manifest.json`.

Do not deploy legacy or locally hand-edited data, indexes, source receipts, or
manifest bytes. Use the exact candidate/promotion workflow in
[`docs/BUILD-TEST-HANDOFF.md`](docs/BUILD-TEST-HANDOFF.md) and complete
[`docs/RELEASE-CHECKLIST.md`](docs/RELEASE-CHECKLIST.md).

## Release path

1. Open the reviewed app/science PR.
2. Have the repository owner apply `build-vegetation-candidate` to that exact
   same-repository PR head. A manual dispatch has no PR review context and is not
   the first-release promotion route.
3. Let the labeled-PR run pull official `RELEASE-2026` with provisional data
   excluded, build all 42 sites twice, verify exact-byte determinism, and upload
   `vegetation-release-candidate-<head_sha>-<run_id>`. The workflow has read-only
   repository permissions and cannot create a branch, open a PR, or push.
4. Download that exact artifact, verify `CANDIDATE-SHA256SUMS.txt`, then promote
   every ledger-listed path (its complete `data/` family, `data-sample/`, source
   receipt, indexes, and validator-produced `manifest.json`) and no unlisted
   artifact-root file onto the same PR branch as one reviewed change.
5. Require the `check` workflow to pass on the PR head. It runs the
   source-family, fixture, parity, browser, cover, manifest and review-record
   gates and starts the app (`ci/README.md`).
6. Merge the reviewed PR. Verify the Pages deployment from `main`. The `live`
   workflow then waits until Connect serves that revision (the page's
   `neon-app-revision` meta equals the md5 of its `manifest.json`, and its `www/`
   files match) and opens an issue if it does not.
7. Verify the public cover and public app at desktop and narrow-mobile widths,
   including a real place load, held/zero states, plant records, and downloads.

## Public URLs

- Living Poster:
  `https://tgilbert14.github.io/NEON-Vegetation-Structure-Explorer/`
- Shiny app:
  `https://019ee110-8fd3-abae-aee3-02ea8e4274c8.share.connect.posit.cloud/`

The Living Poster's launch links are explicit public URLs in `docs/index.html`.
Keep every CTA, the README, and social metadata on the same public share URL;
never use an authenticated Connect content-management URL.

## Runtime and manifest

The public app is bundle-only (`VST_LIVE=0`) and makes no NEON data request at
runtime. After changing, adding or removing a file the app publishes, run
`node ci/manifest.mjs fix` and commit `manifest.json`; it updates the file
checksums and needs no R. Package records come from `scripts/write_manifest.R`
under the pinned R and snapshot; `check` compares their names, versions and
sources with what it installs. The manifest verifier (`scripts/verify_manifest.R`) requires complete HTTPS repository URLs, including archived
geospatial packages such as `wk`; this prevents the missing-protocol Connect
failure seen in the previous deployment.

- **Connect content variable.** The app reads `CARTO_BASEMAP_KEY` at runtime.
  Set it as a Connect Cloud content variable (see `.env.example`), not a repo
  secret. It is a public, rate-limited tile identifier that rides in the tile
  URL, not a credential. Without it the maps fall back to Esri's grey canvas,
  which has no detail past z16 at rural sites, so plot zoom is degraded.
- **Response headers are the platform's.** Connect Cloud controls the HTTP
  response headers; the repo cannot set CSP, HSTS, or `frame-ancestors`. The app
  has no login and holds no user data, so this is accepted as a platform setting.
- **Branch ruleset (owner setting).** `main` should carry a ruleset that requires
  a pull request and the `check` check, and blocks force-push and
  deletion. Tim sets it in GitHub settings; agents do not change it.
- **Served revision.** The suite's `live` workflow (release path step 6) is the
  automatic check after every merge. The page also carries
  `<meta name="ddl-build-digest">`, a sha256 over the sorted `<path>:<md5>` lines
  of the deployed files (`R/build_receipt.R` `veg_app_files()`); compute the
  expected value for a commit with
  `python3 scripts/check_build_digest.py manifest.json` and compare it with the
  live page by hand. Neither proves the package closure or the data science;
  those stay with `check` and the release checklist.

## Routine refreshes

Scheduled and manual refreshes use the same official-release and double-build
gates, but only upload read-only diagnostic artifacts; they do not open or update
a PR. `NEON_TOKEN` is an Actions secret and must never be printed, copied into
artifacts, or placed in repository files. A refresh remains HOLD until its exact
artifact is associated with a reviewed PR, promoted as a complete family, and
merged.
