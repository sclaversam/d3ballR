# Swap back team ids that a file attaches to the wrong team

Compares each "TEAM drive start" line's name with ncaa.com's two team
names (`nameShort`, `name6Char`, `seoname`, ignoring case and
punctuation). If most of the lines that name a team clearly carry the
other team's id, every id in the game is swapped.

## Usage

``` r
ncaa_unswap_team_ids(team_id, starts, tm)
```

## Arguments

- team_id:

  Line team ids.

- starts:

  Drive-start names per line (NA elsewhere).

- tm:

  ncaa.com's `teams` list from the play-by-play JSON.

## Value

`team_id`, swapped or unchanged.
