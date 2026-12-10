# The offense for a dead-ball penalty: the team that snaps next

A dead-ball penalty (`play_type` "penalty_no_play": no snap) happens
between plays, so it belongs to the possession of the next snap. The
source often files one that comes right after a kickoff, a punt or a
turnover under the team that just gave the ball up ("PENALTY UPS False
Start" after Lewis & Clark's kickoff, 6461790; a personal foul after
Bethel's interception, 6462129), which put the new offense's first
series on the wrong team. Each such row takes the `pos_team` of the next
snap, when a snap follows in the same period with no kickoff, try or
try-phase row in between. Rows in a try phase, and rows labelled as a
safety on a foul in the end zone (they carry points), are left alone.

## Usage

``` r
dead_ball_penalty_team(kept)
```

## Arguments

- kept:

  Kept rows with `play_type`, `pos_team`, `period`, `try_phase`,
  `play_text`.

## Value

The corrected `pos_team` vector.
