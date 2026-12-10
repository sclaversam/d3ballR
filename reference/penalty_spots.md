# Where a penalty was enforced from and where it left the ball

Reads "N yard(s) from X to Y" in a penalty clause: the first "from" spot
(the enforcement spot) and the last "to" spot (where the ball ends up),
as yards to the goal of `pos_team`. "the 50" counts as 50. NA when the
clause doesn't print both (some host files write "10 yards to the CMU42"
with no "from").

## Usage

``` r
penalty_spots(clause, pos_team, text_team)
```

## Arguments

- clause:

  Penalty clause (text from the first "PENALTY" on), or NA.

- pos_team:

  Offense of each row.

- text_team:

  Output of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md).

## Value

A data frame with integer columns `from_ytg`, `to_ytg`.
