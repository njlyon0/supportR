# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-safe_rename.R"))

# Error testing
testthat::test_that("Errors work as desired", {

  # Necessary prep work
  df <- data.frame("first" = 1:3, "middle" = 4:6, "second" = 7:9)

  # Actual error testing
  testthat::expect_error(supportR::safe_rename(data = NULL, bad_names = "first", good_names = "one"))
  testthat::expect_error(supportR::safe_rename(data = df, bad_names = NULL, good_names = "one"))
  testthat::expect_error(supportR::safe_rename(data = df, bad_names = "not_a_column", good_names = "one"))
  testthat::expect_error(supportR::safe_rename(data = df, bad_names = "first", good_names = NULL))
  testthat::expect_error(supportR::safe_rename(data = df, bad_names = "first", good_names = c("one", "two")))
  testthat::expect_error(supportR::safe_rename(data = df, bad_names = c("first", "first"), good_names = c("one", "two")))
  testthat::expect_error(supportR::safe_rename(data = df, bad_names = "first", good_names = "second"))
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
  df <- data.frame("first" = 1:3, "middle" = 4:6, "second" = 7:9)

  # Order of the bad names should not matter
  testthat::expect_equal(names(supportR::safe_rename(data = df, bad_names = c("second", "middle"),
    good_names = c("third", "second"))), c("first", "second", "third"))
  testthat::expect_equal(names(supportR::safe_rename(data = df, bad_names = c("middle", "second"),
    good_names = c("second", "third"))), c("first", "second", "third"))

  # Column contents should stay with their (renamed) column
  renamed_df <- supportR::safe_rename(data = df, bad_names = c("middle", "second"),
    good_names = c("second", "third"))
  testthat::expect_equal(renamed_df$second, 4:6)
  testthat::expect_equal(renamed_df$third, 7:9)

  # Swapping two names should work
  testthat::expect_equal(names(supportR::safe_rename(data = df, bad_names = c("first", "second"),
    good_names = c("second", "first"))), c("second", "middle", "first"))
})
