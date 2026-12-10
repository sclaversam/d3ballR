# Build one game from a saved stats.ncaa.org page, ready for [`build_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_pbp.md)

The stats.ncaa.org counterpart of
[`fetch_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_game.md):
the page is read with
[`stats_ncaa_lines()`](https://sclaversam.github.io/d3ballR/reference/stats_ncaa_lines.md)
and rebuilt with
[`ncaa_play_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_play_table.md).
Home and away follow the game list; the page's two teams are matched to
them by name (then the order on the page: away first). The final score
is the game list's, else the page's.

## Usage

``` r
fetch_stats_ncaa_game(game_id, file, index)
```

## Arguments

- game_id:

  Our game id (the ncaa.com contest id).

- file:

  The saved page.

- index:

  The game list
  ([`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).

## Value

A list like
[`fetch_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_game.md)'s,
with `source = "stats.ncaa.org"`.
