# One week of the ncaa.com Division III football scoreboard

One week of the ncaa.com Division III football scoreboard

## Usage

``` r
ncaa_scoreboard_week(season, week)
```

## Arguments

- season:

  Season year.

- week:

  ncaa.com week number (1, 2, ...). ncaa.com numbers weeks its own way:
  week 1 is the first scoreboard of the season and the count runs
  through the postseason (see
  [`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).

## Value

A data frame, one row per game: `contest` (ncaa.com contest id),
`ncaa_week`, `date`, `away`, `home` (ncaa.com short names),
`away_score`, `home_score` (integer, NA when ncaa.com shows none),
`bracket_round` (non-empty for NCAA tournament games).
