# Write docs/functions.md: every function in R/, grouped by pipeline stage,
# from its roxygen header (title, description, arguments, return value).
#
#   Rscript scripts/functions_md.R
#
# Rerun after adding, removing or re-documenting a function;
# tests/testthat/test-functions-md.R fails when a function in R/ is missing
# from docs/functions.md (or listed there but gone from R/).
# Needs roxygen2 (a development tool, as for devtools::document()).

stages <- list(
  list(title = "Loading released data", files = "load.R",
       intro = "What users call first. Released seasons are downloaded once and kept on disk; the game list ships inside the package."),
  list(title = "Building a season", files = "build_season.R",
       intro = "`build_season()` and its helpers: pick the games, fetch what isn't cached, build each game, write the reports."),
  list(title = "Fetching from ncaa.com", files = c("fetch.R", "ncaa.R"),
       intro = paste("Every request goes through one counter and throttle (`fetch.R`). `ncaa.R` asks ncaa.com's data server",
                     "for scoreboards and play-by-play, caches every response, builds the season's game list and conference table,",
                     "and turns a game's JSON into the StatCrew (situation, play) table the parser reads, fixing the source's quirks",
                     "(missing extra points, swapped team ids, a blank distance in playoff files).")),
  list(title = "stats.ncaa.org fallback", files = "stats_ncaa.R",
       intro = "Reads stats.ncaa.org pages Sam saved by hand, for games ncaa.com can't give, into the same table `ncaa.R` makes."),
  list(title = "Building one game", files = "build_pbp.R",
       intro = "`build_pbp()` runs every step below on one game, in the order shown in \"How a game is built\". This file holds the steps for quarters, possession, the situation (down, distance, spot), yards gained and the try team."),
  list(title = "Classifying rows and plays", files = c("classify.R", "parse_play_type.R"),
       intro = "What each row is (a play, a header, a drive start, a timeout) and what kind of play it is (rush, pass, punt, ...)."),
  list(title = "Teams and kickoffs", files = c("teams.R", "kickoffs.R"),
       intro = "Mapping every spelling of a team to one name, and deciding who receives each kickoff (header, coin toss, kicker, where the ball landed)."),
  list(title = "Reading the play text", files = c("parse_outcomes.R", "parse_penalties.R", "parse_kicks.R", "scores.R"),
       intro = "Outcomes (touchdown, fumble, interception, turnover on downs), penalties (who, how many yards, enforced from where), kick and return yards, and the score lines."),
  list(title = "Drives and game state", files = c("drives.R", "game_state.R"),
       intro = "Tries, drives, points, the running score, the next snap, first downs and new series, drive results, overtime periods and the `situation_suspect` flag."),
  list(title = "Clock", files = "parse_clock.R",
       intro = "Turns the clock printed on some plays into a clock on every play, discarding readings that contradict each other."),
  list(title = "Checks", files = "validation.R",
       intro = "The reports in `checks/{season}/`: score reconciliation, series, clock, first downs, ball movement."),
  list(title = "Paths and season dates", files = c("paths.R", "season_dates.R"),
       intro = "Where the repo's folders are, and each season's regular-season end date (which decides `season_type`).")
)

overview <- '
## How a game is built

`build_season(season)` runs:

