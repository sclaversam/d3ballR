# Forward-fill quarter from quarter-marker rows

Reads the quarter number off two row shapes typed `quarter` by
[`classify_plays()`](https://sclaversam.github.io/d3ballR/reference/classify_plays.md):
the bare "1st"/"2nd"/"3rd"/"4th" marker, and "Start of Nth quarter,
clock M:SS, ...." Overtime markers ("OT", "Start of OT quarter", "2OT")
give periods 5, 6, ... "End of half"/"End of game" rows carry no digit
and are left NA here, which is correct – forward-fill carries the
still-current quarter through them.

## Usage

``` r
derive_quarter(classified)
```

## Arguments

- classified:

  A classified tibble (from
  [`classify_plays()`](https://sclaversam.github.io/d3ballR/reference/classify_plays.md)),
  full row set (not yet filtered to kept row types).

## Value

`classified` with an added `quarter` column (character, forward filled).
