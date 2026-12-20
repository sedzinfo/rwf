# TODO

## Package

- **`rwf/rwf/R` is behind `working_functions`**: the restyle of 2026-12-12 (7c8a839) is only
  in `working_functions`. Run `generate_package.R`, then rebuild the site. The `report_efa()`
  work of 2026-12-20 in [GLM_EFA.R](working_functions/GLM_EFA.R) is there too, and
  `tests/testthat/test-GLM_EFA.R` already tests it, so those tests fail until the copy.
- **pwf**: port the GLM_EFA.R work of 2026-12-20 to `pwf/src/pwf/glm_efa.py`: help comments on
  every sheet, Kaiser's (1974) MSA labels, adequacy tests on `model$r` with the harmonic N,
  `compute_parallel_analysis()`, `plot_parallel_analysis()`, `compute_item_checks()`,
  `compute_critical_loading()`, `compute_factor_reliability()`, NA instead of "" for blank
  loadings, the eigenvalues, sample size, reliability and score adequacy sheets, the model
  settings in the call sheet, the green-white-purple color scales, the plots returned instead of
  printed, the `correlation` argument of `plot_scree()`, the `print_plot` argument of
  `plot_loadings()`, and support for `principal()` models and correlation matrices without
  `n.obs`.
- **GLM_EFA.R leftovers** (your decision; kept because they may be notes):
  - `plot_loadings()`: `ncolours`, `colfunc` and `palette_color_complementary` serve only a
    commented-out `scale_fill_manual()` line, `names_order` only a commented-out line, and
    `if (is.null(xlim))` never runs, because `xlim` is ggplot2's function.
  - `report_efa()`: `instruction_communalities` and `instruction_kmo` are not used.
  - The loadings sheet puts the labels of the variance accounted rows (SS loadings, Proportion
    Var...) in a column named `row.names.model.Vaccounted.`; the `variable` column would do.
- `plot_histogram()` ([EXPLORE_ASSUMPTIONS.R](working_functions/EXPLORE_ASSUMPTIONS.R)) always
  prints its plots. `report_efa()` lets it draw on a null device; a `print_plot` argument, as in
  `plot_loadings()`, would be simpler.
- **Test leftovers**: `rwf/rwf/tests/testthat/testthat-problems.rds` is tracked, and
  `_snaps/` is an empty folder. testthat never reads them, and `.Rbuildignore` doesn't leave
  them out of the tarball.
- **CI** (`.github/workflows/r.yml`): Ubuntu only, and no `workflow_dispatch`.
- The `Title` in DESCRIPTION is not in title case. No `NEWS.md`.
- **Uppercase names**: `Var1` and `Var2` in [GLM_CORRELATION.R](working_functions/GLM_CORRELATION.R)
  (3 times) and [GLM_RELIABILITY.R](working_functions/GLM_RELIABILITY.R) (7), against
  AGENTS.md's "All function names and variables are lowercase" (2026-12-14). They are the
  default column names of `reshape2::melt()` on a matrix; `varnames = c("var1", "var2")` makes
  them lowercase.

## Bugs

- `increase_index()` ([GLM_IRT_T.R](working_functions/GLM_IRT_T.R), line 88): with
  `blocks = 1`, `for (i in 2:blocks)` runs for 2 and 1, and gives three rows in place of one.
- `rank3_to_triplets()` (line 315): errors with "replacement has 1 row, data has 0" when a
  response pattern doesn't occur in the data.
- `convert_excel_unix_timestamp()` ([FUNCTIONS_UNIX_TIME.R](working_functions/FUNCTIONS_UNIX_TIME.R)):
  reads Excel dates in the 1900 system (25569) but writes them in the 1904 system (24107), so
  the two results don't convert back to each other. The help page says so; check that it is
  meant.
- `plot_cfa()`: the "eq" plots fail for models without labels (caught, with a "Skipping"
  message).
- 52 tests are skipped with a reason that starts "rwf bug:" (grep `rwf bug` in
  `rwf/tests/testthat`). Each names a bug that is not fixed yet; the four above are among
  them.

