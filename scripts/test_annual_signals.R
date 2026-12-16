#!/usr/bin/env Rscript
# ===========================================================================
# test_annual_signals.R: the yearly tree-growth series (data/annual_signals.rds,
# the Atlas feed) and the climate card at the top of the Change tab. Tree
# growth is not tested against the weather in this release, and these checks
# hold the card, its detail and the feed to that.
#   Rscript --vanilla scripts/test_annual_signals.R
# Two checks name today's numbers (RELEASE-2026, data through 2024-12-31:
# HARV 4 years, SERC 6). A data refresh that moves them fails here so a
# person looks before the card changes. Checks on the shared layer's output
# read its rules from data/driver_priors.csv and climate.rds rather than
# its exact wording, so a re-copy of a newer layer needs no edit here.
# scripts/check_annual_signals.R separately proves the committed feed equals
# a rebuild from the committed bundles.
# ===========================================================================
suppressWarnings(suppressMessages({ library(dplyr); library(htmltools) }))
for (f in c("R/size_plausibility.R", "R/neon_issue_log.R", "R/sampling_notes.R",
            "R/veg_helpers.R", "R/climate.R", "R/annual_signals.R")) source(f)

check <- function(cond, msg) { if (!isTRUE(cond)) stop("FAIL: ", msg, call. = FALSE); cat("  ok -", msg, "\n") }

CLIM <- climate_load("data/climate.rds")
FEED <- readRDS("data/annual_signals.rds")
SITES <- sub("\\.rds$", "", list.files("data/sites", pattern = "\\.rds$"))
BUNDLES <- stats::setNames(lapply(SITES, function(s) readRDS(file.path("data/sites", paste0(s, ".rds")))), SITES)
check(!is.null(CLIM) && length(SITES) == 42L, "the climate file loads and 42 site bundles are present")

card <- function(s) {
  f <- FEED[FEED$site == s, , drop = FALSE]
  t <- climate_driver_test(CLIM, s, "veg_dbh_increment", annual_signals_card_series(f))
  list(f = f, t = t, ln = climate_card_lines(t, "Tree growth", "trees"))
}
card_text <- function(ln) unlist(ln[intersect(names(ln), c("setting", "driver", "caveat", "note", "pixel_caveat"))])
html_of <- function(x) paste(as.character(htmltools::renderTags(x)$html), collapse = "\n")
CARDS <- stats::setNames(lapply(SITES, card), SITES)

# The house rules on every word the card or its detail can show. The page's
# lines carry climate_nbsp()'s no-break space beside "=" and before a degree
# value, and R's \s does not match it, so it is read as a space here.
banned <- function(x) {
  x <- gsub(intToUtf8(160L), " ", paste(x, collapse = "\n"), fixed = TRUE)
  c(em_dash = grepl("—", x), banned_word = grepl("\\b(drives|causes|explains)\\b", x, ignore.case = TRUE),
    capital_p = grepl("(^|[.!?]\\s+)p\\s*(=|under)", x) || grepl("\\bP = ", x),
    r_or_p = grepl("\\br\\s*=|\\bp\\s*=|p under", x), na = grepl("\\bNA\\b", x))
}

cat("\n## The yearly series uses the app's own growth rules\n")
b <- BUNDLES[["HARV"]]
tg <- tree_growth(b$trees, SIZE_FOREST, b$plots)
pr <- annual_growth_pairs(b$trees, b$plots, SIZE_FOREST)
two <- tg[tg$event0 != tg$event1, , drop = FALSE]
ev_n <- table(pr$plant)
one_pair <- names(ev_n)[ev_n == 1L]
pr1 <- pr[pr$plant %in% one_pair, , drop = FALSE]
m <- merge(two, pr1, by = c("plotID", "individualID", "event0", "event1"))
check(nrow(m) > 100, sprintf("HARV: %d boles with exactly two readings appear in both tree_growth() and the yearly pairs", nrow(m)))
check(isTRUE(all.equal(m$growth_cm_yr, m$inc, tolerance = 1e-12)),
      "a bole with two readings has the same change per year in both paths")
check(identical(m$mh_change %in% TRUE, m$moved %in% TRUE), "and the same measuring-point verdict")

