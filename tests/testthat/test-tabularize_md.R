# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-tabularize_md.R"))

# Error testing
testthat::test_that("Errors work as desired", {
  testthat::expect_error(supportR::tabularize_md(file = NULL))
  testthat::expect_error(supportR::tabularize_md(file = c("a.md", "b.md")))
  testthat::expect_error(supportR::tabularize_md(file = 10))
  testthat::expect_error(supportR::tabularize_md(file = "not_markdown.txt"))
})

# # Warning testing
# testthat::test_that("Warnings work as desired", {
#   # None in function
# })

# # Message testing
# testthat::test_that("Messages work as desired", {
#   # None in function
# })

# Output testing
testthat::test_that("Outputs are as expected", {

  # Necessary prep work
  # Write a small markdown file to a temporary location
  md_file <- tempfile(fileext = ".md")
  writeLines(text = c("# v1", "## Fixes", "- fixed bug (per #16)", "- docs", "",
    "# v2", "## Fixes", "- docs",
    "```r", "# Load data", "x <- 1", "```",
    "# v3", "- top content"), con = md_file)

  # Transform it into a table
  md_df <- supportR::tabularize_md(file = md_file)

  # Check class and columns
  testthat::expect_s3_class(md_df, "data.frame")
  testthat::expect_equal(names(md_df), c("level_1", "level_2", "text"))

  # A hashtag that is not at the start of a line should *not* make a heading
  testthat::expect_true("- fixed bug (per #16)" %in% md_df$text)

  # Repeated lines should be kept (only blank lines are removed)
  testthat::expect_equal(sum(md_df$text == "- docs"), 2)
  testthat::expect_equal(nrow(md_df), 8)

  # Lines inside of code blocks should be content (not headings)
  testthat::expect_true("# Load data" %in% md_df$text)
  testthat::expect_equal(md_df$level_1[md_df$text == "# Load data"], "v2")

  # Lower-level headings should not continue into a new higher-level section
  testthat::expect_equal(md_df$level_1[md_df$text == "- top content"], "v3")
  testthat::expect_true(is.na(md_df$level_2[md_df$text == "- top content"]))

  # Heading columns should be in level order even if a lower-level heading comes first
  writeLines(text = c("## Sub first", "- a", "# Main", "- b"), con = md_file)
  testthat::expect_equal(names(supportR::tabularize_md(file = md_file)), c("level_1", "level_2", "text"))

  # Clean up
  unlink(md_file)
})
