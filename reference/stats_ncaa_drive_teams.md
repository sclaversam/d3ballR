# Each drive's team, from its "drive start" line

A drive header's team is wrong on some pages: from some point on, each
header sits one group of plays off (6461614, second half: the plays
under "Salve Regina PUNT 14:53" are UMass Dartmouth's, and "Salve Regina
drive start at 10:23" sits under the header before "Salve Regina TD
10:23"). So:

1.  A group of plays whose "TEAM drive start at" line names exactly one
    of the two teams (names compared lower-case, letters and digits
    only, one contained in the other: "Mass.-Dartmouth" for "UMass
    Dartmouth") takes that team. Its offset to the headers is the header
    (this one, the next or the previous) with that team and a start
    clock equal to its "drive start at" clock.

2.  A group with no such line takes the team of the header at the offset
    of the nearest such group (the earlier one on a tie; offset 0 when
    there is none).

## Usage

``` r
stats_ncaa_drive_teams(
  lines,
  teams,
  header_team = character(),
  header_clock = character()
)
```

## Arguments

- lines:

  [`stats_ncaa_lines()`](https://sclaversam.github.io/d3ballR/reference/stats_ncaa_lines.md)'s
  lines, with a `drive` number (the group's header index).

- teams:

  The two team names on the page.

- header_team, header_clock:

  Each header's team and start clock.

## Value

The corrected `team_id` vector.