cat("\n## The feed meets the contract and says context only on every row\n")
check(!length(annual_signals_contract_problems(FEED)), "data/annual_signals.rds meets neon-annual-signals-v1")
check(all(grepl(ANNUAL_SIGNALS_CONTEXT, FEED$note, fixed = TRUE)), "every note says context only, not tested against weather")
si <- readRDS("data/site_index.rds")
check(identical(attr(FEED, "data_through"), attr(si, "data_through")) &&
        identical(attr(FEED, "release"), attr(si, "source_receipt")$neon_release) &&
        identical(attr(FEED, "product"), "DP1.10098.001"),
      "the feed's release, product and data_through come from the committed site index")
check(identical(sort(names(attributes(FEED))),
                sort(c("names", "row.names", "class", "contract", "product", "release", "data_through", "thin_rule", "signals"))),
      "the feed carries exactly the contract's attributes (the Atlas rejects any other)")
yr <- do.call(rbind, lapply(split(FEED, FEED$site), annual_signals_years))
check(identical(yr$thin, yr$plots < VEG_GROWTH_MIN_PLOTS | yr$stems < VEG_GROWTH_MIN_PLANTS),
      "thin is exactly fewer than 5 plots or 20 stems")
check(all(is.na(yr$plot_set) == yr$thin), "every non-thin year has a plot set and no thin year has one")
g <- annual_growth_years(BUNDLES[["HARV"]], "HARV")
hy <- annual_signals_years(FEED[FEED$site == "HARV", ])
check(identical(hy$plots, g$plots) && identical(hy$plot_set, g$plot_set) && identical(hy$stems, as.integer(g$stems)),
      "the app reads back the plots, stems and plot set the builder wrote (HARV)")

cat("\n## Basal area is never a yearly signal\n")
check(identical(unique(FEED$signal), "veg_dbh_increment") && identical(names(ANNUAL_SIGNALS_UNITS), "veg_dbh_increment"),
      "the feed's only signal is veg_dbh_increment")
check(!any(grepl("basal|_ba($|_)", CLIM$priors$response)), "the stated table has no basal-area response")

cat("\n## No r, no p, at any site and any series length\n")
check(all(vapply(CARDS, function(x) !is.null(x$ln) && x$ln$tier %in% c("not_tested", "none"), logical(1))),
      "every site's card is not tested or has no stated driver")
check(all(vapply(CARDS, function(x) is.null(x$t$links) || all(is.na(x$t$links$r) & is.na(x$t$links$p)), logical(1))) &&
        all(vapply(CARDS, function(x) identical(x$t$tried, 0L), logical(1))),
      "climate_driver_test() returns no r and no p and tries nothing")
# "Not tested in this release" plus the number of years: the lead's wording,
# and the count the layer prints (checked as a number, not as a phrase).
untested_with <- function(caveat, n) is.character(caveat) && length(caveat) == 1L &&
  startsWith(caveat, "Not tested in this release") && grepl(sprintf("\\b%d\\b", n), caveat)
y8 <- data.frame(year = 2014:2021, value = c(0.2, 0.1, 0.3, 0.2, 0.25, 0.15, 0.3, 0.2))
t8 <- climate_driver_test(CLIM, "HARV", "veg_dbh_increment", y8)
c8 <- climate_card_lines(t8, "Tree growth", "trees")$caveat
check(all(is.na(t8$links$r)) && identical(t8$tried, 0L) && untested_with(c8, 8L),
      sprintf("even 8 years give no r: the card says how many years are on file (\"%s\")", c8))
t5 <- climate_driver_test(CLIM, "HARV", "veg_dbh_increment", y8[1:5, ])
c5 <- climate_card_lines(t5, "Tree growth", "trees")$caveat
check(all(is.na(t5$links$r)) && untested_with(c5, 5L) && grepl("\\b6\\b", c5),
      sprintf("below six the card counts the years so far against six (\"%s\")", c5))
bad <- do.call(rbind, lapply(SITES, function(s) banned(card_text(CARDS[[s]]$ln))))
check(!any(bad), "no card line has an r, a p, NA, an em dash, or drives, causes or explains")
lead <- SITES[vapply(CARDS, function(x) identical(x$ln$tier, "not_tested"), logical(1))]
check(all(vapply(lead, function(s) startsWith(CARDS[[s]]$ln$caveat, "Not tested in this release"), logical(1))),
      "every card with a stated expectation says Not tested in this release")
