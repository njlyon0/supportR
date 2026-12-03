#' @title Melt an Array into a Dataframe
#'
#' @description Melts an array of dimensions x, y, and z into a dataframe containing columns `x`, `y`, `z`, and `value` where `value` is whatever was stored in the array at those coordinates.
#'
#' @param array (array) array object with three dimensions to melt into a dataframe
#'
#' @return (dataframe) object containing the "flattened" array in dataframe format
#'
#' @importFrom magrittr %>%
#'
#' @export
#'
#' @examples
#' # First we need to create an array to melt
#' ## Make data to fill the array
#' vec1 <- c(5, 9, 3)
#' vec2 <- c(10:15)
#'
#' ## Create dimension names (x = col, y = row, z = which matrix)
#' x_vals <- c("Col_1","Col_2","Col_3")
#' y_vals <- c("Row_1","Row_2","Row_3")
#' z_vals <- c("Mat_1","Mat_2")
#'
#' ## Make an array from these components
#' g <- array(data = c(vec1, vec2), dim = c(3, 3, 2),
#'            dimnames = list(x_vals, y_vals, z_vals))
#'
#' ## "Melt" the array into a dataframe
#' supportR::array_melt(array = g)
#'
array_melt <- function(array = NULL){

  # Error checks for array
  if(is.null(array) || methods::is(object = array, class2 = "array") != TRUE || length(dim(array)) != 3)
    stop("'array' must be provided as an array with three dimensions")

  # Identify the names of each dimension
  dim_names <- dimnames(array)

  # If the array has no dimension names, make an empty list for them
  if(is.null(dim_names) == TRUE){
    dim_names <- list(NULL, NULL, NULL)
  }

  # Use position numbers for any dimension without names
  for(k in 1:3){
    if(is.null(dim_names[[k]]) == TRUE){
      dim_names[[k]] <- as.character(seq_len(dim(array)[k]))
    }
  }

  # Make a dataframe with one row per combination of x, y, and z
  ## `expand.grid` varies x fastest, then y, then z (same order as the values in the array)
  df <- expand.grid("x" = dim_names[[1]], "y" = dim_names[[2]], "z" = dim_names[[3]],
    stringsAsFactors = FALSE)

  # Remove the extra attribute that `expand.grid` adds (to keep a plain dataframe)
  attr(x = df, which = "out.attrs") <- NULL

  # Add the value stored at each of those coordinates
  df$value <- as.vector(array)

  # Return the dataframe
  return(df) }
