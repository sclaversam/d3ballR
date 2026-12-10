#' Load pre-built Division III play-by-play
#'
#' Downloads the released play-by-play for one or more seasons: every game
#' on ncaa.com's Division III scoreboards, regular season through the Stagg
#' Bowl, one row per play. The file is downloaded once (about 6 MB a
#' season) and kept in `tools::R_user_dir("d3ballR", "cache")`, so later
#' calls read it from disk.
#'
#' The 68 columns follow cfbfastR's names where an equivalent exists.
#' Each is defined in `docs/schema.md` in the package's GitHub repository.
#' Two to know about:
#' - `situation_suspect`: TRUE where ncaa.com's down, distance or spot
#'   contradicts the plays before it (a skipped down, a missing line). The
#'   printed values are kept; leave these rows out when grouping by down
#'   or distance.
#' - `situation` and `play_text`: ncaa.com's raw text, so every derived
#'   value can be checked against its source.
#'
#' @param seasons Season years (the fall the season starts in). Released so
#'   far: 2025. Default: the latest released season.
#' @param teams Team names to keep games of, as ncaa.com spells them
#'   ("Carnegie Mellon", "Trinity (TX)"; see [load_d3_games()]), or NULL.
#' @param conference Conferences to keep games of, by name or code
#'   ("Centennial Conference" or "CC"; see `inst/extdata/conference_names.csv`),
#'   or NULL. Every game involving a team of the conference is kept,
#'   non-conference and playoff games included; `conference_game` picks out
#'   the conference games. With `teams` too, games matching either are kept.
#'   With neither, every game.
#' @param refresh Download again even if a copy is saved (to pick up a
#'   corrected release).
#' @return A tibble, one row per play.
#' @examples
#' \dontrun{
#' pbp <- load_d3_pbp(2025)
#' cmu <- load_d3_pbp(2025, teams = "Carnegie Mellon")
#' cc <- load_d3_pbp(2025, conference = "CC")
#' cc[cc$conference_game, ]  # Centennial conference games only
#' }
#' @export
load_d3_pbp <- function(seasons = latest_season(), teams = NULL, conference = NULL, refresh = FALSE) {
  pbp <- tibble::as_tibble(dplyr::bind_rows(lapply(seasons, function(s) readRDS(release_file(paste0("pbp_", s, ".rds"), s, refresh)))))
  pbp[keep_games(pbp, teams, conference), , drop = FALSE]
}

#' Load a season's Division III game list
#'
#' One row per game on ncaa.com's Division III scoreboards, with the
#' teams' conferences. Use it to find a game's `game_id`, a team's exact
#' name or a game's result, or to pick games (a conference's, the
#' playoffs) before loading their plays. For results, use this table rather
#' than the play-by-play: a game called early can have an agreed final its
#' plays don't add up to. Released seasons ship with the package; a season built
#' with [build_season()] is read from where that saved it.
#'
#' @param seasons Season years. Default: the latest released season.
#' @param teams,conference Keep only the games of these teams or of these
#'   conferences' teams, as in [load_d3_pbp()]; NULL for every game.
#' @return A tibble: `game_id` (ncaa.com's contest id), `season`,
#'   `game_date`, `week` (ncaa.com's scoreboard week), `season_type`
#'   ("regular" or "postseason"), `bracket_round` (NCAA tournament round,
#'   1 for the first; NA otherwise), `home`, `away`, `home_score`,
#'   `away_score` (the final: ncaa.com's scoreboard, or for a game it shows
#'   no score for, the stats.ncaa.org page the game was built from),
#'   `winner` (the winning team's name, "tie", or NA with no score; 2025's
#'   one tie is CWRU at Rowan, called for weather), `home_team_conference`,
#'   `away_team_conference` (NA for
#'   non-D3 teams and independents), `conference_game` (TRUE for a
#'   regular-season game between two teams of the same conference).
#' @examples
#' games <- load_d3_games(2025)
#' games[games$bracket_round %in% 6, ]  # the Stagg Bowl
#' cc <- load_d3_games(2025, conference = "CC")  # every Centennial team's games
#' cc[cc$conference_game, ]  # just the Centennial conference games
#' @export
load_d3_games <- function(seasons = latest_season(), teams = NULL, conference = NULL) {
  g <- dplyr::bind_rows(lapply(seasons, function(s) {
    g <- utils::read.csv(game_list_file(s, "games"), colClasses = c(game_id = "character"), na.strings = "")
    conf <- utils::read.csv(game_list_file(s, "conferences"), na.strings = "")
    g$bracket_round <- suppressWarnings(as.integer(g$bracket_round))
    g$home_team_conference <- conf$conference[match(g$home, conf$team)]
    g$away_team_conference <- conf$conference[match(g$away, conf$team)]
    g$conference_game <- g$season_type == "regular" &
      dplyr::coalesce(g$home_team_conference == g$away_team_conference, FALSE)
    g$winner <- dplyr::case_when(g$home_score > g$away_score ~ g$home,
                                 g$away_score > g$home_score ~ g$away,
                                 g$home_score == g$away_score ~ "tie",
                                 TRUE ~ NA_character_)
    tibble::as_tibble(g[, c("game_id", "season", "game_date", "week", "season_type", "bracket_round",
                            "home", "away", "home_score", "away_score", "winner",
                            "home_team_conference", "away_team_conference", "conference_game")])
  }))
  g[keep_games(g, teams, conference), , drop = FALSE]
}

