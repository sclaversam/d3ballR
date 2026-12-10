# Next snap that can start a new series for this row

The next scrimmage snap in the same half
([`next_snap_index()`](https://sclaversam.github.io/d3ballR/reference/next_snap_index.md)),
except that overtime periods don't connect to anything else: the last
regulation play doesn't lead into overtime, and one OT period doesn't
lead into the next. Each OT period is its own unit.

## Usage

``` r
series_next_snap(kept, nxt)
```

## Arguments

- kept:

  Kept rows with `period`.

- nxt:

  Output of
  [`next_snap_index()`](https://sclaversam.github.io/d3ballR/reference/next_snap_index.md).

## Value

Integer vector (NA when no connected snap follows).
