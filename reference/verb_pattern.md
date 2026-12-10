# Snap verb pattern

A play is only a `play` if its description contains one of these verbs.
Per CLAUDE.md: rush, pass, sacked, punt, field goal, kneel. `pass`
requires one of complete/incomplete/intercepted/attempt right after it –
a bare `\\bpass\\b` also matches the word "Pass" inside a penalty name
(e.g. "PENALTY CMU Pass Interference ... NO PLAY."), which wrongly typed
three dead-ball penalty rows as `play` instead of `penalty_no_play`. Up
to two direction words may come between: most hosts write "pass complete
short right", some "pass short right complete" (6461766).

## Usage

``` r
verb_pattern
```

## Format

An object of class `character` of length 1.
