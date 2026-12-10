# Kickoff, punt and field-goal distances from the play text

Five cfbfastR-named yardage columns: kick and return distance for
kickoffs and punts, and field goal distance. Only the text before the
first "PENALTY" is read, as in
[`parse_yards_gained()`](https://sclaversam.github.io/d3ballR/reference/parse_yards_gained.md),
so enforcement yardage never lands here.

## Usage

``` r
parse_kick_details(play_text, play_type, no_play)
```

## Arguments

- play_text:

  Character vector, the raw play description.

- play_type:

  Character vector, from
  [`parse_play_type()`](https://sclaversam.github.io/d3ballR/reference/parse_play_type.md).

- no_play:

  Logical vector, `penalty_no_play`.

## Value

A data frame with one row per input row: `yds_kickoff`,
`yds_kickoff_return`, `yds_punted`, `yds_punt_return`, `yds_fg`.
Integer; NA on other rows and when not printed.

## Details

No-play gating as in `docs/schema.md`: on a `penalty_no_play` row every
yardage is NA.
