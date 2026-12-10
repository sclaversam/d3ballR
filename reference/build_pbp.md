# Build one game's play-by-play table

Works for any game. Keeps the five event types (`play`, `kickoff`,
`extra_point`, `two_point`, `penalty_no_play`), after using the dropped
administrative rows to derive `period`, `pos_team`, the kickoff teams,
and the clock. `season`, `game_date`, `week` and `season_type` come from
the game list (see
[`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).
See `R/classify.R` and `R/parse_play_type.R` for the upstream row_type /
play_type classification this builds on.

## Usage

``` r
build_pbp(game, index = NULL, season_dates = NULL, conf = NULL)
```

## Arguments

- game:

  A game already read: a list with `game_id`, `season`, `teams`,
  `finals`, `matchup`, `header_date` and `plays` (the (situation, play)
  table), from
  [`fetch_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_game.md)
  or
  [`fetch_stats_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_stats_ncaa_game.md).

- index:

  The game list for the game's season
  ([`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).
  If NULL, or the game isn't in it, `week` is NA (logged) (see
  [`game_calendar()`](https://sclaversam.github.io/d3ballR/reference/game_calendar.md)).

- season_dates:

  Season-dates table; if NULL,
  [`ensure_season_dates()`](https://sclaversam.github.io/d3ballR/reference/ensure_season_dates.md)
  for the game's season (adds it from Wikipedia if missing).

- conf:

  Conference data from
  [`ncaa_conference_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_conference_table.md);
  if NULL, the conference columns are NA.

## Value

A tibble, one row per kept play, with the columns in `pbp_columns`.
Attributes, for the validation reports and change log: `week_source`
("index" or "date fallback"), `unclassified` (rows the classifier put in
its unknown `other` bucket; should be NULL), `shared_conference` (both
teams in one conference), `finals` (final scores by canonical team
name), `kickoffs` (the per-kickoff possession decisions from
[`assign_kickoffs()`](https://sclaversam.github.io/d3ballR/reference/assign_kickoffs.md)),
`score_checks` (each score line vs the parsed points), `first_down_text`
(the text-only first-down flags), and `next_snap` (row index of the next
scrimmage snap in the half), `clock_discards` (stated clocks dropped as
inconsistent).
