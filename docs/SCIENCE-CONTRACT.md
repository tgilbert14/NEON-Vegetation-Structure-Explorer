# Vegetation Structure science contract

Contract: `NEON-VST-DP1.10098.001-v3`  
Source target: NEON `DP1.10098.001`, official `RELEASE-2026`, provisional data excluded  
App status: **PRODUCTION VERIFIED at PR #8 merge `d566b30` / Connect #59; science, reset, responsive, repeated-click, and split-log proof passed**<br>
Driver status: **HOLD / CONTEXT ONLY / NO DRIVER DATA BYTE CHANGE**

## Contract v3 (2026-10-21, suite audit 2026-10-18 item 14)

v3 changes the rules below. Every other rule in this contract is unchanged.

1. **Multi-bole secondary boles (Option A).** NEON.DOC.000987 Table 8 tags a
   multi-bole tree as `1234` (largest bole), `1234a`, `1234b` and measures
   additional boles down to 2.5 cm. Under v2 every live tree-form row under
   10 cm DBH held its whole plot-event as `held_metric_invalid`, so GUAN held
   46 tree plot-events against 10 sampled and STEI's basal area came from 5
   plots. Under v3 a lettered tree-form row is valid at any positive DBH when
   its parent tag (letter stripped) has a tree-form row with finite DBH ≥10 cm
   in the same `plotID × eventID`, whatever that bole's status. Unlettered
   sub-10 rows, lettered rows without a qualifying parent, and missing, zero
   or negative DBH still hold. The rule is computed independently in the
   builder, the runtime gate (`global.R`), `verify_bundle.R` and the
   data-quality audit writer.
   - **Option A (implemented):** every tree-channel estimand counts boles
     ≥10 cm only: basal area, density and QMD over `totalSampledAreaTrees`
     (metric label "bole-DBH basal area, boles 10 cm and over (breast
     height)"), and growth, the mortality cohort and the status snapshot. A
     lettered secondary bole under 10 cm no longer holds its plot-event but
     stays out of those estimands; its rows remain in the bundle, the long
     export and the size QC. Option A slightly underestimates whole-tree bole
     area on multi-bole trees but stays comparable across sites, releases and
     the Atlas's `veg_ba_ha`. Because more plot-events are supported, sites
     with multi-bole trees gain plots and their estimates move (STEI tree
     basal area 8.18 m²/ha on 5 plots becomes about 17.5 on 17).
   - **Option B (not implemented, owner may overrule):** admit qualifying
     2.5-10 cm secondary boles into basal area. It is the protocol-faithful
     total and area-consistent, but it changes every forest basal area and the
     Atlas bundle would have to be regenerated against it.
2. **Size extremes screen.** `R/size_plausibility.R` (`size-screen-v1`) is one
   shared, base-R screen used by the builder, `derived_parity.R` and the app.
   A measure fails when (a) its height or diameter is more than 3x the median
   of the same plant's other events (each event reduced to its largest stem;
   heights compared on intact live records only, because broken, physically
   damaged and standing-dead stems are legitimately shorter) and more than
   5 m / 5 cm above it; (b) a tree-form height exceeds 2.5 m per cm of DBH on
   DBH ≥10 cm (both measures fail, since the rule cannot tell which is wrong);
   (c) a shrub or sapling exceeds 10 m on a basal diameter under 5 cm or none
   (the height fails); or (d) any height exceeds 100 m (the height fails). A
   failing row is kept in every count, basal-area, growth and mortality
   summary and in the export (`size_plausible`, `size_screen_reason`); a
   failing height is left out of the tallest extremes and a failing diameter
   out of the biggest extremes (site index, hero, podium, compare, network
   ranking, PDF), and the row raises a warn-level `size_spike` QC flag with
   the reference median it was compared against, "verify, not wrong". No site
   list is kept. The ratio floor is 10 cm, not cedar's proposed 2.5 cm: 71 of
   78 live ratio flags under 10 cm were secondary boles that carry the whole
   tree's height. On RELEASE-2026 the screen flags 297 of 527,000 rows (244
   live).
3. **Personnel fields.** `measuredBy` and `recordedBy` (NEON field-staff
   identities, about 430 unique values) are dropped from `opportunity_source`
   and from the app's zip export. The app never used them.
