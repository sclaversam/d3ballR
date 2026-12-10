# Changelog

## d3ballR 0.2.0

- New
  [`load_d3_teams()`](https://sclaversam.github.io/d3ballR/reference/load_d3_teams.md)
  and
  [`load_d3_conferences()`](https://sclaversam.github.io/d3ballR/reference/load_d3_conferences.md)
  look up the team names and conference names or codes that `teams =`
  and `conference =` take.
  [`load_d3_teams()`](https://sclaversam.github.io/d3ballR/reference/load_d3_teams.md)
  has a `d3` column marking Division III teams.
- [`load_d3_games()`](https://sclaversam.github.io/d3ballR/reference/load_d3_games.md)
  gains `winner` and `conference_game`, and every 2025 game now has its
  final score (six were missing on ncaa.com’s scoreboard).
- `conference =` in
  [`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md),
  [`load_d3_games()`](https://sclaversam.github.io/d3ballR/reference/load_d3_games.md)
  and
  [`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md).
- The loaders default to the latest released season.
- Two vignettes: Getting started
  ([`vignette("d3ballR")`](https://sclaversam.github.io/d3ballR/articles/d3ballR.md))
  and Exploring Division III football
  ([`vignette("exploring-d3-football")`](https://sclaversam.github.io/d3ballR/articles/exploring-d3-football.md)).

## d3ballR 0.1.0

- First release:
  [`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md),
  [`load_d3_games()`](https://sclaversam.github.io/d3ballR/reference/load_d3_games.md)
  and
  [`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md),
  with every 2025 Division III game (1,263 games, 206,670 plays).
