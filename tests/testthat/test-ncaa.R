test_that("parse_ncaa_drive_text reads both driveText formats", {
  d <- parse_ncaa_drive_text(c("2 and 9 at 28", "1 and 0 at 4", "2 and  at JHU13",
                               "1 and true at DSON3", "- and - at JHU35", NA))
  expect_equal(d$down, c(2L, 1L, 2L, 1L, NA, NA))
  expect_equal(d$dist, c("9", "Goal", NA, "Goal", NA, NA))
  expect_equal(d$token, c(NA, NA, "JHU", "DSON", NA, NA))
  expect_equal(d$yard, c(28L, 4L, 13L, 3L, NA, NA))
})

# A tiny ncaa.com-shaped game: Alpha (ncaa home) kicks off, Beta scores a
# touchdown whose extra point ncaa.com has no line for (the score still
# rises by 1), then Alpha starts a drive. driveText has no yardline team.
ncaa_toy <- function() {
  lines <- data.frame(
    period = 1L,
    team_id = c("1", "2", "2", "2", "2", "2", "1", "1"),
    clock = NA_character_,
    drive_text = c(NA, NA, "1 and 10 at 25", NA, "2 and 5 at 30", NA, NA, "1 and 10 at 25"),
    home_score = c(0L, 0L, 0L, NA, 0L, 0L, 0L, 0L),
    visitor_score = c(0L, 0L, 0L, NA, 6L, 7L, 7L, 7L),
    text = c("Smith kickoff 65 yards to the BB0 Jones return 25 yards to the BB25 (Lee).",
             "Beta drive start at 15:00.",
             "Doe rush for 5 yards to the BB30 (Roe).",
             "clock 14:30",
             "Doe rush for 70 yards to the AA0, TOUCHDOWN, clock 14:00.",
             "Kick kickoff 65 yards to the AA0, Touchback.",
             "Alpha drive start at 14:00.",
             "Smith pass complete to Lee for 10 yards to the AA35.")
  )
  teams <- data.frame(team_id = c("1", "2"), name = c("Alpha", "Beta"), ncaa_home = c(TRUE, FALSE))
  ncaa_play_table(lines, teams)
}

test_that("ncaa_play_table recovers the yardline side from spots in the text", {
  tab <- ncaa_toy()
  expect_equal(tab$situation[tab$play == "Doe rush for 5 yards to the BB30 (Roe)."], "1st and 10 at BB25")
  expect_equal(tab$situation[tab$play == "Smith pass complete to Lee for 10 yards to the AA35."], "1st and 10 at AA25")
})

test_that("ncaa_play_table adds a labelled extra point ncaa.com left out", {
  tab <- ncaa_toy()
  td <- which(grepl("TOUCHDOWN", tab$play))
  expect_equal(tab$play[td + 1], ncaa_added_try_text)
  expect_equal(tab$situation[td + 1], "")
  expect_equal(tab$play[td + 2], "Beta 7, Alpha 0")
  expect_equal(sum(grepl("added by d3ballR", tab$play)), 1L)
})

test_that("ncaa_play_table adds drive headers and quarter markers", {
  tab <- ncaa_toy()
  expect_equal(tab$play[1], "1st")
  expect_true(all(c("Beta at 15:00", "Alpha at 14:00") %in% tab$play))
  expect_equal(which(tab$play == "Beta at 15:00") + 1L, which(tab$play == "Beta drive start at 15:00."))
})

test_that("a note with no driveText carries the situation before it and is classified", {
  tab <- ncaa_toy()
  i <- which(tab$play == "clock 14:30")
  expect_equal(tab$situation[i], "1st and 10 at BB25")
  expect_equal(classify_plays(tab[i, ])$row_type, "bare_clock")
  expect_false("other" %in% classify_plays(tab)$row_type)
})

