# Correct kickoffs using the kicker's team

The kicker named on a kickoff is on the kicking team. When the kicker's
team is known
([`build_actor_map()`](https://sclaversam.github.io/d3ballR/reference/build_actor_map.md))
it decides the kicking team, and if the next drive belongs to that same
team, the kicking team recovered (an onside kick, or a return fumble),
even when the text never says "recovered by". Example: "Jesch,Mateo
onside kickoff 12 yards to the WHE47." followed by a Wheaton drive. A
kickoff touchdown has no next drive: there the try right after it
decides, when its kicker (or passer / rusher) is on the kicking team
("Adrogue,Matias onside kickoff 2 yards to the WASHU37 TOUCHDOWN" then
"Adrogue,Matias kick attempt good", 6461646).

## Usage

``` r
refine_kickoffs_by_kicker(kickoffs, kept, actor_map, teams)
```

## Arguments

- kickoffs:

  Output of
  [`assign_kickoffs()`](https://sclaversam.github.io/d3ballR/reference/assign_kickoffs.md).

- kept:

  Kept rows with `row`, `play_text`.

- actor_map:

  Output of
  [`build_actor_map()`](https://sclaversam.github.io/d3ballR/reference/build_actor_map.md).

- teams:

  The two canonical team names.

## Value

`kickoffs`, with `kicking_team`, `receiving_team`, `kicker_recovered`,
`rule`, `disagreement` updated where the kicker decides.
