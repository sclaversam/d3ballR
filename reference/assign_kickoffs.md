# Decide the kicking and receiving team of every kickoff

cfbfastR convention: on a kickoff `pos_team` is the RECEIVING team. Per
kickoff, in order:

1.  **override** – the text shows the kicking team recovered (onside
    kick, or a return fumble/muff recovered by the kicker). The
    receiving team is the other team, and the play is a turnover. An
    onside kick printed with no recovery counts too when it landed on
    the kicking team's own side and the kicking team has the next drive
    (6461407).

2.  **header** – otherwise, the team named on the next drive
    header/start row after the kickoff (before the next kickoff, same
    half).

3.  **fallback** – no drive row follows (e.g. a kickoff-return TD): the
    pre-kick context decides who kicked.

## Usage

``` r
assign_kickoffs(full, teams, team_map, own_side, text_team, scores)
```

## Arguments

- full:

  Classified rows with `quarter`, `possession` (canonical), `play_type`
  (kickoff rows), `row_type`.

- teams:

  The two canonical team names.

- team_map, own_side, text_team:

  See
  [`resolve_team()`](https://sclaversam.github.io/d3ballR/reference/resolve_team.md).

- scores:

  Output of
  [`parse_score_rows()`](https://sclaversam.github.io/d3ballR/reference/parse_score_rows.md).

## Value

A data frame, one row per kickoff: `row`, `half`, `kicking_team`,
`receiving_team`, `rule`, `header_team`, `context_kicker`,
`context_source`, `recovered_by`, `kicker_recovered`, `disagreement`.

## Details

Pre-kick context (`context_kicker`): a re-kick (previous kept row in the
half is a kickoff) uses the same kicker; after a score the scorer kicks
(after a safety, the team that conceded); at the start of a half the
coin-toss row's "X will receive" names the receiver; in the second half
with no coin-toss row, the first half's receiving team kicks. It is also
what identifies "the kicking team" for the override, and is compared
against the header in the validation report.
