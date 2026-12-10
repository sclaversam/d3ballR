# ncaa.com's scoring summary as one row per entry

ncaa.com's scoring summary as one row per entry

## Usage

``` r
ncaa_scoring_entries(j)
```

## Arguments

- j:

  Parsed JSON of `/game/{contest}/scoring-summary`.

## Value

A data frame: `period` (1, 2, ... in the summary's order), `quarter`
(the real period, from the title: 1-4, OT = 5, 2OT = 6; differs from
`period` when a quarter had no scoring), `team_id`, `time` ("MM:SS",
blank on tries), `type` ("TD", "XP", "TPC", "FG", ...), `text`. Only
good tries are listed.
