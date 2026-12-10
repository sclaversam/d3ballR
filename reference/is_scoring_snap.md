# Does the row's play score points that count (TD, FG, safety)?

Used before the outcome flags exist (to place the try phase and the
kickoff context). TOUCHDOWN in upper case, not "nullified", not a
no-play; `field_goal_good`; or "safety".

## Usage

``` r
is_scoring_snap(kept)
```

## Arguments

- kept:

  Kept rows with `play_type`, `play_text`, `penalty_no_play`.

## Value

Logical vector.
