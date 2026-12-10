# Write the validation reports for a set of built games

Writes CSVs to `check_dir` from the per-game tibbles returned by
[`build_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_pbp.md)
(their attributes carry the intermediate decisions):

- `kickoff_possession.csv`: every kickoff with kicking / receiving team,
  the rule that decided it (header / override / fallback), and any
  disagreement between the drive header, the recovery text, and the
  pre-kick context.

- `end_state.csv`: every change-of-possession row (kickoffs, punts,
  turnovers, downs, missed/blocked field goals, or any row whose next
  snap belongs to the other team) with `yards_to_goal`, the next snap's
  own down / distance / yards to goal, and its team and text. The
  `next_*` values are from the next snap's offense view, so across a
  change of possession they are measured toward the other end zone.

- `ball_movement.csv`: the plays where `yards_gained` +
  `penalty_yards_signed` isn't the ball's move to the next snap (see
  [`ball_movement_breaks()`](https://sclaversam.github.io/d3ballR/reference/ball_movement_breaks.md)).

- `clock_bounds.csv`: any regulation row whose `clock_start_at_most` /
  `clock_start_at_least` is NA, max \< min, or `clock_start` (when
  known) falls outside them (should be empty; overtime is untimed, so
  its clock columns are NA by design).

## Usage

``` r
write_pbp_checks(games, check_dir = "checks")
```

## Arguments

- games:

  List of tibbles from
  [`build_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_pbp.md).

- check_dir:

  Output directory.

## Value

Invisibly, a named list of the report data frames.
