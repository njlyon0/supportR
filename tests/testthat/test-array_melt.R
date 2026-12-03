# Run all tests in this script:
## testthat::test_file(file.path("tests", "testthat", "test-array_melt.R"))

# Error testing
testthat::test_that("Errors work as desired", {
  testthat::expect_error(supportR::array_melt(array = NULL))
  testthat::expect_error(supportR::array_melt(array = data.frame("x" = 1:3)))
  testthat::expect_error(supportR::array_melt(array = matrix(data = 1:4, nrow = 2)))
})

# # Warning testing
# testthat::test_that("Warnings work as desired", {
#   # No warnings in this function
#   testthat::expect_warning()
# })

# # Message testing
# testthat::test_that("Messages work as desired", {
#   # No messages in this function
#   testthat::expect_message()
# })

# Output testing
testthat::test_that("Outputs are as expected", {
  
  # Make data to fill the array
  vec1 <- c(5, 9, 3)
  vec2 <- c(10:15)
  
  # Create dimension names (x = col, y = row, z = which matrix)
  x_vals <- c("Col_1","Col_2","Col_3")
  y_vals <- c("Row_1","Row_2","Row_3")
  z_vals <- c("Mat_1","Mat_2")
  
  # Make an array from these components
  g <- array(data = c(vec1, vec2), dim = c(3, 3, 2),
             dimnames = list(x_vals, y_vals, z_vals))
  
  # "Melt" the array into a dataframe
  melted_df <- supportR::array_melt(array = g)
  
  # Test various facets of output
  testthat::expect_true(class(melted_df) == "data.frame")
  testthat::expect_equal(names(melted_df), c("x", "y", "z", "value"))
  testthat::expect_equal(nrow(melted_df), 18)

  # First dimension names should be in 'x' and second dimension names in 'y'
  testthat::expect_equal(sort(unique(melted_df$x)), x_vals)
  testthat::expect_equal(sort(unique(melted_df$y)), y_vals)
  testthat::expect_equal(sort(unique(melted_df$z)), z_vals)

  # Each value should match the value at those coordinates in the array
  for(k in seq_len(nrow(melted_df))){
    testthat::expect_equal(melted_df$value[k], g[melted_df$x[k], melted_df$y[k], melted_df$z[k]])
  }

  # Names should not be cropped when there is only one 'z'
  g1 <- array(data = 1:9, dim = c(3, 3, 1),
              dimnames = list(c("Xa", "Xb", "Xc"), c("Ya", "Yb", "Yc"), "Z1"))
  testthat::expect_equal(sort(unique(supportR::array_melt(array = g1)$x)), c("Xa", "Xb", "Xc"))

  # Arrays without dimension names should use position numbers
  g2 <- array(data = 1:24, dim = c(4, 3, 2))
  testthat::expect_equal(sort(unique(supportR::array_melt(array = g2)$x)), as.character(1:4))
})
