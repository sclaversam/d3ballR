# Every clock reading the source states, as positioned anchors

Readings come from "clock M:SS" anywhere in a row (timeouts, quarter
starts, bare clock rows, spot corrections, end-of-half rows, and kept
plays: scores, field goals, some kickoffs), "drive start at M:SS", and
drive headers "TEAM at M:SS". A reading on a kept play row is the clock
when that play ENDED, so it is placed just after the row
(`pos = row + 0.5`); every other reading is a moment between plays
(`pos = row`).

## Usage

``` r
stated_clock_anchors(full)
```

## Arguments

- full:

  Classified rows with `row`, `row_type`, `play`, `quarter`.

## Value

Data frame: `row`, `pos`, `quarter`, `secs`, `kind` ("end" for a kept
play's own reading, "printed" for a per-play printed clock, else the
source row_type).

## Details

Some stat crews also print a clock at the start of each play's text
("(11:25) Shotgun ..."). Checked against the other readings, it always
falls between the play's snap and its end (often equal to the snap,
sometimes a few seconds later), so it is placed between them
(`pos = row + 0.25`, kind "printed") and used as a bound: a minimum for
that snap and a maximum for every later one. When most of a game's
printed clocks are "(00:00)" (some files print it on nearly every play),
every 00:00 reading in that game's text is dropped as meaningless.
