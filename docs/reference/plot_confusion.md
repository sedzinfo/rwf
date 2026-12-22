# Plot confusion matrix

Plots the counts of a confusion matrix as tiles, with the accuracy and
Cohen's kappa in the caption.

## Usage

``` r
plot_confusion(observed, predicted, base_size = 10, title = "")
```

## Arguments

- observed:

  vector of observed classes, numbers, text or a factor

- predicted:

  vector of predicted classes, as long as `observed`

- base_size:

  base font size of the plot

- title:

  text added to the plot title

## Value

ggplot object

## Details

The tiles hold the counts of
[`confusion`](https://sedzinfo.github.io/rwf/reference/confusion.md),
with the observed classes along the top and the predicted classes along
the side. The caption gives the number of pairs without a missing value
and the five measures of
[`compute_proportion_accurate`](https://sedzinfo.github.io/rwf/reference/compute_proportion_accurate.md),
rounded to two decimals: the accuracy, the share of predictions at most
one class away from the observed class ("Accuracy with off diagonals"),
and Cohen's kappa unweighted, with linear weights and with squared
weights.

## Examples

``` r
# Example with numeric class labels
plot_confusion(observed = c(1, 2, 3, 1, 2, 3), predicted = c(1, 2, 3, 1, 2, 3))


# Example with factor class labels
observed <- c(rep("male", 10), rep("female", 10), "male", "male")
predicted <- c(rep("male", 10), rep("female", 10), "female", "female")
plot_confusion(observed = observed, predicted = predicted)
```
