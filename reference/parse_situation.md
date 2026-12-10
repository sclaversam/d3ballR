# Parse down, distance, yard_side, yard_num from `situation`

Blank `situation` (kickoffs, PATs, two-point tries) yields NA in all
four fields, matching how CMU logs those event types with no
down/distance/ field position. `distance` for an "and Goal" situation is
filled in later by
[`derive_goal_to_go()`](https://sclaversam.github.io/d3ballR/reference/derive_goal_to_go.md),
once we know which side of the field the offense is on.

## Usage

``` r
parse_situation(df)
```

## Arguments

- df:

  A tibble with `situation` and `play_type` columns.

## Value

`df` with `down` (integer), `distance` (integer, NA on "and Goal" for
now), `distance_is_goal` (logical, the literal "and Goal" text),
`yard_side` (character), `yard_num` (integer) added.
