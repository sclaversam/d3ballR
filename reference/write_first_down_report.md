# Write the first-down / new-series report

`{check_dir}/first_downs.md`: the flag definitions, cfbfastR's rules and
where this package diverges, per-flag counts, and the validation: series
are formed independently of the flags
([`segment_series()`](https://sclaversam.github.io/d3ballR/reference/segment_series.md));
every series must have exactly one row with `new_series = TRUE`, on its
first snap row, and no row outside a series may be flagged. Every
violation is listed. Also: snaps where different causes pointed
(precedence applied) and the edge-case series starts (regained kicks,
overtime possessions).

## Usage

``` r
write_first_down_report(built, check_dir)
```

## Arguments

- built:

  List of games from
  [`build_all_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_all_pbp.md).

- check_dir:

  Report directory.
