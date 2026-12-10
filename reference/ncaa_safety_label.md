# Label appended to a "SAFETY ... NO PLAY" line that was a safety

A foul by the offense in its own end zone is a safety; the stat crew
marks the play "NO PLAY" because the play itself doesn't count. The
parser scores a row carrying this label as a safety even though it is a
no-play (see
[`score_points()`](https://sclaversam.github.io/d3ballR/reference/score_points.md)).

## Usage

``` r
ncaa_safety_label
```

## Format

An object of class `character` of length 1.