# Where the shared table states an expectation for tree growth (a lead row for
# the site's setting, or one written for the site), and nowhere else.
veg_rows <- CLIM$priors[CLIM$priors$response == "veg_dbh_increment", , drop = FALSE]
row_site <- ifelse(is.na(veg_rows$site), "", veg_rows$site)
setting_of <- stats::setNames(CLIM$settings$setting, CLIM$settings$site)
stated <- SITES[vapply(SITES, function(s)
  any(veg_rows$tier %in% "lead" & ((veg_rows$setting %in% setting_of[[s]] & row_site == "") | row_site == s)),
  logical(1))]
check(length(lead) >= 1L && setequal(lead, stated),
      sprintf("a card states an expectation exactly where the table has one: %d sites (%s); %d state none",
              length(lead), paste(sort(lead), collapse = ", "), length(SITES) - length(lead)))

cat("\n## A plot-set break: only the latest set counts\n")
check(identical(annual_plot_sets(2016:2024, c(rep(list(LETTERS[1:20]), 3), rep(list(LETTERS[1:5]), 6)), rep(FALSE, 9)),
                c(1L, 1L, 1L, 2L, 2L, 2L, 2L, 2L, 2L)),
      "a switch from 20 plots to 5 of them starts a new plot set")
check(identical(annual_plot_sets(2019:2023, rep(list(c("a", "b")), 5), c(FALSE, FALSE, TRUE, FALSE, FALSE)),
                c(1L, 1L, NA, 2L, 2L)), "a thin year breaks the run")
check(identical(annual_plot_sets(c(2019L, 2021L), rep(list(c("a", "b")), 2), c(FALSE, FALSE)), c(1L, 2L)),
      "a gap year breaks the run")
check(identical(annual_plot_sets(2019:2020, list(c("a", "b", "c"), c("a", "b", "d")), c(FALSE, FALSE)), c(1L, 1L)),
      "an overlap of exactly 0.5 stays one set")
fake <- data.frame(site = "XXXX", year = 2016:2021, value = c(1, 2, 3, 4, 5, 6),
                   note = c("20 plots; plot set 1, 2016 to 2018", "20 plots; plot set 1, 2016 to 2018",
                            "20 plots; plot set 1, 2016 to 2018", "thin: 3 plots and 30 stems, under",
                            "5 plots; plot set 2, 2020 to 2021", "5 plots; plot set 2, 2020 to 2021"),
                   effort = 50, thin = c(FALSE, FALSE, FALSE, TRUE, FALSE, FALSE), stringsAsFactors = FALSE)
check(identical(annual_signals_card_series(fake)$year, 2020:2021), "the card series is the latest set's non-thin years")
harv <- annual_signals_years(FEED[FEED$site == "HARV", ])
check(sum(!harv$thin) > 4L && identical(annual_signals_card_series(FEED[FEED$site == "HARV", ])$year, 2021:2024) &&
        untested_with(CARDS$HARV$ln$caveat, 4L),
      sprintf("HARV has %d non-thin years over %d plot sets; the card counts 2021 to 2024 only (\"%s\")",
              sum(!harv$thin), max(harv$plot_set, na.rm = TRUE), CARDS$HARV$ln$caveat))
check(nrow(annual_signals_card_series(FEED[FEED$site == "SERC", ])) == 6L && untested_with(CARDS$SERC$ln$caveat, 6L) &&
        all(is.na(CARDS$SERC$t$links$r)),
      sprintf("SERC holds 6 years on its latest plot set, still not tested (\"%s\")", CARDS$SERC$ln$caveat))

cat("\n## The sites with no yearly series\n")
# The design note: the desert sites (woody plants remeasured every 3 to 5
# years) and the tropical dry sites (growth follows the wet season) have no
# honest yearly series. Read from the layer's settings, not its wording.
no_series_settings <- c("monsoon_desert", "cold_desert", "tropical_dry")
check(setequal(names(setting_of)[setting_of %in% no_series_settings & names(setting_of) %in% SITES], ANNUAL_SIGNALS_NO_SERIES) &&
        all(vapply(ANNUAL_SIGNALS_NO_SERIES, function(s) identical(CARDS[[s]]$ln$tier, "none"), logical(1))),
      sprintf("ANNUAL_SIGNALS_NO_SERIES (%s) is exactly the desert and tropical dry sites, and none states a driver",
              paste(ANNUAL_SIGNALS_NO_SERIES, collapse = ", ")))
