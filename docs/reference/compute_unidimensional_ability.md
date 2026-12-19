# Compute theta for unidimensional models

Estimates a person's ability from item responses with Newton-Raphson,
under the 2PL or 3PL model.

## Usage

``` r
compute_unidimensional_ability(
  a,
  b,
  g = NULL,
  d = 1.702,
  u,
  lim_theta = c(-6, 6)
)
```

## Arguments

- a:

  numeric vector discrimination parameters

- b:

  numeric vector difficulty parameters

- g:

  numeric vector guessing parameters

- d:

  numeric scaling constant, usually 1.749 or 1.702

- u:

  numeric vector responses

- lim_theta:

  vector minimum and maximum value of theta

## Value

ability estimate, kept within `lim_theta`

## Examples

``` r
a <- c(0.39, 0.45, 0.52, 0.3, 0.35, 0.43, 0.42, 0.44, 0.34, 0.42)
b <- c(-1.96, -1.9, -1.38, -0.58, 0.48, -0.81, -0.35, 1.59, 1.33, 2.93)
u <- c(1, 1, 1, 1, 0, 0, 1, 0, 1, 0)
# SHOULD RETURN 0.48402574251176
compute_unidimensional_ability(a = a, b = b, u = u, d = 1.7, g = NULL)
#> [1] 0.484015
a <- c(1.27, 0.9, 0.94, 0.95, 0.55, 0.6, 0.44, 0.4)
b <- c(-0.54, 0.18, 0.21, 1.26, 1.73, -0.87, 1.72, 2.67)
u <- c(1, 1, 1, 1, 0, 0, 0, 0)
# SHOULD RETURN 1.04621621510192
compute_unidimensional_ability(a = a, b = b, u = u, d = 1.7, g = NULL)
#> [1] 1.046215
a <- c(0.41, 0.32, 0.33, 1.2, 0.63, 0.62, 0.7, 0.61, 0.38, 0.53, 0.6, 1.16)
b <- c(-1.4, -1.3, -1.17, 0.2, 0.71, 0.86, -0.12, 0.12, 2.06, 1.38, 1.18, -0.33)
u <- c(1, 0, 1, 1, 0, 0, 0, 1, 1, 0, 1, 0)
# SHOULD RETURN 0.0860506282671103
compute_unidimensional_ability(a = a, b = b, u = u, d = 1.7, g = NULL)
#> [1] 0.08614538
```
