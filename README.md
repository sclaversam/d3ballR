<!-- README.md is made from README.Rmd: edit README.Rmd, then run
     Rscript scripts/render_readme.R -->



# d3ballR

Play-by-play data for **NCAA Division III football**, read from ncaa.com
into tidy, cfbfastR-style tables.

The college football data ecosystem stops at Division I: `cfbfastR` and the
CollegeFootballData API cover only FBS and FCS. Division II and III are absent
from every published dataset
([coverage audit](docs/cfbfastr_d2_d3_coverage_audit.Rmd)). d3ballR fills that
gap for Division III.

## Status: the 2025 season

- **Coverage:** every game on ncaa.com's 2025 Division III scoreboards:
  1,263 games, regular season through the Stagg Bowl.
- **Shape:** one row per event, 68 columns ([schema](docs/schema.md)). Names
  follow cfbfastR where an equivalent exists.
- **Checks:** 1,262 of 1,263 games' play-by-play points reconcile with the
  final score, and every validation report is clean or explains its
  exceptions. The other game, CWRU at Rowan, was stopped by thunderstorms
  with 2:07 left in the 3rd quarter (Rowan 17-14) and declared a 17-17 tie:
  its play-by-play is complete, but the final was agreed, not scored.
- **Generic:** nothing assumes a team or season.

## Install


``` r
# install.packages("remotes")
remotes::install_github("sclaversam/d3ballR")
```

## Quick start

Five functions: `load_d3_teams()` and `load_d3_conferences()` look up
names, `load_d3_games()` and `load_d3_pbp()` read the released data, and
`build_season()` scrapes and builds it yourself. The output below each
example is what it prints.


``` r
library(d3ballR)
library(dplyr)
```

### Looking up names

`teams =` and `conference =` need ncaa.com's spellings. `load_d3_teams()`
lists every team with its conference, and `load_d3_conferences()` the
conference names and codes:


