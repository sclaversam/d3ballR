# Play-type categories recognized within `row_type == "play"`

From a hand-checked play-type inventory, built by categorizing every
play row across all 11 CMU 2025 games by hand-checked signature. Twelve
categories, zero UNPLACED once `verb_pattern` (see `R/classify.R`) was
tightened to stop matching "Pass" inside penalty names.

## Usage

``` r
play_type_categories
```

## Format

An object of class `character` of length 13.
