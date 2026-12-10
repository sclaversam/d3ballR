# Put a touchdown ncaa.com printed after its own try back in front of it

ncaa.com sometimes prints a touchdown a line or two late, after the try
and kickoff that follow it (`6529878`: "J.Runyan kick attempt good", the
kickoff, then the interception returned for the touchdown). A try can't
come before its touchdown, so when a try line does not follow a
touchdown, and a touchdown comes within the next three lines with only
kickoffs (or empty lines) in between, the touchdown line is moved in
front of the try and labelled
([ncaa_moved_td_label](https://sclaversam.github.io/d3ballR/reference/ncaa_moved_td_label.md)).

## Usage

``` r
ncaa_move_late_touchdowns(lines)
```

## Arguments

- lines:

  Output of
  [`ncaa_lines()`](https://sclaversam.github.io/d3ballR/reference/ncaa_lines.md)
  before this step.

## Value

`lines`, reordered where needed.

## Details

Where ncaa.com has a running score it must agree: the try raises one
team's score by 1 or 2 and the touchdown then raises the same team's by
6. The two lines' scores are then swapped into play order (the touchdown
gets the score before the try plus 6, the try the total), so the running
score still only goes up. Without a running score the order of the lines
alone decides.
