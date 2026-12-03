# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-pcoa_ord.R"))

# Error testing
testthat::test_that("Errors work as desired", {

  # Necessary prep work
  # Use data from the vegan package
  utils::data("varespec", package = 'vegan')

  # Make some columns of known number of groups
  treatment <- c(rep.int("Trt1", (nrow(varespec)/4)),
                 rep.int("Trt2", (nrow(varespec)/4)),
                 rep.int("Trt3", (nrow(varespec)/4)),
                 rep.int("Trt4", (nrow(varespec)/4)))

  # Get a distance matrix from the data and perform PCoA
  dist <- vegan::vegdist(varespec, method = 'kulczynski')
  pcoa_mod <- ape::pcoa(dist)

  # Actual error testing
  testthat::expect_error(supportR::pcoa_ord(mod = NULL, groupcol = treatment))
  testthat::expect_error(supportR::pcoa_ord(mod = pcoa_mod, groupcol = NULL))
  testthat::expect_error(supportR::pcoa_ord(mod = pcoa_mod, groupcol = treatment, shapes = c(-1, 21, 22, 23)))
  testthat::expect_error(supportR::pcoa_ord(mod = pcoa_mod, groupcol = treatment, shapes = c(21, 22, 23, 26)))
})

# # Warning testing
# testthat::test_that("Warnings work as desired", {
# Skipping (for now)
# })

# # Message testing
# testthat::test_that("Messages work as desired", {
#   # None in function
# })

# # Output testing
# testthat::test_that("Outputs are as expected", {
# Skipping (for now; should just make a base plot)
# })