#' Which games to keep for a `teams` / `conference` filter
#'
#' A game is kept when one of its teams is in `teams`, or one of its teams'
#' conferences is in `conference` (meaning "every game of the conference's
#' teams", decided by Sam, 2026-11-28). With neither, every game. Unknown
#' team or conference names stop with suggestions ([check_team_names()],
#' [match_conferences()]).
#'
#' @param games A data frame with `home`, `away`, `home_team_conference`,
#'   `away_team_conference` (the game list, or play-by-play).
#' @param teams Team names, or NULL.
#' @param conference Conference names or codes, or NULL.
#' @return Logical vector, one per row.
#' @keywords internal
keep_games <- function(games, teams = NULL, conference = NULL) {
  if (is.null(teams) && is.null(conference)) return(rep(TRUE, nrow(games)))
  keep <- rep(FALSE, nrow(games))
  if (!is.null(teams)) {
    check_team_names(teams, c(games$home, games$away))
    keep <- keep | games$home %in% teams | games$away %in% teams
  }
  if (!is.null(conference)) {
    full <- match_conferences(conference)
    in_conf <- games$home_team_conference %in% full | games$away_team_conference %in% full
    none <- full[!full %in% c(games$home_team_conference, games$away_team_conference)]
    if (length(none)) stop("No games for: ", paste0("\"", none, "\"", collapse = ", "), ".", call. = FALSE)
    keep <- keep | in_conf
  }
  keep
}

#' Turn conference names or codes into full conference names
#'
#' Accepts the name ("Centennial Conference") or the code ("CC"), any
#' capitalisation, from `inst/extdata/conference_names.csv`.
#'
#' @param conference Character vector of names or codes.
#' @return The full names, as in the `home_team_conference` /
#'   `away_team_conference` columns.
#' @keywords internal
match_conferences <- function(conference) {
  tab <- utils::read.csv(d3_extdata("conference_names.csv"), na.strings = "")
  tab <- unique(tab[!is.na(tab$conference), c("conference", "conference_code")])
  hit <- dplyr::coalesce(match(tolower(conference), tolower(tab$conference)),
                         match(tolower(conference), tolower(tab$conference_code)))
  bad <- conference[is.na(hit)]
  if (length(bad)) {
    hints <- vapply(bad, function(b) {
      close <- tab$conference[agrepl(b, tab$conference, ignore.case = TRUE, max.distance = 0.2) |
                                grepl(tolower(b), tolower(tab$conference), fixed = TRUE)]
      if (length(close)) paste0(" (did you mean ", paste0("\"", utils::head(close, 4), "\"", collapse = ", "), "?)") else ""
    }, character(1))
    stop("Unknown conference: ", paste0("\"", bad, "\"", hints, collapse = "; "),
         ". Use a name or code from: ", paste(sort(tab$conference_code), collapse = ", "), ".", call. = FALSE)
  }
  unique(tab$conference[hit])
}