test_that("with no running score, the final score decides the missing extra points", {
  lines <- data.frame(
    period = 1L, team_id = c("2", "2", "1"), clock = NA_character_,
    drive_text = c("1 and 10 at 30", NA, "1 and 10 at 25"),
    home_score = NA_integer_, visitor_score = NA_integer_,
    text = c("Doe rush for 70 yards to the AA0, TOUCHDOWN.",
             "Kick kickoff 65 yards to the AA0, Touchback.",
             "Smith rush for 3 yards to the AA28, out of bounds at the BB45.")
  )
  teams <- data.frame(team_id = c("1", "2"), name = c("Alpha", "Beta"), ncaa_home = c(TRUE, FALSE))
  expect_true(ncaa_added_try_text_final %in% ncaa_play_table(lines, teams, final_total = 7L)$play)
  expect_false(any(grepl("added by d3ballR", ncaa_play_table(lines, teams, final_total = 6L)$play)))
})

test_that("with no running score, the scoring summary decides each missing try", {
  lines <- data.frame(
    period = 1L, team_id = c("2", "2", "1", "1", "1", "2"), clock = NA_character_,
    drive_text = c("1 and 10 at 30", NA, "1 and 10 at 25", "1 and 10 at 40", NA, "1 and 10 at 25"),
    home_score = NA_integer_, visitor_score = NA_integer_,
    text = c("Doe rush for 70 yards to the AA0, TOUCHDOWN, clock 10:00.",
             "Kick kickoff 65 yards to the AA0, Touchback.",
             "Smith rush for 75 yards to the BB0, TOUCHDOWN, clock 08:12.",
             "Smith rush for 60 yards to the BB0, TOUCHDOWN, clock 5:01.",
             "Lee kickoff 65 yards to the BB0, Touchback.",
             "Doe rush for 3 yards to the BB28.")
  )
  teams <- data.frame(team_id = c("1", "2"), name = c("Alpha", "Beta"), ncaa_home = c(TRUE, FALSE))
  # Beta's 10:00 kick good, Alpha's 08:12 two-pointer good, Alpha's 05:01 try failed (not listed)
  scoring <- data.frame(period = 1L, team_id = c("2", "2", "1", "1", "1"),
                        time = c("10:00", "", "08:12", "", "05:01"),
                        type = c("TD", "XP", "TD", "TPC", "TD"), text = "")
  tab <- ncaa_play_table(lines, teams, final_total = 23L, scoring = scoring)
  after <- function(p) tab$play[which(startsWith(tab$play, p)) + 1L]
  expect_equal(after("Doe rush for 70"), ncaa_added_try_text_summary)
  expect_equal(after("Smith rush for 75"), ncaa_added_two_point_text)
  expect_false(startsWith(after("Smith rush for 60"), "kick attempt"))
  expect_false(ncaa_added_try_text_final %in% tab$play)
  expect_equal(classify_plays(tibble::tibble(situation = "", play = ncaa_added_two_point_text))$row_type, "two_point")
})

test_that("ncaa_scoring_entries flattens the scoring summary", {
  j <- list(periods = list(
    list(title = "1st Quarter", summary = list(
      list(teamId = "704", time = "11:10", scoreType = "TD", scoreText = "A runs 1 yard for a touchdown."),
      list(teamId = "704", time = "", scoreType = "XP", scoreText = "B extra point is good."))),
    list(title = "2nd Quarter", summary = list(
      list(teamId = "1806", time = "00:00", scoreType = "FG", scoreText = "C field goal is good.")))))
  e <- ncaa_scoring_entries(j)
  expect_equal(e$period, c(1L, 1L, 2L))
  expect_equal(e$type, c("TD", "XP", "FG"))
  expect_equal(e$time, c("11:10", "", "00:00"))
})

test_that("conf_seo reads a scoreboard team's conference tag", {
  expect_equal(conf_seo(list(conferences = list(list(conferenceName = "", conferenceSeo = "centennial")))), "centennial")
  expect_equal(conf_seo(list(conferences = list())), "")
})

