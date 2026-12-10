# The down, distance and spot after the last snap (for an added play)

The next down at the spot where the last snap ended (its last "to the
XX21" spot, else its own spot), with the distance shortened by the gain;
"Goal" stays "Goal". Used for a field goal ncaa.com left out, which
otherwise has no situation.

## Usage

``` r
ncaa_next_situation(situation, txt, prev)
```

## Arguments

- situation:

  Rebuilt situations ("3rd and 6 at UWW21").

- txt:

  Line texts.

- prev:

  Indices of earlier snaps.

## Value

A situation string, or "" when there is no earlier snap.