4. **Mortality copy.** When annual mortality is unavailable the banner states
   the plot count and the real reason: how many plots have one usable census
   and how many are held for other reasons ("mostly" only for a true
   majority). Under item 7 it also says how many pre-March-2020 plot-censuses
   with records feed change under NEON's legacy-schema assumption (changelog
   16306) and how many without records stay held.
5. **Statistics (hk, 2026-10-21).** Mortality, growth, size classes, QMD and
   the compare highlight follow the rules in "Snapshot and sampled-plot
   estimator" and "Change and status" below: explicit dead states, time at risk
   to the first all-dead census, a 5-plot and 30-plant gate with a
   Korn-Graubard interval on every printed rate, a 20-plant and 5-plot gate (3 plots until 2026-12-04) for
   growth medians, equal-plot size classes that sum to the headline density,
   QMD from the plot means, and a Welch test for the compare highlight.
6. **QC evidence and NEON issue log.** QC rows carry the dates and values that
   triggered them, a clean QC message says which checks could run, and the
   curated NEON issue-log entries (`R/neon_issue_log.R`) appear beside the
   estimates they qualify and in the plot export (`issue_ids`).

### Contract v3 additions (cedar's rulings, 2026-10-26)

7. **Legacy schema, change history only.** An event on or before 2020-03-10
   (the end of NEON changelog 16306's range, inclusive) whose
   `samplingImpractical` is blank or OK, whose published `dataCollected` is
   blank or `allGrowthForms` (a reviewed partial event keeps today's path), and
   where at least one of the two is blank, keeps the
   area, presence-record, identity and metric checks in that order. If it has
   records and passes them it becomes `supported_legacy_schema`, reason
   "legacy schema before 2020-03-10: sampling opportunity assumed (NEON
   changelog 16306)". An event with no records keeps today's
   `held_opportunity_unknown` state and reason: no legacy absences. The state
   is not in the supported set. Only `.supported_history(allow_legacy = TRUE)`
   admits it, in growth, mortality, plant careers and the QC checks; the
   snapshot, stand, size classes, species, exports, `status_summary`, the
   indexes and the default channel never do. The audit counts it in
   `n_supported_legacy_schema` (audit schema v3).
8. **Reviewed partial events (S1).** `scripts/curation/vst_partial_event_completeness.csv`
   holds one reviewed row for each of the 57 `dataCollected = partial` events,
   with a per-channel verdict read from the event remark (rules
   `VST-PARTIAL-01` to `-04` in `scripts/curation/vst_curation.R`): 50
   JERC/OSBS events that skipped only ferns, palms, cacti or yucca are complete
   for both woody channels; YELL_045/046/047 (snow) for trees only; UNDE_050
   for shrubs only; HEAL_045, TREE_043 and WREF_010 for neither. A complete
   channel reads the event as all-growth-forms and its reason cites the rule.
   Plots carry `partial_event_rule_id`, `tree_channel_complete` and
   `shrub_channel_complete`. Each row pins the source uid and a SHA-256 of the
   remark; the build stops on a missing, stale or orphan row.
9. **Disturbance labels (S2).** `scripts/curation/vst_event_disturbance.csv`
   labels 40 of the 47 events whose remark matches the disturbance regex; the
   other 7 are reviewed exclusions (`none`: six SOAP access remarks and
   JERC_048 2020, "not yet burned"). Classes: `fire_wild`, `burn_prescribed`,
   `fire_unspecified` (a fire with no word on whether it was prescribed, a
   lead addition to cedar's six), `wind_hurricane`, `flood`,
   `harvest_logging`, `brush_mowing`. Plots carry `disturbance_classes`,
   `disturbance_curation_id`, `n_status_lost_burned` and `n_status_removed`.
   A label never changes support; an unreviewed regex hit only warns.
10. **Row exclusions (S4).** `superseded_in_event`: within plotID x eventID x
    individualID, a row dated before the individual's latest date in the event
    (per individual, because tempStemIDs are reassigned each visit), except a
    small-tree, sapling or shrub row whose tempStemID is absent from the latest
    date and is at most 3 days earlier (one measurement spread over days).
    `duplicate_of_uid`: tree-form copies of one individual, event and date that
    repeat growthForm, plantStatus, stemDiameter and height (missing equals
    missing) point at the copy first in uid byte order. The rows stay in the
    bundle and exports and in every support count; the snapshot and the change
    history skip them.
11. **Plant identity (C1).** `plant_id` is the parent tag of a lettered
    individual that has a tree-form row and whose parent tag exists in the
    same plot; otherwise the individualID. Plant counts (`n_individuals`,
    `n_trees`, taxon individuals, live plants), status and mortality use
    plotID + `plant_id`; growth stays per bole (`plant_key`). For mortality a
    plant is live at an event if any of its rows is live and dead only if every
    observed row is an explicit dead state (unchanged from the hk rule; a dead
    row beside a "No longer qualifies" row is censored). Species tables count a
    plant under every taxon its stems carry, as the taxa index does.
12. **Measuring point (C2).** For each consecutive pair of a bole's events the
    point moved if the later row's `changedMeasurementLocation` is present and
    not `noChange`; with no code, if the measurement height changed by more
    than 5 cm. The shrub channel uses `basalStemDiameterMsrmntHeight` the same
    way. Moved pairs stay out of growth.
13. **Default channel (C4).** Tree DBH is the presentation default whenever
    trees are recorded in at least 5 latest supported plots and in at least
    half of the supported tree plots; otherwise the earlier rule applies. The
    builder and the parity mirror apply the same rule; channels stay separate.
14. **Held plots and cacti (C5, C6).** The density banner says how many of the
    site's plots feed the number and why the rest are held (a visit with two
    plot-level sampling records is named as such, not as a stem conflict), for
    example
    "Basal cover is from 17 of SRER's 38 plots; the other 21 are held because
    NEON published two different records for one stem, at 47 stems. Held
    plots are not zeros." Sites whose plots record cacti, yuccas or ocotillos
    at their latest published visit get one line with those plot counts and
    the note that NEON measures them in a table this app does not load.
15. **Status-only rows (C7).** Rows that carry only a status have no
    growthForm (about 90% of `Downed` rows), so a channel filter dropped those
    deaths. Change history and the snapshot fill a blank growthForm from the
    same bole's most recent earlier row; never from a later one.

**Deferred, with the unblocker.** S3 (a woody "below 10% cover" state): no
woody field records it, `targetTaxaPresent = N` events are already held, and
the app never reads that field; it waits for NEON to publish a woody "criteria
not met" option or the SVY cover-survey records (NEON.DOC.005023). S5 (a
`small_tree_dbh` channel: form "small tree", `stemDiameter` > 0, area
`totalSampledAreaShrubSapling`, the shrub channel's joint presence rule,
records from `small_tree_records`): the spec is ready and waits for the owner
to approve a third channel in the picker, the search grid (126 rows) and the
Atlas.

