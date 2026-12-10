# Read the regular-season end dates

One row per season: `season`, `regular_season_end` (Date; NA for 2020,
played in spring 2021 with no postseason), `source` (where the date came
from: `"wikipedia (verified vs NCAA)"` for the seeded seasons,
`"wikipedia"` for seasons added automatically by
[`ensure_season_dates()`](https://sclaversam.github.io/d3ballR/reference/ensure_season_dates.md),
which still need a human check).

## Usage

``` r
read_season_dates(path = season_dates_path())
```

## Arguments

- path:

  CSV path (default
  [`season_dates_path()`](https://sclaversam.github.io/d3ballR/reference/season_dates_path.md)).

## Value

A data frame.