#' Look up team names and conferences
#'
#' One row per team per season: every team in that season's game list,
#' with its conference. Use it to find the exact spelling `teams =` needs
#' ("Trinity (TX)", "Chris. Newport") or a team's conference. Seasons are
#' kept apart, so a team that changes conference has one row per season.
#'
#' The teams are those in the Division III data, which includes D3 teams'
#' non-D3 opponents (Buffalo, Bucknell, NAIA schools). Their `conference`
#' is NA, as it is for D3 independents; `d3` says which teams are Division
#' III. It comes from ncaa.com's conference tag where there is one (a D3
#' conference or "diii-independent" is D3; a D-I or D-II conference is
#' not), and otherwise from `inst/extdata/team_divisions.csv`, where each
#' untagged team was checked by hand with its source (2025: 20 teams, one
#' of them D3). A season whose untagged teams haven't been checked yet
#' has NA there.
#'
#' @param seasons Season years. Default: the latest released season.
#' @param conference Keep only these conferences' teams, by name or code
#'   ("Centennial Conference" or "CC"), or NULL for every team.
#' @return A tibble: `season`, `team` (ncaa.com's short name, as `teams =`
#'   takes it), `conference`, `conference_code` (NA with no D3 conference),
#'   `d3` (TRUE for a Division III team), `ncaa_conference_tag` (ncaa.com's
#'   tag: "centennial", "diii-independent",
#'   a D-I or D-II conference such as "nec", or NA with no tag).
#' @examples
#' teams <- load_d3_teams()
#' teams[teams$team == "Carnegie Mellon", ]
#' load_d3_teams(conference = "CC")  # the Centennial's teams
#' teams[!teams$d3, ]                 # the non-D3 opponents
#' @export
load_d3_teams <- function(seasons = latest_season(), conference = NULL) {
  out <- dplyr::bind_rows(lapply(seasons, function(s) {
    t <- utils::read.csv(game_list_file(s, "conferences"), na.strings = "")
    t$season <- as.integer(t$season)
    t$ncaa_conference_tag <- t$ncaa_conference
    t$d3 <- team_is_d3(t$season, t$team, t$conference, t$ncaa_conference_tag)
    t <- t[order(is.na(t$conference_code), t$conference_code, t$team), ]
    tibble::as_tibble(t[, c("season", "team", "conference", "conference_code", "d3", "ncaa_conference_tag")])
  }))
  if (!is.null(conference)) out <- out[out$conference %in% match_conferences(conference), , drop = FALSE]
  out
}

#' Which teams are Division III
#'
#' A team in a D3 conference, or tagged "diii-independent" by ncaa.com, is
#' D3; a team ncaa.com tags with any other conference (a D-I or D-II one)
#' is not. A team with no tag is looked up in
#' `inst/extdata/team_divisions.csv`, which records each one checked by
#' hand with its affiliation and source; one not listed there is NA.
#'
#' @param season,team,conference,tag Equal-length vectors from the
#'   conference table (`tag` is ncaa.com's conference tag).
#' @return Logical vector: TRUE for D3, FALSE for not, NA when unknown.
#' @keywords internal
team_is_d3 <- function(season, team, conference, tag) {
  checked <- utils::read.csv(d3_extdata("team_divisions.csv"), na.strings = "")
  hit <- match(paste(season, team), paste(checked$season, checked$team))
  dplyr::case_when(!is.na(conference) ~ TRUE,
                   tag %in% "diii-independent" ~ TRUE,
                   !is.na(tag) ~ FALSE,
                   TRUE ~ as.logical(checked$d3[hit]))
}

