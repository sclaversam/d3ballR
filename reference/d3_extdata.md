# Path to a lookup table that ships with the package

The tables the code needs at run time (season dates, ncaa.com team and
conference names) are in `inst/extdata/`, which is installed with the
package (`data-raw/` is not).

## Usage

``` r
d3_extdata(name)
```

## Arguments

- name:

  File name, e.g. "team_names.csv".

## Value

A file path; an error if the file isn't there.
