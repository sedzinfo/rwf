# Plot parallel analysis

Plots the eigenvalues of the data and of random data from a parallel
analysis, for factors and components.

## Usage

``` r
plot_parallel_analysis(
  parallel_analysis,
  base_size = 10,
  title = "",
  color = c("#5F2C91", "#5E912C")
)
```

## Arguments

- parallel_analysis:

  result of
  [`compute_parallel_analysis`](https://sedzinfo.github.io/rwf/reference/compute_parallel_analysis.md)

- base_size:

  base font size

- title:

  plot title

- color:

  colors of the factors and the components

## Value

ggplot object

## Examples

``` r
model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "minres")
parallel_analysis <- compute_parallel_analysis(model = model)
plot_parallel_analysis(parallel_analysis = parallel_analysis)
```