This is the exact Pass 4 implementation contract. Candidate artifact
`vegetation-release-candidate-a8ccb56e95f643ba9343ca13d176782ebc050017-29715249829`
passed every independent source, science, derived-parity, runtime, manifest,
and app-source gate before its 54 allowlisted payload paths were promoted in
commit `800bd5e`. It does not authorize a Driver/Cascade data-byte change.
The promoted family merged through PR #4 (`987c102`); PR #5 (`91a7814`)
introduced a site-state guard that produced a clean inspected #56 window
without changing the family, and PR #6 (`433bbd2`) completed accessibility,
active-channel export, and keyboard pin controls. Exact merge CI and Pages are
green, and Connect #57 reports
`433bbd25acbe48224a75368c9edd6504e55271bd` under R 4.5.2 with 91 packages.
The final public sweep then found that returning to Places cleared the
server-backed search choices. PR #7 implementation `3835451` centralizes choice
registration and reapplies it on session start, site load, and reset; promotion
head `8389c9c` carries only the exact validator-derived manifest checksum. The
defect and fix change no source, bundle, index, estimator, support state, or
Driver byte. Exact-head run `29722349642` passed every `release_contracts` CI
gate; PR #7 merged as `0709bd0`, main CI and Pages are green, and Connect #58
reports that exact merge under R 4.5.2 with 91 packages. #58 proved reset and responsive
behavior but emitted server-side `baBar` registration warnings on first chart
load, proving the earlier guard incomplete. PR #8 implementation `4ce0cb7` waits
for raw `plotly_click-baBar` before reading `event_data()`. Promotion `06904fe`
and exact-head run `29723718100` are green. PR #8 merged as `d566b30`; main CI
`29724062900`, Pages `29724062095`, and Connect #59 published that exact runtime.
The final repeated-click, reset, science-state, responsive, browser-log, and
fresh-worker-log receipts passed.

