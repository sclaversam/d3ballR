# Play-by-play schema (68 columns)

Every column of the per-game play-by-play CSVs in `pbp/{season}/{game_id}.csv`,
and the conventions needed to read them. Games are built from ncaa.com, or,
for the few it can't give, from a saved stats.ncaa.org page; the columns are
the same. How the files are built and checked
is in [`pipeline.md`](pipeline.md); how the schema got here is in
[`CHANGELOG.md`](CHANGELOG.md).

## What a file is

One file per game, **one row per event**, in game order. A row is one of:
- **a scrimmage snap**, including a snap wiped out by a penalty;
- **a kickoff**;
- **an extra point or two-point try**;
- **a dead-ball penalty with no snap** (false start, delay of game, ...).

Everything else in the play-by-play is read but not kept: quarter markers,
drive headers and summaries, timeouts, score lines, coin toss, spot
corrections. (For ncaa.com games, the quarter markers, drive headers and
score lines are rebuilt from ncaa.com's JSON first; see `pipeline.md`.) The pipeline uses those rows to work out the period, possession,
kickoff teams, score and clock.

Column names follow cfbfastR / nflfastR wherever an equivalent exists. Nothing
is specific to a team or season. The raw `situation` and `play_text` are kept
on every row, so any value can be traced back to its source.

## Reading a file

- **NA is an empty field.** Files are written with `write.csv(..., na = "")`,
  so read them with `read.csv(f, na.strings = "")`.
- **Types:** logical columns are `TRUE` / `FALSE`. `clock_*` columns are
  zero-padded `"MM:SS"` strings of time left in the quarter. `secs_left_*`
  columns are integers.
- **Team names** (`home`, `away`, `pos_team`, `def_pos_team`, `penalized_team`)
  use ncaa.com's short names ("Alfred St.", "Carnegie Mellon"), one name
  per team for the whole season.
  The raw `play_text` keeps each stat crew's own spelling and codes.

## Conventions

**Possession.** `pos_team` is the offense on a snap. On a **kickoff** it is the
**receiving** team, and `def_pos_team` is the kicking team, as in cfbfastR. On
punts and field goals the kicking team stays `pos_team`. A **try** (PAT or
two-point), and any penalty row between a score and the next kickoff, belongs
to the **scoring** team. The try's kicker or passer decides it when that player's team
is known from their other plays; otherwise the team that kicks off next, then
the score line.

**Drives.** A drive is one team's continuous possession. A kickoff is play 1 of
the receiving team's drive. A try stays on the drive of its scoring play, even
after a defensive touchdown. Each overtime possession is its own drive.

**`yards_gained` is play yards only.** It is the play's own "for N yards", read
from the text before any `PENALTY` clause; enforcement yardage never counts.
A 10-yard catch plus an 11-yard face mask is `yards_gained = 10` and
`penalty_yards_signed = +11`, never 21. It is the play's **net** yards: from
the snap spot to where the play ended. On a play with more than one carrier
(a lateral, or a fumble the offense recovers and advances) it is measured
from the snap to the play's last spot, not read from the "for N yards"
numbers, which StatCrew writes inconsistently on those plays. 6529845: "pass
complete for loss of 1 yard to the MUHL31, Dinardo for 18 yards to the
MUHL13" from the MUHL30 is `yards_gained = 17`.

**Yards and penalty add up to the ball's move.** On a play with an accepted
penalty, `yards_gained` + `penalty_yards_signed` is how far the ball moved
from the snap to the next snap (decided by Sam, 2026-11-28; it holds on
99.8% of plays, and the rest are spots the source gets wrong). So
`yards_gained` runs from the snap to the spot the penalty was enforced
from (the "from" in "N yards from X to Y"):
- a foul during the play counts the play only up to the foul. "Matthews
  rush middle for 63 yards gain (40) to the MCD02, PENALTY SAL Illegal
  Block in Back 10 yards from MCD25 to MCD35" is `yards_gained = 40`: the
  block came 40 yards downfield;
- a foul at the end of the play or after it leaves the whole play;
- a foul enforced from the snap makes it 0: "rush for 10 yards gain (-1)
  ... Holding 10 yards from CAR43 to WHEIL47" is `yards_gained = 0`,
  `penalty_yards_signed = -10`. The official statistic there is the
  number in parentheses (-1, a loss to the foul spot behind the line); it
  stays in `play_text`. A defensive foul the offense took instead of the
  play is 0 the same way.

Without a "from" spot (some host files print "10 yards to the CMU42"), a
number printed in parentheses after the play's yards is used if the
offense fouled and it isn't negative; otherwise the yards stay. A
touchdown that stood keeps its yards (a foul after it is enforced on the
try or kickoff). On an incomplete pass `yards_gained` is 0, so the penalty
is measured from the snap instead: "pass incomplete ... Illegal Forward
Pass 5 yards from ADR40 to ADR45" from the ADR41 is
`penalty_yards_signed = -4` (thrown a yard behind the line).

**Kick details.** The 5 kick yardage columns (`yds_kickoff`,
`yds_kickoff_return`, `yds_punted`, `yds_punt_return`, `yds_fg`) are read
from the play text before any `PENALTY` clause, like `yards_gained`. Return
yards are NA, not 0, when there was no return. How a kick ended (touchback,
out of bounds, fair catch, onside, downed) has no column; it is in
`play_text`.

**Penalty sign.** `penalty_yards_signed` is from `pos_team`'s view: positive
means the defense was flagged, negative means the offense was. Only accepted
infractions count. Two accepted ones are summed; offsetting penalties are 0.

**Both teams' fouls on one play.** StatCrew sometimes prints two teams'
fouls with one yardage, the two added up: "PENALTY CUA Holding F&M UNS:
Unsportsmanlike Conduct 25 yards from CUA31 to CUA36" is Catholic's 10 and
F&M's 15. `penalized_team` then names both ("Catholic; Franklin &
Marshall") and `penalty_yards_signed` is the ball's move between the two
spots, from `pos_team`'s view (+5 for Catholic). The same holds when
offsetting fouls come with one that is enforced ("CNU Holding ... CNU UNS
offsetting GC UNS offsetting 25 yards from GC41 to CNU34" is -25 for CNU).
How the yards split between the teams isn't printed, so it isn't recorded.

**A foul printed with no yards** ("PENALTY TLU Illegal Touch-Pass
(Camarillo,Caleb). NO PLAY.") still names its team in `penalized_team`;
`penalty_yards_signed` is NA. Worked examples of every penalty convention:
[`walkthrough.md`](walkthrough.md).

**Intentional grounding** is printed without yards ("PENALTY SFU
Intentional Grounding (Whitfield Jr.,Nick)."): it is loss of down at the
spot of the pass. `penalty_yards_signed` is read from the next snap ("3rd
and 5 at BUF8", then "4th and 18 at BUF21": -13), less any loss already in
the play (a scorer who writes "sacked for loss of 7 yards ... Intentional
Grounding" has it in the sack, so the penalty is 0). Only when the next
snap is the same offense's, one down later, with the distance grown by the
same yards; otherwise NA (19 of 112 in 2025).
One row is one play, so a row's fouls aren't counted separately; they are
all in `penalty_play_text`.

**No-play gating.** `penalty_no_play` is TRUE when the text says "NO PLAY" or
the row is a dead-ball penalty with no snap. StatCrew still prints the wiped-out
attempt in full ("... 54 yards ... TOUCHDOWN nullified by penalty ... NO
PLAY"), but none of it is credited:
- `yards_gained` is NA and `score_pts` is 0;
- every outcome flag is FALSE: `rush`, `pass_attempt`, `completion`, `sack`, `int`,
  `fumble_vec`, `turnover`, `downs_turnover`, `touchdown`, `safety`,
  `field_goal_attempt`, `field_goal_made`, `punt`, `scoring_play`.
- every kick yardage (`yds_kickoff`, `yds_punted`, `yds_fg`, and the return
  yards) is NA.

**Return touchdowns.** On a pick-six, fumble-return, blocked-punt or
punt-return touchdown, `pos_team` stays the team that lost the ball (as in
cfbfastR and nflfastR): `touchdown` is TRUE, `score_pts` is −6, and
`drive_result` says how the offense lost it (`INT`, `FUMBLE`, `BLOCKED
PUNT`, `PUNT`). Don't count touchdowns by `pos_team`; use `td_team`. Because
`pos_team` on a kickoff is the receiving team, a kickoff-return touchdown is
+6 with `td_team == pos_team`. To tell the cases apart:

| Play | `return_touchdown` | `td_team` | `score_pts` |
|---|---|---|---|
| Rushing / passing TD, own-fumble recovery, kicking-team muff recovery | FALSE | `pos_team` | +6 |
| Kickoff-return TD | TRUE | `pos_team` | +6 |
| Interception / fumble return, blocked punt, punt return TD | TRUE | `def_pos_team` | −6 |

"The defense scored" is `td_team == def_pos_team`.

**Score.** `pos_team_score` / `def_pos_team_score` are the score *before* the
play, summed from the parsed points of every earlier row. The printed score
lines are used only as a check (a stat crew sometimes skips one), and the
game total is reconciled against the final score. A PAT's "before" score
includes its touchdown.

**Down, distance, field position.**
- `yards_to_goal` is the distance to the opponent's end zone (own 25 → 75).
- `Goal_To_Go` is TRUE when the line to gain is the goal line. StatCrew writes this
  either literally ("1st and Goal at CMU06") or as a number equal to the
  distance to the goal ("1st and 4 at UC 4"); both count.
- Every down, distance and field-position column describes **this row's own
  snap**, from `pos_team`'s view. There is no "after the play" counterpart;
  to look at the next snap, take the next row. (`down_end`, `distance_end`
  and `yards_to_goal_end` were removed: they held the *next* snap's
  situation from *that* snap's offense view, so on a change of possession
  they silently measured toward the other end zone. The next snap's
  situation is still reported, labeled by team, in `checks/{season}/end_state.csv`.)

**New series.** `new_series` is TRUE on the **first snap row of each new
series** (the 1st-and-10 or 1st-and-goal row), never on the play that caused it.
- **Causes:** a kickoff, a change of possession (including each overtime
  possession), the previous play's yardage, or an accepted penalty. And
  one fallback: in regulation, when ncaa.com shows a 1st down for the same
  team right after a 2nd, 3rd or 4th down and no line causes it (a
  "TURNOVER ON DOWNS" the same team snaps after, offsetting fouls then
  "1st and 10", a false start on 3rd down then "1st and 10"), the source's
  1st down is taken as a new series: the causing line is usually missing
  (decided by Sam, 2026-11-25). The
  cause isn't in the output (cfbfastR's four `firstD_by_*` columns were
  dropped, 2026-11-25); `checks/{season}/first_downs.md` counts them.
- **First snap row:** it can be a `penalty_no_play` row, such as a false start
  right after a punt.
- **Dead-ball personal fouls between series:** a personal foul,
  unsportsmanlike conduct, unnecessary roughness, taunting, late hit or
  fight after the whistle, with no snap, is in neither series. By NCAA Rule
  5-2-7 its penalty is enforced *before* the new line to gain is set, so the
  new series (a fresh 1st and 10 from the enforced spot) starts at the snap
  after it. A false start, delay of game or illegal substitution comes
  after the ball is ready for play, so it *is* the first row of the series
  (and the snap after it is 1st and 15).
- **Replays:** a snap that replays the same down after a no-play penalty is
  never a series start.
- **Unflagged rows:** kickoffs, tries and mid-series snaps are FALSE.

**Suspect situations.** `down`, `distance`, `yards_to_goal` and `situation`
are what ncaa.com printed, never corrected. `situation_suspect` is TRUE on
every snap where they **contradict the plays in the file**, from the first
such snap to the end of its series (one wrong down shifts the rest): 1,311
rows in 2025 (0.6%). It doesn't say why. It can be a typo, a down counter
that skipped, or a line missing from the file; where the file can't tell,
the row is still marked. The cases:

1. **A new series that doesn't start at 1st down.** The play before
   reached the line to gain or the ball changed hands, but ncaa.com prints
   2nd down. 6462216:

   | play | situation | play_text | `new_series` | `situation_suspect` |
   |---|---|---|---|---|
   | 23 | 2nd and 2 at SRU20 | rush for 7 yards to the SRU13 | FALSE | FALSE |
   | 24 | 2nd and 10 at SRU13 | pass incomplete | TRUE | TRUE |
   | 25 | 3rd and 10 at SRU13 | pass incomplete | FALSE | TRUE |

2. **A 1st down with the wrong distance.** After a 1st down that didn't
   earn a new series (a false start, a short gain, a penalty), the next
   1st down's distance isn't the old one moved by the ball. 6529893:

   | play | situation | play_text | `situation_suspect` |
   |---|---|---|---|
   | 32 | 1st and 10 at TUF20 | PENALTY TUF False Start 5 yards from TUF20 to TUF15. NO PLAY | FALSE |
   | 33 | 1st and 10 at TUF15 | rush for 0 yards to the TUF15 | TRUE (should be 1st and 15) |
   | 34 | 2nd and 10 at TUF15 | PENALTY BCF Offside ... NO PLAY | TRUE |

   A dead-ball personal foul between series followed by 1st and 10 is
   **not** this case: that 1st and 10 is correct (Rule 5-2-7, above).
3. **A distance of zero or less** ("2nd and -5"): the line to gain was
   reached but the down didn't go back to 1st (6529853).
4. **A 1st down nothing in the file explains.** ncaa.com shows a 1st down
   right after a 2nd, 3rd or 4th down and no line causes it ("TURNOVER ON
   DOWNS" and the same team snaps next; a false start on 3rd and 4, then
   "1st and 10", 6461694). `new_series` is TRUE there (see New series), and
   so is this.
5. **A spot jump.** The snap is 3 or more yards from where the play before
   ended, with no penalty on that play (6461947: "rush for 6 yards to the
   WHTW29", then "1st and 10 at WHTW15"). Of 141,021 such snap pairs in
   2025, 140,758 match exactly. Plays with a penalty aren't checked, since
   spot fouls are enforced from elsewhere.

Use it to leave these rows out of anything that groups plays by down or
distance (3rd-down rates, a model with down as an input), or to check
whether they matter. A FALSE doesn't prove the situation is right: it only
means neither contradiction was found.

**Clock.** Two kinds of clock column:
- **Exact or NA:** `clock_start` and `clock_end` are the game clock at the
  snap and when the play ended, filled only when known exactly.
- **Always a range:** `clock_start_at_most` and `clock_start_at_least` are
  the most and least time that could have been left at the snap: at most
  11:25 and at least 10:48 left means the snap came somewhere in that span.
  When `clock_start` is known, all three are equal.

The range uses every known reading:
- drive starts, timeouts, quarter starts, score clocks;
- the clock some stat crews print at the start of each play ("(11:25) Shotgun
  ..."), which always falls between that play's snap and end.

Readings that contradict the others are dropped. Nothing is interpolated.

`secs_left_*` are the same four values as integer seconds left in the
game: `(4 − period) × 900` plus the quarter clock. Overtime is untimed, so all
clock and seconds columns are NA in periods 5+.

**Season and week.**
- `season` comes from the boxscore URL (`/seasons/{year}/`), never from the
  date. A January championship and the 2020 season (played in spring 2021)
  are labeled correctly.
- `season_type` is `"postseason"` after the season's regular-season end date.
  NCAA playoff and bowl games are both postseason.
- `week` is ncaa.com's scoreboard week. It counts on through the
  postseason (unlike cfbfastR, whose postseason restarts at 1).

## Columns

| # | column | type | definition | NA behavior | notes |
|---|---|---|---|---|---|
| 1 | `game_id` | character | The ncaa.com contest id, e.g. `"6461490"`. | Never NA. | Constant per file; the file name. Joins to the game list (`load_d3_games()`; see [The game list](#the-game-list-load_d3_games-14-columns)). Read it as character. |
| 2 | `season` | integer | Season year. | Never NA. | The season the game list belongs to, never read off the date (a January bowl or the Stagg Bowl is the season before). |
| 3 | `game_date` | character | Game date, `YYYY-MM-DD`. | Never NA. | |
| 4 | `week` | integer | Week of the season. | Never NA. | ncaa.com's scoreboard week. 2025: regular season weeks 1-12, tournament weeks 13-17, Stagg Bowl week 19. Use `season_type` to tell regular season from postseason. |
| 5 | `season_type` | character | `"regular"` or `"postseason"`. | Never NA. | Postseason for NCAA tournament games and any game after the regular-season end date (`inst/extdata/season_dates.csv`). All 2020 games are regular. |
| 6 | `home` | character | Home team. | Never NA. | ncaa.com's home team, ncaa.com's short name. |
| 7 | `away` | character | Away team. | Never NA. | ncaa.com's away team, ncaa.com's short name. |
| 8 | `home_team_conference` | character | Home team's conference that season, e.g. `"Centennial Conference"`. From ncaa.com's scoreboard tag, named through `inst/extdata/conference_names.csv`. | NA for a team with no D3 conference that season (independent, non-D3) or not yet looked up. | Membership is per season (Carnegie Mellon: PAC through 2024, Centennial from 2025). cfbfastR name. |
| 9 | `away_team_conference` | character | Away team's conference that season. | As `home_team_conference`. | cfbfastR name. |
| 10 | `conference_game` | logical | A regular-season game between two teams of the same conference. | Never NA: FALSE when a team has no D3 conference. | Playoff and bowl games between members are FALSE. cfbfastR name. |
| 11 | `play_index` | integer | Row order within the game, 1..N. | Never NA. | |
| 12 | `drive_number` | integer | Drive within the game, 1..N. | Never NA. | The opening kickoff starts drive 1. |
| 13 | `drive_play_number` | integer | Row's position within its drive, from 1. | Never NA. | A kickoff is always 1. |
| 14 | `period` | integer | Quarter 1-4; overtime periods 5, 6, 7, ... (one per OT period, two possessions each) | Never NA. | ncaa.com files all of overtime as one period; the OT periods are recovered from the possessions (`ot_periods()`). |
| 15 | `half` | integer | 1 for periods 1-2, 2 for periods 3+. | Never NA. | Overtime counts as the second half. |
| 16 | `clock_start` | character | Exact game clock at the snap (`"MM:SS"` left in the quarter). | NA when not known exactly; NA in overtime. | Known after a stop at a known reading (quarter start, timeout, drive start, score; carried through untimed rows to the next snap), or when the snap's range closes to one value. |
| 17 | `clock_end` | character | Exact game clock when the play ended. | NA when not known; NA in overtime. | The play's own "clock M:SS" (scores, field goals, some kickoffs), else, after a hand-over (punt, turnover, downs, missed / blocked FG, kickoff), the next drive's start time in the same quarter. |
| 18 | `clock_start_at_most` | character | The most time that could have been left at the snap. | Never NA in regulation; NA in overtime. | Latest known reading at or before the snap (15:00 if none). |
| 19 | `clock_start_at_least` | character | The least time that could have been left at the snap. | Never NA in regulation; NA in overtime. | Earliest known reading at or after the snap, including the play's own printed clock and `clock_end` (00:00 if none). |
| 20 | `secs_left_start` | integer | `clock_start` as seconds left in the game. | As `clock_start`. | `(4 − period) × 900` + quarter clock seconds. |
| 21 | `secs_left_end` | integer | `clock_end` as seconds left in the game. | As `clock_end`. | |
| 22 | `secs_left_start_at_most` | integer | `clock_start_at_most` as seconds left in the game. | NA in overtime. | |
| 23 | `secs_left_start_at_least` | integer | `clock_start_at_least` as seconds left in the game. | NA in overtime. | |
| 24 | `pos_team` | character | Team with the ball: the offense; the receiving team on a kickoff; the scoring team on a try. | Never NA. | Season-index spelling. |
| 25 | `def_pos_team` | character | The other team. | Never NA. | The kicking team on a kickoff. |
| 26 | `pos_team_score` | integer | `pos_team`'s score before the play. | Never NA. | |
| 27 | `def_pos_team_score` | integer | `def_pos_team`'s score before the play. | Never NA. | |
| 28 | `score_diff` | integer | `pos_team_score − def_pos_team_score`. | Never NA. | |
| 29 | `down` | integer | Down, 1-4. | NA on kickoffs and tries. | Parsed from `situation`. |
| 30 | `distance` | integer | Yards to go. | NA wherever `down` is NA. | On "and Goal" it is `yards_to_goal`. A PAT penalty can carry a placeholder "1st and 10". |
| 31 | `yards_to_goal` | integer | Yards to the opponent's end zone (own 25 → 75). | NA wherever `down` is NA. | |
| 32 | `Goal_To_Go` | logical | The line to gain is the goal line. | NA wherever `down` is NA. | Literal "and Goal", or `distance == yards_to_goal`. |
| 33 | `play_type` | character | What happened. Snaps: `rush`, `pass_complete`, `pass_incomplete`, `pass_intercepted`, `sack`, `kneel`, `punt_no_return`, `punt_with_return`, `punt_blocked`, `field_goal_good`, `field_goal_missed`, `field_goal_blocked`, `safety` (a row reading only "TEAM SAFETY", with no play described). Other rows: `kickoff`, `extra_point`, `two_point`, `penalty_no_play` (dead-ball penalty, no snap). | Never NA. | A snap wiped out by a penalty keeps its call (e.g. `pass_complete`); check `penalty_no_play`. |
| 34 | `scrimmage_play` | logical | The row has a down: a snap or a dead-ball penalty. | Never NA. | FALSE on kickoffs and tries. |
| 35 | `yards_gained` | integer | Yards gained on the play itself, penalty yardage excluded. | NA on no-play rows, and on interceptions, punts, field goals, kickoffs, tries (not defined yet). | Filled for `rush`, `pass_complete`, `sack`, `kneel`; 0 for `pass_incomplete`. Net from the snap to the last spot on laterals and recovered fumbles. With an accepted penalty, up to the spot it was enforced from, so `yards_gained` + `penalty_yards_signed` is the ball's move (see conventions). |
| 36 | `rush` | logical | Designed run: `rush` or `kneel`. | Never NA. | A sack is not a rush here (NCAA counts it as one). |
| 37 | `pass_attempt` | logical | Pass attempt: complete, incomplete, or intercepted. | Never NA. | Sacks and two-point passes are FALSE. cfbfastR name; cfbfastR's `pass` (not included) also counts sacks. |
| 38 | `completion` | logical | Completed pass. | Never NA. | |
| 39 | `sack` | logical | QB sacked. | Never NA. | |
| 40 | `int` | logical | Interception. | Never NA. | Always also `turnover`. |
| 41 | `fumble_vec` | logical | A fumble or muff, whoever recovered. | Never NA. | |
| 42 | `turnover` | logical | Possession lost by interception, lost fumble, turnover on downs, or a kickoff the kicking team recovered. | Never NA. | A blocked kick the kicking team gets back is not a turnover. Punts and field goals are not turnovers. |
| 43 | `downs_turnover` | logical | Turnover on downs. | Never NA. | "TURNOVER ON DOWNS" in the text, or a 4th-down play short of the line with the next snap by the other team. |
| 44 | `touchdown` | logical | A touchdown that counts. | Never NA. | Includes defensive return touchdowns. |
| 45 | `return_touchdown` | logical | A touchdown scored on a return: every defensive touchdown (interception or fumble return, blocked punt, punt return) and every kickoff-return touchdown. | Never NA. | nflfastR name. A punt the kicking team recovers in the end zone after a muff is a recovery, not a return (FALSE). |
| 46 | `td_team` | character | The team that scored the row's touchdown. | NA when `touchdown` is FALSE. | nflfastR name. `pos_team` when `score_pts` is +6, `def_pos_team` when −6. See **Return touchdowns** above. |
| 47 | `safety` | logical | A safety. | Never NA. | |
| 48 | `field_goal_attempt` | logical | Field goal attempted (good, missed, or blocked). | Never NA. | |
| 49 | `field_goal_made` | logical | Field goal good. | Never NA. | |
| 50 | `punt` | logical | Any punt. | Never NA. | |
| 51 | `yds_kickoff` | integer | Kickoff distance: "kickoff 59 yards". | NA off kickoffs and on no-play kickoffs. | Onside kicks included. cfbfastR name. |
| 52 | `yds_kickoff_return` | integer | Kickoff return yards: "return 21 yards", "return for loss of 7 yards". | NA when there was no return (touchback, fair catch, out of bounds), and off kickoffs. | The first return in the text. cfbfastR name. |
| 53 | `yds_punted` | integer | Punt distance: "punt 37 yards"; "punt loss of 7 yards" is −7. | NA off punts, on no-play punts, and on blocked punts with no distance printed. | cfbfastR name. |
| 54 | `yds_punt_return` | integer | Punt return yards. | NA when there was no return, and off punts. | As `yds_kickoff_return`. cfbfastR name. |
| 55 | `yds_fg` | integer | Field goal distance: "attempt from 35". | NA off field-goal attempts and on no-play attempts. | As printed by the stat crew. cfbfastR name. |
| 56 | `scoring_play` | logical | Points scored on the row. | Never NA. | `score_pts != 0`. A failed PAT is FALSE. |
| 57 | `score_pts` | integer | Points scored on the row, from `pos_team`'s view. | Never NA. | TD +6, FG +3, PAT +1, two-point +2, defensive TD −6, safety conceded −2, try returned by the defense −2. A punt the kicking team recovers in the end zone after a muff is +6. |
| 58 | `drive_result` | character | How the row's drive ended, repeated on every row of the drive. | Never NA. | `TD`, `FG`, `MISSED FG`, `BLOCKED FG`, `PUNT`, `BLOCKED PUNT`, `INT`, `FUMBLE`, `DOWNS`, `SAFETY`, `END OF HALF`, `END OF GAME`, `ONSIDE`. A defensive TD is labeled by how the offense lost the ball. |
| 59 | `new_series` | logical | The row is the first snap row of a new series. | Never NA. | Set by a kickoff, a change of possession (or a new overtime possession), the previous play reaching the line to gain, or an accepted penalty awarding a first down (a declined penalty never counts). A dead-ball personal foul between series is in neither; the series starts at the snap after it. See New series. cfbfastR has four `firstD_by_*` cause columns instead. |
| 60 | `situation_suspect` | logical | ncaa.com's `down`, `distance` or spot on this snap contradict the plays in the file (a new series printed as 2nd down, a 1st down with the wrong distance, a distance of 0 or less, a 1st down nothing explains, a spot jump of 3+ yards). TRUE from that snap to the end of its series. | Never NA; FALSE on rows without a down. | The printed values are kept; this says not to trust them. FALSE doesn't prove they're right. See Suspect situations. d3ballR only. |
| 61 | `penalty_flag` | logical | The row mentions a penalty. | Never NA. | |
| 62 | `penalty_yards_signed` | integer | Net accepted penalty yards, from `pos_team`'s view. | NA with no penalty or when every infraction was declined. | + = defense flagged, − = offense flagged; offsetting = 0. Both teams' fouls printed with one yardage: the ball's move between the spots. On an incomplete pass, measured from the snap. Intentional grounding: from the next snap (see conventions). |
| 63 | `penalized_team` | character | Team that committed the penalty. | NA with no penalty. | Both teams joined with `"; "` when offsetting or accepted on both. |
| 64 | `penalty_no_play` | logical | A penalty nullified the snap, or there was no snap. | Never NA. | See No-play gating. |
| 65 | `penalty_declined` | logical | Every infraction on the row was declined. | NA when `penalty_flag` is FALSE. | |
| 66 | `penalty_play_text` | character | Raw penalty clause, from the first "PENALTY" on. | NA with no penalty clause. | cfbfastR name (its `penalty_text` is a TRUE/FALSE flag). |
| 67 | `situation` | character | Raw down-and-distance text, verbatim. For ncaa.com games it is rebuilt from ncaa.com's `driveText` ("2 and 9 at 28" becomes "2nd and 9 at CMU28": the yardline team is recovered from the play text, and a blank distance is recomputed from the line to gain). | Empty (NA on read) on kickoffs and tries. | Audit column. |
| 68 | `play_text` | character | Raw play description, verbatim. One exception: a try that ncaa.com has no line for, but that its running score or scoring summary proves was good, is added as "kick attempt good [added by d3ballR: ...]" (or "two-point attempt good [...]") with the reason in brackets. | Never NA. | Audit column. |

## The game list (`load_d3_games()`, 14 columns)

One row per game on ncaa.com's Division III scoreboards. It ships with the
package (`inst/extdata/games/{season}_games.csv`, with the conferences
joined from `{season}_conferences.csv`). **For results, use this table, not
the play-by-play:** a game called early can have an agreed final that its
plays don't add up to (2025: CWRU at Rowan).

| # | Column | Type | Definition | NA when | Notes |
|---|---|---|---|---|---|
| 1 | `game_id` | character | The ncaa.com contest id. | Never NA. | Joins to the play-by-play. |
| 2 | `season` | integer | Season year (the fall it starts in). | Never NA. | |
| 3 | `game_date` | character | `"YYYY-MM-DD"`. | Never NA. | |
| 4 | `week` | integer | ncaa.com's scoreboard week. | Never NA. | Counts on through the postseason (2025: Stagg Bowl in week 19). |
| 5 | `season_type` | character | `"regular"` or `"postseason"`. | Never NA. | As in the play-by-play. |
| 6 | `bracket_round` | integer | NCAA tournament round: 1 for the first, 6 for the Stagg Bowl. | Not a tournament game. | |
| 7 | `home` | character | Home team, ncaa.com's short name. | Never NA. | |
| 8 | `away` | character | Away team. | Never NA. | |
| 9 | `home_score` | integer | Home team's final score. | No score anywhere (none in 2025). | From ncaa.com's scoreboard. For a game the scoreboard shows no score for, the final printed on the stats.ncaa.org page the game was built from (2025: the 6 week-1 games ncaa.com has no play-by-play for). Never worked out from the plays. |
| 10 | `away_score` | integer | Away team's final score. | As `home_score`. | As `home_score`. |
| 11 | `winner` | character | The winning team's name, or `"tie"`. | No score. | 2025's one tie: CWRU at Rowan (`6496410`), stopped by thunderstorms in the 3rd quarter and declared 17-17. Not a cfbfastR column. |
| 12 | `home_team_conference` | character | Home team's conference that season. | Non-D3 team or independent. | Full name, e.g. "Centennial Conference". |
| 13 | `away_team_conference` | character | Away team's conference. | As above. | |
| 14 | `conference_game` | logical | A regular-season game between two teams of the same conference. | Never NA. | As in the play-by-play. |

## The team list (`load_d3_teams()`, 6 columns)

One row per team per season: every team in that season's game list. It
includes D3 teams' non-D3 opponents; `d3` says which are Division III.
2025: 280 teams, 239 in a D3 conference, 241 D3 in all (Keystone and Anna
Maria are independents), 39 not.

| # | Column | Type | Definition | NA when | Notes |
|---|---|---|---|---|---|
| 1 | `season` | integer | Season year. | Never NA. | A team that changes conference has one row per season. |
| 2 | `team` | character | ncaa.com's short name, as `teams =` takes it. | Never NA. | Teams are matched across seasons by this name. |
| 3 | `conference` | character | The team's D3 conference that season. | No D3 conference: an independent or a non-D3 opponent (2025: 41). | Its most common tag on that season's scoreboards, named through `inst/extdata/conference_names.csv`. |
| 4 | `conference_code` | character | The conference's code ("CC"). | As `conference`. | |
| 5 | `d3` | logical | TRUE for a Division III team. | A team with no ncaa.com tag that hasn't been checked (none in 2025). | From the tag where there is one: a D3 conference or "diii-independent" is TRUE, a D-I or D-II conference FALSE. Untagged teams come from `inst/extdata/team_divisions.csv`, checked by hand with a source for each (2025: 20 teams; only Anna Maria is D3, the rest are NAIA, USCAA or NCCAA schools). |
| 6 | `ncaa_conference_tag` | character | ncaa.com's conference tag: "centennial", "diii-independent", or a D-I / D-II conference such as "nec". | ncaa.com gave none (2025: 20 teams, mostly NAIA opponents). | Raw source value, to see why `conference` is NA. |

## The conference list (`load_d3_conferences()`, 4 columns)

One row per D3 conference per season: the names and codes `conference =`
takes. 2025: 29 conferences.

| # | Column | Type | Definition | NA when | Notes |
|---|---|---|---|---|---|
| 1 | `season` | integer | Season year. | Never NA. | |
| 2 | `conference` | character | Full name ("Centennial Conference"). | Never NA. | |
| 3 | `conference_code` | character | Code ("CC"). | Never NA. | |
| 4 | `n_teams` | integer | Teams in the conference that season. | Never NA. | Counted from `load_d3_teams()`. |
