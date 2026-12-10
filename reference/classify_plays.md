# Classify each play-by-play row into a type

Positive-identification design (see CLAUDE.md "Classifier design"): a
row is a `play` only if its `situation` is a real down-and-distance AND
its `play` text contains a snap verb. Everything else is swept into a
specific non-play type by its own signature. Six of those types are
down-and-distance rows with no snap verb, confirmed against game footage
as legitimate non-plays (none should ever count as a play):

- `coin_toss` — "TEAM wins toss and defers; ..." / "TEAM will receive;
  ..."

- `spot_correction` — "TEAM ball on X19."

- `bare_clock` — "clock 02:00." with no other content

- `down_distance_echo` — a bare "2nd and 25." (no "at" clause) that
  repeats the down/distance set by the row above after penalty
  enforcement; kept distinct from the other five because it may need
  special handling later (it's driven off the same enforcement as the
  row before it, so it must never be double-counted as its own down)

- `replay_review` — "previous play upheld by review"

- `substitution` — "TEAM_PLAYER in at QB", "D. Brown Jr at QB for
  Albright."

- `annotation` — a note that isn't a play of its own: "Spiked" (after
  the incomplete pass that was the spike; the down doesn't advance
  again), "2:00 minute warning" / "2-Minute Timeout" / "2:00 Officials
  Timeout", "recovered by NAME" (a fragment repeating the kickoff's
  recovery)

## Usage

``` r
classify_plays(plays)
```

## Arguments

- plays:

  A tibble with `situation` and `play` columns (a game's `plays`, from
  [`ncaa_play_table()`](https://sclaversam.github.io/d3ballR/reference/ncaa_play_table.md)).

## Value

`plays` with an added `row_type` column (character).

## Details

Two more non-play types, with no down-and-distance requirement:

- `penalty_note` — a declined or offsetting penalty on its own row with
  no situation (seen between a touchdown and its try). It changes
  nothing, so it's dropped. An accepted one ("... NO PLAY", a dead-ball
  foul before the next kickoff) is a `penalty_no_play` with no down.

- `blank` — a row whose text is just "." (after a coin toss, or at the
  half)

- `score_banner` — a running-score line with a poll ranking in front
  ("#7/8 Bethel (MN) 14, Augsburg 0"); not read as a score

Scorer's notes, matched only on rows no other rule claimed
(`note_patterns`): `injury` ("NAME injured on the play"),
`two_minute_timeout` ("Two-Minute Timeout", "2:00 warning"),
`clock_note` ("17 sec on clock"), `captains` ("MAR Capt: 10 ..."),
`disqualification`, `qb_hurry` ("QB hurry by NAME."), `game_delay`
("Weather Delay", "Game suspended"), `jersey_change` ("5 now wearing
1"). What's left in `other` after these (2025: 12 rows) are free-form
comments on the play next to them ("sweep right", "ABORTED SNAP").

`other` is the unknown bucket and should come back empty; anything
landing there means a new row shape has appeared and the classifier
needs a new rule, not that the row should be silently dropped.

Ordering matters, per CLAUDE.md:

- `coin_toss` is checked first: some formats write "wins toss and will
  kickoff", which the kickoff rule would otherwise take.

- `play` is checked first, so a nullified snap (has a verb, also has a
  `PENALTY ... NO PLAY` clause) is still counted as `play`.

- `kickoff` comes next, before `penalty_no_play`, so a kickoff with a
  return penalty (and a stale situation) is still a kickoff.

- `penalty_no_play` is checked right after, so only dead-down penalties
  with no snap verb land there.

- `quarter` (which also matches the combined "Start of Nth quarter,
  clock M:SS, TEAM ball on X." rows) is checked before the six
  down-and-distance non-play types below, so those combined rows are
  typed `quarter`, not `spot_correction`.

- `drive_start` is checked before `drive_header`, so "TEAM drive start
  at MM:SS." doesn't fall through to the header rule.
