test_that("d3_root: the option, else the source folder, else R's user cache", {
  withr::local_options(d3ballR.dir = "/some/where")
  expect_equal(d3_root(), "/some/where")
  expect_equal(d3_dir("data-raw", "ncaa"), file.path("/some/where", "data-raw", "ncaa"))

  withr::local_options(d3ballR.dir = NULL)
  src <- withr::local_tempdir()
  writeLines(c("Package: d3ballR", "Version: 0.1.0"), file.path(src, "DESCRIPTION"))
  withr::with_dir(src, expect_equal(d3_root(), "."))
  other <- withr::local_tempdir()
  withr::with_dir(other, expect_equal(d3_root(), tools::R_user_dir("d3ballR", "cache")))
})

test_that("check_team_names passes known names and suggests close ones", {
  known <- c("Carnegie Mellon", "Trinity (TX)", "Trinity (CT)", "Case Western Reserve")
  expect_true(check_team_names("Carnegie Mellon", known))
  expect_error(check_team_names("Carnegie Melon", known), "did you mean \"Carnegie Mellon\"")
  expect_error(check_team_names("Trinity", known), "Trinity \\(CT\\)")
  expect_error(check_team_names("Nowhere State", known), "No games for: \"Nowhere State\"\\. ")
})

test_that("load_d3_games: the shipped 2025 list, with conferences and integer rounds", {
  withr::local_options(d3ballR.dir = withr::local_tempdir())  # no built copy, so the shipped one
  g <- load_d3_games(2025)
  expect_s3_class(g, "tbl_df")
  expect_equal(nrow(g), 1263)
  expect_type(g$game_id, "character")
  expect_equal(as.vector(table(g$bracket_round)), c(8, 16, 8, 4, 2, 1))
  stagg <- g[g$bracket_round %in% 6, ]
  expect_equal(stagg$game_id, "6534822")
  cmu <- g[g$home == "Carnegie Mellon", ]
  expect_true(all(cmu$home_team_conference == "Centennial Conference"))
  expect_error(load_d3_games(1999), "isn't released yet")
})

test_that("release_file downloads once, then reads the saved copy; 404 says to build", {
  cache <- withr::local_tempdir()
  local_mocked_bindings(R_user_dir = function(...) cache, .package = "tools")
  calls <- 0L
  httr2::local_mocked_responses(function(req) {
    calls <<- calls + 1L
    if (grepl("pbp_2025", req$url)) httr2::response(200, body = charToRaw("data")) else httr2::response(404)
  })
  f <- suppressMessages(release_file("pbp_2025.rds", 2025))
  expect_equal(readBin(f, "raw", 10), charToRaw("data"))
  suppressMessages(release_file("pbp_2025.rds", 2025))
  expect_equal(calls, 1L)
  suppressMessages(release_file("pbp_2025.rds", 2025, refresh = TRUE))
  expect_equal(calls, 2L)
  expect_error(suppressMessages(release_file("pbp_1999.rds", 1999)), "Build it with build_season\\(1999\\)")
})

test_that("conference filter: name or code, every game of the conference's teams", {
  expect_equal(match_conferences(c("CC", "centennial conference")), "Centennial Conference")
  expect_error(match_conferences("Centenial Conference"), "did you mean \"Centennial Conference\"")
  expect_error(match_conferences("XYZ"), "Use a name or code from: .*CC")
  withr::local_options(d3ballR.dir = withr::local_tempdir())
  cc <- load_d3_games(2025, conference = "CC")
  expect_equal(nrow(cc), 60)
  expect_true(all(cc$home_team_conference %in% "Centennial Conference" | cc$away_team_conference %in% "Centennial Conference"))
  # with teams too: either
  both <- load_d3_games(2025, teams = "Carnegie Mellon", conference = "CC")
  expect_true(all(cc$game_id %in% both$game_id))
  expect_true(any(both$home == "Carnegie Mellon" | both$away == "Carnegie Mellon"))
  expect_equal(nrow(load_d3_games(2025)), 1263)
  g <- data.frame(home = c("A", "B"), away = c("C", "D"), home_team_conference = c("Centennial Conference", NA),
                  away_team_conference = NA)
  expect_equal(keep_games(g, conference = "CC"), c(TRUE, FALSE))
  expect_equal(keep_games(g, teams = "D", conference = "CC"), c(TRUE, TRUE))
  expect_error(keep_games(g, conference = "MAC"), "No games for: \"Middle Atlantic")
})

test_that("load_d3_pbp filters by conference on the play-by-play's own columns", {
  f <- withr::local_tempfile(fileext = ".rds")
  saveRDS(data.frame(game_id = c("1", "1", "2"), home = c("A", "A", "B"), away = c("C", "C", "D"),
                     home_team_conference = c("Centennial Conference", "Centennial Conference", "Middle Atlantic Conference"),
                     away_team_conference = NA_character_), f)
  local_mocked_bindings(release_file = function(...) f)
  expect_equal(unique(load_d3_pbp(2025, conference = "CC")$game_id), "1")
  expect_equal(nrow(load_d3_pbp(2025, conference = c("CC", "MAC"))), 3)
  expect_equal(unique(load_d3_pbp(2025, teams = "D", conference = "CC")$game_id), c("1", "2"))
})

test_that("load_d3_games() marks conference games like the play-by-play does", {
  cc <- load_d3_games(2025, conference = "CC")
  expect_type(cc$conference_game, "logical")
  expect_false(anyNA(cc$conference_game))
  both <- cc$home_team_conference == "Centennial Conference" & cc$away_team_conference %in% "Centennial Conference"
  expect_equal(cc$conference_game, both & cc$season_type == "regular")
})

