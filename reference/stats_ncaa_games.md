# Games to build from saved stats.ncaa.org pages

Sam's rule (2026-11-17): stats.ncaa.org is used only for games ncaa.com
can't give: no play-by-play, or a file that can't be built. Those are
the rows of `{dir}/{season}_stats_ncaa_candidates.csv` with
`pull_from_stats_ncaa` TRUE. A game is built from stats.ncaa.org when it
is such a row and a saved page for it is in `pages_dir`
([`stats_ncaa_files()`](https://sclaversam.github.io/d3ballR/reference/stats_ncaa_files.md)).
Every other saved page is ignored.

## Usage

``` r
stats_ncaa_games(
  season,
  games,
  dir = d3_dir("data-raw", "ncaa"),
  pages_dir = d3_dir("data-raw", "stats_ncaa")
)
```

## Arguments

- season:

  Season year.

- games:

  The game list
  ([`ncaa_season_games()`](https://sclaversam.github.io/d3ballR/reference/ncaa_season_games.md)).

- dir:

  Folder of the candidate list.

- pages_dir:

  Folder of saved pages.

## Value

Named character vector: our game ids -\> saved page paths.
