# Flag goal-to-go situations and fill their distance

Goal-to-go means the line to gain is the goal line. StatCrew text writes
that two ways: literally ("1st and Goal at CMU06"), and as a number that
happens to equal the distance to the goal ("1st and 4 at UC 4", "1st and
1 at UC 1"). Both are goal-to-go, so `Goal_To_Go` is TRUE when the text
says "Goal" OR `distance == yards_to_goal`. For the literal "and Goal"
rows, `distance` is set to `yards_to_goal`.

## Usage

``` r
derive_goal_to_go(df)
```

## Arguments

- df:

  Kept rows after
  [`parse_situation()`](https://sclaversam.github.io/d3ballR/reference/parse_situation.md),
  with `yards_to_goal`.

## Value

`df` with `Goal_To_Go` (logical; NA where there's no down) and
`distance` filled on "and Goal" rows. Drops `distance_is_goal`.
