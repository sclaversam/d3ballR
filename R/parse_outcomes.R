#' Yardline pattern in play text
#'
#' "to the UCHI45", "at RMCFB32", "to the McD28", "to the Wolves05": a token
#' that starts with a capital letter, then the yard number. Tokens can be
#' upper-case codes, mixed case ("McD"), nicknames ("Wolves"), or two words
#' ("MASS. MA27": the token is "MASS. MA").
#' @keywords internal
text_yard_pattern <- "\\b(?:to the|at the|at|from|to) (?!(?:at|to|the|on|from)\\b)([A-Za-z][A-Za-z&.'-]{1,9}(?: [A-Z][A-Za-z&.'-]{0,9})?) ?(\\d{1,2})\\b"

#' Map play-text team tokens to team names
#'
#' The play description names field sides with its own tokens ("to the
#' UCHI45", "recovered by DCFB", "to the Wolves05"), which often differ from
#' the situation column's tokens ("UC 25", "DCC32", "ALV05"). The two play-text
#' tokens are the two most frequent yardline tokens in the text.
#'
#' The mapping is decided by a vote: when a play ends "to the WU34" and the
#' next row's situation reads "at WAY34", the same yard number pairs WU with
#' WAY. Tokens name field sides, not offenses, so this holds across changes
#' of possession too. Of the two possible pairings, the one with more votes
#' wins (it must have at least twice as many). With no votes at all, a token
#' spelled the same as a situation token maps straight across and the other
#' takes the leftover (UCHI -> UC). The situation token is then mapped to a
#' team name with [infer_own_side()]'s output.
#'
#' @param df Kept rows with `play_text`, `situation`.
#' @param own_side Output of [infer_own_side()] (team name -> own token).
#' @return Named character vector: names are play-text tokens, values are
#'   `pos_team` names. Stops if the mapping isn't clear-cut.
#' @keywords internal
infer_text_team <- function(df, own_side) {
  pre_penalty <- stringr::str_remove(df$play_text, "PENALTY .*$")
  m <- stringr::str_match_all(pre_penalty, text_yard_pattern)
  all_tok <- unlist(lapply(m, function(x) x[, 2]))
  freq <- sort(table(all_tok), decreasing = TRUE)
  if (length(freq) < 2) {
    stop("Expected 2 play-text team tokens, got: ", paste(names(freq), collapse = " / "))
  }
  text_tokens <- names(freq)[1:2]
  sit_tokens <- unname(own_side)

  # votes: last yardline in the play text vs the next row's situation yardline
  end_tok <- vapply(m, function(x) if (nrow(x)) x[nrow(x), 2] else NA_character_, character(1))
  end_num <- vapply(m, function(x) if (nrow(x)) as.integer(x[nrow(x), 3]) else NA_integer_, integer(1))
  sm <- stringr::str_match(df$situation, " at ([A-Za-z&.' -]+?) ?(\\d{1,2})$")
  n <- nrow(df)
  nxt_tok <- c(sm[-1, 2], NA)
  nxt_num <- c(suppressWarnings(as.integer(sm[-1, 3])), NA)
  ok <- !is.na(end_tok) & !is.na(nxt_tok) & end_num %in% nxt_num & end_num == nxt_num &
    end_tok %in% text_tokens & nxt_tok %in% sit_tokens & end_num != 50L
  pair_a <- sum(ok & ((end_tok == text_tokens[1] & nxt_tok == sit_tokens[1]) |
                        (end_tok == text_tokens[2] & nxt_tok == sit_tokens[2])))
  pair_b <- sum(ok & ((end_tok == text_tokens[1] & nxt_tok == sit_tokens[2]) |
                        (end_tok == text_tokens[2] & nxt_tok == sit_tokens[1])))

  if (pair_a + pair_b > 0) {
    if (max(pair_a, pair_b) < 2 * min(pair_a, pair_b)) {
      stop("Play-text token vote too close to call (", pair_a, " vs ", pair_b, ").")
    }
    mapped <- if (pair_a >= pair_b) sit_tokens else rev(sit_tokens)
  } else {
    exact <- text_tokens %in% sit_tokens
    if (!any(exact)) {
      stop("No play-text token matches a situation token: ",
           paste(text_tokens, collapse = " / "), " vs ", paste(sit_tokens, collapse = " / "))
    }
    mapped <- ifelse(exact, text_tokens, setdiff(sit_tokens, text_tokens[exact])[1])
  }
  token_to_team <- stats::setNames(names(own_side), own_side)
  stats::setNames(unname(token_to_team[mapped]), text_tokens)
}

