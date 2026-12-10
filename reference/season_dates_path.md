# Where the season-dates table is

The table ships with the package in `inst/extdata/season_dates.csv`
(`data-raw/` is left out of the built package, so it can't live there).
Seasons
[`ensure_season_dates()`](https://sclaversam.github.io/d3ballR/reference/ensure_season_dates.md)
adds on an installed copy of d3ballR are written to a user copy instead
(`tools::R_user_dir("d3ballR", "data")`), because the installed
package's files shouldn't be changed; once that copy exists it is the
one read. `options(d3ballR.season_dates = path)` overrides both.

## Usage

``` r
season_dates_path()
```

## Value

A file path.