test_that("the conference crosswalk covers every D3 conference tag with a unique code", {
  tab <- utils::read.csv(d3_extdata("conference_names.csv"), na.strings = "")
  expect_false(anyDuplicated(tab$ncaa_seo) > 0)
  expect_false(anyDuplicated(tab$conference_code) > 0)
  expect_true(all(c("centennial", "wiac", "njac", "middle-atlantic") %in% tab$ncaa_seo))
})

test_that("ncaa_lines drops a line ncaa.com repeated verbatim", {
  pl <- function(t) list(clock = "06:36", driveText = "4 and 14 at 16", homeScore = "0", visitorScore = "0", playText = t)
  j <- list(periods = list(list(periodNumber = "2", playbyplayStats = list(
    list(teamId = "543", plays = list(pl("rush for 16 yards loss to the TLU00. SAFETY"),
                                      pl("rush for 16 yards loss to the TLU00. SAFETY"),
                                      pl("kickoff 62 yards")))))))
  l <- ncaa_lines(j)
  expect_equal(l$text, c("rush for 16 yards loss to the TLU00. SAFETY", "kickoff 62 yards"))
})

test_that("fetch_ncaa_json doesn't retry a path that returned an HTTP error this run", {
  reset_fetch_state()
  withr::local_options(d3ballR.offline = FALSE, d3ballR.ncaa_cache_dir = withr::local_tempdir())
  assign("http_failed", c("/game/1/play-by-play" = "502"), envir = d3ballR:::.fetch_state)
  expect_error(fetch_ncaa_json("/game/1/play-by-play"), "earlier this run; not retried")
  expect_equal(n_requests(), 0L)
  reset_fetch_state()
})

test_that("parse_coin_deferrer reads the toss winner who defers", {
  expect_equal(parse_coin_deferrer("Martin Luther wins toss and defers; WEC will receive; MLC will defend West end-zone."), "Martin Luther")
  expect_true(is.na(parse_coin_deferrer("Westfield won the coin toss and elected to receive.")))
})

test_that("a try whose points ncaa.com gives to the defense is labelled a defensive conversion", {
  lines <- data.frame(
    period = 4L, team_id = c("A", "A", "A", "A", "B"), clock = NA_character_,
    drive_text = c("1 and 10 at 3", "1 and 0 at 3", "1 and 10 at 35", "- and - at 35", "1 and 10 at 25"),
    home_score = c(14L, 14L, 16L, 16L, 16L), visitor_score = c(14L, 20L, 20L, 20L, 20L),
    text = c("Shotgun Clark,Joseph rush middle for 3 yards gain to the IC03.",
             "Shotgun Clark,Joseph rush middle for 3 yards gain to the IC00 TOUCHDOWN, clock 04:04.",
             "Johnson,Jaylen rush attempt Successful.",
             "Schambach,Hudson kickoff 65 yards to the IC00, Touchback.",
             "Shotgun Elliott,Tyson rush right for 8 yards gain to the LF33."))
  teams <- data.frame(team_id = c("A", "B"), name = c("Lake Forest", "Illinois College"), ncaa_home = c(FALSE, TRUE))
  tab <- ncaa_play_table(lines, teams)
  hit <- tab$play[grepl("Johnson,Jaylen", tab$play)]
  expect_true(grepl("^Johnson,Jaylen rush attempt Successful\\.", hit))
  expect_true(grepl("defensive two-point conversion", hit, fixed = TRUE))
})

