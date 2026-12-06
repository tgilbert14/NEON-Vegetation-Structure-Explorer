#!/usr/bin/env Rscript

# A tab chosen the moment a site is ready must stay chosen (2026-12-05).
#
# A load ends with nav_select("tabs", "overview"), which reaches the browser
# with the rest of that flush, while a custom message goes out at once. Sent
# beside the nav_select(), "ready" (loadDone, which lifts the loading overlay
# and moves focus) reached the browser first, and a tab chosen in that moment
# was switched back to Overview when the flush arrived: 9 of 9 cold loads and
# 3 of 3 site changes on main 9d025b8. So the server sends countUp and loadDone
# from session$onFlushed(), and the hero count-up no longer calls the ready
# routine itself (it renders partway through that same flush). These are
# static checks over server.R and www/app.js; the browser check is
# scripts/check_tab_after_load.mjs. Every check after the first fails on
# 9d025b8. Run from the repository root:
#   Rscript --vanilla scripts/test_ready_signal.R

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grepl("^--file=", args)])
root <- if (length(file_arg)) normalizePath(file.path(dirname(file_arg), "..")) else
  normalizePath(".")
setwd(root)

passed <- 0L
check <- function(ok, label) {
  if (!isTRUE(ok)) stop(sprintf("FAIL: %s", label), call. = FALSE)
  passed <<- passed + 1L
  cat(sprintf("PASS %02d: %s\n", passed, label))
}

on_session <- function(f, fn) is.call(f) && identical(f[[1]], as.name("$")) &&
  identical(f[[2]], as.name("session")) && identical(f[[3]], as.name(fn))
is_fun <- function(e) is.call(e) && identical(e[[1]], as.name("function"))
is_missing_arg <- function(e) identical(e, quote(expr = ))

# ---- walk server.R in source order -------------------------------------------
# Every function body is its own scope, except a function handed to
# session$onFlushed(): its calls belong to the scope that registered it and are
# marked as sent after the flush. Recorded: each nav_select() and each countUp or
# loadDone send, with its scope, the named function it sits in, whether it is
# inside session$onFlushed(), and whether it sits in an if-branch that returns
# (a load that ends early: refused, empty or failed).
events <- list()
scope_n <- 0L
record <- function(kind, scope, fn, flushed, early)
  events[[length(events) + 1L]] <<- data.frame(i = length(events) + 1L, kind = kind, scope = scope,
                                               fn = fn, flushed = flushed, early = early,
                                               stringsAsFactors = FALSE)
returns <- function(b) {
  if (!is.call(b)) return(FALSE)
  if (identical(b[[1]], as.name("return"))) return(TRUE)
  identical(b[[1]], as.name("{")) &&
    any(vapply(as.list(b)[-1L], function(x) is.call(x) && identical(x[[1]], as.name("return")), logical(1)))
}
walk <- function(e, scope, fn, flushed, early = FALSE) {
  if (!is.call(e)) return(invisible())
  head <- e[[1]]
  if (identical(head, as.name("<-")) && length(e) == 3L && is.name(e[[2]]) && is_fun(e[[3]])) {
    scope_n <<- scope_n + 1L
    walk(e[[3]][[3]], scope_n, as.character(e[[2]]), FALSE)
    return(invisible())
  }
  if (is_fun(e)) {
    scope_n <<- scope_n + 1L
    walk(e[[3]], scope_n, fn, FALSE)
    return(invisible())
  }
  if (identical(head, as.name("nav_select"))) record("nav_select", scope, fn, flushed, early)
  if (on_session(head, "sendCustomMessage") && length(e) >= 2L && is.character(e[[2]]) &&
      e[[2]] %in% c("countUp", "loadDone"))
    record(e[[2]], scope, fn, flushed, early)
  if (on_session(head, "onFlushed")) {
    for (i in seq_along(e)[-1L]) {
      if (is_missing_arg(e[[i]])) next
      if (is_fun(e[[i]])) walk(e[[i]][[3]], scope, fn, TRUE, early) else walk(e[[i]], scope, fn, flushed, early)
    }
    return(invisible())
  }
  if (identical(head, as.name("if"))) {
    walk(e[[2]], scope, fn, flushed, early)
    for (i in seq_along(e)[-(1:2)]) walk(e[[i]], scope, fn, flushed, early || returns(e[[i]]))
    return(invisible())
  }
  for (i in seq_along(e)[-1L]) if (!is_missing_arg(e[[i]])) walk(e[[i]], scope, fn, flushed, early)
}
for (ex in parse("server.R", keep.source = FALSE)) walk(ex, 0L, "<top>", FALSE)
ev <- do.call(rbind, events)
check(!is.null(ev) && any(ev$kind == "nav_select") && any(ev$kind == "loadDone"),
      "server.R parses and has nav_select() calls and loadDone sends to check")

