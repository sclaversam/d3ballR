# Start a run: reset the request counter and the list of ncaa.com paths that returned an HTTP error

[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md)
calls this at the start of each run, so its `max_requests` cap counts
this run's requests only, and a path that failed in an earlier run is
asked again.

## Usage

``` r
reset_fetch_state()
```