check(!any(FEED$site %in% ANNUAL_SIGNALS_NO_SERIES), "and those sites have no feed rows")
detail <- function(s) html_of(veg_climate_detail(CARDS[[s]]$t, CARDS[[s]]$ln, if (nrow(CARDS[[s]]$f)) CARDS[[s]]$f else NULL,
                                                 BUNDLES[[s]]$plots, s, CLIM))
srer <- detail("SRER"); jorn <- detail("JORN")
check(identical(veg_field_seasons(BUNDLES$SRER$plots), c(2016L, 2019L, 2021L, 2024L)) &&
        grepl("field seasons with plot visits here: 2016, 2019, 2021 and 2024.", srer, fixed = TRUE),
      "SRER's detail names its remeasure years, 2016, 2019, 2021 and 2024")
check(grepl("field seasons with plot visits here: 2015, 2016, 2018, 2020 and 2023.", jorn, fixed = TRUE),
      "JORN's detail names its remeasure years, 2015, 2016, 2018, 2020 and 2023")
check(!grepl("<table", srer) && !grepl("<table", jorn) && !any(banned(c(srer, jorn))),
      "the SRER and JORN details have no table, no r and no p")

cat("\n## SOAP and the 2020 Creek Fire\n")
soap_row <- SAMPLING_NOTES[SAMPLING_NOTES$site == "SOAP" & SAMPLING_NOTES$kind == "site", , drop = FALSE]
fire <- ANNUAL_SITE_EVENTS[ANNUAL_SITE_EVENTS$site == "SOAP", , drop = FALSE]
check(nrow(fire) == 1L && isTRUE(fire$drop) && all(soap_row$start == fire$date),
      "the fire date the series uses is SAMPLING_NOTES' SOAP date, and pairs across it are left out")
for (i in seq_len(nrow(ANNUAL_SITE_EVENTS)))
  check(any(SAMPLING_NOTES$site == ANNUAL_SITE_EVENTS$site[i] & SAMPLING_NOTES$kind == "site" &
              SAMPLING_NOTES$start == ANNUAL_SITE_EVENTS$date[i]),
        sprintf("%s %s is a dated site note", ANNUAL_SITE_EVENTS$site[i], format(ANNUAL_SITE_EVENTS$date[i])))
syn <- data.frame(date0 = as.Date(c("2020-06-01", "2020-09-20", "2019-06-01")),
                  date1 = as.Date(c("2021-06-01", "2021-09-20", "2020-06-01")))
mk <- annual_site_event_marks(syn, "SOAP")
check(identical(is.na(mk$dropped), c(FALSE, TRUE, TRUE)), "a SOAP pair across 2020-09-04 is dropped; pairs on either side are kept")
sp <- annual_growth_pairs(BUNDLES$SOAP$trees, BUNDLES$SOAP$plots, SIZE_FOREST)
sp <- if (is.null(sp)) data.frame(date0 = as.Date(character()), date1 = as.Date(character())) else sp
sp <- annual_site_event_marks(sp, "SOAP")
across <- sp$date0 < fire$date & sp$date1 >= fire$date
check(all(!is.na(sp$dropped[across])) && !any(FEED$site == "SOAP"),
      sprintf("SOAP: every pair across the fire is marked dropped (%d pairs cross it, none a year apart), and SOAP has no feed rows",
              sum(across)))
soap_card <- html_of(veg_climate_card(CARDS$SOAP$ln, "SOAP"))
check(grepl(sprintf("The Creek Fire burned this site in %s.", format(fire$date, "%B %Y")), soap_card, fixed = TRUE),
      "the SOAP card carries the fire line, dated from the same note")
check(sum(vapply(SITES, function(s) grepl("ec-clim-site", html_of(veg_climate_card(CARDS[[s]]$ln, s))), logical(1))) == 1L,
      "only SOAP's card has the site line")
jerc <- FEED[FEED$site == "JERC" & grepl("Hurricane Michael", FEED$note), ]
check(nrow(jerc) >= 1L && all(jerc$year == 2019L), "JERC's 2019 year names Hurricane Michael, which its pairs span")

