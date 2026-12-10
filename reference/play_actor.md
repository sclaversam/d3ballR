# The player a play description starts with (its "actor")

The rusher, passer, sacked QB, punter, or kicker: the name right before
the play's verb, after an optional printed clock ("(04:23) ") and
formation ("No Huddle-Shotgun", "Shotgun", ...). Works for both
"Booker,Jayden" and "Andrew Deutsch" styles. "Kneel down by NAME" gives
NAME. "TEAM" (a team play) gives NA.

## Usage

``` r
play_actor(text)
```

## Arguments

- text:

  Play descriptions.

## Value

Character vector (NA when no name is found).
