# Getting started with d3ballR

<!-- Made from docs/getting_started.Rmd by scripts/getting_started.R; edit the .Rmd, not the .md. -->



The code below is run on the released 2025 data, and the output under each
piece of code is what it printed. Every column is defined in
[schema.md](schema.md); every function in [functions.md](functions.md).
To run the code yourself line by line, download
[examples/try_d3ballR.R](../examples/try_d3ballR.R) and open it in RStudio
or VS Code.

## Install and load


``` r
# install.packages("remotes")
remotes::install_github("sclaversam/d3ballR")
```


``` r
library(d3ballR)
library(dplyr)  # used below for summaries; d3ballR doesn't need it attached
```

## Looking up names

`teams =` and `conference =` take ncaa.com's spellings. `load_d3_teams()`
lists every team in the data with its conference, one row per team per
season:


``` r
teams <- load_d3_teams(2025)
nrow(teams)
#> [1] 280
teams |> filter(team %in% c("Carnegie Mellon", "Trinity (TX)", "Keystone", "Buffalo"))
#> # A tibble: 4 × 5
#>   season team            conference                    conference_code ncaa_conference_tag
#>    <int> <chr>           <chr>                         <chr>           <chr>              
#> 1   2025 Carnegie Mellon Centennial Conference         CC              centennial         
#> 2   2025 Trinity (TX)    Southern Athletic Association SAA             saa                
#> 3   2025 Buffalo         <NA>                          <NA>            mac                
#> 4   2025 Keystone        <NA>                          <NA>            diii-independent
```

The data includes D3 teams' non-D3 opponents (Buffalo, a D-I team, plays
in the MAC). Their `conference` is NA, as it is for D3 independents such as
Keystone; `ncaa_conference_tag` is ncaa.com's own tag.

`load_d3_conferences()` lists the conference names and codes
`conference =` takes, with each one's number of teams:


``` r
load_d3_conferences(2025)
#> # A tibble: 29 × 4
#>   season conference                                   conference_code n_teams
#>    <int> <chr>                                        <chr>             <int>
#> 1   2025 American Rivers Conference                   ARC                   8
#> 2   2025 American Southwest Conference                ASC                   5
#> 3   2025 Centennial Conference                        CC                    8
#> 4   2025 College Conference of Illinois and Wisconsin CCIW                  9
#> 5   2025 Conference of New England                    CNE                   8
#> 6   2025 Empire 8                                     E8                    8
#> # ℹ 23 more rows
```

## The game list

