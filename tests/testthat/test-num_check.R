# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-num_check.R"))

# Error testing
testthat::test_that("Errors work as desired", {
  
  # Make a dataframe to test the function
  fish <- data.frame("species" = c("salmon", "bass", "halibut", "eel"), 
                     "count" = c(1, "14x", "_23", 12), 
                     "num_col2" = c("a", "2", "4", "0"), 
                     "third_count" = c(NA, "Y", "typo", "2"))
  
  # Inputs checking
  testthat::expect_error(supportR::num_check(data = NULL, col = "count"))
  testthat::expect_error(supportR::num_check(data = fish, col = NULL))
  testthat::expect_error(supportR::num_check(data = as.matrix(fish), col = "count"))

  # Factor columns should return an error (by name or by number)
  fish_fct <- fish
  fish_fct$count <- as.factor(fish_fct$count)
  testthat::expect_error(supportR::num_check(data = fish_fct, col = c("num_col2", "count")))
  testthat::expect_error(supportR::num_check(data = fish_fct, col = 2))
})

# # Warning testing
# testthat::test_that("Warnings work as desired", {
#   # No warnings in this function
#   testthat::expect_warning()
# })

# Message testing
testthat::test_that("Messages work as desired", {
  
  # Make a dataframe to test the function
  fish <- data.frame("species" = c("salmon", "bass", "halibut", "eel"), 
                     "count" = c(1, "14x", "_23", 12), 
                     "num_col2" = c("a", "2", "4", "0"), 
                     "third_count" = c(NA, "Y", "typo", "2"))
  
  # Primary output is the message produced my malformed entries
  testthat::expect_message(supportR::num_check(data = fish, col = c("count")))
})

# Output testing
testthat::test_that("Outputs are as expected", {
  
  # Make a dataframe to test the function
  fish <- data.frame("species" = c("salmon", "bass", "halibut", "eel"), 
                     "count" = c(1, "14x", "_23", 12), 
                     "num_col2" = c("a", "2", "4", "0"), 
                     "third_count" = c(NA, "Y", "typo", "2"))
  
  # Identify malformed entries
  bad_values <- suppressMessages(supportR::num_check(data = fish, col = c("count", "num_col2", "third_count")))
  
  # Output testing
  testthat::expect_equal(class(bad_values), "list")
})
