# Plays where the yards and the penalty don't add up to the ball's move

The rule (`docs/schema.md`): on a snap, `yards_gained` +
`penalty_yards_signed` is how far the ball moved, from this snap to the
next. Checked where the same offense snaps next and nothing else moves
the ball: no score, no turnover, no "NO PLAY". A break is either a spot
the source gets wrong or a parsing error; `cause` sorts them: "no
penalty" (the source's spots jump; `situation_suspect` on the next snap
is TRUE when it is 3+ yards), "penalty with no yards printed",
"offsetting fouls", "penalty with no 'from' spot", "penalty with spots".
2025: 312 of 144,181 plays; every one with a penalty is a source spot
error.

## Usage

``` r
ball_movement_breaks(g)
```

## Arguments

- g:

  One built game (data frame, with the `next_snap` attribute).

## Value

A data frame, one row per break: `game_id`, `play_index`, `situation`,
`yards_to_goal`, `yards_gained`, `penalty_yards_signed`, `ball_moved`,
`off_by`, `cause`, `next_situation`, `next_situation_suspect`,
`play_text`.
