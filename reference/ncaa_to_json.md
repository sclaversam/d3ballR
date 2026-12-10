# Turn a parsed JSON list back into JSON text

For a list read with `simplifyVector = FALSE`; the round trip is exact:
scalars stay scalars, NULLs stay null, numbers keep their digits. Used
to cache ncaa.com's answers as the text ncaa-api would have returned.

## Usage

``` r
ncaa_to_json(x)
```

## Arguments

- x:

  A list.

## Value

A JSON string.
