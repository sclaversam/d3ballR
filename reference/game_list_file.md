# Where a season's game list or conference table is

A copy built by
[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md)
(`data-raw/ncaa/` under
[`d3_root()`](https://sclaversam.github.io/d3ballR/reference/d3_root.md))
if there is one, since it is the newest; else the copy shipped in
`inst/extdata/games/`.

## Usage

``` r
game_list_file(season, what)
```

## Arguments

- season:

  Season year.

- what:

  "games" or "conferences".
