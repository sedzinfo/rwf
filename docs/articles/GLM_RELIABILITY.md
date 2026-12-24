# Reliability and validity

## Description

This shows the output of reliability and validity functions from the
package rwf. The functions include Cronbach’s alpha and its item-level
diagnostics, a Multitrait-Multimethod (MTMM) matrix for convergent and
discriminant validity, and reliability from variance components
(Cranford et al., 2006; Shrout & Lane, 2012) for designs in which people
answer the same items at several time points.

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/GLM_RELIABILITY.R)

## Theoretical Background

### Cronbach’s alpha

Cronbach’s alpha estimates **internal consistency** — how much the items
of a scale covary, as a proxy for how much they all measure the same
underlying construct:

\alpha =
\frac{k}{k-1}\left(1-\frac{\sum\_{i=1}^{k}\sigma^2\_{i}}{\sigma^2_X}\right)

where k is the number of items, \sigma^2_i is the variance of item i,
and \sigma^2_X is the variance of the total score X, which equals the
sum of all the entries of the items’ covariance matrix (every item
variance plus every covariance). Conventionally, \alpha \geq 0.70 is
considered acceptable for research purposes and \geq 0.80 for
applied/clinical decisions — though alpha can be inflated merely by
adding more items, regardless of whether they add real construct
coverage (Cortina, 1993).

**Item-total correlation** (`r`) is each item’s correlation with the
total scale score (which includes that item); **corrected item-total
correlation** / **r-drop** excludes the item from the total before
correlating, avoiding the artificial inflation of correlating an item
with a sum that already contains it. Items with r-drop below ~0.30 are
usually flagged as poor scale members. **Alpha-if-item-removed** shows
what alpha would be without each item — an item whose removal
*increases* alpha is actively hurting the scale’s internal consistency.

### Multitrait-Multimethod (MTMM) matrix

Campbell & Fiske (1959)’s MTMM design measures several **traits** using
several **methods**, then examines four types of correlation among the
resulting scale scores:

| Type                     | Same trait? | Same method? | Interpretation                                                                                        |
|--------------------------|-------------|--------------|-------------------------------------------------------------------------------------------------------|
| Monotrait-monomethod     | ✓           | ✓            | Reliability (this is Cronbach’s alpha)                                                                |
| Monotrait-heteromethod   | ✓           | ✗            | **Convergent validity** — different methods measuring the same trait should agree                     |
| Heterotrait-monomethod   | ✗           | ✓            | Method variance — different traits measured the same way should *not* agree strongly                  |
| Heterotrait-heteromethod | ✗           | ✗            | **Discriminant validity** — the weakest correlations of all, since neither trait nor method is shared |

Good construct validity shows high monotrait-heteromethod correlations
(convergence) and low heterotrait correlations of both kinds
(discrimination).

### Generalizability theory and the reliability of repeated measures

When people answer the same items at several time points, as in diary
studies, classical reliability doesn’t distinguish between different
*sources* of unreliability. A mixed model with person, item, time and
their two-way interactions gives a **variance component** for each
source, and the components give several reliability coefficients
(Cranford et al., 2006; Shrout & Lane, 2012), one for each way the
scores are used: one time point or the average of several, at fixed or
random time points, or change within a person. With m items, k time
points and the variance components of person \sigma^2_P, time
\sigma^2_T, person by item \sigma^2\_{PI}, person by time \sigma^2\_{PT}
and error \sigma^2_E:

r\_{1f} = \frac{\sigma^2_P + \sigma^2\_{PI}/m}{\sigma^2_P +
\sigma^2\_{PI}/m + \sigma^2_E/m}

r\_{1r} = \frac{\sigma^2_P + \sigma^2\_{PI}/m}{\sigma^2_P +
\sigma^2\_{PI}/m + \sigma^2_T + \sigma^2\_{PT} + \sigma^2_E/m}

r\_{kf} = \frac{\sigma^2_P + \sigma^2\_{PI}/m}{\sigma^2_P +
\sigma^2\_{PI}/m + \sigma^2_E/(km)}

r\_{kr} = \frac{\sigma^2_P + \sigma^2\_{PI}/m}{\sigma^2_P +
\sigma^2\_{PI}/m + \sigma^2_T/k + \sigma^2\_{PT}/k + \sigma^2_E/(km)}

r_c = \frac{\sigma^2\_{PT}}{\sigma^2\_{PT} + \sigma^2_E/m}

Fixed time points are the same for everyone, so the effects of time are
not error. Random time points are a sample of possible ones, as when
people are measured on different days, so the variance of time and of
person by time is error. The items are fixed in all five, so the person
by item variance is never error: r1f, r1r, rkf and rkr count it as true
variance, and rc, which looks at change within persons, leaves it out.

------------------------------------------------------------------------

## Cronbach’s Alpha

``` r
set.seed(12345)
cm <- matrix(.5, ncol = 6, nrow = 6)
diag(cm) <- 1
df_items <- round(generate_correlation_matrix(cm, nrows = 1000), 0) + 5
```

``` r
psych::alpha(df_items)$total$raw_alpha
```

    ## [1] 0.8375375

