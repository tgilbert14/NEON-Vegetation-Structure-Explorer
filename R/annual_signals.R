# ===========================================================================
# annual_signals.R: the yearly tree-growth series this app publishes for the
# NEON Cross-Product Response Atlas (data/annual_signals.rds, contract
# neon-annual-signals-v1), and the years the climate card counts.
#
# Context only. data/driver_priors.csv marks veg_dbh_increment testable "no"
# in this release, so the series is never set against the weather here, and
# every row's note says so. It is published so the years accumulate.
#
# One signal, veg_dbh_increment, tree channel only. Stand basal area is a
# standing stock read about every 5 years; it has no yearly series and never
# appears here.
#   pairs   each bole's consecutive readings 0.75 to 1.35 years apart, from
#           .growth_events() in R/veg_helpers.R, the rules tree_growth() uses:
#           supported events (pre-2020 records admitted for change), live
#           permanent stems of 10 cm or more, the same measuring point, no
#           resurrected plants; the change inside the -2 to +5 cm/yr screen
#   year    the calendar year of the later reading (a bole with two pairs in
#           one year keeps the later one, so each stem counts once)
#   value   the median over plots of each plot's median change, cm per year
#   effort  the stems in those pairs
#   thin    fewer than VEG_GROWTH_MIN_PLOTS plots or VEG_GROWTH_MIN_PLANTS
#           stems; the value is kept and the year is not counted
#   plot set  consecutive non-thin years whose plot lists overlap by a
#           Jaccard index of at least 0.5, with no gap year. NEON changed
#           which tower plots it remeasures each year (issues 52905, 86204),
#           so the card counts the non-thin years of the latest plot set only.
#
# A site whose stated row says there is no yearly series has no rows: the
# desert sites, remeasured every 3 to 5 years, and the tropical dry sites,
# where growth follows the wet season (ANNUAL_SIGNALS_NO_SERIES; a test ties
# the list to the card text). A pair across the 2020 Creek Fire at SOAP is
# left out; a pair across a hurricane at JERC or OSBS is kept and its year's
# note names it. Plot disturbances NEON recorded at the later visit are named
# in the note too.
#
# scripts/build_annual_signals.R writes the file from the committed bundles;
# scripts/check_annual_signals.R proves the committed file equals a rebuild.
# ===========================================================================

ANNUAL_SIGNALS_CONTRACT <- "neon-annual-signals-v1"
ANNUAL_SIGNALS_COLS <- c(site = "character", year = "integer", signal = "character",
                         value = "numeric", unit = "character", effort = "numeric",
                         effort_unit = "character", thin = "logical", note = "character")
ANNUAL_SIGNAL_ID <- "veg_dbh_increment"
ANNUAL_SIGNALS_UNITS <- c(
  veg_dbh_increment = "cm per year, median over plots of each plot's median stem increment")
ANNUAL_SIGNALS_EFFORT_UNIT <- "stems remeasured about 1 year apart"
ANNUAL_SIGNALS_TEXT <- c(
  veg_dbh_increment = paste0(
    "Yearly trunk diameter growth: live trees of 10 cm or more measured twice, 0.75 to 1.35 years ",
    "apart, at the same point; each plot's median change, then the median over plots, filed under ",
    "the year of the later reading. Context only, not tested against weather; ",
    "axis label: diameter growth, cm per year."))
# value and effort are rounded to 6 places (the contract's rule).
ANNUAL_SIGNALS_DIGITS <- 6L
ANNUAL_GROWTH_YEARS <- c(0.75, 1.35)
ANNUAL_PLOT_SET_OVERLAP <- 0.5
ANNUAL_SIGNALS_CONTEXT <- "context only, not tested against weather"
# Sites whose stated row in data/driver_priors.csv says no yearly series exists.
ANNUAL_SIGNALS_NO_SERIES <- c("GUAN", "JORN", "LAJA", "MOAB", "ONAQ", "SRER")
# Dated site-wide events from R/sampling_notes.R (kind "site"). A pair across
# an event with drop = TRUE is left out; otherwise its year's note names it.
ANNUAL_SITE_EVENTS <- data.frame(
  site = c("SOAP", "JERC", "OSBS"),
  date = as.Date(c("2020-09-04", "2018-10-11", "2017-09-11")),
  name = c("the Creek Fire", "Hurricane Michael", "Hurricane Irma"),
  drop = c(TRUE, FALSE, FALSE),
  stringsAsFactors = FALSE)
