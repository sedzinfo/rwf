# Logistic regression

## Description

This shows the output of logistic regression functions from the package
rwf. The functions include the logistic response function, a plot of a
fitted logistic model against its predictors, a likelihood-ratio test
for comparing nested models, and a full diagnostic report
(`report_logistic`) covering pseudo-R², coefficients, residual
diagnostics, and confusion-matrix-based classification performance.

Installation instructions for rwf can be found
[here](https://github.com/sedzinfo/rwf)

The code can be found
[here](https://github.com/sedzinfo/rwf/blob/main/rwf/R/GLM_LOGISTIC_REGRESSION.R)

## Theoretical Background

### The logistic function

Logistic regression models the probability of a binary outcome as

P(y=1\mid x) = \frac{1}{1+e^{-(\beta_0+\beta_1 x)}}

which maps any real-valued linear predictor onto the (0,1) probability
range via the S-shaped logistic curve.

### Maximum likelihood, deviance, and pseudo-R²

Unlike OLS regression, logistic regression coefficients are found by
**maximum likelihood** — the coefficients that make the observed 0/1
outcomes most probable. **Deviance** (-2 \times log-likelihood) plays
the role that residual sum of squares plays in OLS; it follows a \chi^2
distribution and can be tested for significance.

Because there’s no single, universally agreed-upon R^2 for logistic
regression (unlike OLS, where R^2 has one unambiguous definition),
several **pseudo-R^2** measures exist, all comparing the fitted model’s
deviance to the null (intercept-only) model’s deviance:

- **Hosmer-Lemeshow R^2_L**: 1 -
  \text{deviance}\_{model}/\text{deviance}\_{null} — the proportional
  reduction in deviance.
- **Cox and Snell R^2\_{CS}**: based on the likelihood ratio, but capped
  below 1 even for a perfect model.
- **Nagelkerke R^2_N**: a rescaling of Cox & Snell that stretches it to
  reach a true maximum of 1.

### The likelihood-ratio test

To test whether an additional predictor (or set of predictors)
significantly improves a model, compare the deviance of two *nested*
models:

X^2 = \text{deviance}\_{smaller} - \text{deviance}\_{larger} \sim
\chi^2\_{df}

with degrees of freedom equal to the difference in the number of
parameters between the two models. A significant result means the larger
model fits significantly better than the smaller one.

### Diagnostics

Logistic regression carries over the same influence diagnostics as OLS —
standardized/studentized residuals, `dfbeta`, hat values (leverage), and
VIF (multicollinearity) — interpreted the same way, but computed on the
deviance/Pearson residual scale rather than raw residuals.

------------------------------------------------------------------------

## The Logistic Function

``` r
x <- -10:10
plot(x, compute_y_logistic(intercept = 0, coefficient = 1, x = x), type = "l",
     xlab = "x", ylab = "P(y=1)", main = "Logistic function (intercept=0, coefficient=1)")
grid()
abline(h = .5, lty = 2)
```

![S-shaped logistic curve of P(y=1) against x from -10 to 10: it crosses
the dashed line at 0.5 at x =
0.](GLM_LOGISTIC_REGRESSION_files/figure-html/compute_y_logistic-1.png)

The curve crosses P=0.5 exactly at
x=-\text{intercept}/\text{coefficient} (here, x=0); larger `coefficient`
values make the transition steeper.

## Plotting a Fitted Model

`plot_logistic_model` overlays a fitted logistic curve for every
predictor in a data frame against a single binary outcome, letting you
compare how strongly each predictor separates the two outcome classes.

``` r
set.seed(12345)
df <- data.frame(
  outcome = c(rep(1, 10), rep(0, 10)),
  pd1 = c(rep(1, 11), rep(0, 9)),
  pd2 = c(rep(1, 9), rep(0, 11)),
  pc1 = c(rnorm(10, mean = 5), rnorm(10, mean = 10)),
  pc2 = c(rnorm(10, mean = 5), rnorm(10, mean = 20))
)
plot_logistic_model(df = df, base_size = 15)
```

![Fitted logistic curves of the outcome against each of the four
predictors, with the observations as points sized by count: the curves
of the binary predictors pd1 and pd2 jump between 0 and 1, and those of
pc1 and pc2 fall steeply from 1 to 0 at about 7.5 and
12.5.](GLM_LOGISTIC_REGRESSION_files/figure-html/plot_logistic_model-1.png)

`pc2` separates the two outcome groups far more sharply than `pc1`
(means 5 vs. 20, rather than 5 vs. 10) — its fitted curve accordingly
rises more steeply, visually previewing that it will be the stronger
predictor once modeled formally.

## Comparing Nested Models

`output_compare_model_logistic` runs the likelihood-ratio test described
above between two fitted `glm` models.

The models from here on use the built-in `infert` data. They predict
`case` (1 for the 83 women with infertility, 0 for the 165 controls)
from their number of earlier spontaneous and induced abortions. In
`infert`, each case was matched with two controls of the same age,
parity and education, so these three variables can’t predict `case`, and
`stratum` only numbers the matched sets. Matched data are best analyzed
with conditional logistic regression
([`survival::clogit()`](https://rdrr.io/pkg/survival/man/clogit.html));
the models here show the functions.

``` r
model_spontaneous <- glm(case ~ spontaneous, data = infert, family = binomial)
model_induced     <- glm(case ~ induced, data = infert, family = binomial)
model_both        <- glm(case ~ spontaneous + induced, data = infert, family = binomial)

anova(model_spontaneous, model_both, test = "Chisq")
```

    ## Analysis of Deviance Table
    ## 
    ## Model 1: case ~ spontaneous
    ## Model 2: case ~ spontaneous + induced
    ##   Resid. Df Resid. Dev Df Deviance Pr(>Chi)  
    ## 1       246     283.76                       
    ## 2       245     279.61  1   4.1497  0.04164 *
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

``` r
output_compare_model_logistic(model1 = model_spontaneous, model2 = model_both)
```

    ##        X^2 df          p
    ## 1 4.149652  1 0.04164309

``` r
output_compare_model_logistic(model1 = model_induced, model2 = model_both)
```

    ##        X^2 df            p
    ## 1 36.48675  1 1.537073e-09

``` r
output_compare_model_logistic(model1 = model_induced, model2 = model_spontaneous)
```

    ##       X^2 df p
    ## 1 32.3371  0 0

[`anova()`](https://rdrr.io/r/stats/anova.html) gives the same test as
the first comparison: adding `induced` to `spontaneous` improves the
model. Note the last comparison: `model1` and `model2` here are **not
nested** (`induced` and `spontaneous` are different, non-overlapping
predictor sets) — the likelihood-ratio test’s \chi^2 approximation is
only valid for nested models, so a non-nested comparison like this one
should not be interpreted as a formal significance test, only as a raw
deviance difference. Here both models have the same number of
parameters, so df is 0 and the p value means nothing.

## Full Model Report

`report_logistic` runs the model through a comprehensive diagnostic
pipeline: pseudo-R^2, coefficient table, residual/influence diagnostics,
VIF, and confusion-matrix-based classification performance (with an
optimal cut-point search).

The models predict `case` from the number of earlier spontaneous
abortions, and from the numbers of spontaneous and induced abortions
together, as in [Comparing Nested Models](#comparing-nested-models).

``` r
model_simple <- glm(case ~ spontaneous, data = infert, family = binomial)
model_two    <- glm(case ~ spontaneous + induced, data = infert, family = binomial)
result_simple <- report_logistic(model = model_simple)
```

![Four diagnostic panels for case ~ spontaneous: residuals against
predicted values, normal Q-Q plot of the standardized deviance
residuals, scale-location, and standardized Pearson residuals against
leverage.](GLM_LOGISTIC_REGRESSION_files/figure-html/report_logistic-1.png)![Proportion
correct against cut point for case ~ spontaneous: the overall rate is
0.68 up to a cut of about 0.43 and 0.71 above it; vertical lines mark
the cut points the report picks, from 0.20 to
0.42.](GLM_LOGISTIC_REGRESSION_files/figure-html/report_logistic-2.png)![Density
curves of the predicted probabilities of case ~ spontaneous for controls
(0) and cases (1): they overlap heavily, and the controls gather near
0.2.](GLM_LOGISTIC_REGRESSION_files/figure-html/report_logistic-3.png)

``` r
result_two    <- report_logistic(model = model_two)
```

![The same four diagnostic panels for case ~ spontaneous +
induced.](GLM_LOGISTIC_REGRESSION_files/figure-html/report_logistic-4.png)![Proportion
correct against cut point for case ~ spontaneous + induced: the overall
rate rises from 0.55 to about 0.71; vertical lines mark the cut points
the report picks, about 0.30 to
0.37.](GLM_LOGISTIC_REGRESSION_files/figure-html/report_logistic-5.png)![Density
curves of the predicted probabilities of case ~ spontaneous + induced:
the controls peak near 0.2 and the cases spread further to the right,
with much
overlap.](GLM_LOGISTIC_REGRESSION_files/figure-html/report_logistic-6.png)

``` r
result_simple$result_X2_logistic
```

    ##   Chi.Squared df            p        R2
    ## 1    32.40948  1 1.248758e-08 0.1025061
    ##                                                                                                                                                                                               Note
    ## 1 Likelihood-ratio chi-square test of the model against the intercept-only model: significance indicates that the model predicts the outcome better than the intercept alone. R2 is McFadden's R^2

``` r
result_simple$result_R2_logistic
```

    ##                                                                Test Statistic                                        Notes
    ## 1 McFadden R^2 (likelihood ratio R^2: 1 - deviance / null deviance) 0.1025061                                             
    ## 2                                                 Cox and Snell R^2 0.1225044 Cox and Snell R^2 never reaches maximum of 1
    ## 3                                                    Nagelkerke R^2 0.1700184

``` r
result_simple$coefficients
```

    ##              Estimate Std. Error  z value     Pr(>|z|) Odds Ratio
    ## (Intercept) -1.373926  0.1979629 -6.94032 3.912129e-12  0.2531112
    ## spontaneous  1.063853  0.1963839  5.41721 6.053616e-08  2.8975134

``` r
result_two$VIF
```

    ##                  VIF
    ## spontaneous 1.146697
    ## induced     1.146697

- **`result_X2_logistic`**: the omnibus test of the full model against
  the null (intercept-only) model — analogous to the F-test in OLS
  regression.
- **`result_R2_logistic`**: all three pseudo-R^2 measures side by side.
- **`coefficients`**: standard `glm` coefficient table (estimate, SE, z,
  p).
- **`VIF`**: only populated when the model has more than one predictor —
  flags multicollinearity among predictors (values above 10 are
  conventionally considered problematic). Here both are about 1.1: the
  numbers of spontaneous and induced abortions are only weakly related.

### Validation on held-out data

`report_logistic` accepts a `validation_data` argument to evaluate
classification performance on data the model wasn’t fit to, rather than
on its own training data (which otherwise gives an optimistic,
resubstitution estimate of accuracy). Here the model is fitted to a
random two thirds of `infert` (165 rows) and validated on the other 83
rows:

``` r
set.seed(12345)
rows <- sample(nrow(infert), size = 165)
infert_train <- infert[rows, ]
infert_validation <- infert[-rows, ]
model_train <- glm(case ~ spontaneous + induced, data = infert_train, family = binomial)
result_validated <- report_logistic(model = model_train, validation_data = infert_validation)
```

![The four diagnostic panels for case ~ spontaneous + induced, fitted to
the 165 training
rows.](GLM_LOGISTIC_REGRESSION_files/figure-html/validation-1.png)![Proportion
correct against cut point on the 83 held-out rows: the overall rate
rises from about 0.53 to 0.72; vertical lines mark the cut points the
report picks, about 0.73 to
0.78.](GLM_LOGISTIC_REGRESSION_files/figure-html/validation-2.png)![Density
curves of the predicted probabilities on the 83 held-out rows: the
controls peak near 0.2 and the cases spread evenly from 0.2 to 0.8, with
much
overlap.](GLM_LOGISTIC_REGRESSION_files/figure-html/validation-3.png)

With `validation_data`, the classification plots above (performance at
each cut-off, and separability) come from the 83 held-out rows, and so
do the confusion matrices the report prints (hidden here). The
coefficients, pseudo-R^2 and residual statistics still describe the
model on its 165 training rows, as `score_descriptives` shows:

``` r
result_validated$score_descriptives
```

    ##                  variable   n          mean          sd       median       trimmed         mad         min        max       range       skew   kurtosis           se        IQR        Q0.1
    ## 1           variable.case 165  3.454545e-01 0.476963790  0.000000000  3.082707e-01 0.000000000  0.00000000 1.00000000  1.00000000  0.6441110 -1.5946757 0.0371315807 1.00000000  0.00000000
    ## 2    variable.spontaneous 165  5.878788e-01 0.732418969  0.000000000  4.887218e-01 0.000000000  0.00000000 2.00000000  2.00000000  0.8070495 -0.7288907 0.0570187394 1.00000000  0.00000000
    ## 3        variable.induced 165  5.515152e-01 0.727559071  0.000000000  4.436090e-01 0.000000000  0.00000000 2.00000000  2.00000000  0.9077827 -0.5766021 0.0566403969 1.00000000  0.00000000
    ## 4                 weights 165  1.869824e-01 0.042751504  0.184375855  1.856484e-01 0.071017291  0.13647535 0.24965503  0.11317968  0.2807602 -1.4348447 0.0033282001 0.10698964  0.13647535
    ## 5           prior_weights 165  1.000000e+00 0.000000000  1.000000000  1.000000e+00 0.000000000  1.00000000 1.00000000  0.00000000        NaN        NaN 0.0000000000 0.00000000  1.00000000
    ## 6       linear_predictors 165 -7.269176e-01 0.920167520 -1.131807357 -8.327957e-01 0.746911051 -1.63559196 1.23504406  2.87063601  0.7662121 -0.6606575 0.0716349443 1.30937186 -1.63559196
    ## 7                 effects 165  2.939174e-02 1.097370534 -0.353827983 -3.595053e-02 0.673202534 -4.84779596 3.29016100  8.13795696  0.1674439  1.6245337 0.0854301802 1.41026048 -0.90401049
    ## 8                  fitted 165  3.454545e-01 0.198423663  0.243827714  3.196420e-01 0.119737675  0.16306576 0.77470018  0.61163442  0.8935065 -0.4683236 0.0154472612 0.25609486  0.16306576
    ## 9               residuals 165 -3.188304e-02 2.328610973 -1.194837002 -3.139088e-01 0.781047516 -4.43853000 6.13249532 10.57102533  0.9551617  0.0825026 0.1812821184 2.69658002 -1.72164633
    ## 10 standardized_residuals 165 -6.850361e-03 1.004296852 -0.444694443 -9.471544e-02 0.608217576 -1.88763767 2.28239215  4.17002982  0.7208020 -0.5140043 0.0781844039 1.19686982 -0.85493158
    ## 11      student_residuals 165 -6.850361e-03 1.004296852 -0.444694443 -9.471544e-02 0.608217576 -1.88763767 2.28239215  4.17002982  0.7208020 -0.5140043 0.0781844039 1.19686982 -0.85493158
    ## 12     dfbeta.(Intercept) 165  5.630797e-06 0.023674936 -0.006633436 -4.167302e-03 0.016678975 -0.03317102 0.09178570  0.12495672  1.8005624  3.6289380 0.0018430912 0.02404152 -0.01860924
    ## 13     dfbeta.spontaneous 165 -1.113544e-05 0.020841240  0.004831330  3.378910e-03 0.008594829 -0.08533552 0.02860317  0.11393868 -1.7617533  2.9570524 0.0016224883 0.01411497 -0.03115700
    ## 14         dfbeta.induced 165 -1.361487e-05 0.020429376  0.003832521  7.149794e-05 0.010282234 -0.06240553 0.06475406  0.12715959  0.1938390  2.6231355 0.0015904247 0.02744553 -0.02087994
    ## 15                 dffits 165 -3.083757e-03 0.137273634 -0.054403977 -9.300005e-03 0.069005276 -0.35939445 0.31306378  0.67245823  0.3601815 -0.1283694 0.0106867379 0.20198872 -0.10094740
    ## 16              hatvalues 165  1.818182e-02 0.008788899  0.014746394  1.703614e-02 0.003076303  0.01040740 0.05158736  0.04117995  1.4504502  1.8840457 0.0006842149 0.01524643  0.01040740
    ##           Q0.25         Q0.5        Q0.75       Q0.9
    ## 1   0.000000000  0.000000000  1.000000000 1.00000000
    ## 2   0.000000000  0.000000000  1.000000000 2.00000000
    ## 3   0.000000000  0.000000000  1.000000000 2.00000000
    ## 4   0.136475349  0.184375855  0.243464992 0.24346499
    ## 5   1.000000000  1.000000000  1.000000000 1.00000000
    ## 6  -1.635591959 -1.131807357 -0.326220102 0.98315175
    ## 7  -0.546311982 -0.353827983  0.863948502 1.78257265
    ## 8   0.163065758  0.243827714  0.419160614 0.72773315
    ## 9  -1.322449947 -1.194837002  1.374130073 3.41504204
    ## 10 -0.576486904 -0.444694443  0.620382921 1.54657869
    ## 11 -0.576486904 -0.444694443  0.620382921 1.54657869
    ## 12 -0.017883250 -0.006633436  0.006158265 0.02578720
    ## 13 -0.003486511  0.004831330  0.010628463 0.02258692
    ## 14 -0.018105484  0.003832521  0.009340050 0.01306576
    ## 15 -0.096853155 -0.054403977  0.105135570 0.20591187
    ## 16  0.012671456  0.014746394  0.027917887 0.02975052

## Family Robustness

Because `report_logistic` operates on the generic `glm` object, it works
across GLM families beyond binomial — though pseudo-R^2 and the
confusion-matrix performance metrics are only meaningful for binary
outcomes:

``` r
model_gaussian <- glm(case ~ spontaneous, data = infert, family = gaussian)
model_poisson  <- glm(case ~ spontaneous, data = infert, family = poisson)
result_gaussian <- report_logistic(model = model_gaussian)
```

![Four diagnostic panels for the gaussian model of case ~ spontaneous:
residuals against predicted values, normal Q-Q plot, scale-location, and
standardized Pearson residuals against
leverage.](GLM_LOGISTIC_REGRESSION_files/figure-html/other_families-1.png)![Proportion
correct against cut point for the gaussian model: the overall rate is
0.68 up to a cut of about 0.43 and 0.71 above it; vertical lines mark
the cut points the report
picks.](GLM_LOGISTIC_REGRESSION_files/figure-html/other_families-2.png)![Density
curves of the fitted values of the gaussian model for controls (0) and
cases (1): they overlap heavily, and the controls gather near
0.2.](GLM_LOGISTIC_REGRESSION_files/figure-html/other_families-3.png)

``` r
result_poisson  <- report_logistic(model = model_poisson)
```

![The same four diagnostic panels for the poisson model, whose predicted
values are on the log scale, from -1.6 to
-0.4.](GLM_LOGISTIC_REGRESSION_files/figure-html/other_families-4.png)![Proportion
correct against cut point for the poisson model: the same pattern, with
the step at a cut of about
0.39.](GLM_LOGISTIC_REGRESSION_files/figure-html/other_families-5.png)![Density
curves of the fitted values of the poisson model for controls and cases:
they overlap heavily, and the controls gather near
0.2.](GLM_LOGISTIC_REGRESSION_files/figure-html/other_families-6.png)

``` r
result_gaussian$logistic_output
```

    ##        AIC df.residual df.null deviance null.deviance epsilon   tol qr.rank rank maxit iteration  method converged boundary trace
    ## 1 302.0308         246     247 47.90521      55.22177   1e-08 1e-11       2    2    25         2 glm.fit      TRUE    FALSE FALSE

``` r
result_poisson$logistic_output
```

    ##       AIC df.residual df.null deviance null.deviance epsilon   tol qr.rank rank maxit iteration  method converged boundary trace
    ## 1 332.002         246     247  162.002      181.7016   1e-08 1e-11       2    2    25         5 glm.fit      TRUE    FALSE FALSE

------------------------------------------------------------------------

## Conclusion

`compute_y_logistic` and `plot_logistic_model` make the shape of the
fitted response curve visible and comparable across predictors;
`output_compare_model_logistic` formalizes whether adding predictors
significantly improves fit (for genuinely nested models); and
`report_logistic` bundles pseudo-R^2, coefficients, influence
diagnostics, and out-of-sample classification performance into a single
report suitable for a full model write-up.

------------------------------------------------------------------------

*Rendered with R 4.6.2*
