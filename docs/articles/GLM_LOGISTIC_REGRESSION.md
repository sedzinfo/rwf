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

`x`` ``<-`` ``-``10``:``10`` `[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``x``, `[`compute_y_logistic`](https://sedzinfo.github.io/rwf/reference/compute_y_logistic.md)`(``intercept ``=`` ``0``, coefficient ``=`` ``1``, x ``=`` ``x``)``, type ``=`` ``"l"``,`` `` xlab ``=`` ``"x"``, ylab ``=`` ``"P(y=1)"``, main ``=`` ``"Logistic function (intercept=0, coefficient=1)"``)`` `[`grid`](https://rdrr.io/r/graphics/grid.html)`(``)`` `[`abline`](https://rdrr.io/r/graphics/abline.html)`(``h ``=`` ``.5``, lty ``=`` ``2``)`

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

[`set.seed`](https://rdrr.io/r/base/Random.html)`(``12345``)`` ``df`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`` `` outcome ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``, ``10``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``, ``10``)``)``,`` `` pd1 ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``, ``11``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``, ``9``)``)``,`` `` pd2 ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``, ``9``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``, ``11``)``)``,`` `` pc1 ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``10``, mean ``=`` ``5``)``, `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``10``, mean ``=`` ``10``)``)``,`` `` pc2 ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``10``, mean ``=`` ``5``)``, `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``10``, mean ``=`` ``20``)``)`` ``)`` `[`plot_logistic_model`](https://sedzinfo.github.io/rwf/reference/plot_logistic_model.md)`(``df ``=`` ``df``, base_size ``=`` ``15``)`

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

`model_spontaneous`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``case`` ``~`` ``spontaneous``, data ``=`` ``infert``, family ``=`` ``binomial``)`` ``model_induced`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``case`` ``~`` ``induced``, data ``=`` ``infert``, family ``=`` ``binomial``)`` ``model_both`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``case`` ``~`` ``spontaneous`` ``+`` ``induced``, data ``=`` ``infert``, family ``=`` ``binomial``)`` `` `[`anova`](https://rdrr.io/r/stats/anova.html)`(``model_spontaneous``, ``model_both``, test ``=`` ``"Chisq"``)`

    ## Analysis of Deviance Table
    ## 
    ## Model 1: case ~ spontaneous
    ## Model 2: case ~ spontaneous + induced
    ##   Resid. Df Resid. Dev Df Deviance Pr(>Chi)  
    ## 1       246     283.76                       
    ## 2       245     279.61  1   4.1497  0.04164 *
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

[`output_compare_model_logistic`](https://sedzinfo.github.io/rwf/reference/output_compare_model_logistic.md)`(``model1 ``=`` ``model_spontaneous``, model2 ``=`` ``model_both``)`

    ##        X^2 df          p
    ## 1 4.149652  1 0.04164309

[`output_compare_model_logistic`](https://sedzinfo.github.io/rwf/reference/output_compare_model_logistic.md)`(``model1 ``=`` ``model_induced``, model2 ``=`` ``model_both``)`

    ##        X^2 df            p
    ## 1 36.48675  1 1.537073e-09

[`output_compare_model_logistic`](https://sedzinfo.github.io/rwf/reference/output_compare_model_logistic.md)`(``model1 ``=`` ``model_induced``, model2 ``=`` ``model_spontaneous``)`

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

`model_simple`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``case`` ``~`` ``spontaneous``, data ``=`` ``infert``, family ``=`` ``binomial``)`` ``model_two`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``case`` ``~`` ``spontaneous`` ``+`` ``induced``, data ``=`` ``infert``, family ``=`` ``binomial``)`` ``result_simple`` ``<-`` `[`report_logistic`](https://sedzinfo.github.io/rwf/reference/report_logistic.md)`(``model ``=`` ``model_simple``)`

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

`result_two`` ``<-`` `[`report_logistic`](https://sedzinfo.github.io/rwf/reference/report_logistic.md)`(``model ``=`` ``model_two``)`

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

`result_simple``$``result_X2_logistic`

    ##   Chi.Squared df         p           R2                                                                                  Note
    ## 1 0.002289413  2 0.9988559 7.241058e-06 Significance indicates that the model is better than chance at predicting the outcome

`result_simple``$``result_R2_logistic`

    ##                      Test    Statistic                                        Notes
    ## 1 Hosmer and Lemeshow R^2 7.241058e-06                                             
    ## 2       Cox and Snell R^2 9.231463e-06 Cox and Snell R^2 never reaches maximum of 1
    ## 3          Nagelkerke R^2 1.281193e-05

`result_simple``$``coefficients`

    ##                       Estimate Std. Error       z value  Pr(>|z|) Odds Ratio
    ## (Intercept)      -6.931472e-01  0.6123723 -1.131905e+00 0.2576745   0.500000
    ## education6-11yrs  1.420151e-15  0.6422615  2.211173e-15 1.0000000   1.000000
    ## education12+ yrs  1.290340e-02  0.6431391  2.006316e-02 0.9839930   1.012987

`result_two``$``VIF`

    ##           VIF.GVIF VIF.Df VIF.GVIF^(1/(2*Df))
    ## education 4.619274      2            1.466032
    ## stratum   4.619274      1            2.149250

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

[`set.seed`](https://rdrr.io/r/base/Random.html)`(``12345``)`` ``rows`` ``<-`` `[`sample`](https://rdrr.io/r/base/sample.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``infert``)``, size ``=`` ``165``)`` ``infert_train`` ``<-`` ``infert``[``rows``, ``]`` ``infert_validation`` ``<-`` ``infert``[``-``rows``, ``]`` ``model_train`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``case`` ``~`` ``spontaneous`` ``+`` ``induced``, data ``=`` ``infert_train``, family ``=`` ``binomial``)`` ``result_validated`` ``<-`` `[`report_logistic`](https://sedzinfo.github.io/rwf/reference/report_logistic.md)`(``model ``=`` ``model_train``, validation_data ``=`` ``infert_validation``)`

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

`result_validated``$``score_descriptives`

    ##                   variable   n          mean           sd        median       trimmed          mad          min         max        range       skew   kurtosis           se          IQR          Q0.1
    ## 1            variable.case 248  3.346774e-01 0.4728318263  0.000000e+00  2.950000e-01 0.000000e+00  0.000000000  1.00000000 1.0000000000  0.6964673 -1.5210177 3.002485e-02 1.000000e+00  0.000000e+00
    ## 2                  weights 248  2.226665e-01 0.0004747636  2.222223e-01  2.226591e-01 8.230083e-17  0.222222304  0.22317189 0.0009495893  0.1285204 -1.9914639 3.014752e-05 9.495893e-04  2.222223e-01
    ## 3            prior_weights 248  1.000000e+00 0.0000000000  1.000000e+00  1.000000e+00 0.000000e+00  1.000000000  1.00000000 0.0000000000        NaN        NaN 0.000000e+00 0.000000e+00  1.000000e+00
    ## 4        linear_predictors 248 -6.871117e-01 0.0064512811 -6.931472e-01 -6.872116e-01 2.139822e-15 -0.693147181 -0.68024378 0.0129034048  0.1285204 -1.9914639 4.096568e-04 1.290340e-02 -6.931472e-01
    ## 5                  effects 248 -5.585842e-02 1.0518897085 -7.048764e-01 -1.485036e-01 1.548553e-01 -1.110883085  5.10589576 6.2167788482  1.0428914  0.5662443 6.679506e-02 2.116802e+00 -8.093249e-01
    ## 6                   fitted 248  3.346774e-01 0.0014366878  3.333333e-01  3.346552e-01 3.292033e-16  0.333333333  0.33620690 0.0028735632  0.1285204 -1.9914639 9.122977e-05 2.873563e-03  3.333333e-01
    ## 7                residuals 248 -1.864443e-13 2.1234938819 -1.500000e+00 -1.792208e-01 9.627273e-03 -1.506493506  3.00000000 4.5064935065  0.6965010 -1.5209094 1.348420e-01 4.480852e+00 -1.506494e+00
    ## 8   standardized_residuals 248 -8.848036e-14 1.0082815141 -7.100716e-01 -8.483263e-02 6.967550e-03 -0.738548946  1.47709789 2.2156468376  0.6965936 -1.5204359 6.402594e-02 2.125986e+00 -7.147712e-01
    ## 9        student_residuals 248 -8.848036e-14 1.0082815141 -7.100716e-01 -8.483263e-02 6.967550e-03 -0.738548946  1.47709789 2.2156468376  0.6965936 -1.5204359 6.402594e-02 2.125986e+00 -7.147712e-01
    ## 10      dfbeta.(Intercept) 248 -9.193059e-16 0.0425065364  7.190848e-17  5.057895e-18 2.279317e-17 -0.136363636  0.27272727 0.4090909091  3.1951270 27.7505040 2.699168e-03 2.310992e-16 -1.723265e-16
    ## 11 dfbeta.education6-11yrs 248  1.020669e-16 0.0442853231 -1.113387e-16 -7.563025e-04 1.868824e-02 -0.272727273  0.13636364 0.4090909091 -2.8030574 23.1187749 2.812121e-03 1.260504e-02 -1.260504e-02
    ## 12 dfbeta.education12+ yrs 248  2.329992e-16 0.0443387650 -4.295842e-17 -7.591249e-04 1.942198e-02 -0.272727273  0.13636364 0.4090909091 -2.7919628 22.9946877 2.815514e-03 1.309994e-02 -1.309994e-02
    ## 13                  dffits 248 -9.246580e-15 0.1142556982 -6.509217e-02 -7.827427e-03 2.313739e-03 -0.222680927  0.44536185 0.6680427798  1.0740114  1.8074494 7.255244e-03 1.968371e-01 -6.665276e-02
    ## 14               hatvalues 248  1.209677e-02 0.0160964997  8.620690e-03  8.482759e-03 4.260345e-04  0.008333333  0.08333333 0.0750000000  4.1832557 15.5640678 1.022129e-03 2.873563e-04  8.333333e-03
    ##            Q0.25          Q0.5         Q0.75          Q0.9
    ## 1   0.000000e+00  0.000000e+00  1.000000e+00  1.000000e+00
    ## 2   2.222223e-01  2.222223e-01  2.231719e-01  2.231719e-01
    ## 3   1.000000e+00  1.000000e+00  1.000000e+00  1.000000e+00
    ## 4  -6.931472e-01 -6.931472e-01 -6.802438e-01 -6.802438e-01
    ## 5  -8.093249e-01 -7.048764e-01  1.307477e+00  1.416444e+00
    ## 6   3.333333e-01  3.333333e-01  3.362069e-01  3.362069e-01
    ## 7  -1.506494e+00 -1.500000e+00  2.974359e+00  3.000000e+00
    ## 8  -7.147712e-01 -7.100716e-01  1.411215e+00  1.420143e+00
    ## 9  -7.147712e-01 -7.100716e-01  1.411215e+00  1.420143e+00
    ## 10 -1.438170e-16  7.190848e-17  8.728226e-17  8.728226e-17
    ## 11 -1.260504e-02 -1.113387e-16  2.198226e-16  2.521008e-02
    ## 12 -1.309994e-02 -4.295842e-17  8.591684e-17  2.586399e-02
    ## 13 -6.665276e-02 -6.509217e-02  1.301843e-01  1.315965e-01
    ## 14  8.333333e-03  8.620690e-03  8.620690e-03  8.620690e-03

## Family Robustness

Because `report_logistic` operates on the generic `glm` object, it works
across GLM families beyond binomial — though pseudo-R^2 and the
confusion-matrix performance metrics are only meaningful for binary
outcomes:

`model_gaussian`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``case`` ``~`` ``spontaneous``, data ``=`` ``infert``, family ``=`` ``gaussian``)`` ``model_poisson`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``case`` ``~`` ``spontaneous``, data ``=`` ``infert``, family ``=`` ``poisson``)`` ``result_gaussian`` ``<-`` `[`report_logistic`](https://sedzinfo.github.io/rwf/reference/report_logistic.md)`(``model ``=`` ``model_gaussian``)`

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

`result_poisson`` ``<-`` `[`report_logistic`](https://sedzinfo.github.io/rwf/reference/report_logistic.md)`(``model ``=`` ``model_poisson``)`

![The same four diagnostic panels for the poisson model, whose predicted
values are on the log scale, from -1.6 to
-0.4.](GLM_LOGISTIC_REGRESSION_files/figure-html/other_families-4.png)![Proportion
correct against cut point for the poisson model: the same pattern, with
the step at a cut of about
0.39.](GLM_LOGISTIC_REGRESSION_files/figure-html/other_families-5.png)![Density
curves of the fitted values of the poisson model for controls and cases:
they overlap heavily, and the controls gather near
0.2.](GLM_LOGISTIC_REGRESSION_files/figure-html/other_families-6.png)

`result_gaussian``$``logistic_output`

    ##        AIC df.residual df.null deviance null.deviance epsilon   tol qr.rank rank maxit iteration  method converged boundary trace
    ## 1 339.2775         245     247 55.22126      55.22177   1e-08 1e-11       3    3    25         2 glm.fit      TRUE    FALSE FALSE

`result_poisson``$``logistic_output`

    ##        AIC df.residual df.null deviance null.deviance epsilon   tol qr.rank rank maxit iteration  method converged boundary trace
    ## 1 353.7001         245     247 181.7001      181.7016   1e-08 1e-11       3    3    25         5 glm.fit      TRUE    FALSE FALSE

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
