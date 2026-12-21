# Compute the critical loading for a sample size

Computes the smallest factor loading that is significant for a sample
size, from the table of Hair et al. (2010).

## Usage

``` r
compute_critical_loading(n)
```

## Arguments

- n:

  sample size, one or more

## Value

critical loading for each sample size; NA when the sample size is NA

## Details

Hair et al. (2010) give the loading that is significant at \\\alpha =
.05\\ with power .80 for 10 sample sizes \\N_j\\, from .75 for 50 cases
to .30 for 350 cases. The function takes the row of the largest tabled
sample size that \\N\\ reaches: \$\$cut(N) = c_j, \quad j = \max(1,
\max\\i : N_i \le N\\)\$\$ so fewer than 50 cases get .75 and more than
350 cases get .30.

## References

Hair, J. F., Black, W. C., Babin, B. J., & Anderson, R. E. (2010).
Multivariate data analysis (7th ed.). Pearson.

## Examples

``` r
compute_critical_loading(n = c(32, 96, 100, 349, 2800))
#> [1] 0.75 0.60 0.55 0.35 0.30
```
