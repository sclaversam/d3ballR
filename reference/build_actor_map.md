# Which team each player name belongs to, learned from plays with a known team

Training rows: snaps (their offense is known from the drive headers),
and ordinary kickoffs decided by the drive header (the kicker is on the
kicking team). Onside kicks are left out, since those are what the map
is used to check. A name is mapped when at least 80% of its plays agree.

## Usage

``` r
build_actor_map(kept, kickoffs)
```

## Arguments

- kept:

  Kept rows with `play_type`, `play_text`, `pos_team`, `row`.

- kickoffs:

  Output of
  [`assign_kickoffs()`](https://sclaversam.github.io/d3ballR/reference/assign_kickoffs.md).

## Value

Named character vector: player name -\> team.