# disturbance_classes codes (the bundle codebook) in plain words.
ANNUAL_DISTURBANCE_WORDS <- c(
  burn_prescribed = "prescribed burn", fire_unspecified = "fire", fire_wild = "wildfire",
  wind_hurricane = "hurricane", flood = "flood", harvest_logging = "logging",
  brush_mowing = "mowing")

annual_signals_thin_rule <- function()
  sprintf(paste0("A site-year is thin when fewer than %d plots or %d stems were remeasured about a ",
                 "year apart; its value is kept, and it is not counted toward the six years a test needs."),
          VEG_GROWTH_MIN_PLOTS, VEG_GROWTH_MIN_PLANTS)

annual_signals_empty <- function()
  data.frame(site = character(), year = integer(), signal = character(), value = numeric(),
             unit = character(), effort = numeric(), effort_unit = character(),
             thin = logical(), note = character(), stringsAsFactors = FALSE)

.as_count <- function(n, word) sprintf("%d %s%s", as.integer(n), word, if (n == 1) "" else "s")

# Every consecutive pair of one bole's events, with the measuring-point check
# for that pair: moved when the later event records a new point (or, with no
# code, the height changed by more than VEG_MH_TOLERANCE_CM), or when either
# event's stems were measured at heights further apart than that.
annual_growth_pairs <- function(trees, plots, spec = SIZE_FOREST) {
  ev <- .growth_events(trees, spec, plots)
  if (is.null(ev) || nrow(ev) < 2L) return(NULL)
  later <- which(duplicated(ev$.plant_key))     # ev is in time order within each bole
  if (!length(later)) return(NULL)
  earlier <- later - 1L
  yrs <- as.numeric(ev$date[later] - ev$date[earlier]) / 365.25
  moved <- ev$pair_moved[later] %in% TRUE |
    ev$mh_span[later] > VEG_MH_TOLERANCE_CM | ev$mh_span[earlier] > VEG_MH_TOLERANCE_CM
  data.frame(plotID = .chr(ev$plotID[later]), individualID = .chr(ev$individualID[later]),
             plant = ev$.plant_key[later],
             event0 = .chr(ev$eventID[earlier]), event1 = .chr(ev$eventID[later]),
             date0 = ev$date[earlier], date1 = ev$date[later],
             d0 = ev$diameter[earlier], d1 = ev$diameter[later], yrs = yrs, moved = moved,
             inc = (ev$diameter[later] - ev$diameter[earlier]) / yrs,
             stringsAsFactors = FALSE)
}

# Marks each pair against the site's dated events: `dropped` names an event
# the pair crosses that leaves it out, `spans` one it crosses that is only noted.
annual_site_event_marks <- function(p, site) {
  p$dropped <- rep(NA_character_, nrow(p)); p$spans <- rep(NA_character_, nrow(p))
  ev <- ANNUAL_SITE_EVENTS[ANNUAL_SITE_EVENTS$site %in% site, , drop = FALSE]
  for (i in seq_len(nrow(ev))) {
    across <- p$date0 < ev$date[i] & p$date1 >= ev$date[i]
    if (isTRUE(ev$drop[i])) p$dropped[across] <- ev$name[i] else p$spans[across] <- ev$name[i]
  }
  p
}

