# Compute yards_to_goal from the yardline and the possessing team's side

Own 25 -\> 75, opponent 25 -\> 25, bare midfield "at 50" -\> 50. NA when
there's no situation or no `pos_team`.

## Usage

``` r
compute_yards_to_goal(df, own_side)
```

## Arguments

- df:

  Kept rows with `pos_team`, `yard_side`, `yard_num`.

- own_side:

  Output of
  [`infer_own_side()`](https://sclaversam.github.io/d3ballR/reference/infer_own_side.md).

## Value

Integer vector.