test_that("a SAFETY marked NO PLAY: running score, then scoring summary, then the safety kick decide", {
  mk <- function(kick_dt, vis = c(0L, 2L, 2L)) data.frame(
    period = 1L, team_id = "G", clock = NA_character_,
    drive_text = c("4 and 7 at 9", "4 and 7 at 9", kick_dt),
    home_score = c(0L, 0L, 0L), visitor_score = vis,
    text = c("Shotgun Romano,Caleb pass incomplete short left thrown to GEN14.",
             "Baker,Evan pass incomplete short middle to Baker,Evan thrown to GEN00. Shenandoah SAFETY, clock 13:50 PENALTY GEN Illegal Forward Pass (Baker,Evan). NO PLAY.",
             "Reitler,Ryan kickoff 52 yards to the SHE28 Walker,Roge't return 12 yards to the SHE40."))
  teams <- data.frame(team_id = c("S", "G"), name = c("Shenandoah", "Geneva"), ncaa_home = c(FALSE, TRUE))
  labelled <- function(lines, scoring = NULL) {
    tab <- ncaa_play_table(lines, teams, scoring = scoring)
    grepl(ncaa_safety_label, tab$play[grepl("Illegal Forward Pass", tab$play)], fixed = TRUE)
  }
  # 1. running score: decides on its own
  expect_true(labelled(mk("1 and 10 at 35", vis = c(0L, 2L, 2L))))
  expect_false(labelled(mk("1 and 10 at 20", vis = c(1L, 1L, 1L))))
  # 2. no running score: the scoring summary's safety at the same period and clock
  none <- c(0L, 0L, 0L)
  summ <- data.frame(period = 1L, quarter = 1L, team_id = "S", time = "13:50", type = "", text = "Team safety.")
  expect_true(labelled(mk("1 and 10 at 35", vis = none), scoring = summ))
  # 3. last resort: the safety kick from the 20
  expect_true(labelled(mk("1 and 10 at 20", vis = none)))
  expect_false(labelled(mk("1 and 10 at 35", vis = none)))
})

test_that("ncaa_period_number reads the period title", {
  expect_equal(ncaa_period_number("3rd Quarter", 2), 3L)
  expect_equal(ncaa_period_number("OT", 4), 5L)
  expect_equal(ncaa_period_number("2OT", 5), 6L)
  expect_equal(ncaa_period_number(NULL, 2), 2L)
})

test_that("a scoring summary missing a team's tries isn't evidence that a try failed", {
  lines <- data.frame(
    period = 3L, team_id = c("A", "A", "A", "A", "B"), clock = NA_character_,
    drive_text = c("1 and 10 at 5", "1 and 10 at 35", "1 and 10 at 5", "1 and 0 at 3", "1 and 10 at 25"),
    home_score = 0L, visitor_score = 0L,
    text = c("Hill rush for 5 yards to the BATES00, TOUCHDOWN, clock 03:00.",
             "Fulcher kickoff 65 yards to the BATES00, touchback.",
             "Hill pass complete to Jung for 5 yards to the BATES00, TOUCHDOWN, clock 01:56.",
             "Fulcher kick attempt good.",
             "Perry rush for 4 yards to the AMHERST29."))
  teams <- data.frame(team_id = c("A", "B"), name = c("Amherst", "Bates"), ncaa_home = c(FALSE, TRUE))
  # the summary lists both touchdowns but neither try, though the text has one good kick
  summ <- data.frame(period = 1L, quarter = 3L, team_id = "A", time = c("03:00", "01:56"), type = "TD", text = "")
  tab <- ncaa_play_table(lines, teams, final_total = 14L, scoring = summ)
  expect_true(any(tab$play == ncaa_added_try_text_final))
})

test_that("spot pattern: apostrophes and two-word codes, but not keywords inside names", {
  m <- function(x) stringr::str_match_all(x, ncaa_spot_pattern)[[1]][, 3]
  expect_equal(m("pass complete to Nikolopoulos,Justin caught at King's42, for 75 yards to the King's00 TOUCHDOWN"), c("King's", "King's"))
  expect_equal(m("rush right for 3 yards gain to the Cal Lu47 (Kruger,George)"), "Cal Lu")
  expect_equal(m("pass intercepted by Drinkard,Deion at UMHB31, End Of Play."), "UMHB")
})