#' Regex alternation matching a game's play-text team tokens
#' @param tokens Token strings (names of [infer_text_team()]'s output).
#' @keywords internal
token_regex <- function(tokens) {
  paste0("(", paste(stringr::str_replace_all(tokens, "([.&])", "\\\\\\1"), collapse = "|"), ")")
}

#' Populate the outcome-flag columns
#'
#' Sets `rush`, `pass_attempt`, `completion`, `sack`, `int`, `fumble_vec`,
#' `turnover`, `downs_turnover`, `touchdown`, `safety`. All are FALSE on
#' rows with `penalty_no_play` TRUE (see [is_no_play()]), regardless of
#' what the text says.
#'
#' - `rush`: play_type `rush` or `kneel`. A sack is NOT a rush here (it has
#'   its own flag), even though NCAA stats charge sacks to rushing.
#' - `pass_attempt`: `pass_complete`, `pass_incomplete`, `pass_intercepted`.
#' - `completion`, `int`, `sack`: the matching play_type.
#' - Two-point tries (`two_point`) get no rush/pass flag; they aren't
#'   scrimmage plays in cfbfastR's counting.
#' - `fumble_vec`: text mentions "fumble"/"fumbled"/"muff", on any row.
#' - `turnover`: an interception, a lost fumble, or a turnover on downs. A
#'   fumble is lost when the LAST "recovered by TEAM" after the fumble is not
#'   the fumbling team. The fumbling team is the offense (`pos_team`) on a
#'   rush/pass/sack/kneel and on kickoffs (where `pos_team` is the receiving
#'   team), and the returning side (`def_pos_team`) on punts, blocked kicks,
#'   and interception returns. A kickoff the kicking team recovers (onside
#'   or a return fumble; `kicker_recovered`) is always a turnover. Exception:
#'   on a blocked kick (`field_goal_blocked`/`punt_blocked`) where the
#'   kicking team gets the ball back on the fumble, possession ends where
#'   it started, so it is NOT a turnover (McDaniel 2025 play 147).
#' - `downs_turnover`: the text says "TURNOVER ON DOWNS", OR it's a 4th-down
#'   rush/pass/sack/kneel that fell short of the line to gain (by the loose
#'   `yards_gained`), wasn't a touchdown, interception, or lost fumble, had no
#'   penalty, and the next row with a down belongs to the other team. Some
#'   StatCrew formats never print the phrase, so the rule is needed.
#'   A fumble printed after the play's "TOUCHDOWN" on a scrimmage play is
#'   never lost: the ball was dead at the score.
#' - `touchdown`: text says "TOUCHDOWN" (upper case), wasn't nullified, and
#'   isn't only in a replay-review note ([has_touchdown()]).
#' - `safety`: text says "safety". None in the 2025 CMU games.
#'
#' @param df Kept rows with `play_text`, `play_type`, `pos_team`,
#'   `def_pos_team`, `down`, `distance`, `yards_gained`, `penalty_no_play`,
#'   `kicker_recovered`.
#' @param text_team Output of [infer_text_team()].
#' @return `df` with the ten flag columns set (logical, never NA).
#' @keywords internal
parse_outcome_flags <- function(df, text_team) {
  ic <- function(pattern) stringr::regex(pattern, ignore_case = TRUE)
  txt <- df$play_text
  pt <- df$play_type
  no_play <- df$penalty_no_play
  scrimmage <- pt %in% c("rush", "kneel", "pass_complete", "pass_incomplete", "sack")

  rush <- pt %in% c("rush", "kneel")
  pass <- pt %in% c("pass_complete", "pass_incomplete", "pass_intercepted")
  completion <- pt == "pass_complete"
  sack <- pt == "sack"
  int <- pt == "pass_intercepted"
  # the fumble search ignores a replay-review note at the end of the line
  # ("MSU is challenging the ruling on the field - \"Fumble\". PLAY STANDS."):
  # its quoted ruling is not a fumble of its own, and it would hide the
  # "recovered by" before it
  play_txt <- strip_review_note(txt)
  fumble <- stringr::str_detect(play_txt, ic("\\b(fumbled?|muffed|muff)\\b"))
  # upper-case only: scores are always "TOUCHDOWN"; the lower-case word
  # appears in "Penalty after touchdown before PAT" marker rows
  touchdown <- has_touchdown(txt)
  safety <- stringr::str_detect(txt, ic("\\bsafety\\b"))

  # a runner or receiver who scored before fumbling ("rush for 22 yards to
  # the DEAN00, TOUCHDOWN, fumble by ... recovered by DEAN", 6461729)
  # scored: the ball was dead at the score, so the fumble after it can't be
  # lost
  td_pos <- stringr::str_locate(play_txt, "\\bTOUCHDOWN\\b")[, 1]
  fum_pos <- stringr::str_locate(play_txt, ic("\\b(fumbled?|muffed|muff)\\b"))[, 1]
  scored_first <- scrimmage & touchdown & !is.na(td_pos) & !is.na(fum_pos) & td_pos < fum_pos
  # last recovery after the last mention of a fumble
  after_fumble <- stringr::str_replace(play_txt, ic("^.*\\b(fumbled?|muffed|muff)\\b"), "")
  after_fumble[scored_first] <- ""
  recov_token <- vapply(
    stringr::str_match_all(after_fumble, paste0("recovered by ", token_regex(names(text_team)), "\\b")),
    function(m) if (nrow(m)) m[nrow(m), 2] else NA_character_, character(1)
  )
  recov_team <- unname(text_team[recov_token])
  # on a kickoff pos_team is the receiving (returning) team
  fumbling_team <- ifelse(scrimmage | pt == "kickoff", df$pos_team, df$def_pos_team)
  fumble_lost <- fumble & !is.na(recov_team) & !is.na(fumbling_team) & recov_team != fumbling_team

  # next row with a down (skips PATs/kickoffs); does it belong to the other team?
  has_down <- !is.na(df$down)
  idx <- seq_len(nrow(df))
  next_down_row <- vapply(idx, function(i) {
    j <- which(has_down & idx > i)
    if (length(j)) j[1] else NA_integer_
  }, integer(1))
  next_team <- df$pos_team[next_down_row]
  short_on_4th <- df$down %in% 4L & scrimmage & !is.na(df$yards_gained) &
    df$yards_gained < df$distance & !touchdown & !fumble_lost &
    !stringr::str_detect(txt, ic("penalty")) &
    !is.na(next_team) & next_team != df$pos_team
  downs_turnover <- stringr::str_detect(txt, ic("turnover on downs")) | short_on_4th

  blocked_kick_regained <- pt %in% c("field_goal_blocked", "punt_blocked") &
    fumble_lost & recov_team == df$pos_team
  turnover <- int | (fumble_lost & !blocked_kick_regained) | downs_turnover |
    df$kicker_recovered

  # the team that last recovered a loose ball (NA if none): lets
  # score_points() credit a punt / kick touchdown to the kicking team when it
  # recovered a muff ("muffed by X ... recovered by STO ... TOUCHDOWN")
  df$recovering_team <- recov_team

  flags <- list(rush = rush, pass_attempt = pass, completion = completion, sack = sack,
                int = int, fumble_vec = fumble, turnover = turnover,
                downs_turnover = downs_turnover, touchdown = touchdown, safety = safety)
  for (nm in names(flags)) df[[nm]] <- flags[[nm]] & !no_play
  df
}

