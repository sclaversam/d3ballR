# Changelog

How the play-by-play got to its current form, with the decisions that matter
for reading it. Newest first. Current definitions are in
[`schema.md`](schema.md); how to run and check the pipeline is in
[`pipeline.md`](pipeline.md).

## `load_d3_teams()` gets a `d3` column

Decided by Sam (2026-12-10). `d3` is TRUE for a Division III team, with no
unknowns in 2025: 241 D3 teams, 39 not. It comes from ncaa.com's
conference tag where there is one (a D3 conference or "diii-independent"
is D3; a D-I or D-II conference is not). The 20 teams ncaa.com leaves
untagged were each checked by hand against a source (the NAIA's 2025
rankings, conference results, school sites) and recorded in
`inst/extdata/team_divisions.csv` with the affiliation and source URL:
Anna Maria is NCAA D3; Apprentice (USCAA), Virginia-Lynchburg (NCCAA) and
17 NAIA schools are not. Internal `team_is_d3()` applies the rule; an
untagged team in a later season that hasn't been checked is NA. Found while
checking: Anna Maria joined the MASCAC in 2025, but ncaa.com gives it no
conference tag, so its `conference` stays NA (the source's value).

## Two lookup functions: `load_d3_teams()` and `load_d3_conferences()`

Decided by Sam (2026-12-09). Two new user functions, for the spellings
`teams =` and `conference =` take; nothing in the play-by-play or the game
list changes.

- **`load_d3_teams(seasons, conference)`:** one row per team per season,
  every team in the game list (2025: 280), with `conference`,
  `conference_code` and `ncaa_conference_tag` (ncaa.com's raw tag).
  Non-D3 opponents are included (Sam's question, answered: they are valid
  `teams =` values). Their conference is NA, as for D3 independents.
  There's no D3 flag: 20 teams have no tag at all, so the data can't say
  which of them are D3.
- **`load_d3_conferences(seasons)`:** one row per D3 conference per season
  with `n_teams` (2025: 29 conferences, 239 teams).
- **Defaults follow the data:** the four loaders default to
  `latest_season()`, the newest game list shipped in
  `inst/extdata/games/`, so releasing a new season changes the default
  without code changes.

Name kept as `load_d3_teams()` (not `load_d3_team_info()`) to match the
other loaders; "d3" names the dataset, as in `load_d3_games()`.

## Game list: a `winner` column, and every final score

Decided by Sam (2026-12-09). Two changes to `load_d3_games()`; the
play-by-play doesn't change.

- **Every game has its final score.** ncaa.com's scoreboard shows no score
  for the 6 week-1 games it has no play-by-play for, so their `home_score`
  and `away_score` were NA. `build_season()` now fills a missing score
  from the final printed on the stats.ncaa.org page the game was built
  from (new internal `fill_game_list_scores()`), and writes it into
  `{season}_games.csv`. Scores the scoreboard gives are never replaced,
  and a final worked out from the plays is never used, so the game list
  stays a check on the play-by-play. 2025: 6 filled, 0 left NA.
- **`winner`:** the winning team's name, `"tie"`, or NA with no score.
  2025: 674 home wins, 588 away wins, 1 tie (CWRU at Rowan, called for
  weather and declared 17-17). Not a cfbfastR column.

The help page, `schema.md` (a new section for the game list's 14
columns), the README and Getting started say to use the game list for
results: CWRU at Rowan's plays add up to Rowan 17-14, but the official
result is a tie.

## CWRU at Rowan was called and declared a tie, not missing its 4th quarter

Corrected 2026-12-09 (no change to the play-by-play). The one game that
doesn't reconcile, CWRU at Rowan (`6496410`, 2025-09-06), was described as
"missing its 4th quarter at the source". Sam asked whether the game had
really stopped early, and it had: play was stopped by thunderstorms with
2:07 left in the 3rd quarter, Rowan leading 17-14, and after about four
hours of delays the coaches, officials and athletic directors declared a
17-17 tie (CWRU and Rowan athletics releases, 2025-09-06). The play-by-play
ends in the 3rd quarter at 17-14, so it is complete; the final was agreed,
not scored, which is why the plays can't add up to it. The game stays in
`known_exceptions.csv` with the corrected reason, and the README, Getting
started, `pipeline.md`, `walkthrough.md`, the candidates file and the build
report's wording ("known exceptions", not "known source gaps") now say so.

## `conference` argument in the three user functions

Decided by Sam (2026-11-28): `load_d3_pbp()`, `load_d3_games()` and
`build_season()` take `conference`, a name or code ("Centennial
Conference" or "CC", any capitalisation). It keeps every game a
conference's teams played, non-conference and playoff games included (the
Centennial's 2025: 60 games; its 28 conference games are
`conference_game`). With `teams` too, games matching either are kept. A
misspelled name gets a suggestion. `load_d3_games()` also gets `teams`.
`build_season()` reads the conference table before choosing games (from
the cached scoreboards, so no new requests); `build_season(2025,
conference = "CC")` from the cache gives 60 games identical to their rows
in the release file. New internal `keep_games()` and `match_conferences()`.
`scripts/build_season.R --conference CC` passes it straight through. No
output changed. In `build_season()`, `conference` comes right after
`teams`, so `max_requests`, `delay`, `out_dir` and `check_dir` should be
named.

**Follow-up:** `load_d3_games()` now has `conference_game` too (it was only
in the play-by-play), so `cc <- load_d3_games(2025, conference = "CC");
cc[cc$conference_game, ]` gives the 28 games. Same rule as the
play-by-play (same conference, regular season); the two agree on all 1,263
games.

## Kickoffs by where the ball landed; the line to gain in playoff files; a ball-movement report

Asked by Sam (2026-11-28). Worked examples: [`walkthrough.md`](walkthrough.md)
sections 1-3. 1,262 of 1,263 still reconcile.

- **Kickoffs** (`refine_kickoffs_by_landing()`, new). Of 100 kickoffs whose
  clues disagree, 90 were right as decided (checked against the team that
  snaps next, allowing for onside kicks, fumbles and return touchdowns) and
  10 wrong. A kickoff of 30+ yards lands on the receiving team's side; when
  the drive header decided it but the ball landed on the side of the team
  it says kicked, and that team snaps next (no onside, fumble, muff,
  recovery or touchdown), the landing team received. 8 kickoffs (6529861
  plays 12, 31, 80, 113; 6461849; 6461885; 6529880; 6529892): `pos_team`
  and what follows it (score columns, `drive_result`, drive numbers). Rule
  "landing" in `kickoff_possession.csv`. 2 left (6461968, 6529897): the
  kicker's name and the landing spot agree, but the other team snaps next;
  probably a missing play.
- **Playoff files' distance** (`ncaa_play_table()`). The rebuild from the
  line to gain counted only snaps as "the row before", so a series opening
  with a no-play penalty reset the line to gain from the spot after it
  (6529890: "1st and 10 at EC23" after a false start, then "3rd and -1"),
  and a drive-start row's 1st and 10 was skipped where the file drops each
  drive's first play (6529867: "2nd and 10" for 2nd and 6). Now every row
  with a down counts, and a line that is only a penalty is no snap with or
  without "NO PLAY" (6529853, `is_no_play()`). 16 games: `distance` /
  `situation` on 76 rows, `new_series` 8, `situation_suspect` 52. Series
  exceptions 144 -> 128 (the "source printed 1st and 10 after a penalty"
  ones in playoff files were our rebuild); `situation_suspect` rows 1,312
  -> 1,260.
- **`checks/{season}/ball_movement.csv`** (new): the plays where
  `yards_gained` + `penalty_yards_signed` isn't the ball's move to the next
  snap, with a cause; summary in `build_report.md`
  (`ball_movement_breaks()`, `ball_movement_checked()`). 2025: 312 of
  144,181 (269 no penalty, 43 with a penalty, all source spot errors).

## Yards and penalty add up to the ball's move

Full worked examples of each change: [`walkthrough.md`](walkthrough.md).
Decided by Sam (2026-11-28). A box-score comparison of the Centennial games
(53 of 60 box scores; ncaa.com errors on 7) showed rushing totals too high
on plays with a penalty. Box scores themselves proved unreliable
(interceptions credited to the intercepting team in 3 playoff games,
punting yards that don't match their own average), so the fixes are
checked against the play text and the next snap instead. The rule: on a
play with an accepted penalty, `yards_gained` + `penalty_yards_signed` is
the ball's move from the snap to the next snap. It now holds on 143,868 of
144,186 plays where the same offense snaps next (99.78%); plays with a
penalty that break it went from 188 to 42, every one a spot the source
gets wrong (a next snap elsewhere than the penalty's "to" spot, offsetting
fouls that moved the ball, penalties with no yards or spots).

- **`yards_gained` runs to the spot the penalty was enforced from** (the
  "from" in "N yards from X to Y"): a foul during the play counts the play
  up to the foul ("rush middle for 63 yards gain (40) ... Illegal Block in
  Back 10 yards from MCD25" is 40, not 63); a foul enforced from the snap
  makes it 0 ("rush for 10 yards gain (-1) ... Holding 10 yards from
  CAR43" is 0; the official -1, a loss to the foul spot behind the line,
  stays in `play_text`). 332 plays change: 266 to the foul spot (245 runs,
  17 catches, 4 sacks) and 66 to 0 (38 runs, 22 catches, 6 sacks); 297
  are the offense's fouls, 35 the defense's taken instead of the play. An
  earlier version that day used the official loss behind the line; it
  broke the rule on those plays, so it was changed. `spot_foul_yards()`,
  after `net_multi_carrier_yards()`.
- **Both teams' fouls printed with one yardage** ("CUA Holding F&M UNS 25
  yards from CUA31 to CUA36", 10 + 15) were read as the first team's alone,
  with the sum as its yards. Now `penalized_team` names both and
  `penalty_yards_signed` is the ball's move between the spots (+5 for
  Catholic). Also offsetting fouls with an enforced one (6461810: 0 became
  -25). 31 rows. `split_infractions()` keeps both infractions (`shared`);
  `penalty_spots()` reads the spots.
- **Penalty on an incomplete pass enforced away from the snap** is
  measured from the snap ("Illegal Forward Pass 5 yards from ADR40 to
  ADR45" from the ADR41 is -4). 15 rows. `incomplete_pass_penalty_yards()`.
- **Intentional grounding** (printed with no yards, so NA) is read from the
  next snap when it agrees: the same offense, one down later, the distance
  grown by the same yards; less any loss already in the play (on "sacked
  for loss of 7 yards ... Intentional Grounding" it is 0). 70 rows filled,
  19 left NA where the next snap contradicts it. `grounding_yards()`.
- **A foul printed with no yards gets its team.** The penalty reader kept
  a foul only if it had an ending (yards, "declined", "offsetting", ", 1ST
  DOWN"), so "PENALTY TLU Illegal Touch-Pass (Camarillo,Caleb). NO PLAY."
  had `penalized_team` NA. A clause whose fouls are all one team's, none
  with an ending, is now that team's accepted foul with unknown yards
  (`penalty_yards_signed` NA unless the grounding rule fills it). 183 rows
  (96 intentional grounding); penalty rows with no team: 0.
- One more `situation_suspect` row (6461802): with the run counted to the
  foul, the source's "1st and 10" after a net loss is seen to contradict
  the play. Two series move from "penalty" to "yards" as their cause in
  `first_downs.md`.
- `ncaa_direct_request()` can fetch box scores (`/game/{id}/boxscore`),
  kept for checks; nothing in the build reads them.

## Package release: three user functions

Decided by Sam (2026-11-27): the first version has the basic functions
only.

- **`load_d3_pbp(seasons, teams)`** (new): downloads the released
  play-by-play (`pbp_{season}.rds`, an asset of the GitHub release
  `pbp_data`; 2025 is 5.6 MB, 206,670 rows) once into
  `tools::R_user_dir("d3ballR", "cache")`, then reads it from disk.
- **`load_d3_games(seasons)`** (new): the game list with each team's
  conference; `bracket_round` is an integer (NA outside the NCAA
  tournament). 2025's list and conference table ship in
  `inst/extdata/games/`.
- **`build_season()`** now returns the plays as one tibble and writes the
  per-game CSVs and reports only when given `out_dir` / `check_dir`
  (`scripts/build_season.R` passes both). A team name not in the game
  list is an error suggesting close names.
- **Working files** (cache, game lists, saved stats.ncaa.org pages) are
  under `d3_root()`: the repository's `data-raw/` when run from it, else
  R's per-user cache folder.
- **Exports:** only these three. The other 14 (`build_pbp()`,
  `classify_plays()`, `ncaa_season_games()`, ...) are internal; scripts
  reach them through `devtools::load_all()`.
- `scripts/release_season.R` (new) makes the release file from an offline
  rebuild.

No game changed: the offline rebuild leaves `pbp/` and `checks/` as they
were, and an installed copy builds Carnegie Mellon's 11 games identical to
their rows in the release file. `devtools::check()`: 0 errors, 0 warnings,
0 notes.

## The Stagg Bowl's bracket round

ncaa.com lists the 2025 Stagg Bowl twice: the real contest 6534822 with
no bracket round, and a placeholder 6529906 dated 2025-01-04 with
`roundNumber` 6. The placeholder is dropped (dated outside the season), and
its round went with it, so the final read `bracket_round` "" like a
non-tournament bowl. New `placeholder_bracket_round()`: a dropped
placeholder's round goes to the one kept game between the same two teams
with no round, dated on or after the first tournament game (none changes if
two fit). 2025: 6534822 is now round 6, the only line changed in
`2025_games.csv`. The play-by-play doesn't read `bracket_round`, so no game
changed. Kept as numbers (decided by Sam, 2026-11-27): rounds 1-6 in 2025.

## Clock columns renamed

Decided by Sam (2026-11-27), for readability. Names only; every value is
the same.

| Old | New |
|---|---|
| `clock_start_max` | `clock_start_at_most` |
| `clock_start_min` | `clock_start_at_least` |
| `secs_remaining_start` | `secs_left_start` |
| `secs_remaining_end` | `secs_left_end` |
| `secs_remaining_start_max` | `secs_left_start_at_most` |
| `secs_remaining_start_min` | `secs_left_start_at_least` |

Earlier entries use the old names.

## Scorer's comments and the PAT heading

- **`scorer_note`** (new row type, not kept): a short line with no play in
  it under a play, the scorer's comment on it ("ABORTED SNAP", "middle
  screen, long run", "Hurdled defender to score"): no snap verb, no
  yardage, no penalty / touchdown / fumble / interception, at most 8 words.
  The 12 unclassified rows of 2025; they were already dropped, so no game
  changed. Unclassified rows: 0.
- **`penalty_heading`** (new row type, not kept): "Penalty after touchdown
  before PAT", a heading the stat crew types above the penalty line. It was
  kept as an empty `penalty_no_play` row (6462021 plays 106 and 161); both
  are dropped, and that game's later `play_index` values move up by 1-2.

## The receiving team's first row after a score with no kickoff line

Rows after a score belong to the scoring team until the kickoff. When
ncaa.com leaves the kickoff line out, nothing switched possession, and the
receiving team's first rows were credited to the scorer (6461529: Curry's
field goal, then "Will Keach pass incomplete, 1st and 10 at MAINEMA25"
under Curry; Keach is Maine Maritime's quarterback). New
`receiving_team_after_missing_kickoff()`: in regulation, after a try or a
good field goal with no kickoff line before the other team's first snap,
the rows from the first "1st and 10" on the other team's side up to that
snap go to the other team (the scorer's next play is the kickoff, and its
try never reads "1st and 10"). Within the period only: a field goal that
ends regulation is followed by overtime, which has no kickoff (6461310).

2025: 6 rows in 5 games (6461529 plays 19 and 45, 6461689 play 19, 6461700
play 56, 6462164 plays 4-5); `pos_team` and what depends on it changed
there.

## `situation_suspect` on every contradiction

Decided by Sam (2026-11-25): `situation_suspect` is TRUE wherever ncaa.com's
down, distance or spot contradicts the plays in the file, whatever the
reason, not only in the patterns added so far. Two cases are new, and one
widened:

- **A 1st down nothing in the file explains** (new): the rows the
  "situation" series rule starts (39).
- **A spot jump** (new): the snap is 3+ yards from where the play before
  ended, with no penalty on it (173 series). 140,758 of 141,021 such snap
  pairs match exactly.
- **A 1st down with the wrong distance** (widened): any distance the ball's
  movement doesn't give, not just a fresh 1st and 10, and after any 1st
  down that didn't earn a new series, not just an offensive no-play
  penalty (6461294: a penalty back 9 yards, then "1st and 25").

2025: 1,311 rows (was 486); all 144 series exceptions are now covered. Only
`situation_suspect` changed.

## New series on a source 1st down with no causing line; penalty splitting

Decided by Sam (2026-11-25): when ncaa.com shows a 1st down that no line
explains, it is a new series. In regulation, a 1st down by the same team
right after a 2nd / 3rd / 4th down that nothing else flagged now gets
`new_series` (internal cause "situation"; 39 rows in 2025). Examples:
6461794 (offsetting fouls on 2nd and 13, then "1st and 10"), 6461694 (a
false start on 3rd and 4, then "1st and 10"), 6461995 ("TURNOVER ON DOWNS",
then the same team on 1st and 10).

Reviewing those rows found penalty first downs the parser missed, fixed in
`split_infractions()` (20 rows' penalty columns changed):

- **Team code glued to an all-caps foul code**: "PENALTY MCUNR: Unnecessary
  Roughness" had no team (`penalized_team` NA). 9 rows.
- **An accepted foul followed by a declined one**: "PENALTY BEL Roughing
  The Passer BEL Offside declined 15 yards ..." read as one declined
  infraction; the 15 yards now go to the roughing foul. 7 rows.
- **A yard line written with a space** ("from RU 48 to LU32") read as a
  second team's infraction ("Lakeland; Rockford"). 4 rows.

The clause is now cut at each team code, and an infraction with no ending
of its own takes the next one's, as before ("A Holding B UNS 25 yards":
A, 25 yards).

17 of 9,729 no-play penalties move the ball the opposite way from the team
named (6461555: "PENALTY JUNIATA false start 5 yards to the JUNIATA09",
moving Juniata forward), spread over 16 games: a source typo or a
`pos_team` error, left as is.

Series check: 144 exceptions in 70,840 series (was 188).

## New series: change of offense, double turnovers, blocked kicks regained

Decided by Sam (2026-11-25), from the grouping of the unexplained series
exceptions. Only `new_series` changed (19 rows in 18 games: 70,852 -> 70,871
rows); 1,262 of 1,263 still reconcile.

- **Change of offense with nothing flagged** (10 exceptions): the play that
  handed over the ball is missing from the source, or is a no-play row
  (6462412: Wash. & Jeff.'s replayed 4th down is missing; Utica snaps
  next). In regulation, a snap by a different team than the snap before it,
  with no kickoff between, now starts a series by change of possession.
- **Interception or lost fumble the offense gets back** (6 of 7): a return
  fumble gives the ball back (6461517). Two changes of possession: a new
  series, when the next snap is a 1st down (a review's "Original Play" text
  can make an overturned interception read as one, 6461292).
- **Blocked punt / field goal recovered by the kicking team past the line
  to gain** (2): its first down (6461248: blocked on 4th and 2 at the
  TLU33, recovered at the TLU46).
- **Missing kickoff after a try with a penalty on it** (6462377): the
  "snap by the other team right after a try" rule now looks past penalty
  rows on the try.

Not changed: a fumble the offense recovers on a single run (4 exceptions).
Measuring to the "recovered at" spot was tried and made 47 plays disagree
with the next snap: StatCrew's fumble spots often contradict the run's own
"for N yards to the X", which is the one the next snap agrees with. Left as
a source inconsistency.

Found, not fixed: after a score with no kickoff line, the receiving team's
first row is sometimes credited to the scoring team (6461529 play 19,
"PENALTY MAINEMA false start" under Curry; 6461700 play 56), so its series
starts one row late.

Series check: 188 exceptions in 70,840 series (was 207).

## Playoff files: the line to gain after a penalty first down

In playoff files ncaa.com leaves the distance blank and `ncaa_play_table()`
rebuilds it from the line to gain. A 1st down after a no-play penalty on 1st
down was taken as a replay of the same down, keeping the old line, even when
the penalty awarded a first down ("Pass Interference ... 1ST DOWN. NO
PLAY"), so the series read "1st and -5", "2nd and -6" and every later play
looked like a new first down (6529887 plays 18-20, 6529897 plays 48-51). A
no-play penalty with "1ST DOWN" now starts a new series there. All 13
"more than one new_series row" series exceptions were this: 220 -> 207.

`situation_suspect` gets a third case: a distance of zero or less (19 rows
in 2025; the line to gain was reached but the source's down didn't reset).

## `yards_gained` on laterals and recovered fumbles: net from the snap

`yards_gained` is the play's net yards before penalties. On plays with more
than one carrier it read the first "for N yards" only (6462082 play 130:
"rush for loss of 3 yards ..., fumble ... recovered by ANNAMAR Cadet ...,
Cadet for 9 yards to the WESTFIEL19" from the 25 was −3, really +6 on 4th
and 3, a first down). The later numbers can't be added up: StatCrew measures
some from the snap ("for 15 yards to the TU43 lateral to Hancock for 18
yards gain to the TU43") and some from the hand-off. `net_multi_carrier_yards()`
(new) measures from the snap to the play's last spot instead, for rushes,
completions, sacks and kneels with more than one yardage clause, no
no-play penalty and no turnover (a turnover on downs isn't one: it's read
from the yards, and the outcome flags are read again after). A replay
review's "(Original Play: ...)" is ignored.

2025: 57 plays changed. On the 44 where the next snap's spot (less penalty
yards) can check it, 43 match (0 matched before); the other is a holding
enforced from a spot (6461751), also right. First downs that follow: both
lateral series exceptions and one skipped-1st-down one are gone (220 now).

## `situation_suspect`, and dead-ball fouls between series (Rule 5-2-7)

Decided by Sam (2026-11-25). Two changes; nothing else in the output moved
(1,262 of 1,263 still reconcile).

- **`new_series` after a dead-ball personal foul.** NCAA Rule 5-2-7: a
  dead-ball foul after a series ends and before the ball is ready for play
  is enforced before the new line to gain is set, so the next snap is a
  fresh 1st and 10 from the enforced spot; a foul after the ready (false
  start, delay of game) is enforced after it (1st and 15). ncaa.com follows
  the rule (6462436 plays 152-154: unsportsmanlike conduct, "1st and 10",
  false start, "1st and 15"). `new_series` used to go on the foul row;
  it now goes on the snap after it, and the foul row is in no series
  (`pre_ready_foul_row()`: personal foul, unsportsmanlike conduct,
  unnecessary roughness, taunting, late hit, fighting, with no snap). 308
  rows changed: 101 starts moved one row later, and 106 starts were
  removed where one series had been counted twice (6461250 plays 71-72: a
  foul after a punt, then the first snap; 6461293 play 79: a foul on a
  kickoff return before a re-kick). `new_series` rows: 70,969 -> 70,863.
  The 36 series exceptions this caused are gone; the earlier label
  ("the source re-prints 1st and 10 ... source quirk") was wrong for them.
- **`situation_suspect`** (new column 60; 68 columns). The printed down and
  distance are kept, and this column marks snaps where they contradict the
  plays before: a new series printed as 2nd down (a skipped 1st down or a
  dropped 1st-down play), or a replayed 1st down after an offensive no-play
  penalty printed as a fresh 1st and 10 (`flag_situation_suspect()`). It
  runs from that snap to the end of the series. 2025: 503 rows; it covers
  all 106 skipped-1st-down exceptions, the 13 pre-snap foul ones, 20 of the
  unexplained, and 84 drive starts after a kick or turnover printed as 2nd
  down (not series exceptions, since a team change always starts a series).

Series check: 223 exceptions in 70,825 series (was 262 in 70,972).

## Only `new_series`: the four `firstD_by_*` columns dropped

Decided by Sam (2026-11-25): keep cfbfastR's layout in mind but don't copy
every column. The output keeps `new_series` and drops `firstD_by_kickoff`,
`firstD_by_poss`, `firstD_by_yards` and `firstD_by_penalty` (71 -> 67
columns). Nothing else changed: every game is identical apart from the four
columns, and `new_series` is the same.

The causes are still computed (`derive_series_flags()`, which `new_series`
is built from) and passed to `checks/{season}/first_downs.md` through the
`series_detail` attribute as `series_cause`, so the report still counts
series by cause (2025: kickoff 12,823, poss 17,121, yards 37,583, penalty
3,442). The series check is unchanged: 262 exceptions in 70,972 series.

## Overtime: periods 5, 6, 7 and the possession's yard line

Decided by Sam (2026-11-25): number overtime periods 5, 6, 7, ... as
cfbfastR does. Changes are only in overtime rows (25 of the 41 OT games);
1,262 of 1,263 still reconcile.

- **`period`** (`ot_periods()`, new). ncaa.com files all of overtime under
  one "Overtime(1)", so every OT row was period 5. Each OT period is two
  possessions; a possession starts at the first OT snap, at the first snap
  after a try, a scoring play, a field goal attempt or a turnover, and after
  a 4th down when the team changes or the next snap is a fresh 1st and 10
  at the 25 (a converted 4th down goes on). From the 3rd OT on, a
  two-point try with no snap is its own possession unless it's a replay
  after a penalty on the last try. 2025: 28 games with one OT, 12 with two,
  1 with three (6461698: Franklin's 3OT try, then Bluffton's); in every OT
  period both teams snap.
- **`yards_to_goal` / `situation` at the start of an OT possession** (32
  rows). ncaa.com's "1 and 10 at 25" has no side, and `ncaa_play_table()`
  took the side nearest the last spot in the text. Overtime has no kickoff
  to carry the spot over, so after a possession ended that spot was the old
  possession's, and the new offense was put at its own 25 (6461689:
  "1st and 10 at BUFB25", `yards_to_goal` 75, for Bluffton's "rush for 4
  yards to the ALBION21"). In overtime, the first 1st and 10 after a
  possession ended (or at the start of OT, or at a snap by the other team)
  now takes the side nearest the next spot in that possession, unless the
  text stated a spot in between ("Change of possession, CSS ball on
  MAC20"). No OT 1st-and-10 snap is now in the offense's own half (33
  before).
- **Try phase in overtime** (`flag_try_phase()`). With no kickoff, the try
  phase ran on to the other team's first live snap, so a dead-ball penalty
  or a nullified snap before it kept the scoring team as `pos_team`
  (6461866: "PENALTY ROC False Start ... from HOB25" under Hobart). In
  overtime, once the try is over (or right after a field goal), the next
  row with a down closes it. 6 rows change `pos_team` (and the columns that
  follow it: scores, `penalty_yards_signed`, drive numbers). Series
  exceptions 261 to 262: the one added is labelled (a source "1st and 10"
  after a dead-ball penalty, 6462402 play 160).

## Series flags: missing half-opening kickoffs and overtime periods (317 to 261)

Asked by Sam (2026-11-25), working down the unexplained `first_downs.md`
exceptions (`derive_series_flags()`). Only flag columns change: 56 rows in
55 games gain a flag, no other column changes, and no new exception
appears. 1,262 of 1,263 still reconcile.

- **A half with no kickoff line** (45 rows: 19 opening kickoffs, the rest
  second-half kickoffs, most starting at the receiver's 25). ncaa.com
  dropped the kickoff line, so the half's first snap had no flag. In
  regulation, the first snap of a half with no kickoff row before it is now
  `firstD_by_kickoff`, the same rule already used for a snap right after a
  try with no kickoff line (2026-11-17).
- **Overtime periods** (11 rows in 11 games). ncaa.com files every OT
  period under one "Overtime(1)" period, so `period` is 5 for all of them
  (a source quirk; not renumbered). The team that goes second in one OT
  period goes first in the next, so it has two possessions in a row, and
  the "team changed" test missed the second (6461689: Bluffton scores in
  OT1, opens OT2 at play 180). A same-team snap in OT is now a new
  possession (`firstD_by_poss`) when the team's last possession ended in
  between: a try or score, a field goal attempt, or a 4th down that didn't
  convert.

Also corrected in `pipeline.md`: the unexplained exceptions aren't
concentrated in a few host files (they're spread over about 100 games),
and 6462357's "IC36 + 26 yards placed at IC47" isn't an error (the play
ends with a 15-yard unsportsmanlike foul on IC).

## Scorer's notes get their own row types (288 to 12 unclassified)

Asked by Sam (2026-11-25). The build report's "Unclassified rows" (the
classifier's `other` bucket, dropped) were 288 scorer's notes, so a real
play in a new format would be hard to spot among them. `classify_plays()`
now types them: `injury` (138), `two_minute_timeout` (75), `coin_toss`
(20 more phrasings: "Coin Toss: CNU wins and defers", "Olivet won toss,
defers"), `captains` (10), `score_banner` (9, a score line with a poll
ranking in front), `disqualification` (7), `clock_note` (5), `qb_hurry`
(5), `game_delay` (3), `substitution` (2, "1 at QB"), `jersey_change` (1),
`replay_review` (1, "Castleton Challenges TD - Upheld"). All are dropped,
as before. The 12 left in `other` are free-form comments on the play next
to them ("sweep right", "ABORTED SNAP", "Invalid fair catch signal"), each
checked: the play itself is on its own line. Rebuilt offline: no game file
changes (the new coin-toss rows name no receiver the kickoff logic didn't
already have).

## Dead-ball fouls before a kickoff are kept (6 rows)

Asked by Sam (2026-11-25). An accepted dead-ball foul between a try and
the next kickoff ("PENALTY MON UNS: Unsportsmanlike Conduct (J.Samuels) 15
yards from MON35 to MON20. NO PLAY") has no down, so its situation is
blank, and `classify_plays()` put it in `other` and dropped it. It is now a
`penalty_no_play` row with no down or yard line, `pos_team` the kicking
team (the team that just scored, as cfbfastR files a pre-kickoff foul),
and the usual penalty columns (`penalized_team`, `penalty_yards_signed`
±15). No series flag, like kickoffs and tries. 6 rows in 3 playoff games
(6529861, 6529867, 6529886); every other column of every other row is
unchanged (only `play_index` shifts). 1,262 of 1,263 still reconcile;
series exceptions still 317; unclassified rows 294 to 288 (the rest are
scorer's notes: injuries, timeouts, captains).

## First-down flags: five fixes (477 to 317 series exceptions)

Asked by Sam (2026-11-17): check the `first_downs.md` exceptions; the ones
left are kept as known issues (`pipeline.md`). 1,263 games built, 1,262
reconcile (unchanged); no point changes.

- **A first down kept despite a later offensive penalty.** In
  `derive_first_downs()` the test "did the same 1st down just move back?"
  compared the next snap's distance against the *whole* distance column
  (`%in%`), so almost every first down with an offensive penalty on the
  play was dropped (6462261: 20-yard catch, 1ST DOWN, holding enforced
  from the end of the play; the next snap is a fresh 1st and 10). Now
  row by row. 43 rows gain `firstD_by_yards` / `new_series`.
- **A kickoff the source left out.** In regulation, the other team's snap
  right after a try or a scoring play starts a series by kickoff
  (`firstD_by_kickoff`), even when ncaa.com printed no kickoff line
  (`derive_series_flags()`). 74 rows.
- **A dead-ball penalty belongs to the team that snaps next**
  (`dead_ball_penalty_team()`): one right after a kickoff, punt or
  turnover was filed under the team that gave the ball up (6461790,
  6462129). 25 rows change `pos_team` (and their score columns and
  `penalty_yards_signed`, which follow it); the bogus one-row drives they
  made are gone, so later drives in those 22 games renumber.
- **Penalty codes glued to the infraction** ("PENALTY CCHolding",
  "GUIllegal", 10 games) are read (`split_infractions()`): 86 rows gain
  `penalized_team` / `penalty_yards_signed`, and the first downs those
  fouls took away are no longer credited.
- **A converted 4th down keeps possession** in `ncaa_play_table()`: a
  line with the other team's id right after it no longer opens a drive
  (6462090: Salve Regina's interception filed under MIT). 4 rows change
  team.
- The report labels the source's down-counter quirk (a first down the
  next situation doesn't show) instead of "unexplained".

## Last traces of d3football removed (package prep)

Asked by Sam (2026-11-17). No output changed: all 1,263 games in
`pbp/2025/` rebuild byte-identical; 1,262 reconcile. The history entries
below are kept as written (they use the old d3football game ids).

- Code comments, man pages, tests, scripts, `DESCRIPTION`, `CLAUDE.md`,
  `README.md`, `schema.md` and `pipeline.md` no longer refer to d3football:
  the play table is described as a StatCrew page's layout, and every old
  game id ("20251115_effl") is now its ncaa.com contest id ("6461646");
  pipeline.md's batch lessons were translated too.
- Removed the drive-footer clock check (`footer_clock_check()`,
  `checks/{season}/drive_footer_clock.csv`): neither ncaa.com nor
  stats.ncaa.org prints drive footers, so it only wrote empty rows.
- `game_calendar()` returns `list_home` / `list_away` (was `index_home` /
  `index_away`); internal only.
- `2025_stats_ncaa_candidates.csv`: the six week-1 finals are labelled as
  coming from the saved stats.ncaa.org page.

## Team names, weeks and ids follow ncaa.com

Sam's choice (2026-11-17), with d3football gone. **This changes the output.**

- **Team names** (`home`, `away`, `pos_team`, `def_pos_team`,
  `penalized_team`) are ncaa.com's short names ("Alfred St.", "CWRU",
  "Augustana (IL)"), not d3football's ("Alfred State", "Case Western
  Reserve", "Augustana"). `inst/extdata/team_names.csv` and
  `ncaa_to_index_name()` are removed. Reason: d3football is blocked, so a
  team new in a later season could never get a d3football spelling, and
  seasons would mix the two. Conference names stay as they were
  (`conference_names.csv`), since ncaa.com only gives tags like
  "centennial".
- **`week`** is ncaa.com's scoreboard week. It used to be d3football's (and
  cfbfastR's) count: regular season from the first Saturday in September,
  postseason restarting at 1. 2025 now reads regular season weeks 1-12
  (each game one higher than before; the week-0 game is week 1),
  tournament weeks 13-17, Stagg Bowl 19. `season_type` still separates
  regular season from postseason. The game list's `ncaa_week` column is
  gone (it is `week` now), and so is `date_based_week()`.
- **`d3football_id`** is gone from the game list, with
  `data-raw/ncaa/2025_contests.csv` (the crosswalk it came from) and the
  `old_d3football_id` column of `2025_stats_ncaa_candidates.csv`. Notes
  from before 2026-11-16 use the old ids; the crosswalk is in git history.

## Season dates ship with the package (R CMD check fix)

`data-raw/season_dates.csv` moved to `inst/extdata/season_dates.csv`
(Sam, 2026-11-17). `data-raw/` is left out of the built package, so an
installed d3ballR couldn't find the table that sets `season_type` and the
week numbers, and `R CMD check` failed 2 tests. `read_season_dates()` and
`ensure_season_dates()` now find it with `season_dates_path()`; a season
added on an installed copy is saved to a user copy
(`tools::R_user_dir("d3ballR", "data")`) instead of inside the package.
The two name tables the code reads at run time moved too, for the same
reason: `data-raw/ncaa/team_names.csv` and `conference_names.csv` are now
in `inst/extdata/` (an installed copy without `team_names.csv` would have
spelled teams ncaa.com's way without saying so). No output changes.

## d3football code removed: d3ballR is ncaa.com-only

Asked by Sam (2026-11-17), now that all of 2025 is built from ncaa.com (and
stats.ncaa.org for 9 games). No output changed: all 1,263 games in
`pbp/2025/` rebuild byte-identical, 1,262 reconcile.

- **Removed:** the d3football page scraper (`fetch_html()`,
  `scrape_plays()`, `find_plays()` and the boxscore line-score readers),
  the d3football season index (`build_season_index()` and the scoreboard
  parsers), the team and standings pages (`R/conferences.R` except
  `game_conferences()`), `map_ncaa_contests()` (it needed the index; the
  2025 crosswalk it wrote stays as data), `build_season(source =
  "d3football")`, `scripts/season_index_report.R`, and the d3football
  outputs `pbp/d3football/`, `checks/d3football/`, `data-raw/index/`,
  `data-raw/conferences/`, `checks/2025/season_index.md`. All are in git
  history up to 0e64fd9.
- **Moved:** the shared request bookkeeping (`n_requests()`,
  `reset_fetch_state()`, `throttle()`) from `R/scrape_plays.R` to
  `R/fetch.R`; its environment is `.fetch_state`. The Wikipedia request for
  season dates now goes through the same throttle and counter.
  `R/season_index.R` is now `R/season_dates.R` (season dates, season type,
  date-based weeks); `game_conferences()` moved to `R/ncaa.R`.
- **Changed:** `build_pbp()` takes a game already read (from
  `fetch_ncaa_game()` or `fetch_stats_ncaa_game()`), not a URL;
  `build_all_pbp(game_ids, ..., loader, season, index)`. `build_failures.csv`
  names its column `game_id` (was `game_url`). `scripts/build_season.R
  --conference` reads members from `data-raw/ncaa/{season}_conferences.csv`.
- **Reports:** `build_report.md` no longer compares `conference_game` with
  d3football's cached "*" marker (last result: 288 of 289 agree, the one
  being Gallaudet's ncaa.com tag), and `conference_check.csv` loses its
  `d3_marker` and `agree` columns.

## Two known source gaps fixed from stats.ncaa.org

Sam's go-ahead (2026-11-17): the stats.ncaa.org rule also covers a game
whose ncaa.com file doesn't reconcile when the stats.ncaa.org version
does. Sam saved two more pages; both now build from stats.ncaa.org,
reconcile, and are off `known_exceptions.csv`:

- Western Connecticut at Juniata (`6461552`, 63-15): stats.ncaa.org prints
  both tries ncaa.com dropped; the kick after the 2nd-quarter 14:55
  touchdown failed.
- Wheaton at DePauw (`6529896`, 49-24): stats.ncaa.org has the touchdown
  ncaa.com had no line for (Ballentine to Lukowski, 4th quarter 5:38) and
  149 snaps to ncaa.com's 123; its downs are right, so the game's 12
  first-down series exceptions are gone.

1,263 games built; 1,262 reconcile. The one left is Case Western Reserve at
Rowan (`6496410`), whose 4th quarter is missing on both sites.

## The 7 games ncaa.com can't give, built from saved stats.ncaa.org pages

Sam's rule (2026-11-17): stats.ncaa.org only for games with no ncaa.com
play-by-play or that can't be built. stats.ncaa.org blocks scripts, so Sam
saved each game's "Play By Play" page from his browser into
`data-raw/stats_ncaa/` (committed; `data-raw/` isn't in the built package).
`stats_ncaa_lines()` reads a page into ncaa.com's line table and
`fetch_stats_ncaa_game()` builds it with the same `ncaa_play_table()` and
parser. No requests.

All 7 build and reconcile: Moravian at Muhlenberg (`6461900`), Dean at
Fitchburg State (`6461691`), Montclair State at Merchant Marine
(`6461647`), Trine at Christopher Newport (`6461808`), Husson at
Framingham State (`6461703`), UMass Dartmouth at Salve Regina (`6461614`)
and the national semifinal Johns Hopkins at UW-River Falls (`6529905`). All
1,263 games in the 2025 list are now built; 1,260 reconcile (the 3 known
source gaps). No game built from ncaa.com changed.

- Possession: each drive takes its team from its "TEAM drive start" line,
  and the drive headers' teams only where a drive has none, at the offset
  the neighbouring drives show (the headers in `6461614` sit one drive off
  after halftime).
- Check against ncaa.com on `6529905` (ncaa.com has every play, only not
  possession): quarters 1-2 have the same snaps, kicks, punts and tries,
  and the 13 touchdowns the same clocks; stats.ncaa.org files the first 3
  lines of the 4th quarter under the 3rd (left as is, noted in
  pipeline.md).
- Not decided yet: whether the play-by-play gets a `source` column. For
  now the build report lists the stats.ncaa.org games.

## The 25 games only on ncaa.com, and the stats.ncaa.org candidate list

2026-11-17, Sam's go-ahead. 31 requests: the 25 games on ncaa.com's
scoreboards that d3football never gave a boxscore id (Saint Francis
(Pa.)'s 11, 13 listed without a boxscore, King's at Wilkes) and one more
retry of the 6 empty week-1 games (still empty). All 25 build and
reconcile; no rule changed and no other game's output changed. 1,256 games
built, 1,253 reconcile (the 3 known source gaps).

New `data-raw/ncaa/{season}_stats_ncaa_candidates.csv`: 16 games to patch from
stats.ncaa.org by Sam's rule (no play-by-play, can't be built, a big
portion missing, or a severe smaller issue), each with the ncaa.com link
and what to check. Two problems found by the scan are new:
`6461643` (Elmhurst at Washington U., only the first half in ncaa.com's
file) and quarters filed under the wrong period in `6461596` (Lyon at
McMurry) and `6531808` (Anna Maria at Worcester State).

Sam's decision (same day): stats.ncaa.org is used only for games with no
ncaa.com play-by-play or that can't be built: the 6 empty week-1 games and
`6529905` (column `pull_from_stats_ncaa`). The rest stay as ncaa.com has
them, documented.

## Game ids and the game list move to ncaa.com

Decided by Sam (2026-11-16). The 2025 game list now comes from ncaa.com's
D3 scoreboards (`ncaa_season_games()`, `data-raw/ncaa/2025_games.csv`), not
from d3football's season index, and `game_id` is the ncaa.com contest id:
`pbp/2025/6461490.csv` instead of `pbp/2025/20250905_jdn4.csv`. The old id
is kept only as the game list's `d3football_id` column (no pbp column).
d3football's index can't be read any more (its firewall), so it couldn't
list later games anyway.

- **Same content.** Of the 1,230 games built before, 1,228 are identical
  apart from `game_id`. Two playoff games now follow ncaa.com's home and
  away, which d3football had the other way round: `6529898` (Eastern at
  Susquehanna, old `20251206_rxq5`) and `6529899` (Johns Hopkins at
  Salisbury, old `20251206_u8yr`); only `home`, `away` and their conference
  columns change.
- **`week` and `season_type` keep d3football's convention** (ncaa.com's
  own week is regular week + 1, kept as `ncaa_week` in the game list).
  Postseason weeks count the postseason weeks with games, so the Stagg
  Bowl, three weeks after the semifinals, is week 6. All 1,237 matched
  games keep their date, week and season type.
- **Added:** the Stagg Bowl (`6534822`, UW-River Falls 24, North Central
  14): built, reconciles. 25 more games are on ncaa.com's scoreboards but
  were never in the index with a boxscore id: Saint Francis (Pa.)'s 11
  games, 13 games d3football listed with no boxscore (one a bowl), and
  King's at Wilkes (below). Their play-by-play isn't cached, so they are
  pending.
- **Dropped from the list:** 6 games only d3football listed: the 5
  non-NCAA bowls (`20251122_0a83`, `_6buh`, `_7wwr`, `_a800`, `_z95l`) and
  `20250906_t2lv` (King's at Wilkes, which ncaa.com dates 2025-09-04 as
  contest 6461274; now a pending game). Two ncaa.com contests: 6529906 (a
  Stagg Bowl placeholder dated 2025-01-04) and 6533522 (a second listing
  of the tournament game 6529877).
- `known_exceptions.csv`, the reports and tests use the new ids. The
  d3football source keeps its old ids and index.

1,263 games in the list; 1,231 built; 1,228 reconcile (the 3 known source
gaps).

## Batch 6 (2025 week 11 and the playoffs): overturned touchdowns, tournament side codes, kickoff-return tries

Fixes from the sixth all-D3 batch (2026-11-16), which finishes the 2025
season as far as ncaa.com has it; see "Lessons from each batch" in
`pipeline.md`. 1,230 games built; 1,227 reconcile (the other 3 are known
source gaps).

- A touchdown overturned on replay review ("pass incomplete ... PLAY
  OVERTURNED. (Original Play: ... TOUCHDOWN)") no longer scores:
  `has_touchdown()` reads the line without its review note, everywhere a
  touchdown is looked for (outcome flags, try phase, ncaa.com's added
  tries and moved touchdowns). `20251115_aunt`.
- Tournament files that spell the field sides one way in `driveText`
  ("CHA36", "WRF41", "  U35") and another in the play text ("CHAP36",
  "UWRF41") are reconciled by a yardline vote (`ncaa_spot_token_map()`):
  driveText's codes are renamed to the play text's spelling, and padded
  codes are trimmed. Two playoff games that had failed since batch 1 now
  build and reconcile (`20251122_667w` Crown at Wheaton, `20251129_3gqf`
  Chapman at UW-River Falls). Six playoff games built before change on 22
  rows: midfield rows now name a side ("at TU50", as in 30 other
  tournament games; `yards_to_goal` unchanged) and 9 rows whose side was
  guessed or mixed now follow ncaa.com's driveText (`20251122_dfrn`,
  `20251122_p9ff`, `20251129_57m9`, `20251129_p6rx`, `20251129_t77k`,
  `20251129_y0qp`; e.g. y0qp "2nd and -29 at UWW18" is now "2nd and 35 at
  DEPAUW18").
- A kickoff touchdown whose next line is a try by the kicking team's own
  kicker is a kicking-team recovery (`refine_kickoffs_by_kicker()`):
  "Adrogue,Matias onside kickoff 2 yards to the WASHU37 TOUCHDOWN" then
  "Adrogue,Matias kick attempt good" (`20251115_effl`).
- On a scrimmage play a fumble printed after the play's "TOUCHDOWN" is
  never lost: the ball was dead at the score ("rush for 22 yards to the
  DEAN00, TOUCHDOWN, fumble by ... recovered by DEAN", `20251115_m5el`).
  The only such line in 2025.
- A try outside any try phase (its touchdown printed elsewhere in the
  file) goes to its kicker's team when that is known
  (`try_phase_team()`; `20251206_rxq5`, where ncaa.com printed
  Susquehanna's fumble-return touchdown at the very end of the game).
- `ncaa_direct_request()`: an answer with no periods at all is "no
  play-by-play yet" (502), not an R error. The six week-1 retries all
  came back that way.
- New known source exception `20251206_msui` (Wheaton at DePauw): no line
  for a DePauw touchdown; the running score rises by 6 on a "drive start"
  line.

The d3football rebuild (`pbp/d3football/2025/`) also changed on 2 games and
1 kickoff row (`20250906_2lhd`, `20251025_yvrv`: batch 4's review-note
fumble rule; `20250906_09bx`'s onside kick: batch 5's rule). Those outputs
had not been rebuilt since; all 133 still reconcile. No other game's output
changed.

## Batch 5 (2025 weeks 9-10): silent onside recoveries, dropped two-point tries, "Toscano good"

Fixes from the fifth all-D3 batch (2026-11-09); see "Lessons from each
batch" in `pipeline.md`. 1,113 games built; 1,111 reconcile (the other 2
are known source gaps).

- An onside kick with no recovery text that lands on the kicking team's
  own side, with the kicking team on the next drive, is a kicker recovery
  (`assign_kickoffs()`): `20251101_y8ak` (Shenandoah's tries now count for
  Shenandoah) and `20251018_lsn7` (Knox's opening onside kick is now a
  turnover, its own drive with `drive_result` "ONSIDE").
- A dropped try is added as a two-point conversion when the running score
  rose by 2 and the touchdown has no try line
  (`ncaa_added_two_point_text_score`; `20251101_nl0h`).
- "no good", "failed", "blocked", "missed" and "NO PLAY" are matched as
  whole words, so "pass attempt to Julian Toscano good" scores 2
  (`20251108_vzlp`).
- A touchdown's try window ends at the next touchdown, so a try that
  ncaa.com dropped (with its kickoff) isn't hidden by the other team's
  next try (`20251108_vzlp`).

No other game's output changed.

## A touchdown ncaa.com printed after its own try is moved back in front of it

Decided by Sam (2026-11-09). Hardin-Simmons at Trinity (Texas), 2025
playoffs second round (`20251129_57m9`, contest 6529878): ncaa.com lists
"J.Runyan kick attempt good" (running score 28-24), the kickoff, and only
then the interception Trinity returned 70 yards for a touchdown (34-24).
Read in that order, the extra point fell on Hardin-Simmons' drive (parsed
25-33, final 24-34).

Rule (`ncaa_move_late_touchdowns()`, run by `ncaa_lines()`): a try line
with no touchdown before it, followed within 3 lines by a touchdown with
only kickoffs (or empty lines) between, has the touchdown line moved in
front of it, labelled `ncaa_moved_td_label` ("[d3ballR: moved up; ...]")
in `play_text`. Where there is a running score it must confirm (the try
raises one team by 1 or 2, the touchdown the same team by 6), and the two
lines' scores are swapped into play order. It fires on one line in all
cached 2025 games; only `20251129_57m9` changes, and now reconciles
(889 of 891; the other 2 are known source gaps).

## Batch 4 (2025 weeks 7-8): review notes, pass wording, tries after return touchdowns

Fixes from the fourth all-D3 batch (2026-11-08); see "Lessons from each
batch" in `pipeline.md`. 891 games built; 888 reconcile (2 known source
gaps, and `20251129_57m9`, fixed in the entry above).

- Fumble recoveries are read with any replay-review note at the end of the
  line removed (`strip_review_note()`). `20251018_c2vg` now credits
  Salisbury's fumble-return touchdown to Salisbury. Three lost fumbles in
  games that reconciled before are now turnovers (`turnover`,
  `drive_result` "FUMBLE"): `20250906_2lhd`, `20251011_36q6`,
  `20251025_yvrv`.
- "pass short right complete" (direction before result) is a pass
  (`verb_pattern`, `parse_play_type()`); `20251018_6y68` gains its 39
  passes.
- The try after a return touchdown, with no kicker named and no kickoff or
  running score to go by, goes to the team that scored (`scoring_team()`
  in `try_phase_team()`); `20251025_eeno` reconciles.
- Build report: "Source: ncaa.com" (no longer "via ncaa-api") unless an
  ncaa-api server is set.

`20251129_57m9` was left open here; see the entry above.

## ncaa.com is requested directly, without the ncaa-api server

Asked by Sam (2026-11-08), after his professor suggested the package
shouldn't depend on another API. `fetch_ncaa_json()` now sends the
requests the henrygd/ncaa-api wrapper used to send for us straight to
ncaa.com's data server (`ncaa_direct_request()`), and stores the same JSON
the wrapper returned, so existing caches keep working. The wrapper can
still be used with `options(d3ballR.ncaa_api = ...)`. The play-by-play
output does not change. Research behind it:
`/mnt/project-files/d3ballr/ncaa-fetch-options.md` (project files).

## Field goals ncaa.com left out are added

Decided by Sam (2026-11-05). UW-La Crosse at UW-Whitewater
(`20251004_6sus`): ncaa.com has no line for La Crosse's first-overtime
field goal; its running score goes 17-17 to 20-17 on Whitewater's next
snap, and its scoring summary lists the field goal ("Stack,Michael field
goal is good.").

Rule (`ncaa_play_table()`): where a non-scoring line raises one team's
running score by exactly 3 (and the other's by 0), and that team has the
ball, a row "[kicker] field goal attempt GOOD" plus `ncaa_added_fg_text`
is added before the line. Its down, distance and spot are rebuilt from the
previous snap (`ncaa_next_situation()`); the kicker comes from a cached
scoring summary. A field-goal line since the last score change means the
score only lagged a line, and nothing is added. Games with no running score
use the scoring summary's unmatched field goals, only when the final score
is short by exactly 3 per field goal. Only `20251004_6sus` changes (now
23-20).

## Batch 3 (2025 weeks 4-6): swapped team ids, wrong drive starts, safeties, team-code spellings

Fixes from the third all-D3 batch (2026-11-05); see "Lessons from each
batch" in `pipeline.md`:

- `ncaa_unswap_team_ids()`: a file that tags every line with the other
  team's id is swapped back (`20250927_kqa4`).
- A "drive start" line naming the other team than its own id and the next
  snap's gets a labelled drive start for the snapping team added after it
  (`ncaa_wrong_start_label`; `20251004_p4gx`).
- Safeties: one the running score gives to the team that started the play
  is labelled (`ncaa_offense_safety_label`) and scored +2 for `pos_team`
  (`20250927_1j5p`); kickoffs are excluded. A safety on a try scores 1 for
  the trying team (`20250927_pu6m`).
- Dropped extra points are found even when the kickoff line is dropped too
  (`20251004_ffx2`), and a try's kicker is remembered within a game for
  later tries (`20251011_xh02`).
- Team codes with an apostrophe or two words parse (`20250927_0itn`,
  `20251004_60j5`); keywords are word-anchored. This also corrects
  `yards_to_goal` on 41 rows of `20250920_5bx0` ("NEB W."), which
  reconciled before.
- A single settling play no longer overrules a decisive yardline vote
  (`20250927_ezew`).
- `20251004_8kxj` added to `known_exceptions.csv`.

Open for Sam: `20251004_6sus` (UW-La Crosse 23, UW-Whitewater 20): ncaa.com
dropped the line of La Crosse's first-overtime field goal (its running
score goes 17-17 to 20-17 on a Whitewater snap).

## Scoring summary: match by real quarter, and only trust a complete summary's silence

- Extra points ncaa.com dropped (games with no running score) are matched
  to the scoring summary by `quarter` (read from the period title) instead
  of the summary's position, which shifts when a quarter had no scoring.
  Four games now match their touchdowns to the summary; their added kicks
  are unchanged, only the label now says the summary lists them
  (`20250905_0otb`, `20250913_77cq`, `20250913_crwv`, `20250920_lsyc`).
- A try the summary leaves out is evidence it failed only if the summary is
  complete for that team: at least as many good tries and field goals as
  the play text shows. `20250913_oxzn`'s summary lists none of Amherst's
  tries or its field goal, so the final-score rule decides there, as before,
  and the game still reconciles.

## Safeties on a foul in the end zone count despite "NO PLAY"

Decided by Sam (2026-11-05). Shenandoah at Geneva (`20250913_ss2d`):
"Baker,Evan pass incomplete ... thrown to GEN00. Shenandoah SAFETY, clock
13:50 PENALTY GEN Illegal Forward Pass (Baker,Evan). NO PLAY." An illegal
forward pass from the passer's own end zone is a safety; "NO PLAY" only
wipes out the pass. ncaa.com's running score gives Shenandoah 2 on that line
and Geneva free-kicks from its 20 next.

Rule (`ncaa_play_table()`): a line with both "SAFETY" and "NO PLAY" gets
`ncaa_safety_label` appended, and the parser scores it as a safety (-2)
despite the no-play (`labelled_safety()`), when:
1. the game has a running score: it rose by 2 for the defense and 0 for the
   offense on that line (it alone decides);
2. no running score: the scoring summary has a safety at the same quarter
   and clock;
3. last resort: the next kickoff, with no snap in between, is from the 20.

`penalty_play_text` leaves d3ballR's labels out. `ncaa_scoring_entries()`
gains `quarter`, the real period read from the summary's title (`period`
stays the position in the list, which differs when a quarter had no
scoring). Only `20250913_ss2d` changes; it now reconciles (29-28).

## Defensive conversions read from ncaa.com's running score

Decided with Sam (2026-11-05). In Lake Forest at Illinois College
(`20250913_oc57`) the play text has Lake Forest's 4:04 try as "Johnson,
Jaylen rush attempt Successful", but Jaylen Johnson is an Illinois College
defender (he makes tackles on Lake Forest's drives), ncaa.com's running
score gives those 2 points to Illinois College, its scoring summary lists
no good try after that touchdown, and only that reading ties regulation
22-22, as the overtime requires. So it was a defensive return.

Rule (`ncaa_play_table()`): on a try line where ncaa.com's running score
rises by 2 for the defending team and not at all for the scoring team, the
raw text is kept and `ncaa_defensive_try_label` ("[d3ballR: ncaa.com's
running score gives these 2 points to the defense, ...]") is appended; the
parser scores it as a defensive conversion (-2). Lines that already say
"defensive" are left alone. In the 380 built 2025 games it touches only
`20250913_oc57`, which now reconciles (28-25).

## Batch 2 (2025 weeks 2-3): defensive PAT wording, kicker-recovered kickoff TDs, coin-toss deferrer, token spellings

Fixes from the second all-D3 batch (2026-11-05):

- **"returned by NAME for defensive PAT"** (no "Successful") now scores 2
  for the defense (`score_points()`). Fixes `20250920_2fq2` and
  `20250906_wk1h`, which batch 1 had listed as a source gap; it is off
  `known_exceptions.csv` now.
- **Dropped extra point before a kicker-recovered kickoff touchdown**: when
  the kickoff after a touchdown is itself a touchdown by the kicking team,
  its 6 points are taken off that team's score rise before checking for a
  missing kick (`ncaa_play_table()`). Fixes `20250920_3awh`.
- **Coin toss with an unmatched receiver code** ("Martin Luther wins toss
  and defers; WEC will receive"): the toss winner who defers kicks
  (`parse_coin_deferrer()`). Fixes the opening kickoff-return touchdown of
  `20250920_ev5d`. In the d3football checks, `kickoff_possession.csv` now
  names this context for two games' opening kickoffs (`20250905_jdn4`,
  `20250906_3hu1`); their play-by-play is unchanged.
- **Team codes in lowercase or with a hyphen** ("cen49", "Rose-H46"): the
  yardline token patterns accept both. `20250920_t60m` and `20250920_upco`
  now build and reconcile.
- The clock test allows a printed per-play clock up to 2 s past the
  official reading (two stopwatches).

Left for Sam (judgment calls, not changed): `20250913_oc57`, where
ncaa.com's running score and final credit Lake Forest's two-point try to
Illinois College; and `20250913_ss2d`, a safety on an illegal forward pass
from the end zone written "SAFETY ... PENALTY ... NO PLAY".

## Learning from batch 1: fetching, clocks, known source exceptions

Asked by Sam (2026-11-05): fold each batch's fixes into the pipeline so
later batches make fewer mistakes. "Lessons from each batch" in
`pipeline.md` now lists every quirk, its generic rule and where it was
first seen.

- `prefetch_ncaa_games()` fetches ncaa.com's scoring summary for any game
  whose play-by-play has no running score, right after that game, within
  the same request budget (and for cached games still missing it). With it,
  `20250913_5ivd` (Albion 45, Bluffton 39) and `20250913_8l2c` (Western New
  England 28, Salve Regina 34) reconcile.
- `fetch_ncaa_json()` doesn't retry a path that returned an HTTP error
  earlier in the run (ncaa.com's 500 / 502: no play-by-play yet); the game
  stays pending for the next run. In batch 1 the retries used up the budget.
- Per-play printed clocks: when most of a game's are "(00:00)"
  (`20250906_pzhf` prints it on nearly every play), every 00:00 reading in
  that game is dropped. Only `20250906_pzhf` changes.
- `data-raw/ncaa/known_exceptions.csv` lists source gaps:
  `20250906_hbla` (play-by-play ends after Q3) and `20250906_wk1h` (called
  off for storms; ncaa.com's final matches neither the plays nor its own
  scoring summary). The build report lists them apart from failures; the
  score test skips them with the reason and fails if one starts to
  reconcile.

## ncaa.com play table: possession after kickoffs and in overtime, nullified and repeated lines

Fixing the score misses from the first all-D3 batch (2026-11-05, asked by
Sam). All in `R/ncaa.R`; the parser is unchanged.

- **Drives open after a kickoff, on the game's first snap, and in
  overtime.** In games that have "drive start" lines, a drive used to open
  only at such a line or after a snap that can end a possession (punt,
  turnover, 4th down). Some files have "drive start" lines for only a few
  drives (Lewis & Clark at Puget Sound, `20250906_pzhf`), or none for the
  first drive (`20250913_2k0r`), so possession carried over from the
  previous drive. Now a different team snapping also opens a drive when a
  kickoff came since the last snap, on the game's first snap, when the
  previous snap scored a touchdown, and on the first snap of each overtime
  period (no kickoff there). Fixes `20250906_pzhf`, `20250913_2k0r`,
  `20250913_c7zf`, and the overtime possessions of `20250913_5ivd`. It also
  corrects possession in four games that already reconciled: an onside kick
  recovered by the kicking team (`20250905_0otb`, `20250913_8x3b`, whose
  first drive had no team), and drives after a kickoff credited to the
  kicking team (`20250906_dcg5`, `20250913_b286`).
- **"TOUCHDOWN nullified by penalty" is not a touchdown** when deciding
  whether ncaa.com dropped an extra point. A kickoff "return 89 yards ...
  TOUCHDOWN nullified by penalty" right after a touchdown stopped the missing
  kick from being added (`20250906_8o5p`).
- **Lines ncaa.com repeats verbatim are dropped** (same text, clock, down and
  distance and score as the line before). A repeated safety counted twice in
  `20250904_zik0`. 12 such repeats in 12 games of the batch; in the other 11
  only `drive_play_number` shifts.
- The build report counts games whose `score_reconciled` is blank (no points
  parsed) as not passing, instead of printing "NA of N".

Still not reconciling, all source gaps rather than parser errors:
- `20250906_hbla` (CWRU 17, Rowan 17): ncaa.com's play-by-play stops at the
  end of the 3rd quarter; CWRU's last 3 points aren't in it.
- `20250906_wk1h` (Vermont State Castleton 16, Westfield State 12): the game
  was called off for storms partway through; the plays give Castleton 14.
  Left as is.
- `20250913_5ivd` (Albion 45, Bluffton 39) and `20250913_8l2c` (Western New
  England 28, Salve Regina 34): no running score and touchdowns with no try
  line; which tries were good is in ncaa.com's scoring summary, which isn't
  cached (one request per game).

## Yardline sides: plays that settle it first, then the vote

Decided by Sam (2026-11-05). `infer_own_side()` works out which yardline
token ("GCP", "GCQ") is each team's own side. It used to rely only on a
vote: on consecutive snaps by one offense, the yard number goes up on its
own side. Greensboro at Guilford (`20250906_nidd`) failed that vote's 2-to-1
safety bar (47 vs 27) because Greensboro was sacked 8 or 9 times; every
loss of yards votes the wrong way.

Now plays that settle it come first:
- after a touchback, the next snap is the receiving team's 1st down at its
  own 25 (kickoff) or 20 (punt);
- a false start (always on the offense) moves the ball back.

They decide when a game has them (56 of the 58 ncaa.com Centennial games
do) and they agree at least 3 to 1; a decisive vote that contradicts them
stops the game with an error. When there are none, or they split (games
where ncaa.com credits stretches of plays to the wrong team, such as
`20250906_pzhf` and `20250913_c7zf`), the vote decides, with sacks,
losses, kneel-downs and penalty plays left out. A touchback on a line that
also has a penalty (running into the kicker) doesn't count. Rebuilding the 58
ncaa.com Centennial games and the 133 d3football games gives identical
CSVs.

## Source switched to ncaa.com (Centennial 2025 rebuilt)

Decided by Sam (2026-11-04): d3football's firewall now serves scripts a
bot challenge, so the play-by-play comes from ncaa.com, read as JSON
through a local `henrygd/ncaa-api` server. Sam will reassess the columns
and accuracy later. The 71 columns are unchanged.

**How:** ncaa.com's play text is the same StatCrew text as d3football's,
so the parser is unchanged. New `R/ncaa.R` maps each season-index game to
its ncaa.com contest (`map_ncaa_contests()`) and rebuilds d3football's
(situation, play) table from the JSON (`fetch_ncaa_game()`,
`ncaa_play_table()`). `build_season()` gains `source = c("ncaa",
"d3football")`. `game_id` is still d3football's id.

**Layout:** ncaa.com builds go to `pbp/{season}/` and `checks/{season}/`.
The 133 d3football games moved to `pbp/d3football/2025/` and
`checks/d3football/2025/` (`season_index.md` stays in `checks/2025/`).

**Labelled additions:** ncaa.com drops many extra-point lines. When the
running score rises by exactly one point more than the try lines account
for, an extra point is added after the touchdown, with `play_text` "kick
attempt good [added by d3ballR: ...]". Some host schools' files (CMU home
games) have no running score at all. For those, Sam suggested checking
ncaa.com's box score and scoring summary. The scoring summary lists every
good try after its touchdown, so it decides: a good kick or two-point try is
added when it lists one, and nothing when it doesn't. A final-score rule
(short by exactly one point per try-less touchdown) is kept only as a
fallback for touchdowns the summary doesn't list. The box score's
`patAttempted` was 0 next to 5 made, so it isn't used. Centennial 2025 has
100 added extra points: 91 from the running score and 9 from the scoring
summary. d3football's copies agree on all 8 of those 9 it has.

**Conferences from ncaa.com** (asked by Sam): d3football's team pages
are blocked, so for ncaa.com builds each team's conference comes from
ncaa.com's scoreboards, which tag every team in every game (29 D3
conferences; every team has the same tag all season). Names and codes
follow d3football's (`data-raw/ncaa/conference_names.csv`). ncaa.com has
no conference-game marker, so `conference_game` is a regular-season game
between two teams of the same conference. It matches d3football's "*"
marker on all 58 Centennial games, and on 292 of the 293 games with a
cached marker. The exception is Gallaudet, which ncaa.com tags SCAC while
d3football counted its game with Randolph-Macon (ODAC) as a conference
game. NJAC teams, whose name was pending a d3football fetch, now read
"NJAC".

**Shared parser changes** (both sources):
- `try_phase_team()` (rule 1) uses a kickoff only if it comes before the
  next live snap. Otherwise, when ncaa.com dropped a kickoff, the try was
  given the team of a kickoff much later in the half.
- `derive_clock()`: a play also opens a new drive's clock when its
  possession differs from the last play's, not only after a drive footer
  or kickoff. ncaa.com has no drive footers ("N plays, Y yards").
- Rebuilding the 133 cached d3football games with both changes gives
  byte-identical CSVs.

**Centennial 2025 from ncaa.com:** 58 of 62 games built, and all 58 match
ncaa.com's final scores. Not built:
- one is pending (ncaa.com 502);
- two are non-NCAA bowls that ncaa.com doesn't have;
- the national semifinal at UW-River Falls (`20251220_vlfc`), whose
  ncaa.com file tags every line with one team.

On the 7,136 rows whose play text matches the d3football build:
- `pos_team`, `score_pts`, `yards_gained`, the penalty columns and
  `td_team` agree 100%;
- down, distance, yards to goal, drive number and `clock_start` agree
  99.5-99.7%.

The `first_downs.md` series check has 21 exceptions in 58 games. 5 are
the same as in the d3football build. The other 16 are not yet explained:
the one traced follows a kickoff ncaa.com dropped, and most are in games
whose ncaa.com file differs from d3football's.

## Return-touchdown columns (69 → 71 columns)

Decided by Sam (2026-11-04). Added nflfastR's `return_touchdown` and
`td_team`, after `touchdown`. No existing column changed.

Why: on a pick-six or fumble-return touchdown `pos_team` is the team that
lost the ball and `score_pts` is −6, as in cfbfastR / nflfastR, but nothing
named the scorer, so counting `touchdown` by `pos_team` credited the
touchdown to the team that threw the interception. `play_type` and
`drive_result` still describe the offense's play (`pass_intercepted`,
`INT`); cfbfastR instead renames the play ("Interception Return
Touchdown") and adds `int_td`. We kept our labels and added the two
columns.

Kickoff-return touchdowns differ from cfbfastR: our `pos_team` on a
kickoff is the receiving team (since v3), so the returner's touchdown is
+6 with `td_team == pos_team`; cfbfastR treats the kicking team as the
offense and the return as a defensive score. `return_touchdown` follows
nflfastR and is TRUE for both kinds; "the defense scored" is
`td_team == def_pos_team`.

2025 (133 games): 51 return touchdowns, 43 defensive (27 interception,
10 fumble, 5 blocked punt, 1 punt return) and 8 kickoff returns.

## Kick flags removed (77 → 69 columns)

Decided by Sam (2026-11-04): of the 13 kick columns, keep only the
yardage. Removed the eight TRUE/FALSE flags `kickoff_tb`, `kickoff_oob`,
`kickoff_fair_catch`, `kickoff_onside`, `punt_tb`, `punt_oob`,
`punt_fair_catch`, `punt_downed`. Kept `yds_kickoff`,
`yds_kickoff_return`, `yds_punted`, `yds_punt_return`, `yds_fg`. How a
kick ended is still in `play_text`, and an onside kick the kicking team
recovered still shows as `drive_result == "ONSIDE"`.

This came up from a miss Sam spotted in `20250904_e307`: "kickoff 30 yards
to the AUG35, on-side kick, recovered by VCSU TEAM" had `kickoff_onside`
FALSE, because the flag matched "onside" but not the hyphenated "on-side"
(9 rows in 8 games). That flag is now gone with the others. No other
column's values changed.

## Two renames to cfbfastR names

Decided by Sam from the cfbfastR column comparison (2026-10-29). Both kept
names that cfbfastR uses for something else, so cfbfastR code run on our
files would have given wrong answers without an error.

- **`pass` → `pass_attempt`.** Ours never counted sacks; cfbfastR's `pass`
  does (it is a dropback flag), and `pass_attempt` is its name for ours.
- **`penalty_text` → `penalty_play_text`.** cfbfastR's `penalty_text` is a
  TRUE/FALSE flag; `penalty_play_text` is its column for the text.

**Kept as is:** `score_diff`, `pos_team_score`, `def_pos_team_score`. All
three are the score before the play. cfbfastR's columns of the same name are
after the play, but we have no `_end` / after-play columns, so nothing in our
files reads the other way. The after-play margin is `score_diff + score_pts`.

Values are unchanged; only the two header names changed in the built CSVs.

## Kick details (77 columns)

Thirteen cfbfastR-named columns, placed after `punt`: `yds_kickoff`,
`yds_kickoff_return`, `kickoff_tb`, `kickoff_oob`, `kickoff_fair_catch`,
`kickoff_onside`, `yds_punted`, `yds_punt_return`, `punt_tb`, `punt_oob`,
`punt_fair_catch`, `punt_downed`, `yds_fg`. Chosen by Sam from the cfbfastR
column comparison (2026-10-29). All are read from the play text before any
`PENALTY` clause, and a no-play row credits none of them.

- **Kick flags read the kick only.** cfbfastR searches the whole play text,
  so a returner running out of bounds counts as `punt_oob` there. Here the
  flags read the text up to the first return, muff, fumble, recovery, block
  or lateral: 43 punts in the 133 games say "return ... out of bounds", and
  none of them is `punt_oob`.
- **No return is NA, not 0.** `yds_kickoff_return` / `yds_punt_return` are
  NA on a touchback, fair catch or kick out of bounds, so an average over
  the column is an average over real returns. A return "for no gain" is 0.
- **Not included:** `kickoff_downed`, `kickoff_safety`, `punt_safety`,
  `punt_blocked` (already `play_type == "punt_blocked"`).

**Classifier fix: coin tosses that say "will kickoff".** Four games
(Dickinson at Randolph-Macon, St. John Fisher at FDU-Florham, Alfred State at
Anderson, Johns Hopkins at Susquehanna) print the toss as "X wins toss and will
kickoff; Y will defend ...". The word "kickoff" sent both halves' toss rows to
`kickoff`, so each of those games had two phantom kickoff rows, and the real
opening kickoffs were read as re-kicks. Coin tosses are now checked before
the kickoff rule.

## All of D3 2025: second batch

50 more game pages, fetched 15 s apart with no refusal (the first batch, 6 s
apart, was refused after 21). Now 133 games are built, and all 133 reconcile.

- **Defensive try returns score.** "kick attempt failed (blocked by ...) ...
  defensive PAT Successful." is −2 for the trying team, i.e. 2 points to the
  defense (Nichols at MIT; Bethel (Tenn.) at Mary Hardin-Baylor).
- **Kicking-team muff touchdowns.** A punt the returner muffs and the kicking
  team recovers in the end zone is a touchdown for the kicking team, +6
  (Northwestern (Minn.) at St. Olaf). It was credited to the return team. The
  row keeps `turnover = TRUE` (the returner lost the muff), as before.
- **Games stopped early.** Case Western Reserve at Rowan ended in the 3rd
  quarter ("3rd QTR - 04:19" in place of a "Final" column). The line score is
  found by its "Scoring" header, and the last column is the final.
- **Drive rows:** a drive header with no clock ("Virginia-Lynchburg at"), and
  a drive start after a clock ("clock 09:08, LaGrange College drive start
  at 09:08."). The bogus "drive start at 00:00" on that Virginia-Lynchburg
  drive is discarded by the clock cleaning.
- **Two-minute stops:** "2-Minute Timeout" and "2:00 Officials Timeout" are
  `annotation` rows, like "2:00 minute warning": printed at exactly 2:00 with
  no team named, so they're not team timeouts.

## All of D3 2025: first batch (branch `all-d3-2025`)

The first 21 pages of the full-season fetch (stopped by d3football's rate
limit, as designed) brought new games, and new StatCrew shapes with them. Now
83 games are built, and all 83 reconcile with their final scores.

- **Kicker and passer names decide teams.** A name-to-team map, learned from
  each game's snaps and ordinary kickoffs, now decides:
  - who kicked a kickoff. An onside kick the kicking team recovered without
    the text saying "recovered by" was credited to the wrong team (Wheaton at
    Mount Union);
  - whose try it is, ahead of the next-kickoff and score-line rules.
- **Score before the play is summed from parsed points.** Previously it came
  from d3's score lines. A stat crew skipped one after a touchdown at 00:00
  (Dean at Fitchburg), and every later line lagged by a try.
- **Team codes with spaces and periods** ("MASS. MA") in situations and play
  text.
- **New play type `safety`:** a row reading only "N.C. Wesleyan SAFETY" is a
  play. It was dropped before, losing 2 points.
- **Classifier:** drive footers and clocks with one-digit minutes ("2:23
  elapsed", "clock 0:26"), and wording variants of the coin toss and
  substitutions. Three new non-play types:
  - `annotation`: "Spiked", "2:00 minute warning", "recovered by NAME";
  - `penalty_note`: a declined or offsetting penalty alone on a row with no
    situation;
  - `blank`: ".".

  Footers with one-digit minutes now parse, so 5 games gain clock-end readings.
- **Build report:** lists any row the classifier couldn't type. It's empty
  for all 83 games.
- **Clock test:** a printed play clock that contradicts an official reading is
  discarded. The test now allows up to 2% of a game's printed clocks to be
  discarded (Texas Lutheran at Trinity (TX) has 2 of 144), instead of 1.

## Removed `down_end`, `distance_end`, `yards_to_goal_end` (67 → 64 columns)

The three "end state" columns held the **next** snap's down, distance and
yards to goal, from **that** snap's offense view. Two things made them a trap:

- **The frame of reference flipped silently.** Across a change of possession
  the trio is measured toward the other end zone than the row's own
  `yards_to_goal`. In 2025 that was 737 of 8,993 filled rows (8.2%) —
  449 punts, 103 interceptions, and 185 others including 65 rushes and 50
  incompletions (fourth-down stops). A reader computing
  `yards_to_goal - yards_to_goal_end` as "yards the play gained" disagreed
  with `yards_gained` by more than 5 yards on 248 rows; the worst case, a
  goal-line stand at `yards_to_goal = 1` that turned the ball over, read as
  a 98-yard loss on an 0-yard rush.
- **The name promised something else.** `clock_start` / `clock_end` bracket
  one play, so `_end` reads as "this play, after". But a down doesn't change
  during a play, there was no `down_start` to pair with, and the value came
  from a different row — sometimes a different team. `derive_end_state()` was
  even documented as "the situation after the play", which it never was.

Also: 490 of those filled rows (5.4%) pointed at a dead-ball `penalty_no_play`
row rather than a real snap, so "next snap" was not quite true either.

Nothing in the package consumed them — `next_snap_index()` stays, because the
first-down and series flags need it. The next snap's situation is still
reported for auditing in `checks/{season}/end_state.csv`, where it is now
named `next_down` / `next_distance` / `next_yards_to_goal` and sits beside
`next_pos_team`, so the team whose view it is, is on the row. Values there are
unchanged.

**Not renamed to `*_next`.** That was considered and rejected: the columns had
no consumer, and a correctly-named column still invites the subtraction that
the possession flip makes wrong. `cfbfastR` does not expose these in its
public play-by-play either — the names come from its internal EPA prep
(`prep_epa_df_after()`), not from the user-facing schema, so dropping them
costs no compatibility. If EPA work later needs an "after" state, it should
be built inside that pipeline with the possession flip handled explicitly.

The 62 built 2025 CSVs had the three columns removed in place; every other
field is byte-identical (the cache was unavailable to rebuild, and a pure
column drop changes nothing else).

## `drive_result` moved after `score_pts`

Column order only: `drive_result` now sits with the scoring columns (after
`score_pts`) instead of near the end, for readability. Still 67 columns.

## Checkpoint: Centennial Conference 2025 (git tag `checkpoint-centennial-2025`)

**Repo reorganized:**
- **One reference doc each:** `docs/schema.md` (every column), `docs/pipeline.md`
  (build plan, runs, checks, roadmap), and this changelog. They replace two
  schema / plan documents, two build plans and two change logs.
- **Folders:** scripts in `scripts/`; output in `pbp/{season}/` and
  `checks/{season}/`.
- **Removed snapshots:** stale CSVs from earlier stages (v2 check files, the
  play-type inventory, the CMU-category mapping) and the CMU game list. They
  remain in git history; the CMU list is now
  `index_team_games(build_season_index(2025), "Carnegie Mellon")`.
- **Exports:** the package `NAMESPACE` is generated, so `library(d3ballR)`
  exports the documented functions.

**Team names are consistent across games.** Stat crews spell teams differently
from game to game ("Ursinus", "URSINUS", "URSINUS COLLEGE"). Name columns now
use the season index's spelling: 36 names for 36 teams, previously 42.

## Clock columns: clearer names, printed clocks, seconds remaining (63 → 67 columns)

- **Renamed:** `clock_upper` → `clock_start_max` and `clock_lower` →
  `clock_start_min`. "Upper" was easy to read backwards.
- **Printed per-play clocks are used.** Some stat crews print a clock with every
  play ("(11:25) Shotgun ..."): both McDaniel home games, and a few plays
  elsewhere.
  - **What it means:** checked against every other reading, it always falls
    between the play's snap and its end. So it's used as a bound, never as the
    snap time.
  - **Accuracy:** it's weighted below official readings in the out-of-order
    cleaning. One source typo, "(09:09)" between 02:32 and 01:59, is dropped.
  - **Exact values:** when a snap's range closes to one value, `clock_start` is
    set.
  - **Effect:** the median range narrows from ~90 s to 11-20 s in the two
    McDaniel games. No range got wider, and no exact value changed.
- **New `secs_remaining_*` columns:** the four clock columns as integer seconds
  left in the game.

## First-down flags on the snap that starts the series (60 → 63 columns)

- **Columns:** `firstD_by_kickoff`, `firstD_by_poss`, `firstD_by_yards`,
  `firstD_by_penalty`, `new_series` (cfbfastR names).
- **Placement:** on the first snap row of each new series. That row can be a
  penalty_no_play row, such as a false start right after a punt. A replay of
  the same down after a no-play penalty is never flagged.
- **Fix found by the series check:** 67 series starts were first placed on the
  replayed snap after a no-play row; corrected.
- **Precedence:** mutually exclusive, kickoff > poss > yards > penalty.
- **Divergences from cfbfastR 3.0.0** (`prep_epa_df_after()`, read from the
  installed source):
  1. **Kickoff flag moved.** cfbfastR puts `firstD_by_kickoff` on the kickoff
     row and also flags the next snap `firstD_by_poss`. Here the kickoff row
     carries nothing, and the next snap is `firstD_by_kickoff`.
  2. **Mutually exclusive.** cfbfastR computes the four flags independently,
     so they can overlap.
  3. **Declined penalties.** cfbfastR counts a penalty-type play with a
     *declined* penalty and enough yards as `first_by_penalty`. Here a declined
     penalty never counts; that's `firstD_by_yards`.
- **Fixes found along the way:**
  - An accepted offensive penalty (e.g. holding) can take a first down away
    even when d3 printed "1ST DOWN".
  - A penalty printed with no yardage ("PENALTY FMC Pass Interference, 1ST
    DOWN. NO PLAY.") is parsed as accepted.
  - A negative distance ("4th and -2") keeps its down.
  - The first snap of every overtime possession is `firstD_by_poss`.

## One pipeline, per-season folders

- **One call:** `build_season(season, teams = NULL)` replaced the Centennial
  script. Every roadmap stage is the same call with a different filter or
  season.
- **Folders:** output is per season, so every 2025 game will live in one
  folder.
- **Fetching:** a request budget, and a stop at the first sign of rate
  limiting.

## Centennial 2025 built (57 → 60 columns)

- **Conference columns:** `home_team_conference`, `away_team_conference`,
  `conference_game` (cfbfastR names).
  - **Membership** is read per season from each team's d3 page (CMU: PAC
    through 2024, Centennial in 2025), only for the teams in scope.
  - **`conference_game`** uses d3's "*" schedule marker, not shared
    membership, so playoff and bowl games between members aren't counted.
- **Score reconciliation:** every game's points by team must equal the
  boxscore final. All 62 Centennial games pass.
- **Fetching:** cached and throttled; a page is never requested twice.
- **Parser fixes from games beyond CMU:**
  - **Team codes:** play-text team codes are matched to down-and-distance
    codes by a yardline vote (handles "DCFB" vs "DCC", "McD28", "Wolves05").
  - **Overtime:** periods 5+, a drive per possession, an untimed clock, and
    the try phase ending at the next live snap.
  - **Try credit:** a try is credited to the team that kicks off next when a
    score line is missing.
  - **Clock across quarters:** a hand-over on a quarter's last play no longer
    takes the next quarter's 15:00 as its `clock_end`.

## Season index and calendar columns (53 → 57 columns)

- **Season index:** `build_season_index(season)` reads d3's weekly scoreboard
  pages into one row per game.
  - **Weeks:** d3 numbers weeks from the first Saturday in September and has
    no round or bowl labels. Postseason status comes from the regular-season
    end date, and postseason weeks restart at 1.
  - **Season:** comes from the boxscore URL, never the date.
- **Season dates:** `data-raw/season_dates.csv` (2019-2025) comes from the
  Wikipedia infoboxes, verified against NCAA selection announcements. A
  missing season is auto-added from Wikipedia and logged. A "two Saturdays
  before Thanksgiving" sanity check flags only 2023, which is harmless.
- **New columns:** `season`, `game_date`, `week`, `season_type`.
- **Generic:** the CMU-specific check in the fetch step was removed; any game
  builds.

## v3 schema (36 → 53 columns)

- **Kickoffs:** `pos_team` is the receiving team, decided by the next drive
  header. If the kicking team recovered (onside, return fumble) the play is a
  turnover. Otherwise pre-kick context decides (scorer kicks, coin toss,
  re-kick).
- **Drives:** `drive_number` / `drive_play_number` follow continuous
  possession. A kickoff starts the receiving team's drive. StatCrew's
  same-team split drives are merged.
- **New columns:** `home`, `away`, score before the play, `scrimmage_play`,
  field-goal / punt / scoring flags, `score_pts`, end-of-play situation
  (`*_end`), `drive_result`. `row_type` was dropped.
- **Clock:** an exact `clock_start` / `clock_end` where known, plus an
  always-filled range for the snap.
- **Classifier fix:** kickoffs carrying a return penalty were mislabeled as
  dead-ball penalties.

## v2 schema (36 columns)

- **Reference changed:** CMU's internal coaching data turned out to be
  hand-charted with errors. d3football's StatCrew feed is the reference, and
  the output follows cfbfastR / nflfastR conventions.
- **`Goal_To_Go`:** TRUE on literal "and Goal" and when `distance ==
  yards_to_goal`; d3 writes both.
- **`yards_to_goal`:** each team's own side is inferred by a per-game vote on
  yardline movement.
- **Outcome flags:** a no-play penalty credits nothing.
- **Penalty conventions:**
  - `yards_gained` is play yards only;
  - `penalty_yards_signed` is from the offense's view;
  - a penalty on a play that counts keeps the play;
  - play yards and penalty yards are parsed from their own text patterns
    ("for N yards" vs "N yards from X to Y").

## v1: scrape and classify

- **Source:** d3football.com. The play-by-play is a rendered HTML table, and
  there is no structured feed. ncaa.com's JSON endpoint is dead.
- **Classifier:** labels each row by positive identification. A play needs a
  real down-and-distance and a snap verb. Every non-play has its own label, so
  nothing lands in an unknown bucket.
- **Play types:** 12 snap categories, built from a hand-checked inventory of
  the 11 CMU 2025 games.
