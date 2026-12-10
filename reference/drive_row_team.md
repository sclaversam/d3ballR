# The team named on a drive header or drive-start row

Drive headers read "TEAM at MM:SS" (some stat crews drop the clock:
"Virginia-Lynchburg at"); drive-start rows read "TEAM drive start at
MM:SS.", sometimes after a clock ("clock 09:08, LaGrange College drive
start at 09:08."). Callers apply this to drive_header / drive_start
rows.

## Usage

``` r
drive_row_team(play)
```

## Arguments

- play:

  Play text.

## Value

Character vector of team spellings (NA when neither shape matches).
