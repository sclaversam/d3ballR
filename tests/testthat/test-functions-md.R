# docs/functions.md lists every function in R/ (scripts/functions_md.R
# writes it). Runs only in the repository: docs/ isn't in the built package.

test_that("docs/functions.md lists every function in R/, and nothing else", {
  md <- test_path("..", "..", "docs", "functions.md")
  r_dir <- test_path("..", "..", "R")
  skip_if_not(file.exists(md) && dir.exists(r_dir), "not in the repository")
  in_r <- unlist(lapply(list.files(r_dir, pattern = "\\.R$", full.names = TRUE), function(f) {
    ex <- parse(f, keep.source = FALSE)
    vapply(ex, function(e) {
      if (is.call(e) && as.character(e[[1]]) %in% c("<-", "=") && is.symbol(e[[2]]) &&
          is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function"))) as.character(e[[2]]) else NA_character_
    }, character(1))
  }))
  in_r <- unique(in_r[!is.na(in_r)])
  in_md <- unique(sub("^### `(.*)\\(\\)`$", "\\1", grep("^### `.*\\(\\)`$", readLines(md), value = TRUE)))
  expect_equal(sort(setdiff(in_r, in_md)), character(), label = "functions missing from docs/functions.md (run scripts/functions_md.R)")
  expect_equal(sort(setdiff(in_md, in_r)), character(), label = "functions in docs/functions.md but not in R/ (run scripts/functions_md.R)")
})
