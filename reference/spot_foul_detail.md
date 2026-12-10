# Yards up to where the penalty was marked off

Rule (decided by Sam, 2026-11-28): on a play with an accepted penalty,
`yards_gained` + `penalty_yards_signed` is the ball's move, so
`yards_gained` runs from the snap to the spot the penalty was enforced
from (the "from" in "N yards from X to Y", see
[`penalty_spots()`](https://sclaversam.github.io/d3ballR/reference/penalty_spots.md)):

- a foul during the play: only up to the foul. "Matthews rush middle for
  63 yards gain (40) to the MCD02, PENALTY SAL Illegal Block in Back 10
  yards from MCD25 to MCD35" is 40 (the block came 40 yards downfield);

- a foul at the end of the play or after it: the whole play;

- a foul enforced from the snap: 0, the play's yards don't count. "rush
  for 10 yards gain (-1) ... Holding 10 yards from CAR43 to WHEIL47" is
  0: the ball moved 10 yards back. (The official statistic there is the
  number in parentheses, -1, a loss to the foul spot; it stays in
  `play_text`.) This also covers a defensive foul the offense took
  instead of the play.

## Usage

``` r
spot_foul_detail(kept, text_team)

spot_foul_yards(kept, text_team)
```

## Arguments

- kept:

  Kept rows with `play_text`, `play_type`, `penalty_no_play`,
  `penalty_declined`, `penalty_yards_signed`, `penalized_team`,
  `pos_team`, `turnover`, `downs_turnover`, `touchdown`,
  `yards_to_goal`, `yards_gained`.

- text_team:

  Output of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md).

## Value

A data frame: `spot` (snap to the "from" spot), `paren` (the number in
parentheses), both NA where they don't apply, and `yards` (the corrected
`yards_gained`).

## Details

Applied to rushes, completions and sacks with an accepted penalty, not
wiped out ("NO PLAY"), not a touchdown that stood (a foul after it is
enforced on the try or kickoff) and not lost on a turnover. Without a
"from" spot (some host files print "10 yards to the CMU42"), the number
StatCrew prints in parentheses after the play's yards is used if the
offense fouled and the number isn't negative; otherwise the yards stay.