## Calculation errors

Found on 2026-12-20 by comparing results with other packages and with the published formulas
on small examples. Each one was reproduced in R.

- `plot_roc()` ([FUNCTIONS_TRAIN_TEST.R](working_functions/FUNCTIONS_TRAIN_TEST.R), lines
  43-44): `pROC::roc()` picks the direction that gives the larger AUC (`direction = "auto"`), so
  the AUC is never below 50%. Predictions that rank the cases below the controls (true AUC 2.5%)
  get AUC 97.5% in both plots; only "Direction: >" in the caption hints at it.
- `report_correlation(method = "kendall")`
  ([GLM_CORRELATION.R](working_functions/GLM_CORRELATION.R), line 147): `psych::corr.test()`
  computes the p values of Kendall's tau with the t formula of Pearson's r (its default
  `normal = TRUE`), which is not a test of tau. mtcars mpg and qsec give p = .079, while
  `cor.test(method = "kendall")` gives .012; mpg and drat .0074 against .00024.
  `corr.test(normal = FALSE)` uses `cor.test()`. Spearman's p values agree with `cor.test()`.
- `compute_unidimensional_ability()` ([GLM_IRT_U.R](working_functions/GLM_IRT_U.R), lines
  72-123): Newton-Raphson takes full steps, so it can overshoot and stop at a limit of
  `lim_theta`, which looks like a valid estimate. Of 191 simulated 3PL response patterns (15
  items), 29 were more than .01 away from the maximum of the likelihood, for example -6 where the
  maximum is at -2.01. With the 2PL it was 1 of 168 (6 instead of 1.28).
- `report_normality_tests()` ([EXPLORE_ASSUMPTIONS.R](working_functions/EXPLORE_ASSUMPTIONS.R),
  line 476): the Kolmogorov-Smirnov row compares the data with a normal distribution that has
  the data's own mean and SD, while its note says "fully specified normal distribution". With
  estimated parameters the p values are far too large: on normal data p < .05 in 0 of 2,000
  samples (it should be about 5%), and exponential data (n = 40) give p = .39, against .052 for
  Lilliefors. The Lilliefors row is the valid test here.
- `report_ttests()` ([GLM_MEANS.R](working_functions/GLM_MEANS.R), line 265): the formula for
  `r` gives the point-biserial r only when `d` uses the n-weighted pooled SD, but `d` uses
  `sqrt((sd1^2 + sd2^2) / 2)` (lines 240-241). With unequal groups `r` is off: 10 and 40 cases
  give r = .074, while the correlation of the outcome with the group is .062. With equal groups
  the two SDs are the same.
- `compute_wilcoxon_effect_size()` ([GLM_MEANS.R](working_functions/GLM_MEANS.R), line 334): Z
  comes from the p value of `wilcox.test()`, which is exact for small samples without ties, so
  r = |Z| / sqrt(N) can exceed 1: two separate groups of 12 give r = 1.011 (rstatix .849). With
  `exact = FALSE, correct = FALSE` it matches rstatix and coin.
- `compute_aggregate()` ([EXPLORE_DESCRIPTIVES.R](working_functions/EXPLORE_DESCRIPTIVES.R),
  line 153): the "trimmed mean" row uses `mean(trim = .5)`, which is the median, so it repeats
  the median row (mtcars mpg by am: 17.3 and 22.8; the 10% trimmed means are 17.12 and 24.38).
  The help page says 50% trimmed mean; `compute_descriptives()` uses 10%. The descriptives of
  `report_factorial_anova()` come from it ([GLM_ANOVA.R](working_functions/GLM_ANOVA.R), line
  952).
- Calculation errors that the tests already skip as "rwf bug:" (see Bugs):
  `proportion_accurate()`'s weighted kappas with 10 or more categories (1-10 ratings: linear
  .396 instead of .651, squared .463 instead of .884; they also show in `plot_confusion()`),
  `plot_irt_onefactor()`'s item selection, `cfa_icc_index(nfactors = 1)`,
  `compute_residual_stats()`'s share of large residuals, `plot_mtmm()`'s pairing of rows,
  `confusion()` and `plot_confusion_extended()`'s level order, and `report_lda()`'s extra class.
