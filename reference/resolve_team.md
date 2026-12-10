# Resolve a team reference (name, situation token, or play-text token)

Coin-toss rows mix full names ("Carnegie Mellon wins toss") with
situation tokens ("UC will receive"); recovery and penalty clauses use
play-text tokens ("recovered by UCHI"). This looks a reference up in
each map in turn.

## Usage

``` r
resolve_team(x, team_map, own_side, text_team)
```

## Arguments

- x:

  Character vector of references.

- team_map:

  Output of
  [`build_team_map()`](https://sclaversam.github.io/d3ballR/reference/build_team_map.md).

- own_side:

  Output of
  [`infer_own_side()`](https://sclaversam.github.io/d3ballR/reference/infer_own_side.md)
  (team -\> situation token).

- text_team:

  Output of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md)
  (play-text token -\> team).

## Value

Character vector of canonical team names (NA if unresolved).
