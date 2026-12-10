# Running score before each play

The score before row i is the running total of the points parsed on the
rows before it (`score_pts`, credited to `pos_team` when positive and
`def_pos_team` when negative). A PAT's "before" score therefore includes
its touchdown. the printed score lines are not used as the source,
because a stat crew sometimes skips one and the following lines lag a
score behind. Each line is compared with the parsed total at that point
instead (`checks`); the game's final score is reconciled separately
against ncaa.com's scoreboard final.

## Usage

``` r
running_score(kept, scores, teams)
```

## Arguments

- kept:

  Kept rows with `row`, `pos_team`, `def_pos_team`, `score_pts`.

- scores:

  Output of
  [`parse_score_rows()`](https://sclaversam.github.io/d3ballR/reference/parse_score_rows.md).

- teams:

  The two canonical team names.

## Value

A list: `pos_team_score`, `def_pos_team_score` (integer vectors) and
`checks` (data frame, one row per score line, with `ok`).
