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
})

# Message testing
# testthat::test_that("Messages work as desired", {
#   # None in function
# })

# # Output testing
# testthat::test_that("Outputs are as expected", {
#   # Skipping (for now)
# })
