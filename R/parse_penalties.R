#' Detect penalties that nullified the snap
#'
#' `penalty_no_play` is TRUE when the play text says "NO PLAY", or the row is
#' a dead-ball penalty with no snap at all (its text starts with "PENALTY";
#' e.g. a false start in the StatCrew format that doesn't print "NO PLAY").
#' Decided from the text alone, never from the classifier's `row_type`
#' label.
#'
#' @param play_text Character vector.
#' @return Logical vector.
#' @keywords internal
is_no_play <- function(play_text) {
  stringr::str_detect(play_text, stringr::regex("\\bno play\\b", ignore_case = TRUE)) |
    stringr::str_detect(play_text, "^PENALTY ")
}

#' Split a play's penalty clause into individual infractions
#'
#' One "PENALTY" clause can hold several infractions
#' ("PENALTY CMU Holding declined CMU Running Into The Kicker (...) 5 yards
#' from UCHI47 to CMU48"). Each infraction is a team token, a name, an
#' optional (player), then one of: "N yard(s) from X to Y", "N yard(s) to
#' the X", "declined", "off-setting"/"offsetting", or nothing but ", 1ST
#' DOWN" (a foul with no yardage printed, e.g. "PENALTY FMC Pass
#' Interference, 1ST DOWN. NO PLAY."; accepted, 0 yards). Team tokens match
#' case-sensitively so a lower-case word in a name can't pass as one.
#' Enforcement yards come
#' only from "N yard(s) from/to", never from the play's "for N yards"
#' (convention 5).
#'
#' The team code is followed by a space, or (in some host files) by the
#' infraction name with no space ("PENALTY CCHolding 10 yards ...",
#' "MCUNR: Unnecessary Roughness"). The clause is cut at each team code;
#' when an infraction is followed by a declined one that carries the
#' enforcement yards ("BEL Roughing The Passer BEL Offside declined 15
#' yards from ..."), the yards belong to the first.
#'
#' @param clause Character vector: text from the first "PENALTY" onward.
#' @param tokens The game's play-text team tokens (names of
#'   [infer_text_team()]'s output).
#' @return A list, one data frame per element of `clause`, with columns
#'   `token`, `yards` (integer), `status` ("accepted", "declined",
#'   "offsetting"), `shared` (TRUE for two teams' infractions printed with
#'   one ending; their `yards` is the ending's total, or 0). A lone
#'   infraction with no ending is accepted with `yards` NA.
#' @keywords internal
split_infractions <- function(clause, tokens) {
  # where an infraction starts: a team code, then a space (not a yard
  # number: "from EC 28") or, in some files, the infraction name glued on
  # ("PENALTY MCHolding", "GUIllegal", "MCUNR: Unnecessary Roughness")
  # ("12 men on the field" is a foul name, "EC 28" a yard line)
  start_pat <- paste0("\\b", token_regex(tokens), "(?:(?= (?!\\d{1,2}\\b(?! men)))|(?=[A-Z][a-z])|(?=[A-Z]{2,4}:))")
  yard_pat <- "(\\d+) yards? (?:from|to)"
  empty <- data.frame(token = character(), yards = integer(), status = character(), shared = logical())
  lapply(clause, function(cl) {
    if (is.na(cl)) return(empty)
    loc <- stringr::str_locate_all(cl, start_pat)[[1]]
    if (!nrow(loc)) return(empty)
    tok <- stringr::str_sub(cl, loc[, 1], loc[, 2])
    ends <- c(loc[-1, 1] - 1L, nchar(cl))
    chunk <- stringr::str_sub(cl, loc[, 1], ends)
    yards <- suppressWarnings(as.integer(stringr::str_match(chunk, yard_pat)[, 2]))
    declined <- stringr::str_detect(chunk, stringr::regex("declined", ignore_case = TRUE))
    offsetting <- stringr::str_detect(chunk, stringr::regex("off-?setting", ignore_case = TRUE))
    first_down <- stringr::str_detect(chunk, ", 1ST DOWN")
    status <- ifelse(declined, "declined", ifelse(offsetting, "offsetting", "accepted"))
    # "A Roughing The Passer B Offside declined 15 yards from ...": the
    # yards printed after a declined infraction are the accepted one's
    # before it, which has no ending of its own (6461520)
    # Any other infraction with no ending of its own runs on to the next
    # ending. The same team's ("A Holding A UNS 25 yards ...") is one
    # infraction, 25 yards; another team's ("A Holding B UNS 25 yards ...")
    # shares the ending: both are kept, marked `shared`.
    pending <- status == "accepted" & is.na(yards) & !first_down
    drop <- rep(FALSE, length(chunk))
    shared <- rep(FALSE, length(chunk))
    for (k in seq_along(chunk)[-1]) {
      j <- k - 1L
      while (j >= 1L && drop[j]) j <- j - 1L
      if (j < 1L || !pending[j]) next
      if (status[k] == "declined" && !is.na(yards[k])) {
        yards[j] <- yards[k]
        yards[k] <- NA_integer_
      } else if (tok[j] != tok[k]) {
        # another team's infraction: both fouls share the ending ("CUA
        # Holding F&M UNS 25 yards from CUA31 to CUA36": the 25 is the two
        # added up). Both are kept; parse_penalties() reads the yards off
        # the spots
        status[j] <- status[k]
        first_down[j] <- first_down[k]
        pending[j] <- FALSE
        shared[c(j, k)] <- TRUE
      } else {
        yards[j] <- yards[k]
        status[j] <- status[k]
        first_down[j] <- first_down[k]
        pending[j] <- pending[k]
        drop[k] <- TRUE
      }
      if (!pending[j]) pending[j] <- FALSE
    }
    # an infraction needs an ending: yards, declined, offsetting, or a bare
    # ", 1ST DOWN" (accepted, 0 yards), or one shared with the next team's;
    # anything else isn't one
    # A clause that is a single infraction with no ending at all ("PENALTY
    # SFU Intentional Grounding (Whitfield Jr.,Nick).", "PENALTY TLU Illegal
    # Touch-Pass (Camarillo,Caleb). NO PLAY.") is that team's foul with its
    # yards not printed: kept, yards NA. Also one team's several with no
    # ending ("PENALTY BW Personal Foul (Speedy,Bronson) BW UNS:
    # Unsportsmanlike Conduct.", 6461468), merged into one as above. Only
    # when nothing in the clause has an ending: a trailing code after one
    # that does ("15 yards ..., 1ST DOWN TAS.") isn't a foul.
    lone <- pending & !drop & length(unique(tok)) == 1L & all(is.na(yards)) &
      all(status == "accepted") & !any(first_down)
    keep <- !drop & (!is.na(yards) | status != "accepted" | first_down | shared | lone)
    yards[status == "accepted" & is.na(yards) & !lone] <- 0L
    data.frame(token = tok, yards = yards, status = status, shared = shared)[keep, , drop = FALSE]
  })
}

