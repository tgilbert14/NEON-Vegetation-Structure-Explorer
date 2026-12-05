#!/usr/bin/env bash
# After a push to the watched branch, wait until Connect serves this commit.
# The first page carries <meta name="neon-app-revision"> with the md5 of
# manifest.json (REVISION_META in ci/app.conf). ci/live-assets.mjs waits until
# that value is this commit's, then compares every www/ file Connect serves
# with the checksum in manifest.json and checks the page title.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
sleep "${LIVE_FIRST_WAIT:-45}"
node ci/live-assets.mjs
