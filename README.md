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
  final score (the other is missing its 4th quarter at the source), and every
  validation report is clean or explains its exceptions.
- **Generic:** nothing assumes a team or season.

## Install

```r
# install.packages("remotes")
remotes::install_github("sclaversam/d3ballR")
```

## Quick start

Three functions:

```r
library(d3ballR)

# the play-by-play: downloaded once (about 6 MB a season), then read from disk
pbp <- load_d3_pbp(2025)
cmu <- load_d3_pbp(2025, teams = "Carnegie Mellon")
cc  <- load_d3_pbp(2025, conference = "CC")   # every Centennial team's games
cc[cc$conference_game, ]                      # ...just the conference games

# the game list: game ids, dates, scores, conferences, NCAA tournament round
games <- load_d3_games(2025)

# scrape and build it yourself, from ncaa.com (for seasons not released yet)
cmu <- build_season(2025, teams = "Carnegie Mellon")
```

For these with their output, and more examples, see
**[Getting started](docs/getting_started.md)**. To step through them
yourself, open [examples/try_d3ballR.R](examples/try_d3ballR.R) in RStudio
or VS Code.

All three take `teams` and `conference` to pick games:
- **`teams`:** ncaa.com's short names ("Carnegie Mellon", "Trinity (TX)").
- **`conference`:** a name or code ("Centennial Conference" or "CC"; all
  codes in `inst/extdata/conference_names.csv`). It keeps every game a
  conference's teams played, non-conference and playoff games included.
- **Both:** games matching either are kept. A misspelled name gets a
  suggestion.

- **`load_d3_pbp(seasons, teams, conference)`**: the released play-by-play, one row
  per play. Released so far: 2025.
- **`load_d3_games(seasons, teams, conference)`**: one row per game. Look
  up team names here.
- **`build_season(season, teams, conference)`**: requests the season from ncaa.com and
  builds it with the same rules as the released data. Requests are 6
  seconds apart and cached, so one team's season takes about 4 minutes and
  a whole season about 2 hours; a second run is instant. Only 2025 has been
  validated, so check other seasons' results
  (`build_season(..., check_dir = "checks")` writes the validation reports).

## What's in each row

| Group | Columns |
|---|---|
| Game | `game_id`, `season`, `game_date`, `week`, `season_type`, `home`, `away`, conferences, `conference_game` |
| Drive and clock | `drive_number`, `period`, exact snap and end clocks, the snap-clock range, seconds remaining |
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
data-raw/          ncaa.com game lists and conference tables, known source gaps, saved stats.ncaa.org pages (response cache: gitignored)
examples/          try_d3ballR.R, a script to step through
docs/              getting_started.md, schema.md, functions.md, pipeline.md, CHANGELOG.md, walkthrough.md, coverage audit
```

## Docs

- **[docs/getting_started.md](docs/getting_started.md):** worked examples
  with their output: the game list, one play's every column, one drive,
  penalties, and a few summaries.
- **[docs/schema.md](docs/schema.md):** every column, and the conventions for
  reading them.
- **[docs/pipeline.md](docs/pipeline.md):** how the pipeline works, how to run
  it, what's checked, known issues, and the roadmap.
- **[docs/functions.md](docs/functions.md):** every function (the 3 for
  users, and the internal ones by pipeline stage), with its inputs and
  output.
- **[docs/CHANGELOG.md](docs/CHANGELOG.md):** how it got here, and the
  decisions made along the way.

## Roadmap

CMU 2025 → Centennial Conference 2025 → all of D3 2025 → a package
release (done) → other seasons.
