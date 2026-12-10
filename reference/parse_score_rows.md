# Parse the score-update rows into a running score table

The play table has a score line after every scoring sequence ("Carnegie
Mellon 7, Chicago 0"), using the header spelling of each name. For a
touchdown the line comes after the try, so one line covers TD + PAT.

## Usage

``` r
parse_score_rows(classified, team_map, teams)
```

## Arguments

- classified:

  Classified rows (full set) with `row_type`.

- team_map:

  Output of
  [`build_team_map()`](https://sclaversam.github.io/d3ballR/reference/build_team_map.md).

- teams:

  The game's two canonical team names.

## Value

A data frame, one row per score line, in game order: `row` (position in
`classified`), `score_1`, `score_2` (totals for `teams[1]`, `teams[2]`),
`scorer` (canonical team whose total went up), `delta` (points added
since the previous line).
