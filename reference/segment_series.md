# Split a game's snap rows into series, independently of the flags

Snap rows are rows with a down that aren't part of a try: snaps and
penalty_no_play rows (dead-ball penalties, nullified snaps). A new
series begins at a snap row when it is the first of its half (or
overtime period), a kickoff came since the previous snap row, the
offense changed, or the situation shows a fresh 1st down: 1st down after
a later down, or 1st down again with a distance that isn't just the old
one moved by the net yardage (a replay of the same 1st down after a
penalty, e.g. 1st & 10 -\> false start -\> 1st & 15, stays in the
series). When "moved" and "fresh" give the same distance (1st & 25 -\>
1st & 10 at the 10), the situation can't tell; the row's own
`new_series` decides, so that case can't create a violation. Dead-ball
personal fouls before the ball is ready for play
([`pre_ready_foul_row()`](https://sclaversam.github.io/d3ballR/reference/pre_ready_foul_row.md))
belong to no series.

## Usage

``` r
segment_series(g, try_phase)
```

## Arguments

- g:

  One built game (data frame).

- try_phase:

  Logical, per row.

## Value

Integer series id per row (NA on rows that aren't snap rows).
