# Detect penalties that nullified the snap

`penalty_no_play` is TRUE when the play text says "NO PLAY", or the row
is a dead-ball penalty with no snap at all (its text starts with
"PENALTY"; e.g. a false start in the StatCrew format that doesn't print
"NO PLAY"). Decided from the text alone, never from the classifier's
`row_type` label.

## Usage

``` r
is_no_play(play_text)
```

## Arguments

- play_text:

  Character vector.

## Value

Logical vector.