``` r
load_d3_teams(conference = "CC")
#> # A tibble: 8 × 5
#>   season team                conference            conference_code ncaa_conference_tag
#>    <int> <chr>               <chr>                 <chr>           <chr>              
#> 1   2025 Carnegie Mellon     Centennial Conference CC              centennial         
#> 2   2025 Dickinson           Centennial Conference CC              centennial         
#> 3   2025 Franklin & Marshall Centennial Conference CC              centennial         
#> 4   2025 Gettysburg          Centennial Conference CC              centennial         
#> 5   2025 Johns Hopkins       Centennial Conference CC              centennial         
#> 6   2025 McDaniel            Centennial Conference CC              centennial         
#> 7   2025 Muhlenberg          Centennial Conference CC              centennial         
#> 8   2025 Ursinus             Centennial Conference CC              centennial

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

`load_d3_teams()` also lists D3 teams' non-D3 opponents, with no
conference.

### The game list

`load_d3_games()` is one row per game, with dates, final scores, the
winner, conferences and NCAA tournament round. It comes with the package,
so it needs no download. Use it for results: a game called early can have
an agreed final its plays don't add up to.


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

`season_type` is "regular" or "postseason": NCAA tournament games (they
have a `bracket_round`, 1 for the first round to 6 for the Stagg Bowl) and
any game after the regular season's last Saturday, such as bowl games
(CMU's win over Misericordia). Counting by both:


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

`load_d3_pbp()` downloads the season once (about 6 MB) and reads it from
disk after that. One row per play:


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

`play_text` (and `situation`) is ncaa.com's text, kept as printed, so every
derived value can be checked against its source.

### A conference

`conference` takes a name or a code ("Centennial Conference" or "CC"). It
keeps every game a conference's teams played; `conference_game` picks out
the games between two of them:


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

`build_season()` makes the same table by scraping ncaa.com, for a season
that isn't released yet. Requests are 6 seconds apart and cached, so one
team's season takes about 4 minutes and a whole season about 2 hours; a
second run is instant.


``` r
cmu <- build_season(2025, teams = "Carnegie Mellon")
```

Only 2025 has been validated, so check other seasons' results:
`build_season(..., check_dir = "checks")` writes the validation reports.

For a full walkthrough, see the **Getting started** vignette
([source](vignettes/d3ballR.Rmd)). To read it in R, install with
`remotes::install_github("sclaversam/d3ballR", build_vignettes = TRUE)`,
then run `vignette("d3ballR")`. The **Exploring Division III football**
vignette ([source](vignettes/exploring-d3-football.Rmd),
`vignette("exploring-d3-football")`) is example analysis: run/pass mix,
fourth downs, drive outcomes by field position, halftime leads, margins of
victory and penalties. To step through examples yourself, open
[examples/try_d3ballR.R](examples/try_d3ballR.R) in RStudio or VS Code.

### Picking games

`load_d3_pbp()`, `load_d3_games()` and `build_season()` take `teams` and
`conference` (`load_d3_teams()` takes `conference`):

- **`teams`:** ncaa.com's short names ("Carnegie Mellon", "Trinity (TX)").
  Look them up with `load_d3_teams()`.
- **`conference`:** a name or code ("Centennial Conference" or "CC"; all
  of them in `load_d3_conferences()`). It keeps every game a
  conference's teams played, non-conference and playoff games included.
- **Both:** games matching either are kept. A misspelled name gets a
  suggestion.

## What's in each row

| Group | Columns |
|---|---|
| Game | `game_id`, `season`, `game_date`, `week`, `season_type`, `home`, `away`, conferences, `conference_game` |
| Order | `play_index` (order within the game), `drive_number`, `drive_play_number`, `period` (1-4, 5+ for overtime), `half` |
| Clock | `clock_start`, `clock_end` (`"MM:SS"` left in the quarter at the snap and when the play ended; NA when not known exactly), `clock_start_at_most`, `clock_start_at_least` (the range the snap's clock lies in), and the same four as integer seconds left in the game (`secs_left_start`, ...; 3:50 in the 2nd quarter is 2030). NA in overtime |
| Situation | possession, score before the play, `down`, `distance`, `yards_to_goal`, `Goal_To_Go`, and the next snap's situation |
| Play | `play_type`, `yards_gained`, outcome flags (rush, pass, sack, turnover, touchdown, ...), scoring, `drive_result` |
| Series | `new_series`, `situation_suspect` (ncaa.com's down / distance contradicts the plays before) |
| Penalties | signed yards, penalized team, no-play, declined, raw text |
| Audit | raw `situation`, raw `play_text` |

Every column is defined in **[docs/schema.md](docs/schema.md)**.

## Repository layout

```
R/                 package code (pipeline stages; see docs/pipeline.md)
tests/testthat/    unit tests + data tests over every built game
scripts/           build_season.R (build into pbp/, checks/), release_season.R (make release files)
pbp/{season}/      built play-by-play, one CSV per game
checks/{season}/   validation reports for that season
data-raw/          ncaa.com game lists and conference tables, known exceptions, saved stats.ncaa.org pages (response cache: gitignored)
examples/          try_d3ballR.R, a script to step through
vignettes/         d3ballR.Rmd (Getting started) and exploring-d3-football.Rmd (example analysis)
docs/              schema.md, functions.md, pipeline.md, CHANGELOG.md, walkthrough.md, coverage audit
```

## Docs

- **[Getting started vignette](vignettes/d3ballR.Rmd):** a walkthrough of
  Carnegie Mellon's season and the Centennial, using every function: names,
  results, plays, reading a play, joining results to plays, and building a
  season yourself.
- **[Exploring Division III football](vignettes/exploring-d3-football.Rmd):**
  example analysis of the 2025 season, with charts.
- **[docs/schema.md](docs/schema.md):** every column, and the conventions for
  reading them.
- **[docs/pipeline.md](docs/pipeline.md):** how the pipeline works, how to run
  it, what's checked, known issues, and the roadmap.
- **[docs/functions.md](docs/functions.md):** every function (the 5 for
  users, and the internal ones by pipeline stage), with its inputs and
  output.
- **[docs/CHANGELOG.md](docs/CHANGELOG.md):** how it got here, and the
  decisions made along the way.

## Roadmap

CMU 2025 → Centennial Conference 2025 → all of D3 2025 → a package
release (done) → other seasons.
