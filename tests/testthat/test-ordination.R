# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-ordination.R"))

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
  
  # And combine them into a single data object
  data <- cbind(treatment, varespec)
  str(data)
  
  # Get a distance matrix from the data
  dist <- vegan::vegdist(varespec, method = 'kulczynski')
  
  # Perform PCoA / NMS
  pcoa_mod <- ape::pcoa(dist)
  nms_mod <- vegan::metaMDS(data[-1], autotransform = FALSE, expand = FALSE, k = 2, try = 50)
  
  # Actual error testing
  testthat::expect_error(supportR::ordination(mod = NULL, grps = 1:5))
  testthat::expect_error(supportR::ordination(mod = nms_mod, grps = NULL))
  testthat::expect_error(supportR::ordination(mod = pcoa_mod, grps = as.data.frame(1:5)))
  testthat::expect_error(supportR::ordination(mod = pcoa_mod, grps = unique(data$treatment)))
  testthat::expect_error(supportR::ordination(mod = pcoa_mod, grps = rep(x = letters[1:11], length.out = nrow(varespec))))

  # Factor groups should *not* return an error
  testthat::expect_no_error(supportR::ordination(mod = pcoa_mod, grps = as.factor(data$treatment)))
})

# Warning testing
testthat::test_that("Warnings work as desired", {
  
  # Necessary prep work
  # Use data from the vegan package
  utils::data("varespec", package = 'vegan')
  
  # Make some columns of known number of groups
  treatment <- c(rep.int("Trt1", (nrow(varespec)/4)),
                 rep.int("Trt2", (nrow(varespec)/4)),
                 rep.int("Trt3", (nrow(varespec)/4)),
                 rep.int("Trt4", (nrow(varespec)/4)))
  
  # And combine them into a single data object
  data <- cbind(treatment, varespec)
  str(data)
  
  # Get a distance matrix from the data
  dist <- vegan::vegdist(varespec, method = 'kulczynski')
  
  # Perform PCoA / NMS
  pcoa_mod <- ape::pcoa(dist)
  nms_mod <- vegan::metaMDS(data[-1], autotransform = FALSE, expand = FALSE, k = 2, try = 50)
  
  # Actual warning testing
  testthat::expect_warning(supportR::ordination(mod = nms_mod, grps = data$treatment, bad_arg = 555))
})

# Message testing
# testthat::test_that("Messages work as desired", {
#   # No messages in function
# })

# Output testing
testthat::test_that("Outputs are as expected", {

  # Necessary prep work
  # Define default colors
  default_cols <- c('#41b6c4', '#c51b7d', '#7fbc41', '#d73027', '#4575b4',
    '#e08214', '#8073ac', '#f1b6da', '#b8e186', '#8c96c6')

  # Identify aesthetics for groups that are *not* in alphabetical order
  unsorted_aes <- supportR:::ordination_aes(grp_names = c("b", "a", "c"), bonus_args = list())

  # Colors should follow the group name (not the position)
  testthat::expect_equal(unname(unsorted_aes$line_cols[c("a", "b", "c")]), default_cols[c(2, 1, 3)])
  testthat::expect_equal(unname(unsorted_aes$pt_cols[c("a", "b", "c")]), default_cols[c(2, 1, 3)])

  # Too few user-supplied values should be re-used (not filled with NA)
  col_aes <- supportR:::ordination_aes(grp_names = c("w", "x", "y", "z"), bonus_args = list(col = "black"))
  testthat::expect_equal(unname(col_aes$line_cols), rep(x = "black", times = 4))
  bg_aes <- supportR:::ordination_aes(grp_names = c("w", "x", "y", "z"), bonus_args = list(bg = c("red", "blue")))
  testthat::expect_equal(unname(bg_aes$pt_cols), c("red", "blue", "red", "blue"))
  pch_aes <- supportR:::ordination_aes(grp_names = c("x", "y", "z"), bonus_args = list(pch = 21))
  testthat::expect_equal(unname(pch_aes$shapes), rep(x = 21, times = 3))

  # User-supplied aesthetics should be removed from the other arguments
  testthat::expect_equal(names(bg_aes$bonus_args), character(0))
})

# Argument scoping testing
testthat::test_that("Arguments defined inside another function are found", {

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

  # Make a function that defines colors inside of itself
  wrapper_fxn <- function(){
    my_cols <- c("red", "blue", "purple", "orange")
    supportR::ordination(mod = pcoa_mod, grps = treatment, bg = my_cols)
  }

  # Actual testing
  testthat::expect_no_error(wrapper_fxn())
})
