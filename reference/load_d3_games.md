# Load a season's Division III game list

One row per game on ncaa.com's Division III scoreboards, with the teams'
conferences. Use it to find a game's `game_id`, a team's exact name or a
game's result, or to pick games (a conference's, the playoffs) before
loading their plays. For results, use this table rather than the
play-by-play: a game called early can have an agreed final its plays
don't add up to. Released seasons ship with the package; a season built
with
[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md)
is read from where that saved it.

## Usage

``` r
load_d3_games(seasons = latest_season(), teams = NULL, conference = NULL)
```

## Arguments

- seasons:

  Season years. Default: the latest released season.

- teams, conference:

  Keep only the games of these teams or of these conferences' teams, as
  in
  [`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md);
  NULL for every game.

## Value

A tibble: `game_id` (ncaa.com's contest id), `season`, `game_date`,
`week` (ncaa.com's scoreboard week), `season_type` ("regular" or
"postseason"), `bracket_round` (NCAA tournament round, 1 for the first;
NA otherwise), `home`, `away`, `home_score`, `away_score` (the final:
ncaa.com's scoreboard, or for a game it shows no score for, the
stats.ncaa.org page the game was built from), `winner` (the winning
team's name, "tie", or NA with no score; 2025's one tie is CWRU at
Rowan, called for weather), `home_team_conference`,
`away_team_conference` (NA for non-D3 teams and independents),
`conference_game` (TRUE for a regular-season game between two teams of
the same conference).

## Examples

``` r
games <- load_d3_games(2025)
games[games$bracket_round %in% 6, ]  # the Stagg Bowl
#> # A tibble: 1 × 14
#>   game_id season game_date   week season_type bracket_round home           away 
#>   <chr>    <int> <chr>      <int> <chr>               <int> <chr>          <chr>
#> 1 6534822   2025 2026-01-04    19 postseason              6 North Central… UW-R…
#> # ℹ 6 more variables: home_score <int>, away_score <int>, winner <chr>,
#> #   home_team_conference <chr>, away_team_conference <chr>,
#> #   conference_game <lgl>
cc <- load_d3_games(2025, conference = "CC")  # every Centennial team's games
cc[cc$conference_game, ]  # just the Centennial conference games
#> # A tibble: 28 × 14
#>    game_id season game_date   week season_type bracket_round home          away 
#>    <chr>    <int> <chr>      <int> <chr>               <int> <chr>         <chr>
#>  1 6461731   2025 2025-10-03     6 regular                NA Johns Hopkins Dick…
#>  2 6461886   2025 2025-10-04     6 regular                NA Gettysburg    Fran…
#>  3 6462009   2025 2025-10-04     6 regular                NA Muhlenberg    Ursi…
#>  4 6462022   2025 2025-10-04     6 regular                NA Carnegie Mel… McDa…
#>  5 6461734   2025 2025-10-11     7 regular                NA Johns Hopkins Carn…
#>  6 6461887   2025 2025-10-11     7 regular                NA Dickinson     Gett…
#>  7 6462010   2025 2025-10-11     7 regular                NA Ursinus       McDa…
#>  8 6462071   2025 2025-10-11     7 regular                NA Franklin & M… Muhl…
#>  9 6461736   2025 2025-10-18     8 regular                NA Johns Hopkins Ursi…
#> 10 6461888   2025 2025-10-18     8 regular                NA Carnegie Mel… Gett…
#> # ℹ 18 more rows
#> # ℹ 6 more variables: home_score <int>, away_score <int>, winner <chr>,
#> #   home_team_conference <chr>, away_team_conference <chr>,
#> #   conference_game <lgl>
```
