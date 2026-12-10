# Intentional grounding's yards, from the next snap

Intentional grounding is loss of down at the spot of the pass, so the
ball goes back to where the passer threw from. StatCrew prints no
yardage ("PENALTY SFU Intentional Grounding (Whitfield Jr.,Nick)."), so
`penalty_yards_signed` would be NA. The next snap shows the spot: "3rd
and 5 at BUF8" then "4th and 18 at BUF21" is -13, less any yards the
play itself has (a scorer who writes "sacked for loss of 7 yards ...
PENALTY ... Intentional Grounding" has the loss in the sack, so the
penalty is 0). It is used only when the next snap agrees on everything
else: the same offense, the next down, and a distance that grew by the
same yards; and the ball didn't move forward (or less than the play's
own yards). Otherwise it stays NA.

## Usage

``` r
grounding_yards(kept, nxt)
```

## Arguments

- kept:

  Kept rows with `play_text`, `penalty_no_play`, `penalty_declined`,
  `penalty_yards_signed`, `pos_team`, `down`, `distance`,
  `yards_to_goal`, `yards_gained`.

- nxt:

  Index of each row's next snap
  ([`next_snap_index()`](https://sclaversam.github.io/d3ballR/reference/next_snap_index.md)).

## Value

Integer vector, the corrected `penalty_yards_signed`.
