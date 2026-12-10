# Conference columns for one game

`home_team_conference` / `away_team_conference` from the season's
conference table (NA for a team in no conference: an independent or a
non-D3 opponent, or a team not in the table). `conference_game` from the
game's marker
([`ncaa_conference_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_conference_table.md):
same conference in the regular season), NOT from shared membership
alone, so a playoff game between two members isn't counted; NA when the
game has no marker. `shared_conference` (both teams in the same
conference) is returned for the report.

## Usage

``` r
game_conferences(game_id, home, away, conf)
```

## Arguments

- game_id:

  Game id.

- home, away:

  Team names (the game list's spelling).

- conf:

  Output of
  [`ncaa_conference_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_conference_table.md),
  or NULL.

## Value

A list: `home_team_conference`, `away_team_conference`,
`conference_game`, `shared_conference`.
