# Fetch a season's regular-season end date from Wikipedia

Reads the infobox of "YYYY NCAA Division III football season" via the
Wikipedia API (one request).

## Usage

``` r
fetch_wikipedia_regular_season_end(season)
```

## Arguments

- season:

  Season year.

## Value

Date, or NA if not found.
