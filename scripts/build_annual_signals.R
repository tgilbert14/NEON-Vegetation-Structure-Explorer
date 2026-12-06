#!/usr/bin/env Rscript
# ===========================================================================
# build_annual_signals.R: the yearly tree-growth series the NEON Cross-Product
# Response Atlas reads (data/annual_signals.rds, contract
# neon-annual-signals-v1), context only.
#
# Reads every COMMITTED site bundle (data/sites/<SITE>.rds) and the site
# index, no live NEON fetch, and writes one long table: one row per site and
# year, signal veg_dbh_increment, with columns
#   site, year, signal, value, unit, effort, effort_unit, thin, note
# built by annual_signals_site() in R/annual_signals.R with the app's own
# growth rules (.growth_events() in R/veg_helpers.R). The rules, the thin
# floor, the plot sets and the sites with no rows are described there.
#
# The attributes are contract, product, release, data_through (all from the
# site index), thin_rule and signals. The file carries no build date, so the
# same bundles give the same content; the script refuses to write a feed that
# breaks the contract, and scripts/check_annual_signals.R compares the
# committed file with a rebuild (ci/test.sh).
#
#   Rscript --vanilla scripts/build_annual_signals.R            # data/annual_signals.rds
#   Rscript --vanilla scripts/build_annual_signals.R <out.rds>  # anywhere else
# VST_SITE_DIR and VST_SITE_INDEX point it at another bundle family, and
# VST_ANNUAL_SIGNALS_OUT names the output when no argument is given
# (scripts/refresh_data.R sources this script with all three set).
# ===========================================================================

suppressWarnings(suppressMessages(library(dplyr)))
source("scripts/vegetation_inventory.R")
for (f in c("R/size_plausibility.R", "R/neon_issue_log.R", "R/sampling_notes.R",
            "R/veg_helpers.R", "R/annual_signals.R")) source(f)

SITE_DIR <- Sys.getenv("VST_SITE_DIR", unset = "data/sites")
SITE_INDEX_PATH <- Sys.getenv("VST_SITE_INDEX", unset = "data/site_index.rds")
args <- commandArgs(trailingOnly = TRUE)
OUT <- if (length(args) && nzchar(args[1])) args[1] else
  Sys.getenv("VST_ANNUAL_SIGNALS_OUT", unset = "data/annual_signals.rds")

sites <- vst_assert_site_inventory(SITE_DIR)
site_index <- readRDS(SITE_INDEX_PATH)
cat(sprintf("Building the annual signals feed from %d bundled sites...\n", length(sites)))

rows <- lapply(sites, function(site) {
  bundle <- readRDS(file.path(SITE_DIR, paste0(site, ".rds")))
  annual_signals_site(bundle, site)
})
sig <- do.call(rbind, c(list(annual_signals_empty()), rows))
sig <- sig[order(sig$site, sig$year, sig$signal, method = "radix"), names(ANNUAL_SIGNALS_COLS), drop = FALSE]
rownames(sig) <- NULL
sig$value <- round(sig$value, ANNUAL_SIGNALS_DIGITS)
sig$effort <- round(sig$effort, ANNUAL_SIGNALS_DIGITS)
sig <- annual_signals_attrs(sig, site_index)
bad <- annual_signals_contract_problems(sig)
if (length(bad))
  stop("the Atlas feed breaks contract ", ANNUAL_SIGNALS_CONTRACT, ": ", paste(bad, collapse = "; "), call. = FALSE)
saveRDS(sig, OUT, compress = "xz")

cat(sprintf("Wrote %s: %d rows, %d sites, years %d to %d, %d thin site-years; no rows at %s.\n",
            OUT, nrow(sig), length(unique(sig$site)), min(sig$year), max(sig$year), sum(sig$thin),
            paste(setdiff(sites, sig$site), collapse = ", ")))
