# ncaa.com scoreboard contests in ncaa-api's `games[].game` layout

Mirrors `convertToOldFormat()` in henrygd/ncaa-api
(`src/scoreboard/scoreboard.ts`) for the fields d3ballR reads: `gameID`,
`startDate` (as ncaa.com gives it, "MM/DD/YYYY"), `bracketRound` (the
contest's `roundNumber`, "" if none), and per team `score` (text, "" if
none), `names` (`short`, `char6`, `seo`), `winner`, `seed`, `rank`, and
`conferences[[1]]$conferenceSeo`. A contest without both a home and an
away team is dropped, as ncaa-api does.

## Usage

``` r
ncaa_gql_scoreboard(contests)
```

## Arguments

- contests:

  The reply's `data$contests` (a list).

## Value

A list with element `games`.
