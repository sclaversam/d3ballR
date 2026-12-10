# Carry a dropped placeholder's bracket round to the real game

ncaa.com can list a tournament game twice: the real contest with no
bracket round, and a placeholder dated outside the season that has the
round (2025: the Stagg Bowl is 6534822, round blank, beside placeholder
6529906 dated 2025-01-04, round 6). The placeholder is dropped by
[`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md);
this gives its round to the kept game between the same two teams (either
home team) that has no round and is dated on or after the first
tournament game. Only when exactly one game fits; otherwise nothing
changes.

## Usage

``` r
placeholder_bracket_round(sb, placeholders)
```

## Arguments

- sb:

  Kept scoreboard rows (`date`, `home`, `away`, `bracket_round`).

- placeholders:

  Dropped rows dated outside the season (same columns).

## Value

`sb$bracket_round`, with the carried rounds filled in.
