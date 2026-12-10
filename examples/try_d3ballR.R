# Trying d3ballR: a script to step through, top to bottom.
#
# In RStudio: put the cursor on a line and press Cmd+Enter (Ctrl+Enter on
# Windows) to run it and move to the next.
# In VS Code (with the "R" extension by REditorSupport): Cmd+Shift+P ->
# "R: Create R terminal" first, then Cmd+Enter the same way.
#
# The full walkthrough: the Getting started vignette, vignette("d3ballR").
# What every column means: docs/schema.md.

# ---- 1. Install (once) -------------------------------------------------------
remotes::install_github("sclaversam/d3ballR")

library(d3ballR)
library(dplyr)

# ---- 2. Look up names --------------------------------------------------------
load_d3_teams(conference = "CC")  # the Centennial's 8 teams, spelled as teams = takes them
load_d3_conferences()             # every conference name and code conference = takes

# ---- 3. The game list --------------------------------------------------------
games <- load_d3_games(2025)
nrow(games)                       # 1263
View(games)                       # opens a table you can sort and search

cmu_games <- load_d3_games(2025, teams = "Carnegie Mellon")
cmu_games                         # CMU's 11 games, with scores

cc <- load_d3_games(2025, conference = "CC")
nrow(cc)                          # 60: every game a Centennial team played
cc[cc$conference_game, ]          # 28: just the Centennial conference games

# ---- 4. The play-by-play -----------------------------------------------------
pbp <- load_d3_pbp(2025)          # first time: "Downloading pbp_2025.rds ..."
dim(pbp)                          # 206670 plays, 68 columns

cmu <- load_d3_pbp(2025, teams = "Carnegie Mellon")

cc_pbp <- load_d3_pbp(2025, conference = "CC")
cc_conf <- cc_pbp[cc_pbp$conference_game, ]   # plays of the 28 conference games only
length(unique(cc_conf$game_id))               # 28

# one game, the columns you'd read first
cmu |>
  filter(game_id == "6461734") |>             # CMU at Johns Hopkins
  select(period, clock_start, pos_team, down, distance, yards_to_goal,
         play_type, yards_gained, play_text) |>
  View()

# ---- 5. Try your own questions -----------------------------------------------
# CMU's longest plays of the season
cmu |>
  filter(pos_team == "Carnegie Mellon", scrimmage_play, !penalty_no_play) |>
  arrange(desc(yards_gained)) |>
  select(game_date, down, distance, play_type, yards_gained, play_text) |>
  head(5)

# CMU run vs pass, by down (leave out the rows ncaa.com got muddled)
cmu |>
  filter(pos_team == "Carnegie Mellon", down %in% 1:3, !penalty_no_play, !situation_suspect,
         rush | pass_attempt | sack) |>
  group_by(down) |>
  summarise(plays = n(), pass_share = round(mean(pass_attempt | sack), 2),
            yards_per_play = round(mean(yards_gained, na.rm = TRUE), 1))

# another team or conference: change the name
load_d3_games(2025, conference = "NESCAC")
load_d3_pbp(2025, teams = "North Central (IL)")

# help pages
?load_d3_pbp
?load_d3_games
