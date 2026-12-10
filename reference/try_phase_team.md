# Possession on try-phase rows: the team that just scored

A PAT / two-point try (and any penalty row between a score and the next
kickoff) belongs to the scoring team, which is about to kick. For the
extra point / two-point try itself, the player named on it (kicker,
passer, rusher) decides when their team is known
([`build_actor_map()`](https://sclaversam.github.io/d3ballR/reference/build_actor_map.md)).
Otherwise the scorer is the team that kicks off next in the same half
(its teams come from the next drive header); if no kickoff follows (end
of half, overtime), the first score line after the scoring play (after a
safety, the team that conceded), else the team that scored the scoring
play
([`scoring_team()`](https://sclaversam.github.io/d3ballR/reference/scoring_team.md)).
Score lines are not the first choice because StatCrew sometimes skips
one and the rest lag a score behind (Dean at Fitchburg State, 2025).
This fixes the try after a defensive touchdown, which otherwise inherits
the team that was scored on. A try outside any try phase (its score
printed elsewhere) goes to its kicker's team when that is known.

## Usage

``` r
try_phase_team(
  kept,
  scores,
  teams,
  kickoffs = NULL,
  actor_map = character(),
  scorer = NULL
)
```

## Arguments

- kept:

  Kept rows with `row`, `try_phase`, `play_type`, `play_text`,
  `penalty_no_play`, `pos_team`.

- scores:

  Output of
  [`parse_score_rows()`](https://sclaversam.github.io/d3ballR/reference/parse_score_rows.md).

- teams:

  The two canonical team names.

- kickoffs:

  Output of
  [`assign_kickoffs()`](https://sclaversam.github.io/d3ballR/reference/assign_kickoffs.md)
  (refined by the kicker).

- actor_map:

  Output of
  [`build_actor_map()`](https://sclaversam.github.io/d3ballR/reference/build_actor_map.md).

- scorer:

  Output of
  [`scoring_team()`](https://sclaversam.github.io/d3ballR/reference/scoring_team.md):
  the team that scored each row's points (NULL: the scoring play's
  offense is used in rule 3).

## Value

Character vector: the corrected `pos_team`.
