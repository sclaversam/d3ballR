# Make sure the season-dates table covers the given seasons

For each season missing from the table, fetches its Wikipedia page
([`fetch_wikipedia_regular_season_end()`](https://sclaversam.github.io/d3ballR/reference/fetch_wikipedia_regular_season_end.md)),
appends the date with `source = "wikipedia"`, writes the CSV back, and
logs that it was added so it can be verified. Working from the source
folder (`load_all()`), "back" is `inst/extdata/season_dates.csv`, so the
new season can be committed; with an installed package it is the user
copy (see
[`season_dates_path()`](https://sclaversam.github.io/d3ballR/reference/season_dates_path.md)).
Then compares every date with the Thanksgiving rule
([`check_season_dates()`](https://sclaversam.github.io/d3ballR/reference/check_season_dates.md)),
warning on disagreements.

## Usage

``` r
ensure_season_dates(seasons, path = season_dates_path())
```

## Arguments

- seasons:

  Integer vector of seasons needed.

- path:

  CSV path (default
  [`season_dates_path()`](https://sclaversam.github.io/d3ballR/reference/season_dates_path.md)).

## Value

The (possibly extended) season-dates table.
