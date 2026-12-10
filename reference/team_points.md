# Points each team scored in a built game, from `score_pts`

`score_pts` is from `pos_team`'s view: positive points went to
`pos_team`, negative points (a defensive TD, a safety) to
`def_pos_team`.

## Usage

``` r
team_points(g, team)
```

## Arguments

- g:

  One game's tibble from
  [`build_pbp()`](https://sclaversam.github.io/d3ballR/reference/build_pbp.md).

- team:

  Canonical team name.

## Value

Integer.
