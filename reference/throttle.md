# Wait so network requests are at least `d3ballR.delay` seconds apart

Package-wide: the time of the last request is kept between calls, so
requests from different functions are spaced too. Default 3 seconds;
[`build_season()`](https://sclaversam.github.io/d3ballR/reference/build_season.md)
sets 6.

## Usage

``` r
throttle()
```