#' Where a penalty was enforced from and where it left the ball
#'
#' Reads "N yard(s) from X to Y" in a penalty clause: the first "from" spot
#' (the enforcement spot) and the last "to" spot (where the ball ends up),
#' as yards to the goal of `pos_team`. "the 50" counts as 50. NA when the
#' clause doesn't print both (some host files write "10 yards to the
#' CMU42" with no "from").
#'
#' @param clause Penalty clause (text from the first "PENALTY" on), or NA.
#' @param pos_team Offense of each row.
#' @param text_team Output of [infer_text_team()].
#' @return A data frame with integer columns `from_ytg`, `to_ytg`.
#' @keywords internal
penalty_spots <- function(clause, pos_team, text_team) {
  tok <- token_regex(names(text_team))
  spot <- paste0("(?:the )?(?:", tok, " ?(\\d{1,2})|50(?: yard ?line)?)")
  pat <- paste0("\\d+ yards? from ", spot, " to ", spot)
  m <- stringr::str_match_all(dplyr::coalesce(clause, ""), pat)
  ytg <- function(t, n, team) {
    if (is.na(t)) return(50L)
    n <- as.integer(n)
    if (identical(unname(text_team[t]), team)) 100L - n else n
  }
  out <- data.frame(from_ytg = rep(NA_integer_, length(clause)), to_ytg = NA_integer_)
  for (i in which(lengths(m) > 0)) {
    x <- m[[i]]
    if (!nrow(x) || is.na(pos_team[i])) next
    out$from_ytg[i] <- ytg(x[1, 2], x[1, 3], pos_team[i])
    out$to_ytg[i] <- ytg(x[nrow(x), 4], x[nrow(x), 5], pos_team[i])
  }
  out
}