### Sampling-effort disclosure (2026-12-04, runtime only)

No bundle, index, support state or estimator formula changed. What changed:

1. **One plot floor.** A growth median needs 20 comparable plants on at least
   5 plots, the mortality floor. KONZ tree growth (22 plants, 4 plots) is now
   withheld; no default-channel growth headline is withheld by it.
2. **Plot base on change.** The growth and mortality banners name their plot
   count, whether the plots are NEON's annual tower subset, all tower plots or a
   tower/distributed mix, and the first to last census year (`change_plot_base`).
3. **Exact plantStatus tokens.** `VEG_STATUS_MAP` lists every published value;
   the growth resurrection screen and the two QC resurrection checks used
   `grepl("Dead|Downed")`, which counted "Lost, presumed dead" as dead, so a
   plant recorded "Lost, presumed dead" and later Live was dropped from growth
   as a resurrection. Default-channel growth moves at TEAK (174 to 176 plants,
   median 0.278 to 0.276 cm/yr), DELA (913 to 914, 0.303 to 0.302) and KONZ
   shrubs (434 to 435, median unchanged); resurrection QC counts fall at 14
   site-channels. Mortality and the status snapshot already used the
   explicit states and do not move.
4. **How this site was sampled.** `R/sampling_notes.R` holds `SAMPLING_NOTES`
   (dated design changes, gaps and disturbances, each from NEON's change log or
   NEON's own plot remarks) and `sampling_effort_table()` (plot visits per
   field-season year from the eventID: tower, distributed, supported, the
   pre-March-2020 change-only subset, held). One view in the app, page 2 of the
   PDF, and `sampling_notes.csv` / `sampling_effort_by_year.csv` in the zip read
   them. The density banner keeps one sentence on its plot base; why plots are
   held moved into the view.
5. **What the stand describes.** SOAP's stand values rest only on 2023 tower
   plots, after the September 2020 Creek Fire; JERC's and OSBS's rest only on
   censuses after Hurricanes Michael (October 2018) and Irma (September 2017),
   as NEON's plot remarks record. Each carries a note; `scripts/test_helpers.R`
   checks the dates against the bundle.
6. **Raw counts carry their base.** Live plants name their plot count, the
   tallest and biggest their measured-stem count, map dot size is the site
   index `density_ha` (live stems per hectare) and the network chart compares
   only sites with the same default channel, each labelled with its plot count.

### Climate card and yearly growth feed (2026-12-05, shared layer 2026-12-3)

No bundle, index, support state or estimator changed. `tree_growth()` now
reads its event table from `.growth_events()`, a pure extraction: its output
is identical at all 42 sites in both channels.

1. **The card.** `R/climate.R`, `data/climate.rds` and
   `data/driver_priors.csv` are byte-for-byte copies of the suite's shared
   layer, version 2026-12-3; `climate_ci_check()` in `ci/test.sh` fails if
   they drift or leave the publish list. The card at the top of the Change
   tab is `climate_card_lines(climate_driver_test(CLIM, site,
   "veg_dbh_increment", y), "Tree growth", "trees")`, where `y` is the
   non-thin years of the latest plot set. The table marks
   `veg_dbh_increment` testable "no", so the layer returns no r and no p at
   any series length, and the app draws no scatter. 14 sites (12 temperate
   forest, 2 maritime conifer) state a low-confidence expectation, April to
   September rain minus evaporative demand: 13 read "Not tested in this
   release: n of 6 years so far." and SERC "Not tested in this release: 6
   years on file." The other 28 state no driver, give the table's reason and
   say what they wait for. The table names no site, so SOAP's card adds one
   line of its own naming the 2020 Creek Fire. Basal area is a standing stock
   and never gets a yearly series.
2. **The yearly series** (`R/annual_signals.R`). A pair is a bole's two
   consecutive readings 0.75 to 1.35 years apart under the growth rules
   (`.growth_events()`: supported events with pre-2020 records admitted, live
   permanent stems of 10 cm or more, same measuring point, no resurrection),
   with its change inside the -2 to +5 cm/yr screen. The year is the calendar
   year of the later reading; a bole with two pairs in one year keeps the
   later one (140 of the 37,541 pairs at the sites the feed covers are
   second pairs and are left out). Value: the median over plots of each
   plot's median change. Thin: fewer than 5 plots or 20 stems; the value is
   kept and the year is not counted. Plot set: consecutive non-thin years one
   year apart whose plot lists overlap by a Jaccard index of at least 0.5;
   only the latest set counts (NEON issues 52905, 86204). These rules follow
   cedar's design note of 2026-12-05 and reproduce its counts: at the 5-plot
   floor RMNP 7 and SERC 6 years on one plot set, HARV 4.