1. **The game list:** `ncaa_season_games()` (the season\'s scoreboards), then
   `ncaa_conference_table()`; `keep_games()` applies `teams` / `conference`.
2. **Fetching:** `prefetch_ncaa_games()` fetches each game not cached yet
   (6 s apart, capped by `max_requests`).
3. **Each game:** `build_all_pbp()` reads it (`fetch_ncaa_game()` or
   `fetch_stats_ncaa_game()`) and calls `build_pbp()`, which runs:
   - **Rows:** `classify_plays()`, `derive_quarter()`, `build_team_map()`,
     `derive_possession()`, `parse_play_type()`
   - **Situation:** `parse_situation()`, `infer_own_side()`,
     `infer_text_team()`, `is_no_play()`
   - **Kickoffs:** `parse_score_rows()`, `assign_kickoffs()`,
     `build_actor_map()`, `refine_kickoffs_by_kicker()`,
     `refine_kickoffs_by_landing()`
   - **Tries and possession:** `flag_try_phase()`, `try_phase_team()`,
     `dead_ball_penalty_team()`, `receiving_team_after_missing_kickoff()`
   - **Field position:** `compute_yards_to_goal()`, `derive_goal_to_go()`
   - **Yards and penalties:** `parse_penalties()`, `parse_yards_gained()`,
     `parse_outcome_flags()`, `net_multi_carrier_yards()`,
     `spot_foul_yards()`, `incomplete_pass_penalty_yards()`,
     `parse_outcome_flags()` again, `labelled_safety()`
   - **Drives and score:** `assign_drives()`, `parse_kick_details()`,
     `score_points()`, `running_score()`
   - **Next snap:** `next_snap_index()`, `grounding_yards()`,
     `derive_first_downs()`, `derive_series_flags()`,
     `derive_drive_result()`
   - **Clock and flags:** `derive_clock()`, `ot_periods()`,
     `flag_situation_suspect()`, `derive_td_team()`
4. **Reports:** `write_pbp_checks()`, `write_build_report()`,
   `write_first_down_report()`.
'

clean <- function(x) {
  x <- gsub("\\[`?([A-Za-z0-9_.:]+\\(\\))`?\\]", "`\\1`", x)  # [fn()] links -> `fn()`
  x <- gsub("\\[([^]]+)\\]\\[[^]]*\\]", "\\1", x)
  trimws(x)
}
one_line <- function(x) gsub("\\s*\n\\s*", " ", clean(x))

signature <- function(name, fn) {
  f <- formals(fn)
  args <- vapply(names(f), function(a) {
    if (identical(f[[a]], quote(expr = ))) a else paste(a, "=", paste(deparse(f[[a]]), collapse = " "))
  }, character(1))
  paste0(name, "(", paste(args, collapse = ", "), ")")
}

top_level_functions <- function(file) {
  ex <- parse(file, keep.source = FALSE)
  nm <- vapply(ex, function(e) {
    if (is.call(e) && as.character(e[[1]]) %in% c("<-", "=") && is.symbol(e[[2]]) &&
        is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function"))) as.character(e[[2]]) else NA_character_
  }, character(1))
  nm[!is.na(nm)]
}

env <- new.env()
for (f in list.files("R", full.names = TRUE)) sys.source(f, envir = env)
blocks <- unlist(lapply(list.files("R", full.names = TRUE), roxygen2::parse_file, env = env), recursive = FALSE)
block_of <- stats::setNames(blocks, vapply(blocks, function(b) {
  n <- b$object$alias
  if (is.null(n)) NA_character_ else n
}, character(1)))

entry <- function(name, user = FALSE) {
  b <- block_of[[name]]
  sig <- signature(name, get(name, envir = env))
  out <- c(paste0("### `", name, "()`"), "", "```r", sig, "```", "")
  if (is.null(b)) return(c(out, "*No roxygen header.*", ""))
  title <- roxygen2::block_get_tag_value(b, "title")
  desc <- roxygen2::block_get_tag_value(b, "description")
  details <- roxygen2::block_get_tag_value(b, "details")
  out <- c(out, paste0("**", one_line(title), "**"), "")
  if (!is.null(desc) && !identical(clean(desc), clean(title))) out <- c(out, clean(desc), "")
  if (!is.null(details)) out <- c(out, clean(details), "")
  params <- roxygen2::block_get_tags(b, "param")
  if (length(params)) {
    out <- c(out, "- **Inputs:**",
             vapply(params, function(p) paste0("  - `", gsub(",", "`, `", p$val$name), "`: ", one_line(p$val$description)), character(1)))
  }
  ret <- roxygen2::block_get_tag_value(b, "return")
  if (!is.null(ret)) out <- c(out, paste0("- **Returns:** ", one_line(ret)))
  if (user) {
    ex <- roxygen2::block_get_tag_value(b, "examples")
    if (!is.null(ex)) {
      ex <- gsub("\\\\%", "%", gsub("^\\s*\\\\dontrun\\{\\s*|\\s*\\}\\s*$", "", ex))
      out <- c(out, "", "Examples:", "", "```r", trimws(strsplit(ex, "\n")[[1]]), "```")
    }
  }
  c(out, "")
}

exported <- c("load_d3_pbp", "load_d3_games", "load_d3_teams", "load_d3_conferences", "build_season")
exported_ns <- sub("^export\\((.*)\\)$", "\\1", grep("^export\\(", readLines("NAMESPACE"), value = TRUE))
exported <- c(intersect(exported, exported_ns), setdiff(exported_ns, exported))  # usage order, then any new export
files <- basename(list.files("R", full.names = TRUE))
missing_stage <- setdiff(files, unlist(lapply(stages, `[[`, "files")))
if (length(missing_stage)) stop("Add these files to a stage in scripts/functions_md.R: ", paste(missing_stage, collapse = ", "))

n_fun <- sum(vapply(files, function(f) length(top_level_functions(file.path("R", f))), integer(1)))
md <- c(
  "# Functions",
  "",
  "<!-- Generated by scripts/functions_md.R from the roxygen headers in R/. Don't edit by hand: change the header, then rerun the script. -->",
  "",
  sprintf("Every function in `d3ballR`: %d in all, %d of them for users. The rest are internal: `d3ballR:::name()` calls one, and `?d3ballR:::name` shows its help page.",
          n_fun, length(exported)),
  "",
  "- [User functions](#user-functions)",
  "- [How a game is built](#how-a-game-is-built)",
  vapply(stages, function(s) sprintf("- [%s](#%s)", s$title, gsub("[^a-z0-9 -]", "", gsub(" ", "-", tolower(s$title)))), character(1)),
  "",
  "## User functions",
  "",
  sprintf("These %d are exported; everything else is internal.", length(exported)),
  "",
  unlist(lapply(exported, entry, user = TRUE)),
  overview
)
for (s in stages) {
  md <- c(md, paste("##", s$title), "", s$intro, "")
  for (f in s$files) {
    fns <- top_level_functions(file.path("R", f))
    md <- c(md, paste0("**`R/", f, "`:** ", paste0("`", fns, "()`", collapse = ", ")), "")
    for (fn in fns) {
      md <- c(md, if (fn %in% exported) c(paste0("### `", fn, "()`"), "", "User function; see [User functions](#user-functions).", "") else entry(fn))
    }
  }
}
md <- gsub("[ \t]+$", "", md)
writeLines(md, file.path("docs", "functions.md"))
cat("docs/functions.md:", n_fun, "functions,", length(md), "lines\n")
