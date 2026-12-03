# Melt an Array into a Dataframe

Melts an array of dimensions x, y, and z into a dataframe containing
columns `x`, `y`, `z`, and `value` where `value` is whatever was stored
in the array at those coordinates.

## Usage

``` r
array_melt(array = NULL)
```

## Arguments

- array:

  (array) array object with three dimensions to melt into a dataframe

## Value

(dataframe) object containing the "flattened" array in dataframe format

## Examples

``` r
# First we need to create an array to melt
## Make data to fill the array
vec1 <- c(5, 9, 3)
vec2 <- c(10:15)

## Create dimension names (x = col, y = row, z = which matrix)
x_vals <- c("Col_1","Col_2","Col_3")
y_vals <- c("Row_1","Row_2","Row_3")
z_vals <- c("Mat_1","Mat_2")

## Make an array from these components
g <- array(data = c(vec1, vec2), dim = c(3, 3, 2),
           dimnames = list(x_vals, y_vals, z_vals))

## "Melt" the array into a dataframe
supportR::array_melt(array = g)
#>        x     y     z value
#> 1  Col_1 Row_1 Mat_1     5
#> 2  Col_2 Row_1 Mat_1     9
#> 3  Col_3 Row_1 Mat_1     3
#> 4  Col_1 Row_2 Mat_1    10
#> 5  Col_2 Row_2 Mat_1    11
#> 6  Col_3 Row_2 Mat_1    12
#> 7  Col_1 Row_3 Mat_1    13
#> 8  Col_2 Row_3 Mat_1    14
#> 9  Col_3 Row_3 Mat_1    15
#> 10 Col_1 Row_1 Mat_2     5
#> 11 Col_2 Row_1 Mat_2     9
#> 12 Col_3 Row_1 Mat_2     3
#> 13 Col_1 Row_2 Mat_2    10
#> 14 Col_2 Row_2 Mat_2    11
#> 15 Col_3 Row_2 Mat_2    12
#> 16 Col_1 Row_3 Mat_2    13
#> 17 Col_2 Row_3 Mat_2    14
#> 18 Col_3 Row_3 Mat_2    15
```
