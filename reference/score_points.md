# Points scored on each play, from `pos_team`'s view

TD +6 for the offense, -6 when the defense scores (interception or
fumble return, punt / blocked-kick return, or a kickoff the kicking team
recovers and scores on); a punt or kick the kicking team recovers (a
muff) and scores on is +6; FG +3; extra point +1; two-point try +2;
safety conceded -2; a try the defense returns ("defensive PAT
Successful") -2. Zero otherwise, and zero on every `penalty_no_play`
row. On a kickoff `pos_team` is the receiving team, so a kickoff-return
TD is +6.

## Usage

``` r
score_points(kept)
```

## Arguments

- kept:

  Kept rows with `play_type`, `play_text`, `touchdown`, `turnover`,
  `safety`, `kicker_recovered`, `penalty_no_play`, `recovering_team`
  (from
  [`parse_outcome_flags()`](https://sclaversam.github.io/d3ballR/reference/parse_outcome_flags.md)).

## Value

Integer vector.