#' Does a play line score a touchdown?
#'
#' "TOUCHDOWN" in upper case (the lower-case word appears in "Penalty after
#' touchdown before PAT" marker rows), not "TOUCHDOWN nullified", and not
#' only inside a replay-review note: a touchdown overturned on review
#' ("pass incomplete ... PLAY OVERTURNED. (Original Play: ... TOUCHDOWN)")
#' is not one (see [strip_review_note()]).
#'
#' @param x Character vector of play text.
#' @return Logical vector.
#' @keywords internal
has_touchdown <- function(x) {
  x <- strip_review_note(x)
  stringr::str_detect(x, "\\bTOUCHDOWN\\b") &
    !stringr::str_detect(x, stringr::regex("touchdown nullified", ignore_case = TRUE))
}

#' Drop a replay-review note from the end of a play line
#'
#' StatCrew appends the review of a play after the play itself:
#' "MSU is challenging the ruling on the field - \"Fumble\". PLAY STANDS."
#' or "play is under automatic review - \"Targeting\". PLAY STANDS.",
#' sometimes followed by "(Original Play: ...)" when the ruling was
#' overturned. The play before the note is the final ruling. The note
#' quotes the ruling under review ("Fumble", "Interception"), which
#' must not be read as part of the play.
#'
#' @param x Character vector of play text.
#' @return `x` with everything from the review note on removed (unchanged
#'   when there is no note).
#' @keywords internal
strip_review_note <- function(x) {
  stringr::str_replace(
    x,
    stringr::regex("\\s*(\\S+ is challenging the ruling|play is under automatic review)\\b.*$", ignore_case = TRUE),
    ""
  )
}

