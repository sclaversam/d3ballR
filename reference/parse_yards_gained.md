# Loosely parse yards gained from a play description

Play yards only, penalty enforcement excluded (conventions 1, 4, 5 in
`docs/schema.md` (Key conventions)). Only the text BEFORE the "PENALTY"
clause is read, so enforcement yardage ("N yard(s) from X to Y" / "N
yards to the X") can never land here. NA on every no-play row
(convention 3): the wiped-out attempt's "for 54 yards" is not credited.
Handles the wording variants seen across the 11-game 2025 sweep: "for N
yards gain", "for N yards loss", "for loss of N yard(s)" (sacks, kneels,
and an alternate rush phrasing), "for no gain", and a bare "for N yards"
(assumed positive when no gain/loss qualifier is present). Only computed
for snaps (a `play_type` in
[play_type_categories](https://sclaversam.github.io/d3ballR/reference/play_type_categories.md)),
and only for the play types where "yards gained" is unambiguous (rush,
pass_complete, sack, kneel; incomplete passes are always 0). Left NA for
kickoff/extra_point/two_point/ penalty_no_play (no snap, or not a
rush/pass yardage stat), and for pass_intercepted/punt\*/field_goal\*
play types, where what "yards_gained" should even mean isn't settled yet
– proper yardage validation is a later step, this is deliberately loose.

## Usage

``` r
parse_yards_gained(play_text, play_type, no_play)
```

## Arguments

- play_text:

  Character vector, the raw `play` description.

- play_type:

  Character vector, from
  [`parse_play_type()`](https://sclaversam.github.io/d3ballR/reference/parse_play_type.md)
  (already backfilled to `row_type` for non-scrimmage kept rows).

- no_play:

  Logical vector, `penalty_no_play` from
  [`parse_penalties()`](https://sclaversam.github.io/d3ballR/reference/parse_penalties.md).

## Value

Integer vector, `NA` where not confidently parsed.
