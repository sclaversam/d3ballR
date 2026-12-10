# Query ids of ncaa.com's data server

ncaa.com's pages ask `sdataprod.ncaa.com` for named, pre-registered
("persisted") GraphQL queries, each identified by a sha256 hash. These
are copied from ncaa.com's page source (via henrygd/ncaa-api's
`src/codes.ts`, 2026-11-08). When ncaa.com redeploys, a hash can change
and every request of that kind fails ("PersistedQueryNotFound"); the fix
is to update the hash here.

## Usage

``` r
ncaa_query_hashes
```

## Format

An object of class `character` of length 4.
