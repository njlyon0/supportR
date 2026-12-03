# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-name_vec.R"))

# Error testing
testthat::test_that("Errors work as desired", {
  testthat::expect_error(supportR::name_vec(content = NULL, name = NULL))
  testthat::expect_error(supportR::name_vec(content = "x", name = NULL))
  testthat::expect_error(supportR::name_vec(content = NULL, name = "name 1"))
  testthat::expect_error(supportR::name_vec(content = "x", name = c("name 1", "name 2")))
})

# # Warning testing
# testthat::test_that("Warnings work as desired", {
#   # None in function
# })

# # Message testing
# testthat::test_that("Messages work as desired", {
#   # None in function
# })

# # Output testing
# testthat::test_that("Outputs are as expected", {
# Skipping (for now)
# })
