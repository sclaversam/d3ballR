# Which games to keep for a `teams` / `conference` filter

A game is kept when one of its teams is in `teams`, or one of its teams'
conferences is in `conference` (meaning "every game of the conference's
teams", decided by Sam, 2026-11-28). With neither, every game. Unknown
team or conference names stop with suggestions
([`check_team_names()`](https://sclaversam.github.io/d3ballR/reference/check_team_names.md),
[`match_conferences()`](https://sclaversam.github.io/d3ballR/reference/match_conferences.md)).

## Usage

``` r
keep_games(games, teams = NULL, conference = NULL)
```

## Arguments

- games:

  A data frame with `home`, `away`, `home_team_conference`,
  `away_team_conference` (the game list, or play-by-play).

- teams:

  Team names, or NULL.

- conference:

  Conference names or codes, or NULL.

## Value

Logical vector, one per row.
