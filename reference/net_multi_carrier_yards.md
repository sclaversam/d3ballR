# Net yards on plays with more than one run (laterals, recovered fumbles)

`yards_gained` is the play's net yardage: from the snap spot to where
the play ended, before any penalty is enforced (penalty yards are
`penalty_yards_signed`); on a play with an accepted penalty, up to the
spot it was enforced from (see
[`spot_foul_yards()`](https://sclaversam.github.io/d3ballR/reference/spot_foul_detail.md)).
On most plays that is the "for N yards" number. A play with more than
one carrier has several: "pass complete ... for 15 yards to the TU43
lateral to Hancock for 18 yards gain to the TU43", or "rush for loss of
3 yards to the WESTFIEL28, fumble ... recovered by ANNAMAR Cadet at
WESTFIEL28, Cadet for 9 yards to the WESTFIEL19". StatCrew doesn't write
the later numbers consistently (some are measured from the snap, some
from the hand-off), so they can't be added up. The spots are consistent:
this takes the play's LAST spot (the last "to the X" / "at X" before any
penalty clause) and measures from the snap.

## Usage

``` r
net_multi_carrier_yards(kept, text_team)
```

## Arguments

- kept:

  Kept rows with `play_text`, `play_type`, `penalty_no_play`,
  `turnover`, `pos_team`, `yards_to_goal`, `yards_gained`.

- text_team:

  Output of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md).

## Value

Integer vector, the corrected `yards_gained`.

## Details

Applied to rushes, completions, sacks and kneels with more than one
yardage clause, not wiped out by a penalty, and not a turnover (a lost
fumble keeps the yards up to the fumble). A turnover on downs is read
from the yards, so it doesn't count here; the caller reads the outcome
flags again afterwards. Other plays keep
[`parse_yards_gained()`](https://sclaversam.github.io/d3ballR/reference/parse_yards_gained.md)'s
value.