``` r
compute_raw_alpha(df = df_items)
```

    ## [1] 0.8375375

`compute_raw_alpha` matches
[`psych::alpha`](https://rdrr.io/pkg/psych/man/alpha.html)’s raw alpha
exactly, computed directly from the covariance-matrix formula above
rather than via `psych`’s more elaborate internals.

### Item diagnostics

``` r
compute_alpha_diagnostics(df = df_items)
```

    ##    item alpha.if.item.removed item.total.correlation item.total.correlation.r.drop
    ## X1   X1             0.8172775              0.7188293                     0.5813271
    ## X2   X2             0.8074691              0.7577507                     0.6305662
    ## X3   X3             0.8050188              0.7678537                     0.6423391
    ## X4   X4             0.8133327              0.7328541                     0.6014236
    ## X5   X5             0.8129389              0.7358393                     0.6034345
    ## X6   X6             0.8106911              0.7430253                     0.6148351

Every item here shares the same 0.5 pairwise correlation by
construction, so alpha-if-removed and the item-total correlations are
near-identical across items — in a real scale, an item with a notably
lower `item.total.correlation.r.drop` than the rest would be the first
candidate for removal.

### Scale score mean and SD

``` r
compute_mean_sd_alpha(df_items)
```

    ##       MEAN        SD
    ## 1 5.006833 0.7683419

``` r
compute_mean_sd_alpha(df_items, divisor = 100)
```

    ##      Mean         SD
    ## 1 0.30041 0.04610051

With `divisor = NULL` (default) the scale score is the row mean; with a
`divisor` supplied, it’s the row sum divided by that value instead —
e.g. dividing by the maximum possible sum score to express results as a
proportion.

## Full Alpha Report

`report_alpha` runs
[`psych::alpha`](https://rdrr.io/pkg/psych/man/alpha.html) across one or
more named scales at once (with optional item reversal and bootstrap
CIs), returning scale-level, item-level, and alpha-if-dropped tables
together.

``` r
key <- list(f1 = c("X1", "X2", "X3"), f2 = c("X4", "X5", "X6"))
result <- report_alpha(df = df_items, key = key, check.keys = FALSE, n.iter = 2)
```

``` r
result$result_total[, c("dimension", "items", "raw_alpha", "alpha_criterion")]
```

    ##   dimension items raw_alpha alpha_criterion
    ## 1        f1     3 0.7247834      Acceptable
    ## 2        f2     3 0.7093562      Acceptable

``` r
result$result_item_statistics[, c("dimension", "question", "scale_alpha")]
```

    ##   dimension question scale_alpha
    ## 1        f1       X1   0.7247834
    ## 2        f1       X2   0.7247834
    ## 3        f1       X3   0.7247834
    ## 4        f2       X4   0.7093562
    ## 5        f2       X5   0.7093562
    ## 6        f2       X6   0.7093562

The `alpha_criterion` column classifies each scale from “Unacceptable”
(below 0.50) through “Excellent” (0.90 or more), giving an immediate
at-a-glance verdict alongside the numeric alpha.

## MTMM Matrix

`plot_mtmm` requires long-format data (one row per subject per method)
with the same trait items repeated under each method.

``` r
set.seed(12345)
population_model <- "t1=~x1+.9*x2+.9*x3
                     t2=~x4+.9*x5+.9*x6
                     t3=~x7+.9*x8+.9*x9"
model_data <- lavaan::simulateData(population_model, sample.nobs = 1000)
model_data <- model_data[sample(1:1000, 1000, TRUE), ]
model_data <- rbind(model_data, model_data, model_data)
model_data$method <- c(rep("m1", 1000), rep("m2", 1000), rep("m3", 1000))
model_data$id <- rep(1:1000, 3)
key_mtmm <- list(t1 = paste0("x", 1:3), t2 = paste0("x", 4:6), t3 = paste0("x", 7:9))
```

``` r
plot_mtmm(df = model_data, key = key_mtmm, method = "method", subject = "id")
```

![MTMM matrix of three traits under three methods, in one triangle of
blocks: the reliabilities are about .75, the validities between methods
are 1 because the methods are copies of the same data, and the
correlations between different traits are near
0.](GLM_RELIABILITY_files/figure-html/mtmm_plot-1.png)

Here, the same three latent traits were simply duplicated across three
“methods” (`m1`–`m3` are actually identical copies of the same data), so
this is a best-case, idealized MTMM: monotrait-monomethod cells
(diagonal, reliability) and monotrait-heteromethod cells (convergent
validity) should both come out high, since there’s no real method
variance in this simulation.

`key_to_cfa_model` converts the same `key` list format into `lavaan` CFA
syntax, for fitting a formal confirmatory model on the same trait
structure:

``` r
cat(key_to_cfa_model(key_mtmm))
```

    ## t1 =~ x1+x2+x3 
    ##  t2 =~ x4+x5+x6 
    ##  t3 =~ x7+x8+x9

## Variance Components and the Reliability of Repeated Measures

`extract_components` pulls variance components out of a
[`mixlm::lm`](https://rdrr.io/pkg/mixlm/man/lm.html) mixed model whose
effects are random (`r(...)`), reporting each component’s percentage of
total variance. Here 20 people answer 3 items at 4 time points. For
`compute_shrout` the model needs all six effects: person, item, time and
their three two-way interactions, written as every pair of the three
crossed. Without one of them, such as time by item, that effect merges
into the error, which changes all the components and so the
coefficients.

``` r
set.seed(12345)
design <- expand.grid(time = 1:4, item = 1:3, person = 1:20)
# stable differences between people
person <- stats::rnorm(n = 20)
# people change differently over time
person_time <- matrix(data = stats::rnorm(n = 80, sd = 0.7), nrow = 20)
# people answer the items differently
person_item <- matrix(data = stats::rnorm(n = 60, sd = 0.4), nrow = 20)
# the items change differently over time
time_item <- matrix(data = stats::rnorm(n = 12, sd = 0.3), nrow = 4)
response <- person[design$person] + 0.5 * design$time + 0.3 * design$item +
  person_time[cbind(design$person, design$time)] +
  person_item[cbind(design$person, design$item)] +
  time_item[cbind(design$time, design$item)] +
  stats::rnorm(n = nrow(x = design), sd = 0.5)
design <- change_data_type(df = design, type = "factor")
design$response <- response
model_vc <- mixlm::lm(
  formula = response ~ r(time) * r(person) + r(item) * r(person) + r(time) * r(item),
  data = design
)
result_vc <- extract_components(model = model_vc)
result_vc$components
```

    ##     component         VC vc_percent
    ## 1        time 0.39985325  16.345354
    ## 2      person 0.83148578  33.989794
    ## 3        item 0.12830484   5.244894
    ## 4 time:person 0.64607819  26.410632
    ## 5 person:item 0.15156499   6.195732
    ## 6   time:item 0.06070974   2.481716
    ## 7   Residuals 0.22828392   9.331878

``` r
result_vc$plot
```

![Bar chart of the percentage of variance of each component: person 34%,
time by person 26%, time 16%, residuals 9%, person by item 6%, item 5%
and time by item
2%.](GLM_RELIABILITY_files/figure-html/variance_components-1.png)

`compute_shrout` then converts these variance components into the five
reliability coefficients of the formulas above, with m = 3 items and k =
4 time points:

``` r
vc <- stats::setNames(object = result_vc$components$VC, nm = result_vc$components$component)
compute_shrout(
  sperson = vc[["person"]], spersonitem = vc[["person:item"]], stime = vc[["time"]],
  spersontime = vc[["time:person"]], serror = vc[["Residuals"]], m = 3, k = 4
)
```

    ##   measure    result                                                                        description
    ## 1     r1f 0.9205777        Reliability (between persons) of the m-item average at one fixed time point
    ## 2     r1r 0.4401161       Reliability (between persons) of the m-item average at one random time point
    ## 3     rkf 0.9788868  Reliability (between persons) of the average over m items and k fixed time points
    ## 4     rkr 0.7587070 Reliability (between persons) of the average over m items and k random time points
    ## 5      rc 0.8946310                                             Reliability (within persons) of change

[`psych::multilevel.reliability`](https://rdrr.io/pkg/psych/man/multilevel.reliability.html)
gives the same rkf, r1r, rkr and rc from the same answers in wide form,
one row per person and time point. It does not report r1f, which is rkf
with k = 1.

``` r
wide <- stats::reshape(
  data = data.frame(
    person = as.numeric(x = design$person), time = as.numeric(x = design$time),
    item = as.numeric(x = design$item), response = design$response
  ),
  idvar = c("person", "time"), timevar = "item", direction = "wide"
)
psych_vc <- psych::multilevel.reliability(
  x = wide, grp = "person", Time = "time", items = c("response.1", "response.2", "response.3"),
  lmer = FALSE, lme = FALSE, alpha = FALSE, plot = FALSE
)
unlist(x = psych_vc[c("RkF", "R1R", "RkR", "Rc")])
```

    ##       RkF       R1R       RkR        Rc 
    ## 0.9788868 0.4401161 0.7587070 0.8946310

- **r1f/r1r**: reliability of the 3-item average at *one* time point,
  fixed or random.
- **rkf/rkr**: reliability of the average over 3 items and 4 time
  points: higher than at one time point, since averaging reduces error.
- **rc**: reliability of *change* within a person over time, a different
  question from the others (can the scale detect that a person’s score
  changed?), tied to the person by time variance.

------------------------------------------------------------------------

## Conclusion

`compute_raw_alpha`/`compute_alpha_diagnostics`/`report_alpha` cover
classical internal-consistency reliability at both the scale and item
level; `plot_mtmm`/`key_to_cfa_model` extend reliability into a full
construct-validity design distinguishing convergent from discriminant
validity; and `extract_components`/`compute_shrout` bring in
generalizability theory for measurement designs with multiple facets of
variation (items and time points), producing reliability coefficients
tailored to exactly how the scores will be used.

------------------------------------------------------------------------

*Rendered with R 4.6.2*
