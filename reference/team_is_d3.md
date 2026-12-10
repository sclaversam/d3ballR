# Which teams are Division III

A team in a D3 conference, or tagged "diii-independent" by ncaa.com, is
D3; a team ncaa.com tags with any other conference (a D-I or D-II one)
is not. A team with no tag is looked up in
`inst/extdata/team_divisions.csv`, which records each one checked by
hand with its affiliation and source; one not listed there is NA.

## Usage

``` r
team_is_d3(season, team, conference, tag)
```

## Arguments

- season, team, conference, tag:

  Equal-length vectors from the conference table (`tag` is ncaa.com's
  conference tag).

## Value

Logical vector: TRUE for D3, FALSE for not, NA when unknown.
