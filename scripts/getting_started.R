# Make docs/getting_started.md (code and its output) from
# docs/getting_started.Rmd.
#
#   Rscript scripts/getting_started.R
#
# Runs the examples on the released data (load_d3_pbp() downloads it once),
# with the package code in this repository. Rerun after the release
# changes. knitr::knit() writes Markdown directly, so pandoc isn't needed.

pkgload::load_all(quiet = TRUE)
knitr::knit(file.path("docs", "getting_started.Rmd"), file.path("docs", "getting_started.md"), quiet = TRUE)
md <- readLines(file.path("docs", "getting_started.md"))
# the YAML header is for RStudio's Knit button; on GitHub the title is the heading
end <- which(md == "---")[2]
md <- c("# Getting started with d3ballR", md[(end + 1):length(md)])
writeLines(md, file.path("docs", "getting_started.md"))
cat("docs/getting_started.md:", length(md), "lines\n")
