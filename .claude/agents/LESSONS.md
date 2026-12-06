# LESSONS — NEON Vegetation Structure Explorer (project-local)

> Project-specific institutional memory for THIS app. Agents boot cold: read this on start (grep for your
> own name, `· <agent> ·`) and append a one-line lesson after a run that taught something durable.
>
> The **canonical, cross-cutting** log lives in `TG-Data-Apps/.claude/agents/LESSONS.md`; the deep NEON
> methodology lives in `docs/neonize-playbook.md` (the flagship `NEON-Small-Mammal-Tracker-App` copy is the
> reference). `curator` promotes recurring lessons up. Format + protocol:
> `TG-Data-Apps/.claude/agents/_CONVENTIONS.md`.

## How to write an entry
```
- [YYYY-MM-DD] <agent> · <verdict: confirmed|over-flagged|wrong|gap> · <the durable lesson, one line>
```

## Lessons

<!-- newest at the bottom; append, don't rewrite history. Seeded 2026-07-20 from the flagship's cross-agent pass. -->
- [2026-07-20] connor · confirmed · This app's release gate is byte-exact on BOTH `manifest.json` and
  `data/search_index.rds` (each regenerated twice, must be identical), so both must be deterministic: strip
  source-built `Built` fields, canonicalize the geo-pin lane (`Source`=CRAN, absolute `Repository`), freeze
  floating RSPM aliases by TARGETED text-substitution — never a `jsonlite` reserialize (it mangles
  `writeManifest`'s canonical format AND destroys the exact `url::` tarball refs in `RemotePkgRef`) — and
  pin `platform`=4.5.2 + `locale`="C". A read-only `verify_manifest.R` twin makes "committed == regenerated"
  enforceable without granting write.
- [2026-07-20] neonize · gap · The derived-bytes gate + `permissions: contents: read` + no local R = a
  mandatory MERGE LOOP; this app's Living-Poster PR #4 burned 13/30 CI runs on it. Escape: promote the
  VALIDATED `vegetation-structure-derived-<sha>-<run>` artifact (never an unvalidated one), commit it
  byte-for-byte, push ONCE, don't rapid re-push (`cancel-in-progress` cancels the run). Durable fix: mirror
  the flagship's `Regenerate manifest (manual)` workflow, adapted to regenerate `manifest.json` +
  `data/search_index.rds`. See flagship playbook §6.
- [2026-07-20] mara · confirmed · Keep the two physical channels separate: `tree_dbh` (bole cross-section at
  breast height) vs `shrub_sapling_basal` (stem-base cover) are different measurements. Carry channel +
  support on every value; `NA` is not "no woody stand"; never flatten into an unqualified cross-biome
  ranking. Standing structure is a slow sampled-plot state, not productivity or biomass.
- [2026-10-21] cedar · gap · DP1.10098 heights carry no plausibility screen; a 3x-and-5-m same-plant spike
  (live heights only), height/DBH > 2.5 m per cm on DBH >= 10 cm, shrub > 10 m on basal < 5 cm and a 100 m
  cap catch every audited outlier (TALL 85.6, BART 119.8, YELL 122) with no site list. Keep the row,
  flag it warn, drop it only from the extremes.
- [2026-10-21] neonize · confirmed · Screen size spikes on live heights only: snapped and standing-dead
  boles read 1-2 m after a 15 m live record (dozens of false spikes at HARV), and lettered secondary
  boles under 10 cm legitimately carry the whole tree's height, so the height/DBH rule starts at 10 cm.
- [2026-10-21] neonize · confirmed · A support-rule change can be smoke-tested without the raw fetch by
  re-deriving plot support and the contract payload from a committed family's preserved rows with the
  branch's builder functions; only the receipt ledgers then differ, and the official candidate stays the
  authority. Lifting a hold also widens the app-side estimands, so check growth and mortality cohorts too.
- [2026-10-21] hk · confirmed · VST mortality cohorts are mostly NEON's 5 annual tower plots; gate a rate at
  K >= 5 plot clusters and n0 >= 30, put a Korn-Graubard cluster beta interval on every printed rate (a plot
  jackknife printed 0.00 lower bounds beside observed deaths), end time at risk at the first dead census, and
  count only NEON's three dead states as deaths ("Lost, presumed dead" is censored).
- [2026-10-26] cedar · gap · status-only DP1.10098 rows carry no growthForm; a growthForm channel filter drops deaths.
  Carry the last form forward.
- [2026-10-26] lead · confirmed · reviewed curation (partial events, disturbance remarks) belongs in a committed CSV
  that pins the source uid and a SHA-256 of the remark, so a NEON re-publication stops the build instead of
  silently changing support.
- [2026-12-04] neonize · confirmed · setup-r adds a moving CRAN mirror beside the dated RSPM snapshot, and pak
  takes the newest version of any unpinned direct package from it, so write_manifest.R's moving-repository
  gate fails the lane (refresh 47115893633 on 2026-12-03: shiny 1.15.0, rsconnect 1.12.0; bslib 0.12.0 in
  August). Set `cran:` to the workflow's dated snapshot on every setup-r step and roll the cache keys; do not
  pin the leaking package (this repo first pinned all direct packages, then switched per the suite ruling).
- [2026-12-04] neonize · gap · Leaflet-R markers added with clusterOptions are not in
  layerManager.getLayer('marker', id). A headless map-popup test reads
  layerManager.getLayer('cluster', <clusterId>).clusterLayerStore._layers[<layerId>] and opens it inside
  zoomToShowLayer with a timeout fallback; otherwise every clustered site reports "no layer".
- [2026-12-04] neonize · gap · DP1.10098 plantStatus "Lost, presumed dead" (3,814 rows at 36 sites) matches both
  grepl("Dead") and grepl("Lost") in R/veg_helpers.R, so it counts as a death although the science contract
  censors lost fates. Under the current rules it moves three shrub mortality rates (HEAL, MLBS, WREF) and three
  status snapshots. Decode plantStatus with one exact-token map; the ruling is cedar's.
- [2026-12-04] neonize · gap · The moving CRAN mirror also reaches a data-fetch lane, where CI and skip_download
  never look: refresh 47115893633's fetch_raw passed after building neonUtilities 4.1.1 and arrow 26.0.1.1
  from cran.rstudio.com (the committed receipt says 4.0.1) and saved them to a cache on main. Prove a fetch
  lane's `cran:` on paper against the snapshot's PACKAGES index (R 4.5.2 on 2026-07-15: 46 packages,
  neonUtilities 4.0.1, highest R floor 4.2) and roll its cache key with the others.
- [2026-12-04] neonize · confirmed · Merging a long-held science PR onto a base whose CI moved: take main's
  ci/ and workflows byte for byte, carry the PR's pins into the app-owned ci/test.sh, rebuild manifest.json
  from main's package records with `node ci/manifest.mjs fix`, and `git diff --quiet <promotion> -- data
  data-sample` to prove the promoted bundles did not move. Recompute the PR's "before" column too: #19's
  default-channel "19 / 18 / 5" for v2 did not match main's committed index (4 / 33 / 5).
- [2026-12-04] cedar · gap · DP1.10098 effort = which plot-events pass the support gate; holding all pre-2020 events (no samplingImpractical) plus whole metric_invalid events leaves growth/mortality on 2–8 annual-subset tower plots and STEI BA on 5 plots; admit supported_legacy_schema and drop rows not events. (Contract v3 did the first; the row-drop is still open.)
- [2026-12-04] neonize · confirmed · DP1.10098 visit tables: count plot visits by the eventID's field-season year, not the visit date (468 visits carry a date in the next calendar year, e.g. SOAP's 2021 tower visits dated January 2022), and name what a stand value describes when a reviewed remark puts a disturbance before every census it uses (SOAP Creek Fire, JERC Michael, OSBS Irma).
- [2026-12-05] neonize · gap · This app's refresh checks an exact candidate inventory (`expected_paths` in refresh-data.yml, then `scripts/validation/inspect_vegetation_candidate.py` with its pinned sha256), so any new runtime or data file must join both lists in the same PR or every refresh fails: the inspector had missed `R/sampling_notes.R` since the effort pass, and the climate layer added three data files. Prove it before pushing with a local `git archive` stand-in of `build_one` and a diff against `expected_paths` (macOS bash 3.2 has no `mapfile`). In Playwright, the site load ends with `nav_select("tabs", "overview")`: wait for `#heroStats` and three idle cycles before switching tabs, or the click is undone.
