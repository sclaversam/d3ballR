# Return yards from a kick or interception description

Reads the first return in the text: "return 21 yards", "return 1 yard",
"return for loss of 7 yards", "return for no gain". A second return
later in the same text (after a fumble) is ignored.

## Usage

``` r
parse_return_yards(text)
```

## Arguments

- text:

  Character vector, play text with the penalty clause removed.

## Value

Integer vector; NA where the text has no return.
