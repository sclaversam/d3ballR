# Does an ncaa.com play-by-play carry a running score?

Some host schools' files leave `homeScore` / `visitorScore` at 0 or null
on every line; those games need the scoring summary to tell which extra
points were good (see
[`ncaa_play_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_play_table.md)).

## Usage

``` r
ncaa_has_running_score(j)
```

## Arguments

- j:

  Parsed play-by-play JSON.

## Value

TRUE or FALSE.
