# Build a map from every team spelling on the page to one canonical name

The source names a team several ways in one game: the header, line
score, score lines and drive headers use one spelling ("Chicago",
"Franklin and Marshall"); drive-start rows use another ("UChicago",
"Franklin & Marshall"). The canonical name is the drive-start spelling,
which is what `pos_team` has always used. A drive header is mapped to
the drive-start name in the row right after it. Any other name (e.g. a
line-score name that never appears on a drive row) is mapped by
elimination: once one of the two line-score names is matched, the other
gets the remaining team.

## Usage

``` r
build_team_map(classified, other_names)
```

## Arguments

- classified:

  Classified rows (full set).

- other_names:

  Further spellings to map (the line-score / header names).

## Value

Named character vector: names are spellings, values canonical.
