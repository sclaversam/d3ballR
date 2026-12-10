# The receiving team's first rows after a score with no kickoff line

Rows after a score belong to the scoring team until the kickoff
([`flag_try_phase()`](https://sclaversam.github.io/d3ballR/reference/flag_try_phase.md),
[`try_phase_team()`](https://sclaversam.github.io/d3ballR/reference/try_phase_team.md)).
When ncaa.com leaves the kickoff line out, nothing switches possession,
and the receiving team's first rows are credited to the scorer (6461529:
Curry's field goal, then "Will Keach pass incomplete, 1st and 10 at
MAINEMA25" under Curry; Keach is Maine Maritime's quarterback). The
scoring team can't have a 1st and 10 right after it scores: its next
play is the kickoff, and its try never reads "1st and 10". So in
regulation, after a try or a good field goal, when no kickoff line comes
before the other team's first snap, every row from the first "1st and
10" on the other team's side of the field (a touchback or return spot)
up to that snap goes to the other team, and leaves the try phase.

## Usage

``` r
receiving_team_after_missing_kickoff(kept, teams, own_side)
```

## Arguments

- kept:

  Kept rows with `play_type`, `pos_team`, `period`, `half`, `down`,
  `distance`, `distance_is_goal`, `yard_side`, `try_phase`.

- teams:

  The two team names.

- own_side:

  Output of
  [`infer_own_side()`](https://sclaversam.github.io/d3ballR/reference/infer_own_side.md)
  (team name -\> own token).

## Value

`kept` with `pos_team` and `try_phase` corrected on those rows.