test_that("ncaa_unswap_team_ids swaps ids that are attached to the wrong team", {
  tm <- list(list(teamId = "1774", nameShort = "Central (IA)", name6Char = "CENTRA", seoname = "central-ia"),
             list(teamId = "39", nameShort = "Dubuque", name6Char = "DUBUQU", seoname = "dubuque"))
  starts <- c("Dubuque", NA, "Central (IA)", "Dubuque", "Central (IA)")
  ids <- c("1774", "1774", "39", "1774", "39")
  expect_equal(ncaa_unswap_team_ids(ids, starts, tm), c("39", "39", "1774", "39", "1774"))
  expect_equal(ncaa_unswap_team_ids(c("39", "39", "1774", "39", "1774"), starts, tm), c("39", "39", "1774", "39", "1774"))
})

test_that("a field goal ncaa.com left out is added where the running score rises by 3", {
  mk <- function(home_after) data.frame(
    period = 5L, team_id = c("L", "L", "W", "W"), clock = NA_character_,
    drive_text = c("2 and 10 at 25", "3 and 6 at 21", "1 and 10 at 25", "2 and 9 at 24"),
    home_score = c(17L, 17L, 17L, 17L), visitor_score = c(17L, 17L, home_after, home_after),
    text = c("No Huddle-Shotgun Lynch,Gabe rush middle for 4 yards gain to the UWW21 (Gallagher,Ethan).",
             "No Huddle-Shotgun Haas,Kyle pass incomplete short left to Mitchell,Najeh thrown to UWW15.",
             "Shotgun Stanton,Brian rush middle for 1 yard gain to the UWL24 (Winters,Aaron).",
             "Shotgun Klinkner,Justin pass incomplete deep middle to Vasey,Tyler thrown to UWL00."))
  teams <- data.frame(team_id = c("L", "W"), name = c("UW-La Crosse", "UW-Whitewater"), ncaa_home = c(FALSE, TRUE))
  tab <- ncaa_play_table(mk(20L), teams)
  k <- which(grepl(ncaa_added_fg_text, tab$play, fixed = TRUE))
  expect_length(k, 1L)
  expect_equal(tab$situation[k], "4th and 6 at UWW21")
  expect_true(k < which(grepl("Stanton,Brian", tab$play)))
  expect_false(any(grepl(ncaa_added_fg_text, ncaa_play_table(mk(17L), teams)$play, fixed = TRUE)))
})

test_that("ncaa_gql_scoreboard gives the layout ncaa_scoreboard_week reads", {
  contests <- list(
    list(contestId = 6461490L, startDate = "09/04/2025", gameState = "F", roundNumber = NULL,
         teams = list(
           list(isHome = FALSE, isWinner = TRUE, score = 41L, nameShort = "SUNY Brockport", seoname = "brockport", conferenceSeo = "empire-8"),
           list(isHome = TRUE, isWinner = FALSE, score = 0L, nameShort = "Buffalo St.", seoname = "buffalo-st", conferenceSeo = "empire-8"))),
    list(contestId = 1L, startDate = "09/04/2025", teams = list(list(isHome = TRUE, nameShort = "Only Home"))))
  sb <- ncaa_gql_scoreboard(contests)
  expect_length(sb$games, 1L)
  dir <- withr::local_tempdir()
  writeLines(ncaa_to_json(sb), file.path(dir, ncaa_cache_key("/scoreboard/football/d3/2025/01/all-conf")))
  withr::local_options(d3ballR.offline = TRUE, d3ballR.ncaa_cache_dir = dir)
  wk <- ncaa_scoreboard_week(2025, 1)
  expect_equal(wk$contest, "6461490")
  expect_equal(wk$date, as.Date("2025-09-04"))
  expect_equal(c(wk$away, wk$home), c("SUNY Brockport", "Buffalo St."))
  expect_equal(c(wk$away_score, wk$home_score), c(41L, 0L))
  expect_equal(wk$bracket_round, "")
  expect_equal(wk$home_conference, "empire-8")
})

