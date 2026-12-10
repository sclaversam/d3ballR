# Request a path from ncaa.com's data server directly

Builds the request ncaa.com's own pages make: a GET to
`https://sdataprod.ncaa.com/` (option `d3ballR.ncaa_data_url`) with a
persisted-query id
([ncaa_query_hashes](https://sclaversam.github.io/d3ballR/reference/ncaa_query_hashes.md))
and the query's variables, no cookies and no browser headers. The answer
is reshaped exactly as ncaa-api reshapes it, so caches from either are
interchangeable:

- play-by-play: the reply's `data$playbyplay`;

- scoring summary: `data$scoringSummary`;

- box score: `data$boxscore` (football's query; used only by checks);

- scoreboard (`week`, `seasonYear`, sport "MFB", division 3): the
  contests as ncaa-api's older `games[].game` layout
  ([`ncaa_gql_scoreboard()`](https://sclaversam.github.io/d3ballR/reference/ncaa_gql_scoreboard.md)).
  An empty answer (a game with no play-by-play yet) is reported as HTTP
  502, the status ncaa-api gives it.

## Usage

``` r
ncaa_direct_request(path)
```

## Arguments

- path:

  An ncaa-api style path (see
  [`fetch_ncaa_json()`](https://sclaversam.github.io/d3ballR/reference/fetch_ncaa_json.md)).

## Value

A list: `body` (JSON text, or NULL on failure), `status`, and `why` (why
it failed, or NULL).
