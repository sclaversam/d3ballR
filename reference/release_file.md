# Download a released data file (once) and return its local path

Files are assets of the d3ballR GitHub release `pbp_data`
(`getOption("d3ballR.release_url")` overrides the address) and are kept
in `tools::R_user_dir("d3ballR", "cache")/release/`.

## Usage

``` r
release_file(name, season, refresh = FALSE)
```

## Arguments

- name:

  File name ("pbp_2025.rds").

- season:

  Season, for the error message.

- refresh:

  Download even if saved.
