# ===========================================================================
# NEON Vegetation Structure Explorer: how each site was sampled.
#
# One source of truth for the dated sampling notes. The "How this site was
# sampled" view, the PDF report and the zip download all read SAMPLING_NOTES
# through sampling_notes_for(). Every row is documented in NEON's product
# change log for DP1.10098.001 (read 2026-12-04 from
# https://data.neonscience.org/api/v0/products/DP1.10098.001) or measured in
# the committed bundles, and the issue number is in source_label.
#
# The curated issue log (R/neon_issue_log.R) keeps the long notes that sit
# beside an estimate; a row here that covers the same entry only points at it.
#
# Columns: site (a site code or "all"), start, end (NA for a change that
# persists), kind (design, gap, site, method; "site" is kept for a disturbance
# that changes what this site's numbers describe, and its label is shown on
# the banners themselves), label (at most 40 characters),
# text (one sentence, at most 30 words), source_label, source_url.
# ===========================================================================

SAMPLING_NOTES_RETRIEVED <- "2026-12-04"
.SN_PRODUCT_URL <- "https://data.neonscience.org/data-products/DP1.10098.001"
.SN_FIRE_URL <- "https://www.neonscience.org/impact/observatory-blog/domain-digest-no-4-fire-field-sites-and-recovery"

.sn_rows <- function(site, start, end, kind, label, text, source_label, source_url = .SN_PRODUCT_URL) {
  data.frame(site = site, start = as.Date(start), end = as.Date(end), kind = kind, label = label,
             text = text, source_label = source_label, source_url = source_url,
             stringsAsFactors = FALSE)
}

# NEON issue 16302: annual tower sampling stopped at the desert sites.
.SN_DESERT <- c("JORN", "MOAB", "ONAQ", "SRER")
# NEON issue 16303: the same at slow-growing sites (the desert four are covered above).
.SN_SLOW <- c("BONA", "DEJU", "HEAL", "NIWO", "RMNP", "SJER", "SOAP", "TEAK", "WREF", "YELL")
# NEON issue 16304: dendrometer bands in a subset of tower plots.
.SN_DENDRO <- c("BONA", "DEJU", "HEAL", "NIWO", "RMNP", "SJER", "SOAP", "TEAK", "WREF", "YELL")
# NEON issues 52905 and 86204: annual tower plots reselected, 2020 to 2023.
.SN_RESELECT <- c("BONA", "CLBJ", "DEJU", "DELA", "GRSM", "KONZ", "LENO", "MLBS", "ORNL", "PUUM",
                  "STEI", "TREE", "UNDE")

SAMPLING_NOTES <- rbind(
  .sn_rows("all", "2014-01-01", NA, "design", "5 tower plots a year, all every 5 yr",
           "At most sites NEON remeasures 5 tower plots each year and every plot about every 5 years, so the number of plot visits swings from year to year.",
           "NEON issue 86204"),
  .sn_rows("all", "2020-03-10", NA, "design", "Visit records complete from Mar 2020",
           "Before March 2020 NEON published records only for plots it sampled, so missed plots are invisible; those older visits feed growth and mortality only.",
           "NEON issue 16306"),
  .sn_rows("all", "2020-03-23", "2021-12-31", "gap", "2020-21: COVID, fewer visits",
           "COVID-19 safety measures reduced or cancelled field sampling from March 2020 through 2021; cancelled visits are marked sampling impractical and held.",
           "NEON issue 17962"),
  .sn_rows("all", "2023-03-01", NA, "method", "50 m² nested subplot from 2023",
           "NEON added a 50 m² nested subplot for shrubs and saplings in March 2023; each visit's own sampled area is the denominator.",
           "NEON issue 77907"),
  .sn_rows("all", "2026-01-01", "2026-12-31", "gap", "2026: distributed plots skipped",
           "NEON suspended distributed-plot sampling in 2026, so those plots go 6 years between visits; annual tower sampling continues.",
           "NEON issue 110007"),
  .sn_rows("all", "2026-11-12", NA, "method", "RELEASE-2027 recalculates areas",
           "RELEASE-2027 recalculates every sampled area and removes duplicate records, so per-hectare values here will move at the next data refresh.",
           "NEON issues 117604, 118804"),
  .sn_rows(.SN_DESERT, "2017-03-09", NA, "design", "Tower plots every 5 yr from 2018",
           "Yearly tower sampling stopped in March 2017 because it damaged soils and shrubs; tower plots went to every 3 years, then every 5 from July 2018.",
           "NEON issue 16302"),
  .sn_rows(.SN_SLOW, "2017-03-09", NA, "design", "Tower plots every 5 yr from 2018",
           "Yearly diameter remeasurement stopped in March 2017 at slow-growing sites; tower plots went to every 3 years, then every 5 from July 2018.",
           "NEON issue 16303"),
  .sn_rows(.SN_DENDRO, "2017-03-09", NA, "method", "Dendrometer-only tower visits",
           "Since 2017 some tower plots here get dendrometer band readings only; those visits carry no full census and are held.",
           "NEON issue 16304"),
  .sn_rows(.SN_RESELECT, "2020-03-01", "2023-08-01", "design", "Annual tower plots reselected 2020-23",
           "NEON changed which tower plots it remeasures each year between 2020 and 2023, so yearly change may follow different plots (see the issue note).",
           "NEON issues 52905, 86204"),
  .sn_rows("SOAP", "2020-09-04", NA, "site", "Post-fire stand (Creek Fire 2020)",
           "Every SOAP plot behind the stand values was measured in 2023, after the September 2020 Creek Fire burned much of the site, so they describe the post-fire stand.",
           "NEON Domain Digest: fire at field sites", .SN_FIRE_URL),
  .sn_rows("SOAP", "2020-09-04", NA, "site", "Change spans the 2020 fire",
           "SOAP's growth and mortality compare 2015 to 2019 censuses with 2023 censuses of the same tower plots, so the mortality rate includes any deaths from the fire.",
           "NEON Domain Digest: fire at field sites", .SN_FIRE_URL),
  .sn_rows("JERC", "2018-10-11", NA, "site", "After Hurricane Michael (Oct 2018)",
           "NEON plot remarks say Hurricane Michael heavily impacted JERC on 11 October 2018; every census behind the stand values is later, so they describe the post-hurricane stand.",
           "NEON plot remarks (vst_perplotperyear)"),
  .sn_rows("OSBS", "2017-09-11", NA, "site", "After Hurricane Irma (Sep 2017)",
           "NEON plot remarks say Hurricane Irma hit OSBS on 11 September 2017; every census behind the stand values is later, so they describe the post-hurricane stand.",
           "NEON plot remarks (vst_perplotperyear)")
)
rownames(SAMPLING_NOTES) <- NULL