3. **No series.** JORN, MOAB, ONAQ and SRER (woody plants remeasured every 3
   to 5 years) and GUAN and LAJA (growth follows the wet season) have no feed
   rows, because their stated rows say no yearly series exists; a test ties
   `ANNUAL_SIGNALS_NO_SERIES` to the card text. CPER, DCFS, DSNY, NOGP, SOAP
   and WOOD have no tree pair a year apart.
4. **Disturbance.** A pair across SOAP's 2020-09-04 Creek Fire is left out
   (none is a year apart today). A pair across Hurricane Michael (JERC,
   2018-10-11) or Irma (OSBS, 2017-09-11) is kept and its year's note names
   it; the plot disturbances NEON recorded at the later visit are named too.
   Pre-March-2020 readings are named in the note.
5. **The feed** (`data/annual_signals.rds`, contract `neon-annual-signals-v1`)
   is built by `scripts/build_annual_signals.R` from the committed bundles,
   with no build date; `scripts/check_annual_signals.R` proves the committed
   file equals a rebuild. Every note says "context only, not tested against
   weather". It carries only the contract's attributes, since the Atlas
   rejects any other, so `vote_eligible = FALSE` is not an attribute.

## Identity and support

- Physical plant: `plotID × individualID`.
- Published source-row identity: `uid`. Apparent-individual and opportunity UIDs
  are preserved in their source tables, and the exact mapping/tagging UID used
  for a measurement row is preserved as `mapping_source_uid`. A blank or
  duplicate source UID is a hard failure.
- Mapping/tagging identity is selected only when one row has the unambiguous
  latest created timestamp for `plotID × individualID`. Multiple rows tied at
  that latest timestamp are a hard failure; UID, row order, and taxon content
  are never used to invent a winner.
- NEON's documented apparent-individual locator is
  `eventID × individualID × tempStemID`. It has collisions in `RELEASE-2026` and
  is not treated as unique.
- Operational apparent-individual locator:
  `plotID × eventID × individualID × tempStemID`. Adding `plotID` excludes
  cross-plot reuse of the same tag from a within-plot identity conflict.
- Sampling-opportunity locator: `plotID × eventID`.
- Distinct-`uid` rows that collide on the operational locator are all preserved;
  none is selected by row order, date, metric value, status, or any other
  ranking. The affected physical channel is never supported. Its conflict
  count stays explicit, and the status is `held_identity_conflict` unless an
  earlier sampling, data-collected, area, or presence-record hold applies.
- Colliding source rows for one `plotID × eventID` opportunity are likewise all
  preserved. Because their opportunity state cannot be adjudicated without an
  arbitrary winner, both physical channels are `held_identity_conflict`.
- RELEASE-2026 contains 4,365 published apparent-individual rows across 49
  `plotID × eventID` keys at 11 sites with no matching published
  `vst_perplotperyear` row. Each measurement row is preserved and flagged. A
  measurement-only context is retained for audit, but its opportunity source
  UID/count, date/year, effort, presence, event type, design, coordinates, and
  sampled areas are not invented. Both physical channels are
  `held_opportunity_source_missing` and excluded from every zero, denominator,
  snapshot, taxon, growth, mortality, and site-summary derivation.
- Current-state summaries select the latest supported event for each plot, then
  the matching latest event for each composite plant. Repeated events are not
  pooled as independent current observations.
- A supported opportunity requires a matching published `vst_perplotperyear`
  source row, the matching event, a registered support
  state, a finite positive channel-compatible sampled area, and no eligible live
  channel row with a missing, non-finite, non-positive, or threshold-incompatible
  required diameter.
- `sampled_absence` is an observed zero. Every `held_*` state is unknown or
  unsupported and remains `NA`, with a reason.
- RELEASE-2026 presence values are normalized exactly: `Y`/`Yes` mean present
  and `N`/`No` mean absent, alongside the published textual present/absent
  forms. `N` with measurement records and `Y` without records are both
  `held_presence_record_conflict`; only absence with no records can contribute
  an observed zero.
