# Report for MASS::lda

Reports a linear discriminant analysis from
[`MASS::lda`](https://rdrr.io/pkg/MASS/man/lda.html): priors, group
means, coefficients and the confusion matrix of its predictions, and
writes them to an Excel file when `file` is given.

## Usage

``` r
report_lda(model, file = NULL)
```

## Arguments

- model:

  object from MASS::lda

- file:

  output filename

## Value

list with `prior_counts`, `means`, `coefficients`, `terms`,
`model_description`, `cmatrix` (from `confusion_matrix_percent`) and
`call`

## Examples

``` r
model <- MASS::lda(case ~ ., data = infert)
result <- report_lda(model = model)
result <- report_lda(model = model, file = file.path(tempdir(), "lda"))
model <- MASS::lda(Species ~ ., data = iris)
result <- report_lda(model = model, file = file.path(tempdir(), "lda"))
```
