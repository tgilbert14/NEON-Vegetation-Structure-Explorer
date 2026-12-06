# NEON Vegetation Structure Explorer

A Shiny app for exploring the [National Ecological Observatory Network's](https://www.neonscience.org/)
vegetation structure data. NEON field crews tag woody plants in sampled plots, map them, and come back
to measure stem diameter, height and status. The app opens those records for 42 NEON sites: what the
supported plots measured, which species make up the measured structure, how comparable remeasurements
changed, and the full record of any one tagged plant.

[![Shiny](https://img.shields.io/badge/built%20with-Shiny-1f9bcf?logo=rstudio)](https://shiny.posit.co/)
[![R](https://img.shields.io/badge/R-4.5.2-276DC3?logo=r)](https://www.r-project.org/)
[![Data](https://img.shields.io/badge/data-NEON%20DP1.10098.001-1a7f37)](https://data.neonscience.org/data-products/DP1.10098.001)

**Live:** the [Posit Connect Cloud app](https://019ee110-8fd3-abae-aee3-02ea8e4274c8.share.connect.posit.cloud/)
and the [cover page](https://tgilbert14.github.io/NEON-Vegetation-Structure-Explorer/).

![The first screen: the poster "Tagged. Measured. Still changing." beside an illustration of a tagged tree with a diameter tape and a measured shrub](assets/hero-first-screen.jpg)

## Use it in a minute

1. **Pick a place.** Scroll to the national map and tap a dot. Dot size reflects live stems per hectare (the mean over supported plots);
   solid rings are tree DBH places, dashed rings shrub and sapling places, dotted grey rings held places.
   The card that opens has **Explore this site** and **About this site**. You can also type a site code,
   place or state under **Choose by name**, or press **Search every place**. The app starts on SRER, the
   Santa Rita Experimental Range in Arizona.

   ![The national place map with the SRER card open, showing its plant counts and the Explore this site and About this site buttons](assets/walkthrough-01-pick-a-place.png)

2. **Read the place header.** Four numbers describe the active measurement channel: live plants,
   identified woody species, the tallest plant and the biggest stem. The yellow coverage note says how
   many records are held rather than counted as zero (open it for the exact keys), and **report (PDF)**
   saves a one-page brief. SRER has two channels; **View measurement channel** switches between Tree DBH
   and Shrub & sapling basal, and every view follows.

   ![SRER loaded: the coverage note, four headline numbers, the plant picker and the measurement-channel switch above the tabs](assets/walkthrough-02-place.png)

3. **See what makes up the measured structure.** The **Place** tab ranks species by their equal-plot
   contribution to measured stem cross-section. Tap a bar to list that species' plants and download them.

   ![Bar chart of species by mean sampled-plot contribution in square metres per hectare at SRER, led by Prosopis velutina (velvet mesquite)](assets/walkthrough-03-composition.png)

4. **Find a plant on the size map.** The **Plant** tab puts every supported plant on one chart, stem
   diameter against height, coloured by species. Tap a dot to pin its card, or choose one under
   **Plant to pin** and press **Pin selected plant**; **Download (with pinned cards)** saves the chart as
   a PNG.

   ![The size map at SRER, basal stem diameter against height, with the card of the biggest velvet mesquite pinned on it](assets/walkthrough-04-size-lab.png)

5. **Read one plant's record.** The **Open shrub or sapling career** chip on a pinned card (**Open tree
   career** in the Tree DBH channel), or **Biggest**, **Tallest**, **Most positive change** and
   **Surprise me** above the tabs, opens **More, then Plant Career**: every measurement event, where the
   plant ranks for its species and a per-plant data-quality check. **Save card (PNG)** keeps a copy.

   ![The plant record for SRER.04649, a velvet mesquite: its card, headline measurements and data-quality check](assets/walkthrough-05-plant-career.png)

6. **Check the plots and the data quality.** **More, then Map** colours each plot by measured area,
   stem density or recorded taxa; held plots stay grey. Below the map, the data-quality scan lists records
   to verify. A flag is not an error: tap it to see the exact plants and download them, or download the
   full QC report.

   ![The SRER plot map coloured by measured area, above the data-quality scan with one warning-level flag](assets/walkthrough-06-map-quality.png)

7. **Try another place.** **Places** (top right) goes back to the map. Open HARV (Harvard Forest), which
   opens in **Tree DBH**: the **Change** tab shows annualized diameter change between comparable
   remeasurements and an annual cohort mortality rate with its 95% interval (2.47 %/yr, 1.79 to 3.31, on
   40 plots). At SRER the shrub rate (0.69 %/yr on 11 plots) rests partly on 2019 censuses that NEON
   recorded before it added the sampling fields, which the app counts for change only.

   ![The Change tab at HARV in the Tree DBH channel: a histogram of annualized diameter change beside the mortality rate and a live and dead snapshot](assets/walkthrough-07-change.png)

**How it works** (top right) and **Quick tour** (above the map) repeat this path inside the app.

## Highlights

**Sampled Structure** (under More). The size-class distribution, the height profile and the supported
sampled-plot summary: measured cross-sectional area in m²/ha, stems per hectare and quadratic mean
diameter, with the plot count and standard errors.

![Sampled Structure at SRER: size classes, height profile and the supported sampled-plot summary](assets/highlight-sampled-structure.png)

**Champions** (under More). A podium and leaderboard for Biggest, Tallest, Greatest positive change and
Longest career within the active channel. Tap any plant to open its record.

![Champions at SRER: the three biggest velvet mesquites on a podium above the leaderboard](assets/highlight-champions.png)

**Search the network** (under More, or **Search every place** on the map). Find where a woody species was
recorded across all 42 sites, one row per site and channel, or switch to **Sites by size** to filter
supported site-channel summaries by measured area, biggest stem or tallest plant. Tap a row to open that
place.

![Search results for Acer rubrum (red maple): 13 of 42 sites, with measured area, live stem records and years per site and channel](assets/highlight-search.png)

**Compare two places** (Place tab) sets two sites side by side: measured area, stem density, quadratic
mean diameter, observed species, the tallest and biggest records and plots sampled. Where the two sites
use different channels, the diameter, area and density rows are shown as context, not as a ranking. In
one channel, a measured-area or density row is shaded only when both sites have at least 6 supported
plots and a Welch t test on the plot values separates them.

**Downloads.** The plot summary (CSV); a zip of every table with a data dictionary, a QC dictionary and a
README; per-species and per-plant CSVs; per-flag and full QC reports; chart PNGs with pinned cards; and
the one-page PDF brief. The CSV exports carry NEON's plot and plant identifiers, so a row can be traced
back to its source records.

The app also has a dark theme, visible keyboard focus and a layout that works down to phone width.

![The first screen at phone width: the poster above the title](assets/phone-first-screen.jpg)

## How the numbers work

Every view uses one measurement channel at a time. Large trees are measured at breast height (DBH) over
the tree sampled area; shrubs and saplings are measured at the stem base over their own, smaller sampled
area. The app never ranks the two channels as one quantity. Sampled absence is a real zero;
sampling-impractical, dendrometer-only, invalid-area, invalid-required-diameter and unmatched records are
held as unsupported, not converted to zero.

The rules are contract `NEON-VST-DP1.10098.001-v3`. What decides which records count:

- **Multi-bole trees.** A lettered secondary bole (`1234a`) whose parent bole is 10 cm or more in the same
  plot visit no longer holds the whole visit out. Area, density and diameter still count boles of 10 cm
  and over only, so the tree numbers stay comparable across sites and with the NEON Response Atlas. The
  bole joins its parent as one plant for plant counts, status and mortality.
- **Surveys before March 2020.** NEON added the `samplingImpractical` field on 2020-03-10 (changelog
  16306). Earlier visits with records and every other check passed count for growth, mortality and plant
  records only, never for the current snapshot, the indexes or a zero. Earlier visits with no records stay
  held.
- **Partial visits.** Each of NEON's 57 visits marked `partial` has a reviewed verdict per channel from its
  field remark (`scripts/curation/`); for example, the JERC and OSBS visits that skipped only ferns, palms,
  cacti or yucca count in full for both woody channels.
- **Repeated rows.** An earlier-dated row of the same plant in one visit, and an exact tree-form copy, stay
  in the data and the exports but are skipped by every estimate.
- **Disturbance.** 40 reviewed visit remarks carry a label (wildfire, prescribed burn, fire, hurricane,
  flood, logging, mowing). A label explains; it never changes which plots count.
- **Default channel.** A site opens in Tree DBH when trees are recorded in at least 5 of its latest
  supported plots and in at least half of its supported tree plots.

| Metric | Definition | Caveat |
| --- | --- | --- |
| Live plants | Live tagged trees ≥ 10 cm DBH (the protocol tree threshold), or live shrubs and saplings at any basal stem diameter, one count per plot + plant at its latest supported event. A multi-bole tree counts once. The header says how many plots it comes from ("494 live trees on 17 plots"). | A raw count: more plots find more plants. Shows "–" when the channel has no supported plot. |
| Identified woody species | Distinct species-level names among those live plants. | Genus-only ("sp.") and ambiguous ("A/B") identifications are not counted. An observed count, not a richness estimate. |
| Tallest, biggest | The tallest live plant and the largest live stem among records that pass the size screen; the header gives how many measured stems it is drawn from. | A size out of line with the plant's own records is flagged in the data-quality scan and left out of these two headlines; it stays in every other summary. |
| Measured contribution by species | Each species' equal-plot contribution to measured stem cross-section in the active channel: each supported plot counts once after its exact sampled area is applied. | Sampled contribution, not proof of ecological dominance. Detection and identification effort still affect what is represented. |
| Measured cross-sectional area (m²/ha), stem density (stems/ha) | Computed per plot-event from its exact compatible sampled area (including 40 m² nested areas), then averaged across supported plots and shown as mean ± plot SE. | A summary of supported sampled plots, not a wall-to-wall inventory. Above-ground biomass is not estimated. |
| Quadratic mean diameter | From the same plot means as area and density: √(40000 × area / (π × density)), so the three headline numbers agree. | |
| Size classes | The mean over supported plots of each plot's stems per hectare in each diameter class, so the bars add up to the headline density. | Describes the observed size shape only; a snapshot cannot establish recruitment, regeneration or stand age. |
| Annualized diameter change | Change between comparable supported events for the same plot + bole, at least 0.9 years apart; the median and IQR are taken within a −2 to +5 cm/yr review screen. | Printed only from 20 or more plants in 5 or more plots (the same plot floor as mortality). The banner names its plots (tower, distributed, or NEON's annual tower subset) and the first to last census year. A pair counts only when the measuring point did not move (NEON's code, or a height change of 5 cm or less). Multi-stem basal records whose stems cannot be aligned are held. Decreases are kept and flagged. |
| Annual cohort mortality | Compound annual rate for plants live at their first comparable event, with time at risk ending at the first event where every observed row is in one of NEON's three dead states. Every printed rate has a 95% Korn-Graubard interval with plots as clusters. | Printed only from 5 or more plots and 30 or more plants; otherwise the banner says which limit it missed. The banner names its plots and census span, as growth does. "Lost", "Removed" and "No longer qualifies" are censored, never deaths. A cohort with no deaths shows its upper bound. |
| Status snapshot | Each plot + plant at its latest supported event: Live if any stem is live, Dead only if every stem is in a dead state. A status-only row with no growth form takes the bole's last recorded form. | A point-in-time snapshot, not a rate. "Lost track / removed" is a data state, kept apart from Dead. |
| Size vs growth line | A dashed descriptive line, drawn only when the screen passes (n ≥ 12, \|Spearman r\| ≥ 0.15, p < 0.05). | Passing the screen does not show that size caused the pattern. |
| Data-quality flags | Verify-not-wrong checks: Live recorded after an all-dead event (high), a diameter jump over 5 cm/yr (high), a shrink steeper than 2 cm/yr (warn), a size out of line with the plant's records (warn), a moved measurement point (info). | Flags are for review; nothing is deleted. |
| Network context | Sites whose default measurement channel matches this place's, lined up by observed woody-species count; each label carries the site's plot count. | A raw count, not a biodiversity ranking: sites with more plots and plants find more species. |
| How this site was sampled | One view, opened from the density, growth and mortality banners and the network chart: plot visits per year (tower, distributed, supported, held) measured from the bundle, why plots are held, and the site's dated notes from NEON's change log (`R/sampling_notes.R`). | The same notes go in the PDF report and the zip (`sampling_notes.csv`, `sampling_effort_by_year.csv`). |
| This site's climate driver | A small card at the top of the Change tab, from the suite's shared climate layer (`R/climate.R`, version 2026-12-3): the site's climate setting from Daymet normals, then the stated expectation for tree growth from `data/driver_priors.csv`, or that none is stated and what it waits for. The 12 temperate forest and 2 maritime conifer sites state a low-confidence expectation (April to September rain minus evaporative demand); the other 28 state none, and each card says what it waits for. The link opens the reason, its source, and the years behind the count. | Not tested in this release: no r, no p and no chart anywhere for tree growth. The card counts the years of yearly growth on the latest set of plots ("4 of 6 years so far" at HARV, "6 years on file" at SERC). One year's growth is often one or two steps of the 0.1 cm tape, and NEON changed which tower plots it remeasures each year. SOAP's card names the 2020 Creek Fire. |

The full rules are in [docs/SCIENCE-CONTRACT.md](docs/SCIENCE-CONTRACT.md).

## Data

All records come from NEON data product
[DP1.10098.001, Vegetation structure](https://data.neonscience.org/data-products/DP1.10098.001), official
release **RELEASE-2026** with provisional data excluded
([DOI 10.48443/pypa-qf12](https://doi.org/10.48443/pypa-qf12)), pulled with `neonUtilities` 4.0.2.

- 42 sites and 527,000 measurement rows, measured from 2014-01-30 to 2024-12-31.
- Each site ships as `data/sites/<SITE>.rds` (plants, plot-event contexts, the published plot-opportunity
  rows, metadata and contract), with two national indexes for the place map and the search. The app reads
  only these files and makes no NEON request.
- The bundles follow contract v3. They were built on 2026-10-26 by refresh run
  [40360523712](https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer/actions/runs/40360523712)
  from code `99fd0a2` and promoted unchanged in commit `9340869`. The NEON records are the same ones the
  July build used (raw digest `e8d78dd7…3e29`).
  [docs/VEGETATION-SOURCE-RECEIPT.md](docs/VEGETATION-SOURCE-RECEIPT.md) records the checksums.
- RELEASE-2026 has 4,365 measurement rows in 49 plot-events at 11 sites with no matching published
  plot-opportunity row. They stay visible and are held; no effort, date, area or zero is invented.
- `data/annual_signals.rds` is the yearly tree-growth series the NEON Response Atlas can read (contract
  `neon-annual-signals-v1`, signal `veg_dbh_increment`): for each site and year, the median over plots
  of each plot's median diameter change for live trees of 10 cm or more measured about a year apart,
  with the stems and plots behind it. `scripts/build_annual_signals.R` builds it from the committed
  bundles, and every row's note says it is context only, not tested against weather. 210 rows at 30
  sites, 2016 to 2024, 73 of them thin. The other 12 sites have no rows: the desert and tropical dry
  sites have no honest yearly series, and six more have no tree remeasured about a year apart.
- `R/climate.R`, `data/climate.rds` and `data/driver_priors.csv` are byte-for-byte copies of the
  suite's shared climate layer, version 2026-12-3. The weather is Daymet v4 R1, daily 1 km estimates
  at each site's coordinates for 1991 to 2025 (Thornton and others 2022,
  [doi 10.3334/ORNLDAAC/2129](https://doi.org/10.3334/ORNLDAAC/2129)).

Cite the data as NEON asks:

> NEON (National Ecological Observatory Network). Vegetation structure (DP1.10098.001), RELEASE-2026.
> https://doi.org/10.48443/pypa-qf12. Dataset accessed from
> https://data.neonscience.org/data-products/DP1.10098.001/RELEASE-2026 on July 20, 2026.

NEON data are licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). NEON is a program of
the U.S. National Science Foundation operated by Battelle. This app is independent and is not endorsed
by NEON, Battelle or the NSF.

## Run it locally

Tested with R 4.5.2 on macOS.

```sh
git clone https://github.com/tgilbert14/NEON-Vegetation-Structure-Explorer.git
cd NEON-Vegetation-Structure-Explorer
Rscript -e 'pkgs <- c("shiny", "bslib", "bsicons", "dplyr", "tidyr", "stringr", "tibble", "plotly", "leaflet", "DT", "shinyjs", "shinycssloaders", "RColorBrewer", "htmltools"); install.packages(setdiff(pkgs, rownames(installed.packages())), repos = "https://cloud.r-project.org")'
Rscript -e 'shiny::runApp(".", port = 7416)'
```

Then open http://127.0.0.1:7416. No token or key is needed. `CARTO_BASEMAP_KEY` (see `.env.example`) is
optional; without it the maps use Esri's light gray basemap.

Before you push, run the same checks CI runs:

```sh
bash ci/local.sh
```

If you changed a file the app publishes, `node ci/manifest.mjs fix` updates its checksum in
`manifest.json`. [`ci/README.md`](ci/README.md) explains each step.

## How it refreshes and deploys

- **Deploy.** Posit Connect Cloud watches `main`, so a reviewed merge to `main` republishes the app.
  GitHub Pages serves the cover page from `docs/`. After each push to `main`, the `live` workflow waits
  until Connect serves that commit: the page's `neon-app-revision` meta must equal the md5 of the commit's
  `manifest.json`, and its `www/` files must match. A failure opens or updates a production-health issue.
- **Monthly check.** `refresh-data.yml` runs on the 3rd of each month at 13:17 UTC (06:17 in Arizona) and
  on demand. It checks the `NEON_TOKEN` secret against a NEON data endpoint, pulls the pinned release,
  builds all 42 bundles twice to prove the build is byte-identical, validates them and uploads the result
  as an artifact kept for 7 days. Each candidate rebuilds `data/annual_signals.rds` from its own bundles
  and carries the two shared climate files unchanged; all three are in its checksum receipt
  (`CANDIDATE-SHA256SUMS.txt`) and in the candidate inspector's inventory. Every job is read-only: it
  creates no branch, opens no pull request and pushes nothing.
- **Data changes.** New data reaches production only through a reviewed pull request: the owner labels it
  `build-vegetation-candidate`, the same workflow builds a candidate for that exact head, the validated
  artifact is promoted onto the branch as one change, `check` passes, and a person merges.
  [DEPLOY.md](DEPLOY.md) has the steps. Code and data change contract together: the app's runtime gate
  holds every site view if the bundles carry a different contract id from the code.
- **Checks.** Every pull request has to pass one workflow, `check` ([`ci/README.md`](ci/README.md)).
  It checks `manifest.json` in two parts: the file checksums against the files (fix with
  `node ci/manifest.mjs fix`), and the package names, versions and sources against what it installs
  under pinned R 4.5.2 from a dated Posit Package Manager snapshot (with `terra` held at 1.8-50 for
  Connect's GDAL 3.4.1).

## Repo layout

```
global.R                  packages, theme, bundle loading and validation, basemap
ui.R                      page layout: poster, place picker, tabs
server.R                  outputs, downloads, QC inspector, search, compare
R/veg_helpers.R           the measurement engine: channels, snapshots, per-hectare summaries, growth, mortality, QC
R/size_plausibility.R     size screen shared with the bundle builder
R/neon_issue_log.R        curated NEON issue-log notes shown beside the numbers they qualify
R/sampling_notes.R        dated sampling notes and plot visits per year ("How this site was sampled")
R/climate.R               the suite's shared climate layer (a copy; never edit it here)
R/annual_signals.R        the yearly tree-growth feed and the climate card's app-side parts
R/build_receipt.R         the deployed file set and the build digest meta tag
R/map_picker.R            national place map
R/report_pdf.R            one-page PDF brief
R/site_metadata.R         site code to name, state and domain
www/                      styles, app.js (loader, tour, downloads), pincards.js, vendored JS
data/sites/               42 per-site bundles
data/site_index.rds       place-map index
data/search_index.rds     network search index
data/annual_signals.rds   yearly tree growth for the Response Atlas, context only
data/climate.rds          Daymet weather and climate settings (shared layer)
data/driver_priors.csv    the suite's stated drivers (shared layer)
data/source/              source checksums and the data-quality audit
data-sample/demo.rds      fallback demo bundle
scripts/                  fetch, bundle, index, manifest and verification scripts; cover and browser checks
scripts/curation/         reviewed partial-visit verdicts and disturbance labels the build reads
docs/                     cover page (GitHub Pages), science contract, source receipt, build and test log
assets/                   README screenshots
manifest.json             Connect Cloud manifest, written by CI
DEPLOY.md                 release and deploy steps
```

## The rest of the suite

Each app explores one NEON data product with the same layout and the same rules for held and missing
values.

| App | NEON product | Open |
| --- | --- | --- |
| Small Mammal Tracker | DP1.10072.001 | [app](https://019ec337-7100-317e-5052-c3bf32ffcb79.share.connect.posit.cloud/) · [cover](https://tgilbert14.github.io/NEON-Small-Mammal-Tracker-App/) |
| Plant Diversity Explorer | DP1.10058.001 | [app](https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/) · [cover](https://tgilbert14.github.io/NEON-Plant-Diversity/) |
| Breeding Bird Explorer | DP1.10003.001 | [app](https://019ee116-75d9-5940-8ccd-9b8c7afabce4.share.connect.posit.cloud/) · [cover](https://tgilbert14.github.io/NEON-Breeding-Birds/) |
| Plant Phenology Explorer | DP1.10055.001 | [app](https://019ee118-bf17-1622-bd5d-e59cab3b36a7.share.connect.posit.cloud/) · [cover](https://tgilbert14.github.io/NEON-Plant-Phenology-Explorer/) |
| Ground Beetle Tracker | DP1.10022.001 | [app](https://019ec8ff-2a4b-e0e9-871d-07a047a571d3.share.connect.posit.cloud/) · [cover](https://tgilbert14.github.io/NEON-Ground-Beetle-Tracker/) |
| Water Chemistry Analyte Viewer | DP1.20093.001 | [app](https://019ebf59-b2ff-a20a-cb35-6d227ca6261a.share.connect.posit.cloud/) · [cover](https://tgilbert14.github.io/NEON-WaterChemistry-Analyte-Viewer-App/) |
| Mosquito Pulse | DP1.10043.001 | [app](https://019ef0b1-0099-c999-1edc-4d47826044cc.share.connect.posit.cloud/) · [cover](https://tgilbert14.github.io/NEON-Mosquito-Pulse/) |
| My Little Inverts | DP1.20120.001 | [app](https://019ef4fb-c6c4-7ddf-2667-7e1021b2ef10.share.connect.posit.cloud/) · [cover](https://tgilbert14.github.io/NEON-My-Little-Inverts/) |
| NEON Response Atlas | cross-product | [app](https://019ee1cf-a484-44eb-a181-cd495df24b3b.share.connect.posit.cloud/) · [cover](https://tgilbert14.github.io/NEON-Driver-Cascade/) |
| NEON Site Explorer and Living X-Ray | site pages | [site](https://tgilbert14.github.io/NEON-Site-Explorer/) |

## Built by Desert Data Labs

Questions or feedback: **desertdatalabs@gmail.com**. An educational data-exploration tool, not
affiliated with NEON, Battelle or the NSF.

## License

The code in this repository is released under the [MIT License](LICENSE): use it, change it and share it, and keep the copyright and license notice with any copy. Copyright (c) 2026 Desert Data Labs LLC.

The NEON data shown here is not covered by that license. It belongs to the National Ecological Observatory Network and is used under [NEON's data policy](https://www.neonscience.org/data-samples/data-policies-citation), which asks that you cite the data product and release you use.