# Disturbance codes recorded at each plot visit, as plain words; stops on a
# code the map does not know (a new NEON code needs a reviewed word first).
.annual_disturbance <- function(plots) {
  p <- as.data.frame(plots)
  if (!"disturbance_classes" %in% names(p)) return(data.frame(plotID = character(), eventID = character(), word = character()))
  cls <- .chr(p$disturbance_classes)
  has <- !is.na(cls) & nzchar(trimws(cls))
  if (!any(has)) return(data.frame(plotID = character(), eventID = character(), word = character()))
  parts <- strsplit(cls[has], ";", fixed = TRUE)
  codes <- trimws(tolower(unlist(parts)))
  codes <- codes[nzchar(codes)]
  unknown <- setdiff(codes, names(ANNUAL_DISTURBANCE_WORDS))
  if (length(unknown))
    stop("disturbance_classes holds a code with no plain word in ANNUAL_DISTURBANCE_WORDS: ",
         paste(unknown, collapse = ", "), call. = FALSE)
  n <- lengths(parts)
  out <- data.frame(plotID = rep(.chr(p$plotID[has]), n), eventID = rep(.chr(p$eventID[has]), n),
                    code = trimws(tolower(unlist(parts))), stringsAsFactors = FALSE)
  out <- out[nzchar(out$code), , drop = FALSE]
  out$word <- unname(ANNUAL_DISTURBANCE_WORDS[out$code])
  unique(out[c("plotID", "eventID", "word")])
}