test_that("ncaa_direct_request asks ncaa.com's data server and keeps data$playbyplay", {
  seen <- NULL
  reply <- list(data = list(playbyplay = list(contestId = "6461490", periods = list(list(
    periodNumber = "1", playbyplayStats = list(list(teamId = "543", plays = list(list(playText = "kickoff 62 yards")))))))))
  httr2::local_mocked_responses(function(req) {
    seen <<- req$url
    httr2::response(200, headers = "Content-Type: application/json", body = charToRaw(ncaa_to_json(reply)))
  })
  res <- ncaa_direct_request("/game/6461490/play-by-play")
  expect_equal(res$status, 200L)
  expect_equal(jsonlite::fromJSON(res$body, simplifyVector = FALSE), reply$data$playbyplay)
  q <- httr2::url_parse(seen)$query
  expect_match(q$extensions, ncaa_query_hashes[["play_by_play"]], fixed = TRUE)
  expect_equal(jsonlite::fromJSON(q$variables), list(contestId = "6461490", staticTestEnv = NULL))
})

test_that("ncaa_direct_request reports an empty game or a stale query id as HTTP 502", {
  httr2::local_mocked_responses(function(req) httr2::response(200, headers = "Content-Type: application/json",
    body = charToRaw('{"data":{"playbyplay":{"periods":[{"playbyplayStats":[{"__typename":"PlayByPlayFootball"}]}]}}}')))
  expect_equal(ncaa_direct_request("/game/1/play-by-play")$status, 502L)
  # no periods at all (the week-1 games still missing in batch 6)
  httr2::local_mocked_responses(function(req) httr2::response(200, headers = "Content-Type: application/json",
    body = charToRaw('{"data":{"playbyplay":{"contestId":6461900,"periods":[]}}}')))
  expect_equal(ncaa_direct_request("/game/6461900/play-by-play")$status, 502L)
  httr2::local_mocked_responses(function(req) httr2::response(200, headers = "Content-Type: application/json",
    body = charToRaw('{"errors":[{"message":"PersistedQueryNotFound"}]}')))
  res <- ncaa_direct_request("/game/1/scoring-summary")
  expect_equal(res$status, 502L)
  expect_match(res$why, "PersistedQueryNotFound")
})

test_that("ncaa_direct_request gets a box score with football's query, 502 without team stats", {
  seen <- NULL
  reply <- list(data = list(boxscore = list(contestId = 6462069, teamBoxscore = list(
    list(teamId = 1, teamStats = list(`__typename` = "TeamStatsFootball", firstDowns = "20"))))))
  httr2::local_mocked_responses(function(req) {
    seen <<- req$url
    httr2::response(200, headers = "Content-Type: application/json", body = charToRaw(ncaa_to_json(reply)))
  })
  res <- ncaa_direct_request("/game/6462069/boxscore")
  expect_equal(res$status, 200L)
  expect_equal(jsonlite::fromJSON(res$body, simplifyVector = FALSE), reply$data$boxscore)
  expect_match(httr2::url_parse(seen)$query$extensions, ncaa_query_hashes[["boxscore"]], fixed = TRUE)
  httr2::local_mocked_responses(function(req) httr2::response(200, headers = "Content-Type: application/json",
    body = charToRaw('{"data":{"boxscore":{"teamBoxscore":[{"teamStats":{"__typename":"TeamStatsFootball"}}]}}}')))
  expect_equal(ncaa_direct_request("/game/1/boxscore")$status, 502L)
})

