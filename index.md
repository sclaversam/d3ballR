# d3ballR

Play-by-play data for **NCAA Division III football**, read from ncaa.com
into tidy, cfbfastR-style tables.

The college football data ecosystem stops at Division I: `cfbfastR` and
the CollegeFootballData API cover only FBS and FCS. Division II and III
are absent from every published dataset ([coverage
audit](https://github.com/sclaversam/d3ballR/blob/main/docs/cfbfastr_d2_d3_coverage_audit.Rmd)).
d3ballR fills that gap for Division III.

## Status: the 2025 season

- **Coverage:** every game on ncaa.com’s 2025 Division III scoreboards:
  1,263 games and 206,670 plays, regular season through the Stagg Bowl.
- **Checks:** in 1,262 of 1,263 games, the play-by-play’s points add up
  to the final score. The other, CWRU at Rowan, was stopped by
  thunderstorms in the 3rd quarter (Rowan 17-14) and declared a 17-17
  tie: its play-by-play is complete, but the final was agreed, not
  scored.

## Install

``` r

# installs remotes first if you don't have it
if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
remotes::install_github("sclaversam/d3ballR")
```

## Quick start

Five functions:
[`load_d3_teams()`](https://sclaversam.github.io/d3ballR/reference/load_d3_teams.md)
and
[`load_d3_conferences()`](https://sclaversam.github.io/d3ballR/reference/load_d3_conferences.md)
look up names,
[`load_d3_games()`](https://sclaversam.github.io/d3ballR/reference/load_d3_games.md)
and
[`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md)
read the released data, and
[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md)
scrapes and builds it yourself. The output below each example is what it
prints.

``` r

library(d3ballR)
library(dplyr)
```

### Looking up names

`teams =` and `conference =` need ncaa.com’s spellings.
[`load_d3_teams()`](https://sclaversam.github.io/d3ballR/reference/load_d3_teams.md)
lists every team with its conference, and
[`load_d3_conferences()`](https://sclaversam.github.io/d3ballR/reference/load_d3_conferences.md)
the conference names and codes:

``` r

load_d3_teams(conference = "CC")
#> # A tibble: 8 × 6
#>   season team                conference            conference_code d3    ncaa_conference_tag
#>    <int> <chr>               <chr>                 <chr>           <lgl> <chr>              
#> 1   2025 Carnegie Mellon     Centennial Conference CC              TRUE  centennial         
#> 2   2025 Dickinson           Centennial Conference CC              TRUE  centennial         
#> 3   2025 Franklin & Marshall Centennial Conference CC              TRUE  centennial         
#> 4   2025 Gettysburg          Centennial Conference CC              TRUE  centennial         
#> 5   2025 Johns Hopkins       Centennial Conference CC              TRUE  centennial         
#> 6   2025 McDaniel            Centennial Conference CC              TRUE  centennial         
#> 7   2025 Muhlenberg          Centennial Conference CC              TRUE  centennial         
#> 8   2025 Ursinus             Centennial Conference CC              TRUE  centennial

load_d3_conferences() |> head(5)
#> # A tibble: 5 × 4
#>   season conference                                   conference_code n_teams
#>    <int> <chr>                                        <chr>             <int>
#> 1   2025 American Rivers Conference                   ARC                   8
#> 2   2025 American Southwest Conference                ASC                   5
#> 3   2025 Centennial Conference                        CC                    8
#> 4   2025 College Conference of Illinois and Wisconsin CCIW                  9
#> 5   2025 Conference of New England                    CNE                   8
```

[`load_d3_teams()`](https://sclaversam.github.io/d3ballR/reference/load_d3_teams.md)
also lists D3 teams’ non-D3 opponents, with no conference; its `d3`
column marks which teams are Division III.

The loaders and
[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md)
pick games with these names:

- **`teams`:** ncaa.com’s short names (“Carnegie Mellon”, “Trinity
  (TX)”).
- **`conference`:** a name or code (“Centennial Conference” or “CC”). It
  keeps every game a conference’s teams played, non-conference and
  playoff games included.
- **Both:** games matching either are kept. A misspelled name gets a
  suggestion.

### The game list

[`load_d3_games()`](https://sclaversam.github.io/d3ballR/reference/load_d3_games.md)
is one row per game, with dates, final scores, the winner, conferences
and NCAA tournament round. It comes with the package, so it needs no
download. Use it for results: a game called early can have an agreed
final its plays don’t add up to.

``` r

games <- load_d3_games(2025)
nrow(games)
#> [1] 1263

load_d3_games(2025, teams = "Carnegie Mellon") |>
  select(game_date, season_type, away, away_score, home, home_score, winner)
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
```

`season_type` is “regular” or “postseason”: NCAA tournament games (they
have a `bracket_round`, 1 for the first round to 6 for the Stagg Bowl)
and any game after the regular season’s last Saturday, such as bowl
games (CMU’s win over Misericordia). Counting by both:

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

### The play-by-play

[`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md)
downloads the season once (about 6 MB) and reads it from disk after
that. One row per play:

``` r

pbp <- load_d3_pbp(2025)
dim(pbp)
#> [1] 206670     68
```

Pick games with `teams`. Here is one Carnegie Mellon touchdown drive at
Johns Hopkins:

``` r

cmu <- load_d3_pbp(2025, teams = "Carnegie Mellon")

cmu |>
  filter(game_id == "6461734", drive_number == 7) |>
  select(down, distance, yards_to_goal, play_type, yards_gained, play_text)
#> # A tibble: 8 × 6
#>    down distance yards_to_goal play_type       yards_gained play_text                                         
#>   <int>    <int>         <int> <chr>                  <int> <chr>                                             
#> 1    NA       NA            NA kickoff                   NA Wayt,Kaleb kickoff 65 yards to the CMU00 McCullou…
#> 2     1       10            72 penalty_no_play           NA PENALTY CMU False Start (Llenza,Zach) 5 yards fro…
#> 3     1       15            77 pass_incomplete            0 No Huddle-Shotgun McGinnis IV,Joey pass incomplet…
#> 4     2       15            77 pass_complete             13 No Huddle-Shotgun McGinnis IV,Joey pass complete …
#> 5     3        2            64 pass_complete              5 No Huddle-Shotgun McGinnis IV,Joey pass complete …
#> 6     1       10            59 pass_complete             38 No Huddle-Shotgun McGinnis IV,Joey pass complete …
#> 7     1       10            21 pass_complete             21 No Huddle-Shotgun McGinnis IV,Joey pass complete …
#> 8    NA       NA            NA extra_point               NA Caputo,Justin kick attempt good (H: Salters,Jacks…
```

`play_text` (and `situation`) is ncaa.com’s text, kept as printed, so
every derived value can be checked against its source.

### A conference

`conference` takes a name or a code (“Centennial Conference” or “CC”).
It keeps every game a conference’s teams played; `conference_game` picks
out the games between two of them:

``` r

cc <- load_d3_pbp(2025, conference = "CC")
length(unique(cc$game_id))
#> [1] 60

cc_conf <- cc[cc$conference_game, ]
length(unique(cc_conf$game_id))
#> [1] 28
```

A first summary: yards per play for each Centennial team on offense in
conference games:

``` r

cc_conf |>
  filter(scrimmage_play, !penalty_no_play) |>
  group_by(team = pos_team) |>
  summarise(plays = n(), yards_per_play = round(mean(yards_gained, na.rm = TRUE), 2)) |>
  arrange(desc(yards_per_play))
#> # A tibble: 8 × 3
#>   team                plays yards_per_play
#>   <chr>               <int>          <dbl>
#> 1 Johns Hopkins         505           7.04
#> 2 Carnegie Mellon       479           6.75
#> 3 Muhlenberg            492           6.2 
#> 4 Ursinus               483           5.91
#> 5 Franklin & Marshall   468           5.87
#> 6 Dickinson             494           5.69
#> 7 Gettysburg            488           5.69
#> 8 McDaniel              464           4.2
```

### Building it yourself

[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md)
makes the same table by scraping ncaa.com, for a season that isn’t
released yet. Requests are 6 seconds apart and cached, so one team’s
season takes about 4 minutes and a whole season about 2 hours; a second
run is instant.

``` r

cmu <- build_season(2025, teams = "Carnegie Mellon", check_dir = "checks")
```

Only 2025 has been validated, so check other seasons’ results:
`check_dir` writes the validation reports.

## Vignettes

Both are on the package website,
**<https://sclaversam.github.io/d3ballR/>**, with their output and
charts, along with every function’s help page.

- **[Getting
  started](https://sclaversam.github.io/d3ballR/articles/d3ballR.html):**
  Carnegie Mellon’s season and the Centennial, using every function:
  finding names, results, plays, reading a play correctly, joining
  results to plays, and building a season yourself.
- **[Exploring Division III
  football](https://sclaversam.github.io/d3ballR/articles/exploring-d3-football.html):**
  example analysis of 2025 with charts: run/pass mix, fourth downs,
  drive outcomes by field position, halftime leads, margins of victory
  and penalties.

To read them in R, with their output and charts, install with
`build_vignettes = TRUE`:

``` r

remotes::install_github("sclaversam/d3ballR", build_vignettes = TRUE)
vignette("d3ballR")
vignette("exploring-d3-football")
```

To step through examples line by line, open
[examples/try_d3ballR.R](https://github.com/sclaversam/d3ballR/blob/main/examples/try_d3ballR.R)
in RStudio or VS Code.

## What’s in each row

[`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md)
has 68 columns, one row per play:

| Group | Columns |
|----|----|
| Game | `game_id`, `season`, `game_date`, `week`, `season_type`, `home`, `away`, conferences, `conference_game` |
| Order | `play_index` (order within the game), `drive_number`, `drive_play_number`, `period` (1-4, 5+ for overtime), `half` |
| Clock | `clock_start`, `clock_end` (`"MM:SS"` left in the quarter at the snap and when the play ended; NA when not known exactly), `clock_start_at_most`, `clock_start_at_least` (the range the snap’s clock lies in), and the same four as integer seconds left in the game (`secs_left_start`, …; 3:50 in the 2nd quarter is 2030). NA in overtime |
| Situation | `pos_team` (offense), `def_pos_team`, the score before the play, `down`, `distance`, `yards_to_goal`, `Goal_To_Go` |
| Play | `play_type`, `scrimmage_play`, `yards_gained`, flags (`rush`, `pass_attempt`, `completion`, `sack`, `int`, `fumble_vec`, `turnover`, `touchdown`, …), kick and return yards |
| Scoring and drives | `score_pts`, `scoring_play`, `td_team`, `drive_result` |
| Series | `new_series`, `situation_suspect` (ncaa.com’s down, distance or spot contradicts the plays before) |
| Penalties | `penalty_flag`, `penalty_yards_signed`, `penalized_team`, `penalty_no_play`, `penalty_declined` |
| Source text | `situation`, `play_text`, `penalty_play_text`: ncaa.com’s text, as printed |

Every column, and the game list’s, team list’s and conference list’s, is
defined in
**[docs/schema.md](https://github.com/sclaversam/d3ballR/blob/main/docs/schema.md)**.

## For contributors

How the data is built and checked:

- **[docs/pipeline.md](https://github.com/sclaversam/d3ballR/blob/main/docs/pipeline.md):**
  the pipeline’s stages, how to run it, what’s checked, known issues,
  and the roadmap.
- **[docs/functions.md](https://github.com/sclaversam/d3ballR/blob/main/docs/functions.md):**
  every function (the 5 for users, and the internal ones by pipeline
  stage), with its inputs and output.
- **[docs/CHANGELOG.md](https://github.com/sclaversam/d3ballR/blob/main/docs/CHANGELOG.md)**
  and
  **[docs/walkthrough.md](https://github.com/sclaversam/d3ballR/blob/main/docs/walkthrough.md):**
  every change to the output, the decisions behind it, and worked
  examples.

&nbsp;

    R/                 package code (pipeline stages; see docs/pipeline.md)
    tests/testthat/    unit tests + data tests over every built game
    vignettes/         d3ballR.Rmd (Getting started), exploring-d3-football.Rmd (example analysis)
    examples/          try_d3ballR.R, a script to step through
    scripts/           build_season.R, release_season.R, render_readme.R, functions_md.R
    pbp/{season}/      built play-by-play, one CSV per game
    checks/{season}/   validation reports for that season
    data-raw/          ncaa.com game lists and conference tables, known exceptions, saved stats.ncaa.org pages (response cache: gitignored)
    docs/              schema.md, functions.md, pipeline.md, CHANGELOG.md, walkthrough.md, coverage audit

Roadmap: CMU 2025 → Centennial Conference 2025 → all of D3 2025 →
package release (done) → other seasons.
