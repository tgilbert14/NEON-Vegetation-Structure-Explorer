#!/usr/bin/env Rscript
# The Atlas feed, data/annual_signals.rds (contract neon-annual-signals-v1),
# must be what the committed bundles give. ci/test.sh rebuilds it into a
# temporary file with scripts/build_annual_signals.R and passes the path here.
# This checks the committed file against the contract, then compares the two
# by content: identical() on the dimensions, the column names, every column
# other than value and effort, and all the attributes; value and effort may
# differ by at most 1e-6 (R sums in long double on x86_64 Linux and in double
# on arm64 macOS, so a Mac build and the CI rebuild can differ in the last
# digits).
#   Rscript --vanilla scripts/check_annual_signals.R <rebuilt.rds>
suppressWarnings(suppressMessages(library(dplyr)))
for (f in c("R/size_plausibility.R", "R/neon_issue_log.R", "R/sampling_notes.R",
            "R/veg_helpers.R", "R/annual_signals.R")) source(f)

FIX <- "Fix: run Rscript --vanilla scripts/build_annual_signals.R and commit data/annual_signals.rds."
fail <- function(msg) {
  cat(sprintf("::error title=Atlas feed::%s %s\n", msg, FIX))
  quit(save = "no", status = 1L)
}

args <- commandArgs(trailingOnly = TRUE)
if (!length(args) || !file.exists(args[1])) fail("no rebuilt feed was passed in.")
if (!file.exists("data/annual_signals.rds")) fail("data/annual_signals.rds is missing.")
committed <- readRDS("data/annual_signals.rds")
rebuilt <- readRDS(args[1])

bad <- annual_signals_contract_problems(committed)
if (length(bad))
  fail(sprintf("data/annual_signals.rds breaks contract %s: %s.", ANNUAL_SIGNALS_CONTRACT,
               paste(bad, collapse = "; ")))

TOL <- 1e-6
by_name <- function(a) a[sort(names(a), method = "radix")]
diffs <- character(0)
if (!identical(dim(committed), dim(rebuilt)))
  diffs <- c(diffs, sprintf("dimensions %s vs %s", paste(dim(committed), collapse = "x"),
                            paste(dim(rebuilt), collapse = "x")))
if (!identical(names(committed), names(rebuilt))) diffs <- c(diffs, "column names")
if (!length(diffs)) {
  for (k in setdiff(names(committed), c("value", "effort")))
    if (!identical(committed[[k]], rebuilt[[k]])) diffs <- c(diffs, sprintf("column %s", k))
  for (k in c("value", "effort")) {
    if (!is.numeric(committed[[k]]) || !is.numeric(rebuilt[[k]]) || anyNA(committed[[k]]) || anyNA(rebuilt[[k]])) {
      diffs <- c(diffs, sprintf("%s is not a complete numeric column", k))
    } else {
      m <- if (length(committed[[k]])) max(abs(committed[[k]] - rebuilt[[k]])) else 0
      if (m > TOL) diffs <- c(diffs, sprintf("%s differs by up to %.3g (allowed %g)", k, m, TOL))
    }
  }
}
if (!identical(by_name(attributes(committed)), by_name(attributes(rebuilt))))
  diffs <- c(diffs, "attributes")
if (length(diffs))
  fail(sprintf("data/annual_signals.rds is not what the committed bundles give (%s).",
               paste(diffs, collapse = "; ")))
cat(sprintf("Atlas feed ok: data/annual_signals.rds meets %s and matches a rebuild (%d rows, %d sites, %s, data through %s)\n",
            ANNUAL_SIGNALS_CONTRACT, nrow(committed), length(unique(committed$site)),
            attr(committed, "release"), attr(committed, "data_through")))
