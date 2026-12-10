# Write a season's build report

`{check_dir}/build_report.md`: scope, how many games are built / pending
(not fetched yet) / failed (fetched but did not parse), the score
reconciliation (every game's points by team vs the final), the games
built from stats.ncaa.org, and the unclassified rows. Also writes each
game's conference columns to `conference_check.csv`. Per-game detail is
in `score_reconciliation.csv` and `build_failures.csv`.

## Usage

``` r
write_build_report(
  season,
  teams,
  games,
  built,
  conf,
  check_dir,
  out_dir = NULL,
  stats_games = character()
)
```

## Arguments

- season:

  Season year.

- teams:

  Filter used, or NULL.

- games:

  Game-list rows in scope.

- built:

  Output of
  [`build_all_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_all_pbp.md).

- conf:

  Output of
  [`ncaa_conference_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_conference_table.md).

- check_dir:

  Report directory.

- out_dir:

  Where the per-game CSVs are (named in the report), or NULL.

- stats_games:

  Output of
  [`stats_ncaa_games()`](https://sclaversam.github.io/d3ballR/reference/stats_ncaa_games.md).
