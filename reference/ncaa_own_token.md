# Which yardline token is each team's own side (ncaa.com lines)

Same vote as
[`infer_own_side()`](https://sclaversam.github.io/d3ballR/reference/infer_own_side.md):
on consecutive snaps by one team on one token, the yard number goes up
on the team's own side.

## Usage

``` r
ncaa_own_token(team_id, token, yard, tokens)
```

## Arguments

- team_id, token, yard:

  Snap rows.

- tokens:

  The game's two tokens.

## Value

Named character vector: names are team ids, values tokens.
