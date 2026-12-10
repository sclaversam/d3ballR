# Saved stats.ncaa.org pages in a folder, by the game they belong to

Sam saves pages under stats.ncaa.org's own contest id (`6489674.html`)
or ours; either is fine. Each page is matched to a game in the game list
by date (at most a day apart) and teams (the page's names, either
order).

## Usage

``` r
stats_ncaa_files(games, dir = d3_dir("data-raw", "stats_ncaa"))
```

## Arguments

- games:

  The game list
  ([`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).

- dir:

  Folder of saved pages (`.html` / `.htm`).

## Value

Named character vector: names are our game ids, values file paths. Pages
that match no game, or more than one, are reported and left out.
