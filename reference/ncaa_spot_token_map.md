# Pair driveText's yardline tokens with the play text's spelling

Some ncaa.com files (tournament games) name the field sides in
`driveText` with one code ("1 and 10 at CHA36", "WRF41", " U35") and in
the play text with another ("to the CHAP36", "UWRF41", "UWP35"). The two
are paired by a vote, as
[`infer_text_team()`](https://sclaversam.github.io/d3ballR/reference/infer_text_team.md)
pairs play-text and situation codes: when a line's last spot is "CHAP36"
and the next line's driveText reads "at CHA36", the same yard number
(not 50) pairs CHA with CHAP. Of the two pairings of driveText's two
tokens with the play text's two most frequent ones, the one with at
least 3 votes and at least 3 times the other's wins, and driveText's
tokens are renamed to the play text's (the spelling the rest of the
pipeline reads). When the two already agree, or the vote isn't clear,
nothing is renamed.

## Usage

``` r
ncaa_spot_token_map(spots, dt)
```

## Arguments

- spots:

  `str_match_all(txt, ncaa_spot_pattern)`, one per line.

- dt:

  Output of
  [`parse_ncaa_drive_text()`](https://sclaversam.github.io/d3ballR/reference/parse_ncaa_drive_text.md)
  for the same lines.

## Value

Named character vector: names are driveText tokens, values the play-text
token to use instead (empty when nothing is renamed).
