# Compute rescaled values

Rescales a numeric vector linearly from its range to a new range, for
example scores of 1 to 564 or 1 to 5 to 1 to 10.

## Usage

``` r
compute_scaling(
  x,
  min_input = min(x, na.rm = TRUE),
  max_input = max(x, na.rm = TRUE),
  min_output = 1,
  max_output = 10
)
```

## Arguments

- x:

  numeric vector

- min_input:

  minimum of the scale of x, by default the smallest value of x

- max_input:

  maximum of the scale of x, by default the largest value of x

- min_output:

  minimum of the output scale

- max_output:

  maximum of the output scale

## Value

numeric vector of the rescaled values, the same length as x

## Details

Each value is mapped linearly, so that `min_input` becomes `min_output`
and `max_input` becomes `max_output`: \$\$y = y\_{min} + \frac{(x -
x\_{min})(y\_{max} - y\_{min})}{x\_{max} - x\_{min}}\$\$ Give
`min_input` and `max_input` when the possible range of the scale is
known, such as 1 to 5 for a Likert item: the observed range of a sample
can be narrower, and then the same answer gets a different result in
each sample. Values outside `min_input` to `max_input` fall outside
`min_output` to `max_output`. NA stays NA.

## Examples

``` r
compute_scaling(x = c(1, 100, 564), min_input = 1, max_input = 564, min_output = 1, max_output = 10)
#> [1]  1.000000  2.582593 10.000000
compute_scaling(x = 1:5, min_input = 1, max_input = 5, min_output = 1, max_output = 10)
#> [1]  1.00  3.25  5.50  7.75 10.00
compute_scaling(x = c(3, 7, 12), min_output = 0, max_output = 100)
#> [1]   0.00000  44.44444 100.00000
```
