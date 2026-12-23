# Plot a CFA model in several layouts

Draws the path diagram of a lavaan model in circle, tree and spring
layouts, each with the unstandardized estimates, the standardized
estimates and the parameter labels.

## Usage

``` r
plot_cfa(model, ...)
```

## Arguments

- model:

  fitted lavaan model

- ...:

  other arguments passed to
  [`plot_cfa_gg`](https://sedzinfo.github.io/rwf/reference/plot_cfa_gg.md)

## Value

named list of ggplot objects, keyed
`<layout>_<estimates|standard_estimates|parameters_with_equality_constraints>`,
such as `tree_standard_estimates`; plots that fail are left out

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
