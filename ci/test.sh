#!/usr/bin/env bash
# This app's own tests. check.yml runs this after the packages are installed;
# run it yourself with `bash ci/test.sh` before you push.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# A change to the site bundles or indexes must come with the reviewed science,
# provenance, Driver, release and cover records. On a pull request CI checks
# out the merge commit, so HEAD^1 is the base; on your machine the base is
# origin/main. A push to main skips this, as the old workflow did.
base=""
if [[ "${GITHUB_EVENT_NAME:-}" == "pull_request" ]]; then
  base=$(git rev-parse HEAD^1)
elif [[ -z "${GITHUB_ACTIONS:-}" ]] && git rev-parse -q --verify origin/main >/dev/null; then
  base=$(git merge-base origin/main HEAD)
fi
if [[ -n "$base" ]] && ! git diff --quiet "$base" HEAD -- \
    data/sites data/source data/site_index.rds data/search_index.rds data-sample/demo.rds; then
  missing=()
  for path in docs/VEGETATION-SOURCE-RECEIPT.md docs/SCIENCE-CONTRACT.md \
      docs/DATA-TAKEAWAYS.md docs/EXPERT-REVIEW.md docs/DRIVER-KNOWLEDGE-PACKAGE.md \
      docs/SUITE-LEARNING-HANDOFF.md docs/BUILD-TEST-HANDOFF.md docs/index.html \
      docs/social-card.html docs/og-image.png docs/IMAGE-PROVENANCE.md; do
    if [[ ! -e "$path" ]] || git diff --quiet "$base" HEAD -- "$path"; then
      missing+=("$path")
    fi
  done
  if [[ ${#missing[@]} -ne 0 ]]; then
    echo "The source bundles changed, so these reviewed records must change too:" >&2
    printf '  %s\n' "${missing[@]}" >&2
    exit 1
  fi
fi

# The candidate inspector is pinned: a refresh reviewer runs this exact file.
python3 -B scripts/validation/inspect_vegetation_candidate.py --help >/dev/null
echo "be307798c4bfc813f4866b05f2d10d944d44e48112cb62210bccc8f11a08fe5b  scripts/validation/inspect_vegetation_candidate.py" \
  | sha256sum -c --quiet -

# The cover page and the browser and server message contracts.
node scripts/check_cover.mjs
node scripts/check_browser_contracts.mjs
# A tab chosen the moment a place is ready stays chosen: the ready messages go
# out after the flush that switches to Overview. The browser version of this
# check is scripts/check_tab_after_load.mjs, run against a started app.
Rscript --vanilla scripts/test_ready_signal.R

# The build scripts stay portable, and the 42 site bundles are the family the
# source receipt records.
Rscript --vanilla scripts/test_build_script_portability.R
bash scripts/check_source_family.sh

# The numbers: bundle contract and helper maths.
Rscript --vanilla scripts/validation/test_bundle_contract.R
Rscript --vanilla scripts/test_helpers.R

# The committed search index must hold what the committed bundles produce.
# Compared as R objects, not as file bytes.
fresh=$(mktemp -d)
trap 'rm -rf "$fresh"' EXIT
VST_SEARCH_INDEX_OUT="$fresh/search_index.rds" Rscript --vanilla scripts/build_search_index.R
Rscript --vanilla -e "a <- readRDS('data/search_index.rds'); b <- readRDS('$fresh/search_index.rds'); if (!identical(a, b)) { print(all.equal(a, b)); stop('data/search_index.rds differs from a rebuild; run scripts/build_search_index.R and commit it') }; cat('search index matches a rebuild\n')"

# The Atlas feed (data/annual_signals.rds, yearly tree growth, context only)
# must be what the committed bundles give, and the climate card and its
# detail must keep to their rules: no r, no p, no chart for tree growth.
Rscript --vanilla scripts/build_annual_signals.R "$fresh/annual_signals.rds"
Rscript --vanilla scripts/check_annual_signals.R "$fresh/annual_signals.rds"
Rscript --vanilla scripts/test_annual_signals.R

# Every site bundle has the schema, provenance and denominators the app
# expects, and the app's own helpers rebuild every summary from the rows.
Rscript --vanilla scripts/verify_bundle.R
Rscript --vanilla scripts/verify_derived_parity.R
Rscript --vanilla scripts/validation/test_runtime_bundle_gate.R

# The committed manifest is the lean runtime closure: R 4.5.2, locale C, the
# required runtime packages present, neonUtilities, arrow and rsconnect absent,
# the geospatial and plotly source pins with their exact URLs and no build
# clock, and every other package from the dated snapshot.
Rscript --vanilla scripts/verify_manifest.R

# The shared climate layer, version 2026-12-3 (R/climate.R, data/climate.rds,
# data/driver_priors.csv, copied byte for byte): its own tests, then the check
# that a missing or mismatched file, or a publish list without them, fails here
# instead of hiding the climate card.
Rscript --vanilla scripts/test_climate.R
Rscript --vanilla -e 'source("R/climate.R"); climate_ci_check("data", "terrestrial", "veg_dbh_increment")'
