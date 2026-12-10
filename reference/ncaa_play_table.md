# Rebuild the (situation, play) table from ncaa.com lines

The rest of the pipeline reads a two-column play table (`situation`,
`play`), the layout of a StatCrew play-by-play page, so ncaa.com's lines
are turned into that table:

## Usage

``` r
ncaa_play_table(lines, teams, final_total = NULL, scoring = NULL)
```

## Arguments

- lines:

  Output of
  [`ncaa_lines()`](https://sclaversam.github.io/d3ballR/reference/ncaa_lines.md).

- teams:

  A data frame with `team_id`, `name` (canonical name) and `ncaa_home`
  (ncaa.com's home team, whose score is `homeScore`) for the two teams.

- final_total:

  Both teams' final points together, for games with no running score
  (see above), or NULL.

- scoring:

  ncaa.com's scoring summary as
  [`ncaa_scoring_entries()`](https://sclaversam.github.io/d3ballR/reference/ncaa_scoring_entries.md)
  returns it, for games with no running score, or NULL.

## Value

A tibble with `situation` and `play`: the (situation, play) table the
parser reads
([`classify_plays()`](https://sclaversam.github.io/d3ballR/reference/classify_plays.md)).

## Details

- `situation` is rebuilt from `driveText`: "2 and 9 at 28" becomes "2nd
  and 9 at DCFB28". ncaa.com usually leaves the yardline's team out, so
  it is recovered from the play text. In order: a spot with that number
  in the row's own text ("PENALTY ... from JUN35 to ..."); for rows
  between a score and its kickoff, the side the kickoff is kicked from;
  otherwise, of the two sides of the field ("DCFB28" or "RMCFB28"), the
  one that matches the last spot the text mentioned (the previous play's
  "to the DCFB28", a penalty's "... to DCFB28"), else the one nearer it.
  Spots a pass was only thrown to or caught at don't count, nor do spots
  of a play wiped out by a penalty ("NO PLAY"). The two team tokens are
  the two most common in the game's text.

- When the distance is blank (the tournament-game format), it is worked
  out from the line to gain: 10 yards past the spot where the series
  started, or goal to go. Snaps whose downs repeat with "NO PLAY" keep
  the same series.

- Kickoffs and tries get a blank situation, as in a StatCrew page.

- Rows a StatCrew page has and ncaa.com's lines don't are added: a
  quarter marker ("1st", ..., "OT") at the start of each period, a drive
  header ("TEAM at MM:SS") before each "drive start" line, and a score
  line ("AWAY 7, HOME 0") after each scoring sequence, from ncaa.com's
  running score. A header and a "TEAM drive start at." line are also
  added when a different team snaps: always in games with no "drive
  start" lines at all (the tournament format), otherwise only on the
  game's first snap, after a kickoff, on the first snap of an overtime
  period, or right after a snap that can end a possession (a punt,
  turnover, 4th down not converted, or touchdown); ncaa.com's `teamId`
  is wrong on some single lines, so it isn't trusted mid-drive.

- ncaa.com leaves out some extra-point kicks. When a touchdown is
  followed by no try line before the next kickoff or snap, and
  ncaa.com's score has risen by exactly 1 by then, a line
  `"kick attempt good [...]"` is added after the touchdown (after its
  last try line) and labelled as added (see `ncaa_added_try_text`). Some
  games (every Carnegie Mellon home game in 2025) have no running score
  at all. There, ncaa.com's scoring summary (`scoring`) decides: it
  lists every good try ("XP", "TPC") after its touchdown, matched here
  by period and clock, and leaves out tries that failed. A touchdown
  with no try line gets a good kick (`ncaa_added_try_text_summary`) or a
  good two-point try (`ncaa_added_two_point_text`) when the summary
  lists one, and nothing when it doesn't. Touchdowns the summary doesn't
  list (or every one, when there is no summary) fall back to the final
  score: when it is short by exactly one point per such touchdown, a
  good kick is added after each (`ncaa_added_try_text_final`). Anything
  else is left alone and shows up in the score reconciliation.

Team names are each team's own drive-start spelling (the most common
"TEAM drive start" name on lines with its `teamId`), else ncaa.com's
short name.
