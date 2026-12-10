# Number drives and the plays within them

A drive is one team's continuous possession (cfbfastR convention):

- a kickoff opens a new drive for the RECEIVING team and is its
  `drive_play_number` 1 (a re-kick, i.e. a kickoff right after another
  kickoff, stays on the same drive);

- otherwise a new drive opens whenever `pos_team` changes;

- each overtime period starts a new drive;

- try-phase rows (PAT, two-point try, and penalties between a score and
  the next kickoff) stay on the drive of the scoring play, even after a
  defensive touchdown where the try is by the other team.

## Usage

``` r
assign_drives(kept)
```

## Arguments

- kept:

  Kept rows with `play_type`, `pos_team`, `half`, `period`, `try_phase`.

## Value

`kept` with integer `drive_number` and `drive_play_number`.

## Details

StatCrew drive-footer boundaries are not used: StatCrew sometimes splits
one possession into two "drives" (a re-kick after a punt penalty, a
penalty on a field goal), and those are merged here because the same
team keeps the ball. The opening kickoff is drive 1; no NAs.
