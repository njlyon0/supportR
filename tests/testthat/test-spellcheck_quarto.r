# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-spellcheck_quarto.R"))

# Error testing
testthat::test_that("Errors work as desired", {
  testthat::expect_error(supportR::spellcheck_quarto(path = NULL, quiet = TRUE))
  testthat::expect_error(supportR::spellcheck_quarto(path = 10, quiet = TRUE))
  testthat::expect_error(supportR::spellcheck_quarto(path = c("x", "y"), quiet = TRUE))
})

# Warning testing
testthat::test_that("Warnings work as desired", {
  testthat::expect_warning(supportR::spellcheck_quarto(path = getwd(), quiet = "please"))
})

# Message testing
testthat::test_that("Messages work as desired", {

  # Necessary prep work
  # Make a temporary Quarto project with one file
  proj <- file.path(tempdir(), "spellcheck_msg_test")
  dir.create(path = proj, showWarnings = FALSE)
  writeLines(text = "Clean text only.", con = file.path(proj, "index.qmd"))

  # Actual message testing
  testthat::expect_message(supportR::spellcheck_quarto(path = proj, quiet = FALSE))

  # Clean up
  unlink(x = proj, recursive = TRUE)
})

# Output testing
testthat::test_that("Outputs are as expected", {

  check_df <- supportR::spellcheck_quarto(path = getwd(), quiet = TRUE)

  # Test various facets of output
  testthat::expect_true(class(check_df) == "data.frame")

  # Necessary prep work
  # Make a temporary Quarto project (that is not the working directory)
  proj <- file.path(tempdir(), "spellcheck_output_test")
  dir.create(path = file.path(proj, "sub"), recursive = TRUE, showWarnings = FALSE)
  dir.create(path = file.path(proj, "_skip"), showWarnings = FALSE)
  writeLines(text = c("# Title", "", "This has a tpyo here.", "", "Another tpyo on this line.", "",
    "And wrod plus mispeling."), con = file.path(proj, "index.qmd"))
  writeLines(text = "Clean text only.", con = file.path(proj, "sub", "clean.qmd"))
  writeLines(text = "Skipped badwurd.", con = file.path(proj, "_skip", "hidden.qmd"))
  writeLines(text = "Not quarto badwurd.", con = file.path(proj, "notes.qmd.bak"))

  # Check spelling in that project
  proj_df <- supportR::spellcheck_quarto(path = proj, quiet = TRUE)

  # Check columns
  testthat::expect_equal(names(proj_df), c("path", "file", "lines", "word"))

  # Typos found on multiple lines should be one row with lines separated by commas
  testthat::expect_equal(proj_df$lines[proj_df$word == "tpyo"], "3,5")
  testthat::expect_equal(sum(proj_df$word == "tpyo"), 1)

  # Typos on the same line should each be their own row
  testthat::expect_equal(proj_df$lines[proj_df$word == "wrod"], "7")
  testthat::expect_equal(proj_df$lines[proj_df$word == "mispeling"], "7")

  # Files without typos should say so
  testthat::expect_equal(proj_df$word[proj_df$file == "clean.qmd"], "No typos found!")

  # Files in folders starting with an underscore and non-Quarto files should not be checked
  testthat::expect_false("hidden.qmd" %in% proj_df$file)
  testthat::expect_false("notes.qmd.bak" %in% proj_df$file)
  testthat::expect_false("badwurd" %in% proj_df$word)

  # Clean up
  unlink(x = proj, recursive = TRUE)
})