#' Populate the penalty columns
#'
#' Sets `penalty_flag`, `penalty_yards_signed`, `penalized_team`,
#' `penalty_no_play`, `penalty_declined`, `penalty_play_text` per conventions 1-5
#' in `docs/schema.md` (Key conventions).
#'
#' - `penalty_flag`: text mentions a penalty (any case).
#' - `penalty_play_text`: the raw clause from the first upper-case "PENALTY"
#'   onward (so "TOUCHDOWN nullified by penalty" isn't mistaken for the
#'   clause start). NA if none.
#' - `penalized_team`: team name of the accepted infraction(s); for an
#'   offsetting or two-team row, both names joined by "; ". If every
#'   infraction was declined, the declined team.
#' - `penalty_yards_signed`: sum of the accepted infractions' yards, each
#'   positive if the defense (`def_pos_team`) was flagged and negative if the
#'   offense (`pos_team`) was. Offsetting -> 0. All declined -> NA. When
#'   both teams' fouls stand and the clause prints the ball's move ("CUA
#'   Holding F&M UNS 25 yards from CUA31 to CUA36", where 25 is the two
#'   added up), it is that move from the spots, from `pos_team`'s side
#'   (+5 here); see [penalty_spots()]. On a
#'   kickoff `pos_team` is the receiving team, so a positive value means the
#'   kicking team was flagged.
#' - `penalty_declined`: TRUE when there are infractions and every one was
#'   declined. A row with one declined and one accepted infraction is FALSE,
#'   and the accepted one supplies the yards.
#' - `penalty_no_play`: see [is_no_play()].
#'
#' @param df Kept rows with `play_text`, `pos_team`, `def_pos_team`.
#' @param text_team Output of [infer_text_team()].
#' @return `df` with the six penalty columns set.
#' @keywords internal
parse_penalties <- function(df, text_team) {
  txt <- df$play_text
  flag <- stringr::str_detect(txt, stringr::regex("penalty", ignore_case = TRUE))
  clause <- stringr::str_extract(txt, "PENALTY .*$")
  inf <- split_infractions(clause, names(text_team))
  spots <- penalty_spots(clause, df$pos_team, text_team)

  n <- nrow(df)
  yards <- rep(NA_integer_, n)
  team <- rep(NA_character_, n)
  declined <- rep(NA, n)
  for (i in seq_len(n)) {
    x <- inf[[i]]
    if (!nrow(x)) next
    x$team <- unname(text_team[x$token])
    acc <- x[x$status == "accepted", ]
    off <- x[x$status == "offsetting", ]
    declined[i] <- all(x$status == "declined")
    both <- x[x$status != "declined", ]
    moved <- spots$from_ytg[i] - spots$to_ytg[i]
    if (length(unique(both$team)) > 1 && !is.na(moved) && (any(both$shared) || moved != 0L)) {
      # both teams' fouls with one printed ending, or offsetting fouls plus
      # an enforced one: the printed yards can be a sum, the spots are
      # where the ball went
      team[i] <- paste(unique(both$team), collapse = "; ")
      yards[i] <- as.integer(moved)
    } else if (nrow(off)) {
      team[i] <- paste(unique(off$team), collapse = "; ")
      yards[i] <- 0L
    } else if (nrow(acc)) {
      team[i] <- paste(unique(acc$team), collapse = "; ")
      sign <- ifelse(acc$team == df$def_pos_team[i], 1L,
                     ifelse(acc$team == df$pos_team[i], -1L, NA_integer_))
      yards[i] <- as.integer(sum(sign * acc$yards))
    } else {
      team[i] <- paste(unique(x$team), collapse = "; ")
    }
  }

  df$penalty_flag <- flag
  df$penalty_yards_signed <- yards
  df$penalized_team <- team
  df$penalty_no_play <- is_no_play(txt)
  df$penalty_declined <- ifelse(flag, declined %in% TRUE, NA)
  # d3ballR's own labels ("[d3ballR: ...]") aren't part of the penalty
  df$penalty_play_text <- stringr::str_trim(stringr::str_remove(clause, "\\s*\\[d3ballR:[^]]*\\]\\s*$"))
  df
}