# One row per site-year with a comparable annual pair: value, plots, stems,
# thin, plot set (non-thin years only) and what the note names. NULL when the
# site has no such pair.
annual_growth_years <- function(bundle, site) {
  p <- annual_growth_pairs(bundle$trees, bundle$plots, SIZE_FOREST)
  if (is.null(p) || !nrow(p)) return(NULL)
  p <- p[p$yrs >= ANNUAL_GROWTH_YEARS[1] & p$yrs <= ANNUAL_GROWTH_YEARS[2], , drop = FALSE]
  if (!nrow(p)) return(NULL)
  p <- annual_site_event_marks(p, site)
  comparable <- !p$moved & is.finite(p$inc) & p$inc >= VEG_GROWTH_SCREEN[1] & p$inc <= VEG_GROWTH_SCREEN[2]
  p$year <- as.integer(format(p$date1, "%Y"))
  dropped <- p[comparable & !is.na(p$dropped), , drop = FALSE]
  p <- p[comparable & is.na(p$dropped), , drop = FALSE]
  if (!nrow(p)) return(NULL)
  # A bole read twice in one calendar year has two pairs filed under that year;
  # keep the one with the later reading, which covers that year's growth, so
  # each stem counts once.
  p <- p[order(p$plant, p$year, -as.numeric(p$date1), method = "radix"), , drop = FALSE]
  p <- p[!duplicated(p[c("plant", "year")]), , drop = FALSE]

  pl <- as.data.frame(bundle$plots)
  status <- stats::setNames(.chr(pl[[SIZE_FOREST$support]]), paste(.chr(pl$plotID), .chr(pl$eventID), sep = "\r"))
  legacy_at <- function(plot, event) unname(status[paste(plot, event, sep = "\r")]) %in% VEG_LEGACY_SCHEMA_STATUS
  p$legacy <- legacy_at(p$plotID, p$event0) | legacy_at(p$plotID, p$event1)
  dist <- .annual_disturbance(pl)

  years <- sort(unique(p$year))
  rows <- lapply(years, function(y) {
    d <- p[p$year == y, , drop = FALSE]
    per_plot <- vapply(split(d$inc, d$plotID), stats::median, numeric(1))
    plot_ids <- sort(names(per_plot), method = "radix")
    visits <- unique(d[c("plotID", "event1")])
    dd <- merge(visits, dist, by.x = c("plotID", "event1"), by.y = c("plotID", "eventID"))
    words <- if (nrow(dd)) {
      k <- tapply(dd$plotID, dd$word, function(v) length(unique(v)))
      k <- k[order(names(k), method = "radix")]
      paste(sprintf("%s (%s)", names(k), vapply(k, function(n) .as_count(n, "plot"), "")), collapse = ", ")
    } else ""
    spans <- sort(unique(stats::na.omit(d$spans)), method = "radix")
    gone <- dropped[dropped$year == y, , drop = FALSE]
    data.frame(year = as.integer(y), value = stats::median(unname(per_plot)),
               plots = length(per_plot), stems = nrow(d),
               thin = length(per_plot) < VEG_GROWTH_MIN_PLOTS || nrow(d) < VEG_GROWTH_MIN_PLANTS,
               legacy = any(d$legacy), disturbance = words,
               spans = paste(spans, collapse = " and "),
               dropped = nrow(gone), dropped_by = paste(sort(unique(gone$dropped), method = "radix"), collapse = " and "),
               plot_list = I(list(plot_ids)), stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  out$plot_set <- annual_plot_sets(out$year, out$plot_list, out$thin)
  out$set_from <- NA_integer_; out$set_to <- NA_integer_
  ok <- !is.na(out$plot_set)
  if (any(ok)) {
    out$set_from[ok] <- as.integer(stats::ave(out$year[ok], out$plot_set[ok], FUN = min))
    out$set_to[ok] <- as.integer(stats::ave(out$year[ok], out$plot_set[ok], FUN = max))
  }
  out$plot_list <- NULL
  out
}

# Plot sets over a site's years (sorted, one per element): consecutive
# non-thin years stay in one set while they are one year apart and their plot
# lists overlap by a Jaccard index of at least ANNUAL_PLOT_SET_OVERLAP. A thin
# year gets NA and breaks the run. Sets are numbered 1, 2, ... in time order.
annual_plot_sets <- function(year, plot_lists, thin) {
  set <- rep(NA_integer_, length(year))
  ok <- which(!thin)
  if (!length(ok)) return(set)
  jac <- function(a, b) length(intersect(a, b)) / length(union(a, b))
  s <- integer(length(ok)); s[1] <- 1L
  for (j in seq_along(ok)[-1]) {
    a <- ok[j - 1L]; b <- ok[j]
    same <- year[b] - year[a] == 1L && jac(plot_lists[[a]], plot_lists[[b]]) >= ANNUAL_PLOT_SET_OVERLAP
    s[j] <- s[j - 1L] + if (same) 0L else 1L
  }
  set[ok] <- s
  set
}

# The note for one site-year row of annual_growth_years().
annual_signals_note <- function(r) {
  parts <- if (isTRUE(r$thin))
    sprintf("thin: %s and %s, under the %d plots and %d stems a year needs",
            .as_count(r$plots, "plot"), .as_count(r$stems, "stem"), VEG_GROWTH_MIN_PLOTS, VEG_GROWTH_MIN_PLANTS)
  else c(.as_count(r$plots, "plot"),
         sprintf("plot set %d, %s", r$plot_set,
                 if (r$set_from == r$set_to) sprintf("%d only", r$set_from) else sprintf("%d to %d", r$set_from, r$set_to)))
  parts <- c(parts, ANNUAL_SIGNALS_CONTEXT)
  if (isTRUE(r$legacy)) parts <- c(parts, "uses readings from before March 2020")
  if (nzchar(r$disturbance)) parts <- c(parts, paste("disturbance recorded:", r$disturbance))
  if (nzchar(r$spans)) parts <- c(parts, paste("spans", r$spans))
  if (r$dropped > 0) parts <- c(parts, sprintf("%s across %s left out", .as_count(r$dropped, "pair"), r$dropped_by))
  paste(parts, collapse = "; ")
}

# The feed rows for one site (empty for a site with no yearly series).
annual_signals_site <- function(bundle, site) {
  if (site %in% ANNUAL_SIGNALS_NO_SERIES) return(annual_signals_empty())
  y <- annual_growth_years(bundle, site)
  if (is.null(y) || !nrow(y)) return(annual_signals_empty())
  data.frame(site = site, year = y$year, signal = ANNUAL_SIGNAL_ID,
             value = round(y$value, ANNUAL_SIGNALS_DIGITS),
             unit = unname(ANNUAL_SIGNALS_UNITS[ANNUAL_SIGNAL_ID]),
             effort = round(as.numeric(y$stems), ANNUAL_SIGNALS_DIGITS),
             effort_unit = ANNUAL_SIGNALS_EFFORT_UNIT, thin = y$thin,
             note = vapply(seq_len(nrow(y)), function(i) annual_signals_note(y[i, , drop = FALSE]), ""),
             stringsAsFactors = FALSE)
}

# The attributes the Atlas reads, from the committed site index.
annual_signals_attrs <- function(x, site_index) {
  rec <- attr(site_index, "source_receipt")
  get1 <- function(v, what) {
    if (is.null(v) || length(v) != 1L || is.na(v) || !nzchar(trimws(as.character(v))))
      stop(sprintf("the site index has no %s; the Atlas feed needs it", what), call. = FALSE)
    trimws(as.character(v))
  }
  attr(x, "contract") <- ANNUAL_SIGNALS_CONTRACT
  attr(x, "product") <- get1(rec$product, "product")
  attr(x, "release") <- get1(rec$neon_release, "release")
  attr(x, "data_through") <- substr(get1(attr(site_index, "data_through"), "data_through"), 1L, 10L)
  attr(x, "thin_rule") <- annual_signals_thin_rule()
  attr(x, "signals") <- ANNUAL_SIGNALS_TEXT[sort(unique(x$signal), method = "radix")]
  x
}

# Every way `x` breaks the contract, as plain sentences; character(0) when it
# meets it. The builder refuses to write a feed that fails.
annual_signals_contract_problems <- function(x) {
  p <- character(0)
  if (!identical(class(x), "data.frame")) p <- c(p, "not a plain data.frame")
  if (!identical(names(x), names(ANNUAL_SIGNALS_COLS)))
    return(c(p, paste("columns are not", paste(names(ANNUAL_SIGNALS_COLS), collapse = ", "))))
  type <- vapply(x, function(v) class(v)[1], character(1))
  if (any(type != ANNUAL_SIGNALS_COLS))
    p <- c(p, paste("wrong type:", paste(names(x)[type != ANNUAL_SIGNALS_COLS], collapse = ", ")))
  for (k in c("site", "year", "signal", "unit", "effort_unit", "thin", "note"))
    if (anyNA(x[[k]])) p <- c(p, sprintf("NA in %s", k))
  if (!nrow(x)) p <- c(p, "no rows")
  if (anyDuplicated(paste(x$site, x$year, x$signal))) p <- c(p, "more than one row per site, year and signal")
  if (any(!is.finite(x$value))) p <- c(p, "value not finite")
  if (!all(is.finite(x$effort) & x$effort > 0)) p <- c(p, "effort not a positive number of stems")
  if (!all(x$signal %in% names(ANNUAL_SIGNALS_UNITS)) || !all(x$unit == ANNUAL_SIGNALS_UNITS[x$signal]))
    p <- c(p, "a signal or unit not in ANNUAL_SIGNALS_UNITS")
  if (!all(x$effort_unit == ANNUAL_SIGNALS_EFFORT_UNIT)) p <- c(p, "an effort unit other than ANNUAL_SIGNALS_EFFORT_UNIT")
  if (!all(grepl(ANNUAL_SIGNALS_CONTEXT, x$note, fixed = TRUE))) p <- c(p, "a note that does not say context only")
  if (any(x$site %in% ANNUAL_SIGNALS_NO_SERIES)) p <- c(p, "rows for a site with no yearly series")
  a <- attributes(x)
  if (!identical(a$contract, ANNUAL_SIGNALS_CONTRACT)) p <- c(p, "contract attribute missing or wrong")
  for (k in c("product", "release", "data_through", "thin_rule"))
    if (!is.character(a[[k]]) || length(a[[k]]) != 1L || is.na(a[[k]]) || !nzchar(a[[k]]))
      p <- c(p, sprintf("%s attribute missing", k))
  if (!is.character(a$signals) || is.null(names(a$signals)) ||
      !setequal(names(a$signals), unique(x$signal)) || anyNA(a$signals) || any(!nzchar(a$signals)))
    p <- c(p, "signals attribute must name one sentence per signal")
  extra <- setdiff(names(a), c("names", "row.names", "class", "contract", "product", "release",
                               "data_through", "thin_rule", "signals"))
  if (length(extra)) p <- c(p, paste("unexpected attributes:", paste(extra, collapse = ", ")))
  p
}

# ---- reading the feed back (the app) ---------------------------------------
# One site's feed rows as a table: year, value, stems, plots, thin, plot set.
annual_signals_years <- function(f) {
  if (is.null(f) || !nrow(f)) return(NULL)
  f <- f[order(f$year), , drop = FALSE]
  plots <- suppressWarnings(as.integer(sub("^(thin: )?([0-9]+) plots?\\b.*$", "\\2", f$note, perl = TRUE)))
  has_set <- grepl("plot set [0-9]+", f$note)
  set <- rep(NA_integer_, nrow(f))
  set[has_set] <- as.integer(sub("^.*plot set ([0-9]+).*$", "\\1", f$note[has_set]))
  data.frame(year = f$year, value = f$value, stems = as.integer(round(f$effort)), plots = plots,
             thin = f$thin, plot_set = set, stringsAsFactors = FALSE)
}

# The years the card counts: the non-thin years of the latest plot set.
annual_signals_card_series <- function(f) {
  y <- annual_signals_years(f)
  if (is.null(y)) return(NULL)
  y <- y[!y$thin & !is.na(y$plot_set) & is.finite(y$value), , drop = FALSE]
  if (!nrow(y)) return(NULL)
  y <- y[y$plot_set == max(y$plot_set), c("year", "value"), drop = FALSE]
  rownames(y) <- NULL
  y
}

# ---- the climate card's app-side parts --------------------------------------
# The card itself comes from the shared layer: climate_card_lines() on
# climate_driver_test(CLIM, site, "veg_dbh_increment", annual_signals_card_series(f)).
# Tree growth is not tested in this release, so the layer returns no r and no
# p, and nothing here draws a scatter. The functions below lay the lines out,
# add this app's one site line, and build the detail behind the link.

# One extra card line for a site where a dated event changes what the card can
# say (lead decision: SOAP's 2020 Creek Fire, plain wording, one line). The
# date matches the SOAP "site" row in SAMPLING_NOTES (a test checks).
VEG_CLIMATE_CARD_NOTES <- c(
  SOAP = paste("The Creek Fire burned this site in September 2020.",
               "Growth and death before and after the fire are not compared with the weather."))

.and_list <- function(x) {
  x <- as.character(x)
  if (length(x) <= 1L) return(paste(x, collapse = ""))
  paste(paste(x[-length(x)], collapse = ", "), "and", x[length(x)])
}

# NEON field seasons (the year in each visit's eventID) with any plot visit.
veg_field_seasons <- function(plots) {
  if (is.null(plots) || !nrow(plots)) return(integer())
  sort(unique(as.integer(sampling_effort_table(plots, SIZE_FOREST)$year)))
}

# The card: the layer's lines (setting, driver, caveat, and the survey note or
# pixel caveat when the layer returns one), the site line, and the link.
veg_climate_card <- function(ln, site) {
  if (is.null(ln)) return(NULL)
  site_note <- unname(VEG_CLIMATE_CARD_NOTES[toupper(site %||% "")])
  tags <- htmltools::tags
  line <- function(cls, x) if (!is.null(x) && length(x) == 1L && !is.na(x) && nzchar(x))
    tags$div(class = paste("ec-clim-line", cls), climate_nbsp(x))
  tags$div(class = "ec ec-climate rail-weak", id = "climateCard",
    tags$div(class = "ec-eyebrow", bsicons::bs_icon("cloud-sun", `aria-hidden` = "true"),
             tags$span("this site's climate driver")),
    line("ec-clim-setting", ln$setting),
    line("ec-clim-driver", ln$driver),
    line("ec-clim-caveat", ln$caveat),
    line("ec-clim-caveat", ln$note),
    line("ec-clim-caveat", ln$pixel_caveat),
    line("ec-clim-site", site_note),
    tags$div(class = "ec-clim-more",
             shiny::actionLink("climDetail", "Why this driver, and the years behind it")))
}

# The detail behind the card's link: the stated row's reason and source, why
# nothing is tested, the years behind the count, and where the weather comes
# from. No r, no p, no chart.
veg_climate_detail <- function(test, ln, f, plots, site, clim) {
  tags <- htmltools::tags
  if (is.null(test) || is.null(ln)) return(NULL)
  pri <- test$priors
  lead <- pri[pri$tier == "lead", , drop = FALSE]
  why_row <- if (nrow(lead)) lead[1, ] else if (!is.null(test$none)) as.data.frame(test$none, stringsAsFactors = FALSE) else NULL
  src <- NULL
  if (!is.null(why_row) && nzchar(why_row$source_label %||% "")) {
    word <- if (identical(why_row$basis, "published study")) "Source: " else "Related: "
    lab <- htmltools::htmlEscape(why_row$source_label)
    src <- htmltools::HTML(paste0(word, if (nzchar(why_row$source_url %||% ""))
      sprintf("<a href='%s' target='_blank' rel='noopener'>%s</a>",
              htmltools::htmlEscape(why_row$source_url, attribute = TRUE), lab) else lab, "."))
  }
  waits <- if (nrow(lead) && nzchar(lead$waiting_for[1] %||% ""))
    sprintf(" A test waits for %s.", sub("\\.$", "", lead$waiting_for[1])) else ""
  untested <- tags$p(class = "clim-note", tags$b("Not tested in this release. "),
    paste0("A tape around the trunk reads its diameter to 0.1 cm, and one year's growth is often ",
           "one or two of those steps, so a yearly number sits close to the reading noise.", waits))

  yrs <- annual_signals_years(f)
  counted <- annual_signals_card_series(f)
  seasons <- veg_field_seasons(plots)
  seasons_line <- if (length(seasons))
    sprintf(" NEON's field seasons with plot visits here: %s.", .and_list(seasons)) else ""
  years_part <- if (is.null(yrs) || !nrow(yrs)) {
    why_none <- if (toupper(site %||% "") %in% ANNUAL_SIGNALS_NO_SERIES)
      "No yearly growth series is published for this site, for the reason above."
    else "No trees here were remeasured about a year apart, so there is no yearly growth series yet."
    tags$p(class = "clim-note", tags$b("The years behind it. "), paste0(why_none, seasons_line))
  } else {
    # Which years count toward a test: shown only where the table states an
    # expectation. A site with no stated driver has no test, so no such column.
    counts <- nrow(lead) > 0L
    status <- ifelse(yrs$year %in% (counted$year %||% integer()), "yes",
                     ifelse(yrs$thin, "no, thin", "no, earlier plots"))
    htmltools::tagList(
      tags$p(class = "clim-note", tags$b("The years behind it. "),
        sprintf(paste0("Each year is the median, over plots, of each plot's median change in trunk diameter, ",
                       "for live trees of 10 cm or more measured twice about a year apart (0.75 to 1.35 years) ",
                       "at the same point, filed under the year of the later reading. A year needs %d plots ",
                       "and %d stems. NEON changed which tower plots it remeasures each year, so only the ",
                       "latest set of plots counts toward the six years a test needs."),
                VEG_GROWTH_MIN_PLOTS, VEG_GROWTH_MIN_PLANTS)),
      tags$div(class = "sampling-table-wrap",
        tags$table(class = "sampling-table clim-years",
          tags$thead(tags$tr(tags$th("Year"), tags$th("Plots"), tags$th("Stems"), tags$th("Plot set"),
                             if (counts) tags$th(class = "clim-count", "Counts toward six"))),
          tags$tbody(lapply(seq_len(nrow(yrs)), function(i) tags$tr(
            tags$td(yrs$year[i]), tags$td(yrs$plots[i]), tags$td(yrs$stems[i]),
            tags$td(if (is.na(yrs$plot_set[i])) "" else yrs$plot_set[i]),
            if (counts) tags$td(class = "clim-count", status[i])))))))
  }
  weather <- if (!is.null(clim$meta$doi))
    tags$p(class = "clim-note", tags$b("Where the weather comes from. "),
      htmltools::HTML(sprintf(paste0("The setting line uses <a href='%s' target='_blank' rel='noopener'>Daymet v4 R1</a>, ",
        "daily 1 km estimates at the site's coordinates for %d to %d."),
        htmltools::htmlEscape(clim$meta$doi, attribute = TRUE), clim$meta$years[1], clim$meta$years[2])))
  htmltools::tagList(
    tags$p(tags$b(climate_nbsp(ln$setting))),
    if (!is.null(why_row)) tags$p(tags$b("Why this driver. "), paste0(sub("\\.$", "", why_row$reason), ". "), src),
    untested,
    years_part,
    weather)
}
