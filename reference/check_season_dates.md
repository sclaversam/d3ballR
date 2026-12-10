# Compare every regular-season end date with the Thanksgiving rule

Warns on each disagreement. Expected and harmless: 2023, whose infobox
lists Sunday Nov 12 while the last game day (and the rule) is Saturday
Nov 11. Both classify every game the same way, since nothing is played
on that Sunday.

## Usage

``` r
check_season_dates(season_dates = read_season_dates(), warn = TRUE)
```

## Arguments

- season_dates:

  Output of
  [`read_season_dates()`](https://sclaversam.github.io/d3ballR/reference/read_season_dates.md).

- warn:

  Emit warnings for disagreements.

## Value

Data frame: `season`, `regular_season_end`, `rule_date`, `agrees`,
`note`.