- `held_metric_invalid` fails the entire plot event closed when even one eligible
  live tree row lacks valid DBH (finite and ≥10 cm, or, from v3, a finite
  positive DBH on a lettered secondary bole whose parent bole is ≥10 cm) or one eligible live
  shrub/sapling row lacks valid positive basal stem diameter. A protocol or
  presence-record conflict takes precedence and remains visible when both occur.
- Published `dataQF` and related qualifier fields are preserved and quantified
  for review. They are not blanket row-exclusion rules; metric validity is tested
  directly from the channel's required measurement.
- Plot is the sampling unit for per-hectare summaries and uncertainty.

## Disjoint measurement channels

| Channel | Included growth forms | Measurement | Threshold | Event area | Meaning |
|---|---|---|---:|---|---|
| `tree_dbh` | `single bole tree`, `multi-bole tree` | `stemDiameter` | ≥10 cm | `area_trees` | bole cross-section at breast height |
| `shrub_sapling_basal` | `single shrub`, `small shrub`, `sapling` | `basalStemDiameter` | >0 cm | `area_shrub` | stem-base cross-section |

The channels are never pooled, ranked against one another, or used to classify a
site by raw magnitude. `small tree` is a nested DBH class: its rows remain in the
preserved download but are withheld from both summaries until a dedicated
nested-area DBH channel is registered and tested. Unknown growth forms are also
preserved, not silently assigned.

The site index retains one deterministic default presentation channel for the
national map. That default is a navigation choice based on supported sampling
representation, not a forest/shrubland classification. The network search keeps
an additional exact 42-site × two-channel grid, and every supported channel can
be opened and explored independently.

## Snapshot and sampled-plot estimator

For every plot, the implementation keeps its latest fully supported channel
event; if none exists, it keeps the latest held plot-event context so the reason
remains visible. A selected event is atomic: every preserved stem row from that
`plotID × eventID` remains in the snapshot even when row measurement dates differ
or are missing. From the matching snapshot it:

1. keeps eligible live stem rows in the active channel;
2. computes each stem's cross-section as
   `area_m2 = π × (diameter_cm / 200)^2`;
3. counts apparent-individual rows as stems and `plotID × individualID` keys as
   plants;
4. divides each plot-event total by its exact positive event area, retaining all
   valid areas, including 40 m² nested areas;
5. treats explicit sampled absence as zero and held opportunities as `NA`;
6. reports the equal-plot mean and `sd(plot values) / sqrt(n plots)`;
7. reports QMD from the same equal-plot means as basal area and density,
   `sqrt(40000 × BA / (π × density))` (Curtis & Marshall 2000), so the three
   headline numbers agree (from v3; v2 pooled `sqrt(sum(d²) / stems)`);
8. reports size classes as the equal-plot mean of each plot's class count over
   that plot's own area (zero-filled), so the bars sum to the headline density;
   the plot-to-plot SE is shown in the hover only.

The compare tab highlights a difference only for basal area and density, only
within one physical channel, only when both stands have at least 6 supported
plots, and only when a Welch t test on the per-plot values (95%, plots treated
as independent) separates them. QMD, record sizes and plot counts are never
highlighted.

The estimator describes supported sampled plots. It is not a wall-to-wall site
inventory and is not annual productivity, biomass, or carbon.

Taxon bars are equal-plot means of measured cross-sectional contribution within
one active channel: each supported plot is first divided by its exact compatible
area, then every supported plot—including explicit zero plots—receives equal
weight. They retain unresolved/coarse identifications; detection and
identification effort still affect what is represented, so the bars are not
ecological-dominance estimates.

## Change and status

Growth uses permanent `plotID × individualID` plants with at least two ordered
events. Tree events use equivalent diameter `sqrt(sum(d²))`; annual change is
the first-to-last difference divided by elapsed days/365.25. A changed point of
measurement is flagged and excluded from displayed growth summaries, as are
pairs remeasured less than 0.9 years apart (kept for QC). A growth median is
printed only from at least 20 comparable plants in at least 5 plots (raised from 3 on
2026-12-04 so growth and mortality share one plot floor); otherwise
the app says how many plants and plots it has. Multi-stem
basal trajectories are withheld because `tempStemID` is not stable enough across
years to align shrub/sapling stems. Dead-to-live “resurrections” are held from
growth and flagged for review. Diameter decreases remain preserved and flagged;
their cause is not inferred.

