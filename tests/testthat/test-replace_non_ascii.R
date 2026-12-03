# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-replace_non_ascii.R"))

# Error testing
testthat::test_that("Errors work as desired", {
  testthat::expect_error(supportR::replace_non_ascii(x = NULL, include_letters = FALSE))
  testthat::expect_error(supportR::replace_non_ascii(x = 10, include_letters = FALSE))
})

# Warning testing
testthat::test_that("Warnings work as desired", {
  testthat::expect_warning(supportR::replace_non_ascii(x = "aaa", include_letters = "false"))

  # Characters without a replacement should give a warning (with and without letters in the input)
  ## u2603 is a snowman and u00E9 is an e with an accent
  testthat::expect_warning(supportR::replace_non_ascii(x = "\u2603 snowman", include_letters = FALSE),
    regexp = "\\\\u2603")
  testthat::expect_warning(supportR::replace_non_ascii(x = "\u00E9 \u2603", include_letters = FALSE),
    regexp = "\\\\u2603")
  testthat::expect_warning(supportR::replace_non_ascii(x = "\u2603 snowman", include_letters = TRUE),
    regexp = "\\\\u2603")

  # Letters should *not* give a warning when they are not supposed to be replaced
  testthat::expect_no_warning(supportR::replace_non_ascii(x = "\u00E9", include_letters = FALSE))
  testthat::expect_no_warning(supportR::replace_non_ascii(x = c("caf\u00E9", NA), include_letters = FALSE))

  # The warning should only include the character(s) without a replacement
  testthat::expect_warning(supportR::replace_non_ascii(x = "\u00E9 \u2603", include_letters = FALSE),
    regexp = "characters: '\u2603'\n")
})

# Message testing
# testthat::test_that("Messages work as desired", {
#   # None in function
# })

# # Output testing
# testthat::test_that("Outputs are as expected", {
#   # Skipping (for now)
# })
