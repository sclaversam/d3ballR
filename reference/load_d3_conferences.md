# List the conferences

One row per Division III conference per season, with its number of
teams: the names and codes `conference =` takes in
[`load_d3_pbp()`](https://sclaversam.github.io/d3ballR/reference/load_d3_pbp.md),
[`load_d3_games()`](https://sclaversam.github.io/d3ballR/reference/load_d3_games.md),
[`load_d3_teams()`](https://sclaversam.github.io/d3ballR/reference/load_d3_teams.md)
and
[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md).
Teams with no D3 conference (independents, non-D3 opponents) aren't
counted.

## Usage

``` r
load_d3_conferences(seasons = latest_season())
```

## Arguments

- seasons:

  Season years. Default: the latest released season.

## Value

A tibble: `season`, `conference`, `conference_code`, `n_teams`.

## Examples

``` r
load_d3_conferences()
#> # A tibble: 29 × 4
#>    season conference                                   conference_code n_teams
#>     <int> <chr>                                        <chr>             <int>
#>  1   2025 American Rivers Conference                   ARC                   8
#>  2   2025 American Southwest Conference                ASC                   5
#>  3   2025 Centennial Conference                        CC                    8
#>  4   2025 College Conference of Illinois and Wisconsin CCIW                  9
#>  5   2025 Conference of New England                    CNE                   8
#>  6   2025 Empire 8                                     E8                    8
#>  7   2025 Heartland Collegiate Athletic Conference     HCAC                  7
#>  8   2025 Landmark Conference                          LAND                  7
#>  9   2025 Liberty League                               LL                    8
#> 10   2025 MASCAC                                       MASCAC                9
#> # ℹ 19 more rows
```
