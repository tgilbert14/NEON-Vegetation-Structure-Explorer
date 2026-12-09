#!/usr/bin/env node

import { existsSync, readFileSync } from "node:fs";

const files = ["www/app.js", "www/pincards.js", "www/dialog-focus.js"];
// Match both handler shapes so an arrow-function callback can't slip the arity
// check: `function (payload)`, `(payload) =>`, or a bare `payload =>`. Group 1 is
// the handler name; the payload list is group 2/3/4 depending on the form.
const pattern = /Shiny\.addCustomMessageHandler\(\s*["']([^"']+)["']\s*,\s*(?:function\s*\(([^)]*)\)|\(([^)]*)\)\s*=>|([A-Za-z_$][\w$]*)\s*=>)/g;
const handlers = [];
const invalid = [];
for (const file of files) {
  const source = readFileSync(file, "utf8");
  for (const match of source.matchAll(pattern)) {
    const rawParams = match[4] !== undefined ? match[4] : (match[2] ?? match[3] ?? "");
    const parameters = rawParams.split(",").map((value) => value.trim()).filter(Boolean);
    handlers.push(match[1]);
    if (parameters.length !== 1) invalid.push(`${file}: ${match[1]} (${parameters.length} parameters)`);
  }
}
if (!handlers.length) throw new Error("no Shiny custom message handlers found");
if (new Set(handlers).size !== handlers.length) {
  throw new Error(`duplicate Shiny custom message handler: ${handlers.join(", ")}`);
}
if (invalid.length) {
  throw new Error(`every Shiny custom message handler must accept one payload argument:\n${invalid.join("\n")}`);
}

const ui = readFileSync("ui.R", "utf8");
const app = readFileSync("www/app.js", "utf8");
const server = readFileSync("server.R", "utf8");
const mapPicker = readFileSync("R/map_picker.R", "utf8");
const styles = readFileSync("www/styles.css", "utf8");
const vegStyles = readFileSync("www/veg.css", "utf8");
const requireText = (source, needle, message) => {
  if (!source.includes(needle)) throw new Error(message);
};

