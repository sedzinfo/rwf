# Compute multilevel reliability coefficients

Computes the between-person and within-person reliability coefficients
of Cranford et al. (2006) and Shrout and Lane (2012) from the variance
components of a design in which each person answers the same items at
several time points.

## Usage

``` r
compute_shrout(sperson, spersonitem, stime, spersontime, serror, m, k)
```

## Arguments

- sperson:

  variance component of person

- spersonitem:

  variance component of person by item

- stime:

  variance component of time

- spersontime:

  variance component of person by time

- serror:

  variance component of the error (the residual)

- m:

  number of items averaged, at least 1

- k:

  number of time points averaged, at least 1

## Value

data frame with one row for each of r1f, r1r, rkf, rkr and rc, and the
columns `measure`, `result` and `description`

## Details

With the variance components of person \\\sigma^2_P\\, time
\\\sigma^2_T\\, person by item \\\sigma^2\_{PI}\\, person by time
\\\sigma^2\_{PT}\\ and error \\\sigma^2_E\\, \\m\\ items and \\k\\ time
points, the coefficients are \$\$r\_{1f} = \frac{\sigma^2_P +
\sigma^2\_{PI}/m}{\sigma^2_P + \sigma^2\_{PI}/m + \sigma^2_E/m}\$\$
\$\$r\_{1r} = \frac{\sigma^2_P + \sigma^2\_{PI}/m}{\sigma^2_P +
\sigma^2\_{PI}/m + \sigma^2_T + \sigma^2\_{PT} + \sigma^2_E/m}\$\$
\$\$r\_{kf} = \frac{\sigma^2_P + \sigma^2\_{PI}/m}{\sigma^2_P +
\sigma^2\_{PI}/m + \sigma^2_E/(km)}\$\$ \$\$r\_{kr} = \frac{\sigma^2_P +
\sigma^2\_{PI}/m}{\sigma^2_P + \sigma^2\_{PI}/m + \sigma^2_T/k +
\sigma^2\_{PT}/k + \sigma^2_E/(km)}\$\$ \$\$r_c =
\frac{\sigma^2\_{PT}}{\sigma^2\_{PT} + \sigma^2_E/m}\$\$

- r1f:

  between-person reliability of the m-item average at one fixed time
  point

- r1r:

  between-person reliability of the m-item average at one random time
  point

- rkf:

  between-person reliability of the average over m items and k fixed
  time points

- rkr:

  between-person reliability of the average over m items and k random
  time points

- rc:

  within-person reliability of change over time

Fixed time points are the same for everyone, so the effects of time are
not error. Random time points are a sample of possible ones, as when
people are measured on different days, so the variance of time and of
person by time is error. The items are fixed in all five, so the person
by item variance is never error: r1f, r1r, rkf and rkr count it as true
variance, and rc, which looks at change within persons, leaves it out.

Take the components from
[`extract_components`](https://sedzinfo.github.io/rwf/reference/extract_components.md)
on a [`mixlm::lm()`](https://rdrr.io/pkg/mixlm/man/lm.html) model with
all six effects: person, item, time and their three two-way
interactions, as in the example. The three-way interaction is the error.
When each person answers every item at every time point, rkf, r1r, rkr
and rc then equal RkF, R1R, RkR and Rc of
[`psych::multilevel.reliability()`](https://rdrr.io/pkg/psych/man/multilevel.reliability.html),
and r1f, which psych does not report, is rkf with `k = 1`. A model
without one of the effects, such as time by item, merges that effect
into the error, which changes the estimates of all the components, and
so the coefficients.

Each argument must be one finite number, so a component name that is not
in the table stops the function instead of giving wrong or missing
results. ANOVA estimates of variance components can be negative, mostly
in small samples. They are used as they are, as in psych, with a
warning: a coefficient that uses a negative component can be below 0 or
above 1.

## References

Cranford, J. A., Shrout, P. E., Iida, M., Rafaeli, E., Yip, T., &
Bolger, N. (2006). A procedure for evaluating sensitivity to
within-person change: Can mood measures in diary studies detect change
reliably? *Personality and Social Psychology Bulletin, 32*(7), 917–929.

Shrout, P. E., & Lane, S. P. (2012). Psychometrics. In M. R. Mehl & T.
S. Conner (Eds.), *Handbook of research methods for studying daily life*
(pp. 302–320). Guilford Press.

## Examples

``` r
set.seed(1)
design <- expand.grid(time = 1:3, item = 1:2, person = 1:10)
# stable differences between people
person <- stats::rnorm(n = 10)
# people change differently over time
person_time <- matrix(data = stats::rnorm(n = 30, sd = 0.7), nrow = 10)
# people answer the items differently
person_item <- matrix(data = stats::rnorm(n = 20, sd = 0.4), nrow = 10)
response <- person[design$person] + 0.5 * design$time +
  person_time[cbind(design$person, design$time)] +
  person_item[cbind(design$person, design$item)] +
  stats::rnorm(n = nrow(x = design), sd = 0.5)
design <- change_data_type(df = design, type = "factor")
design$response <- response
# all six effects: every pair of time, person and item crossed
model <- mixlm::lm(
  formula = response ~ r(time) * r(person) + r(item) * r(person) + r(time) * r(item),
  data = design
)
vc <- extract_components(model = model)$components
v <- stats::setNames(object = vc$VC, nm = vc$component)
compute_shrout(
  sperson = v[["person"]], spersonitem = v[["person:item"]], stime = v[["time"]],
  spersontime = v[["time:person"]], serror = v[["Residuals"]], m = 2, k = 3
)
#>   measure    result                                                                        description
#> 1     r1f 0.6934225        Reliability (between persons) of the m-item average at one fixed time point
#> 2     r1r 0.3630498       Reliability (between persons) of the m-item average at one random time point
#> 3     rkf 0.8715553  Reliability (between persons) of the average over m items and k fixed time points
#> 4     rkr 0.6309887 Reliability (between persons) of the average over m items and k random time points
#> 5      rc 0.6212233                                             Reliability (within persons) of change
```