- Failures rather than wrong numbers:
  - `report_regression()` ([GLM_LINEAR_REGRESSION.R](working_functions/GLM_LINEAR_REGRESSION.R),
    line 315) takes the coefficient table as `summary(model)[[4]]`. For a weighted `lm` the
    4th element is the residuals, so the report fails ("differing number of rows: 32, 3"). It
    also fails when a coefficient is aliased (NA), because `confint()` keeps that row.
  - `min_max_index()` ([FUNCTIONS.R](working_functions/FUNCTIONS.R), line 397) returns no
    indices when the vector has an NA.
- **Not checked yet.** The review of 2026-12-20 was stopped early to save tokens. Left, in
  order of how much they compute:
  - [GLM_RELIABILITY.R](working_functions/GLM_RELIABILITY.R), all of it: `compute_raw_alpha()`,
    `compute_alpha_diagnostics()`, `compute_mean_sd_alpha()`, `report_alpha()` (with reverse
    keying), `extract_components()`, `compute_shrout()` and `key_to_cfa_model()`. Compare with
    `psych::alpha()`, `psych::omega()` and `psych::multilevel.reliability()`.
  - [GLM_IRT_T.R](working_functions/GLM_IRT_T.R) from line 592: `compute_map()`,
    `extract_tirt_params()`, `score_tirt_pattern()`, `compute_solve()`, `score_tirt()` and
    `check_heywood()`, against thurstonianIRT and `lavaan::lavPredict()`. Before line 592:
    `icc_cfa()`, `compute_icc_thurstonian()`, `compute_ability()` and `compute_scores()`.
  - [GLM_VALIDITY.R](working_functions/GLM_VALIDITY.R): `compute_efa_cfa()` beyond its EFA
    loadings and item correlations (CFA fit indices and scores, reverse keying, the merged
    tables). [GLM_SEM.R](working_functions/GLM_SEM.R): all of it.
  - [GLM_ANOVA.R](working_functions/GLM_ANOVA.R): `compute_aov_es()`, `compute_posthoc()`,
    `report_factorial_anova()` (ez, sphericity corrections, generalized eta squared) and
    `report_manova()`.
  - [GLM_EFA.R](working_functions/GLM_EFA.R): `plot_scree()`, `compute_parallel_analysis()`,
    `compute_item_checks()`, the omega of `compute_factor_reliability()` (its alpha matches
    `psych::alpha()`) and `report_efa()`. [GLM_LDA.R](working_functions/GLM_LDA.R) and
    [GLM_HLR.R](working_functions/GLM_HLR.R).
  - [GLM_LINEAR_REGRESSION.R](working_functions/GLM_LINEAR_REGRESSION.R) and
    [GLM_LOGISTIC_REGRESSION.R](working_functions/GLM_LOGISTIC_REGRESSION.R): the diagnostics of
    `report_regression()` (Durbin-Watson, leverage, Cook's distance and their cut-offs),
    `output_compare_model_logistic()`, and the classification and validation tables of
    `report_logistic()`.
  - [FUNCTIONS_TRAIN_TEST.R](working_functions/FUNCTIONS_TRAIN_TEST.R):
    `result_confusion_performance()`, `k_fold()`, `k_sample()` and `recode_scale_dummy()`.
    [ML_XGBOOST.R](working_functions/ML_XGBOOST.R).
  - `report_irt()` ([GLM_IRT.R](working_functions/GLM_IRT.R)), the information functions of
    [GLM_IRT_U.R](working_functions/GLM_IRT_U.R) against `mirt::iteminfo()`, and
    [ML_NLP.R](working_functions/ML_NLP.R).
  - [GLM_CORRELATION.R](working_functions/GLM_CORRELATION.R): `compute_power_r()`,
    `compute_power_r_matrix()` and `report_choric_serial()`. `plot_interaction()` and
    `plot_oneway_diagnostics()` ([GLM_ANOVA_PLOT.R](working_functions/GLM_ANOVA_PLOT.R)), and
    [FUNCTIONS_MATRIX.R](working_functions/FUNCTIONS_MATRIX.R).
  - [FUNCTIONS_STATISTICAL.R](working_functions/FUNCTIONS_STATISTICAL.R): `compute_standard()`
    (stanine, sten), `compute_adjustment()` and `compute_disattenuation()`.
  - [EXPLORE_TIME_SERIES.R](working_functions/EXPLORE_TIME_SERIES.R), all of it.
  - [FUNCTIONS_RECODE.R](working_functions/FUNCTIONS_RECODE.R),
    [FUNCTIONS_KEYS.R](working_functions/FUNCTIONS_KEYS.R),
    [FUNCTIONS_GENERATE_DATA.R](working_functions/FUNCTIONS_GENERATE_DATA.R), and the rest of
    [FUNCTIONS.R](working_functions/FUNCTIONS.R) and
    [FUNCTIONS_CHECK_DATAFRAME.R](working_functions/FUNCTIONS_CHECK_DATAFRAME.R).
  - A lighter pass: the string, Excel, plot and environment helpers, and `DATA.R`. Many string
    bugs are already test skips.
  - Outside the package: `working_functions/IRR/` (Gwet's agreement coefficients; compare with
    the irr package) and `working_functions/OTHER/` (heart-rate variability, ML scripts).
  - Two checks across all files that nobody did: p values, df and intervals (one- or
    two-sided, `qt()` or `qnorm()`, which n), and NA handling (n counted with the NAs,
    listwise or pairwise).
- **Leads from the stopped review**, not confirmed yet:
  - `report_correlation()` fails when `x` and `y` have different numbers of columns ("length of
    'dimnames' [1] not equal to array extent").
  - `compute_friedman_test()` fails on some inputs ("dim(X) must have a positive length",
    "cannot xtfrm data frames"), and `report_ttests()` may fail on a numeric `iv` ("cannot
    xtfrm data frames").
  - `report_normality_tests()` fails on a factor column ("Calling var(x) on a factor x is
    defunct").
  - `plot_scatterplot()` fails with a constant predictor, and with `method = "loess"` its
    caption still shows the linear equation.
  - `compute_efa_cfa()` shows NA for one loading (A4 in a two-factor EFA) where `psych::fa()`
    gives -0.0017.
  - `padNA(first = FALSE)` fails on a data frame with a factor column.
- **Checked on 2026-12-20 and right**, so skip them: `compute_kruskal_wallis_test()`,
  `compute_friedman_test()` (Q, Kendall's W), `compute_one_way_test()` (F, Welch's df, eta and
  omega squared), the Tukey and Games-Howell p values of `report_oneway()`,
  `compute_descriptives()`, `compute_frequencies()`, `response_frequency()`,
  `compute_crosstable()`, `plot_crosstable()`, `compute_skewness()`, `compute_kurtosis()`,
  `compute_standard_error()`, `plot_outlier()`, `remove_outliers()`, `plot_qq()`, the Pearson and
  Spearman results of `report_correlation()`, the means and N labels of `plot_oneway()`, the VIF
  table of `report_regression()`, the caption numbers of `plot_scatterplot()`, the design
  functions of `GLM_IRT_T.R` up to `rank_df_to_binary()`, and
  `compute_unidimensional_theta()`.
- **How to check**: change no code. Load the functions from source (`sys.source()` every `.R`
  file of `working_functions` into one environment, then `attach()` it, after
  `library(ggplot2)`), run each function on small data, and compare with another package or
  the published formula. Write the R scripts to a scratch folder with the Write tool and run
  them with `"C:/Program Files/R/R-4.6.2/bin/Rscript.exe" script.R`; on Windows, `Rscript -e`
  runs only the first line. psych, lavaan, mirt, car, effectsize, rstatix, DescTools, pROC,
  irr and thurstonianIRT are installed; semTools, irrCAC and WRS2 are not. Check one file at a
  time: 16 reviewers in parallel used about 2 million output tokens in 10 minutes.

## Warnings

The tests run the report functions inside `quietly()`, which hides their warnings and
messages, so `test()` shows none of these. To see them, run the tests on a scratch copy whose
`helper-quietly.R` lets warnings and messages through. Found that way on 2026-12-20:

- `geom_line(size = 1)` in [FUNCTIONS_TRAIN_TEST.R](working_functions/FUNCTIONS_TRAIN_TEST.R),
  line 247: ggplot2 wants `linewidth`.
- `geom_rug(size = 0.1)` in `plot_scatterplot()`
  ([GLM_LINEAR_REGRESSION.R](working_functions/GLM_LINEAR_REGRESSION.R), line 100): ggplot2
  wants `linewidth`. `report_correlation()` calls it too.
- `geom_label(label.size = )` in [GLM_SEM.R](working_functions/GLM_SEM.R), lines 161 and 240:
  ggplot2 wants `linewidth`.
- `lavaan::inspect()` in `report_cfa()` ([GLM_SEM.R](working_functions/GLM_SEM.R), lines
  344-346) passes `add.class`, `add.labels`, `drop.list.single.group` and `list.by.group`,
  which lavaan reports as unknown and ignores. `lavInspect()` takes them.
- `report_irt()` ([GLM_IRT.R](working_functions/GLM_IRT.R), lines 126-128, and
  [FUNCTIONS.R](working_functions/FUNCTIONS.R), line 189): Q3 rows and columns without values
  get `-Inf` and `Inf` as their extremes, with "no non-missing arguments" warnings.
- `report_irt()` calls `itemfit(model, na.rm = TRUE)` (line 134, without `mirt::`), so mirt
  prints two messages about missing values on every call, even when there are none.
- `plot_logistic_model()`
  ([GLM_LOGISTIC_REGRESSION.R](working_functions/GLM_LOGISTIC_REGRESSION.R)): `geom_smooth()`
  has no `formula`, so ggplot2 prints "using formula = 'y ~ x'".
- `plot_mosaic()` ([EXPLORE_DESCRIPTIVES.R](working_functions/EXPLORE_DESCRIPTIVES.R), line
  557): ggplot2 removes 2 rows with missing values in the test "plot_mosaic uses complete
  cases and handles a single observed level". Check that it really uses complete cases.
- `plot_interaction()` ([GLM_ANOVA_PLOT.R](working_functions/GLM_ANOVA_PLOT.R), line 203):
  `Rmisc::summarySE()` gives "NaNs produced", perhaps for cells with one observation.
- The parallel branch of `plot_scatterplot()` (line 143) leaves graphics devices open in the
  workers: future warns that the futures "added, removed, or modified devices".
- **Future plans**: `plot_scatterplot()` (lines 137-150), the three plot functions of
  [GLM_ANOVA_PLOT.R](working_functions/GLM_ANOVA_PLOT.R) (lines 121-135, 275-289 and
  365-375) and `simulate_cfa_fit()` ([GLM_SEM.R](working_functions/GLM_SEM.R), lines 471-483)
  set the plan to `sequential` afterwards instead of restoring the caller's, as `cdf()` and
  `cdff()` now do. They count workers with `parallel::detectCores()`, which ignores
  `options(mc.cores)`, and `parallel` is not in DESCRIPTION's Imports.

## styler

- The examples in `ML_NLP.R` have 12 Lorem Ipsum lines whose trailing spaces separate words
  inside a string, and so does a caption in `report_regression()`. styler strips them on every
  run, which changes the text.

## Articles

Problems found on 2026-12-13 in `rwf/vignettes/articles` and the built pages.

- **GLM_HLR** describes a different function. The text (lines 3, 23 and 33) promises R², F
  change, ΔR² and coefficients, but `report_hlr()` compares nested multilevel models with
  likelihood-ratio tests (AIC, BIC, log likelihood). The arguments are explained wrongly too:
  `corlist` holds the outcomes, `factorlist` isn't used in the models, and `predictor` is a
  predictor, not the outcome. The example uses `case` as both predictor and random effect.
- **GLM_EFA**: `plot_scree()` draws the Kaiser (1) and Jolliffe (0.7) lines, not a parallel
  analysis (line 75). `report_efa()` takes a fitted model; it doesn't fit one (line 111).
  The article predates the `report_efa()` outputs of 2026-12-20 (parallel analysis, item
  checks, reliability, score adequacy, sample size, eigenvalues); since then the plots are
  returned in `plots` and no longer printed, so chunks that relied on the printed plots show
  none.
  `compute_residual_stats()` returns no mean, and its threshold is a fixed 0.05 (line 102).
- **GLM_IRT_U**: the section "The inattentiveness parameter `i` has no effect" (lines 93-106) is
  out of date. `compute_unidimensional_theta()` has used `i` since 5d6c9e4 (`renum <- i - g`), and
  the page's own output shows it.
- **GLM_ANOVA**:
  - `qsec ~ cyl` with a numeric `cyl` (line 27): `car::Anova()`, `lsr::etaSquared()` and
    `sjstats::anova_stats()` fit a slope (df 1, F 16.1) and `compute_one_way_test()` three
    groups (df 2, F 7.8), so "All should agree" (line 49) is false. `factor(cyl)` fixes it.
  - "All four should produce equivalent results" (line 36), but epsilon² (0.33) and rstatix's
    eta²[H] (0.28) are different measures.
  - `car::Anova(..., Type = 3)` (line 222) ignores `Type` (the argument is `type`), so the
    "Type III" comparison shows Type II. CO2 is balanced, so types I to III agree anyway.
  - `model_mixed` is called a within-subjects mixed design (line 185); it has no within term.
  - `post_hoc = TRUE` (lines 123, 132 and 150) works only by partial matching of
    `post_hoc_test`.
  - Line 26 prints all of `mtcars`.
- **GLM_PLOT_ANOVA**: the hidden setup loads reshape (line 11), whose `melt()` ignores reshape2's
  `variable.name` and `value.name` (line 48). The long data has `variable` and `value`, not
  `treatment` and `blood_pressure` as the text says (line 44): the diagnostics read
  "value ~ sex".
- **GLM_LOGISTIC_REGRESSION**: "Validation on held-out data" passes the training data
  (`validation_data = infert`, line 130). `case ~ education` (line 107) has no effect by design,
  since education is a matching variable in infert, and `stratum` (line 108) is a matched-set
  number used as a numeric predictor.
- **GLM_CORRELATION**: `plot_corrplot()` keeps one triangle even for an x-by-y table, so the
  polyserial heatmap shows 6 of its 9 correlations and the biserial one 5 of 6. Line 135 says
  tetrachoric and polychoric correlations run higher than Pearson's, but the page shows no
  Pearson values, and its data are 10 rows of independent random numbers.
- **GLM_IRT** line 124 calls mirt's `d` the difficulty. It is the intercept: the difficulty is
  `-d / a1`.
- **FUNCTIONS_TRAIN_TEST**: two sections are titled "Confusion Matrix Percent" (lines 118 and
  125; the second shows `plot_confusion_extended()`), and line 63 has "matrix,and".
- **NLP** line 60: `text4` contains `#' ` pasted from roxygen.
- **GLM_MEANS** lines 105-168: "cohen's d", "bartlett", "bonferroni" and "wilcoxon" in
  lowercase, and "a=0.05" for alpha.
- **`## NULL`** after `report_normality_tests()` (EXPLORE_ASSUMPTIONS) and twice after
  `report_regression()` (GLM_LINEAR_REGRESSION): `write_txt()` prints the `NULL` value of the
  reports' `{...}` block.
- **Alt text**: none of the 199 figures has `fig.alt` or `fig.cap`, so knitr writes `alt=""` and
  screen readers skip them.
