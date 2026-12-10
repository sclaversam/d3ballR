# Forward-fill possession from drive_header / drive_start rows

Both row shapes name the possessing team: `drive_header` is "TEAM at
MM:SS" (situation == play), `drive_start` is "TEAM drive start at
MM:SS." The two can spell the team differently ("Chicago" / "UChicago"),
so both are mapped to one canonical name with `team_map` (see
[`build_team_map()`](https://sclaversam.github.io/d3ballR/reference/build_team_map.md)).
Kickoff rows get their possession later, from
[`assign_kickoffs()`](https://sclaversam.github.io/d3ballR/reference/assign_kickoffs.md);
forward-fill only covers the rows in between drive rows.

## Usage

``` r
derive_possession(classified, team_map)
```

## Arguments

- classified:

  A classified tibble, full row set.

- team_map:

  Output of
  [`build_team_map()`](https://sclaversam.github.io/d3ballR/reference/build_team_map.md).

## Value

`classified` with an added `possession` column (character, forward
filled, canonical names).
