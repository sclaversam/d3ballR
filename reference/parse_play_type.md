# Categorize each `play` row by its play type

Ordered `case_when` on the `play` description text, same signatures used
to build that inventory. Ordering matters where one pattern is a
superset of another:

- `field_goal_blocked` before `field_goal_missed`/`field_goal_good`,
  since a blocked attempt is sometimes also worded "NO GOOD blocked by
  ...".

- `field_goal_missed` before `field_goal_good`, since "good" alone
  doesn't appear in a missed attempt but the reverse ordering would be
  fragile if wording changes.

- `punt_blocked` before `punt_with_return`/`punt_no_return`, and
  `punt_with_return` before `punt_no_return`, since a blocked or
  returned punt still contains the bare word "punt".

- `pass_intercepted` before `pass_complete`/`pass_incomplete`, since an
  intercepted pass never says "complete" or "incomplete" in this data
  but keeping the more specific pattern first is the safer default.

- `rush` last among the snap verbs, since it has no sub-categories to
  collide with.

## Usage

``` r
parse_play_type(classified)
```

## Arguments

- classified:

  A tibble with `play` and `row_type` columns, as returned by
  [`classify_plays()`](https://sclaversam.github.io/d3ballR/reference/classify_plays.md).

## Value

`classified` with an added `play_type` column (character, `NA` for
non-`play` rows).

## Details

Only rows with `row_type == "play"` are categorized; every other
row_type gets `NA_character_` in `play_type` (this function does not
parse down, yards, or yardline – that's a later step).
