# Plot a correlation matrix

Plots the upper triangle of a correlation matrix as a heatmap, with the
coefficients in the cells.

## Usage

``` r
plot_corrplot(mydata, title = "", base_size = 10, fill_limits = c(-1, 0, 1))
```

## Arguments

- mydata:

  correlation matrix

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
```
