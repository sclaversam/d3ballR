# Drop a replay-review note from the end of a play line

StatCrew appends the review of a play after the play itself: "MSU is
challenging the ruling on the field - \\Fumble\\. PLAY STANDS." or "play
is under automatic review - \\Targeting\\. PLAY STANDS.", sometimes
followed by "(Original Play: ...)" when the ruling was overturned. The
play before the note is the final ruling. The note quotes the ruling
under review ("Fumble", "Interception"), which must not be read as part
of the play.

## Usage

``` r
strip_review_note(x)
```

## Arguments

- x:

  Character vector of play text.

## Value

`x` with everything from the review note on removed (unchanged when
there is no note).
