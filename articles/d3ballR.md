# Getting started with d3ballR

d3ballR gives you play-by-play for NCAA Division III football: every
game on ncaa.com’s 2025 D3 scoreboards, one row per play. This guide
follows Carnegie Mellon’s 2025 season and its conference, the
Centennial, from finding the right names to a conference summary. Each
function is introduced where it’s needed; `?function_name` has the full
reference, and every column is defined in the package’s
[schema](https://github.com/sclaversam/d3ballR/blob/main/docs/schema.md).

## Install and load

``` r

# installs remotes first if you don't have it
if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
remotes::install_github("sclaversam/d3ballR")
```

``` r

library(d3ballR)
library(dplyr)  # for the summaries below; d3ballR doesn't need it attached
```

## 1. Find the names

Every loader can be narrowed with `teams =` (team names) and
`conference =` (conference names or codes). Both need ncaa.com’s
spellings, which two lookup functions list.

[`load_d3_teams()`](https://sclaversam.github.io/d3ballR/reference/load_d3_teams.md)
gives one row per team per season, with its conference:

``` r

teams <- load_d3_teams(2025)
nrow(teams)
#> [1] 280
teams |> filter(team %in% c("Carnegie Mellon", "Trinity (TX)", "Keystone", "Buffalo"))
#> # A tibble: 4 × 6
#>   season team            conference                    conference_code d3    ncaa_conference_tag
#>    <int> <chr>           <chr>                         <chr>           <lgl> <chr>              
#> 1   2025 Carnegie Mellon Centennial Conference         CC              TRUE  centennial         
#> 2   2025 Trinity (TX)    Southern Athletic Association SAA             TRUE  saa                
#> 3   2025 Buffalo         NA                            NA              FALSE mac                
#> 4   2025 Keystone        NA                            NA              TRUE  diii-independent
```

All 280 teams in the 2025 data are listed, D3 teams’ non-D3 opponents
included: Buffalo, a Division I team, appears because it played a D3
team. Teams with no D3 conference (opponents like Buffalo, and D3
independents like Keystone) have NA in `conference`, and `d3` says which
teams are Division III. To keep only D3 teams:

``` r

count(teams, d3)
#> # A tibble: 2 × 2
#>   d3        n
#>   <lgl> <int>
#> 1 FALSE    39
#> 2 TRUE    241
d3_teams <- teams |> filter(d3)
```

[`load_d3_conferences()`](https://sclaversam.github.io/d3ballR/reference/load_d3_conferences.md)
lists the names and codes `conference =` takes, with each conference’s
number of teams:

``` r

load_d3_conferences(2025) |> print(n = 5)
#> # A tibble: 29 × 4
#>   season conference                                   conference_code n_teams
#>    <int> <chr>                                        <chr>             <int>
#> 1   2025 American Rivers Conference                   ARC                   8
#> 2   2025 American Southwest Conference                ASC                   5
#> 3   2025 Centennial Conference                        CC                    8
#> 4   2025 College Conference of Illinois and Wisconsin CCIW                  9
#> 5   2025 Conference of New England                    CNE                   8
#> # ℹ 24 more rows
```

Both take `seasons`. It defaults to the latest released season (2025 for
now), and with several seasons a team that changed conference has one
row per season.

## 2. Get the results

[`load_d3_games()`](https://sclaversam.github.io/d3ballR/reference/load_d3_games.md)
is one row per game. It comes with the package, so it needs no download.

``` r

games <- load_d3_games(2025)
glimpse(games)
#> Rows: 1,263
#> Columns: 14
#> $ game_id              <chr> "6459331", "6461247", "6461274", "6461356", "6461480", "6461490", "6461535", "6…
#> $ season               <int> 2025, 2025, 2025, 2025, 2025, 2025, 2025, 2025, 2025, 2025, 2025, 2025, 2025, 2…
#> $ game_date            <chr> "2025-08-28", "2025-09-04", "2025-09-04", "2025-09-04", "2025-09-04", "2025-09-…
#> $ week                 <int> 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2…
#> $ season_type          <chr> "regular", "regular", "regular", "regular", "regular", "regular", "regular", "r…
#> $ bracket_round        <int> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA,…
#> $ home                 <chr> "ULM", "Texas Lutheran", "Wilkes", "Belhaven", "Westminster (PA)", "Buffalo St.…
#> $ away                 <chr> "Saint Francis", "Trinity (TX)", "King's (PA)", "Millsaps", "Marietta", "SUNY B…
#> $ home_score           <int> 29, 14, 19, 50, 8, 0, 64, 27, 28, 21, 21, 29, 6, 65, 8, 14, 28, 48, 30, 29, 7, …
#> $ away_score           <int> 0, 26, 16, 24, 12, 41, 12, 0, 9, 31, 13, 7, 62, 27, 27, 21, 23, 34, 31, 15, 9, …
#> $ winner               <chr> "ULM", "Trinity (TX)", "Wilkes", "Belhaven", "Marietta", "SUNY Brockport", "N.C…
#> $ home_team_conference <chr> NA, "SCAC", "Landmark Conference", "USA South", "Presidents' Athletic Conferenc…
#> $ away_team_conference <chr> NA, "Southern Athletic Association", "Middle Atlantic Conference", "Southern At…
#> $ conference_game      <lgl> FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FA…
```

In short:

| Columns | What they are |
|----|----|
| `game_id` | ncaa.com’s id for the game (the number in its ncaa.com address); joins to the play-by-play |
| `season`, `game_date`, `week` | When: season year, date, ncaa.com’s scoreboard week |
| `season_type`, `bracket_round` | “regular” or “postseason”; NCAA tournament round, 1 to 6 (the Stagg Bowl), NA for other games |
| `home`, `away` | The teams, by ncaa.com’s short names |
| `home_score`, `away_score`, `winner` | The final score, and the winning team or “tie” |
| `home_team_conference`, `away_team_conference`, `conference_game` | Each team’s conference; TRUE for a regular-season game between two teams of the same conference |

`teams =` keeps a team’s games. Carnegie Mellon’s season:

``` r

cmu_games <- load_d3_games(2025, teams = "Carnegie Mellon")
cmu_games |> select(game_date, season_type, away, away_score, home, home_score, winner)
#> # A tibble: 11 × 7
#>    game_date  season_type away                away_score home            home_score winner             
#>    <chr>      <chr>       <chr>                    <int> <chr>                <int> <chr>              
#>  1 2025-09-06 regular     Carnegie Mellon             20 UChicago                 0 Carnegie Mellon    
#>  2 2025-09-13 regular     Wis.-La Crosse              38 Carnegie Mellon         14 Wis.-La Crosse     
#>  3 2025-09-20 regular     Berry                        9 Carnegie Mellon         17 Carnegie Mellon    
#>  4 2025-10-04 regular     McDaniel                     7 Carnegie Mellon         56 Carnegie Mellon    
#>  5 2025-10-11 regular     Carnegie Mellon             27 Johns Hopkins           28 Johns Hopkins      
#>  6 2025-10-18 regular     Gettysburg                  20 Carnegie Mellon         44 Carnegie Mellon    
#>  7 2025-10-25 regular     Carnegie Mellon             23 Muhlenberg              27 Muhlenberg         
#>  8 2025-11-01 regular     Carnegie Mellon             70 Dickinson               29 Carnegie Mellon    
#>  9 2025-11-08 regular     Franklin & Marshall         31 Carnegie Mellon         24 Franklin & Marshall
#> 10 2025-11-15 regular     Carnegie Mellon             20 Ursinus                 27 Ursinus            
#> 11 2025-11-22 postseason  Misericordia                17 Carnegie Mellon         24 Carnegie Mellon
count(cmu_games, result = if_else(winner == "Carnegie Mellon", "won", "lost"))
#> # A tibble: 2 × 2
#>   result     n
#>   <chr>  <int>
#> 1 lost       5
#> 2 won        6
```

The last game is “postseason”: a game is postseason if it’s in the NCAA
tournament (it has a `bracket_round`) or is played after the regular
season’s last Saturday, like CMU’s bowl game against Misericordia.
Across the season:

``` r

count(games, season_type, bracket_round)
#> # A tibble: 8 × 3
#>   season_type bracket_round     n
#>   <chr>               <int> <int>
#> 1 postseason              1     8
#> 2 postseason              2    16
#> 3 postseason              3     8
#> 4 postseason              4     4
#> 5 postseason              5     2
#> 6 postseason              6     1
#> 7 postseason             NA    10
#> 8 regular                NA  1214
```

The 2025 tournament had 40 teams: 8 first-round games, then 16, 8, 4 and
2, and the Stagg Bowl. The 10 postseason games without a round are bowl
games (and one late Division I game, Saint Francis (PA) at Stonehill).

**Use the game list for results, not the play-by-play.** A game can end
with an agreed final its plays don’t add up to. 2025’s only tie, CWRU at
Rowan, was stopped by thunderstorms in the 3rd quarter with Rowan ahead
17-14 and declared a 17-17 tie:

``` r

games |> filter(winner == "tie") |> select(game_date, away, away_score, home, home_score, winner)
#> # A tibble: 1 × 6
#>   game_date  away  away_score home  home_score winner
#>   <chr>      <chr>      <int> <chr>      <int> <chr> 
#> 1 2025-09-06 CWRU          17 Rowan         17 tie
```

`conference =` keeps every game a conference’s teams played,
non-conference and playoff games included; `conference_game` picks out
the games between two of its teams. A name or a code works, in any
capitalisation:

``` r

cc <- load_d3_games(2025, conference = "CC")
nrow(cc)
#> [1] 60
sum(cc$conference_game)
#> [1] 28
```

A misspelled name stops with a suggestion:

``` r

load_d3_games(2025, conference = "Centenial")
#> Error:
#> ! Unknown conference: "Centenial" (did you mean "Centennial Conference"?). Use a name or code from: ARC, ASC, CC, CCIW, CNE, E8, HCAC, LAND, LL, MAC, MASCAC, MIAA, MIAC, MWC, NACC, NCAC, NESCAC, NEWMAC, NJAC, NWC, OAC, ODAC, PAC, SAA, SCAC, SCIAC, UMAC, USAC, WIAC.
```

The Centennial’s standings, from its 28 conference games:

``` r

cc_games <- cc |> filter(conference_game)
tibble(team = c(cc_games$home, cc_games$away), winner = rep(cc_games$winner, 2)) |>
  group_by(team) |>
  summarise(wins = sum(winner == team), losses = sum(winner != team & winner != "tie"),
            ties = sum(winner == "tie")) |>
  arrange(desc(wins)) |>
  knitr::kable()
```

| team                | wins | losses | ties |
|:--------------------|-----:|-------:|-----:|
| Franklin & Marshall |    7 |      0 |    0 |
| Johns Hopkins       |    6 |      1 |    0 |
| Muhlenberg          |    5 |      2 |    0 |
| Carnegie Mellon     |    3 |      4 |    0 |
| Dickinson           |    3 |      4 |    0 |
| Ursinus             |    3 |      4 |    0 |
| Gettysburg          |    1 |      6 |    0 |
| McDaniel            |    0 |      7 |    0 |

## 3. Get the plays

[`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md)
is the play-by-play, one row per play. It downloads the season once
(about 6 MB, from the package’s GitHub release) and keeps it in your R
cache folder (`tools::R_user_dir("d3ballR", "cache")`), so later calls
read it from disk. `refresh = TRUE` downloads it again, to pick up a
corrected release.

``` r

pbp <- load_d3_pbp(2025)
dim(pbp)
#> [1] 206670     68
```

The 68 columns, grouped:

| Group | Columns |
|----|----|
| Game | `game_id`, `season`, `game_date`, `week`, `season_type`, `home`, `away`, conferences, `conference_game` |
| Order | `play_index` (order within the game), `drive_number`, `drive_play_number`, `period` (1-4, 5+ for overtime), `half` |
| Clock | `clock_start`, `clock_end`: the game clock at the snap and when the play ended, as `"MM:SS"` left in the quarter (`"03:50"`), NA when not known exactly. `clock_start_at_most`, `clock_start_at_least`: the range the snap’s clock must lie in, never NA in regulation. `secs_left_start`, `secs_left_end`, `secs_left_start_at_most`, `secs_left_start_at_least`: the same four as integer seconds left in the game (3:50 in the 2nd quarter is 2030). All NA in overtime |
| Situation | `pos_team` (offense), `def_pos_team`, the score before the play, `down`, `distance`, `yards_to_goal`, `Goal_To_Go` |
| Play | `play_type`, `scrimmage_play`, `yards_gained`, flags (`rush`, `pass_attempt`, `completion`, `sack`, `int`, `fumble_vec`, `turnover`, `touchdown`, …), kick and return yards |
| Scoring and drives | `score_pts`, `scoring_play`, `td_team`, `drive_result` |
| Series and penalties | `new_series`, `situation_suspect`, `penalty_flag`, `penalty_yards_signed`, `penalized_team`, `penalty_no_play`, `penalty_declined` |
| Source text | `situation`, `play_text`, `penalty_play_text`: ncaa.com’s text, as printed |

`teams =` and `conference =` work as they do for the game list. CMU’s
plays:

``` r

cmu <- load_d3_pbp(2025, teams = "Carnegie Mellon")
nrow(cmu)
#> [1] 1832
```

### One play

CMU’s 3rd and 2 in the second quarter at Johns Hopkins (2025-10-11),
converted with a 5-yard pass. Every column of that row:

``` r

play <- cmu |> filter(game_id == "6461734", drive_number == 7, down == 3)
tibble(column = names(play), value = vapply(play, as.character, character(1))) |>
  knitr::kable()
```

| column | value |
|:---|:---|
| game_id | 6461734 |
| season | 2025 |
| game_date | 2025-10-11 |
| week | 7 |
| season_type | regular |
| home | Johns Hopkins |
| away | Carnegie Mellon |
| home_team_conference | Centennial Conference |
| away_team_conference | Centennial Conference |
| conference_game | TRUE |
| play_index | 70 |
| drive_number | 7 |
| drive_play_number | 5 |
| period | 2 |
| half | 1 |
| clock_start | NA |
| clock_end | NA |
| clock_start_at_most | 03:50 |
| clock_start_at_least | 02:00 |
| secs_left_start | NA |
| secs_left_end | NA |
| secs_left_start_at_most | 2030 |
| secs_left_start_at_least | 1920 |
| pos_team | Carnegie Mellon |
| def_pos_team | Johns Hopkins |
| pos_team_score | 17 |
| def_pos_team_score | 7 |
| score_diff | 10 |
| down | 3 |
| distance | 2 |
| yards_to_goal | 64 |
| Goal_To_Go | FALSE |
| play_type | pass_complete |
| scrimmage_play | TRUE |
| yards_gained | 5 |
| rush | FALSE |
| pass_attempt | TRUE |
| completion | TRUE |
| sack | FALSE |
| int | FALSE |
| fumble_vec | FALSE |
| turnover | FALSE |
| downs_turnover | FALSE |
| touchdown | FALSE |
| return_touchdown | FALSE |
| td_team | NA |
| safety | FALSE |
| field_goal_attempt | FALSE |
| field_goal_made | FALSE |
| punt | FALSE |
| yds_kickoff | NA |
| yds_kickoff_return | NA |
| yds_punted | NA |
| yds_punt_return | NA |
| yds_fg | NA |
| scoring_play | FALSE |
| score_pts | 0 |
| drive_result | TD |
| new_series | FALSE |
| situation_suspect | FALSE |
| penalty_flag | FALSE |
| penalty_yards_signed | NA |
| penalized_team | NA |
| penalty_no_play | FALSE |
| penalty_declined | NA |
| penalty_play_text | NA |
| situation | 3rd and 2 at CMU36 |
| play_text | No Huddle-Shotgun McGinnis IV,Joey pass complete short left to McCullough,Nick caught at CMU39, for 5 yards to the CMU41 (Hogg,Carter), out of bounds, 1ST DOWN. |

`situation` and `play_text` are ncaa.com’s text. Every other column is
derived from them, so any value can be checked against its source: here
`yards_gained` is the “for 5 yards” in the text, and `yards_to_goal`
(64) is the CMU36 in `situation`, 64 yards from the end zone CMU is
attacking.

### One drive

The whole drive. `new_series` is TRUE on the first snap of each new set
of downs:

``` r

cmu |>
  filter(game_id == "6461734", drive_number == 7) |>
  select(clock_start, down, distance, yards_to_goal, play_type, yards_gained,
         penalty_yards_signed, new_series, play_text) |>
  knitr::kable()
```

| clock_start | down | distance | yards_to_goal | play_type | yards_gained | penalty_yards_signed | new_series | play_text |
|:---|---:|---:|---:|:---|---:|---:|:---|:---|
| 03:59 | NA | NA | NA | kickoff | NA | NA | FALSE | Wayt,Kaleb kickoff 65 yards to the CMU00 McCullough,Nick return 28 yards to the CMU28 (Kramer,Spencer; Trainer,Browning). |
| 03:50 | 1 | 10 | 72 | penalty_no_play | NA | -5 | TRUE | PENALTY CMU False Start (Llenza,Zach) 5 yards from CMU28 to CMU23. NO PLAY. |
| 03:50 | 1 | 15 | 77 | pass_incomplete | 0 | NA | FALSE | No Huddle-Shotgun McGinnis IV,Joey pass incomplete short left to Kolke,Reece thrown to CMU40 broken up by Bourdo,Carson. |
| NA | 2 | 15 | 77 | pass_complete | 13 | NA | FALSE | No Huddle-Shotgun McGinnis IV,Joey pass complete short right to McCullough,Brendan caught at CMU30, for 13 yards to the CMU36 (Schondelmayer,Jack). |
| NA | 3 | 2 | 64 | pass_complete | 5 | NA | FALSE | No Huddle-Shotgun McGinnis IV,Joey pass complete short left to McCullough,Nick caught at CMU39, for 5 yards to the CMU41 (Hogg,Carter), out of bounds, 1ST DOWN. |
| NA | 1 | 10 | 59 | pass_complete | 38 | NA | TRUE | No Huddle-Shotgun McGinnis IV,Joey pass complete deep right to Sheets,Carter caught at JHU21, for 38 yards to the JHU21, End Of Play, 1ST DOWN. |
| 02:00 | 1 | 10 | 21 | pass_complete | 21 | NA | TRUE | No Huddle-Shotgun McGinnis IV,Joey pass complete deep left to McCullough,Nick caught at JHU00, for 21 yards to the JHU00 TOUCHDOWN, clock 01:53, 1ST DOWN. |
| 01:53 | NA | NA | NA | extra_point | NA | NA | FALSE | Caputo,Justin kick attempt good (H: Salters,Jackson, LS: Orlando,Joey). |

What to notice:

- **Kickoffs:** `pos_team` is the receiving team, so the kickoff is the
  first row of the receiving team’s drive. It has no down.
- **A foul before the snap** (the false start) is its own row, with
  `play_type` “penalty_no_play”. It has no `yards_gained`, only
  `penalty_yards_signed` (-5, against the offense).
- **The clock** is printed on only some plays. `clock_start` is NA on
  the others; `clock_start_at_most` and `clock_start_at_least` bound it.

## 4. Read a play correctly

**Yards and penalties add up to the ball’s move.**
`yards_gained + penalty_yards_signed` is how far the ball moved to the
next snap (on 99.8% of plays; the rest are where ncaa.com’s spots
contradict its own text). `penalty_yards_signed` is from the offense’s
view, so a foul on the defense is positive. Johns Hopkins’s next drive
has a 3-yard catch with a 15-yard roughing-the-passer foul on CMU; here
is that play and the snap after it:

``` r

jhu_drive <- cmu |> filter(game_id == "6461734", drive_number == 8)
i <- grep("Roughing", jhu_drive$play_text)
jhu_drive |>
  slice(i, i + 1) |>
  select(down, distance, yards_to_goal, play_type, yards_gained, penalty_yards_signed,
         penalized_team, play_text) |>
  knitr::kable()
```

| down | distance | yards_to_goal | play_type | yards_gained | penalty_yards_signed | penalized_team | play_text |
|---:|---:|---:|:---|---:|---:|:---|:---|
| 2 | 13 | 65 | pass_complete | 3 | 15 | Carnegie Mellon | No Huddle-Shotgun Harvey,Bay pass complete short right to Schroeder,Geoff caught at JHU34, for 3 yards to the JHU38 (Warren,Connor), out of bounds PENALTY CMU Roughing The Passer 15 yards from JHU38 to CMU47, 1ST DOWN. |
| 1 | 10 | 47 | penalty_no_play | NA | -10 | Johns Hopkins | PENALTY JHU Holding (Pearson,Charlie) 10 yards from CMU47 to JHU43. NO PLAY. |

3 yards on the catch plus 15 on the foul is 18: the ball went from 65
yards to go to 47, a new 1st and 10. (The catch was made at the JHU34, a
yard behind the line, so the gain is 3, measured from the line of
scrimmage.)

**Fouls by both teams.** When both teams fouled on one play,
`penalized_team` names both, separated by “;”. Offsetting fouls move the
ball 0 yards; when both are declined, `penalty_yards_signed` is NA:

``` r

pbp |>
  filter(grepl("; ", penalized_team)) |>
  select(penalized_team, penalty_yards_signed, play_text) |>
  head(2) |>
  knitr::kable()
```

| penalized_team | penalty_yards_signed | play_text |
|:---|---:|:---|
| King’s (PA); Wilkes | 0 | No Huddle-Shotgun King,Cooper pass incomplete short middle thrown to WIL40 QB hurried by Richino,Michael PENALTY KIN Offside offsetting WIL Intentional Grounding offsetting. NO PLAY. |
| Wilkes; King’s (PA) | NA | Tapler,Noah kickoff 65 yards to the WIL00, Touchback PENALTY WIL UNS: Unsportsmanlike Conduct declined KIN UNS: Unsportsmanlike Conduct declined. |

**`situation_suspect`.** ncaa.com’s down, distance or spot sometimes
contradicts the plays before it (a skipped down, a missing line). The
printed values are kept, and those rows are marked. Leave them out when
grouping by down or distance:

``` r

count(pbp, situation_suspect)
#> # A tibble: 2 × 2
#>   situation_suspect      n
#>   <lgl>              <int>
#> 1 FALSE             205410
#> 2 TRUE                1260
```

## 5. Combine results and plays

`game_id` joins the two tables. Adding each game’s `winner` to CMU’s
plays compares its offense in wins and losses:

``` r

cmu |>
  left_join(games |> select(game_id, winner), by = "game_id") |>
  filter(pos_team == "Carnegie Mellon", scrimmage_play, !penalty_no_play) |>
  mutate(result = if_else(winner == "Carnegie Mellon", "won", "lost")) |>
  group_by(result) |>
  summarise(games = n_distinct(game_id), plays = n(),
            yards_per_play = round(mean(yards_gained, na.rm = TRUE), 2))
#> # A tibble: 2 × 4
#>   result games plays yards_per_play
#>   <chr>  <int> <int>          <dbl>
#> 1 lost       5   317           5.99
#> 2 won        6   426           6.75
```

The same steps across a conference: each Centennial team’s third-down
conversion rate in all its games. A 3rd down counts as converted when it
scores a touchdown or the same team’s next snap is a 1st down;
`situation_suspect` rows are left out:

``` r

cc_pbp <- load_d3_pbp(2025, conference = "CC")
cc_teams <- load_d3_teams(2025, conference = "CC")$team

cc_pbp |>
  filter(!is.na(down)) |>
  group_by(game_id) |>
  mutate(converted = touchdown | (lead(down) == 1 & lead(pos_team) == pos_team)) |>
  ungroup() |>
  filter(down == 3, !penalty_no_play, !situation_suspect, pos_team %in% cc_teams) |>
  group_by(team = pos_team) |>
  summarise(third_downs = n(), converted = sum(converted, na.rm = TRUE),
            rate = round(converted / third_downs, 3)) |>
  arrange(desc(rate)) |>
  knitr::kable()
```

| team                | third_downs | converted |  rate |
|:--------------------|------------:|----------:|------:|
| Dickinson           |         115 |        61 | 0.530 |
| Johns Hopkins       |         168 |        88 | 0.524 |
| Ursinus             |         127 |        65 | 0.512 |
| Muhlenberg          |         152 |        73 | 0.480 |
| Franklin & Marshall |         134 |        58 | 0.433 |
| Carnegie Mellon     |         129 |        54 | 0.419 |
| Gettysburg          |         139 |        55 | 0.396 |
| McDaniel            |         127 |        42 | 0.331 |

## 6. Build it yourself

[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md)
makes the same table by scraping ncaa.com, for a season that isn’t
released yet. It isn’t run here: each game is a request to ncaa.com,
made 6 seconds apart to keep the load light, so one team’s season takes
about 4 minutes and a whole season about 2 hours.

``` r

# one team's games, with the validation reports written to checks/
cmu_2025 <- build_season(2025, teams = "Carnegie Mellon", check_dir = "checks")

# a conference, at most 20 new requests in this call (run it again to continue)
cc_2025 <- build_season(2025, conference = "CC", max_requests = 20)
```

- **`teams =` / `conference =`:** which games, as in the loaders.
- **Caching:** every ncaa.com response is saved and never requested
  again, so a second call is quick and an interrupted call carries on
  where it stopped. `max_requests` caps the new requests in one call,
  and `delay` sets the seconds between them (6 by default).
- **`out_dir`:** also writes one CSV per game to that folder.
- **`check_dir`:** writes the validation reports. `build_report.md` says
  how many games’ plays add up to their final score, and lists any game
  that couldn’t be built or isn’t on ncaa.com yet (those stay pending
  and are fetched on a later call).

Only the 2025 season has been checked game by game, and ncaa.com’s files
vary by host school, so check the reports for any other season.
