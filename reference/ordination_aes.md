# Identify Point / Line Colors and Point Shapes for Each Ordination Group

Identifies the point fill color, line color, and point shape of each
group in an ordination. Uses user-supplied values (from `bg`, `col`, and
`pch`) if they are provided and default values otherwise. User-supplied
values are re-used if there are fewer values than groups. Default values
support up to 10 groups.

## Usage

``` r
ordination_aes(grp_names = NULL, bonus_args = NULL)
```

## Arguments

- grp_names:

  (character) vector of unique group names

- bonus_args:

  (list) named list of additional arguments passed to `ordination`

## Value

(list) four-element list including (1) line colors, (2) point colors,
and (3) point shapes (each named by group) and (4) the additional
arguments without `bg`, `col`, or `pch`
