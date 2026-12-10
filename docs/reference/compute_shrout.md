# Multilevel reliability coefficients (Shrout and Lane)

Computes five reliability (generalizability) coefficients for designs in
which each person answers the same items at several time points,
following Cranford et al. (2006) and Shrout and Lane (2012). They use
variance components extracted from a person × item × time mixed model
(see
[`extract_components`](https://sedzinfo.github.io/rwf/reference/extract_components.md)).
The coefficients cover between-person reliability for fixed and random
time points and within-person reliability of change, and suit
longitudinal, diary or repeated-measures studies. `rkf`, `r1r`, `rkr`
and `rc` equal `RkF`, `R1R`, `RkR` and `Rc` of
[`psych::multilevel.reliability`](https://rdrr.io/pkg/psych/man/multilevel.reliability.html);
`r1f` is `rkf` with `k = 1`.

## Usage

``` r
compute_shrout(sperson, spersonitem, stime, spersontime, serror, m, k)
```

## Arguments

- sperson:

  Variance component of the person main effect.

- spersonitem:

  Variance component of the person × item interaction.

- stime:

  Variance component of the time main effect.

- spersontime:

  Variance component of the person × time interaction.

- serror:

  Variance component of residual error.

- m:

  Number of items (reports) averaged over.

- k:

  Number of time points averaged over.

## Value

A data frame with one row per reliability coefficient containing columns
`measure`, `result`, and `description`:

- r1f:

  Between-person reliability of the `m`-item average at one fixed time
  point (`rkf` with `k = 1`).

- r1r:

  Between-person reliability of the `m`-item average at one random time
  point (different people measured on different days).

- rkf:

  Between-person reliability of scores averaged over `m` items and `k`
  fixed time points.

- rkr:

  Between-person reliability of scores averaged over `m` items and `k`
  random time points.

- rc:

  Within-person reliability of change across time points.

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
person <- rnorm(10)               # stable differences between people
person_time <- rnorm(30, 0, 0.7)  # people change differently over time
response <- person[design$person] +
  person_time[(design$person - 1) * 3 + design$time] +
  rnorm(nrow(design), 0, 0.5)
design <- change_data_type(design, type = "factor")
design$response <- response
model <- mixlm::lm(response ~ r(time) * r(person) + r(item) * r(person), data = design)
vc <- extract_components(model)$components
v <- stats::setNames(vc$VC, vc$component)
compute_shrout(
  sperson = v[["person"]], spersonitem = v[["person:item"]], stime = v[["time"]],
  spersontime = v[["time:person"]], serror = v[["Residuals"]], m = 2, k = 3
)
#>   measure    result                                                                                  description
#> 1     r1f 0.8686894                  Reliability (between persons) of the m-item average at one fixed time point
#> 2     r1r 0.6711045                 Reliability (between persons) of the m-item average at one random time point
#> 3      rc 0.7195689                                                       Reliability (within persons) of change
#> 4     rkf 0.9520305 Reliability (between persons) of average measures taken over fixed m items and fixed k times
#> 5     rkr 0.8595789           Reliability (between persons) of the average over m items and k random time points
```
