# Send one GET request to ncaa.com

Sets the User-Agent ("d3ballR (CMU student research)") and a 60 s
timeout, and returns any HTTP status rather than failing on it. A
network failure is an error whose message contains "unreachable"
([`prefetch_ncaa_games()`](https://sclaversam.github.io/d3ballR/reference/prefetch_ncaa_games.md)
stops on it).

## Usage

``` r
ncaa_get(req, where)
```

## Arguments

- req:

  An `httr2` request.

- where:

  What is being fetched, for the error message.

## Value

The `httr2` response.
