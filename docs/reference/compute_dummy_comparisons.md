# Compute number of dummy comparisons

Computes the number of pairwise comparisons among the items of a block,
n(n-1)/2.

## Usage

``` r
compute_dummy_comparisons(items)
```

## Arguments

- items:

  number of items per block

## Value

number of comparisons

## Examples

``` r
compute_dummy_comparisons(1)
#> [1] 0
compute_dummy_comparisons(2)
#> [1] 1
compute_dummy_comparisons(3)
#> [1] 3
compute_dummy_comparisons(4)
#> [1] 6
compute_dummy_comparisons(5)
#> [1] 10
compute_dummy_comparisons(6)
#> [1] 15
```
