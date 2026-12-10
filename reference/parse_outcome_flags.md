# Populate the outcome-flag columns

Sets `rush`, `pass_attempt`, `completion`, `sack`, `int`, `fumble_vec`,
`turnover`, `downs_turnover`, `touchdown`, `safety`. All are FALSE on
rows with `penalty_no_play` TRUE (see
[`is_no_play()`](https://sclaversam.github.io/d3ballR/reference/is_no_play.md)),
regardless of what the text says.

## Usage

``` r
parse_outcome_flags(df, text_team)
```

## Arguments

- df:

  Kept rows with `play_text`, `play_type`, `pos_team`, `def_pos_team`,
  `down`, `distance`, `yards_gained`, `penalty_no_play`,
  `kicker_recovered`.

- text_team:

  Output of
  [`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md).

## Value

`df` with the ten flag columns set (logical, never NA).

## Details

- `rush`: play_type `rush` or `kneel`. A sack is NOT a rush here (it has
  its own flag), even though NCAA stats charge sacks to rushing.

- `pass_attempt`: `pass_complete`, `pass_incomplete`,
  `pass_intercepted`.

- `completion`, `int`, `sack`: the matching play_type.

- Two-point tries (`two_point`) get no rush/pass flag; they aren't
  scrimmage plays in cfbfastR's counting.

- `fumble_vec`: text mentions "fumble"/"fumbled"/"muff", on any row.

- `turnover`: an interception, a lost fumble, or a turnover on downs. A
  fumble is lost when the LAST "recovered by TEAM" after the fumble is
  not the fumbling team. The fumbling team is the offense (`pos_team`)
  on a rush/pass/sack/kneel and on kickoffs (where `pos_team` is the
  receiving team), and the returning side (`def_pos_team`) on punts,
  blocked kicks, and interception returns. A kickoff the kicking team
  recovers (onside or a return fumble; `kicker_recovered`) is always a
  turnover. Exception: on a blocked kick
  (`field_goal_blocked`/`punt_blocked`) where the kicking team gets the
  ball back on the fumble, possession ends where it started, so it is
  NOT a turnover (McDaniel 2025 play 147).

- `downs_turnover`: the text says "TURNOVER ON DOWNS", OR it's a
  4th-down rush/pass/sack/kneel that fell short of the line to gain (by
  the loose `yards_gained`), wasn't a touchdown, interception, or lost
  fumble, had no penalty, and the next row with a down belongs to the
  other team. Some StatCrew formats never print the phrase, so the rule
  is needed. A fumble printed after the play's "TOUCHDOWN" on a
  scrimmage play is never lost: the ball was dead at the score.

- `touchdown`: text says "TOUCHDOWN" (upper case), wasn't nullified, and
  isn't only in a replay-review note
  ([`has_touchdown()`](https://sclaversam.github.io/d3ballR/reference/has_touchdown.md)).

- `safety`: text says "safety". None in the 2025 CMU games.
