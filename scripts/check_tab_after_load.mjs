#!/usr/bin/env node
// Browser check: a tab chosen the moment the app says a place is ready must
// stay chosen, and "change site" after a ?site= link must show a drawn picker.
//
// A load ends with nav_select("tabs", "overview"), which reaches the browser
// with the rest of that flush; if the app says ready (loadDone, which lifts the
// loading overlay and moves focus) before that flush lands, the queued switch
// undoes the click. The app's ready routine is smtLoadDone() in www/app.js: the
// check wraps it and clicks another tab in a microtask right after it runs,
// before any later server message can be handled, then waits two seconds and
// requires the tabs input and the open tab pane to still name the clicked tab.
//
// Two ways in:
//   cold    for each site, a fresh page opens ?site=<SITE> and clicks Change.
//   change  one page opens the first site from a ?site= link, presses "change
//           site" and requires the picker map to have layers and tiles (a
//           render that reached the hidden map used to stay held back: zoom
//           buttons only). It then presses the next site's Explore button (the
//           popup is opened through Leaflet, zooming into a cluster when the
//           marker sits in one; the button is the real one) and clicks Change
//           at ready. Once per remaining site.
//
// And one safety net: a load that never says ready must not hold the page. The
// app has no test hook for its timers, so a fresh page runs on Playwright's
// clock, calls smtLoadStart() directly with no load behind it, and moves the
// clock: at 89 s the overlay is up with the 25 s note, at 91 s with the 90 s
// note, and at 96 s it is down and the page is no longer inert. A second start
// right after a loadDone at 92 s must still be up 10 s later, so the first
// start's pending lift cannot close a later load early.
//
// Needs Playwright with Chromium (npm install -g playwright; npx playwright install chromium).
// Usage, against a running app (ci/boot.sh stops the app it starts, so start one
// yourself, for example on port 7461):
//   NODE_PATH="$(npm root -g)" node scripts/check_tab_after_load.mjs [base-url] [SITE,SITE,...]
// Defaults: http://127.0.0.1:7461 and SRER,HARV,KONZ. Exit 0 when every load
// keeps the tab, the picker draws and the safety net lifts the overlay, 1 when
// any does not, 2 when the check could not run.
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
let chromium;
try {
  ({ chromium } = require("playwright"));
} catch (e) {
  console.error('Playwright is not installed: npm install -g playwright, then run with NODE_PATH="$(npm root -g)".');
  process.exit(2);
}

const base = (process.argv[2] || "http://127.0.0.1:7461").replace(/\/+$/, "");
const sites = (process.argv[3] || "SRER,HARV,KONZ").split(",").map((s) => s.trim().toUpperCase()).filter(Boolean);
const CLICK = "growth";            // the Change tab, clicked at ready
const MAP = "picker-map";
const HOLD_MS = 2000;

// ---- page side ------------------------------------------------------------
// Runs before the app's own scripts. At DOMContentLoaded it wraps smtLoadDone()
// (the handlers call it by name, so they reach the wrapper); when armed, the
// wrapper clicks the target tab in a microtask right after the routine runs.
function instrument(armAtStart) {
  const C = (window.__tabCheck = { armed: !!armAtStart, target: armAtStart || null, ready: null, clicked: false });
  const iv = () => (window.Shiny && Shiny.shinyapp ? Shiny.shinyapp.$inputValues : {});
  C.tab = () => { const v = iv(); const k = Object.keys(v).find((x) => x === "tabs" || x.split(":")[0] === "tabs"); return k ? v[k] : null; };
  // the open pane, named by the link that opens it (follow each href to its
  // pane: a nav_menu's panes carry the menu's own tabsetid)
  C.pane = () => {
    const nav = document.getElementById("tabs");
    const links = nav ? Array.from(nav.querySelectorAll("a[data-value]")) : [];
    const open = links.filter((a) => {
      const h = a.getAttribute("href") || "";
      const p = h.length > 1 && h[0] === "#" ? document.getElementById(h.slice(1)) : null;
      return p && p.classList.contains("active");
    }).map((a) => a.getAttribute("data-value"));
    return open.length ? open.join(" and ") : null;
  };
  C.arm = (target) => { C.armed = true; C.target = target; C.ready = null; C.clicked = false; };
  document.addEventListener("DOMContentLoaded", () => {
    const orig = window.smtLoadDone;
    if (typeof orig !== "function") { C.missing = true; return; }
    window.smtLoadDone = function () {
      const r = orig.apply(this, arguments);
      if (C.armed && !C.ready) {
        C.ready = { tab: C.tab(), at: Math.round(performance.now()) };
        queueMicrotask(() => {
          const link = document.querySelector(`#tabs a[data-value="${C.target}"]`);
          if (link) { link.click(); C.clicked = true; }
          C.armed = false;
        });
      }
      return r;
    };
  });
}

