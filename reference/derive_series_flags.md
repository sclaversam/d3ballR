# First-down / new-series flags, on the snap that starts the new series

cfbfastR column names. Each flag sits on the FIRST SNAP of a new series
(the 1st-and-10 or 1st-and-goal snap), never on the play that caused it.
At most one is TRUE, chosen by the cause of the new series:

- `firstD_by_kickoff`: the first snap after a kickoff (including an
  onside kick, whichever team recovered).

- `firstD_by_poss`: the first snap after a change of possession (punt,
  interception, lost fumble, turnover on downs, missed or blocked field
  goal, or a punt / field goal the kicking team regains after a muff or
  return fumble), and the first snap of each overtime possession.

- `firstD_by_yards`: same offense, and the previous play reached the
  line to gain
  ([`derive_first_downs()`](https://sclaversam.github.io/d3ballR/reference/derive_first_downs.md),
  including the offensive-penalty correction).

- `firstD_by_penalty`: same offense, the previous play didn't reach the
  line, and an accepted penalty awarded the first down (a declined
  penalty never counts).

## Usage

``` r
derive_series_flags(kept, nxt)
```

## Arguments

- kept:

  Kept rows after
  [`derive_first_downs()`](https://sclaversam.github.io/d3ballR/reference/derive_first_downs.md),
  with `play_type`, `pos_team`, `penalty_no_play`, `scoring_play`,
  `try_phase`, `fumble_vec`, `down`, `half`, `period`.

- nxt:

  Output of
  [`next_snap_index()`](https://sclaversam.github.io/d3ballR/reference/next_snap_index.md).

## Value

`kept` with the five flags (replacing the raw yards / penalty flags),
`series_cause` (kickoff / poss / yards / penalty / situation, NA off
series starts) and `series_cause_row` / `series_causes` for the report.

## Details

`new_series` is any of the four. Every other row (mid-series snaps,
replays after a no-play penalty, kickoffs, tries) is FALSE in all five.

How it works: the cause is read on each causing row (a kickoff; a play
after which the next snap belongs to the other team, or a regained kick;
the yards / penalty first-down flags), excluding scoring plays, tries
and rows with no connected next snap. It is then moved to the next snap
row (a snap, or a penalty_no_play row: a dead-ball penalty or a
nullified snap) in the same half and, in overtime, the same period: that
row is the first snap of the new series. A dead-ball personal foul
before the ball is ready for play
([`pre_ready_foul_row()`](https://sclaversam.github.io/d3ballR/reference/pre_ready_foul_row.md))
is skipped: by Rule 5-2-7 it is enforced before the new line to gain is
set, so the series starts after it. A snap that replays the same down
after a no-play penalty is never a series start. If two causes point at
one snap, precedence kickoff \> poss \> yards \> penalty decides. A snap
right after a try or scoring play by the other team, in regulation, is
`firstD_by_kickoff` even when the source has no kickoff line, and so is
the first snap of a regulation half with no kickoff row before it. A
snap by a different team than the snap before it (regulation, no kickoff
in between) that nothing else flagged is `firstD_by_poss`: the play that
handed over the ball is missing or is a no-play row. An interception or
lost fumble the offense gets back is `firstD_by_poss` on the next snap,
and a blocked punt / field goal the kicking team recovers past the line
to gain is `firstD_by_yards`. A 1st down in the source right after a
later down by the same team, in regulation, that nothing else flagged
starts a series too (cause "situation": the causing line is missing; it
sets `new_series` only). Finally, the first snap of each overtime
possession is `firstD_by_poss`: a change of team, or the same team again
after its possession ended (a try or score, a field goal attempt, a
failed 4th down), since ncaa.com files every OT period under one period
5.
