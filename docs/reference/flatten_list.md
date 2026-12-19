# Flatten a two-dimensional list into a data frame

Converts a two-dimensional list to a data frame by applying `ldply`
across the top-level elements.

## Usage

``` r
flatten_list(mydata)
```

## Arguments

- mydata:

  A list where each element can be coerced to a data frame.

## Value

A data frame combining all list elements row-wise, with an additional
`.id` column containing the top-level list names.

## Examples

``` r
flatten_list(mydata = list(a = list(x = 1, y = 2), b = list(x = 3, y = 4)))
#>   .id x y
#> 1   a 1 2
#> 2   b 3 4
```
