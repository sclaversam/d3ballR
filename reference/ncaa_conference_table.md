# Team-to-conference table and conference games, from ncaa.com

ncaa.com's weekly scoreboards tag each team in each game with its
conference ("centennial", "wiac", ...). Each team's most common tag is
its conference, named through `inst/extdata/conference_names.csv` (a
readable name and a short code per tag, e.g. "Centennial Conference",
"CC"). Tags not in that table (non-D3 conferences such as "nec", and
"diii-independent") and blank tags give NA, as for an independent or a
non-D3 opponent. The scoreboards are the ones
[`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)
reads, so nothing new is fetched once they are cached.

## Usage

``` r
ncaa_conference_table(
  season,
  index,
  weeks = 1:20,
  dir = d3_dir("data-raw", "ncaa")
)
```

## Arguments

- season:

  Season year.

- index:

  The game list
  ([`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).

- weeks:

  ncaa.com week numbers to read.

- dir:

  Where `{season}_conferences.csv` is written.

## Value

A list with `table` (`season`, `team`, `conference`, `conference_code`,
`ncaa_conference`) and `markers` (`season`, `team`, `game_id`,
`conference_marker`; one row per index game, `team` is the home team).

## Details

ncaa.com has no conference-game marker, so `conference_marker` is TRUE
for a regular-season game (the game list's `season_type`) between two
teams of the same conference. Playoff and bowl games are FALSE.
