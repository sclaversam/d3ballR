# Regular season or postseason, from the game date

"postseason" if `game_date > regular_season_end` for that season, else
"regular". A season with no end date (2020) is all "regular". Stops if a
season isn't in the table (see
[`ensure_season_dates()`](https://sclaversam.github.io/d3ballR/reference/ensure_season_dates.md)).

## Usage

``` r
classify_season_type(game_date, season, season_dates)
```

## Arguments

- game_date:

  Date vector.

- season:

  Integer vector (the season the game belongs to, never read off the
  date: January games belong to the season before).

- season_dates:

  Output of
  [`read_season_dates()`](https://sclaversam.github.io/d3ballR/reference/read_season_dates.md).

## Value

Character vector.
