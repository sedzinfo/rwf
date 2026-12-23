# Compute the reliability of each factor

Computes the standardized alpha and the omega of the items that load
saliently on each factor of a psych EFA model.

## Usage

``` r
compute_factor_reliability(model, cut = NULL)
```

## Arguments

- model:

  psych EFA model

- cut:

  smallest absolute pattern loading that assigns an item to its factor;
  if NULL, the critical loading for the sample size (see
  [`compute_critical_loading`](https://sedzinfo.github.io/rwf/reference/compute_critical_loading.md))

## Value

data frame with one row per factor: the number of items assigned to it
(`items`), the standardized alpha (`alpha`), the omega (`omega`) and the
items (`item_names`)

## Details

Each item goes to the factor of its largest absolute pattern loading
when that loading reaches `cut`, as in
[`compute_item_checks`](https://sedzinfo.github.io/rwf/reference/compute_item_checks.md),
and items with negative loadings are reversed. With \\k\\ items, their
correlation matrix \\R\\ after reversal, taken from the matrix the model
analyzed (polychoric when the model is), and their pattern loadings
\\\lambda_i\\ on the factor, \$\$\alpha = \frac{k}{k - 1}\left(1 -
\frac{k}{\mathbf{1}'R\mathbf{1}}\right), \quad \omega = \frac{(\sum_i
\|\lambda_i\|)^2}{\mathbf{1}'R\mathbf{1}}\$\$ where
\\\mathbf{1}'R\mathbf{1}\\ is the variance of the sum of the
standardized items. Omega is the share of that variance due to this
factor alone, from the pattern loadings of the whole model (after
McDonald, 1999). It is not McDonald's omega total of the items: with
correlated factors or cross-loadings, part of the variance the items
share comes through the other factors, so omega can fall below alpha.
`psych::omega(m = r, nfactors = 1)` on the correlations `r` of a
factor's items gives their omega total. Both are NA for factors with
fewer than 2 items. Values of .70 or more are usually acceptable for
research (Nunnally & Bernstein, 1994).

## References

McDonald, R. P. (1999). Test theory: A unified treatment. Lawrence
Erlbaum.

Nunnally, J. C., & Bernstein, I. H. (1994). Psychometric theory (3rd
ed.). McGraw-Hill.

## Examples

``` r
model <- psych::fa(psych::bfi[, 1:25], nfactors = 5, rotate = "oblimin", fm = "minres")
compute_factor_reliability(model = model)
#>   factor items     alpha     omega         item_names
#> 1    MR3     5 0.8145354 0.7393527 N1, N2, N3, N4, N5
#> 2    MR5     5 0.7616173 0.5541888 E1, E2, E3, E4, E5
#> 3    MR2     5 0.7301602 0.7218289 C1, C2, C3, C4, C5
#> 4    MR4     5 0.7126594 0.6170823 A1, A2, A3, A4, A5
#> 5    MR1     5 0.6077073 0.6354403 O1, O2, O3, O4, O5
compute_factor_reliability(model = model, cut = 0.4)
#>   factor items     alpha     omega         item_names
#> 1    MR3     5 0.8145354 0.7393527 N1, N2, N3, N4, N5
#> 2    MR5     5 0.7616173 0.5541888 E1, E2, E3, E4, E5
#> 3    MR2     5 0.7301602 0.7218289 C1, C2, C3, C4, C5
#> 4    MR4     5 0.7126594 0.6170823 A1, A2, A3, A4, A5
#> 5    MR1     4 0.6212977 0.5974031     O1, O2, O3, O5
```
