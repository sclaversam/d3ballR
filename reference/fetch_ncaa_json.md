# Fetch an ncaa.com path as parsed JSON (cached, throttled)

Paths are named the way ncaa-api names them (they are also the cache
file names): `/scoreboard/football/d3/{year}/{week}/all-conf`,
`/game/{contest}/play-by-play`, `/game/{contest}/scoring-summary`. By
default each is requested from ncaa.com directly
([`ncaa_direct_request()`](https://sclaversam.github.io/d3ballR/reference/ncaa_direct_request.md));
with `options(d3ballR.ncaa_api = ...)` from an ncaa-api server
([`ncaa_api_base()`](https://sclaversam.github.io/d3ballR/reference/ncaa_api_base.md)).
Both store the same JSON.

## Usage

``` r
fetch_ncaa_json(path, refresh = FALSE)
```

## Arguments

- path:

  Path, starting with "/".

- refresh:

  Re-fetch even if cached.

## Value

The parsed JSON (a list, from
[`jsonlite::fromJSON()`](https://rdrr.io/pkg/jsonlite/man/fromJSON.html)
with `simplifyVector = FALSE`).

## Details

Every response is cached on disk (`getOption("d3ballR.ncaa_cache_dir")`,
default `data-raw/cache/ncaa/` under
[`d3_root()`](https://sclaversam.github.io/d3ballR/reference/d3_root.md),
gitignored in the repository) and never requested twice; requests are at
least `d3ballR.delay` seconds apart and count against
`d3ballR.max_requests`; with `options(d3ballR.offline = TRUE)` nothing
is requested. A failed request (no play-by-play for the game yet: HTTP
502, as ncaa-api reports it) is an error starting "Not fetched:" and is
not cached.
