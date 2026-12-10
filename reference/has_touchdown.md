# Does a play line score a touchdown?

"TOUCHDOWN" in upper case (the lower-case word appears in "Penalty after
touchdown before PAT" marker rows), not "TOUCHDOWN nullified", and not
only inside a replay-review note: a touchdown overturned on review
("pass incomplete ... PLAY OVERTURNED. (Original Play: ... TOUCHDOWN)")
is not one (see
[`strip_review_note()`](https://sclaversam.github.io/d3ballR/reference/strip_review_note.md)).

## Usage

``` r
has_touchdown(x)
```

## Arguments

- x:

  Character vector of play text.

## Value

Logical vector.
