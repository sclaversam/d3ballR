# Derive the four clock columns

Runs on the FULL classified row set (most clock readings are on rows
that get dropped) together with the kept rows.

## Usage

``` r
derive_clock(full, kept)
```

## Arguments

- full:

  Classified rows with `row`, `row_type`, `play`, `quarter`.

- kept:

  Kept rows with `row`, `period`, `play_type`, `try_phase`,
  `penalty_no_play`, `touchdown`, `turnover`, `downs_turnover`,
  `field_goal_made`, `safety`.

## Value

A list: `kept` with `clock_start`, `clock_end`, `clock_start_at_most`,
`clock_start_at_least` ("MM:SS") and the four `secs_left_*` (integer),
and `discarded` (readings dropped as inconsistent).

## Details

**`clock_start`** (exact clock at the snap, else NA). The clock is
stopped at a known reading and restarts on the next snap after: a
quarter start (15:00), a timeout, the start of a drive (the drive header
/ start row that opens a possession), or a score (its stated clock, for
the try and the kickoff that follow). The row that snaps next gets that
reading, and so does any untimed row before it (a dead-ball penalty with
no snap, a PAT, a two-point try). Covers: first snap of a drive = drive
start time; snap after a timeout = timeout clock; first play of a
quarter = 15:00 (so the opening and second-half kickoffs); PAT /
two-point / kickoff after a score = the score's clock.

**`clock_end`** (exact clock when the play ended, else NA): the play's
own stated clock (scores, field goals, some kickoffs), else, for a play
that hands the ball over (punt, turnover, downs, missed / blocked field
goal, kickoff), the next drive's start time if that is in the same
quarter (a hand-over that ends a quarter is left NA).

**`clock_start_at_most` / `clock_start_at_least`** (always filled in
regulation): the range the snap clock must lie in: the latest known
reading at or before the snap (most time it could be) and the earliest
at or after it (least time), within the quarter, with 15:00 at the
quarter's start and 00:00 at its end. Readings include the per-play
printed clocks. A play's own printed clock and `clock_end` are after its
snap, so they can be its `clock_start_at_least` but never its
`clock_start_at_most`. When the two meet, `clock_start` is set to that
value; when `clock_start` is known, all three are equal. Never
interpolated.

**`secs_left_start` / `_end` / `_start_at_most` / `_start_at_least`**:
the same four as integer seconds remaining in the game (regulation):
`(4 - period) * 900 + quarter clock seconds`.

Overtime (period 5+) is untimed in college football, so all four columns
are NA there.
