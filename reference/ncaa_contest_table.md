# The contest table for a game list from [`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)

[`fetch_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_game.md)
looks games up in a contest table. With ncaa.com's game list the game id
is the contest id and home / away are ncaa.com's, so this is the
identity mapping.

## Usage

``` r
ncaa_contest_table(games)
```

## Arguments

- games:

  Output of
  [`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md).

## Value

A data frame: `game_id`, `contest`, `ncaa_away`, `ncaa_home`,
`ncaa_away_score`, `ncaa_home_score`, `home_away_flip` (FALSE),
`date_diff` (0).