#' Net yards on plays with more than one run (laterals, recovered fumbles)
#'
#' `yards_gained` is the play's net yardage: from the snap spot to where the
#' play ended, before any penalty is enforced (penalty yards are
#' `penalty_yards_signed`); when the offense fouled during the play, only
#' up to the spot of the foul (see [spot_foul_yards()]). On most plays that is the "for N yards" number.
#' A play with more than one carrier has several: "pass complete ... for 15
#' yards to the TU43 lateral to Hancock for 18 yards gain to the TU43", or
#' "rush for loss of 3 yards to the WESTFIEL28, fumble ... recovered by
#' ANNAMAR Cadet at WESTFIEL28, Cadet for 9 yards to the WESTFIEL19".
#' StatCrew doesn't write the later numbers consistently (some are measured
#' from the snap, some from the hand-off), so they can't be added up. The
#' spots are consistent: this takes the play's LAST spot (the last "to the X"
#' / "at X" before any penalty clause) and measures from the snap.
#'
#' Applied to rushes, completions, sacks and kneels with more than one
#' yardage clause, not wiped out by a penalty, and not a turnover (a lost
#' fumble keeps the yards up to the fumble). A turnover on downs is read from
#' the yards, so it doesn't count here; the caller reads the outcome flags
#' again afterwards. Other plays keep
#' [parse_yards_gained()]'s value.
#'
#' @param kept Kept rows with `play_text`, `play_type`, `penalty_no_play`,
#'   `turnover`, `pos_team`, `yards_to_goal`, `yards_gained`.
#' @param text_team Output of [infer_text_team()].
#' @return Integer vector, the corrected `yards_gained`.
#' @keywords internal
net_multi_carrier_yards <- function(kept, text_team) {
  # a replay review's "(Original Play: ...)" is the overturned play, not this one
  pre <- stringr::str_remove(kept$play_text, stringr::regex("\\(Original Play:.*?\\)", ignore_case = TRUE))
  pre <- stringr::str_remove(pre, "PENALTY .*$")
  n_seg <- stringr::str_count(pre, stringr::regex("\\bfor (no gain|loss of \\d+ yards?|\\d+ yards?)", ignore_case = TRUE))
  # more than one run. Not a fumble with a single run: its "fumbled at" /
  # "recovered at" spots often contradict the run's own "for N yards to the
  # X", and the "for N yards" is the one the next snap agrees with
  multi <- n_seg > 1 & kept$play_type %in% c("rush", "pass_complete", "sack", "kneel") &
    !kept$penalty_no_play & !(kept$turnover %in% TRUE & !(kept$downs_turnover %in% TRUE)) &
    !is.na(kept$yards_to_goal)
  out <- kept$yards_gained
  for (i in which(multi)) {
    spots <- stringr::str_match_all(pre[i], text_yard_pattern)[[1]]
    pos <- stringr::str_locate_all(pre[i], text_yard_pattern)[[1]][, 1]
    keep <- spots[, 2] %in% names(text_team)
    spots <- spots[keep, , drop = FALSE]
    pos <- pos[keep]
    mid <- stringr::str_locate_all(pre[i], "\\b(?:to|at) the 50(?: yard ?line)?\\b")[[1]][, 1]
    last_tok <- if (length(pos)) max(pos) else -1L
    last_mid <- if (length(mid)) max(mid) else -1L
    if (last_tok < 0 && last_mid < 0) next
    end_ytg <- if (last_mid > last_tok) 50L else {
      s <- spots[which.max(pos), ]
      n <- as.integer(s[3])
      if (identical(unname(text_team[s[2]]), kept$pos_team[i])) 100L - n else n
    }
    out[i] <- kept$yards_to_goal[i] - end_ytg
  }
  as.integer(out)
}

