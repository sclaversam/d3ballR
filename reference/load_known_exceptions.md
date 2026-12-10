# Games whose score can't reconcile for a reason outside the parser

`data-raw/ncaa/known_exceptions.csv` (`game_id`, `reason`) lists games
whose plays can't add up to the final: a game called early with an
agreed final (2025: CWRU at Rowan, declared a 17-17 tie in the 3rd
quarter at 17-14), or a source that is incomplete or inconsistent. The
build report lists them apart from real failures, and the score test
skips them with the reason. Anything the parser can fix gets a generic
fix instead.

## Usage

``` r
load_known_exceptions(
  file = d3_dir("data-raw", "ncaa", "known_exceptions.csv")
)
```

## Arguments

- file:

  Path to the CSV.

## Value

A data frame with `game_id` and `reason` (no rows if the file is
missing).
