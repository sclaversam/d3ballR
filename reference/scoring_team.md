# The team that scored each row's points, before tries are assigned

A first pass of
[`parse_outcome_flags()`](https://sclaversam.github.io/d3ballR/reference/parse_outcome_flags.md)
and
[`score_points()`](https://sclaversam.github.io/d3ballR/reference/score_points.md)
on the rows as they stand: a scoring play's own row already has the
right offense, so its sign says who scored (`pos_team` for +, the other
team for -).
[`try_phase_team()`](https://sclaversam.github.io/d3ballR/reference/try_phase_team.md)
uses it for a try with no kicker named and no kickoff after it, which
otherwise went to the scoring play's offense, wrong after a return
touchdown.

## Usage

``` r
scoring_team(kept, text_team, teams)
```

## Arguments

- kept:

  Kept rows with `play_text`, `play_type`, `pos_team`, `down`,
  `distance`, `penalty_no_play`, `kicker_recovered`.

- text_team:

  Output of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md).

- teams:

  The two canonical team names.

## Value

Character vector: the scoring team, NA on rows with no points.
