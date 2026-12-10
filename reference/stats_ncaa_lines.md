# Read a stats.ncaa.org play-by-play page saved from a browser

stats.ncaa.org blocks scripts (an Akamai 403 on the first request,
2026-11-17), so for the few games ncaa.com can't give (no play-by-play,
or a file that can't be built; Sam's rule, 2026-11-17) Sam saves the
game's "Play By Play" page from his browser into `data-raw/stats_ncaa/`.
This reads such a file into the same line table
[`ncaa_lines()`](https://sclaversam.github.io/d3ballR/reference/ncaa_lines.md)
makes from ncaa.com's JSON, so
[`ncaa_play_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_play_table.md)
and the rest of the parser run unchanged.

## Usage

``` r
stats_ncaa_lines(file)
```

## Arguments

- file:

  Path to the saved page.

## Value

A list: `lines` (as
[`ncaa_lines()`](https://sclaversam.github.io/d3ballR/reference/ncaa_lines.md):
`period`, `team_id`, `clock`, `drive_text`, `home_score`,
`visitor_score`, `text`), `teams` (`away`, `home`: the names on the
page's logos), `finals` (named integer, away and home), `date` (Date).

## Details

The page lists each quarter (`<h1>1st Quarter</h1>`), then its drives.
Each drive has a header (`<h5>`: the team's logo, the result, "14:55,
JHU45, 5 plays, 45 yards, 01:29" and the score after the drive, away -
home) and its plays, each a bold situation ("1st & 10 at JHU35") and the
StatCrew play text. So:

- `team_id` is the drive's team (its logo's name). As on ncaa.com, the
  kickoff that opens a drive is grouped with the receiving team; the
  parser opens drives at the "drive start" lines, not at `team_id`.

- `drive_text` is the situation in ncaa.com's spelling ("1 and 10 at
  JHU35"); a blank or "-" situation becomes NA.

- The score after each drive becomes the running score on the drive's
  last line (`home_score`, `visitor_score`); other lines are NA.

- `clock` is NA (the page has no per-line clock; the play text keeps any
  "clock MM:SS").
