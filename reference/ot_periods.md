# Number the overtime periods 5, 6, 7, ... (cfbfastR's convention)

ncaa.com files every overtime period under one "Overtime(1)" period, so
all OT rows arrive as period 5. Each OT period is two possessions, one
per team, and every possession starts with a 1st and 10 at the
opponent's 25. A possession starts at the first OT snap; at the first
snap after a try, a scoring play, a field goal attempt or a turnover;
and after a 4th down, at the next snap if the team changed or it's a
fresh 1st and 10 at the 25 (`yards_to_goal` 25, or 75 when the source's
side is wrong), since a converted 4th down goes on. A team change alone
doesn't start one: ncaa.com's team tag is wrong on some single lines
(6462317 play 154). From the 3rd OT on, a period can be two two-point
tries with no snap; each such try (one not after a touchdown) is its own
possession. Possessions 1-2 are period 5, 3-4 period 6, and so on; tries
go with the possession before them.

## Usage

``` r
ot_periods(kept)
```

## Arguments

- kept:

  Kept rows with `period`, `play_type`, `down`, `distance`,
  `yards_to_goal`, `scoring_play`, `turnover`, `try_phase`.

## Value

The `period` vector, overtime renumbered.
