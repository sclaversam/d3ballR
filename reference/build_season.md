# Build a season's play-by-play from ncaa.com

Scrapes ncaa.com and builds the play-by-play yourself: a whole season,
or the games involving some teams. For seasons already released,
[`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md)
gives the same table without scraping.

## Usage

``` r
build_season(
  season,
  teams = NULL,
  conference = NULL,
  max_requests = Inf,
  delay = 6,
  out_dir = NULL,
  check_dir = NULL
)
```

## Arguments

- season:

  Season year (the fall it starts in: 2025 for 2025-26).

- teams:

  Team names to filter to, as ncaa.com spells them ("Carnegie Mellon",
  "Trinity (TX)"; see
  [`load_d3_games()`](https://sclaversam.github.io/d3ballR/reference/load_d3_games.md)),
  or NULL.

- conference:

  Conferences to filter to, by name or code ("Centennial Conference" or
  "CC"): every game of their teams, as in
  [`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md).
  With `teams` too, games matching either; with neither, every game.

- max_requests:

  Maximum new requests to ncaa.com in this call.

- delay:

  Seconds between requests (at least 6 is polite).

- out_dir:

  Folder to also write one CSV per game to, or NULL for none. Games
  already in it are rebuilt too.

- check_dir:

  Folder to write the validation reports to (`build_report.md`,
  `score_reconciliation.csv`, ...), or NULL for none.

## Value

A tibble, one row per play (see
[`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md)).
Games that could not be fetched or built are left out, with a message.

## Details

The games come from ncaa.com's Division III scoreboards (one request per
week). With `teams`, only games involving one of them are built: all
their games, including non-conference and playoff games. Each game's
play-by-play is then requested from ncaa.com and built with the same
rules as the released data (68 columns; see the schema in the package's
GitHub repository, `docs/schema.md`).

**Requests are cached, throttled and capped.** Every response is saved
(by default in `tools::R_user_dir("d3ballR", "cache")`; see the
`d3ballR.dir` option) and never requested again, so a second call is
quick and an interrupted call continues where it stopped. Requests are
`delay` seconds apart: one team's season is about 35 requests (about 4
minutes), a whole season about 1,300 (about 2 hours). A game ncaa.com
has no play-by-play for yet is skipped and reported as pending.

Only the 2025 season has been validated. Other seasons run with the same
rules, but ncaa.com's files vary by host school, so check the result
(with `check_dir`, the score reconciliation shows any game whose plays
don't add up to its final score).

In the d3ballR repository: steps are
[`prefetch_ncaa_games()`](https://sclaversam.github.io/d3ballR/reference/prefetch_ncaa_games.md),
[`ncaa_conference_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_conference_table.md),
[`build_all_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_all_pbp.md),
[`write_build_report()`](https://sclaversam.github.io/d3ballR/reference/write_build_report.md)
and
[`write_first_down_report()`](https://sclaversam.github.io/d3ballR/reference/write_first_down_report.md);
the few games ncaa.com can't give are built from stats.ncaa.org pages
saved by hand
([`stats_ncaa_games()`](https://sclaversam.github.io/d3ballR/reference/stats_ncaa_games.md)).

## Examples

``` r
if (FALSE) { # \dontrun{
cmu <- build_season(2025, teams = "Carnegie Mellon")
cc <- build_season(2025, conference = "CC")  # about 60 requests
} # }
```
