# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-count.R"))

# Error testing
testthat::test_that("Errors work as desired", {
  testthat::expect_error(supportR::count(vec = NULL))
  testthat::expect_error(supportR::count(vec = data.frame("x" = 1:5)))
})

# Warning testing
# testthat::test_that("Warnings work as desired", {
#   # No warnings in this function
#   testthat::expect_warning()
# })

# Message testing
# testthat::test_that("Messages work as desired", {
#   # No messages in this function
#   testthat::expect_message()
# })

# Output testing
testthat::test_that("Outputs are as expected", {
  
  # Make a testing vector
  test_vec <- c(1, 1, NA, "a", 1, "a", NA, "x")
  
  # Count occurrences
  occ_df <- supportR::count(vec = test_vec)
  
  # Check certain aspects of output
  testthat::expect_equal(nrow(occ_df), length(unique(test_vec)))
  testthat::expect_true(class(occ_df) == "data.frame")
})