// The place picker is server-backed: clearing the visible selection is not
// enough after a site visit because Selectize also needs its remote choice data
// object re-registered. Keep one implementation and require both session start
// and the return-to-places path to call it.
const sitePickerUpdates = server.match(/updateSelectizeInput\(\s*session\s*,\s*["']site["']/g) || [];
if (sitePickerUpdates.length !== 1) {
  throw new Error("the server-backed site picker must be updated only through refresh_site_picker");
}
for (const token of [
  "site_picker_choices <- function()",
  "refresh_site_picker <- function(selected = \"\")",
  "choices = site_picker_choices()",
  "refresh_site_picker(selected = site)",
]) {
  requireText(server, token, `server-backed site picker refresh contract is missing ${token}`);
}
if (!/observeEvent\(\s*TRUE\s*,\s*\{\s*refresh_site_picker\(selected = boot_site\)/s.test(server)) {
  throw new Error("session initialization must register the searchable site choices with the SRER default");
}
const globalR = readFileSync("global.R", "utf8");
requireText(globalR, 'DEFAULT_SITE <- "SRER"', "the suite default site must be SRER");
requireText(server, "boot_site <- if (DEFAULT_SITE %in% BUNDLED) DEFAULT_SITE else \"\"",
  "the boot picker must preselect DEFAULT_SITE only when it is bundled");

// Shell contract (suite audit 2026-10-18): page_fillable() takes title= and
// lang=; window_title= and fillable= are not arguments and rendered as junk
// <body> attributes with no <title>.
requireText(ui, 'title = "NEON Vegetation Structure Explorer", lang = "en"',
  "ui.R must give page_fillable() a real title and lang");
for (const forbidden of ["window_title =", "fillable = FALSE"]) {
  if (ui.includes(forbidden)) throw new Error(`ui.R passes non-argument ${forbidden} to page_fillable()`);
}
// A popup that must stay in view fights autoPan on small screens and can
// trap the map in a pan loop; the suite rule is keepInView = FALSE.
requireText(mapPicker, "keepInView = FALSE", "map popups must use keepInView = FALSE");
if (mapPicker.includes("keepInView = TRUE")) throw new Error("map_picker.R still sets keepInView = TRUE");
// QC flags must be operable from the keyboard: native buttons for the site
// flags, and one delegated Enter/Space forwarder for role="button" triggers.
requireText(server, 'tags$button(class = paste0("qc-flag qc-flag-", f$level), type = "button"',
  "site QC flags must render as native type=button elements");
requireText(app, 'if (e.key !== "Enter" && e.key !== " ") return;',
  "role=button triggers need the delegated Enter/Space handler");
requireText(app, "closest('[role=\"button\"]')", "the Enter/Space handler must delegate from role=button");
// In-app suite registry: every sibling, with the Cross-Product Response Atlas as the hub.
for (const token of [".SIBLINGS <- list(", '"Cross-Product Response Atlas"', "NEON-Plant-Diversity", "NEON-My-Little-Inverts"]) {
  requireText(globalR, token, `in-app suite registry is missing ${token}`);
}
requireText(server, 'div(class = "sib-grid", lapply(.SIBLINGS', "About must render the suite registry");
requireText(vegStyles, ".sib-grid", "the suite registry needs layout styling");
const resetStart = server.indexOf("reset_to_places <- function(");
const resetEnd = server.indexOf("observeEvent(input$changeSite", resetStart);
const resetBlock = resetStart >= 0 && resetEnd > resetStart
  ? server.slice(resetStart, resetEnd)
  : "";
if (!resetBlock.includes("refresh_site_picker()")) {
  throw new Error("returning to Places must clear and re-register the searchable site choices");
}
for (const forbidden of [
  /fonts\.googleapis\.com/i, /fonts\.gstatic\.com/i, /cdnjs\.cloudflare\.com/i,
  /unpkg\.com/i, /cdn\.jsdelivr\.net/i,
]) {
  if (forbidden.test(ui)) throw new Error(`ui.R contains a cold-start/browser CDN dependency: ${forbidden}`);
}
for (const local of [
  "vendor/sweetalert2/sweetalert2.min.css", "vendor/sweetalert2/sweetalert2.all.min.js",
  "vendor/html-to-image/html-to-image.js", "vendor/driver/driver.css",
  "vendor/driver/driver.js.iife.js",
]) {
  if (!ui.includes(local)) throw new Error(`ui.R does not load vendored dependency ${local}`);
}
if (!/id\s*=\s*["']loadOverlay["']/.test(ui) ||
    !/role\s*=\s*["']dialog["']/.test(ui) ||
    !/aria-modal/.test(ui) || !/aria-live/.test(ui)) {
  throw new Error("loading overlay must expose dialog, modal, and live-region semantics");
}
// The overlay lifts on the server's loadDone. Since the hero count-up stopped
// lifting it (2026-12-05), a load path that never sends loadDone would hold the
// page until a reload, so smtLoadStart() carries one safety net (lead decision,
// 2026-12-06; it replaces the 2026-07-19 rule that no timer may lift the
// overlay): a note at 90 s, then smtLoadDone 5 s later. Each step is stored in
// smtSafetyTimer, which smtLoadDone() and the next smtLoadStart() clear first,
// so an earlier load's lift cannot close a later load's overlay. No other timer
// may lift it.
const appCode = app.replace(/(^|[^:"'\\])\/\/.*$/gm, "$1");   // line comments out
const balanced = (source, from, open, close) => {
  let depth = 0;
  for (let i = source.indexOf(open, from); i >= 0 && i < source.length; i++) {
    if (source[i] === open) depth++;
    else if (source[i] === close && --depth === 0) return i;
  }
  return -1;
};
const functionBody = (source, name) => {
  const start = source.indexOf(`function ${name}(`);
  const open = start >= 0 ? source.indexOf("{", start) : -1;
  const end = open >= 0 ? balanced(source, open, "{", "}") : -1;
  return end > open ? source.slice(open + 1, end) : "";
};
const loadStart = functionBody(appCode, "smtLoadStart");
const loadDone = functionBody(appCode, "smtLoadDone");
const lateNoteMs = Number((appCode.match(/var SMT_LATE_NOTE_MS = (\d+);/) || [])[1]);
const liftAfterMs = Number((appCode.match(/var SMT_LIFT_AFTER_NOTE_MS = (\d+);/) || [])[1]);
if (lateNoteMs !== 90000 || liftAfterMs !== 5000) {
  throw new Error(`the loading overlay's safety net must note at 90 s and lift 5 s later (found ${lateNoteMs} ms and ${liftAfterMs} ms)`);
}
// every smtLoadDone named anywhere inside a setTimeout(...) call, nested or not
const timerSpans = [...appCode.matchAll(/\bsetTimeout\s*\(/g)]
  .map((m) => [m.index, balanced(appCode, m.index, "(", ")")]);
const timedLifts = [...appCode.matchAll(/\bsmtLoadDone\b/g)]
  .filter((m) => timerSpans.some(([a, b]) => m.index > a && m.index < b));
if (timedLifts.length !== 1 || !loadStart.includes("smtSafetyTimer = setTimeout(smtLoadDone, SMT_LIFT_AFTER_NOTE_MS)")) {
  throw new Error(`the only timer that lifts the loading overlay must be the safety net in smtLoadStart(), stored in smtSafetyTimer (found ${timedLifts.length})`);
}
if (/\bsetTimeout\s*\(/.test(loadStart.replace(/smtSafetyTimer = setTimeout\(/g, ""))) {
  throw new Error("every timer smtLoadStart() sets must be stored in smtSafetyTimer, so a loadDone or the next load clears it");
}
if (!/^\s*clearTimeout\(smtSafetyTimer\);/.test(loadDone) ||
    loadStart.indexOf("clearTimeout(smtSafetyTimer)") < 0 ||
    loadStart.indexOf("clearTimeout(smtSafetyTimer)") > loadStart.indexOf("smtSafetyTimer = setTimeout(")) {
  throw new Error("smtLoadDone() and smtLoadStart() must clear smtSafetyTimer before anything else touches it");
}
// After a ?site= link the picker map was never shown, and leaflet holds the
// render it received while hidden until the widget's own resize() runs, so
// "change site" showed zoom buttons with no tiles or dots (2026-12-05). The
// kickMaps handler resizes the picker widget once it has a width.
const kickStart = app.indexOf('addCustomMessageHandler("kickMaps"');
const kickBlock = kickStart >= 0 ? app.slice(kickStart, app.indexOf("});", kickStart) + 3) : "";
for (const token of ['HTMLWidgets.find("#picker-map")', "el.clientWidth > 0", "w.resize(el.clientWidth, el.clientHeight)"]) {
  requireText(kickBlock, token, `the kickMaps handler must resize the picker map widget: missing ${token}`);
}
// The About dialog's site code sits in the pine title bar: it takes the bar's
// own colour (muted grey measured 1.1:1 in light and 1.3:1 in dark).
if (!/\.si-code\s*\{[^}]*color:\s*inherit/.test(styles)) {
  throw new Error("the About dialog's site code must take the title bar's text colour (color: inherit)");
}
for (const token of [
  "smtSetLoadBoundary(true)", "smtSetLoadBoundary(false)",
  "if (smtInertState.length) return",
  "if (!wasOpen && !smtInertState.length) return",
  'e.key !== "Tab"', "smtCanReceiveFocus(smtLastFocus)",
  "node !== document.body", "function smtDismissModalForLoad()",
]) {
  requireText(app, token, `loading modal focus boundary is missing ${token}`);
}
if (!/querySelectorAll\("\.app-skip-link, \.top-bar, #appMain, \.modal, \.modal-backdrop"\)/.test(app) ||
    !/setAttribute\("inert",\s*""\)/.test(app)) {
  throw new Error("loading dialog must make every background application region inert");
}
if (!/animate:\s*!reduceMotion/.test(app) ||
    !/prefers-reduced-motion:\s*reduce/.test(app) ||
    !/@media\s*\(prefers-reduced-motion:\s*reduce\)[\s\S]*?\.driver-fade \.driver-overlay,[\s\S]*?animation:\s*none\s*!important/.test(styles)) {
  throw new Error("guided-tour motion must be disabled when reduced motion is requested");
}
if (/lpa-trust|real tagged plants|public measurements/i.test(ui)) {
  throw new Error("in-app Living Poster must not carry an above-fold metric/trust strip");
}
if (!/class\s*=\s*["']lpa-skip["'][^\n]*Pick a place/.test(ui)) {
  throw new Error("in-app Living Poster must retain its single Pick a place CTA");
}
if (/Editorial illustration\u2014not a field photograph or data record\./i.test(ui) ||
    /\.lpa-art\s+figcaption\b/.test(vegStyles)) {
  throw new Error("in-app Living Poster retains the redundant illustration badge or its dead CSS");
}
for (const asset of [
  "assets/vegetation-living-poster-840.webp",
  "assets/vegetation-living-poster.webp",
  "assets/vegetation-living-poster.png",
]) {
  if (!ui.includes(asset)) throw new Error(`in-app Living Poster is missing responsive art asset ${asset}`);
  // The Pages (docs/) and in-app (www/) copies must ship byte-identical art so
  // both entrances keep the same crop, art authority, and promise: IMAGE-PROVENANCE
  // pins them to one hash, so assert the bytes here rather than trust two copies.
  const wwwPath = `www/${asset}`;
  const docsPath = `docs/${asset}`;
  if (!existsSync(wwwPath)) throw new Error(`in-app Living Poster art file is missing on disk: ${wwwPath}`);
  if (!existsSync(docsPath)) throw new Error(`Pages Living Poster twin is missing on disk: ${docsPath}`);
  if (!readFileSync(wwwPath).equals(readFileSync(docsPath))) {
    throw new Error(`${wwwPath} and ${docsPath} are not byte-identical`);
  }
}

// Evidence and non-scientist pathways are release contracts, not optional copy.
for (const field of [
  "n_measurement_only_contexts",
  "n_measurement_records_without_opportunity_source",
  "measurement_records_all_growth_forms",
  "absence_inferred = FALSE",
]) {
  requireText(server, field, `site-wide source-gap evidence is missing ${field}`);
}
requireText(server, 'output$sourceGapCsv', "source-gap notice lacks its exact CSV evidence path");
requireText(server, 'output$plotSummaryCsv', "active-channel plot summary lacks a standalone CSV evidence path");
requireText(ui, 'downloadButton("plotSummaryCsv"', "standalone plot-summary CSV is missing from the Place tools");
requireText(server, "plots_export(rv$snap, rv$plots, SP(), rv$meta)", "plot export frame must use the active physical channel");
if ((server.match(/active_plots_export\(\)/g) || []).length !== 2) {
  throw new Error("standalone and ZIP plot CSVs must consume the same active_plots_export frame");
}
requireText(server, "every recorded plant form", "source-gap notice must state its all-growth-form scope");
requireText(server, "never read as zero or plant absence", "source-gap notice must reject zero/absence inference");
if (/sidebar picker/i.test(server)) throw new Error("visible plant-picker guidance still refers to the removed sidebar");

for (const className of ["help-steps", "help-step-number", "help-methods"]) {
  requireText(server, className, `plain-language Help path is missing ${className}`);
}
requireText(server, "basal_unaligned", "multi-stem basal career evidence guard is missing");
requireText(server, "Measured · stems not aligned for change", "multi-stem evidence label is not plain-language or internally consistent");
requireText(server, "measurement_unaligned", "changed measurement points must guard the career trajectory and evidence state");
requireText(server, "Measured · measurement point changed", "measurement-point withholding needs a plain-language evidence label");
const baBarRenderStart = server.indexOf('output$baBar <- renderPlotly({');
const baBarRevealStart = server.indexOf('baBar_members <- reactiveVal(NULL)', baBarRenderStart);
const baBarExportStart = server.indexOf('output$baBarMembersCsv <- downloadHandler(', baBarRevealStart);
const baBarRenderBlock = baBarRenderStart >= 0 && baBarRevealStart > baBarRenderStart
  ? server.slice(baBarRenderStart, baBarRevealStart)
  : "";
const baBarRevealBlock = baBarRevealStart >= 0 && baBarExportStart > baBarRevealStart
  ? server.slice(baBarRevealStart, baBarExportStart)
  : "";
if (!/source\s*=\s*"baBar"[\s\S]*?plotly::event_register\("plotly_click"\)/.test(baBarRenderBlock)) {
  throw new Error("every interactive baBar plot must explicitly register its Plotly click event");
}
if (!/observeEvent\(\s*session\$rootScope\(\)\$input\[\["plotly_click-baBar"\]\],\s*\{[\s\S]*?plotly::event_data\("plotly_click",\s*source\s*=\s*"baBar",\s*priority\s*=\s*"event"\)/.test(baBarRevealBlock)) {
  throw new Error("baBar event_data must wait for an emitted raw click input after Plotly registers its source");
}
if (/baBar_click\s*<-\s*reactive/.test(baBarRevealBlock)) {
  throw new Error("baBar must not read event_data merely because site state became available");
}
if (/observeEvent\(event_data\("plotly_click",\s*source\s*=\s*"baBar"\)/.test(server)) {
  throw new Error("baBar must not request a hidden Plotly source during the landing-page flush");
}

// 320px layout and export-source card must shrink without changing its 340px cap.
if (!/\.trade-card\s*\{[^}]*width:\s*min\(340px,\s*100%\)[^}]*max-width:\s*340px/s.test(styles)) {
  throw new Error("Plant Career card must shrink to its container while preserving the 340px export cap");
}
if (!/\.thresh-slider\s*\{[^}]*min-width:\s*0[^}]*max-width:\s*100%/s.test(styles)) {
  throw new Error("threshold controls must be allowed to shrink at 320px");
}
if (!/\[data-bs-theme="dark"\]\s+\.evidence-chip\.comparable/.test(styles) ||
    !/\[data-bs-theme="dark"\]\s+\.evidence-chip\.held/.test(styles)) {
  throw new Error("dark mode needs explicit readable evidence-chip colors");
}
if (!/\[data-bs-theme="dark"\]\s+\.help-step-number\s*\{[^}]*color:\s*#0e1d15/s.test(vegStyles) ||
    !/\[data-bs-theme="dark"\]\s+\.smt-snap-btn/.test(styles) ||
    !/\[data-bs-theme="dark"\]\s+\.driver-popover\.driverjs-theme\s+button/.test(styles)) {
  throw new Error("dark-mode canopy controls must use readable dark ink");
}
for (const selector of [".home-btn", ".popover .popover-header", ".modal-header"]) {
  const escaped = selector.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  if (!new RegExp(`\\[data-bs-theme="dark"\\][\\s\\S]{0,900}${escaped}[\\s\\S]{0,240}color:\\s*#0e1d15`).test(styles)) {
    throw new Error(`${selector} must use dark ink on the bright dark-mode canopy surface`);
  }
}
if (!/\[data-bs-theme="dark"\]\s+\.dataTables_wrapper\s+\.dataTables_filter\s+input\s*\{[^}]*background:\s*#0d2016/s.test(styles) ||
    !/\[data-bs-theme="dark"\]\s+table\.dataTable\s+tbody\s+tr:hover[^\{]*\{[^}]*background:\s*#16412a/s.test(styles)) {
  throw new Error("dark-mode DataTables controls and row states need dark readable surfaces");
}
if (!/--pine:\s*#256f41/.test(styles) || !/--green:\s*#256f41/.test(styles)) {
  throw new Error("normal green text must use the AA-safe canopy token");
}
for (const selector of [".tc-save-btn", ".smt-pin .smt-open", ".smt-pin-key-btn", ".smt-snap-btn"]) {
  const escaped = selector.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  if (!new RegExp(`${escaped}[^}]*min-height:\\s*44px`, "s").test(styles)) {
    throw new Error(`${selector} must expose a 44px touch target`);
  }
}
const pinCards = readFileSync("www/pincards.js", "utf8");
for (const token of [
  "window.smtPinViewed", 'item.name === "★ viewing"',
  "pin.tabIndex = 0", 'document.createElement("button")', 'grip.type = "button"',
  'grip.setAttribute("role", "slider")', 'grip.setAttribute("aria-valuenow"',
  '"Pinned plant card for " + plantIdentity', "pin.__returnFocus", "pin.focus()",
  'grip.addEventListener("keydown"', 'pin.setAttribute("role", "group")',
  'pin.addEventListener("keydown"', "applyPinScale(pin",
]) {
  requireText(pinCards, token, `keyboard pin creation/move/resize contract is missing ${token}`);
}
requireText(ui, 'onclick = "smtPinViewed(\'labScatter\')"',
  "Size Lab needs a keyboard-operable Pin viewed plant control");
requireText(ui, 'selectizeInput("labTreeSel"', "Size Lab needs its own keyboard plant selector");
requireText(server, "size_lab_rows(one, rv$spec)", "Size Lab selector must use the chart's exact eligible plants");
requireText(server, "size_lab_rows(one, sp)", "Size Lab chart must share the selector eligibility helper");
requireText(server, 'observeEvent(input$labTreeSel', "Size Lab plant selection must not navigate away");
requireText(server, "smtDismissModalForLoad();smtLoadStart", "modal-footer loading must deactivate its focus trap first");
if (!/\.smt-pin-picker\s*\{[^}]*min-width:\s*0[^}]*max-width:\s*420px/s.test(styles) ||
    !/@media\s*\(max-width:\s*400px\)[\s\S]*?\.smt-pin-picker\s*\{[^}]*width:\s*100%/s.test(styles)) {
  throw new Error("Size Lab keyboard picker must shrink and stack at compact widths");
}
if (!/\.dropdown-menu\s+\.dropdown-item\s*\{[^}]*min-height:\s*44px/s.test(vegStyles) ||
    !/\.pg-actions\s+a\s*\{[^}]*min-height:\s*44px/s.test(vegStyles)) {
  throw new Error("gateway and overflow navigation targets must be at least 44px tall");
}
for (const contract of [
  [/\.channel-picker\s+\.radio-inline\s*\{[^}]*min-height:\s*44px/s, "measurement-channel choices"],
  [/\.leader-cats[\s\S]*min-height:\s*44px/, "Champion choices"],
  [/\.search-mode\s+\.radio-inline[^\{]*\{[^}]*min-height:\s*44px/s, "search-mode choices"],
  [/\.picker-mode\s+label\.radio-inline[^\{]*\{[^}]*min-height:\s*44px/s, "site/species choices"],
]) {
  if (!contract[0].test(`${styles}\n${vegStyles}`)) throw new Error(`${contract[1]} must expose 44px touch targets`);
}
if (/\.leader-cats\s+input\[type=radio\]\s*\{[^}]*display:\s*none/s.test(styles) ||
    !/\.leader-cats[\s\S]*focus-visible/.test(`${styles}\n${vegStyles}`)) {
  throw new Error("Champion radios must remain keyboard-focusable with a visible focus state");
}
for (const token of ["cloneNode(true)", "smt-export-card", "fixedWidth: 340"]) {
  requireText(pinCards, token,
    `Tree Card export lacks stable 340px source contract: ${token}`);
}
for (const token of ["function clampPin", "boxRect.width - pinRect.width - 4", "fitScale", "clampPin(pin, pin.offsetLeft, pin.offsetTop)"]) {
  requireText(readFileSync("www/pincards.js", "utf8"), token,
    `pinned cards must remain fully reachable after drag, resize, and viewport changes: ${token}`);
}

requireText(mapPicker, "hit_radius <- pmax(22, visible_radius)", "map markers need an invisible 44px-minimum hit target");
requireText(mapPicker, "pathOptions(interactive = FALSE)", "visible map rings must not steal the enlarged hit target");
for (const token of ["markerClusterOptions", "maxClusterRadius = 44", "spiderfyOnMaxZoom = TRUE", "STEI/TREE"]) {
  requireText(mapPicker, token, `dense national map targets lack disambiguation contract: ${token}`);
}
requireText(mapPicker, "addControl", "map measurement channels need a custom visible key");
requireText(mapPicker, "veg-channel-legend-ring", "map key must render ring patterns, not solid color swatches");
for (const label of ["Tree DBH · solid ring", "Shrub & sapling basal · dashed ring", "Held / unknown · dotted ring"]) {
  requireText(server, label, `map key is missing ${label}`);
}
requireText(vegStyles, ".veg-channel-legend", "map key needs light/dark readable styling");

console.log(`Browser contracts OK: ${handlers.length} one-payload handlers, local dependencies, accessible loading state, responsive controls, evidence paths, and map targets.`);