cat("\n## Every card and detail at all 42 sites\n")
html <- vapply(SITES, function(s) paste(html_of(veg_climate_card(CARDS[[s]]$ln, s)), detail(s)), "")
bad <- do.call(rbind, lapply(html, banned))
check(!any(bad[, c("em_dash", "banned_word", "capital_p", "r_or_p")]),
      "no card or detail has an r, a p, an em dash, or drives, causes or explains")
check(!any(grepl("plotly|scatter|<svg class=\"main-svg", html)), "no card or detail draws a chart")
check(all(grepl("Not tested in this release.", html, fixed = TRUE)), "every detail says Not tested in this release")
harv_wait <- veg_rows$waiting_for[veg_rows$tier %in% "lead" & veg_rows$setting %in% setting_of[["HARV"]] & row_site == ""][1]
check(!is.na(harv_wait) && nzchar(harv_wait) &&
        grepl(sprintf("A test waits for %s.", sub("\\.$", "", harv_wait)), html[["HARV"]], fixed = TRUE) &&
        lengths(regmatches(html[["HARV"]], gregexpr("class=\"clim-count\">yes</td>", html[["HARV"]], fixed = TRUE))) == 4L,
      sprintf("HARV's detail says what a test waits for (%s) and marks 4 counted years", harv_wait))
# "Counts toward six" names a test, so it shows only where the table states an
# expectation; a site with no stated driver lists its years without it.
none_with_years <- SITES[vapply(SITES, function(s) identical(CARDS[[s]]$ln$tier, "none") && nrow(CARDS[[s]]$f) > 0L,
                                logical(1))]
check(length(none_with_years) > 0L &&
        all(vapply(none_with_years, function(s) grepl("<table", html[[s]], fixed = TRUE) &&
                     !grepl("Counts toward six", html[[s]], fixed = TRUE) && !grepl(">yes</td>", html[[s]], fixed = TRUE),
                   logical(1))) &&
        all(vapply(lead, function(s) grepl("Counts toward six", html[[s]], fixed = TRUE), logical(1))),
      sprintf("the Counts toward six column shows at the %d sites that state an expectation and at none of the %d no-driver sites with yearly rows (%s)",
              length(lead), length(none_with_years), paste(none_with_years, collapse = ", ")))
txt <- c(VEG_CLIMATE_CARD_NOTES, ANNUAL_SIGNALS_TEXT, annual_signals_thin_rule(), unique(FEED$note), unique(FEED$unit),
         unique(FEED$effort_unit))
check(!any(banned(txt)[c("em_dash", "banned_word", "capital_p")]), "the feed's words keep the same rules")

cat("\n## A degree value stays on one line of the page (layer 2026-12-4)\n")
# climate_nbsp() puts a no-break space beside the "=" in "r = " and "p = " and
# between a number and its degrees C, so a phone does not break a value from
# its unit. It goes where a line becomes HTML: the line() helper that writes
# every card line, and the detail's setting line. The reason under "Why this
# driver" and the "A test waits for" text are table text and stay as they are.
# These checks fail on main ef0c11b, where the lines print the plain text.
fn_of <- function(e) if (is.call(e) && is.name(e[[1]])) as.character(e[[1]]) else ""
calls_where <- function(e, keep) {
  if (!is.call(e)) return(list())
  out <- if (keep(e)) list(e) else list()
  for (i in seq_along(e)[-1L]) if (!identical(e[[i]], quote(expr = ))) out <- c(out, calls_where(e[[i]], keep))
  out
}
signal_exprs <- parse("R/annual_signals.R", keep.source = FALSE)
fn_body <- function(name) {
  hit <- Filter(function(e) is.call(e) && identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name(name)), signal_exprs)
  if (length(hit) == 1L) hit[[1]][[3]] else NULL
}
clim_line_divs <- calls_where(fn_body("veg_climate_card"), function(e) {
  identical(e[[1]], quote(tags$div)) && is.call(e[["class"]]) &&
    identical(e[["class"]][[2]], "ec-clim-line")
})
check(length(clim_line_divs) == 1L && {
        a <- as.list(clim_line_divs[[1]])[-1L]
        a <- a[names(a) != "class"]
        length(a) == 1L && identical(a[[1]], quote(climate_nbsp(x)))
      },
      "R/annual_signals.R: the line() helper writes every card line through climate_nbsp()")
