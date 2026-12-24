# Report a linear discriminant analysis

Reports a linear discriminant analysis from
[`MASS::lda`](https://rdrr.io/pkg/MASS/man/lda.html): priors, group
means, coefficients and the confusion matrix of its predictions on the
training data (resubstitution, so its accuracy is optimistic), and
writes them to an Excel file when `file` is given.

## Usage

``` r
report_lda(model, file = NULL)
```

## Arguments

- model:

  object from MASS::lda

- file:

  output filename, without extension

## Value

list with `prior_counts`, `means`, `coefficients`, `terms`,
`model_description` (the number of observations and, in `SDV`, the
singular value of each linear discriminant), `cmatrix` (from
`confusion_matrix_percent`) and `call`

## Details

`SDV` holds the singular values \\d_j\\ of
[`MASS::lda`](https://rdrr.io/pkg/MASS/man/lda.html), not standard
deviations: \\d_j\\ is the ratio of the between-group to the
within-group standard deviation on linear discriminant j. The proportion
of trace that `print(model)` shows is \$\$\frac{d_j^2}{\sum_k d_k^2}\$\$

## Examples

``` r
model <- MASS::lda(formula = case ~ ., data = infert)
result <- report_lda(model = model)
result <- report_lda(model = model, file = file.path(tempdir(), "lda"))
model <- MASS::lda(formula = Species ~ ., data = iris)
result <- report_lda(model = model, file = file.path(tempdir(), "lda"))
```