test_that("a touchdown printed after its own try is moved in front of it (6529878)", {
  mk <- function(text, home, vis) data.frame(period = 4L, team_id = "1", clock = "00:00", drive_text = NA_character_,
                                             home_score = home, visitor_score = vis, text = text)
  lines <- rbind(
    mk("K.Brown pass incomplete short left to K.Sims thrown to TU20", NA, NA),
    mk("J.Runyan kick attempt good (H: T.Hancock, LS: J.Dioli)", 28L, 24L),
    mk("J.Runyan kickoff 60 yards to the HSU05 G.Powell return 8 yards to the HSU13", NA, NA),
    mk("K.Brown pass intercepted by T.Scannell at TU30 T.Scannell return 70 yards to the HSU00 TOUCHDOWN, clock 00:59", 34L, 24L),
    mk("J.Runyan kickoff 55 yards to the HSU15, out of bounds at HSU15", NA, NA)
  )
  lines <- rbind(mk("earlier play", 27L, 24L), lines)
  out <- ncaa_move_late_touchdowns(lines)
  expect_match(out$text[3], "TOUCHDOWN")
  expect_match(out$text[3], "moved up", fixed = TRUE)
  expect_match(out$text[4], "kick attempt good")
  expect_equal(out$home_score[3:4], c(33L, 34L))
  expect_equal(nrow(out), nrow(lines))

  # a try right after its touchdown is left alone
  normal <- lines[c(1, 5, 3, 4, 6), ]
  normal$home_score <- c(27L, 33L, 34L, NA, NA)
  expect_identical(ncaa_move_late_touchdowns(normal)$text, normal$text)

  # a running score that contradicts the move keeps ncaa.com's order
  bad <- lines
  bad$home_score[5] <- 31L
  expect_identical(ncaa_move_late_touchdowns(bad)$text, bad$text)
})

test_that("driveText side codes are paired with the play text's by a yardline vote (6529887)", {
  txt <- c("kickoff 53 yards to the UWRF12 D.Stokes return 24 yards to the UWRF36",
           "pass complete to B.Wesolowski caught at UWRF41, for 5 yards to the UWRF41",
           "rush middle for 19 yards gain to the CHAP40, 1ST DOWN",
           "pass complete to T.Asher for 4 yards to the CHAP36",
           "pass complete to T.Asher for 8 yards to the CHAP28, 1ST DOWN",
           "rush middle for 5 yards gain to the CHAP23")
  dt <- parse_ncaa_drive_text(c("- and - at CHA35", "1 and  at WRF36", "2 and  at WRF41",
                                "1 and  at CHA40", "2 and  at CHA36", "1 and  at CHA28"))
  spots <- stringr::str_match_all(txt, ncaa_spot_pattern)
  expect_equal(ncaa_spot_token_map(spots, dt), c(CHA = "CHAP", WRF = "UWRF"))
  # padded driveText codes are trimmed ("at   U35")
  expect_equal(parse_ncaa_drive_text("1 and 10 at   U35")$token, "U")

  # play text already in driveText's spelling: nothing to rename
  same <- stringr::str_match_all(gsub("CHAP", "CHA", gsub("UWRF", "WRF", txt)), ncaa_spot_pattern)
  expect_length(ncaa_spot_token_map(same, dt), 0)
  # no driveText tokens (the regular format): nothing to rename
  expect_length(ncaa_spot_token_map(spots, parse_ncaa_drive_text(rep("1 and 10 at 35", 6))), 0)
})

test_that("ncaa_season_games drops placeholders and second listings, and keeps ncaa.com's weeks", {
  sb <- function(contest, week, date, away, home, as, hs, br = "") data.frame(
    contest = contest, ncaa_week = week, date = as.Date(date), away = away, home = home,
    away_score = as, home_score = hs, bracket_round = br, away_conference = "", home_conference = "")
  weeks <- list(
    `2` = sb("1", 2, "2025-09-06", "Alpha", "Beta", 7L, 14L),
    `13` = sb(c("2", "3"), 13, "2025-11-22", c("Gamma", "Gamma"), c("Delta", "Delta"), 3L, 10L, c("1", "")),
    `17` = sb("4", 17, "2025-12-20", "Beta", "Delta", 21L, 28L, "5"),
    `19` = sb(c("5", "6"), 19, c("2025-01-04", "2026-01-04"), "Beta", "Delta", 24L, 14L, c("6", ""))
  )
  local_mocked_bindings(ncaa_scoreboard_week = function(season, week) weeks[[as.character(week)]])
  dir <- withr::local_tempdir()
  dates <- data.frame(season = 2025L, regular_season_end = as.Date("2025-11-15"))
  g <- ncaa_season_games(2025, weeks = c(2, 13, 17, 19), dir = dir, season_dates = dates)
  expect_equal(g$game_id, c("1", "2", "4", "6"))
  expect_equal(g$week, c(2L, 13L, 17L, 19L))
  expect_equal(g$season_type, c("regular", "postseason", "postseason", "postseason"))
  expect_equal(g$bracket_round, c("", "1", "5", "6"))  # the placeholder's round 6 is carried to contest 6
  d <- attr(g, "dropped")
  expect_equal(d$contest, c("5", "3"))
  expect_match(d$why[2], "duplicate of contest 2")
  expect_true(file.exists(file.path(dir, "2025_games.csv")))
})