# This site's notes (its own rows and the "all" rows), oldest first.
sampling_notes_for <- function(site) {
  site <- if (is.null(site) || !length(site) || is.na(site[[1]])) "" else toupper(as.character(site[[1]]))
  out <- SAMPLING_NOTES[SAMPLING_NOTES$site %in% c("all", site), , drop = FALSE]
  out <- out[order(out$start, out$site == "all"), , drop = FALSE]
  rownames(out) <- NULL
  out
}

# Plot visits by year for one channel, measured from the bundle's plot-event
# table: tower and distributed visits, how many pass the support gate (and of
# those, how many are pre-March-2020 visits that feed change only), and how
# many are held. Years are NEON's field-season years (from the eventID).
sampling_effort_table <- function(plots, spec) {
  empty <- data.frame(year = integer(), tower = integer(), distributed = integer(),
                      supported = integer(), change_only = integer(), held = integer())
  if (is.null(plots) || !nrow(plots) || !(spec$support %in% names(plots))) return(empty)
  p <- as.data.frame(plots)
  # The field season is the year in NEON's eventID (a 2021 visit can be dated
  # January 2022); the visit date's year fills in when the eventID has none.
  yr <- suppressWarnings(as.integer(sub("^.*_([0-9]{4})$", "\\1", as.character(p$eventID))))
  date_yr <- if ("year" %in% names(p)) suppressWarnings(as.integer(p$year)) else rep(NA_integer_, nrow(p))
  yr[is.na(yr)] <- date_yr[is.na(yr)]
  status <- as.character(p[[spec$support]])
  ptype <- if ("plotType" %in% names(p)) tolower(as.character(p$plotType)) else rep(NA_character_, nrow(p))
  legacy <- status %in% "supported_legacy_schema"
  sup <- status %in% c("sampled_with_records", "sampled_absence") | legacy
  keep <- !is.na(yr)
  if (!any(keep)) return(empty)
  years <- sort(unique(yr[keep]))
  out <- data.frame(
    year = years,
    tower = vapply(years, function(y) sum(keep & yr == y & ptype %in% "tower"), integer(1)),
    distributed = vapply(years, function(y) sum(keep & yr == y & ptype %in% "distributed"), integer(1)),
    supported = vapply(years, function(y) sum(keep & yr == y & sup), integer(1)),
    change_only = vapply(years, function(y) sum(keep & yr == y & legacy), integer(1)),
    held = vapply(years, function(y) sum(keep & yr == y & !sup), integer(1)))
  out
}

# Labels of this site's disturbance notes (kind "site"), shown on the banners
# so a reader meets them without opening the view.
sampling_site_flags <- function(site) {
  n <- sampling_notes_for(site)
  n$label[n$kind == "site" & n$site != "all"]
}

# The notes as a CSV-ready frame for the zip and the plot export.
sampling_notes_csv <- function(site) {
  n <- sampling_notes_for(site)
  data.frame(site = n$site, start = format(n$start), end = ifelse(is.na(n$end), "", format(n$end)),
             kind = n$kind, label = n$label, text = n$text,
             source = n$source_label, source_url = n$source_url, stringsAsFactors = FALSE)
}