#' Penalty yards on an incomplete pass, from the snap
#'
#' On an incomplete pass `yards_gained` is 0, so to keep `yards_gained` +
#' `penalty_yards_signed` equal to the ball's move, the penalty is measured
#' from the snap to the spot it left the ball (the "to" in "N yards from X
#' to Y", see [penalty_spots()]). That is the printed N when the penalty
#' was enforced from the snap; it differs when it was enforced elsewhere.
#' "pass incomplete ... PENALTY KZO Illegal Forward Pass 5 yards from ADR40
#' to ADR45" from the ADR41 is -4: the pass was thrown a yard behind the
#' line (6461637). Applied to incomplete passes with an accepted penalty
#' and both spots printed, not wiped out ("NO PLAY").
#'
#' @param kept Kept rows with `play_text`, `play_type`, `penalty_no_play`,
#'   `penalty_declined`, `penalty_yards_signed`, `pos_team`, `yards_to_goal`.
#' @param text_team Output of [infer_text_team()].
#' @return Integer vector, the corrected `penalty_yards_signed`.
#' @keywords internal
incomplete_pass_penalty_yards <- function(kept, text_team) {
  sp <- penalty_spots(stringr::str_extract(kept$play_text, "PENALTY .*$"), kept$pos_team, text_team)
  use <- kept$play_type %in% "pass_incomplete" & !kept$penalty_no_play & !(kept$penalty_declined %in% TRUE) &
    !is.na(kept$penalty_yards_signed) & !is.na(kept$yards_to_goal) & !is.na(sp$from_ytg) & !is.na(sp$to_ytg)
  out <- kept$penalty_yards_signed
  out[use] <- kept$yards_to_goal[use] - sp$to_ytg[use]
  as.integer(out)
}

#' Intentional grounding's yards, from the next snap
#'
#' Intentional grounding is loss of down at the spot of the pass, so the
#' ball goes back to where the passer threw from. StatCrew prints no
#' yardage ("PENALTY SFU Intentional Grounding (Whitfield Jr.,Nick)."), so
#' `penalty_yards_signed` would be NA. The next snap shows the spot: "3rd
#' and 5 at BUF8" then "4th and 18 at BUF21" is -13, less any yards the
#' play itself has (a scorer who writes "sacked for loss of 7 yards ...
#' PENALTY ... Intentional Grounding" has the loss in the sack, so the
#' penalty is 0). It is used only when
#' the next snap agrees on everything else: the same offense, the next
#' down, and a distance that grew by the same yards; and the ball didn't
#' move forward (or less than the play's own yards). Otherwise it stays NA.
#'
#' @param kept Kept rows with `play_text`, `penalty_no_play`,
#'   `penalty_declined`, `penalty_yards_signed`, `pos_team`, `down`,
#'   `distance`, `yards_to_goal`, `yards_gained`.
#' @param nxt Index of each row's next snap ([next_snap_index()]).
#' @return Integer vector, the corrected `penalty_yards_signed`.
#' @keywords internal
grounding_yards <- function(kept, nxt) {
  g <- which(stringr::str_detect(dplyr::coalesce(kept$play_text, ""), stringr::regex("PENALTY .*intentional grounding", ignore_case = TRUE)) &
               !kept$penalty_no_play & !(kept$penalty_declined %in% TRUE) & is.na(kept$penalty_yards_signed) & !is.na(nxt))
  out <- kept$penalty_yards_signed
  for (i in g) {
    j <- nxt[i]
    lost <- kept$yards_to_goal[j] - kept$yards_to_goal[i]
    # what the play's own yards don't account for: all of it on an
    # incomplete pass, nothing on "sacked for loss of 7 yards ... PENALTY
    # Intentional Grounding" (the sack already has the 7)
    pen <- -lost - dplyr::coalesce(kept$yards_gained[i], 0L)
    if (identical(kept$pos_team[j], kept$pos_team[i]) && !is.na(lost) && lost >= 0L && pen <= 0L &&
        kept$down[j] %in% (kept$down[i] + 1L) && kept$distance[j] %in% (kept$distance[i] + lost)) {
      out[i] <- as.integer(pen)
    }
  }
  as.integer(out)
}
