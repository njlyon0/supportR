# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-diff_check.R"))

# Error testing
testthat::test_that("Errors work as desired", {
  
   # Make two vectors
   vec1 <- c("x", "a", "b")
   vec2 <- c("y", "z", "a")
  
   # Inputs testing
   testthat::expect_error(supportR::diff_check(old = NULL, new = vec2, sort = TRUE, return = TRUE))
   testthat::expect_error(supportR::diff_check(old = vec1, new = NULL, sort = TRUE, return = TRUE))
   testthat::expect_error(supportR::diff_check(old = as.data.frame(vec1), new = vec2, sort = TRUE, return = TRUE))
   testthat::expect_error(supportR::diff_check(old = vec1, new = as.data.frame(vec2), sort = TRUE, return = TRUE))
})

# Warning testing
testthat::test_that("Warnings work as desired", {
  
  # Make two vectors
  vec1 <- c("x", "a", "b")
  vec2 <- c("y", "z", "a")
  
  # Expected warning contexts
  testthat::expect_warning(supportR::diff_check(old = vec1, new = vec2, sort = "true", return = TRUE))
  testthat::expect_warning(supportR::diff_check(old = vec1, new = vec2, sort = TRUE, return = "true"))
})

# Message testing
testthat::test_that("Messages work as desired", {

  # Make two vectors
  vec1 <- c("x", "a", "b")
  vec2 <- c("y", "z", "a")
  
  # Expected message contexts
  testthat::expect_message(supportR::diff_check(old = vec1, new = vec2, sort = FALSE, return = FALSE))
})

# Output testing
testthat::test_that("Outputs are as expected", {
  
  # Make two vectors
  vec1 <- c("x", "a", "b")
  vec2 <- c("y", "z", "a")
  
  # Compare
  diff_out <- supportR::diff_check(old = vec1, new = vec2, sort = FALSE, return = TRUE)
  
  # Expected outputs
  testthat::expect_equal(class(diff_out), "list")
})