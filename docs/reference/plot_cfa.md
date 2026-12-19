# Batch-plot CFA across layouts and display modes

Drop-in replacement for `plot_cfa()` - same signature, returns a named
list of ggplot objects instead of base-graphics recordings.

## Usage

``` r
plot_cfa(model, ...)
```

## Arguments

- model:

  A fitted lavaan object

- ...:

  Extra arguments forwarded to
  [`plot_cfa_gg()`](https://sedzinfo.github.io/rwf/reference/plot_cfa_gg.md)

## Value

Named list of ggplot objects (same keys as the original `plot_cfa`)

## Examples

``` r
model_sim <- "LATENT1=~X1+X2+X3
            LATENT2=~X4+X5+X6"
df <- lavaan::simulateData(
  model = model_sim, model.type = "cfa",
  return.type = "data.frame", sample.nobs = 100
)
model <- "LATENT1=~X1+a*X2+a*X3
        LATENT2=~X4+b*X5+b*X6"
fit <- lavaan::cfa(model = model, data = df)
plots <- plot_cfa(model = fit)
names(plots)
#> [1] "circle_estimates"                            "circle_standard_estimates"                   "circle_parameters_with_equality_constraints" "tree_estimates"                             
#> [5] "tree_standard_estimates"                     "tree_parameters_with_equality_constraints"   "spring_estimates"                            "spring_standard_estimates"                  
#> [9] "spring_parameters_with_equality_constraints"
plots$tree_standard_estimates
```
