# Fetch (and cache) the ncaa.com play-by-play of games not yet cached

Stops when the request budget is reached or the run is offline. A game
ncaa.com has no play-by-play for (HTTP 500 / 502) is skipped, stays
pending, and is not requested again in the same run (see
[`fetch_ncaa_json()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_json.md)).
Right after a game's play-by-play is in the cache, if it has no running
score (some host schools' files), its scoring summary is fetched too,
within the same budget:
[`fetch_ncaa_game()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_game.md)
needs it to tell which extra points were good. Games cached by earlier
runs that still lack their summary get it here as well.

## Usage

``` r
prefetch_ncaa_games(contests)
```

## Arguments

- contests:

  ncaa.com contest ids.

## Value

Invisibly, the number of play-by-play pages fetched.
