# Period number from an ncaa.com period title

"1st Quarter" .. "4th Quarter" give 1-4, "OT" 5, "2OT" 6, and so on.

## Usage

``` r
ncaa_period_number(title, fallback)
```

## Arguments

- title:

  Period title.

- fallback:

  Number to use when the title can't be read.
