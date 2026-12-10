# The season's game list from ncaa.com's Division III scoreboards

Every contest on the season's weekly scoreboards (`weeks`, cached) is
one game; `game_id` is its ncaa.com contest id ("6461490"). A contest
listed in more than one week is kept once. Dropped (listed in the
result's `dropped` attribute, with why):

- a contest dated outside the season (before August 1 of `season` or
  after July 31 of the next year), a placeholder ncaa.com left in its
  scoreboard (2025: the Stagg Bowl's duplicate 6529906, dated
  2025-01-04);

- a second contest for the same game (same date, teams and final score):
  the tournament's contest (with a bracket round) is kept, else the
  lower id (2025: 6533522, beside 6529877).

## Usage

``` r
ncaa_season_games(
  season,
  weeks = 1:20,
  dir = d3_dir("data-raw", "ncaa"),
  season_dates = NULL
)
```

## Arguments

- season:

  Season year.

- weeks:

  ncaa.com week numbers to read.

- dir:

  Folder for the game list.

- season_dates:

  Output of
  [`read_season_dates()`](https://sclaversam.github.io/d3ballR/reference/read_season_dates.md)
  (NULL: read it).

## Value

A data frame, one row per game: `game_id`, `season`, `game_date`,
`week`, `season_type`, `home`, `away`, `home_score`, `away_score`,
`bracket_round`.

## Details

A dropped placeholder's bracket round is kept on the real game
([`placeholder_bracket_round()`](https://sclaversam.github.io/d3ballR/reference/placeholder_bracket_round.md);
2025: the Stagg Bowl, round 6).

The columns:

- `home`, `away`: ncaa.com's home and away teams, by ncaa.com's short
  names ("Alfred St.", "Carnegie Mellon").

- `season_type`: "postseason" for NCAA tournament games (a
  `bracket_round` on the scoreboard) and for games after the regular
  season's end
  ([`classify_season_type()`](https://sclaversam.github.io/d3ballR/reference/classify_season_type.md));
  "regular" otherwise.

- `week`: ncaa.com's scoreboard week (decided by Sam, 2026-11-17). It
  counts on through the postseason: in 2025 the regular season is weeks
  1-12 and the tournament weeks 13-17, with the Stagg Bowl in week 19.

Writes `{dir}/{season}_games.csv`.
