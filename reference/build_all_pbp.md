# Build and write every game's play-by-play table

Usually called by
[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md).
Writes one CSV per game to `{out_dir}/{game_id}.csv`, a per-game summary
to `{check_dir}/pbp_row_counts.csv` (row count, final score, parsed
points per team, `score_reconciled`), and the validation reports to
`check_dir` (see
[`write_pbp_checks()`](https://sclaversam.github.io/d3ballR/reference/write_pbp_checks.md)),
plus `score_reconciliation.csv` and `build_failures.csv`. A game that
fails to build is logged in `build_failures.csv` and skipped, so one bad
game doesn't stop the batch. Prints the per-game counts.

## Usage

``` r
build_all_pbp(
  game_ids,
  out_dir,
  check_dir,
  conf = NULL,
  loader,
  season,
  index = NULL
)
```

## Arguments

- game_ids:

  Game ids (one season).

- out_dir:

  Directory to write per-game CSVs into, or NULL for none.

- check_dir:

  Directory for the validation reports.

- conf:

  Conference data from
  [`ncaa_conference_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_conference_table.md),
  or NULL.

- loader:

  A function taking a game id and returning the game read
  ([`fetch_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_game.md)
  or
  [`fetch_stats_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_stats_ncaa_game.md)).

- season:

  The games' season.

- index:

  The season's game list
  ([`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).

## Value

Invisibly, a named list of the per-game tibbles (by `game_id`).