setting_bold <- calls_where(fn_body("veg_climate_detail"), function(e) {
  identical(e[[1]], quote(tags$b)) && length(e) == 2L && !is.character(e[[2]])
})
nbsp_in_detail <- calls_where(fn_body("veg_climate_detail"), function(e) identical(fn_of(e), "climate_nbsp"))
check(length(setting_bold) == 1L && identical(setting_bold[[1]][[2]], quote(climate_nbsp(ln$setting))) &&
        length(nbsp_in_detail) == 1L,
      "R/annual_signals.R: the detail's setting line goes through climate_nbsp(), and nothing else in the detail does")
nb <- intToUtf8(160L); deg_c <- paste0(intToUtf8(176L), "C")
deg_sites <- SITES[vapply(SITES, function(s) grepl(paste0("[0-9] ", deg_c), CARDS[[s]]$ln$setting), logical(1))]
check(length(deg_sites) > 0L &&
        all(vapply(deg_sites, function(s) {
          h <- html[[s]]
          lengths(regmatches(h, gregexpr(paste0("[0-9]", nb, deg_c), h))) == 2L &&
            !grepl(paste0("[0-9] ", deg_c), h)
        }, logical(1))),
      sprintf("the card and detail of the %d sites whose setting line holds a degree value (%s) keep each value on one line",
              length(deg_sites), paste(deg_sites, collapse = ", ")))
check(all(banned(climate_nbsp(c("r = +0.65", "Weak link: p = 0.04")))[c("r_or_p", "capital_p")] == c(TRUE, FALSE)) &&
        banned(climate_nbsp("No clear link. p = 0.2"))[["capital_p"]],
      "banned() still finds an r or a p that climate_nbsp() has bound, so the checks above see the page's text")

cat("\n## A statistic in the app's own page text stays on one line (layer 2026-12-15)\n")
# From 2026-12-15 climate_nbsp() also binds <, >, and the two or-equal signs
# beside r and p. Every string the app writes with an r or a p and a spaced
# sign goes through it where it becomes page text. The one exception is the
# growth chart's title, which Plotly draws as one line of SVG (it does not wrap)
# and the PNG download keeps. Fails on main 4f146c0, where the "Size vs growth"
# popover printed "p < 0.05" as plain text and broke after the p at 375 and
# 390 px.
stat_re <- paste0("(^|[^[:alnum:]_.])[rp] (=|<|>|", intToUtf8(8804L), "|", intToUtf8(8805L), "|&lt;|&gt;|&le;|&ge;) ")
chart_title <- "%s<br>Spearman r = %+.2f, p = %.3f, n = %d"   # server.R, the growthSize title
stat_strings <- function(e, inside = FALSE) {
  if (is.character(e)) return(if (length(e) == 1L && grepl(stat_re, e, perl = TRUE)) list(list(text = e, wrapped = inside)) else list())
  if (!is.call(e)) return(list())
  inside <- inside || identical(fn_of(e), "climate_nbsp")
  out <- list()
  for (i in seq_along(e)[-1L]) if (!identical(e[[i]], quote(expr = ))) out <- c(out, stat_strings(e[[i]], inside))
  out
}
stat_hits <- do.call(rbind, lapply(c("global.R", "ui.R", "server.R", setdiff(Sys.glob("R/*.R"), "R/climate.R")), function(f) {
  h <- unlist(lapply(parse(f, keep.source = FALSE, encoding = "UTF-8"), stat_strings), recursive = FALSE)
  if (!length(h)) return(NULL)
  data.frame(file = f, text = vapply(h, `[[`, "", "text"), wrapped = vapply(h, `[[`, NA, "wrapped"), stringsAsFactors = FALSE)
}))
loose <- stat_hits[!stat_hits$wrapped & !(stat_hits$file == "server.R" & stat_hits$text == chart_title), , drop = FALSE]
check(any(stat_hits$wrapped & stat_hits$file == "ui.R") && any(stat_hits$text == chart_title) && !nrow(loose),
      paste0(sprintf("every string with an r or a p and a spaced sign goes through climate_nbsp() where it becomes page text (%d of %d; the other is the growth chart's title)",
                     sum(stat_hits$wrapped), nrow(stat_hits)),
             if (nrow(loose)) paste0(": not through it: ", paste(sprintf("%s \"%s\"", loose$file, substr(loose$text, 1, 70)), collapse = "; ")) else ""))

cat("\nAll annual-signal and climate-card checks passed.\n")
