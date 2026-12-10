# Snaps whose down, distance or spot contradict the plays before them

TRUE on snap rows where ncaa.com's down, distance or spot can't be right
given the plays in the file, from the first such row to the end of its
series (one wrong down shifts the rest). The printed values are kept as
they are (`down`, `distance`, `yards_to_goal`, `situation`); this column
says not to trust them. The reason can be a typo, a skipped down, or a
line missing from the file; the column doesn't say which. Cases:

1.  **A new series that doesn't start at 1st down**: the previous play
    reached the line to gain, or the ball changed hands, but the source
    prints 2nd (or 3rd, 4th) down, usually "2nd and 10".

2.  **A replayed or continued 1st down with the wrong distance**: after
    a 1st down that didn't earn a new series (a false start, a short
    gain, a penalty), the next 1st down's distance isn't the old one
    moved by the ball's movement (a fresh "1st and 10" again, or "1st
    and 25" where the ball moved back 9).

3.  **A distance of zero or less** ("2nd and -5"): the line to gain was
    reached but the down didn't reset.

4.  **A source 1st down nothing explains** (`new_series` cause
    "situation"): a 1st down right after a 2nd / 3rd / 4th down with no
    line causing it ("TURNOVER ON DOWNS" and the same team snaps, a
    false start on 3rd down then 1st and 10).

5.  **A spot jump**: the snap is 3 or more yards from where the previous
    play ended ("rush for 6 yards to the WHTW29", then "1st and 10 at
    WHTW15"), with no penalty on that play. Spot fouls make penalty
    plays land elsewhere, so those aren't checked.

## Usage

``` r
flag_situation_suspect(kept)
```

## Arguments

- kept:

  Kept rows with `down`, `distance`, `yards_to_goal`, `pos_team`,
  `penalty_no_play`, `penalty_flag`, `yards_gained`, `scoring_play`,
  `turnover`, `play_type`, `try_phase`, `new_series`, `series_cause`,
  `half`, `period`.

## Value

Logical, per row (FALSE on rows without a down).

## Details

Dead-ball personal fouls before the ball is ready for play
([`pre_ready_foul_row()`](https://sclaversam.github.io/d3ballR/reference/pre_ready_foul_row.md))
are not case 2: by Rule 5-2-7 they really are followed by 1st and 10.
