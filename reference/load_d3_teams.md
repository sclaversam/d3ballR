# Look up team names and conferences

One row per team per season: every team in that season's game list, with
its conference. Use it to find the exact spelling `teams =` needs
("Trinity (TX)", "Chris. Newport") or a team's conference. Seasons are
kept apart, so a team that changes conference has one row per season.

## Usage

``` r
load_d3_teams(seasons = latest_season(), conference = NULL)
```

## Arguments

- seasons:

  Season years. Default: the latest released season.

- conference:

  Keep only these conferences' teams, by name or code ("Centennial
  Conference" or "CC"), or NULL for every team.

## Value

A tibble: `season`, `team` (ncaa.com's short name, as `teams =` takes
it), `conference`, `conference_code` (NA with no D3 conference), `d3`
(TRUE for a Division III team), `ncaa_conference_tag` (ncaa.com's tag:
"centennial", "diii-independent", a D-I or D-II conference such as
"nec", or NA with no tag).

## Details

The teams are those in the Division III data, which includes D3 teams'
non-D3 opponents (Buffalo, Bucknell, NAIA schools). Their `conference`
is NA, as it is for D3 independents; `d3` says which teams are Division
III. It comes from ncaa.com's conference tag where there is one (a D3
conference or "diii-independent" is D3; a D-I or D-II conference is
not), and otherwise from `inst/extdata/team_divisions.csv`, where each
untagged team was checked by hand with its source (2025: 20 teams, one
of them D3). A season whose untagged teams haven't been checked yet has
NA there.

## Examples

``` r
teams <- load_d3_teams()
teams[teams$team == "Carnegie Mellon", ]
#> # A tibble: 1 × 6
#>   season team            conference    conference_code d3    ncaa_conference_tag
#>    <int> <chr>           <chr>         <chr>           <lgl> <chr>              
#> 1   2025 Carnegie Mellon Centennial C… CC              TRUE  centennial         
load_d3_teams(conference = "CC")  # the Centennial's teams
#> # A tibble: 8 × 6
#>   season team               conference conference_code d3    ncaa_conference_tag
#>    <int> <chr>              <chr>      <chr>           <lgl> <chr>              
#> 1   2025 Carnegie Mellon    Centennia… CC              TRUE  centennial         
#> 2   2025 Dickinson          Centennia… CC              TRUE  centennial         
#> 3   2025 Franklin & Marsha… Centennia… CC              TRUE  centennial         
#> 4   2025 Gettysburg         Centennia… CC              TRUE  centennial         
#> 5   2025 Johns Hopkins      Centennia… CC              TRUE  centennial         
#> 6   2025 McDaniel           Centennia… CC              TRUE  centennial         
#> 7   2025 Muhlenberg         Centennia… CC              TRUE  centennial         
#> 8   2025 Ursinus            Centennia… CC              TRUE  centennial         
teams[!teams$d3, ]                 # the non-D3 opponents
#> # A tibble: 39 × 6
#>    season team              conference conference_code d3    ncaa_conference_tag
#>     <int> <chr>             <chr>      <chr>           <lgl> <chr>              
#>  1   2025 Apprentice        NA         NA              FALSE NA                 
#>  2   2025 Ark. Baptist      NA         NA              FALSE NA                 
#>  3   2025 Bethel (TN)       NA         NA              FALSE NA                 
#>  4   2025 Bucknell          NA         NA              FALSE patriot            
#>  5   2025 Buffalo           NA         NA              FALSE mac                
#>  6   2025 Butler            NA         NA              FALSE pioneer            
#>  7   2025 Central Conn. St. NA         NA              FALSE nec                
#>  8   2025 Dakota St.        NA         NA              FALSE NA                 
#>  9   2025 Davidson          NA         NA              FALSE pioneer            
#> 10   2025 Delaware St.      NA         NA              FALSE meac               
#> # ℹ 29 more rows
```
