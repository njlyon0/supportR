# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-date_format_guess.R"))

# Error testing
testthat::test_that("Errors work as desired", {

  # Necessary prep work
  my_df <- data.frame("who" = c("A", "B"), "dates" = c("2021/2/02", "10-31-1901"), "num" = 1:2)

  # Actual error testing
  testthat::expect_error(supportR::date_format_guess(data = NULL, date_col = "dates", group_col = "who"))
  testthat::expect_error(supportR::date_format_guess(data = my_df, date_col = NULL, group_col = "who"))
  testthat::expect_error(supportR::date_format_guess(data = my_df, date_col = "num", group_col = "who"))
  testthat::expect_error(supportR::date_format_guess(data = my_df, date_col = "dates", groups = TRUE, group_col = NULL))
  testthat::expect_error(supportR::date_format_guess(data = my_df, date_col = "dates", group_col = "num"))
  testthat::expect_error(supportR::date_format_guess(data = my_df, date_col = "dates", group_col = "who", return = "list"))
})

# Warning testing
testthat::test_that("Warnings work as desired", {

  # Necessary prep work
  my_df <- data.frame("who" = c("A", "B"), "dates" = c("2021/2/02", "10-31-1901"))

  # Actual warning testing
  testthat::expect_warning(supportR::date_format_guess(data = my_df, date_col = "dates", groups = "yes", quiet = TRUE))
  testthat::expect_warning(supportR::date_format_guess(data = my_df, date_col = "dates", group_col = "who", quiet = "yes"))
})

# Message testing
testthat::test_that("Messages work as desired", {

  # Necessary prep work
  my_df <- data.frame("who" = c("A", "B"), "dates" = c("2021/2/02", "10-31-1901"))

  # Actual message testing
  testthat::expect_message(supportR::date_format_guess(data = my_df, date_col = "dates", groups = FALSE))
  testthat::expect_message(supportR::date_format_guess(data = my_df, date_col = "dates", group_col = "who"))
})

# Output testing
testthat::test_that("Outputs are as expected", {

  # Necessary prep work
  my_df <- data.frame("who" = c("A", "B", "B", "B", "C", "D", "E", "F", "G"),
    "dates" = c("2022.13.08", "2021/2/02", "2021/2/03", "2021/2/04",
      "1899/1/15", "10-31-1901", "26/11/1901", "08.11.2004", "6/10/02"))

  # Check output type for each 'return' option
  df_out <- supportR::date_format_guess(data = my_df, date_col = "dates", group_col = "who", quiet = TRUE)
  vec_out <- supportR::date_format_guess(data = my_df, date_col = "dates", group_col = "who",
    return = "vector", quiet = TRUE)
  testthat::expect_s3_class(df_out, "data.frame")
  testthat::expect_equal(names(df_out), c("who", "dates", "format_guess"))
  testthat::expect_type(vec_out, "character")

  # Check the guesses themselves
  testthat::expect_equal(vec_out, c("year/day/month", "year/month/day", "year/month/day",
    "year/month/day", "year/month/day", "month/day/year", "day/month/year",
    "FORMAT UNCERTAIN", "FORMAT UNCERTAIN"))

  # Dates that don't match any frequency rule should still get a guess (not "NA/year")
  ## Same day in different months within one group
  same_day <- data.frame("who" = c("A", "A"), "dates" = c("13/05/2020", "13/06/2020"))
  testthat::expect_equal(supportR::date_format_guess(data = same_day, date_col = "dates",
    group_col = "who", return = "vector", quiet = TRUE), c("day/month/year", "day/month/year"))

  # Dates without a 4-digit year should not get a year position from other rows
  no_year <- data.frame("dates" = c("13/10/02", "2020/05/14"))
  testthat::expect_equal(supportR::date_format_guess(data = no_year, date_col = "dates",
    groups = FALSE, return = "vector", quiet = TRUE), c("day/month", "year/month/day"))

  # No guess should ever contain "NA"
  testthat::expect_false(any(grepl(pattern = "NA", x = vec_out)))
})
