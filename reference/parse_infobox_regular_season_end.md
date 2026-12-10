# Read the regular-season end date off a Wikipedia season infobox

The "YYYY NCAA Division III football season" infobox has a line like
`| regular_season = {{nowrap|September 1 – November 16, 2024}}`. The end
date is the last "Month Day (, Year)" in that value; a missing year
means the season year.

## Usage

``` r
parse_infobox_regular_season_end(wikitext, season)
```

## Arguments

- wikitext:

  Page wikitext.

- season:

  Season year.

## Value

Date, or NA if the field isn't there.
