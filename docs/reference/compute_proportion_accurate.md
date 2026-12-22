# Compute accuracy and Cohen's kappa

Computes the proportion of correct predictions, the proportion at most
one class away, and Cohen's kappa with three weightings.

## Usage

``` r
compute_proportion_accurate(observed, predicted)
```

## Arguments

- observed:

  vector of observed classes, the true class labels

- predicted:

  vector of predicted classes

## Value

one-row data frame with

- cm_diagonal:

  proportion of correct classifications (diagonal elements)

- cm_off_diagonal:

  proportion of observations on the diagonal or next to it, one class
  away

- kappa_unweighted:

  Cohen's kappa with no weights

- kappa_linear:

  Cohen's kappa with linear weights

- kappa_squared:

  Cohen's kappa with squared weights

## Details

The counts \\n\_{ij}\\ are those of
[`confusion`](https://sedzinfo.github.io/rwf/reference/confusion.md):
row \\i\\ is a predicted class and column \\j\\ an observed class, in
the order in which
[`confusion()`](https://sedzinfo.github.io/rwf/reference/confusion.md)
sorts them, and \\N\\ is the number of pairs without a missing value.
`cm_diagonal` is the share of the pairs on the diagonal, \$\$\frac{1}{N}
\sum\_{i=1}^{k} n\_{ii}\$\$ and `cm_off_diagonal` the share on the
diagonal or next to it, \$\$\frac{1}{N} \sum\_{\|i - j\| \le 1}
n\_{ij}\$\$ Only the classes that occur have a place, so with the
classes 1, 2 and 4 the classes 2 and 4 are next to each other. Cohen's
kappa compares the weighted agreement \\p_o\\ with the agreement \\p_e\\
expected by chance: \$\$\kappa = \frac{p_o - p_e}{1 - p_e}, \quad p_o =
\frac{1}{N} \sum\_{i,j} w\_{ij} n\_{ij}, \quad p_e = \frac{1}{N^2}
\sum\_{i,j} w\_{ij} n\_{i+} n\_{+j}\$\$ where \\n\_{i+}\\ and
\\n\_{+j}\\ are the row and column totals of the \\k\\ classes. The
weights are \\w\_{ij} = 1\\ when \\i = j\\ and 0 otherwise for
`kappa_unweighted`, \\w\_{ij} = 1 - \|i - j\| / (k - 1)\\ for
`kappa_linear` and \\w\_{ij} = 1 - (i - j)^2 / (k - 1)^2\\ for
`kappa_squared`. The kappas come from
[`irr::kappa2()`](https://rdrr.io/pkg/irr/man/kappa2.html), which orders
the classes as text, so the classes 1, 2 and 10 come in the order 1, 10,
2.

## Examples

``` r
# Example with numeric observed and predicted values
compute_proportion_accurate(observed = c(1, 2, 3, 4, 5, 10), predicted = c(1, 2, 3, 4, 5, 11))
#>   cm_diagonal cm_off_diagonal kappa_unweighted kappa_linear kappa_squared
#> 1   0.8333333               1        0.8064516    0.9285714     0.9801325
```
