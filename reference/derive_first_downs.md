# First down by yards / by penalty

The "Last,First" StatCrew format prints "1ST DOWN"; the other format (7
of the 11 2025 games) never does. So each flag is the printed text OR a
data rule, which agree on the games that print it (see the change log).

## Usage

``` r
derive_first_downs(kept, nxt)
```

## Arguments

- kept:

  Kept rows with `play_text`, `play_type`, `yards_gained`, `distance`,
  `turnover`, `penalty_no_play`, `penalty_yards_signed`,
  `penalty_declined`, `penalized_team`, `def_pos_team`, `pos_team`,
  `scrimmage_play`, `scoring_play`.

- nxt:

  Output of
  [`next_snap_index()`](https://sclaversam.github.io/d3ballR/reference/next_snap_index.md).

## Value

`kept` with `firstD_by_yards`, `firstD_by_penalty`, and the text-only
versions `fd_yards_text`, `fd_penalty_text` (for checks).

## Details

- `firstD_by_yards`: "1ST DOWN" in the play clause (before any PENALTY),
  or a rush / completion / sack / kneel whose `yards_gained` reaches
  `distance`, outside goal-to-go (a goal-to-go TD is not credited as a
  first down, matching StatCrew). Never on a turnover or a no-play. If
  the offense also committed an accepted penalty on the play (e.g.
  holding), the first down only stands if the same offense snaps a 1st
  down next.

- `firstD_by_penalty`: "1ST DOWN" in the penalty clause with an accepted
  penalty, or an accepted penalty on the defense after which the same
  offense starts a NEW series (next snap is 1st down, and not just the
  same 1st down moved by the enforcement), when the play didn't already
  make it by yards.
