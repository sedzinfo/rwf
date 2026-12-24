# Plot loadings

Plots the loadings of a psych EFA model as bar charts, next to a heatmap
of the correlation matrix.

## Usage

``` r
plot_loadings(
  model,
  matrix_type = NULL,
  title = "",
  base_size = 10,
  color = c("#5E912C", "white", "#5F2C91"),
  sort = TRUE,
  print_plot = TRUE
)
```

## Arguments

- model:

  psych EFA model

- matrix_type:

  "pattern" or "structure"

- title:

  text added to the title of the bar charts

- base_size:

  base font size

- color:

  three colors: negative values, zero and positive values

- sort:

  when TRUE, sorts the items as
  [`psych::fa.sort`](https://rdrr.io/pkg/psych/man/fa.sort.html) does

- print_plot:

  when TRUE, prints the plots

## Value

list with `correlation_loadings`, the correlation heatmap beside the
absolute loadings stacked across factors (their sum is neither a loading
nor a communality), and `plot_barplot`, the loadings of each factor,
returned invisibly

## Examples

``` r
model <- psych::fa(mtcars, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
plot_loadings(model = model, matrix_type = "structure")


plot_loadings(model = model, matrix_type = "pattern")


cm <- matrix(
  c(
    1, .8, .8, .1, .1, .1,
    .8, 1, .8, .1, .1, .1,
    .8, .8, 1, .1, .1, .1,
    .1, .1, .1, 1, .8, .8,
    .1, .1, .1, .8, 1, .8,
    .1, .1, .1, .8, .8, 1
  ),
  ncol = 6, nrow = 6
)
df1 <- generate_correlation_matrix(correlation_matrix = cm, nrows = 10000)
model1 <- psych::fa(df1, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
plot_loadings(model = model1, matrix_type = "pattern", base_size = 30)


cm <- matrix(
  c(
    1, .1, .1, .1, .1, .1,
    .1, 1, .1, .1, .1, .1,
    .1, .1, 1, .1, .1, .1,
    .1, .1, .1, 1, .8, .8,
    .1, .1, .1, .8, 1, .8,
    .1, .1, .1, .8, .8, 1
  ),
  ncol = 6, nrow = 6
)
df1 <- generate_correlation_matrix(correlation_matrix = cm, nrows = 10000)
model2 <- psych::fa(df1, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
plot_loadings(model = model2, matrix_type = "pattern", base_size = 30)


cm <- matrix(
  c(
    1, .01, .01, .01, .01, .01,
    .01, 1, .01, .01, .01, .01,
    .01, .01, 1, .01, .01, .01,
    .01, .01, .01, 1, .01, .01,
    .01, .01, .01, .01, 1, .01,
    .01, .01, .01, .01, .01, 1
  ),
  ncol = 6, nrow = 6
)
df1 <- generate_correlation_matrix(correlation_matrix = cm, nrows = 10000)
model3 <- psych::fa(df1, nfactors = 2, rotate = "oblimin", fm = "pa", oblique.scores = TRUE)
#> maximum iteration exceeded
plot_loadings(model = model3, matrix_type = "pattern", base_size = 10)

```