function pickerState(id) {
  const el = document.getElementById(id);
  const w = window.HTMLWidgets && HTMLWidgets.find("#" + id);
  const m = w && w.getMap && w.getMap();
  let layers = 0;
  if (m) m.eachLayer(() => { layers++; });
  return { width: el ? el.clientWidth : 0, layers, tiles: el ? el.querySelectorAll(".leaflet-tile").length : 0 };
}

// One poll toward an open popup for this site: true once it is open. A marker
// inside a cluster is brought out by zooming to it, as a person would.
function openPopup({ id, code }) {
  const open = Array.from(document.querySelectorAll(".leaflet-popup-content"));
  if (open.some((p) => new RegExp("\\(" + code + "\\)").test(p.textContent))) return true;
  const w = window.HTMLWidgets && HTMLWidgets.find("#" + id);
  const m = w && w.getMap && w.getMap();
  if (!m) return false;
  const re = new RegExp("(['\"]|&quot;|&#39;)" + code + "(['\"]|&quot;|&#39;)");
  let found = null;
  const test = (l) => {
    if (found) return;
    if (typeof l.getLayers === "function") { l.getLayers().forEach(test); return; }
    const p = typeof l.getPopup === "function" && l.getPopup();
    if (!p) return;
    let c = p.getContent();
    if (typeof c === "function") { try { c = c(l); } catch (e) { c = ""; } }
    const s = typeof c === "string" ? c : (c && c.outerHTML) || "";
    if (re.test(s) && /Explore/i.test(s)) found = l;
  };
  m.eachLayer(test);
  if (!found) return false;
  if (m.hasLayer(found)) found.openPopup();
  else m.setView(found.getLatLng(), Math.max(m.getZoom() + 3, 9), { animate: false });
  return false;
}

// ---- node side --------------------------------------------------------------
const idle = (page) => page.waitForFunction(() => !document.documentElement.classList.contains("shiny-busy"), null, { timeout: 60000 });
async function settle(page) { await idle(page); await page.waitForTimeout(1500); await idle(page); }

let failed = 0;
let broken = 0;
let checks = 0;
// Arm (unless the page was armed at start), run the action that starts a load,
// wait for the click at ready, hold, then read the tabs input and the open pane.
async function loadAndClick(page, label, action, armed = false) {
  if (!armed) await page.evaluate((t) => window.__tabCheck.arm(t), CLICK);
  await action();
  await page.waitForFunction(() => window.__tabCheck.clicked, null, { timeout: 120000 });
  await page.waitForTimeout(HOLD_MS);
  const s = await page.evaluate(() => ({ ready: window.__tabCheck.ready, input: window.__tabCheck.tab(), pane: window.__tabCheck.pane(), url: location.search }));
  const ok = s.input === CLICK && s.pane === CLICK;
  checks++;
  if (!ok) failed++;
  console.log(`${ok ? "ok  " : "FAIL"} ${label}: tab at ready ${s.ready.tab}, clicked ${CLICK}; ${HOLD_MS / 1000} s later the tabs input is ${s.input} and the open pane is ${s.pane}${ok ? "" : " (switched back)"}; address ${s.url}`);
}
async function newPage(browser, armAtStart = null) {
  const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  await ctx.route(/neonscience\.org/i, (r) => r.abort());   // the check never fetches from NEON
  const page = await ctx.newPage();
  const errors = [];
  page.on("pageerror", (e) => errors.push(e.message));
  page.on("console", (m) => { if (m.type() === "error") errors.push(m.text()); });
  await page.addInitScript(instrument, armAtStart);
  return { ctx, page, errors };
}
const noteErrors = (where, errors) => {
  if (errors.length) console.log(`     ${errors.length} console error${errors.length === 1 ? "" : "s"} ${where}; first: ${errors[0].slice(0, 160)}`);
};

let browser;
try {
  browser = await chromium.launch();
} catch (e) {
  console.error(`Chromium did not start: ${String(e.message).split("\n")[0]}`);
  process.exit(2);
}

// cold: a fresh page per site, armed before the app's scripts run
for (const site of sites) {
  const { ctx, page, errors } = await newPage(browser, CLICK);
  try {
    await loadAndClick(page, `cold ?site=${site}`,
      () => page.goto(`${base}/?site=${encodeURIComponent(site)}`, { waitUntil: "domcontentloaded", timeout: 120000 }), true);
  } catch (e) { broken++; console.log(`ERR  cold ${site}: ${String(e.message).split("\n")[0]}`); }
  noteErrors(`on ?site=${site}`, errors);
  await ctx.close();
}