#' List the conferences
#'
#' One row per Division III conference per season, with its number of
#' teams: the names and codes `conference =` takes in [load_d3_pbp()],
#' [load_d3_games()], [load_d3_teams()] and [build_season()]. Teams with no
#' D3 conference (independents, non-D3 opponents) aren't counted.
#'
#' @param seasons Season years. Default: the latest released season.
#' @return A tibble: `season`, `conference`, `conference_code`, `n_teams`.
#' @examples
#' load_d3_conferences()
#' @export
load_d3_conferences <- function(seasons = latest_season()) {
  t <- load_d3_teams(seasons)
  t <- t[!is.na(t$conference), ]
  out <- unique(t[, c("season", "conference", "conference_code")])
  out$n_teams <- vapply(seq_len(nrow(out)), function(i) {
    sum(t$season == out$season[i] & t$conference == out$conference[i])
  }, integer(1))
  out[order(out$season, out$conference), , drop = FALSE]
}

#' The latest released season
#'
#' The newest season whose game list ships with the package
#' (`inst/extdata/games/{season}_games.csv`), so the loaders' default
#' follows the data: releasing a new season changes it without editing
#' code.
#'
#' @return Integer season year.
#' @keywords internal
latest_season <- function() {
  files <- list.files(system.file("extdata", "games", package = "d3ballR"), pattern = "^[0-9]{4}_games\\.csv$")
  if (!length(files)) stop("No released seasons found in the package.", call. = FALSE)
  max(as.integer(substr(files, 1, 4)))
}

#' Where a season's game list or conference table is
#'
#' A copy built by [build_season()] (`data-raw/ncaa/` under [d3_root()])
#' if there is one, since it is the newest; else the copy shipped in
#' `inst/extdata/games/`.
#'
#' @param season Season year.
#' @param what "games" or "conferences".
#' @keywords internal
game_list_file <- function(season, what) {
  name <- paste0(season, "_", what, ".csv")
  built <- d3_dir("data-raw", "ncaa", name)
  if (file.exists(built)) return(built)
  shipped <- system.file("extdata", "games", name, package = "d3ballR")
  if (nzchar(shipped)) return(shipped)
  stop("No ", season, " game list: it isn't released yet. Build it with build_season(", season, ").", call. = FALSE)
}

#' Download a released data file (once) and return its local path
#'
#' Files are assets of the d3ballR GitHub release `pbp_data`
#' (`getOption("d3ballR.release_url")` overrides the address) and are kept
#' in `tools::R_user_dir("d3ballR", "cache")/release/`.
#'
#' @param name File name ("pbp_2025.rds").
#' @param season Season, for the error message.
#' @param refresh Download even if saved.
#' @keywords internal
release_file <- function(name, season, refresh = FALSE) {
  dir <- file.path(tools::R_user_dir("d3ballR", "cache"), "release")
  f <- file.path(dir, name)
  if (file.exists(f) && !refresh) return(f)
  base <- getOption("d3ballR.release_url", "https://github.com/sclaversam/d3ballR/releases/download/pbp_data")
  message("Downloading ", name, " ...")
  resp <- tryCatch(
    httr2::request(paste0(base, "/", name)) |>
      httr2::req_user_agent("d3ballR") |>
      httr2::req_error(is_error = function(r) FALSE) |>
      httr2::req_timeout(300) |>
      httr2::req_perform(),
    error = function(e) stop("Couldn't download ", name, ": ", conditionMessage(e), call. = FALSE))
  status <- httr2::resp_status(resp)
  if (status == 404) {
    stop("No pre-built play-by-play for ", season, ". Build it with build_season(", season, ").", call. = FALSE)
  }
  if (status != 200) stop("Couldn't download ", name, ": HTTP ", status, call. = FALSE)
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  tmp <- tempfile(tmpdir = dir)
  writeBin(httr2::resp_body_raw(resp), tmp)
  file.rename(tmp, f)
  f
}