test_that("placeholder_bracket_round carries a round only to one postseason game between the same teams", {
  sb <- data.frame(date = as.Date(c("2025-10-04", "2025-11-22", "2026-01-04")),
                   away = c("Beta", "Gamma", "Beta"), home = c("Delta", "Delta", "Delta"),
                   bracket_round = c("", "1", ""))
  ph <- data.frame(date = as.Date("2025-01-04"), away = "Delta", home = "Beta", bracket_round = "6")
  # the regular-season meeting (before the first tournament game) is not a candidate
  expect_equal(placeholder_bracket_round(sb, ph), c("", "1", "6"))
  # two postseason games between the same teams: ambiguous, nothing changes
  sb2 <- rbind(sb, data.frame(date = as.Date("2025-12-06"), away = "Delta", home = "Beta", bracket_round = ""))
  expect_equal(placeholder_bracket_round(sb2, ph), c("", "1", "", ""))
  # a placeholder with no round changes nothing
  expect_equal(placeholder_bracket_round(sb, transform(ph, bracket_round = "")), c("", "1", ""))
})

test_that("a series opening with a no-play foul keeps its line to gain (tournament format, 6529890)", {
  lines <- data.frame(
    period = 1L,
    team_id = c("1", "1", "2", "2", "2", "2"),
    clock = NA_character_,
    drive_text = c("3 and  at SAL30", "4 and  at SAL25", "1 and  at EC28", "1 and  at EC23", "2 and  at EC24", "3 and  at EC34"),
    home_score = 0L, visitor_score = 0L,
    text = c("N.Christenson rush for 5 yards loss to the SAL25.",
             "N.Christenson punt 47 yards to the EC 28",
             "PENALTY EC False Start (D.Sydney) 5 yards from EC 28 to EC 23. NO PLAY",
             "B.Metayer rush middle for 1 yard gain to the EC 24",
             "S.Lynch pass complete short middle to J.Carrara caught at EC 28, for 10 yards to the EC 34",
             "S.Lynch pass complete short right to J.Little caught at EC 40, for 9 yards to the EC 43, 1ST DOWN"))
  teams <- data.frame(team_id = c("1", "2"), name = c("Salisbury", "Endicott"), ncaa_home = c(TRUE, FALSE))
  tab <- ncaa_play_table(lines, teams)
  sit <- tab$situation[match(lines$text[3:6], tab$play)]
  # the line to gain is the EC38, from the 1st and 10 at the EC28 the foul replays
  expect_equal(sit, c("1st and 10 at EC28", "1st and 15 at EC23", "2nd and 14 at EC24", "3rd and 4 at EC34"))
  # a line that is only a penalty, without "NO PLAY", is no snap either (6529853)
  lines$text[3] <- "PENALTY EC Holding (D.Sydney) 5 yards from EC 28 to EC 23"
  tab <- ncaa_play_table(lines, teams)
  expect_equal(tab$situation[match(lines$text[4], tab$play)], "1st and 15 at EC23")
})
