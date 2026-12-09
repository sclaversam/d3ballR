# Make README.md (examples with their output) from README.Rmd.
#
#   Rscript scripts/render_readme.R
#
# Runs the examples on the released data with the package code in this
# repository. Rerun after editing README.Rmd or re-releasing the data.
# knitr::knit() writes Markdown directly, so pandoc isn't needed.

pkgload::load_all(quiet = TRUE)
knitr::knit("README.Rmd", "README.md", quiet = TRUE)
md <- readLines("README.md")
# drop the YAML header (for RStudio's Knit button) and the blank lines
# knitr leaves where the setup chunk was
end <- which(md == "---")[2]
md <- md[(end + 1):length(md)]
md <- md[cumsum(nzchar(md)) > 0]
writeLines(md, "README.md")
cat("README.md:", length(md), "lines\n")
