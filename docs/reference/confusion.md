# Create a confusion matrix

Generates a confusion matrix from observed and predicted values.

## Usage

``` r
confusion(observed, predicted)
```

## Arguments

- observed:

  vector of observed classes, the true class labels

- predicted:

  vector of predicted classes

## Value

table of counts, with the predicted classes in rows and the observed
classes in columns

## Details

A confusion matrix shows how the predictions of a classification model
meet the true classes. Both vectors are turned into text first, so a
factor counts by its labels and not by its internal codes. The classes
are the labels found in either vector, sorted as numbers when they all
are numbers and otherwise as text in which a run of digits counts as a
number, so 2 comes before 10. A pair with a missing value is not
counted.

With the classes \\c_1, \ldots, c_k\\, the cell in row \\i\\ and column
\\j\\ counts the cases predicted as \\c_i\\ and observed as \\c_j\\:
\$\$n\_{ij} = \sum\_{m=1}^{N} I(\hat{y}\_m = c_i) I(y_m = c_j)\$\$ where
\\y_m\\ and \\\hat{y}\_m\\ are the observed and predicted class of case
\\m\\, and \\I()\\ is 1 when its condition holds and 0 otherwise.

## Examples

``` r
# Example with numeric observed and predicted values
confusion(observed = c(1, 2, 3, 4, 5, 10), predicted = c(1, 2, 3, 4, 5, 11))
#>          observed
#> predicted 1 2 3 4 5 10 11
#>        1  1 0 0 0 0  0  0
#>        2  0 1 0 0 0  0  0
#>        3  0 0 1 0 0  0  0
#>        4  0 0 0 1 0  0  0
#>        5  0 0 0 0 1  0  0
#>        10 0 0 0 0 0  0  0
#>        11 0 0 0 0 0  1  0
# Example with repeated observed and predicted values
confusion(observed = c(1, 2, 2, 2, 2), predicted = c(1, 1, 2, 2, 2))
#>          observed
#> predicted 1 2
#>         1 1 1
#>         2 0 3
# A factor counts by its labels
confusion(observed = c(0, 0, 1, 1, 0), predicted = factor(c(0, 1, 1, 1, 0)))
#>          observed
#> predicted 0 1
#>         0 2 0
#>         1 1 2
```
