# Populate the penalty columns

Sets `penalty_flag`, `penalty_yards_signed`, `penalized_team`,
`penalty_no_play`, `penalty_declined`, `penalty_play_text` per
conventions 1-5 in `docs/schema.md` (Key conventions).

## Usage

``` r
parse_penalties(df, text_team)
```

## Arguments

- df:

  Kept rows with `play_text`, `pos_team`, `def_pos_team`.

- text_team:

  Output of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md).

## Value

`df` with the six penalty columns set.

## Details

- `penalty_flag`: text mentions a penalty (any case).

- `penalty_play_text`: the raw clause from the first upper-case
  "PENALTY" onward (so "TOUCHDOWN nullified by penalty" isn't mistaken
  for the clause start). NA if none.

- `penalized_team`: team name of the accepted infraction(s); for an
  offsetting or two-team row, both names joined by "; ". If every
  infraction was declined, the declined team.

- `penalty_yards_signed`: sum of the accepted infractions' yards, each
  positive if the defense (`def_pos_team`) was flagged and negative if
  the offense (`pos_team`) was. Offsetting -\> 0. All declined -\> NA.
  When both teams' fouls stand and the clause prints the ball's move
  ("CUA Holding F&M UNS 25 yards from CUA31 to CUA36", where 25 is the
  two added up), it is that move from the spots, from `pos_team`'s side
  (+5 here); see
  [`penalty_spots()`](https://sclaversam.github.io/d3ballR/reference/penalty_spots.md).
  On a kickoff `pos_team` is the receiving team, so a positive value
  means the kicking team was flagged.

- `penalty_declined`: TRUE when there are infractions and every one was
  declined. A row with one declined and one accepted infraction is
  FALSE, and the accepted one supplies the yards.

- `penalty_no_play`: see
  [`is_no_play()`](https://sclaversam.github.io/d3ballR/reference/is_no_play.md).
