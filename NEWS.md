# d3ballR 0.2.0

* New `load_d3_teams()` and `load_d3_conferences()` look up the team names
  and conference names or codes that `teams =` and `conference =` take.
  `load_d3_teams()` has a `d3` column marking Division III teams.
* `load_d3_games()` gains `winner` and `conference_game`, and every 2025 game
  now has its final score (six were missing on ncaa.com's scoreboard).
* `conference =` in `load_d3_pbp()`, `load_d3_games()` and `build_season()`.
* The loaders default to the latest released season.
* Two vignettes: Getting started (`vignette("d3ballR")`) and Exploring
  Division III football (`vignette("exploring-d3-football")`).

# d3ballR 0.1.0

* First release: `load_d3_pbp()`, `load_d3_games()` and `build_season()`,
  with every 2025 Division III game (1,263 games, 206,670 plays).
