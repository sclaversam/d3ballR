# Where ncaa.com's data is requested from

By default d3ballR asks ncaa.com's own data server
(`https://sdataprod.ncaa.com/`) directly, the same requests ncaa.com's
game pages make (see
[`ncaa_direct_request()`](https://sclaversam.github.io/d3ballR/reference/ncaa_direct_request.md)).
Nothing else needs to be running. To go through an ncaa-api server
instead (github.com/henrygd/ncaa-api, e.g. run locally in Docker), set
`options(d3ballR.ncaa_api = "http://127.0.0.1:3000")`; both give the
same cached files.

## Usage

``` r
ncaa_api_base()
```

## Value

The ncaa-api server's address (no trailing slash), or NULL for direct
requests.
