# Parse ncaa.com's `driveText`

Two formats occur. Most games: "2 and 9 at 28" (no team on the yardline;
distance 0 means goal to go). Some games, all NCAA tournament games in
2025: "2 and at JHU13" (yardline team given, the distance usually blank;
"true" means goal to go), and "- and - at ..." on kickoffs and tries.

## Usage

``` r
parse_ncaa_drive_text(x)
```

## Arguments

- x:

  Character vector.

## Value

A data frame: `down` (integer), `dist` (character: digits, "Goal", or NA
when blank), `token` (yardline team letters, NA when absent), `yard`
(integer).