`load_d3_games()` is one row per game, with each game's final score and
`winner` (a team's name, or "tie"). It ships with the package, so it needs
no download. Use it for results rather than the play-by-play: a game
called early can have an agreed final its plays don't add up to.


``` r
games <- load_d3_games(2025)
nrow(games)
#> [1] 1263
count(games, season_type)
#> # A tibble: 2 × 2
#>   season_type     n
#>   <chr>       <int>
#> 1 postseason     49
#> 2 regular      1214
```

The NCAA tournament games have a `bracket_round` (1 is the first round, 6
the Stagg Bowl):


``` r
games |>
  filter(bracket_round == 6) |>
  select(game_date, away, away_score, home, home_score, winner)
#> # A tibble: 1 × 6
#>   game_date  away           away_score home               home_score winner        
#>   <chr>      <chr>               <int> <chr>                   <int> <chr>         
#> 1 2026-01-04 UW-River Falls         24 North Central (IL)         14 UW-River Falls
```

`conference` keeps every game a conference's teams played, non-conference
and playoff games included. `conference_game` picks out the games between
two teams of the same conference. Here they give the Centennial
Conference's 2025 standings:


``` r
cc <- load_d3_games(2025, conference = "CC")
nrow(cc)
#> [1] 60
sum(cc$conference_game)
#> [1] 28

cc_games <- cc[cc$conference_game, ]
tibble(team = c(cc_games$home, cc_games$away),
       winner = c(cc_games$winner, cc_games$winner)) |>
  group_by(team) |>
  summarise(wins = sum(winner == team), losses = sum(winner != team & winner != "tie"),
            ties = sum(winner == "tie")) |>
  arrange(desc(wins)) |>
  knitr::kable()
```



|team                | wins| losses| ties|
|:-------------------|----:|------:|----:|
|Franklin & Marshall |    7|      0|    0|
|Johns Hopkins       |    6|      1|    0|
|Muhlenberg          |    5|      2|    0|
|Carnegie Mellon     |    3|      4|    0|
|Dickinson           |    3|      4|    0|
|Ursinus             |    3|      4|    0|
|Gettysburg          |    1|      6|    0|
|McDaniel            |    0|      7|    0|



A name or code works, in any capitalisation ("CC", "centennial
conference"), and a misspelling gets a suggestion:


``` r
load_d3_games(2025, conference = "Centenial")
#> Error: Unknown conference: "Centenial" (did you mean "Centennial Conference"?). Use a name or code from: ARC, ASC, CC, CCIW, CNE, E8, HCAC, LAND, LL, MAC, MASCAC, MIAA, MIAC, MWC, NACC, NCAC, NESCAC, NEWMAC, NJAC, NWC, OAC, ODAC, PAC, SAA, SCAC, SCIAC, UMAC, USAC, WIAC.
```

## The play-by-play

`load_d3_pbp()` downloads the season once (about 6 MB) and reads it from
disk after that. One row per play, 68 columns:


``` r
pbp <- load_d3_pbp(2025)
dim(pbp)
#> [1] 206670     68
```

`teams` and `conference` filter the same way as for the game list:


``` r
cmu <- load_d3_pbp(2025, teams = "Carnegie Mellon")
cmu |> distinct(game_id, game_date, away, home)
#> # A tibble: 11 × 4
#>    game_id game_date  away                home           
#>    <chr>   <chr>      <chr>               <chr>          
#>  1 6461445 2025-09-06 Carnegie Mellon     UChicago       
#>  2 6462021 2025-09-13 Wis.-La Crosse      Carnegie Mellon
#>  3 6461930 2025-09-20 Berry               Carnegie Mellon
#>  4 6462022 2025-10-04 McDaniel            Carnegie Mellon
#>  5 6461734 2025-10-11 Carnegie Mellon     Johns Hopkins  
#>  6 6461888 2025-10-18 Gettysburg          Carnegie Mellon
#>  7 6462024 2025-10-25 Carnegie Mellon     Muhlenberg     
#>  8 6462025 2025-11-01 Carnegie Mellon     Dickinson      
#>  9 6462027 2025-11-08 Franklin & Marshall Carnegie Mellon
#> 10 6462013 2025-11-15 Carnegie Mellon     Ursinus        
#> 11 6533658 2025-11-22 Misericordia        Carnegie Mellon
```

### One play, every column

Carnegie Mellon's 3rd and 2 in the second quarter at Johns Hopkins
(2025-10-11), converted with a 5-yard pass:


``` r
play <- cmu |> filter(game_id == "6461734", drive_number == 7, down == 3)
tibble(column = names(play), value = vapply(play, function(x) as.character(x), character(1))) |>
  knitr::kable()
```



|column                   |value                                                                                                                                                            |
|:------------------------|:----------------------------------------------------------------------------------------------------------------------------------------------------------------|
|game_id                  |6461734                                                                                                                                                          |
|season                   |2025                                                                                                                                                             |
|game_date                |2025-10-11                                                                                                                                                       |
|week                     |7                                                                                                                                                                |
|season_type              |regular                                                                                                                                                          |
|home                     |Johns Hopkins                                                                                                                                                    |
|away                     |Carnegie Mellon                                                                                                                                                  |
|home_team_conference     |Centennial Conference                                                                                                                                            |
|away_team_conference     |Centennial Conference                                                                                                                                            |
|conference_game          |TRUE                                                                                                                                                             |
|play_index               |70                                                                                                                                                               |
|drive_number             |7                                                                                                                                                                |
|drive_play_number        |5                                                                                                                                                                |
|period                   |2                                                                                                                                                                |
|half                     |1                                                                                                                                                                |
|clock_start              |NA                                                                                                                                                               |
|clock_end                |NA                                                                                                                                                               |
|clock_start_at_most      |03:50                                                                                                                                                            |
|clock_start_at_least     |02:00                                                                                                                                                            |
|secs_left_start          |NA                                                                                                                                                               |
|secs_left_end            |NA                                                                                                                                                               |
|secs_left_start_at_most  |2030                                                                                                                                                             |
|secs_left_start_at_least |1920                                                                                                                                                             |
|pos_team                 |Carnegie Mellon                                                                                                                                                  |
|def_pos_team             |Johns Hopkins                                                                                                                                                    |
|pos_team_score           |17                                                                                                                                                               |
|def_pos_team_score       |7                                                                                                                                                                |
|score_diff               |10                                                                                                                                                               |
|down                     |3                                                                                                                                                                |
|distance                 |2                                                                                                                                                                |
|yards_to_goal            |64                                                                                                                                                               |
|Goal_To_Go               |FALSE                                                                                                                                                            |
|play_type                |pass_complete                                                                                                                                                    |
|scrimmage_play           |TRUE                                                                                                                                                             |
|yards_gained             |5                                                                                                                                                                |
|rush                     |FALSE                                                                                                                                                            |
|pass_attempt             |TRUE                                                                                                                                                             |
|completion               |TRUE                                                                                                                                                             |
|sack                     |FALSE                                                                                                                                                            |
|int                      |FALSE                                                                                                                                                            |
|fumble_vec               |FALSE                                                                                                                                                            |
|turnover                 |FALSE                                                                                                                                                            |
|downs_turnover           |FALSE                                                                                                                                                            |
|touchdown                |FALSE                                                                                                                                                            |
|return_touchdown         |FALSE                                                                                                                                                            |
|td_team                  |NA                                                                                                                                                               |
|safety                   |FALSE                                                                                                                                                            |
|field_goal_attempt       |FALSE                                                                                                                                                            |
|field_goal_made          |FALSE                                                                                                                                                            |
|punt                     |FALSE                                                                                                                                                            |
|yds_kickoff              |NA                                                                                                                                                               |
|yds_kickoff_return       |NA                                                                                                                                                               |
|yds_punted               |NA                                                                                                                                                               |
|yds_punt_return          |NA                                                                                                                                                               |
|yds_fg                   |NA                                                                                                                                                               |
|scoring_play             |FALSE                                                                                                                                                            |
|score_pts                |0                                                                                                                                                                |
|drive_result             |TD                                                                                                                                                               |
|new_series               |FALSE                                                                                                                                                            |
|situation_suspect        |FALSE                                                                                                                                                            |
|penalty_flag             |FALSE                                                                                                                                                            |
|penalty_yards_signed     |NA                                                                                                                                                               |
|penalized_team           |NA                                                                                                                                                               |
|penalty_no_play          |FALSE                                                                                                                                                            |
|penalty_declined         |NA                                                                                                                                                               |
|penalty_play_text        |NA                                                                                                                                                               |
|situation                |3rd and 2 at CMU36                                                                                                                                               |
|play_text                |No Huddle-Shotgun McGinnis IV,Joey pass complete short left to McCullough,Nick caught at CMU39, for 5 yards to the CMU41 (Hogg,Carter), out of bounds, 1ST DOWN. |



`situation` and `play_text` are ncaa.com's text, kept as printed. Every
other column is derived from them, so any value can be checked against its
source.

### One drive

The same drive, play by play. `yards_to_goal` is the distance to the
end zone the offense is attacking. `new_series` is TRUE on the first snap
of each set of downs:


``` r
cmu |>
  filter(game_id == "6461734", drive_number == 7) |>
  select(clock_start, down, distance, yards_to_goal, play_type, yards_gained,
         penalty_yards_signed, new_series, play_text) |>
  knitr::kable()
```



|clock_start | down| distance| yards_to_goal|play_type       | yards_gained| penalty_yards_signed|new_series |play_text                                                                                                                                                        |
|:-----------|----:|--------:|-------------:|:---------------|------------:|--------------------:|:----------|:----------------------------------------------------------------------------------------------------------------------------------------------------------------|
|03:59       |   NA|       NA|            NA|kickoff         |           NA|                   NA|FALSE      |Wayt,Kaleb kickoff 65 yards to the CMU00 McCullough,Nick return 28 yards to the CMU28 (Kramer,Spencer; Trainer,Browning).                                        |
|03:50       |    1|       10|            72|penalty_no_play |           NA|                   -5|TRUE       |PENALTY CMU False Start (Llenza,Zach) 5 yards from CMU28 to CMU23. NO PLAY.                                                                                      |
|03:50       |    1|       15|            77|pass_incomplete |            0|                   NA|FALSE      |No Huddle-Shotgun McGinnis IV,Joey pass incomplete short left to Kolke,Reece thrown to CMU40 broken up by Bourdo,Carson.                                         |
|NA          |    2|       15|            77|pass_complete   |           13|                   NA|FALSE      |No Huddle-Shotgun McGinnis IV,Joey pass complete short right to McCullough,Brendan caught at CMU30, for 13 yards to the CMU36 (Schondelmayer,Jack).              |
|NA          |    3|        2|            64|pass_complete   |            5|                   NA|FALSE      |No Huddle-Shotgun McGinnis IV,Joey pass complete short left to McCullough,Nick caught at CMU39, for 5 yards to the CMU41 (Hogg,Carter), out of bounds, 1ST DOWN. |
|NA          |    1|       10|            59|pass_complete   |           38|                   NA|TRUE       |No Huddle-Shotgun McGinnis IV,Joey pass complete deep right to Sheets,Carter caught at JHU21, for 38 yards to the JHU21, End Of Play, 1ST DOWN.                  |
|02:00       |    1|       10|            21|pass_complete   |           21|                   NA|TRUE       |No Huddle-Shotgun McGinnis IV,Joey pass complete deep left to McCullough,Nick caught at JHU00, for 21 yards to the JHU00 TOUCHDOWN, clock 01:53, 1ST DOWN.       |
|01:53       |   NA|       NA|            NA|extra_point     |           NA|                   NA|FALSE      |Caputo,Justin kick attempt good (H: Salters,Jackson, LS: Orlando,Joey).                                                                                          |



What to notice:

- **Kickoffs:** `pos_team` is the receiving team, so the kickoff is the
  first row of the receiving team's drive. It has no down.
- **A foul before the snap** (the false start) is its own row, with
  `play_type` "penalty_no_play". It has no `yards_gained`, only
  `penalty_yards_signed` (-5, against the offense).
- **The clock** is printed on only some plays. `clock_start` is NA on the
  others; `clock_start_at_most` and `clock_start_at_least` bound it.

### Yards and penalties add up to the ball's move

`yards_gained + penalty_yards_signed` is how far the ball moved to the next
snap (on 99.8% of plays; the rest are where ncaa.com's spots contradict
its own text). Johns Hopkins's next drive has a 3-yard catch with a 15-yard
roughing-the-passer foul on Carnegie Mellon. Here is that play and the
snap after it:


``` r
drive <- cmu |> filter(game_id == "6461734", drive_number == 8)
i <- grep("Roughing", drive$play_text)
drive |>
  slice(i, i + 1) |>
  select(down, distance, yards_to_goal, play_type, yards_gained, penalty_yards_signed,
         penalized_team, play_text) |>
  knitr::kable()
```



| down| distance| yards_to_goal|play_type       | yards_gained| penalty_yards_signed|penalized_team  |play_text                                                                                                                                                                                                                  |
|----:|--------:|-------------:|:---------------|------------:|--------------------:|:---------------|:--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
|    2|       13|            65|pass_complete   |            3|                   15|Carnegie Mellon |No Huddle-Shotgun Harvey,Bay pass complete short right to Schroeder,Geoff caught at JHU34, for 3 yards to the JHU38 (Warren,Connor), out of bounds PENALTY CMU Roughing The Passer 15 yards from JHU38 to CMU47, 1ST DOWN. |
|    1|       10|            47|penalty_no_play |           NA|                  -10|Johns Hopkins   |PENALTY JHU Holding (Pearson,Charlie) 10 yards from CMU47 to JHU43. NO PLAY.                                                                                                                                               |



3 yards on the catch plus 15 on the foul is 18: the ball went from 65
yards to go to 47, a new 1st and 10. `penalty_yards_signed` is from the
offense's view, so a foul on the defense is positive.

## Summaries

Yards per play across Division III, by kind of play (snaps that counted,
so not "NO PLAY" fouls):


``` r
pbp |>
  filter(scrimmage_play, !penalty_no_play) |>
  mutate(kind = case_when(rush ~ "rush",
                          pass_attempt | sack ~ "pass (incl. sacks)",
                          TRUE ~ "other")) |>
  filter(kind != "other") |>
  group_by(kind) |>
  summarise(plays = n(), yards_per_play = round(mean(yards_gained, na.rm = TRUE), 2))
#> # A tibble: 2 × 3
#>   kind               plays yards_per_play
#>   <chr>              <int>          <dbl>
#> 1 pass (incl. sacks) 77816           6.52
#> 2 rush               83675           4.68
```

Third-down conversion rate for each Centennial team, all its games. A 3rd
down is converted when it scores a touchdown or the same team's next snap
is a 1st down. Rows marked `situation_suspect` are left out (see below):


``` r
cc_pbp <- load_d3_pbp(2025, conference = "CC")
cc_teams <- unique(c(cc$home[cc$home_team_conference %in% "Centennial Conference"],
                     cc$away[cc$away_team_conference %in% "Centennial Conference"]))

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



|team                | third_downs| converted|  rate|
|:-------------------|-----------:|---------:|-----:|
|Dickinson           |         115|        61| 0.530|
|Johns Hopkins       |         168|        88| 0.524|
|Ursinus             |         127|        65| 0.512|
|Muhlenberg          |         152|        73| 0.480|
|Franklin & Marshall |         134|        58| 0.433|
|Carnegie Mellon     |         129|        54| 0.419|
|Gettysburg          |         139|        55| 0.396|
|McDaniel            |         127|        42| 0.331|



## Things to know

**`situation_suspect`.** ncaa.com's down, distance or spot sometimes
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

**Penalties on both teams.** When both teams fouled on one play,
`penalized_team` names both, separated by "; ". Offsetting fouls move the
ball 0 yards; when both are declined, `penalty_yards_signed` is NA:


``` r
pbp |>
  filter(grepl("; ", penalized_team)) |>
  select(penalized_team, penalty_yards_signed, play_text) |>
  head(2) |>
  knitr::kable()
```



|penalized_team      | penalty_yards_signed|play_text                                                                                                                                                                              |
|:-------------------|--------------------:|:--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
|King's (PA); Wilkes |                    0|No Huddle-Shotgun King,Cooper pass incomplete short middle thrown to WIL40 QB hurried by Richino,Michael PENALTY KIN Offside offsetting WIL Intentional Grounding offsetting. NO PLAY. |
|Wilkes; King's (PA) |                   NA|Tapler,Noah kickoff 65 yards to the WIL00, Touchback PENALTY WIL UNS: Unsportsmanlike Conduct declined KIN UNS: Unsportsmanlike Conduct declined.                                      |



**One game doesn't add up.** For 1,262 of the 1,263 games, the points in
the play-by-play add up to the final score. The other, CWRU at Rowan
(2025-09-06), was stopped by thunderstorms with 2:07 left in the 3rd
quarter, Rowan leading 17-14, and declared a 17-17 tie. Its play-by-play is
complete; the final was agreed, not scored.

**Building it yourself.** `build_season()` makes the same table by scraping
ncaa.com: a whole season, or some teams' or a conference's games
(`build_season(2025, teams = "Carnegie Mellon")` is about 35 requests, 6
seconds apart). Use it for a season that isn't released yet.
