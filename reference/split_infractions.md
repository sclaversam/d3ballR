# Split a play's penalty clause into individual infractions

One "PENALTY" clause can hold several infractions ("PENALTY CMU Holding
declined CMU Running Into The Kicker (...) 5 yards from UCHI47 to
CMU48"). Each infraction is a team token, a name, an optional (player),
then one of: "N yard(s) from X to Y", "N yard(s) to the X", "declined",
"off-setting"/"offsetting", or nothing but ", 1ST DOWN" (a foul with no
yardage printed, e.g. "PENALTY FMC Pass Interference, 1ST DOWN. NO
PLAY."; accepted, 0 yards). Team tokens match case-sensitively so a
lower-case word in a name can't pass as one. Enforcement yards come only
from "N yard(s) from/to", never from the play's "for N yards"
(convention 5).

## Usage

``` r
split_infractions(clause, tokens)
```

## Arguments

- clause:

  Character vector: text from the first "PENALTY" onward.

- tokens:

  The game's play-text team tokens (names of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md)'s
  output).

## Value

A list, one data frame per element of `clause`, with columns `token`,
`yards` (integer), `status` ("accepted", "declined", "offsetting"),
`shared` (TRUE for two teams' infractions printed with one ending; their
`yards` is the ending's total, or 0). A lone infraction with no ending
is accepted with `yards` NA.

## Details

The team code is followed by a space, or (in some host files) by the
infraction name with no space ("PENALTY CCHolding 10 yards ...", "MCUNR:
Unnecessary Roughness"). The clause is cut at each team code; when an
infraction is followed by a declined one that carries the enforcement
yards ("BEL Roughing The Passer BEL Offside declined 15 yards from
..."), the yards belong to the first.
