# The folder d3ballR keeps its working files in

Everything
[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md)
reads or writes by default (the ncaa.com response cache in
`data-raw/cache/ncaa/`, the game lists and conference tables in
`data-raw/ncaa/`, saved stats.ncaa.org pages in `data-raw/stats_ncaa/`)
lives under one root:

1.  `options(d3ballR.dir = path)`, if set;

2.  else the working directory, when it is the d3ballR source folder (a
    `DESCRIPTION` with `Package: d3ballR`), so the repo's `data-raw/` is
    used as before;

3.  else `tools::R_user_dir("d3ballR", "cache")`, R's per-user cache
    folder, for an installed copy of the package.

## Usage

``` r
d3_root()
```

## Value

A folder path.
