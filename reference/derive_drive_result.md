# How each drive ended

Read off the drive's last real play (not a try, not a no-play penalty):
TD, FG, MISSED FG, BLOCKED FG, PUNT, BLOCKED PUNT, INT, FUMBLE, DOWNS,
SAFETY; if that play doesn't end a possession and it's the half's last
drive, END OF HALF / END OF GAME. A defensive touchdown is labelled by
how the offense lost the ball (INT, FUMBLE, PUNT, BLOCKED PUNT, BLOCKED
FG, MISSED FG). A kickoff the kicking team recovers ends the receiving
team's (one-play) drive: FUMBLE if the returner fumbled, ONSIDE for an
onside kick. Repeated on every row of the drive.

## Usage

``` r
derive_drive_result(kept)
```

## Arguments

- kept:

  Kept rows with `drive_number`, `half`, `period`, `try_phase`,
  `penalty_no_play`, `play_type`, flag columns, `score_pts`,
  `kicker_recovered`.

## Value

Character vector.
