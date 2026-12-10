# Keep the largest set of clock readings consistent with a running clock

Within a quarter the clock only runs down, so the readings in game order
should never go up. Some printed readings are wrong (game 1 play 135, a
nullified TD printed "clock 00:00" mid-4th; the Berry game prints "clock
15:00" twice right before "End of half, clock 00:00"). Per quarter, this
keeps the non-increasing subsequence of readings with the most weight
(15:00 / 00:00 pinned at the quarter's start / end; an official reading
counts 5, a per-play printed clock 1) and discards the rest. It removes
as little as possible, which a neighbor-only check can't do when two bad
readings sit next to each other, and prefers dropping a printed clock
over an official reading.

## Usage

``` r
clean_clock_anchors(anchors)
```

## Arguments

- anchors:

  Output of
  [`stated_clock_anchors()`](https://sclaversam.github.io/d3ballR/reference/stated_clock_anchors.md).

## Value

`anchors` with a logical `keep` column.