# 1. The hero count-up starts after the flush that renders the hero.
cu <- ev[ev$kind == "countUp", , drop = FALSE]
check(nrow(cu) >= 1L && all(cu$flushed),
      "every countUp is sent from session$onFlushed()")

# 2. In any scope, a ready message sent after that scope's nav_select() waits for
#    the flush (a refused load's early loadDone comes before any tab switch).
late <- do.call(rbind, lapply(split(ev, ev$scope), function(s) {
  nav <- s$i[s$kind == "nav_select"]
  if (!length(nav)) return(NULL)
  s[s$kind %in% c("countUp", "loadDone") & s$i > min(nav) & !s$flushed, , drop = FALSE]
}))
check(is.null(late) || nrow(late) == 0L,
      sprintf("no countUp or loadDone goes out at once after a nav_select() in the same function%s",
              if (is.null(late) || !nrow(late)) "" else
                paste0(" (sent at once in: ", paste(unique(late$fn), collapse = ", "), ")")))

# 3. ingest() still says ready on a successful load, after its flush.
ing <- ev[ev$fn == "ingest", , drop = FALSE]
check(any(ing$kind == "nav_select") && any(ing$kind == "loadDone" & ing$flushed) &&
        any(ing$kind == "countUp" & ing$flushed),
      "ingest() selects the landing tab, then sends countUp and loadDone from session$onFlushed()")
# ... and the load path says ready at once only where a load ends early.
now <- ev[ev$fn %in% c("ingest", "load_site") & ev$kind == "loadDone" & !ev$flushed, , drop = FALSE]
check(nrow(now) >= 1L && all(now$early),
      "ingest() and load_site() send loadDone at once only in a branch that returns (refused, empty or failed)")

# ---- www/app.js ----------------------------------------------------------------
# Only the server's loadDone calls the ready routine. The one timer allowed to run
# it, the 95 s safety net in smtLoadStart(), hands the function to setTimeout and
# is checked in scripts/check_browser_contracts.mjs.
js <- readLines("www/app.js", warn = FALSE)
code <- js[!grepl("^\\s*(//|/\\*|\\*)", js)]
calls <- grep("smtLoadDone\\s*\\(", code, value = TRUE)
calls <- calls[!grepl("function\\s+smtLoadDone\\s*\\(", calls)]
check(length(calls) == 1L && grepl('addCustomMessageHandler("loadDone"', calls, fixed = TRUE),
      sprintf("www/app.js: only the loadDone handler calls smtLoadDone() directly (found %d call%s)",
              length(calls), if (length(calls) == 1L) "" else "s"))
start <- grep("^function animateCount\\(", js)
end <- if (length(start) == 1L) start - 1L + which(grepl("^\\}", js[start:length(js)]))[1] else NA
check(length(start) == 1L && !is.na(end) && !any(grepl("smtLoadDone", js[start:end], fixed = TRUE)),
      "www/app.js: the hero count-up (animateCount) does not lift the overlay")

cat(sprintf("\nAll %d ready-signal checks passed.\n", passed))
