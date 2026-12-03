# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-github_ls.R"))

# Error testing
testthat::test_that("Errors work as desired", {
  testthat::expect_error(supportR::github_ls(repo = NULL, quiet = TRUE))
  testthat::expect_error(supportR::github_ls(repo = "https://gitlab.com/user/repo", quiet = TRUE))
})

# # Warning testing
# testthat::test_that("Warnings work as desired", {
#   # Skipping (for now)
# })

# # Message testing
# testthat::test_that("Messages work as desired", {
#   # Skipping (for now)
# })

# Output testing
testthat::test_that("Outputs are as expected", {

  # Necessary prep work
  # Make a fake repository with two folders that have the same name ("data" and "raw/data")
  ## "raw" is listed before "data" so "raw/data" is found before the top-level "data" is listed
  fake_repo <- list(
    "top" = data.frame("name" = c("raw", "data"), "type" = c("dir", "dir")),
    "raw" = data.frame("name" = c("data"), "type" = c("dir")),
    "data" = data.frame("name" = c("a.csv"), "type" = c("file")),
    "raw/data" = data.frame("name" = c("b.csv"), "type" = c("file")))

  # Replace the GitHub API query with the fake repository (no internet needed)
  testthat::local_mocked_bindings(github_ls_single = function(repo = NULL, folder = NULL){
    if(is.null(folder) == TRUE){
      return(fake_repo[["top"]])
    } else {
      return(fake_repo[[folder]])
    }
  })

  # List the fake repository
  ls_out <- supportR::github_ls(repo = "https://github.com/user/repo", quiet = TRUE)

  # Check class and columns
  testthat::expect_s3_class(ls_out, "data.frame")
  testthat::expect_equal(names(ls_out), c("name", "type", "path"))

  # Contents of *both* folders named "data" should be listed
  testthat::expect_true("a.csv" %in% ls_out$name)
  testthat::expect_true("b.csv" %in% ls_out$name)
  testthat::expect_equal(ls_out$path[ls_out$name == "b.csv"], "./raw/data")
  testthat::expect_equal(nrow(ls_out), 5)
})
