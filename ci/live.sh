#!/usr/bin/env bash
# After a push to the watched branch, wait until Connect serves this commit.
# This app prints no build identity of its own, so ci/live-assets.mjs compares
# every www/ file Connect serves with the checksum in manifest.json and checks
# the page title. A commit that changes nothing under www/ passes as soon as
# the app answers.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
sleep "${LIVE_FIRST_WAIT:-45}"
node ci/live-assets.mjs
