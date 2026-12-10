# Flatten an ncaa.com play-by-play JSON into one row per line

ncaa.com nests lines by period, then by "possession" block (each block
carries a `teamId`), then by play. Each play has `playText` (the
StatCrew text), `driveText` (the down, distance and yardline *before*
the play, e.g. "2 and 9 at 28"), `homeScore` / `visitorScore` (the score
*after* the play) and `clock`. A line identical to the one before it in
every field (ncaa.com sometimes repeats one) is dropped.

## Usage

``` r
ncaa_lines(j)
```

## Arguments

- j:

  Parsed JSON from
  [`fetch_ncaa_json()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_json.md).

## Value

A data frame: `period`, `team_id`, `clock`, `drive_text`, `home_score`,
`visitor_score` (integer, NA where ncaa.com leaves them null), `text`.
