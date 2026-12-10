# Down/distance/yardline pattern for a real situation line

e.g. "1st and 10 at CMU35" or "1st and Goal at CMU06" or "4th and 3 at
UC 25". The team code can contain periods and a space ("MASS. MA27": the
code is "MASS. MA"). The yardline's team-letters group is optional so a
bare midfield number ("at 50") still parses down/distance/yard_num, with
`yard_side` NA. A negative distance (the source printed "4th and -2"
once in 2025) is kept as printed rather than dropping the down.

## Usage

``` r
situation_pattern
```

## Format

An object of class `character` of length 1.
