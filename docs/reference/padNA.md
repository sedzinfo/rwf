# Pad a data frame to a target number of rows with NAs

Extends a data frame to `rowsneeded` rows by appending (or prepending)
`NA`-filled rows. Internal helper used by
[`c_bind`](https://sedzinfo.github.io/rwf/reference/c_bind.md).

## Usage

``` r
padNA(df, rowsneeded, first = TRUE)
```

## Arguments

- df:

  A data frame to pad.

- rowsneeded:

  Integer target row count. Must be greater than or equal to `nrow(df)`.

- first:

  Logical. When `TRUE` (default) `NA` rows are appended at the bottom;
  when `FALSE` they are prepended at the top.

## Value

A data frame with `rowsneeded` rows and the same columns as `df`.

## Author

Ananda Mahto

## Examples

``` r
rwf:::padNA(df = data.frame(a = 1:2, b = 3:4), rowsneeded = 4)
#>    a  b
#> 1  1  3
#> 2  2  4
#> 3 NA NA
#> 4 NA NA
rwf:::padNA(df = data.frame(a = 1:2, b = 3:4), rowsneeded = 4, first = FALSE)
#>    a  b
#> 1 NA NA
#> 2 NA NA
#> 3  1  3
#> 4  2  4
```
