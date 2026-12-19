# index dataframe picks

Generates the item positions of each block, one row per block.

## Usage

``` r
increase_index(blocks, items)
```

## Arguments

- blocks:

  number of blocks

- items:

  number of items per block

## Value

matrix with one row per block and one column per item, numbering the
items of all blocks in sequence

## Examples

``` r
increase_index(3, 3)
#>      [,1] [,2] [,3]
#> [1,]    1    2    3
#> [2,]    4    5    6
#> [3,]    7    8    9
```
