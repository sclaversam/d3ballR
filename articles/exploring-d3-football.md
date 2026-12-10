# Exploring Division III football

Division III football has never had public play-by-play, so questions
analysts ask of Division I every week have no published answers for D3.
This vignette asks six of them of the 2025 season: how teams mix the run
and the pass, what they do on fourth down, how a drive’s starting spot
shapes its outcome, whether halftime leads hold, how close the games
are, and which conferences draw the most penalties. Each section is a
starting point, not a finished study. The package basics are in
[`vignette("d3ballR")`](https://sclaversam.github.io/d3ballR/articles/d3ballR.md).

``` r

library(d3ballR)
library(dplyr)
library(tidyr)
library(ggplot2)
```

``` r

pbp   <- load_d3_pbp(2025)
games <- load_d3_games(2025)
teams <- load_d3_teams(2025)
```

A few choices hold throughout:

- **Snaps** are plays that counted (`scrimmage_play` and not
  `penalty_no_play`) and were a run or a pass. A **pass** is a dropback:
  a pass attempt or a sack (a quarterback scramble is recorded as a
  run).
- Rows marked `situation_suspect` (ncaa.com’s down, distance or spot
  contradicts the plays before) are left out, since the analysis groups
  by down and distance.
- A team’s **conference** comes from
  [`load_d3_teams()`](https://sclaversam.github.io/d3ballR/reference/load_d3_teams.md);
  non-D3 opponents have none and drop out of conference comparisons.

``` r

snaps <- pbp |>
  filter(scrimmage_play, !penalty_no_play, !situation_suspect, rush | pass_attempt | sack) |>
  mutate(pass = pass_attempt | sack)
nrow(snaps)
#> [1] 160495
```

## 1. When do teams pass?

Pass share by down and the yards still needed:

``` r

pass_by_down <- snaps |>
  filter(down %in% 1:4) |>
  mutate(distance_group = cut(distance, c(0, 3, 6, 10, Inf),
                              labels = c("1-3", "4-6", "7-10", "11+"))) |>
  group_by(down, distance_group) |>
  summarise(snaps = n(), pass_share = mean(pass), .groups = "drop")

pass_by_down |>
  mutate(pass_share = round(pass_share, 2)) |>
  pivot_wider(id_cols = down, names_from = distance_group, values_from = pass_share)
#> # A tibble: 4 × 5
#>    down `1-3` `4-6` `7-10` `11+`
#>   <int> <dbl> <dbl>  <dbl> <dbl>
#> 1     1  0.14  0.29   0.41  0.51
#> 2     2  0.34  0.4    0.51  0.61
#> 3     3  0.32  0.68   0.78  0.77
#> 4     4  0.33  0.77   0.83  0.81
```

``` r

ggplot(pass_by_down, aes(distance_group, pass_share, colour = factor(down), group = down)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 2.5) +
  scale_colour_manual(values = c("#257de0", "#f47230", "#00b894", "#f2a600"), name = "Down") +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  labs(title = "Teams pass more the farther they have to go",
       subtitle = "Share of snaps that were dropbacks, D3 2025",
       x = "Yards to go", y = NULL)
```

![Line chart of pass share by yards to go, one line per down. Pass share
rises with distance on every down, steepest on third and fourth
down.](exploring-d3-football_files/figure-html/pass-down-plot-1.png)

On 1st and 10 teams pass about 40% of the time. Short yardage is a run
on every down (about a third passes on 2nd, 3rd or 4th and 1-3), but
once third down needs 4 yards or more, about three snaps in four are
passes.

Conferences differ in style. Each conference’s pass share, all downs,
with the Centennial highlighted:

``` r

pass_by_conf <- snaps |>
  inner_join(teams |> filter(!is.na(conference_code)) |> select(team, conference_code),
             by = c(pos_team = "team")) |>
  group_by(conference_code) |>
  summarise(snaps = n(), pass_share = mean(pass))

ggplot(pass_by_conf, aes(pass_share, reorder(conference_code, pass_share))) +
  geom_segment(aes(x = 0.3, xend = pass_share, yend = conference_code), colour = "grey85") +
  geom_point(aes(colour = conference_code == "CC"), size = 2.5, show.legend = FALSE) +
  scale_colour_manual(values = c(`FALSE` = grey, `TRUE` = blue)) +
  scale_x_continuous(labels = scales::percent) +
  labs(title = "From run-first to pass-first: an 18-point spread across conferences",
       subtitle = "Share of snaps that were dropbacks; the Centennial (CC) in blue",
       x = NULL, y = NULL)
```

![Dot plot of pass share by conference, sorted. Shares range from about
37 percent for the NEWMAC to 56 percent for the NWC; the Centennial is
near the middle at 48
percent.](exploring-d3-football_files/figure-html/pass-conf-1.png)

The NEWMAC passes on 37% of snaps and the Northwest Conference on 56%.
These are conference averages; a team-level version
(`group_by(pos_team)`) shows how much individual offenses differ within
a conference.

## 2. Fourth down

Every fourth-down play that counted, by what the offense chose:

``` r

fourth <- pbp |>
  filter(down == 4, !penalty_no_play, !situation_suspect) |>
  mutate(choice = case_when(punt ~ "punt",
                            field_goal_attempt ~ "field goal",
                            rush | pass_attempt | sack ~ "go for it")) |>
  filter(!is.na(choice))
count(fourth, choice)
#> # A tibble: 3 × 2
#>   choice         n
#>   <chr>      <int>
#> 1 field goal  1936
#> 2 go for it   5820
#> 3 punt       10278
```

How the choice depends on field position (`yards_to_goal`, the distance
to the end zone the offense is attacking):

``` r

fourth |>
  mutate(field_position = cut(yards_to_goal, seq(0, 100, 10),
                              labels = paste0(seq(1, 91, 10), "-", seq(10, 100, 10)))) |>
  count(field_position, choice) |>
  group_by(field_position) |>
  mutate(share = n / sum(n)) |>
  ggplot(aes(field_position, share,
             fill = factor(choice, levels = c("go for it", "field goal", "punt")))) +
  geom_col(width = 0.8, colour = "white", linewidth = 0.4) +
  scale_fill_manual(values = c(blue, orange, "#00b894"), name = NULL) +
  scale_y_continuous(labels = scales::percent) +
  labs(title = "Fourth-down choices by yards to the end zone",
       subtitle = "D3 2025",
       x = "Yards to the end zone", y = NULL)
```

![Stacked bar chart of fourth-down choices by distance to the end zone.
Inside the 30, teams go for it or kick a field goal; from the opponent's
30 to 40 they mostly go for it; from their own half they mostly
punt.](exploring-d3-football_files/figure-html/fourth-plot-1.png)

The middle of the field is where D3 coaches are aggressive: from the
opponent’s 21-40, teams go for it on about 70% of fourth downs, most of
them beyond comfortable field goal range. On 4th and 2 or less from the
opponent’s 21-40, they go for it 97% of the time.

How often going for it works, by yards to go. A fourth down is converted
when it scores a touchdown or the same team’s next snap is a first down:

``` r

next_snap <- pbp |>
  filter(!is.na(down)) |>
  group_by(game_id) |>
  mutate(next_down = lead(down), next_offense = lead(pos_team)) |>
  ungroup() |>
  select(game_id, play_index, next_down, next_offense)

go <- fourth |>
  filter(choice == "go for it") |>
  left_join(next_snap, by = c("game_id", "play_index")) |>
  mutate(converted = touchdown | (next_down == 1 & next_offense == pos_team))

go |>
  mutate(yards_to_go = cut(distance, c(0, 1, 2, 3, 5, 10, Inf),
                           labels = c("1", "2", "3", "4-5", "6-10", "11+"))) |>
  group_by(yards_to_go) |>
  summarise(attempts = n(), conversion_rate = round(mean(converted, na.rm = TRUE), 3))
#> # A tibble: 6 × 3
#>   yards_to_go attempts conversion_rate
#>   <fct>          <int>           <dbl>
#> 1 1               1410           0.689
#> 2 2                765           0.607
#> 3 3                582           0.508
#> 4 4-5              892           0.446
#> 5 6-10            1487           0.352
#> 6 11+              684           0.271
```

Fourth and 1 converts 69% of the time and fourth and 2 61%. Comparing
these rates with what a punt or field goal gives up is the start of a
fourth-down decision model; the next section supplies the other half,
what each field position is worth.

## 3. Where a drive starts

Each drive’s starting spot is its first snap’s `yards_to_goal`; its
outcome is `drive_result`:

``` r

drives <- pbp |>
  filter(!is.na(down)) |>
  group_by(game_id, drive_number) |>
  summarise(offense = first(pos_team), start = first(yards_to_goal),
            result = first(drive_result)) |>
  ungroup() |>
  filter(!is.na(start)) |>
  mutate(outcome = case_when(
    result == "TD" ~ "touchdown",
    result == "FG" ~ "field goal",
    result %in% c("PUNT", "BLOCKED PUNT") ~ "punt",
    result %in% c("INT", "FUMBLE", "DOWNS") ~ "turnover",
    TRUE ~ "other"  # missed field goal, end of half or game, safety
  ))
nrow(drives)
#> [1] 29798
count(drives, outcome, sort = TRUE)
#> # A tibble: 5 × 2
#>   outcome        n
#>   <chr>      <int>
#> 1 punt       10321
#> 2 touchdown   8571
#> 3 turnover    6512
#> 4 other       2998
#> 5 field goal  1396
```

``` r

drives |>
  mutate(start_zone = cut(start, c(0, 20, 40, 60, 80, 100),
                          labels = c("1-20", "21-40", "41-60", "61-80", "81-99"))) |>
  count(start_zone, outcome) |>
  group_by(start_zone) |>
  mutate(share = n / sum(n)) |>
  ggplot(aes(start_zone, share,
             fill = factor(outcome, levels = c("touchdown", "field goal", "punt", "turnover", "other")))) +
  geom_col(width = 0.7, colour = "white", linewidth = 0.4) +
  scale_fill_manual(values = c(blue, orange, "#00b894", "#f2a600", "grey80"), name = NULL) +
  scale_y_continuous(labels = scales::percent) +
  labs(title = "A short field is worth a touchdown more often than not",
       subtitle = "How drives ended, by where they started, D3 2025",
       x = "Starting yards to the end zone", y = NULL)
```

![Stacked bar chart of drive outcomes by starting distance from the end
zone. The touchdown share falls from about 62 percent for drives
starting within 20 yards to about 18 percent from 81 to 99 yards, while
the punt share
rises.](exploring-d3-football_files/figure-html/drives-plot-1.png)

Counting a touchdown as 7 points and a field goal as 3, each starting
zone has an average value:

``` r

drives |>
  mutate(start_zone = cut(start, c(0, 20, 40, 60, 80, 100),
                          labels = c("1-20", "21-40", "41-60", "61-80", "81-99")),
         points = case_when(outcome == "touchdown" ~ 7, outcome == "field goal" ~ 3, TRUE ~ 0)) |>
  group_by(start_zone) |>
  summarise(drives = n(), points_per_drive = round(mean(points), 2))
#> # A tibble: 5 × 3
#>   start_zone drives points_per_drive
#>   <fct>       <int>            <dbl>
#> 1 1-20          619             4.79
#> 2 21-40        1942             3.85
#> 3 41-60        5341             2.96
#> 4 61-80       16732             1.84
#> 5 81-99        5164             1.38
```

A drive from inside its own 20 averages about 1.4 points; one starting
in the opponent’s 20 averages 4.8. This curve, refined by down, distance
and time, is what an expected-points model estimates, and it is the base
for measures like EPA that D3 has never had.

## 4. Do halftime leads hold?

The score at halftime is the score before the first play of the second
half (`pos_team_score` and `def_pos_team_score` are the score before
each play). The result comes from the game list, which is where results
belong (section 2 of
[`vignette("d3ballR")`](https://sclaversam.github.io/d3ballR/articles/d3ballR.md)
explains why). 2025’s one tie is left out.

``` r

halftime <- pbp |>
  filter(half == 2) |>
  group_by(game_id) |>
  slice(1) |>
  ungroup() |>
  mutate(home_lead = if_else(pos_team == home,
                             pos_team_score - def_pos_team_score,
                             def_pos_team_score - pos_team_score)) |>
  select(game_id, home, home_lead) |>
  inner_join(games |> filter(winner != "tie") |> select(game_id, winner), by = "game_id")

leads <- halftime |>
  filter(home_lead != 0) |>
  mutate(lead = abs(home_lead),
         leader_won = if_else(home_lead > 0, winner == home, winner != home),
         lead_size = cut(lead, c(0, 3, 7, 10, 14, 21, Inf),
                         labels = c("1-3", "4-7", "8-10", "11-14", "15-21", "22+"))) |>
  group_by(lead_size) |>
  summarise(games = n(), leader_won = mean(leader_won))
leads |> mutate(leader_won = round(leader_won, 3))
#> # A tibble: 6 × 3
#>   lead_size games leader_won
#>   <fct>     <int>      <dbl>
#> 1 1-3         115      0.617
#> 2 4-7         253      0.684
#> 3 8-10         93      0.86 
#> 4 11-14       202      0.936
#> 5 15-21       195      0.979
#> 6 22+         327      1
```

``` r

ggplot(leads, aes(lead_size, leader_won, group = 1)) +
  geom_line(colour = blue, linewidth = 0.8) +
  geom_point(colour = blue, size = 2.5) +
  geom_text(aes(label = paste0(round(100 * leader_won), "%")), vjust = -1, size = 3.2, colour = "grey30") +
  scale_y_continuous(labels = scales::percent, limits = c(0.5, 1.05), breaks = seq(0.5, 1, 0.1)) +
  labs(title = "How often the halftime leader won, by the size of the lead",
       subtitle = "D3 2025; games tied at halftime left out",
       x = "Halftime lead (points)", y = NULL)
```

![Line chart of how often the team leading at halftime won, by the size
of its lead: about 62 percent for a 1 to 3 point lead, rising past 90
percent once the lead is more than 10 points, and 100 percent at 22 or
more.](exploring-d3-football_files/figure-html/halftime-plot-1.png)

A one-score lead at halftime is far from safe: teams up by 1-3 won 62%
of the time, and by 4-7 68%. Past two scores the game is nearly decided:
teams down 15-21 at halftime came back to win 4 of 195 times, and none
of the 327 down by 22 or more did. Estimating this curve for every
moment of a game, from the score, time left, possession and field
position, is what a win-probability model does.

## 5. How close are the games?

The margin of victory of every 2025 game:

``` r

margins <- games |>
  filter(winner != "tie") |>
  mutate(margin = abs(home_score - away_score))

summary(margins$margin)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>    1.00    7.00   20.00   22.98   34.00   82.00

# a score is worth at most 8 points (a touchdown and a two-point try), so
# a margin of 1-8 is a one-score game, 9-16 two scores, and so on
margins |>
  mutate(scores = cut(margin, c(0, 8, 16, 24, Inf),
                      labels = c("one (1-8)", "two (9-16)", "three (17-24)", "four or more (25+)"))) |>
  count(scores) |>
  mutate(share = round(n / sum(n), 3))
#> # A tibble: 4 × 3
#>   scores                 n share
#>   <fct>              <int> <dbl>
#> 1 one (1-8)            356 0.282
#> 2 two (9-16)           176 0.139
#> 3 three (17-24)        211 0.167
#> 4 four or more (25+)   519 0.411
```

``` r

ggplot(margins, aes(margin)) +
  geom_histogram(binwidth = 7, boundary = 0.5, fill = blue, colour = "white", linewidth = 0.4) +
  geom_vline(xintercept = median(margins$margin), colour = "grey30", linetype = "dashed") +
  annotate("text", x = median(margins$margin) + 1, y = Inf, vjust = 1.5, hjust = 0, size = 3.2,
           colour = "grey30", label = paste("median", median(margins$margin))) +
  scale_x_continuous(breaks = seq(0, 100, 14)) +
  labs(title = "Margins of victory",
       subtitle = "D3 2025, in 7-point bins",
       x = "Margin of victory (points)", y = "Games")
```

![Histogram of margins of victory in 7-point bins. The most common bin
is 1 to 7 points, and the counts fall off slowly, with a long tail of
games decided by 35 points or
more.](exploring-d3-football_files/figure-html/margins-plot-1.png)

Games decided by a touchdown or less are the largest single group, but
the margins have a long tail: the median is 20 points, fewer than a
third of games (28%) are one-score games, and 41% are decided by more
than three scores (25 or more). Lopsided matchups are common, which
matters for any model built on this data: a win-probability model will
see many games that were never in doubt, and team ratings have to handle
large gaps between the strongest and weakest teams. The same summary by
`season_type` or by conference shows where the close games are.

## 6. Penalties

Accepted penalties per team per game, by conference. When both teams
fouled on one play, `penalized_team` names both (“A; B”), so the rows
are split first:

``` r

team_penalties <- pbp |>
  filter(penalty_flag, !coalesce(penalty_declined, FALSE)) |>
  select(game_id, penalized_team) |>
  separate_rows(penalized_team, sep = "; ") |>
  count(team = penalized_team, name = "penalties")

team_games <- bind_rows(games |> select(team = home), games |> select(team = away)) |>
  count(team, name = "games")

penalties_by_conf <- team_games |>
  left_join(team_penalties, by = "team") |>
  inner_join(teams |> filter(!is.na(conference_code)) |> select(team, conference_code), by = "team") |>
  group_by(conference_code) |>
  summarise(per_team_game = sum(penalties, na.rm = TRUE) / sum(games))
```

``` r

ggplot(penalties_by_conf, aes(per_team_game, reorder(conference_code, per_team_game))) +
  geom_segment(aes(x = 4, xend = per_team_game, yend = conference_code), colour = "grey85") +
  geom_point(aes(colour = conference_code == "CC"), size = 2.5, show.legend = FALSE) +
  scale_colour_manual(values = c(`FALSE` = grey, `TRUE` = blue)) +
  labs(title = "Some conferences draw nearly twice the flags of others",
       subtitle = "Accepted penalties per team per game; the Centennial (CC) in blue",
       x = NULL, y = NULL)
```

![Dot plot of accepted penalties per team per game by conference,
sorted, from about 4.6 in the NESCAC to about 8 in USA South; the
Centennial is near the
middle.](exploring-d3-football_files/figure-html/penalties-plot-1.png)

The most common fouls. The foul’s name is read from `penalty_play_text`;
host schools capitalise differently (“Holding”, “holding”) and some
prefix a code (“UNS: Unsportsmanlike Conduct”), so names are tidied
first:

``` r

pbp |>
  filter(penalty_flag, !coalesce(penalty_declined, FALSE)) |>
  mutate(foul = stringr::str_match(
    penalty_play_text,
    "PENALTY \\S+ ([A-Za-z][A-Za-z /:-]+?)(?: \\(| [0-9]| declined| offsetting|\\.|,)")[, 2],
    foul = stringr::str_to_title(sub("^[A-Z]{3}: ", "", foul))) |>
  count(foul, sort = TRUE) |>
  head(10)
#> # A tibble: 10 × 2
#>    foul                        n
#>    <chr>                   <int>
#>  1 Holding                  3011
#>  2 False Start              2664
#>  3 Pass Interference        1446
#>  4 Offside                  1250
#>  5 Personal Foul            1032
#>  6 Unsportsmanlike Conduct   855
#>  7 Delay Of Game             767
#>  8 Face Mask                 493
#>  9 Unnecessary Roughness     428
#> 10 Roughing The Passer       418
```

Holding and false starts account for more than a third of all accepted
penalties. Whether flag rates track a conference’s officiating crews,
its style of play or its results is a question this data can now start
to answer.
