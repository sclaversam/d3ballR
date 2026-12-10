# Load pre-built Division III play-by-play

Downloads the released play-by-play for one or more seasons: every game
on ncaa.com's Division III scoreboards, regular season through the Stagg
Bowl, one row per play. The file is downloaded once (about 6 MB a
season) and kept in `tools::R_user_dir("d3ballR", "cache")`, so later
calls read it from disk.

## Usage

``` r
load_d3_pbp(
  seasons = latest_season(),
  teams = NULL,
  conference = NULL,
  refresh = FALSE
)
```

## Arguments

- seasons:

  Season years (the fall the season starts in). Released so far: 2025.
  Default: the latest released season.

- teams:

  Team names to keep games of, as ncaa.com spells them ("Carnegie
  Mellon", "Trinity (TX)"; see
  [`load_d3_games()`](https://sclaversam.github.io/d3ballR/reference/load_d3_games.md)),
  or NULL.

- conference:

  Conferences to keep games of, by name or code ("Centennial Conference"
  or "CC"; see `inst/extdata/conference_names.csv`), or NULL. Every game
  involving a team of the conference is kept, non-conference and playoff
  games included; `conference_game` picks out the conference games. With
  `teams` too, games matching either are kept. With neither, every game.

- refresh:

  Download again even if a copy is saved (to pick up a corrected
  release).

## Value

A tibble, one row per play.

## Details

The 68 columns follow cfbfastR's names where an equivalent exists. Each
is defined in `docs/schema.md` in the package's GitHub repository. Two
to know about:

- `situation_suspect`: TRUE where ncaa.com's down, distance or spot
  contradicts the plays before it (a skipped down, a missing line). The
  printed values are kept; leave these rows out when grouping by down or
  distance.

- `situation` and `play_text`: ncaa.com's raw text, so every derived
  value can be checked against its source.

## Examples

``` r
if (FALSE) { # \dontrun{
pbp <- load_d3_pbp(2025)
cmu <- load_d3_pbp(2025, teams = "Carnegie Mellon")
cc <- load_d3_pbp(2025, conference = "CC")
cc[cc$conference_game, ]  # Centennial conference games only
} # }
```
