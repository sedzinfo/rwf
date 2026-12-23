# Plot a correlation matrix

Plots a correlation matrix as a heatmap with the coefficients in the
cells, showing the upper triangle of a symmetric matrix and every cell
of any other, such as the x-by-y tables of
[`report_choric_serial`](https://sedzinfo.github.io/rwf/reference/report_choric_serial.md).

## Usage

``` r
plot_corrplot(mydata, title = "", base_size = 10, fill_limits = c(-1, 0, 1))
```

## Arguments

- mydata:

  correlation matrix, or a table of the correlations between two sets of
  variables

- title:

  plot title

- base_size:

  base font size

- fill_limits:

  lower limit, midpoint and upper limit of the fill scale

## Value

ggplot object

## Examples

``` r
plot_corrplot(mydata = stats::cor(mtcars), title = "Correlation")

plot_corrplot(mydata = stats::cor(mtcars), base_size = 20)

plot_corrplot(mydata = stats::cor(mtcars[, c("mpg", "hp", "wt")], mtcars[, c("cyl", "gear")]), title = "x by y")
```
