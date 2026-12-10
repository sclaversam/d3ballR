# Fetch one game from ncaa.com, ready for [`build_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_pbp.md)

Looks the game up in the contest table
([`ncaa_contest_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_contest_table.md)),
fetches its play-by-play (cached), and rebuilds the (situation, play)
table the parser reads with
[`ncaa_play_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_play_table.md).
Home and away follow the contest table. The final score is ncaa.com's
scoreboard score, else its last running score.

## Usage

``` r
fetch_ncaa_game(game_id, contests, index)
```

## Arguments

- game_id:

  Game id: the ncaa.com contest id, e.g. "6461490".

- contests:

  Contest table:
  [`ncaa_contest_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_contest_table.md)
  of the game list.

- index:

  The game list
  ([`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).

## Value

A game list for
[`build_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_pbp.md):
`game_id`, `season`, `teams`, `finals`, `matchup`, `header_date`,
`plays`, plus `contest`.