The canonical basal point-of-measurement field is populated from the published
RELEASE-2026 `basalStemDiameterMsrmntHeight` field (with the older canonical-name
alias accepted only for compatibility). It is not inferred from diameter or
another measurement-height field.

Status is reduced once per composite plant and event: any live stem means Live;
all observed stems in one of NEON's three dead states ("Standing dead", "Dead,
broken bole", "Downed", matched exactly through one token map, `VEG_STATUS_MAP`,
never by substring) means Dead; every "Lost, ..." state (including "Lost,
presumed dead"), "Removed" and "No longer qualifies" is a censored fate, never
a death. The compound mortality cohort starts live, requires at least two known
events, censors after the first censored event, ends time at risk at the first
all-dead event, and excludes resurrection histories. It reports
`100 × [1 − (1 − deaths/n)^(1/mean_years)]` only with at least 5 plot clusters
and 30 trackable plants (most cohorts are NEON's 5 annual tower plots), and
every printed rate carries a 95% Korn-Graubard cluster beta interval (Korn &
Graubard 1998) with plots as clusters. A cohort with no deaths reports its
upper bound; a withheld rate says which gate it missed.

A single census can support a current sampled-plot snapshot but cannot support a
growth or mortality estimand.

## Permitted and prohibited claims

After release certification, the app may describe sampled-plot woody structure,
diameter/height distributions, tagged-plant records, status, and explicitly
supported remeasurement change.

It may not claim:

- wall-to-wall site inventory;
- annual productivity from standing cross-sectional area;
- biomass or carbon without a separately registered allometric model;
- causal climate response;
- cross-channel magnitude comparability;
- ecological dominance from raw measured contribution;
- recruitment, regeneration, or stand age from a size-class snapshot;
- woody absence from an unmatched or otherwise held denominator;
- annual growth or mortality from one census.

WOOD is the legacy counterexample: qualifying records and denominator rows use
nonmatching plot-ID families. Its correct state is held/unmatched, not “treeless.”

## Release and parity gates

Release requires:

1. an exact official-release source receipt, explicit `FULL_RELEASE` query
   selection, and complete 42-site inventory; bounded month queries are
   diagnostic-only and cannot become release/runtime bytes;
2. unique published source `uid` values; complete preservation and fail-closed
   handling of documented-locator, operational-locator, and plot-event source
   collisions, with no arbitrary winner; exact bidirectional algebra among
   published opportunity keys, measurement-only keys, and preserved measurement
   rows, with source-missing contexts held and visibly counted;
3. exact support-state vocabulary and reasons, positive supported areas, exact
   record/invalid-metric/identity-conflict counts recomputed from preserved rows,
   and records/status consistency in both the release verifier and the deployed
   runtime gate;
4. independent row-derived invariants in the runtime gate, release verifier,
   DQA, and consumer-parity gate: `live` from `plantStatus`, `year` from date,
   taxonomy label/species/resolution from preserved taxonomy, permanence from
   `individualID`, composite plant/event keys from their components, and mapping
   match state from `mapping_source_uid`;
5. deterministic snapshot, stand, growth, mortality, taxonomy, presentation-channel,
   index, search, report, and export fixtures;
6. independent consumer-side recomputation of every embedded site, physical-
   channel, and taxon summary plus the site/search indexes from preserved rows,
   including the 84-row site × physical-channel search grid; deterministic
   builder output alone is not evidence of summary correctness;
7. browser, responsive, accessibility, cover, image-provenance, offline-source,
   manifest, and Connect-deployment gates;
8. reviewed Driver and suite-learning handoffs.

## Driver disposition

**HOLD / CONTEXT ONLY / NO DRIVER DATA BYTE CHANGE.** The verified release supplies method
and design evidence, but no Vegetation value becomes a current Driver field
without a separately reviewed Driver parity/rebuild receipt.

From 2026-12-05 the app publishes `data/annual_signals.rds` (yearly tree
growth, `veg_dbh_increment`) for the Atlas to read later, context only: it is
not tested against weather here, Vegetation is not yet in the Atlas feed
registry, and no Driver byte changes. Before any test: a growth year defined
from dormant-season readings, each plot set detrended, and, at the sites NEON
bands, dendrometer growth (cedar's design note, 2026-12-05). Never pool it with
another product or compare its size between sites.
