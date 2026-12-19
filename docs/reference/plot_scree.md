# Scree plot displaying the Kaiser and Jolliffe criteria for factor extraction

Plots the eigenvalues of the correlation matrix, with lines at 1 (Kaiser
criterion) and 0.7 (Jolliffe criterion).

## Usage

``` r
plot_scree(df, base_size = 15, title = "", color = c("#5F2C91", "#5E912C"))
```

## Arguments

- df:

  dataframe

- base_size:

  base font size

- title:

  plot title

- color:

  color of line and point outline

## Value

ggplot object

## Examples

``` r
plot_scree(df = mtcars, title = "", base_size = 15)
```
