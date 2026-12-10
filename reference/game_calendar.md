# Look a game up in its game list

Returns `season`, `game_date` (ISO), `week`, `season_type` for the game.
If the game isn't in the list (or no list is given), falls back to the
game's own date and
[`classify_season_type()`](https://sclaversam.github.io/d3ballR/reference/classify_season_type.md),
with `week` NA (the week is ncaa.com's scoreboard week, which only the
game list has), and logs a message saying so.

## Usage

``` r
game_calendar(game, index, season_dates)
```

## Arguments

- game:

  A game read by
  [`fetch_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_game.md)
  or
  [`fetch_stats_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_stats_ncaa_game.md).

- index:

  The game list
  ([`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)),
  or NULL.

- season_dates:

  Output of
  [`read_season_dates()`](https://sclaversam.github.io/d3ballR/reference/read_season_dates.md).

## Value

A list: `list_home`, `list_away` (the game list's spelling, else the
game's), `season`, `game_date`, `week`, `season_type`, `week_source`
("index" or "date fallback").
