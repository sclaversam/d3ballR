# Map play-text team tokens to team names

The play description names field sides with its own tokens ("to the
UCHI45", "recovered by DCFB", "to the Wolves05"), which often differ
from the situation column's tokens ("UC 25", "DCC32", "ALV05"). The two
play-text tokens are the two most frequent yardline tokens in the text.

## Usage

``` r
infer_text_team(df, own_side)
```

## Arguments

- df:

  Kept rows with `play_text`, `situation`.

- own_side:

  Output of
  [`infer_own_side()`](https://sclaversam.github.io/d3ballR/reference/infer_own_side.md)
  (team name -\> own token).

## Value

Named character vector: names are play-text tokens, values are
`pos_team` names. Stops if the mapping isn't clear-cut.

## Details

The mapping is decided by a vote: when a play ends "to the WU34" and the
next row's situation reads "at WAY34", the same yard number pairs WU
with WAY. Tokens name field sides, not offenses, so this holds across
changes of possession too. Of the two possible pairings, the one with
more votes wins (it must have at least twice as many). With no votes at
all, a token spelled the same as a situation token maps straight across
and the other takes the leftover (UCHI -\> UC). The situation token is
then mapped to a team name with
[`infer_own_side()`](https://sclaversam.github.io/d3ballR/reference/infer_own_side.md)'s
output.