#' Yards to the spot of the offense's foul
#'
#' When the offense fouls during a run or a completion and the foul is
#' enforced from where it happened, the play only counts up to that spot
#' (NCAA statistics rules). "Matthews rush middle for 63 yards gain (40)
#' to the MCD02, PENALTY SAL Illegal Block in Back 10 yards from MCD25 to
#' MCD35": he ran 63, but the block came 40 yards downfield, so the play
#' gained 40 and the 10 yards are marked off from the MCD25.
#'
#' The yards are read, in order:
#' 1. `paren`: the number many StatCrew files print in parentheses after
#'    the run's yards ("for 63 yards gain (40)");
#' 2. `spot`: from the snap to the penalty's "from" spot (see
#'    [penalty_spots()]), when that spot lies past the snap and not beyond
#'    where the play ended. A foul at the end of the play or a dead-ball
#'    foul leaves the yards as they are. So does a foul enforced from the
#'    snap: it was at or behind the line, but the file doesn't say where
#'    (where "(N)" is printed it is usually a few yards behind).
#'
#' Applied to rushes, completions and sacks not wiped out ("NO PLAY"), not
#' lost on a turnover, where the offense alone was flagged and its foul was
#' accepted.
#'
#' @param kept Kept rows with `play_text`, `play_type`, `penalty_no_play`,
#'   `penalty_declined`, `penalized_team`, `pos_team`, `turnover`,
#'   `downs_turnover`, `yards_to_goal`, `yards_gained`.
#' @param text_team Output of [infer_text_team()].
#' @return A data frame: `paren`, `spot` (the two readings, NA when absent)
#'   and `yards` (the corrected `yards_gained`).
#' @keywords internal
spot_foul_detail <- function(kept, text_team) {
  clause <- stringr::str_extract(kept$play_text, "PENALTY .*$")
  pre <- stringr::str_remove(kept$play_text, "PENALTY .*$")
  applies <- kept$play_type %in% c("rush", "pass_complete", "sack") & !kept$penalty_no_play &
    !(kept$turnover %in% TRUE & !(kept$downs_turnover %in% TRUE)) &
    !is.na(kept$penalized_team) & kept$penalized_team == kept$pos_team &
    !(kept$penalty_declined %in% TRUE) & !is.na(kept$yards_to_goal) & !is.na(kept$yards_gained)
  paren <- suppressWarnings(as.integer(stringr::str_match(
    pre, stringr::regex("\\bfor (?:no gain|loss of \\d+ yards?|\\d+ yards?(?: gain| loss)?) \\((-?\\d+)\\)", ignore_case = TRUE))[, 2]))
  sp <- penalty_spots(clause, kept$pos_team, text_team)
  start <- kept$yards_to_goal
  end <- start - kept$yards_gained
  # enforced from the snap ("from" = the snap spot): the foul was at or
  # behind the line, but where isn't printed, so the yards are left alone
  between <- !is.na(sp$from_ytg) & sp$from_ytg <= pmax(start, end) & sp$from_ytg >= pmin(start, end) &
    sp$from_ytg != start
  spot <- ifelse(between, start - sp$from_ytg, NA_integer_)
  # a foul past the line is enforced where it happened, so a positive (N)
  # on a penalty enforced from the snap contradicts itself ("for 0 yards
  # (6) to the LUT47 () ... from SIMP47", 6461784): not used
  paren[!is.na(paren) & paren > 0L & !is.na(sp$from_ytg) & !is.na(start) & sp$from_ytg == start] <- NA_integer_
  paren[!applies] <- NA_integer_
  spot[!applies] <- NA_integer_
  data.frame(paren = paren, spot = as.integer(spot),
             yards = as.integer(dplyr::coalesce(paren, spot, kept$yards_gained)))
}

#' @rdname spot_foul_detail
#' @keywords internal
spot_foul_yards <- function(kept, text_team) spot_foul_detail(kept, text_team)$yards