// change: one page, from a ?site= link, then once per remaining site
if (sites.length >= 2) {
  const { ctx, page, errors } = await newPage(browser);
  try {
    await page.goto(`${base}/?site=${encodeURIComponent(sites[0])}`, { waitUntil: "domcontentloaded", timeout: 120000 });
    await page.waitForSelector("#changeSite", { state: "visible", timeout: 120000 });
    await settle(page);
    for (let i = 1; i < sites.length; i++) {
      const from = sites[i - 1], to = sites[i];
      await page.locator("#changeSite").first().click();
      await page.waitForFunction((id) => { const el = document.getElementById(id); return !!el && el.clientWidth > 0; }, MAP, { timeout: 30000 });
      // the picker must draw: wait up to 8 s for layers and tiles
      const drawn = await page.waitForFunction((id) => {
        const el = document.getElementById(id);
        const w = window.HTMLWidgets && HTMLWidgets.find("#" + id);
        const m = w && w.getMap && w.getMap();
        let n = 0; if (m) m.eachLayer(() => { n++; });
        return n > 1 && el.querySelectorAll(".leaflet-tile").length > 0;
      }, MAP, { timeout: 8000, polling: 200 }).then(() => true, () => false);
      const ps = await page.evaluate(pickerState, MAP);
      checks++;
      if (!drawn) {
        failed++;
        console.log(`FAIL change site after ${i === 1 ? "a ?site= link to " : ""}${from}: the picker map is blank (${ps.layers} layer${ps.layers === 1 ? "" : "s"}, ${ps.tiles} tiles, ${ps.width} px wide)`);
        break;
      }
      console.log(`ok   change site after ${i === 1 ? "a ?site= link to " : ""}${from}: the picker map draws (${ps.layers} layers, ${ps.tiles} tiles)`);
      await settle(page);
      await page.waitForFunction(openPopup, { id: MAP, code: to }, { timeout: 30000, polling: 250 });
      await page.waitForTimeout(300);
      const go = page.locator(".leaflet-popup-content").filter({ hasText: `(${to})` }).locator("button.sp-go").first();
      await go.waitFor({ state: "visible", timeout: 10000 });
      await loadAndClick(page, `change site ${from} -> ${to} (lands on Overview)`, () => go.click());
      await settle(page);
    }
  } catch (e) { broken++; console.log(`ERR  change site: ${String(e.message).split("\n")[0]}`); }
  noteErrors("in the change-site page", errors);
  await ctx.close();
}

// safety net: a start with no load behind it, on the page's own clock
{
  const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  await ctx.route(/neonscience\.org/i, (r) => r.abort());
  const page = await ctx.newPage();
  const errors = [];
  page.on("pageerror", (e) => errors.push(e.message));
  page.on("console", (m) => { if (m.type() === "error") errors.push(m.text()); });
  const overlay = () => page.evaluate(() => {
    const ov = document.getElementById("loadOverlay");
    const note = document.querySelector(".load-note");
    const main = document.getElementById("appMain");
    return {
      up: !!ov && ov.getAttribute("aria-hidden") === "false" && getComputedStyle(ov).display !== "none",
      note: note ? note.textContent.trim() : "",
      inert: !!main && main.hasAttribute("inert"),
    };
  });
  const expect = (label, s, up, noteStart) => {
    const ok = s.up === up && (!up || s.note.startsWith(noteStart)) && (up || !s.inert);
    checks++;
    if (!ok) failed++;
    console.log(`${ok ? "ok  " : "FAIL"} safety net, ${label}: the overlay is ${s.up ? "up" : "down"}` +
      `${s.up ? `, note "${s.note.slice(0, 48)}"` : `, the page is ${s.inert ? "still inert" : "usable"}`}` +
      `${ok ? "" : ` (expected ${up ? `up with "${noteStart}..."` : "down and usable"})`}`);
  };
  try {
    await page.clock.install();
    await page.goto(`${base}/`, { waitUntil: "domcontentloaded", timeout: 120000 });
    await page.waitForFunction(() => window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected(), null, { timeout: 120000 });
    await settle(page);
    await page.evaluate(() => smtLoadStart("safety net check"));
    await page.clock.runFor(89000);
    expect("89 s after a start that never hears loadDone", await overlay(), true, "Still working. This place");
    await page.clock.runFor(2000);
    expect("91 s", await overlay(), true, "Still working after 90 seconds");
    await page.clock.runFor(5000);
    expect("96 s", await overlay(), false, "");
    await page.evaluate(() => smtLoadStart("first"));
    await page.clock.runFor(92000);
    await page.evaluate(() => { smtLoadDone(); smtLoadStart("second"); });
    await page.clock.runFor(10000);
    expect("a start right after a loadDone at 92 s, 10 s later", await overlay(), true, "Opening the measurements");
    await page.evaluate(() => smtLoadDone());
  } catch (e) { broken++; console.log(`ERR  safety net: ${String(e.message).split("\n")[0]}`); }
  noteErrors("in the safety-net page", errors);
  await ctx.close();
}
await browser.close();

if (broken) {
  console.log(`${broken} way${broken === 1 ? "" : "s"} in could not be checked.`);
  process.exit(2);
}
console.log(failed ? `${failed} of ${checks} checks failed.` : `All ${checks} checks passed: every load kept the chosen tab, the picker drew, and the safety net lifted the overlay.`);
process.exit(failed ? 1 : 0);
