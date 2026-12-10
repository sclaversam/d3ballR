# Penalty yards on an incomplete pass, from the snap

On an incomplete pass `yards_gained` is 0, so to keep `yards_gained` +
`penalty_yards_signed` equal to the ball's move, the penalty is measured
from the snap to the spot it left the ball (the "to" in "N yards from X
to Y", see
[`penalty_spots()`](https://sclaversam.github.io/d3ballR/reference/penalty_spots.md)).
That is the printed N when the penalty was enforced from the snap; it
differs when it was enforced elsewhere. "pass incomplete ... PENALTY KZO
Illegal Forward Pass 5 yards from ADR40 to ADR45" from the ADR41 is -4:
the pass was thrown a yard behind the line (6461637). Applied to
incomplete passes with an accepted penalty and both spots printed, not
wiped out ("NO PLAY").

## Usage

``` r
incomplete_pass_penalty_yards(kept, text_team)
```

## Arguments

- kept:

  Kept rows with `play_text`, `play_type`, `penalty_no_play`,
  `penalty_declined`, `penalty_yards_signed`, `pos_team`,
  `yards_to_goal`.

- text_team:

  Output of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md).

## Value

Integer vector, the corrected `penalty_yards_signed`.
