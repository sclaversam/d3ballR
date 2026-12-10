# Correct header-decided kickoffs using where the ball landed

A kickoff of 30 yards or more comes down on the receiving team's side of
the field. When the drive header decided a kickoff
([`assign_kickoffs()`](https://sclaversam.github.io/d3ballR/reference/assign_kickoffs.md),
rule "header") but the ball landed on the side of the team the header
says kicked, and that team snaps next, the header is wrong and the
landing team received. "M.Jesch kickoff 54 yards to the CROWN11 R.Criner
return 14 yards to the CROWN25", then Crown's snap (6529861, a playoff
file whose header names Wheaton). Not used on onside kicks, fumbles,
muffs, recoveries or touchdowns (the other team can snap next there), or
when the kicker's team is known (rule "kicker" already decided).

## Usage

``` r
refine_kickoffs_by_landing(kickoffs, kept, text_team, teams)
```

## Arguments

- kickoffs:

  Output of
  [`refine_kickoffs_by_kicker()`](https://sclaversam.github.io/d3ballR/reference/refine_kickoffs_by_kicker.md).

- kept:

  Kept rows with `row`, `play_text`, `down`, `pos_team`.

- text_team:

  Output of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md).

- teams:

  The two canonical team names.

## Value

`kickoffs`, with `kicking_team`, `receiving_team`, `rule` ("landing")
and `disagreement` updated where the landing spot decides.
