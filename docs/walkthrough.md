# Walkthrough of recent changes

Each change below has a plain explanation, the rule now, and full examples:
the play text from ncaa.com, what d3ballR stores, and the next play, which is
how most fixes were checked. Newest first. Every example comes from the 2025
build after the last change (2026-11-28). The short history is in
[`CHANGELOG.md`](CHANGELOG.md), and column definitions are in
[`schema.md`](schema.md).

**The columns used in the examples**

| Column | Meaning |
|---|---|
| `situation` | ncaa.com's down, distance and spot before the play ("3rd and 5 at BUF8") |
| `yards_to_goal` | Yards from the ball to the end zone the offense is attacking |
| `yards_gained` | The play's own yards |
| `penalty_yards_signed` | Penalty yards. + means the offense gained, − means it lost |
| `penalized_team` | Who fouled. Both teams, joined by "; ", when both did |
| `new_series` | TRUE on the first snap of a new set of downs |
| `situation_suspect` | TRUE where ncaa.com's down, distance or spot contradicts the plays before it |

**Contents**

- [Which teams are D3: the `d3` column](#which-teams-are-d3-the-d3-column)
- [Looking up names: `load_d3_teams()` and `load_d3_conferences()`](#looking-up-names-load_d3_teams-and-load_d3_conferences)
- [Game results: `winner`, and every final score](#game-results-winner-and-every-final-score)
0. [A `conference` argument in the three user functions](#0-a-conference-argument-in-the-three-user-functions)
1. [Kickoffs decided by where the ball landed](#1-kickoffs-decided-by-where-the-ball-landed)
2. [The line to gain in playoff files](#2-the-line-to-gain-in-playoff-files)
3. [A permanent report for the yards + penalty rule](#3-a-permanent-report-for-the-yards--penalty-rule)
4. [Yards and penalty add up to the ball's move](#4-yards-and-penalty-add-up-to-the-balls-move)
   - [4a. A foul during the play: the play counts up to the foul](#4a-a-foul-during-the-play-the-play-counts-up-to-the-foul)
   - [4b. A foul enforced from the snap: the play counts 0](#4b-a-foul-enforced-from-the-snap-the-play-counts-0)
   - [4c. Both teams' fouls written in one line](#4c-both-teams-fouls-written-in-one-line)
   - [4d. A penalty on an incomplete pass: measured from the snap](#4d-a-penalty-on-an-incomplete-pass-measured-from-the-snap)
   - [4e. Intentional grounding: yards from the next play](#4e-intentional-grounding-yards-from-the-next-play)
   - [4f. A foul printed with no yards: the team is still recorded](#4f-a-foul-printed-with-no-yards-the-team-is-still-recorded)
   - [4g. Found and left alone: "from X to X"](#4g-found-and-left-alone-from-x-to-x)
5. [The box-score check, and why it was dropped](#5-the-box-score-check-and-why-it-was-dropped)
6. [Package release](#6-package-release)
7. [The Stagg Bowl's bracket round](#7-the-stagg-bowls-bracket-round)
8. [Clock columns renamed](#8-clock-columns-renamed)
9. [New series and situation_suspect](#9-new-series-and-situation_suspect)
10. [Checks after the final rebuild](#10-checks-after-the-final-rebuild)
11. [Still open](#11-still-open)

---

## Which teams are D3: the `d3` column

**Plain explanation.** The team list includes the non-D3 schools D3 teams
played. ncaa.com's conference tag says which are D3 for most teams, but
20 had no tag at all, so a "D3 teams only" filter wasn't possible. Each of
the 20 was looked up and recorded with its source.

**The rule now.** A D3 conference or "diii-independent" tag: TRUE. A D-I
or D-II conference tag: FALSE. No tag: the hand-checked table
`inst/extdata/team_divisions.csv`; NA if a team isn't in it yet.

**Examples.**

| team | conference | ncaa_conference_tag | d3 | why |
|---|---|---|---|---|
| Carnegie Mellon | Centennial Conference | centennial | TRUE | D3 conference |
| Keystone | NA | diii-independent | TRUE | D3 independent tag |
| Buffalo | NA | mac | FALSE | Division I conference |
| Anna Maria | NA | NA | TRUE | checked: NCAA D3 (joined the MASCAC in 2025) |
| Apprentice | NA | NA | FALSE | checked: USCAA |
| Madonna | NA | NA | FALSE | checked: NAIA |

**2025 totals:** 241 D3 teams, 39 not, 0 unknown.

## Looking up names: `load_d3_teams()` and `load_d3_conferences()`

**Plain explanation.** `teams =` and `conference =` need ncaa.com's exact
spellings. Before, the only ways to find them were scrolling the game list
or reading an error message. Two new user functions list them.

**Teams.** One row per team per season. CMU, a D3 independent, and a
non-D3 opponent:

| season | team | conference | conference_code | ncaa_conference_tag |
|---|---|---|---|---|
| 2025 | Carnegie Mellon | Centennial Conference | CC | centennial |
| 2025 | Keystone | NA | NA | diii-independent |
| 2025 | Buffalo | NA | NA | mac |
| 2025 | Anna Maria | NA | NA | NA |

Every team in the game list is included (280), because each one is a
valid `teams =` value: Buffalo played a D3 team, so its game and plays are
in the data. 41 teams have no D3 conference. ncaa.com's tag shows why for
21 of them (a D-I or D-II conference, or "diii-independent"); the other 20
have no tag, mostly NAIA opponents, but Anna Maria (10 games, all against
D3 teams) looks like a D3 independent. Since the source can't settle it,
there is no D3 flag.

**Conferences.** One row per D3 conference per season, with its team
count; these are exactly the values `conference =` takes:

| season | conference | conference_code | n_teams |
|---|---|---|---|
| 2025 | American Rivers Conference | ARC | 8 |
| 2025 | Centennial Conference | CC | 8 |
| 2025 | WIAC | WIAC | 8 |

2025: 29 conferences, 239 teams.

**More seasons.** Both functions take `seasons` and keep them apart: a
team that changes conference has one row per season. All four loaders now
default to the latest released season (`latest_season()`), so releasing
2026 changes the default without editing code.

## Game results: `winner`, and every final score

**Plain explanation.** `load_d3_games()` is where a game's result lives.
It had two gaps: no column saying who won, and 6 games with no score at
all, because ncaa.com's scoreboard shows none for them. Those are the 6
week-1 games ncaa.com has no play-by-play for, built from stats.ncaa.org
pages instead. The pages print the final, so it's now copied into the game
list.

**The rule now.**
- `home_score` / `away_score`: ncaa.com's scoreboard; where it shows none,
  the final printed on the game's stats.ncaa.org page. Never worked out
  from the plays.
- `winner`: the team with more points, `"tie"`, or NA with no score.

**Example: a filled score.** Moravian at Muhlenberg (`6461900`, 2025-09-05).
ncaa.com's scoreboard row and play-by-play are empty. The saved
stats.ncaa.org page's line score reads Moravian 19, Muhlenberg 38, and the
game's plays add up to the same.

| | `away_score` | `home_score` | `winner` |
|---|---|---|---|
| Before | NA | NA | (no column) |
| Now | 19 | 38 | Muhlenberg |

The other 5: Montclair St. 15 at Merchant Marine 29, Dean 14 at Fitchburg
St. 49, UMass Dartmouth 13 at Salve Regina 34, Husson 40 at Framingham St.
13, Trine 7 at Chris. Newport 38.

**Example: the tie.** CWRU at Rowan (`6496410`, 2025-09-06).

| Source | CWRU | Rowan | Result |
|---|---|---|---|
| Points in the play-by-play | 14 | 17 | (Rowan ahead) |
| Game list | 17 | 17 | `winner` = "tie" |

Thunderstorms stopped play with 2:07 left in the 3rd quarter, Rowan
leading 17-14, and the coaches, officials and athletic directors declared
a 17-17 tie. The play-by-play is complete and ends at 17-14; the final was
agreed, not scored. Working the winner out from the plays would say
Rowan, which is why results should come from the game list.

**2025 totals:** 1,263 games, 0 without a score; 674 home wins, 588 away
wins, 1 tie.

## 0. A `conference` argument in the three user functions

**The change** (Sam, 2026-11-29): all three user functions can pick games by
conference, as well as by team.

```r
load_d3_pbp(2025, conference = "CC")            # or "Centennial Conference"
load_d3_games(2025, conference = c("CC", "MAC"))
build_season(2025, conference = "CC")            # fetches only those games
```

**What counts as a conference's games** (Sam chose option A): every game
involving a team of the conference, including non-conference and playoff
games. For the 2025 Centennial:
- **A, every game of its teams:** 60 games.
- **B, games between two Centennial teams:** 28. You get these from A in
  one line:
  ```r
  cc <- load_d3_pbp(2025, conference = "CC")
  cc[cc$conference_game, ]
  ```
  `conference_game` is TRUE when both teams are in the same conference and
  it's a regular-season game. The game list has it too
  (`load_d3_games(2025, conference = "CC")`), and it agrees with the
  play-by-play on all 1,263 games. Rows from the Centennial's 60:

  | week | away | home | away conference | home conference | conference_game |
  |---|---|---|---|---|---|
  | 6 | Dickinson | Johns Hopkins | Centennial | Centennial | TRUE |
  | 6 | Ursinus | Muhlenberg | Centennial | Centennial | TRUE |
  | 2 | Franklin & Marshall | Lebanon Valley | Centennial | Middle Atlantic | FALSE |
  | 2 | Juniata | Gettysburg | Landmark | Centennial | FALSE |

**Details:**
- **Names:** a name or code works, in any capitalisation. A misspelling gets
  a suggestion: `"Centenial Conference"` gives *did you mean "Centennial
  Conference"?*
- **With `teams`:** games matching either are kept.
- **Membership:** it comes from that season's conference table, so a team
  that switches conferences is counted correctly each year.
- **`build_season()`:** it reads the conference table first, from the
  cached scoreboards (no extra requests), then fetches only those games.
  About 60 requests for the Centennial, against about 1,300 for the season.

**How it was checked:**
- `build_season(2025, conference = "CC")` from the cache built 60 games and
  9,815 plays, identical to their rows in the release file;
- the full rebuild changed nothing;
- the new tests pass.

---

## 1. Kickoffs decided by where the ball landed

**The problem.** A kickoff's receiving team (its `pos_team`) is decided from
the drive header line after it, the kicker's name, or the game situation
("after a score, the scorer kicks"). Of 12,954 kickoffs, 100 had these clues
disagreeing. Checked against the team that snaps next:
- **90 were right.** The receiver snaps next, or an onside kick, fumble or
  return touchdown explains why it doesn't.
- **10 were wrong.**

**The rule now.** A kickoff of 30 yards or more comes down on the receiving
team's side of the field: "kickoff 54 yards to the **CROWN11**". When the
header decided the kickoff, but the ball landed on the side of the team the
header says kicked, and that team snaps next (with no onside kick, fumble,
muff, recovery or touchdown), the landing team received.

Across the season, 12,184 of 12,203 such kicks already landed on our
receiver's side. Of the 19 that didn't, the rule changes only the 8 where the
landing team also snaps next. The others are scorers' spot quirks, such as
"kickoff 34 yards to the CC01, return −71 yards to the LAW28", where the
landing spot can't be trusted either.

**Example: game 6529861 (playoffs), Wheaton (IL) at Crown (MN), play 12**

> M.Jesch kickoff 54 yards to the **CROWN11** R.Criner return 14 yards to the CROWN25 (A.Pace)
> **Next play:** Crown's: "No Huddle-Shotgun J.Courtney rush middle for 3 yards gain ..."

The header line named Wheaton as the receiver, so we had Crown kicking. But
the ball came down at Crown's 11, Crown's Criner returned it, and Crown
snapped next. M.Jesch is Wheaton's kicker.

| | Before | Now |
|---|---|---|
| Kicking team | Crown (MN) | **Wheaton (IL)** |
| `pos_team` (receiving) | Wheaton (IL) | **Crown (MN)** |
| `kickoff_possession.csv` rule | header | **landing** |

The same game has 3 more (plays 31, 80, 113). The other 4 fixed:

| Game | Play text | Now receiving |
|---|---|---|
| 6461849 | "Allen Cohen kickoff 52 yards to the VERMONT13, Mike Flores return 14 yards ..." | Vermont State Castleton (was Norwich) |
| 6461885 | "Alex Nalbandyan kickoff 56 yards to the SALVERE09, Jacoby Smith return 11 yards ..." | Salve Regina (was WPI) |
| 6529880 | "J.Tally kickoff 40 yards to the NCC25 D.Ballard III return 0 yards ..." | North Central (IL) (was Hanover) |
| 6529892 | "C.Schuler kickoff 65 yards to the UMU00, Touchback" | Mount Union (was John Carroll) |

**What follows from `pos_team`:**
- the score columns (`pos_team_score`, `def_pos_team_score`, `score_diff`);
- `drive_result`;
- drive numbers, since a kickoff is play 1 of the receiving team's drive.

The rest of each game is unchanged.

**Still in question (2):**
- **6461968:** "Garbett,Jacob kickoff 36 yards to the SIM29 Freund,Paul return 0 yards", then Augustana snaps.
- **6529897:** "J.Scheberl kickoff 50 yards to the SJU15 H.Poole return 5 yards ... lateral ...", then UW-River Falls snaps.

In both, the kicker's name and the landing spot agree on the receiver, but
the other team snaps next. A play is probably missing from the file. Left as
they are.

---

## 2. The line to gain in playoff files

**The problem.** Playoff files print the down but leave the distance blank
("2 and  at EC24"), so d3ballR rebuilds it from the line to gain: 10 yards
past where the series started. The rebuild had to know when a series starts.
For that it looked at the row before, but only snap rows counted as "the row
before". Two kinds of row were skipped:
- **A penalty row with no snap** ("PENALTY EC False Start ... NO PLAY") that
  opens a series. The next snap then looked like the first of a new series,
  and the line to gain was reset from the spot after the penalty.
- **A "drive start" row.** In some playoff files the first play of every drive
  is missing, so the drive-start row's 1st and 10 is the only record of where
  the series began.

And a line that is only a penalty but doesn't say "NO PLAY" wasn't recognised
as no snap. The rest of the package already treats it as no snap
(`is_no_play()`).

**The rule now:**
- every row with a down counts as the row before;
- a line that is only a penalty is no snap, whether or not it says "NO PLAY".

**Example: game 6529890 (playoffs), Endicott after a punt**

| Play | Before | Now | Text |
|---|---|---|---|
| 92 | 1st and 10 at EC28 | 1st and 10 at EC28 | PENALTY EC False Start (D.Sydney) 5 yards from EC 28 to EC 23. NO PLAY |
| 93 | 1st and 10 at EC23 | **1st and 15** at EC23 | B.Metayer rush middle for 1 yard gain to the EC 24 |
| 94 | 2nd and 9 at EC24 | **2nd and 14** at EC24 | S.Lynch pass complete ... for 10 yards to the EC 34 |
| 95 | 3rd and **−1** at EC34 | **3rd and 4** at EC34 | S.Lynch pass complete ... for 9 yards to the EC 43, 1ST DOWN |

The line to gain is the EC38, 10 yards from the EC28 where the series began.
Before, it was reset to the EC33 after the false start, so play 94 seemed to
reach it, and a `new_series` flag went on play 95, which isn't a new series.

**Example: a missing first play, game 6529867, Chapman after an interception**

ncaa.com's lines:

> "1 and  at WTW24" | Chapman drive start at 14:22
> "2 and  at WTW20" | T.Pacheco rush middle for 2 yards gain to the WHTW18

The 1st-down play is missing from the file; it gained 4 yards (WTW24 to
WTW20).

| Play | Before | Now |
|---|---|---|
| 2 | 2nd and 10 at WTW20 | **2nd and 6** at WTW20 |
| 3 | 3rd and 8 at WTW18 | **3rd and 4** at WTW18 |
| 4 | 4th and 13 at WTW23 | **4th and 9** at WTW23 |

**Example: a penalty line with no "NO PLAY", game 6529853, Hanover after a kickoff**

| Play | Before | Now | Text |
|---|---|---|---|
| 128 | 1st and 10 at HAN25 | 1st and 10 at HAN25 | PENALTY HAN Holding (D.Grinter) 10 yards from HAN29 to HAN19 |
| 129 | 1st and 10 at HAN19 | **1st and 16** at HAN19 | pass complete ... for 15 yards to the HAN34 |
| 130 | 2nd and **−5** at HAN34 | **2nd and 1** at HAN34 | rush middle for 10 yards gain to the HAN44, 1ST DOWN |

ncaa.com's own down agrees: it printed 2nd down at the HAN34.

**How many:** 16 playoff games. 76 rows have a different `distance` and
`situation`, `new_series` changed on 8 rows, and `situation_suspect` on 52.

**Series exceptions went from 144 to 128.** Many that were labelled "the
source printed 1st and 10 after a penalty" were really our rebuild. In
playoff files we compute the distance, so the mistake was ours, not the
source's. `situation_suspect` rows: 1,312 → 1,260.

One playoff exception is left with the flag off its first row: 6529894. A
4-yard gain to the NCC23 is followed by "1st and 10 at NCC31", an 8-yard jump
with nothing to explain it. That's a source error, already `situation_suspect`.

---

## 3. A permanent report for the yards + penalty rule

The rule from section 4 is now checked on every build:
- **`checks/2025/ball_movement.csv`** lists each play that breaks it, with
  the ball's move, how far off it is, a cause, and the next situation;
- **`build_report.md`** has the summary.

| Cause | Plays (2025) |
|---|---|
| no penalty (the source's spots jump) | 269 |
| penalty with spots | 16 |
| penalty with no yards printed | 15 |
| penalty with no "from" spot | 7 |
| offsetting fouls | 5 |
| **Total** | **312 of 144,181 checked (99.78% hold)** |

**Example of a "no penalty" break: game 6461264, play 52**

> **3rd and 6 at THI44**
> Shotgun Howard,Na'Jier pass complete short middle to Dunbar,Riley caught at CUW43, for 1 yard to the CUW43 (Beckner,Teddy; Bowman,William).
> **Next play:** 4th and 5 at CUW43

The text says 1 yard, but the next spot is 13 yards on, from the THI44 to the
CUW43. The previous play's spot is already off by 3. Both next snaps are
`situation_suspect`.

A future change that breaks the rule will raise these counts, so check them
after each rebuild.

---

## 4. Yards and penalty add up to the ball's move

**The rule** (decided by Sam, 2026-11-28). On a play with an accepted
penalty:

> `yards_gained` + `penalty_yards_signed` = how far the ball moved, from this
> snap to the next.

This makes the two columns usable together. Adding them always gives the real
field-position change, so nothing is counted twice and nothing is lost.

**How it was found.** A box-score comparison (section 5) showed our rushing
totals too high in games with penalties. The cause was runs where the offense
fouled partway through. We counted the whole run, but only the yards up to
the foul count. Fixing that led to the rule. Each sub-change below is one way
the data had broken it.

**How it was checked.** For every play where the same team snaps next (and
there's no score or turnover), compare the ball's move with `yards_gained` +
`penalty_yards_signed`.

| | Before (release of 2026-11-27) | Now |
|---|---|---|
| Plays where the rule holds | 143,722 of 144,186 (99.68%) | **143,869 of 144,181 (99.78%)** |
| Plays with a penalty that break it | 188 | **43**, all the source's own spot errors |
| Plays with no penalty that break it | 275 | 269: spot jumps in the source. Most are already `situation_suspect`; the rest are jumps under 3 yards |

(The "now" numbers are from `ball_movement.csv`, section 3. It picks the
next snap slightly differently from the first scratch check, hence 144,181
plays checked, not 144,186.)

**What changed in the data** (against the 2026-11-27 release):
- `yards_gained`: 332 plays;
- `penalty_yards_signed`: 116 rows;
- `penalized_team`: 213 rows.

Score reconciliation is unchanged (1,262 of 1,263 games).

### 4a. A foul during the play: the play counts up to the foul

**The football.** When the offense fouls during a run or catch, for example
holding or an illegal block downfield, the penalty is marked off from where the
foul happened. The play only counts up to that spot. Many StatCrew files print
that number in parentheses: "for 63 yards gain **(40)**".

**Before:** `yards_gained` was the whole run. The penalty was then marked off
from the foul spot, so the two added up to more than the ball moved.

**Now:** `yards_gained` runs from the snap to the spot the penalty was marked
off from (the "from" in "10 yards from MCD25 to MCD35").

**Example: Salisbury at McDaniel, game 6462334**

> **2nd and 10 at SAL35**
> Matthews,Andre rush middle for 63 yards gain **(40)** to the MCD02 (Homer,Christian), 1ST DOWN, PENALTY SAL Illegal Block in Back 10 yards **from MCD25** to MCD35.
> **Next play:** 1st and 10 at MCD35

1. Matthews started at Salisbury's 35 (65 yards to go) and ran to the McDaniel
   2: 63 yards.
2. A teammate blocked illegally when he was at the McDaniel 25, which is 40
   yards past the snap.
3. The 10 yards are marked off from the 25, so the ball goes to the McDaniel 35.
   The next play is there.

| | Before | Now |
|---|---|---|
| `yards_gained` | 63 | **40** |
| `penalty_yards_signed` | −10 | −10 |
| Sum | 53 (wrong) | **30**: SAL35 to MCD35 |

**Example: a touchdown taken back, Eastern vs F&M, game 6529889**

> **4th and 1 at F&M37**
> No Huddle-Shotgun B.Nabb rush middle for 37 yards gain **(2)** to the F&M00 TOUCHDOWN nullified by penalty, clock 09:16 PENALTY EAS Holding (D.Franks) 10 yards **from F&M35** to F&M45, TURNOVER ON DOWNS
> **Next play:** 4th and 9 at F&M45

Nabb ran 37 yards for a touchdown, but the holding was at the F&M35, 2 yards
past the snap. The touchdown doesn't count, the run counts 2 yards, and the
penalty pushes Eastern back to the F&M45.

| | Before | Now |
|---|---|---|
| `yards_gained` | 37 | **2** |
| `penalty_yards_signed` | −10 | −10 |
| Sum | 27 (wrong) | **−8**: F&M37 to F&M45 |

**How many:** 266 plays now count up to the foul (245 runs, 17 catches, 4
sacks).

### 4b. A foul enforced from the snap: the play counts 0

**The football.** When the offense fouls *behind* the line of scrimmage, the
penalty is marked off from the line, the spot of the snap, however far the
play went. The ball moves only the penalty yards.

The official statistic charges the runner a loss to the foul spot, the
"(−1)". We followed it in a first version that day, but it broke the rule: −1
plus −10 is −11, while the ball moved 10. Sam chose the rule, so these plays
are now 0. The official number stays in `play_text`.

**Example: Wheaton (IL), game 6461433**

> **1st and 10 at CAR43**
> No Huddle-Shotgun Jones,Malachi rush left for 10 yards gain **(-1)** to the CAR33 (Talamantez,Mariano) PENALTY WHEIL Holding (Autry,Gage) 10 yards **from CAR43** to WHEIL47.
> **Next play:** 1st and 20 at WHEIL47

1. Jones ran 10 yards, to the CAR33.
2. The holding was 1 yard behind the line, so the 10 yards are marked off from
   the line (the CAR43), back to the WHEIL47.
3. The next play is 1st and 20 there.

| | Before | First version | Now |
|---|---|---|---|
| `yards_gained` | 10 | −1 | **0** |
| `penalty_yards_signed` | −10 | −10 | −10 |
| Sum | 0 (wrong) | −11 (wrong) | **−10**: CAR43 to WHEIL47 |

**Example: a touchdown taken back, Brevard, game 6461899**

> **1st and 8 at NCWU8**
> Shotgun Fauntleroy-McDaniel,Zion rush right for 8 yards gain **(-9)** to the NCWU00 TOUCHDOWN nullified by penalty, clock 00:00 PENALTY BC Holding (Fowler,Emarea) 10 yards **from NCWU08** to NCWU18.
> **Next play:** 1st and 18 at NCWU18

Now `yards_gained` = 0 and `penalty_yards_signed` = −10, which is the NCWU8 to
the NCWU18. Before, `yards_gained` was 8.

**Example: no number printed, Juniata, game 6461556**

> **1st and 10 at JUN40**
> No Huddle-Shotgun Eisenberg,Ethan sacked for loss of 9 yards to the JUN31 (Batchelor,Kevin) PENALTY JUN Holding (Sauer,Carter) 10 yards **from JUN40** to JUN30.
> **Next play:** 1st and 20 at JUN30

Here the scorer printed no "(N)", so the file doesn't say where behind the
line the holding was. Under the rule that doesn't matter: the penalty was
marked off from the snap, so `yards_gained` = 0 (it was −9) and
`penalty_yards_signed` = −10. That's the JUN40 to the JUN30.

**Example: a catch, Ripon, game 6462172 play 140**

> **1st and 10 at RIP28**
> No Huddle-Shotgun Berens,Jack pass complete short middle to Clayborn,Ryan caught at RIP28, for 4 yards loss to the RIP24 (Whalen,Adam), out of bounds PENALTY RIP Illegal Block in Back (Clark,Zeke) 10 yards **from RIP28** to RIP18.

`yards_gained` = 0 (it was −4) and `penalty_yards_signed` = −10. The next play
in the file is "1st and 24 at RIP14", 4 yards beyond the penalty's own "to"
spot. That's a source spot error, one of the 42.

**Defensive fouls the offense took instead of the play** work the same way.
When a defensive penalty is marked off from the snap, the play's yards don't
count, so `yards_gained` = 0.

**How many:** 66 plays now count 0 (38 runs, 22 catches, 6 sacks). In 297 of
the 332 changes the offense fouled; the other 35 were defensive fouls the
offense took instead of the play.

### 4c. Both teams' fouls written in one line

**The problem.** The scorer sometimes writes two teams' fouls with one
yardage, the two added together. The parser read it as the first team's foul
alone, with the sum as its yards.

**Now:**
- `penalized_team` names both teams;
- `penalty_yards_signed` is the ball's real move between the two spots,
  measured for the team with the ball.

**Example: a kickoff, Catholic vs F&M, game 6462070**

> Fleming,Michael kickoff 34 yards to the CUA31 Mouton,Diego return 6 yards to the CUA37 (Kilpatrick,Eian; Coscia,Dean) PENALTY **CUA Holding** (Virsik,Carter) **F&M UNS: Unsportsmanlike Conduct** (Checchio,Kyle) **25 yards from CUA31 to CUA36**.
> **Next play:** 1st and 10 at CUA36

What happened:
- Catholic's holding is 10 yards and F&M's unsportsmanlike conduct is 15. The
  printed 25 is the two added up.
- The ball went from the CUA31 to the CUA36, so Catholic (receiving) came out 5
  yards ahead.

| | Before | Now |
|---|---|---|
| `penalized_team` | Catholic | **Catholic; Franklin & Marshall** |
| `penalty_yards_signed` | −25 | **+5** |

**Example: offsetting fouls plus enforced ones, CNU vs Gettysburg, game 6461810**

> **2nd and 1 at GC41**
> Shotgun Lewis,Xavier rush right for 0 yards (-25) to the GC41 (DeLorenzo,Nate) PENALTY CNU Holding (Roberts,Kellan) CNU UNS: Unsportsmanlike Conduct (Lewis,Xavier) CNU UNS: Unsportsmanlike Conduct offsetting GC UNS: Unsportsmanlike Conduct offsetting 25 yards from GC41 to CNU34.
> **Next play:** 2nd and 26 at CNU34

One CNU foul offsets Gettysburg's, and the other two are enforced. The parser
saw "offsetting" and stored 0.

| | Before | Now |
|---|---|---|
| `penalized_team` | Chris. Newport; Gettysburg | Chris. Newport; Gettysburg |
| `penalty_yards_signed` | 0 | **−25**: GC41 to CNU34 |

**Example: equal fouls cancel, WNE vs Worcester St., game 6462217**

> PENALTY WNE Pass Interference WSU Personal Foul (Gordon,DJ) **30 yards from WNE31 to WNE31**, 1ST DOWN. NO PLAY.
> **Next play:** 1st and 10 at WNE31

The two 15-yard fouls cancel. `penalty_yards_signed` = 0 (it was −30), and
both teams are named.

**What can't be recorded:** how the yards split between the two teams. The
text gives only the total.

**How many:** 31 rows; on every one the next play starts at the penalty's "to"
spot.

### 4d. A penalty on an incomplete pass: measured from the snap

**The problem.** On an incomplete pass `yards_gained` is 0. A penalty marked
off from somewhere other than the snap then left the rule off by the gap.

**Now:** the penalty is measured from the snap to the spot it left the ball.

**Example: Kalamazoo, game 6461637 play 63**

> **2nd and 5 at ADR41**
> (07:52) No Huddle-Shotgun Skupin,Dawson pass incomplete short left to Maiorana,Kyler thrown to ADR30 PENALTY KZO Illegal Forward Pass (Skupin,Dawson) 5 yards **from ADR40** to ADR45.
> **Next play:** 3rd and 9 at ADR45

What happened:
- The pass was thrown from the ADR40, a yard behind the line, so it was an
  illegal forward pass.
- The 5 yards are marked off from there, to the ADR45.
- The ball really moved 4 yards back.

| | Before | Now |
|---|---|---|
| `penalty_yards_signed` | −5 | **−4**: ADR41 to ADR45 |

**How many:** 15 rows.

### 4e. Intentional grounding: yards from the next play

**The football.** The quarterback, about to be sacked, throws the ball away
with no receiver near it. The team loses the down, and the ball goes back to
**where he threw it from**.

**The problem.** The scorer never prints the yards:

> PENALTY SFU Intentional Grounding (Whitfield Jr.,Nick).

So `penalty_yards_signed` was NA, and (see 4f) `penalized_team` was NA too.

**Now:** the yards come from where the next play starts, but only when the
next play passes three checks:
1. the same team has the ball;
2. it's one down later (grounding costs a down);
3. the distance grew by exactly the yards the ball went back.

The penalty is the ball's move minus any loss already in the play's own
yards.

**Example: filled in, Saint Francis, game 6459279 play 89**

> **3rd and 5 at BUF8**
> No Huddle-Shotgun Whitfield Jr.,Nick pass incomplete short left thrown to BUF08 QB hurried by Brown,SaVeon PENALTY SFU Intentional Grounding (Whitfield Jr.,Nick).
> **Next play:** 4th and 18 at BUF21

| Check | This play | Pass? |
|---|---|---|
| Same team next | Saint Francis, then Saint Francis | yes |
| One down later | 3rd, then 4th | yes |
| Distance grew by the yards lost | ball 8 to 21 yards out (13 back); distance 5 to 18 (13 more) | yes |

| | Before | Now |
|---|---|---|
| `yards_gained` | 0 | 0 |
| `penalty_yards_signed` | NA | **−13** |
| `penalized_team` | NA | **Saint Francis** |

**Example: written as a sack, same game, play 80**

> **1st and 10 at BUF49**
> No Huddle-Shotgun Whitfield Jr.,Nick **sacked for loss of 7 yards** to the SFU44 (Stewart,Kobe) PENALTY SFU Intentional Grounding.
> **Next play:** 2nd and 17 at SFU44

This scorer wrote the grounding as a 7-yard sack plus the foul. The 7 yards are
already in `yards_gained` = −7, so the penalty is 0. Otherwise the loss would
be counted twice. My first version did count it twice, and it was fixed before
it was committed.

| | Now |
|---|---|
| `yards_gained` | −7 |
| `penalty_yards_signed` | **0** |
| Sum | −7: BUF49 to SFU44 |

**Examples: left NA, because the next play contradicts itself**

| Game | This play | Next play | Why |
|---|---|---|---|
| 6461255 Lyon | 2nd and 1 at TLU39 | 3rd and 15 at TLU47 | Ball went back 8, so it should be 3rd and 9. The source says 15. |
| 6461412 DePauw | 3rd and 10 at Den43 | 4th and 22 at Den45 | Ball went back 2, but the distance grew 12. |
| 6461344 Manchester | 1st and 10 at AND22 | 1st and 10 at AND47, Anderson's ball | Other team snaps next; plays are missing in between. |
| 6461698 Bluffton | 2nd and 4 at FRA49 | 3rd and 12 at FRA43 | Distance grew 8, but the spot moved forward 6. The source has the wrong side of the field. |

On these, only `penalty_yards_signed` is NA. `penalized_team`, `penalty_flag`
and `penalty_play_text` are filled in.

**How many:** of 112 grounding plays:
- 70 have their yards from the next play;
- 23 are sack lines, with a penalty of 0;
- 19 are NA.

### 4f. A foul printed with no yards: the team is still recorded

**The problem.** The penalty reader counted a foul only if it had an ending:
yards, "declined", "offsetting" or ", 1ST DOWN". A foul printed with none was
dropped, so `penalized_team` was NA even though the text names the team.

**Now:** a clause whose fouls are all one team's, none with an ending, is that
team's accepted foul with unknown yards. `penalized_team` is filled in, and
`penalty_yards_signed` stays NA unless 4e fills it. A team code trailing a foul
that has an ending ("15 yards …, 1ST DOWN TAS.") is still not read as a foul.

**Example: Texas Lutheran, play 151**

> (05:00) No Huddle-Shotgun Casson,Micah pass complete short right to Camarillo,Caleb caught at TU36, for 19 yards to the TU36, out of bounds at TU36 PENALTY TLU Illegal Touch-Pass (Camarillo,Caleb). NO PLAY.

| | Before | Now |
|---|---|---|
| `penalized_team` | NA | **Texas Lutheran** |
| `penalty_yards_signed` | NA | NA (not printed) |

**Example: two fouls by one team, Baldwin Wallace, game 6461468**

> … for 3 yards to the RHIT00 TOUCHDOWN, clock 01:39 PENALTY BW Personal Foul (Speedy,Bronson) BW UNS: Unsportsmanlike Conduct.

`penalized_team` is now Baldwin Wallace (it was NA).

**How many:** 183 rows (96 intentional grounding, 87 other fouls such as
illegal touching, kick-catch interference and offside). Penalty rows with no
`penalized_team`: 183 before, 0 now.

### 4g. Found and left alone: "from X to X"

17 penalty lines print yards but use the same spot after "from" and "to". The
next play shows the scorer meant different things:

- **The penalty was enforced, and the final spot was written twice** (8 punts,
  1 kickoff). Example: game 6461523:
  > Galardi III,Guy punt 44 yards to the NCWU11 fair catch by Pannell,Michael at NCWU11 PENALTY GCFB Kick Catch Interference (Marcus,Kalil) 15 yards from NCWU26 to NCWU26.
  > **Next play:** 1st and 10 at NCWU26

  The fair catch was at the NCWU11, plus 15 yards: NCWU26. The printed 15 is
  right and stored.
- **A foul after a touchdown** (2), marked off on the try or kickoff.
- **Offsetting fouls** (4): the ball doesn't move, and 0 is stored.
- **The ball really didn't move** (2), a source error. Game 6461969, Crown (MN):
  > **2nd and 3 at Polars43**
  > (12:35) Shotgun Hunnecook,Jakari rush right for 6 yards gain to the Polars49 (Noland,Noah) PENALTY Polars Holding (Miranda,Jaylen) 10 yards from Polars43 to Polars43.
  > **Next play:** 2nd and 3 at Polars43

  It's the same down at the same spot, as if nothing happened; probably an
  unrecorded offsetting foul. We store `yards_gained` 0 and
  `penalty_yards_signed` −10, which the next play contradicts. The other is
  game 6462362 (Coe, "15 yards from COR03 to COR03. NO PLAY.", then 2nd and 3
  at COR3 again). Two rows, so no rule and no note (Sam, 2026-11-28).

---

## 5. The box-score check, and why it was dropped

**The idea.** ncaa.com has a box score (official team totals) for each game.
Adding up our plays and comparing them with it checks the plays. It was run on
the Centennial Conference's 60 games (53 box scores; ncaa.com's server returns
an error for 7, "Int cannot represent non-integer value: "1A"", probably a
jersey number like "1A"). To fetch them, `ncaa_direct_request()` learned the
box-score request.

**What it found:**

| Stat (106 team-games) | Matched exactly | Notes |
|---|---|---|
| Punts | 106 | |
| Completions | 105 | |
| Lost fumbles | 105 | Once counted the box score's way: a muffed punt is the receiver's; a 4th-down fumble the offense keeps is a turnover on downs |
| Punt yards | 104 | McDaniel twice: our yards match the play text |
| Penalty yards | 103 | Two-team fouls (led to 4c) |
| Passing yards | 103 | |
| Interceptions | 100 | All 6 are box-score errors |
| Rushing yards | 81 (97 with the foul-spot yards) | **Led to 4a** |
| Third downs | 86–88 | Mostly off by 1 |

**The box scores' own errors.**
- **Interceptions on the wrong team.** In 3 playoff games, interceptions are
  listed under the team that made them. In 6529889, F&M's T. Tremba threw
  both, but the box score puts them under Eastern.
- **Punt yards that don't match their own average.** F&M: an average of 40.3 ×
  3 punts = 121 (our total), but `puntingYards` is 97.
- **Attempts left at 0.** `passingAttempts` and `rushingAttempts` are often 0.

**Decision (Sam, 2026-11-28):** box scores are too unreliable to check against.
Fixes are checked against the play text and the next play instead.

---

## 6. Package release

The first version has three functions for users (Sam, 2026-11-27):

| Function | What it does |
|---|---|
| `load_d3_pbp(2025, teams = NULL)` | Downloads the released play-by-play (about 6 MB a season) once, then reads it from disk |
| `load_d3_games(2025)` | The game list with each team's conference; `bracket_round` is a number |
| `build_season(2025, teams = "Carnegie Mellon")` | Scrapes and builds; returns one table of plays (cached, throttled, capped) |

**How it was checked:**
- the package was installed into a separate folder and run from an empty
  directory;
- CMU's 11 games built identical to the release file;
- a misspelled team name ("Carnegie Melon") gets a suggestion;
- `devtools::check()`: 0 errors, warnings or notes.

**Still to do:** the release file (`release/pbp_2025.rds`, rebuilt after every
change here) has to be uploaded to the GitHub release `pbp_data`.

---

## 7. The Stagg Bowl's bracket round

ncaa.com lists the 2025 Stagg Bowl twice:

| Contest | Date | Bracket round |
|---|---|---|
| 6534822 (real) | 2026-01-04 | none |
| 6529906 (placeholder) | 2025-01-04, before the season | 6 |

The placeholder is dropped (dated outside the season), and its round went with
it, so the final had no round. Now a dropped placeholder's round goes to the
one kept game between the same two teams that has no round. Only that line of
`2025_games.csv` changed: 6534822 is round 6.

---

## 8. Clock columns renamed

For readability (Sam, 2026-11-27). Names only, every value the same.

| Old | New |
|---|---|
| `clock_start_max` | `clock_start_at_most` |
| `clock_start_min` | `clock_start_at_least` |
| `secs_remaining_start` / `_end` | `secs_left_start` / `_end` |
| `secs_remaining_start_max` / `_min` | `secs_left_start_at_most` / `_at_least` |

Example of reading them: "at most 11:25 and at least 10:48 left" means the
play started somewhere in that window. ncaa.com's clocks aren't printed on
every play, so the start time is often a range.

---

## 9. New series and `situation_suspect`

**What `new_series` is.** TRUE on the first snap of a new set of downs, after:
- a kickoff;
- a change of possession;
- the line to gain reached;
- a penalty that awards a first down.

**How it's checked** (`checks/2025/first_downs.md`). The plays are cut into
series using ncaa.com's own down and distance, and every series should have
exactly one `new_series` row, on its first snap. A series that doesn't is an
**exception**.

**What `situation_suspect` is.** TRUE where ncaa.com's printed down, distance
or spot contradicts the plays in the file (Sam, 2026-11-25), from that snap to
the end of its series. The printed values are kept; the column says not to
trust them. It covers:
- a new series printed as 2nd down;
- a 1st down with the wrong distance;
- a distance of 0 or less;
- a 1st down nothing explains;
- a spot that jumps 3 or more yards with nothing to explain it.

### How the exceptions came down

| Date | Exceptions | What fixed them |
|---|---|---|
| 2026-11-17 | 477 → 317 | A first down kept despite a later offensive penalty; a kickoff the source left out; dead-ball penalties filed under the wrong team; team codes glued to the foul ("PENALTY CCHolding"); a converted 4th down keeping possession |
| 2026-11-25 | 317 → 261 | A half with no kickoff line (45 rows); overtime periods (11) |
| | 262 → 223 | Dead-ball personal fouls between series (NCAA Rule 5-2-7): the series starts at the snap after the foul, not on it (308 rows) |
| | 223 → 207 | Plays with laterals measured net from the snap; playoff files' line to gain after a penalty first down |
| | 207 → 188 | A change of offense with nothing flagged; double turnovers; blocked kicks recovered past the line |
| | 188 → 144 | A 1st down nothing explains is a new series (39 rows); three penalty-reading fixes |
| 2026-11-28 | 144 → 128 | The line to gain in playoff files (section 2) |

So "where did the other 118 go" (262 at the start of 2026-11-25, 144 on
2026-11-28): they were fixed by the rules above, and section 2 removed 16
more. **All 128 left are inside series with `situation_suspect` rows**, so
every one is marked in the data.

### The 128 left, with examples

**104: the play earned a first down, but ncaa.com's next situation isn't one.**
Example: game 6461550, Gettysburg:

| Play | Situation | Text (short) | `new_series` | `situation_suspect` |
|---|---|---|---|---|
| 190 | 1st and 10 at GC33 | pass complete for 8 yards to the GC41 | TRUE | FALSE |
| 191 | 2nd and 2 at GC41 | pass complete for 4 yards to the GC45, **1ST DOWN** | FALSE | FALSE |
| 192 | **2nd and 10** at GC45 | pass complete for 6 yards | TRUE | TRUE |

Play 191 gained 4 on 2nd and 2 and says "1ST DOWN". ncaa.com's next situation
says 2nd and 10: its down counter skipped the 1st down. `new_series` follows
the play (TRUE on 192), and 192 onward is `situation_suspect`. The check counts
two flags in what ncaa.com treats as one series, which makes it an exception.

**2: a fresh 1st and 10 after a dead-ball foul on the offense** (14 before
section 2; the other 12 were our playoff rebuild). Example:
game 6461697, Westfield St.:
- Play 105 is a punt return for a touchdown, wiped out by Westfield's illegal
  block, which leaves the ball at the WESTFIEL44.
- Play 106 is a penalty row at the WESTFIEL44, which starts the series.
- Play 107 reads "1st and 10 at WESTFIEL49", 5 yards from where the penalty
  left the ball, with nothing in between to move it.

It is marked `situation_suspect` from 107.

**22 unexplained:**
- spot jumps with no play or penalty to explain them (a missing line);
- fresh 1st and 10s after a 1st down with no cause in the text;
- one flag off its series' first row, 6529894 (a source spot jump, see
  section 2).

The 4 "flags on the wrong row" in playoff games, listed as our bug before,
were the line-to-gain rebuild; 3 are fixed (section 2).

Example of an unexplained one, game 6461294, Hampden-Sydney: a pass
interference on 1st and 10 moves HSC back 15. The next play reads "1st and 25
at DVU47", but by the yards it should be 1st and 25 at HSC47. It is
`situation_suspect` from there.

**The yards fix (section 4a):** one more `situation_suspect` row (1,311 →
1,312), later 1,260 after section 2. Game
6461802, Lewis & Clark:

> **2nd and 10 at Pirate43**
> No Huddle-Shotgun Maehara,Mateo rush middle for 14 yards gain **(4)** to the Pirate29, End Of Play PENALTY L&C Sideline Inteference 5 yards **from Pirate39** to Pirate44.
> **Next play:** 1st and 10 at Pirate44

The run counts 4 yards (to the foul), minus 5, a net loss of 1, so it should
be 3rd and 11. When we counted 14, the source's "1st and 10" looked right. Now
it's caught as a contradiction.

---

## 10. Checks after the final rebuild

Run with `OFFLINE=1 Rscript scripts/build_season.R 2025`, then
`devtools::test()` and `devtools::check()`.

| Check | Result |
|---|---|
| Games built | 1,263 of 1,263 |
| Score reconciliation | 1,262 of 1,263 (CWRU at Rowan, called in the 3rd quarter and declared a 17-17 tie) |
| Series exceptions | 128 of 70,824 series, all inside `situation_suspect` series |
| `situation_suspect` rows | 1,260 |
| Yards + penalty = ball's move (`ball_movement.csv`) | 143,869 of 144,181 (99.78%); penalty breaks 43, all source |
| Kickoffs where the clues disagree | 100: 90 right as decided, 8 fixed by the landing spot, 2 in question |
| Clock ranges | 0 problems |
| Conferences | 0 mismatches |
| Unclassified rows, failed builds | 0 |
| Penalty rows with no team | 0 |
| Tests | 21,733 pass, 1 skipped |
| `devtools::check()` | 0 errors, 0 warnings, 0 notes |

---

## 11. Still open

Fixed on 2026-11-28: the wrong-row series flags (section 2), the kickoffs
(section 1), and the ball-movement report (section 3).

1. **Upload the release file** to GitHub (needs Sam), then test the package from
   a fresh install.
2. **Two kickoffs in question** (section 1): 6461968 and 6529897, probably a
   play missing from the file.
3. **Source errors left as they are:**
   - the 312 `ball_movement.csv` breaks;
   - 19 grounding plays with no yards (section 4e);
   - the two "from X to X" plays (section 4g);
   - the 128 series exceptions (section 9).
