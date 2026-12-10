# Dead-ball fouls before the ball is ready for play

NCAA Rule 5-2-7: the penalty for a dead-ball foul after a series ends
and before the ball is ready for play is enforced *before* the line to
gain is set, so the next series is a fresh 1st and 10 from the enforced
spot; a dead-ball foul after the ball is ready for play (false start,
delay of game, illegal substitution, encroachment) is enforced after it
(1st and 15). The first kind are the personal-foul family: personal
foul, unsportsmanlike conduct, unnecessary roughness, taunting, late
hit, fighting. This marks rows that are a penalty with no snap (the text
starts with "PENALTY" and the row is `penalty_no_play`) and name only
fouls of the first kind. Such a row between two series belongs to
neither: the new series starts at the next snap.

## Usage

``` r
pre_ready_foul_row(kept)
```

## Arguments

- kept:

  Rows with `play_text` and `penalty_no_play`.

## Value

Logical, per row.
