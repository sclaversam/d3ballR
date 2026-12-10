# Infer which yardline token is each team's own side of the field

The situation column writes yardlines with a short team token ("UC 25",
"CMU35"), but possession is a team *name* ("UChicago"), and the page
never states which token belongs to which name. So infer it from the
data: on consecutive snaps by the same offense on the same token, the
yard number goes UP when that token is the offense's own side (moving
away from its own goal) and DOWN when it's the opponent's side. Gains
far outnumber losses, so a vote over the whole game is decisive.

## Usage

``` r
infer_own_side(df)
```

## Arguments

- df:

  Kept rows with `pos_team`, `yard_side`, `yard_num`.

## Value

Named character vector: names are the two `pos_team` values, values are
that team's own-side token.

## Details

Plays that settle it come first: after a touchback, the next snap is the
receiving team's 1st down at its own 25 (kickoff) or 20 (punt); a false
start (always on the offense) moves the ball back, so the yard number
goes down on the offense's own side and up on the other. When a game has
such plays and they agree (at least 3 to 1) they decide, and must not
contradict a decisive vote. Otherwise (none, or they split) the vote
decides, with plays whose text says the offense lost ground (sacks,
losses, kneel-downs, penalties) left out of it. A touchback line that
also has a penalty doesn't count.

Scores the two possible pairings (team 1 owns token 1, or team 1 owns
token 2). Stops if the game doesn't have exactly two teams and two
tokens, if the deciding evidence is too close to trust (vote under 2 to
1), or if the two kinds of evidence disagree.