test_that("load_d3_games() has a winner: the team with more points, 'tie', or NA with no score", {
  g <- load_d3_games(2025)
  expect_equal(g$winner[g$home_score > g$away_score & !is.na(g$home_score)],
               g$home[g$home_score > g$away_score & !is.na(g$home_score)])
  expect_equal(g$winner[g$away_score > g$home_score & !is.na(g$away_score)],
               g$away[g$away_score > g$home_score & !is.na(g$away_score)])
  # 2025's one tie: CWRU at Rowan, called for weather and declared 17-17
  expect_equal(g$game_id[g$winner %in% "tie"], "6496410")
  expect_true(all(is.na(g$winner) == (is.na(g$home_score) | is.na(g$away_score))))
})

test_that("the 2025 game list has every final, those ncaa.com's scoreboard lacks from stats.ncaa.org pages", {
  g <- load_d3_games(2025)
  expect_false(anyNA(g$home_score))
  expect_false(anyNA(g$away_score))
  moravian <- g[g$game_id == "6461900", ]  # Moravian at Muhlenberg: no score on ncaa.com
  expect_equal(c(moravian$away_score, moravian$home_score), c(19L, 38L))
})

test_that("fill_game_list_scores() fills only missing scores, only from stats.ncaa.org builds", {
  games <- data.frame(game_id = c("1", "2", "3"), home = c("A", "C", "E"), away = c("B", "D", "F"),
                      home_score = c(NA, 10L, NA), away_score = c(NA, 7L, NA))
  g1 <- structure(list(), finals = c(B = 14L, A = 21L))
  g2 <- structure(list(), finals = c(D = 99L, C = 99L))
  g3 <- structure(list(), finals = c(F = 3L, E = 0L))
  out <- fill_game_list_scores(games, list(`1` = g1, `2` = g2, `3` = g3), page_ids = c("1", "2"))
  expect_equal(out$home_score, c(21L, 10L, NA))  # game 2 keeps the scoreboard's score
  expect_equal(out$away_score, c(14L, 7L, NA))   # game 3 isn't from a page: left NA
})

test_that("latest_season() is the newest season shipped, and the loaders default to it", {
  expect_equal(latest_season(), 2025L)
  expect_equal(formals(load_d3_games)$seasons, quote(latest_season()))
  expect_equal(formals(load_d3_teams)$seasons, quote(latest_season()))
})

test_that("load_d3_teams(): every team in the game list, once per season, with its conference", {
  t <- load_d3_teams(2025)
  g <- load_d3_games(2025)
  expect_named(t, c("season", "team", "conference", "conference_code", "d3", "ncaa_conference_tag"))
  expect_setequal(t$team, unique(c(g$home, g$away)))
  expect_false(anyDuplicated(paste(t$season, t$team)) > 0)
  cmu <- t[t$team == "Carnegie Mellon", ]
  expect_equal(c(cmu$conference, cmu$conference_code), c("Centennial Conference", "CC"))
  # non-D3 opponents are in, with no conference and ncaa.com's tag kept
  buffalo <- t[t$team == "Buffalo", ]
  expect_true(is.na(buffalo$conference))
  expect_equal(buffalo$ncaa_conference_tag, "mac")
  cc <- load_d3_teams(2025, conference = "CC")
  expect_equal(nrow(cc), 8L)
  expect_true(all(cc$conference_code == "CC"))
  expect_error(load_d3_teams(2025, conference = "Centenial"), "did you mean")
})

test_that("load_d3_conferences(): each D3 conference once, with its team count", {
  k <- load_d3_conferences(2025)
  t <- load_d3_teams(2025)
  expect_named(k, c("season", "conference", "conference_code", "n_teams"))
  expect_false(anyNA(k$conference))
  expect_equal(sum(k$n_teams), sum(!is.na(t$conference)))
  expect_equal(k$n_teams[k$conference_code == "CC"], 8L)
  # every code it lists works as conference =
  expect_silent(match_conferences(k$conference_code))
})

test_that("load_d3_teams()$d3: conference teams and checked teams are D3, tagged non-D3 teams aren't, none unknown in 2025", {
  t <- load_d3_teams(2025)
  expect_type(t$d3, "logical")
  expect_false(anyNA(t$d3))
  expect_true(all(t$d3[!is.na(t$conference)]))
  expect_true(t$d3[t$team == "Keystone"])    # diii-independent
  expect_false(t$d3[t$team == "Buffalo"])    # MAC, Division I
  expect_true(t$d3[t$team == "Anna Maria"])  # untagged, checked: NCAA D3
  expect_false(t$d3[t$team == "Madonna"])    # untagged, checked: NAIA
  expect_equal(sum(!t$d3), 39L)  # 41 without a D3 conference, less Keystone and Anna Maria
  # every team in the checked list is one ncaa.com left untagged that season
  checked <- utils::read.csv(d3_extdata("team_divisions.csv"))
  untagged <- t[is.na(t$ncaa_conference_tag), ]
  expect_setequal(paste(checked$season, checked$team), paste(untagged$season, untagged$team))
  expect_false(anyNA(checked$source))
})

test_that("team_is_d3() is NA for an untagged team nobody has checked", {
  expect_true(is.na(team_is_d3(2099L, "Nowhere St.", NA_character_, NA_character_)))
})
