# Flag the "try phase" between a score and the next kickoff

Rows after a touchdown, field goal or safety and before the next
kickoff, the next live (not nullified) snap, or a period change: the
extra point / two-point try, plus any penalty or marker rows printed
around it. (In overtime no kickoff follows a score, so the other team's
first snap closes it.) They are untimed and belong to the scoring
sequence, not to a new possession.

## Usage

``` r
flag_try_phase(kept)
```

## Arguments

- kept:

  Kept rows in game order, with `play_type`, `play_text`,
  `penalty_no_play`, `period`.

## Value

Logical vector.
