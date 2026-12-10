# Fill the game list's missing final scores from saved stats.ncaa.org pages

ncaa.com's scoreboard shows no score for some games (2025: the 6 week-1
games it has no play-by-play for). When such a game was built from a
saved stats.ncaa.org page, the final printed on that page (its line
score) is written into the game list. Scores ncaa.com's scoreboard gives
are never replaced. A final worked out from the plays (ncaa.com's last
running score) is never used, so the game list's scores stay a check on
the play-by-play, not a copy of it.

## Usage

``` r
fill_game_list_scores(games, built, page_ids, file = NULL)
```

## Arguments

- games:

  The season's game list
  ([`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).

- built:

  Built games by `game_id`
  ([`build_all_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_all_pbp.md));
  each carries its final in `attr(, "finals")`, named by team.

- page_ids:

  Ids of the games built from stats.ncaa.org pages.

- file:

  The game list file to rewrite when a score is filled, or NULL to only
  return the result.

## Value

The game list, with the filled scores.
