# Turn conference names or codes into full conference names

Accepts the name ("Centennial Conference") or the code ("CC"), any
capitalisation, from `inst/extdata/conference_names.csv`.

## Usage

``` r
match_conferences(conference)
```

## Arguments

- conference:

  Character vector of names or codes.

## Value

The full names, as in the `home_team_conference` /
`away_team_conference` columns.
