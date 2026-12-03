# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-summary_table.R"))

# Error testing
testthat::test_that("Errors work as desired", {

  # Necessary prep work
  df <- data.frame("grp" = c("a", "a", "b", "b"), "resp" = c(1, 2, 3, 4), "chr" = letters[1:4])

  # Actual error testing
  testthat::expect_error(supportR::summary_table(data = NULL, groups = "grp", response = "resp"))
  testthat::expect_error(supportR::summary_table(data = as.matrix(df), groups = "grp", response = "resp"))
  testthat::expect_error(supportR::summary_table(data = df, groups = NULL, response = "resp"))
  testthat::expect_error(supportR::summary_table(data = df, groups = "not_a_column", response = "resp"))
  testthat::expect_error(supportR::summary_table(data = df, groups = "grp", response = NULL))
  testthat::expect_error(supportR::summary_table(data = df, groups = "grp", response = c("resp", "resp")))
  testthat::expect_error(supportR::summary_table(data = df, groups = "grp", response = "chr"))
})

# Warning testing
testthat::test_that("Warnings work as desired", {

  # Necessary prep work
  df <- data.frame("grp" = c("a", "a", "b", "b"), "resp" = c(1, 2, 3, 4))

  # Actual warning testing
  testthat::expect_warning(supportR::summary_table(data = df, groups = "grp", response = "resp", drop_na = "yes"))
  testthat::expect_warning(supportR::summary_table(data = df, groups = "grp", response = "resp", round_digits = "two"))
})

# # Message testing
# testthat::test_that("Messages work as desired", {
#   # None in function
# })

# Output testing
testthat::test_that("Outputs are as expected", {

  # Necessary prep work
  df <- data.frame("grp" = c("a", "a", "a", "a", "b", "b", NA),
    "resp" = c(1, 2, NA, NA, 3, 5, 10))

  # Make the summary table
  sum_df <- supportR::summary_table(data = df, groups = "grp", response = "resp")

  # Check class and columns
  testthat::expect_s3_class(sum_df, "data.frame")
  testthat::expect_equal(names(sum_df), c("grp", "mean", "std_dev", "sample_size", "std_error"))

  # Sample size should *not* count NAs in the response
  testthat::expect_equal(sum_df$sample_size[sum_df$grp %in% "a"], 2)
  testthat::expect_equal(sum_df$sample_size[sum_df$grp %in% "b"], 2)

  # Standard error should use that sample size
  testthat::expect_equal(sum_df$std_error[sum_df$grp %in% "a"], round(stats::sd(c(1, 2)) / sqrt(2), digits = 2))

  # NA groups are kept by default but dropped when 'drop_na = TRUE'
  testthat::expect_equal(nrow(sum_df), 3)
  testthat::expect_equal(nrow(supportR::summary_table(data = df, groups = "grp", response = "resp", drop_na = TRUE)), 2)

  # The function should not change global options
  opt_before <- getOption("dplyr.summarise.inform")
  supportR::summary_table(data = df, groups = "grp", response = "resp")
  testthat::expect_identical(getOption("dplyr.summarise.inform"), opt_before)
})
