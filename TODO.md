# TODO

## Package

- **Changes of 2026-12-22, only in `working_functions`** (pwf follows). Left: run
  `generate_package.R` before the push; until then the tests named below fail against
  `rwf/rwf/R`.
  - `report_xgboost()`: a model trained on a matrix without column names now scores
    `validation_data` (its columns other than `label` are the predictors, in their order, and
    there must be as many as the model has features). Without `validation_data`, the features
    of such a model are named f0, f1, ... as xgboost names them, each with its own importance:
    the names of the tree dump came in the order of each feature's first split, so the
    importance went to the wrong features, and a model that split on only some of them had no
    importance table and a wrong count of features. The label is checked first. Help page in
    the house style, with the formulas of the validation metrics. Tests: the five in
    test-ML_XGBOOST.R that are no longer skipped (four bugs had been fixed already), and new
    ones for the importance and the column count.
- **vignettes**: the four copies of `code_rwf.R` in the vignettes repository (cat_irt_eap,
  example, illustration, validation) still have `proportion_accurate()`, renamed
  `compute_proportion_accurate()` on 2026-12-22. They change when you ask.
- **working_examples**: lines 56-61 of [XGBOOST_TITANIC.R](working_examples/XGBOOST_TITANIC.R)
  say that with xgboost 3 `report_xgboost()` takes a regression model for a classification
  model, so the example reports the regression by hand. That is no longer so: the objective
  comes from `xgboost::xgb.config()`, and test-ML_XGBOOST.R checks it since 2026-12-22. Your
  call: use `report_xgboost()` for the regression too, and delete the note.
- **gtools**: only `cdf()` uses it now, for MIN and MAX of columns that are not double
  ([FUNCTIONS_CHECK_DATAFRAME.R](working_functions/FUNCTIONS_CHECK_DATAFRAME.R), lines 104-105).
  With `sort_labels()` there too, gtools leaves Imports, and dates such as 2026-01-05 and
  2026-12-22 sort right (`gtools::mixedsort()` reads "-12" as minus twelve). Two tests use
  gtools: line 118 of test-FUNCTIONS_CHECK_DATAFRAME.R checks `gtools::mixedsort()` itself, and
  line 254 of test-GLM_IRT_T.R uses `gtools::permutations(3, 3)`.
- **Install scripts at the root**: `dependencies.R` (new, any OS) installs the R packages from
  DESCRIPTION plus devtools and testthat, and reinstalls those that don't load.
  `bash_dependensies.sh` looks replaced by `bash_install_dependencies.sh`, which does more; your
  call whether to delete it. `bash_install_dependencies.sh` names itself `install_dependencies.sh`
  in its usage line. The README mentions only `dependencies.R`.
- **Names without a verb**: these 32 exports start with a noun, but AGENTS.md wants a verb first,
  such as `compute_`. Each rename needs your OK, and pwf follows.
  FUNCTIONS_TRAIN_TEST.R: `confusion()`, `confusion_matrix_percent()`, `k_fold()`, `k_sample()`,
  `result_confusion_performance()`.
  FUNCTIONS.R: `comparison_combinations()`, `min_max_index()`.
  FUNCTIONS_CHECK_DATAFRAME.R: `cdf()`, `cdff()`.
  FUNCTIONS_ENVIRONMENT.R: `environment_options()`.
  FUNCTIONS_EXCEL.R: `data_frame_index()`.
  FUNCTIONS_KEYS.R: `questions_by_keys()`, `questions_dimensions_dataframe()`.
  FUNCTIONS_MATRIX.R: `matrix_triangle()`, `off_diagonal_index()`, `symmetric_matrix()`.
  FUNCTIONS_RECODE.R: `dummy_arrange()`.
  FUNCTIONS_STRINGS.R: `call_to_string()`, `fixed()`.
  EXPLORE_ASSUMPTIONS.R: `outlier_summary()`.
  EXPLORE_DESCRIPTIVES.R: `response_frequency()`.
  EXPLORE_TIME_SERIES.R: `ts_smoothing()`.
  GLM_EFA.R: `model_loadings()`.
  GLM_IRT_T.R: `cfa_icc_index()`, `icc_cfa()`, `rank3_to_triplets()`, `rank_df_to_binary()`,
  `rank_to_binary()`, `response_dimension()`.
  GLM_LOGISTIC_REGRESSION.R: `output_compare_model_logistic()`.
  GLM_RELIABILITY.R: `key_to_cfa_model()`.
  ML_NLP.R: `stat_word_char()`.
  Four more copy base R or a common shorthand, so they may be fine: `c_bind()` and `rbind_all()`
  (FUNCTIONS.R), `deg2rad()` and `rad2deg()` (FUNCTIONS_MATHEMATICAL.R).
- **Fixes of 2026-12-21, in `rwf/rwf/R` since 53661d2**: `report_normality_tests()` has
  no Kolmogorov-Smirnov row (the article
  [EXPLORE_ASSUMPTIONS.rmd](rwf/vignettes/articles/EXPLORE_ASSUMPTIONS.rmd) already describes the
  seven tests), `compute_alpha_diagnostics()` works on a two-item scale, and `report_alpha()` has
  the corrected bootstrap comments, a rewritten help page, the alpha classes of George and
  Mallery (2003) and red fill below .70 (on "if dropped": where alpha rises without the item).
  Left: rebuild the site (see **Site**). Line 112 of the article
  [GLM_RELIABILITY.rmd](rwf/vignettes/articles/GLM_RELIABILITY.rmd) still gives the old classes,
  "Unacceptable" (<0.60) through "Excellent" (>0.90): make it Unacceptable (below .50) through
  Excellent (.90 or more), after George and Mallery (2003).
- **`compute_shrout()` of 2026-12-21, in `rwf/rwf/R` since 53661d2** (pwf follows): it stops when
  an argument is not one finite number (a component name that is not in the table of
  `extract_components()` gave `numeric(0)`, and rc's value then filled all five rows, as the
  built GLM_RELIABILITY article still shows; single brackets gave `NA`) or when m or k is below
  1, warns about negative variance components, no longer gives `NA` when integer m and k
  overflow, returns r1f, r1r, rkf, rkr and rc in that order, and has a rewritten help page with
  the formulas and an example with all six effects, which equals
  `psych::multilevel.reliability()`. The article
  [GLM_RELIABILITY.rmd](rwf/vignettes/articles/GLM_RELIABILITY.rmd) has the formulas, a design
  with all six effects and psych's values beside them, and no longer calls them Shrout-Fleiss
  reliability. Left: rebuild the site (see **Site**).
- **Site**: rebuild it. The five functions added to GLM_EFA.R on 2026-12-20, such as
  `compute_critical_loading()`, and `compute_scaling()` (FUNCTIONS_STATISTICAL.R, 2026-12-21)
  have no help page there yet. `plot_roc()` changed on 2026-12-21 (the direction of
  `predicted`, the 95% CI in the caption): its help page and the ROC plots of the
  FUNCTIONS_TRAIN_TEST article follow at the rebuild. Build it with `r_pkgdown_all.ps1`, not
  `generate_package.R`: its `build_site(lazy = TRUE)` rebuilds only the articles whose `.rmd` is
  newer than their page (FUNCTIONS_TRAIN_TEST is not), and knitr keeps a cached chunk until the
  chunk's own code changes. `r_pkgdown_all.ps1` deletes the stale caches first and builds the
  whole site. After the rebuild, `docs/reference/proportion_accurate.html` has no function behind
  it (renamed `compute_proportion_accurate()` on 2026-12-22): delete it (needs your OK).
- **pwf**: port the rest of the GLM_EFA.R work of 2026-12-20 to `pwf/src/pwf/glm_efa.py` (its
  five new functions were ported on 2026-12-21): help comments on every sheet, Kaiser's (1974)
  MSA labels, adequacy tests on `model$r` with the harmonic N, NA instead of "" for blank
  loadings, the eigenvalues, sample size, reliability and score adequacy sheets, the model
  settings in the call sheet, the green-white-purple color scales, the plots returned instead of
  printed, the `correlation` argument of `plot_scree()`, the `print_plot` argument of
  `plot_loadings()`, and support for `principal()` models and correlation matrices without
  `n.obs`. Also the default cut of `model_loadings()`: pwf's `_efa.model_loadings` still takes
  the nearest tabled sample size, while rwf uses the rule of `compute_critical_loading()`
  (340 cases give .30 in pwf and .35 in rwf).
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
- **Dead code** (your decision; nothing was deleted). Apart from the `xlim` of `plot_loadings()`
  above, these are the only lines the tests can't reach. Line 48 of `matrix_triangle()`
  ([FUNCTIONS_MATRIX.R](working_functions/FUNCTIONS_MATRIX.R)) never runs, because
  `as.matrix()` always gives `dim`. Line 286 of `name_triplet_pairs()`
  ([GLM_IRT_T.R](working_functions/GLM_IRT_T.R)) never runs, because both kinds of input are cut
  to a multiple of 3 first. Lines 85-87 of `plot_scatterplot()`
  ([GLM_LINEAR_REGRESSION.R](working_functions/GLM_LINEAR_REGRESSION.R)) never run, because
  `atan()` gives angles between -90 and 90 degrees.
- **`file.remove()` before saving** (your decision): 17 functions remove an existing workbook
  before `openxlsx::saveWorkbook(overwrite = TRUE)`, which replaces it anyway, so the tests can't
  tell whether the line is there (for example GLM_LDA.R line 31, ML_XGBOOST.R line 389).
  `report_efa()` needs its own (GLM_EFA.R line 899): its `saveWorkbook()` at line 948 has no
  `overwrite = TRUE`, and without the removal it stops with "File already exists!".
- **Tests**: the colors and `base_size` of the heatmap of `plot_loadings()` are not tested: the
  heatmap comes inside a `ggpubr::ggarrange()` object, which ggplot2 4.0 can't take apart.
- **CI** (`.github/workflows/r.yml`): Ubuntu only, and no `workflow_dispatch`. Windows is checked
  only by R-universe, after a push: on 2026-12-21 its three Windows checks caught two tests that
  failed on every Windows machine.
- The `Title` in DESCRIPTION is not in title case. No `NEWS.md`.
- **Uppercase names**: `Var1` and `Var2` in [GLM_CORRELATION.R](working_functions/GLM_CORRELATION.R)
  (3 times) and [GLM_RELIABILITY.R](working_functions/GLM_RELIABILITY.R) (7), against
  AGENTS.md's "All function names and variables are lowercase" (2026-12-14). They are the
  default column names of `reshape2::melt()` on a matrix; `varnames = c("var1", "var2")` makes
  them lowercase.
- **ENVIRONMENT.R**: line 27 of
  [working_functions/ENVIRONMENT/ENVIRONMENT.R](working_functions/ENVIRONMENT/ENVIRONMENT.R)
  sources `ENVIRONMENT_GENERATE_PACKAGE.R`, which was deleted on 2026-06-19 (d1c84b54), so
  sourcing the whole file stops there with an error. `generate_package.R` at the root looks
  like its successor.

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
- **Skipped tests of bugs**: 56 tests in `rwf/tests/testthat` are switched off with
  `skip("rwf bug: ...")`, and the reason says what the bug is (grep `rwf bug` to list them). Each
  test checks what the function should do: once its bug is fixed, delete its `skip()` line, and
  the test then checks the fix. Every bug in this section has such a test except
  `compute_item_checks()`.
- `compute_item_checks()` ([GLM_EFA.R](working_functions/GLM_EFA.R), lines 432-436): fails for
  every `psych::fa(fm = "ols")` model with "arguments imply differing number of rows: 0, 6",
  because psych leaves the factor columns of ols loadings unnamed, so
  `colnames(loadings)[primary]` is NULL. `report_efa()` stops on ols models for the same reason.
  pwf names the columns X1, X2, ..., as rwf's tables show them. Found 2026-12-21.
- `report_factorial_anova()` ([GLM_ANOVA.R](working_functions/GLM_ANOVA.R), line 1007): `diff`
  and `reverse_diff` finish only when `diff` names a within covariate, and then the (Intercept)
  row has sums of squares of zero (SSn 9.9e-32, SSd 5.9e-16). In the other cases tried it stops:
  with ez's 'Variable supplied to "diff" ("W") does not appear to be a within variable' when
  `diff` is in `within_full` but not in `within`, or in the emmeans loop over
  `c(within, within_full, between)` with "No variable named W2 in the reference grid", because
  ez has already collapsed that variable (also with `post_hoc_test = FALSE`). Found 2026-12-21.
- `plot_histogram()` ([EXPLORE_ASSUMPTIONS.R](working_functions/EXPLORE_ASSUMPTIONS.R), lines
  254-258): with `pb = TRUE`, the maximum of the progress bar counts the id column that the
  function adds, but the loop stops before it, so with 3 variables the bar ends at 75%.
  Found 2026-12-21.
- `plot_normality_diagnostics()` ([EXPLORE_ASSUMPTIONS.R](working_functions/EXPLORE_ASSUMPTIONS.R),
  line 84) with `file`: the plots are kept with `recordPlot()`, which records nothing when the
  display list of the current device is off, as with `pdf()` and the default device of Rscript.
  `report_pdf()` ([FUNCTIONS_PLOT.R](working_functions/FUNCTIONS_PLOT.R), line 212) then writes
  one blank page in place of a page for each variable. RStudio's device keeps a display list, so
  it may work there; `dev.control("enable")` before the call gives the 3 pages. Found 2026-12-21.
- `get_script_directory()` ([FUNCTIONS_ENVIRONMENT.R](working_functions/FUNCTIONS_ENVIRONMENT.R),
  line 302): Rscript passes the spaces of the script's path as `~+~`. `get_fwd()` turns them
  back into spaces (line 247), `get_script_directory()` doesn't, so it returns a folder that
  doesn't exist, and `normalizePath()` warns. Found 2026-12-21.

## Calculation errors

Found on 2026-12-20 by comparing results with other packages and with the published formulas
on small examples. Each one was reproduced in R.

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
- `compute_unidimensional_ability()` ([GLM_IRT_U.R](working_functions/GLM_IRT_U.R), lines
  106-114): perfect and zero scores have no finite estimate and get the limits of `lim_theta`
  with a = 1, but not always. Newton-Raphson stops after 10 iterations, so 3 items with a = 2
  give ±3.86 in place of ±6. With very steep items (a = 300) the probabilities underflow, the
  step is NaN, and the loop stops at its start value 0, or at the lower limit 1 for an
  all-correct pattern with `lim_theta = c(1, 2)`. Found 2026-12-21.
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
  `compute_proportion_accurate()`'s weighted kappas with 10 or more categories (1-10 ratings: linear
  .396 instead of .651, squared .463 instead of .884; they also show in `plot_confusion()`),
  `plot_irt_onefactor()`'s item selection, `cfa_icc_index(nfactors = 1)`,
  `compute_residual_stats()`'s share of large residuals, `plot_mtmm()`'s pairing of rows and
  `plot_confusion_extended()`'s level order.
- Failures rather than wrong numbers:
  - `report_regression()` ([GLM_LINEAR_REGRESSION.R](working_functions/GLM_LINEAR_REGRESSION.R),
    line 315) takes the coefficient table as `summary(model)[[4]]`. For a weighted `lm` the
    4th element is the residuals, so the report fails ("differing number of rows: 32, 3"). It
    also fails when a coefficient is aliased (NA), because `confint()` keeps that row.
  - `min_max_index()` ([FUNCTIONS.R](working_functions/FUNCTIONS.R), line 397) returns no
    indices when the vector has an NA.
- **Not checked yet.** What the reviewers of 2026-12-20 left, by file:
  - [GLM_IRT_T.R](working_functions/GLM_IRT_T.R): `compute_scores()` against the joint scores of
    a full multi-trait model; the local dependence of the comparisons in a block, which the
    likelihood of `compute_ability()` ignores; underflow of the likelihood in very long tests
    (with `plot = TRUE` an endless loop, reasoned from the code); `check_heywood()` when
    `est.std` is NaN; `score_tirt()` and `extract_tirt_params()` with `family = "gaussian"` and
    on multigroup fits.
  - [GLM_RELIABILITY.R](working_functions/GLM_RELIABILITY.R): `report_alpha()` with
    `questions`, with `check.keys = TRUE` together with `reverse`, when every scale has fewer
    than 2 items, and with tibble or factor items; `extract_components()` on unbalanced data.
  - [GLM_LINEAR_REGRESSION.R](working_functions/GLM_LINEAR_REGRESSION.R): the dfbeta columns of
    `report_regression()`, its diagnostic plots and text log, and models without an intercept
    (uncentered R2); `plot_scatterplot()`'s parallel branch, `coord_equal` cutting the ribbon,
    and label collisions.
  - [GLM_LOGISTIC_REGRESSION.R](working_functions/GLM_LOGISTIC_REGRESSION.R):
    `report_logistic()` classification tables with frequency weights, the VIF sheet for factor
    predictors (GVIF), the highlight of `Pr(>|z|)`, the chi-square test for quasi families, and
    the diagnostics plot labels.
  - [FUNCTIONS_TRAIN_TEST.R](working_functions/FUNCTIONS_TRAIN_TEST.R): `k_sample()` with folds
    of 1-2 rows; folds with NA in the outcome; `plot_separability()` beyond its caption.
  - [GLM_MEANS.R](working_functions/GLM_MEANS.R): `compute_wilcoxon_effect_size()` for one-sample
    and paired formulas; a constant group in `report_ttests()` and `report_wtests()`.
  - [GLM_ANOVA.R](working_functions/GLM_ANOVA.R): `compute_friedman_test()`'s "dim(X) must have
    a positive length" (not reproduced); coverage of the bootstrap CIs; Welch power;
    `report_oneway()`'s plots; `report_factorial_anova()` with mixed designs (sphericity, post
    hoc), interaction and between post hoc in mixed designs, `diff`, `reverse_diff`, `type = 1`
    and 2, several dv at once, covariates; `compute_aov_es()` with covariates, aliased terms or
    NA rows.
  - [GLM_EFA.R](working_functions/GLM_EFA.R): `compute_factor_reliability()` on `principal()`
    models; `plot_loadings(matrix_type = "all")`; `compute_item_checks()` on a real Heywood
    case; `report_efa()` with `scores = TRUE` and other score methods, covariance-matrix models,
    `fm = "pa"`, `"wls"` and `"gls"` fit indices, its TLI, chi-square n with NAs, red fill on
    blank alpha and omega cells, comment keys with `principal()`, matrix input and `"minrank"`,
    and its PDF plots.
  - [GLM_HLR.R](working_functions/GLM_HLR.R): `report_hlr()` when the random-intercept model
    does not converge, and the random-slope test under H0.
  - [GLM_LDA.R](working_functions/GLM_LDA.R) and [GLM_HLR.R](working_functions/GLM_HLR.R): the
    Excel formatting beyond the header row and titles.
  - [GLM_SEM.R](working_functions/GLM_SEM.R): `plot_cfa_gg()` circle and spring layouts;
    `report_cfa()` with `estimator = "MLR"` and `std.lv = TRUE`, what `SampleStats@cov` holds
    under `missing = "ML"`, its text log and PDF; `simulate_cfa_fit()` with a multi-factor
    `model_sim`.
  - [GLM_VALIDITY.R](working_functions/GLM_VALIDITY.R): `compute_efa_cfa()`'s EFA1F_Residuals
    value by value, the used_items sorting and mean scores, dimensions with 3 or 4 items, the
    path where Model 4 fails, the modification-index sheet with no index of 10, and the layout
    for 7 or more items.
  - [GLM_IRT.R](working_functions/GLM_IRT.R): `plot_irt_onefactor()` on multidimensional and
    3PL/4PL models; `report_irt()` on multigroup, nominal and confirmatory models, its Model
    Options sheet, its RMSEA and SRMSR cut-offs for M2, and the Rasch latent variance.
    [GLM_IRT_U.R](working_functions/GLM_IRT_U.R): the source of the 1.749 in `@param d`.
  - [GLM_CORRELATION.R](working_functions/GLM_CORRELATION.R): `plot_corrplot()` colors and
    labels; Spearman CIs of `report_correlation()`; what its conditional formatting colors mean.
    [GLM_ANOVA_PLOT.R](working_functions/GLM_ANOVA_PLOT.R): the parallel branches.
  - [EXPLORE_ASSUMPTIONS.R](working_functions/EXPLORE_ASSUMPTIONS.R):
    `plot_normality_diagnostics()` with `pb = TRUE` and `breaks`; `report_normality_tests()`
    with tibbles and duplicated names; the `.log` file.
  - [EXPLORE_DESCRIPTIVES.R](working_functions/EXPLORE_DESCRIPTIVES.R): `compute_descriptives()`
    with a factor or text dv; `plot_mosaic()` on a pair with no complete cases;
    `compute_aggregate()` with a group that is all NA; `response_frequency()` with an invalid
    `type`.
  - [EXPLORE_TIME_SERIES.R](working_functions/EXPLORE_TIME_SERIES.R): `plot_acf()` on a
    multivariate ts; `ts_smoothing()`'s curves and kernel bandwidth units; the `plot_ts()`
    caption n with NAs.
  - [FUNCTIONS_STATISTICAL.R](working_functions/FUNCTIONS_STATISTICAL.R):
    `compute_standard(type = "percent")` with negative values.
  - [FUNCTIONS_GENERATE_DATA.R](working_functions/FUNCTIONS_GENERATE_DATA.R): `generate_string()`;
    `simulate_correlation_from_sample()` with a covariance that is not positive definite.
    [FUNCTIONS_UNIX_TIME.R](working_functions/FUNCTIONS_UNIX_TIME.R): `decompose_datetime()`
    with custom breaks, and the locale of the month and weekday names.
  - [FUNCTIONS_CHECK_DATAFRAME.R](working_functions/FUNCTIONS_CHECK_DATAFRAME.R): `cdf()` and
    `cdff()` with `parallel = TRUE`, POSIXct under `nuniques`, list columns and tibbles.
    [FUNCTIONS.R](working_functions/FUNCTIONS.R): `remove_nc()` on vectors.
  - [ML_XGBOOST.R](working_functions/ML_XGBOOST.R): `report_xgboost()` with xgboost < 3, other
    objectives, the best iteration after early stopping, tibble or factor outcomes, and its PDF.
    [ML_NLP.R](working_functions/ML_NLP.R): `clear_stopwords()` with other languages,
    `tag_pos()` on empty text.
  - [FUNCTIONS_EXCEL.R](working_functions/FUNCTIONS_EXCEL.R): how Excel draws the comments;
    `excel_matrix(conditional_formatting = TRUE, diagonal = TRUE)`; duplicated column names in
    real reports; 0-row data frames; `report_dataframe()` with an unknown `type`.
    [FUNCTIONS_PLOT.R](working_functions/FUNCTIONS_PLOT.R): `plot_multiplot()` with custom
    layouts. [FUNCTIONS_STRINGS.R](working_functions/FUNCTIONS_STRINGS.R): `str_split_df()`,
    `str_mgsub()` and `call_to_string()`.
    [FUNCTIONS_ENVIRONMENT.R](working_functions/FUNCTIONS_ENVIRONMENT.R): `remove_user_packages()`
    and `install_all_packages()` (not run).
  - `working_functions/IRR/`: Conger's kappa SE, the Krippendorff SE and df, the finite
    population correction, `krippen.alpha.raw()` with one subject rated twice or more, one
    category, and printing the `.dist` functions with custom weights.
  - `working_functions/OTHER/`: `report_nn()`, `ML_BOOST.R` and `ML_TREE.R` (packages not
    installed); `hrv.filter()`'s window, `hrv.interpolate()`'s gaps, `signal()`'s frequency
    grid and IRRR in `HRV.R`; `ENVIRONMENT.R` and `PACKAGES_OPEN.R`.
- **Leads from the stopped review**, with their verdicts:
  - `report_correlation()` fails when `x` and `y` have different numbers of columns: confirmed
    (see the file's section below).
  - `compute_friedman_test()` fails on some inputs: confirmed for "cannot xtfrm data frames"
    (see the file's section below); "dim(X) must have a positive length" not checked (not
    reproduced). `report_ttests()` with a numeric `iv`: refuted: a numeric `iv` works; the
    error comes from tibble input (see the file's section below).
  - `report_normality_tests()` fails on a factor column: confirmed (see the file's section
    below).
  - `plot_scatterplot()` with a constant predictor and with `method = "loess"`: confirmed (see
    the file's section below).
  - `compute_efa_cfa()` shows NA for a loading: confirmed (see the file's section below).
  - `padNA(first = FALSE)` fails on a factor column: refuted: no error in R 4.6.2, but factor
    and Date columns lose their type (see the file's section below).
- **Checked on 2026-12-20 and right** in the cases tried, so skip them. Problems found in other
  cases of the same functions are under "## Review findings".
  - [EXPLORE_ASSUMPTIONS.R](working_functions/EXPLORE_ASSUMPTIONS.R): `report_normality_tests()`
    (all tests, n, notes, highlight), `outlier_summary()`,
    `plot_outlier()`, `remove_outliers()`, `plot_qq()`, `plot_normality_diagnostics()`, the
    caption n of `plot_histogram()`.
  - [EXPLORE_DESCRIPTIVES.R](working_functions/EXPLORE_DESCRIPTIVES.R): `compute_descriptives()`
    (values, comments), `compute_aggregate()` (all rows but the trimmed mean),
    `compute_frequencies()`, `response_frequency()`, `compute_crosstable()`,
    `plot_crosstable()`, `plot_mosaic()` (complete cases, proportions),
    `plot_response_frequencies()` (counts, caption, order).
  - [EXPLORE_TIME_SERIES.R](working_functions/EXPLORE_TIME_SERIES.R): `plot_acf()` (bands, lags),
    `compute_moving_average()` on a data frame, `ts_smoothing()` runs.
  - [FUNCTIONS_STATISTICAL.R](working_functions/FUNCTIONS_STATISTICAL.R): `compute_skewness()`,
    `compute_kurtosis()`, `compute_standard_error()`, `compute_adjustment()`,
    `compute_standard()` (z, T, percentile, sten and stanine off the boundaries),
    `compute_disattenuation()`'s formula, the n of `compute_confidence_interval()`.
  - [FUNCTIONS_MATRIX.R](working_functions/FUNCTIONS_MATRIX.R): `matrix_triangle()`,
    `display_upper_lower_triangle()`, `symmetric_matrix()` on square input,
    `off_diagonal_index()`. [FUNCTIONS_MATHEMATICAL.R](working_functions/FUNCTIONS_MATHEMATICAL.R):
    `rad2deg()`, `deg2rad()`.
  - [FUNCTIONS_GENERATE_DATA.R](working_functions/FUNCTIONS_GENERATE_DATA.R):
    `generate_correlation_matrix()` with a target, `simulate_correlation_from_sample()`,
    `generate_missing()`, `generate_multiple_response_vector()`.
    [FUNCTIONS_UNIX_TIME.R](working_functions/FUNCTIONS_UNIX_TIME.R):
    `convert_excel_unix_timestamp()`'s offsets, `decompose_datetime()` with POSIXct input.
  - [FUNCTIONS_CHECK_DATAFRAME.R](working_functions/FUNCTIONS_CHECK_DATAFRAME.R): `cdf()` and
    `cdff()` counts, mean, median, SD, summary row, uniques and levels, MIN and MAX as their
    notes say.
  - [FUNCTIONS.R](working_functions/FUNCTIONS.R): `remove_nc()`, `round_dataframe()` values,
    `rbind_all()`, `replace_na_with_previous()`, `comparison_combinations()`,
    `change_data_type()`, `c_bind(first = TRUE)`.
    [FUNCTIONS_RECODE.R](working_functions/FUNCTIONS_RECODE.R): `drop_levels()`, `flatten_list()`.
    [FUNCTIONS_KEYS.R](working_functions/FUNCTIONS_KEYS.R):
    `questions_dimensions_dataframe()`.
  - [FUNCTIONS_EXCEL.R](working_functions/FUNCTIONS_EXCEL.R): comment placement of
    `excel_generic_format()` in all writers, `excel_critical_value()` rules, `excel_matrix()`,
    `excel_confusion_matrix()`, `report_dataframe()`, `data_frame_index()`.
    [FUNCTIONS_PLOT.R](working_functions/FUNCTIONS_PLOT.R): `plot_duplicate_y_axis()`, the PDF
    of `report_pdf()`. [FUNCTIONS_STRINGS.R](working_functions/FUNCTIONS_STRINGS.R): the stringr
    look-alikes but `str_wrap()`.
    [FUNCTIONS_ENVIRONMENT.R](working_functions/FUNCTIONS_ENVIRONMENT.R): `write_txt()`,
    `environment_options()`, `get_fwd()`, `get_script_directory()`.
  - [FUNCTIONS_TRAIN_TEST.R](working_functions/FUNCTIONS_TRAIN_TEST.R): `compute_proportion_accurate()`
    (accuracy, off-diagonal, unweighted kappa, weighted kappas with positive codes below 10),
    `confusion()`, `confusion_matrix_percent()`, `plot_confusion()`,
    `plot_confusion_extended()`, the values of `result_confusion_performance()`, `k_fold()`,
    `k_sample()`, `recode_scale_dummy()`, the AUC and chance line of `plot_roc()`, NA handling.
  - [GLM_MEANS.R](working_functions/GLM_MEANS.R): `report_ttests()` (t, df, p, CI, levels, n,
    NAs, numeric `iv`), `report_wtests()` (W, p, CI, r), Bartlett, Bonferroni,
    `compute_cohens_d()`, the d cut-offs, the comments.
  - [GLM_ANOVA.R](working_functions/GLM_ANOVA.R): `compute_kruskal_wallis_test()`,
    `compute_friedman_test()` (Q, Kendall's W, CI, NAs), `compute_one_way_test()` (F, Welch's
    df, effect sizes, power), `report_oneway()` (Levene, Bartlett, Tukey and Games-Howell,
    Bonferroni, Excel), `compute_aov_es()` (SS types I-III), `compute_posthoc()` Tukey,
    `report_factorial_anova()` (sphericity, between-only F, emmeans within post hoc, comments),
    `report_manova()`.
  - [GLM_ANOVA_PLOT.R](working_functions/GLM_ANOVA_PLOT.R): `plot_interaction()` and
    `plot_oneway()` (summarySE values, N labels), `plot_oneway_diagnostics()`.
  - [GLM_CORRELATION.R](working_functions/GLM_CORRELATION.R): `report_correlation()` with `x`
    only (Pearson and Spearman, pairwise n, Holm, CI, `use = "complete"`), `compute_power_r()`,
    `compute_power_r_matrix()`, `report_choric_serial()`.
  - [GLM_LINEAR_REGRESSION.R](working_functions/GLM_LINEAR_REGRESSION.R): `report_regression()`
    (standardized coefficients, CIs, R2, Durbin-Watson, comments, VIF, outlier test, Cook's and
    covariance-ratio cut-offs, long formulas), the caption numbers and pairs of
    `plot_scatterplot()`.
  - [GLM_LOGISTIC_REGRESSION.R](working_functions/GLM_LOGISTIC_REGRESSION.R):
    `report_logistic()` on 0/1 data (pseudo R2, model chi-square, odds ratios, classification
    counts, residuals), `output_compare_model_logistic()` for nested models with the same n,
    `compute_y_logistic()`, `plot_logistic_model()`.
  - [GLM_RELIABILITY.R](working_functions/GLM_RELIABILITY.R): `compute_raw_alpha()`,
    `compute_alpha_diagnostics()`, `compute_mean_sd_alpha()`, `report_alpha()` (reverse keying
    with `mini` and `maxi`, bootstrap CI, comments), `key_to_cfa_model()`, `compute_shrout()`,
    `extract_components()` (balanced), `plot_mtmm()` values.
  - [GLM_LDA.R](working_functions/GLM_LDA.R): `report_lda()` coefficients and confusion counts.
    [GLM_HLR.R](working_functions/GLM_HLR.R): `report_hlr()` model comparisons.
  - [GLM_EFA.R](working_functions/GLM_EFA.R): `compute_parallel_analysis()`,
    `plot_parallel_analysis()`, `compute_residual_stats()` on a model, `compute_critical_loading()`,
    `compute_item_checks()`, `model_loadings()`, `plot_scree()`, `report_efa()` (fit indices,
    Bartlett, KMO, determinant, eigenvalues, communalities, loadings, sample size, call,
    comments).
  - [GLM_VALIDITY.R](working_functions/GLM_VALIDITY.R): `compute_efa_cfa()` (EFA fit and
    loadings, CFA fit, coefficients, scores, Model 5, reverse keying, comments).
    [GLM_SEM.R](working_functions/GLM_SEM.R): `report_cfa()`, `plot_cfa_gg()` (tree layout),
    `simulate_cfa_fit()` runs.
  - [GLM_IRT_T.R](working_functions/GLM_IRT_T.R): the design functions up to
    `rank_df_to_binary()`, `icc_cfa()`, `compute_icc_thurstonian()`, `compute_ability()`,
    `compute_scores()` without NAs or ties, `rank3_to_triplets()` on transitive patterns,
    `response_dimension()`, `cfa_icc_index()` with several factors, `name_triplet_pairs()`,
    `plot_icc_thurstonian()`, `compute_map()`, `score_tirt()`, `score_tirt_pattern()`,
    `extract_tirt_params()`, `compute_solve()`, `check_heywood()`.
  - [GLM_IRT_U.R](working_functions/GLM_IRT_U.R): `compute_unidimensional_theta()`,
    `compute_info_1pl()`, `compute_info_2pl()`, `compute_info_3pl()`, `compute_se_theta()`,
    `compute_unidimensional_ability()` on the documented examples.
    [GLM_IRT.R](working_functions/GLM_IRT.R): `plot_irt_onefactor()` on a graded model,
    `report_irt()` (coefficients, item fit, M2, Q3 of one factor, comments).
  - [ML_XGBOOST.R](working_functions/ML_XGBOOST.R): `report_xgboost()` (metrics, early
    stopping, importance, trees, multiclass), `plot_trees_xgboost()`.
    [ML_NLP.R](working_functions/ML_NLP.R): `compute_tversky_index()`, the counts of
    `compute_text_similarity()`, `tag_pos()`.
  - `DATA.R`: rows and columns of all 13 datasets, df_sexual_comp, df_ocean items and keys,
    df_personality keys, df_responses names.
  - `working_functions/IRR/`: Cohen's, Scott's, Fleiss', Conger's, Gwet's AC1 and AC2,
    Brennan-Prediger and Krippendorff's alpha (nominal, interval, ratio), the weights, the
    `.dist` functions against `.raw`, the CI.
  - `working_functions/OTHER/`: `HRV.R` time-domain measures, `HR()`, `RR()`; the confusion
    matrices of `report_svm()` and `report_random_forest()`, its importance labels;
    `report_rtree()` tree size and pruning.
- **How to check**: change no code. Load the functions from source (`sys.source()` every `.R`
  file of `working_functions` into one environment, then `attach()` it, after
  `library(ggplot2)`), run each function on small data, and compare with another package or
  the published formula. Write the R scripts to a scratch folder with the Write tool and run
  them with `"C:/Program Files/R/R-4.6.2/bin/Rscript.exe" script.R`; on Windows, `Rscript -e`
  runs only the first line. psych, lavaan, mirt, car, effectsize, rstatix, DescTools, pROC,
  irr and thurstonianIRT are installed; semTools, irrCAC and WRS2 are not. On 2026-12-20, 16
  reviewers in parallel used about 2 million output tokens in 10 minutes; later the same
  day, 28 reviewers and 28 verifiers in two workflows took 15 minutes and about 6 million tokens.

## Review findings

Found on 2026-12-20 (afternoon) by 28 reviewer agents, one per area of `working_functions`. Each
ran the functions on small data, compared the results with other packages (psych, lavaan, mirt,
effectsize, car, DescTools, irr) or the published formulas, and checked the Excel comments, sheet
titles, notes and help text against the values they describe. A second agent then tried to refute
each finding with its own R run: 1 of 326 was refuted and left out, and duplicates were merged.
In each file: wrong numbers first, then failures, then descriptions. The R scripts were in a
scratch folder; each entry gives the data and the numbers needed to reproduce it. Read the
function again before changing it: the line numbers are those of 2026-12-20.

### GLM_RELIABILITY.R

- **compute_alpha_diagnostics()**: the item-total correlations with missing answers were fixed
  on 2026-12-21 in `working_functions` and pwf (they now match `psych::alpha()`). Left: run
  `generate_package.R` and rebuild the site; the test "matches psych::alpha with missing answers"
  in `tests/testthat` fails until the package is regenerated and installed.
- **Calculation** `report_alpha()`, line 411: without `mini` and `maxi`, `psych::reverse.code()`
  reverses each item on its own observed range. A 1-5 item seen only up to 4 gets mean 2.18
  instead of 3.18; the scale mean is 2.873 instead of 3.039. `mini = 1` alone gives the same
  error. The help page says so since 2026-12-21. Left (your decision): warn when `reverse` is
  given without both.
- **Calculation** `compute_mean_sd_alpha()`, lines 253-254: with `divisor`, `rowSums(na.rm = TRUE)`
  counts missing answers as 0 and an all-NA row as a score of 0, and both stay in the mean. 6x3
  data, one all-NA row: Mean 8.5, SD 5.54 against 13 and 1.73 on complete cases. This branch also
  names the column "Mean", while `@return` says MEAN. Fix: `rowMeans(df, na.rm = TRUE) *
  ncol(df) / divisor`, and name the column MEAN.
- **Calculation** `extract_components()`, line 566: `vc_percent` uses `abs(VC)`, so negative
  variance estimates count as positive "Explained variance (%)". 8x3x3 design, seed 11:
  person:item -0.048 shows as 2.36%, and person as 70.7% (73.5% with negatives set to 0). Fix:
  `pmax(VC, 0) / sum(pmax(VC, 0), na.rm = TRUE) * 100`; keep VC signed in the table and say so.
- **Calculation** `report_alpha()`, line 418: when `eigen()` fails (a constant item), the
  eigenvalues stay NA and `length(NA[NA > 1])` gives kaiser_criterion = 1. Fix:
  `if (anyNA(eigenvalues)) NA else sum(eigenvalues > 1)`.
- **Calculation** `compute_raw_alpha()`, line 167: k is `length(df)`, which is n * k for a matrix.
  4 items: .759 on the data frame and on `psych::alpha()`, .570 on `as.matrix()`.
  `compute_alpha_diagnostics()` does the same. Fix: `ncol(df)` and `colnames()`, or
  `as.data.frame()` at the top.
- **Calculation** `plot_mtmm()`, line 67: trait and method are split at the first dot. With keys
  t.1, t.2, t.3 every trait becomes "t", and all 36 off-diagonal cells are "validity" instead of
  18/9/9/9. The plot is silently wrong. Fix: split at the last dot
  (`sub("\\.[^.]*$", "", x)` and `sub("^.*\\.", "", x)`).
- **Description** `report_alpha()`: the bootstrap sheet holds one row per bootstrap sample (2
  scales, n.iter = 20: 40 rows). The help page says so since 2026-12-21, but the sheet doesn't.
  Fix: give it a title (the `title` argument of `excel_critical_value()`).
- **Description** `report_alpha()`, lines 377 and 500-505: one comment list goes to all sheets.
  On "if dropped", std_alpha, g6(smc), average_r, s/n and med_r are values without the item, but
  their comments describe the whole scale (raw_alpha and scale_alpha have their own comments there
  since 2026-12-21). The alpha_drop key matches no column, and var_r gets no comment. Fix: give
  the rest of that sheet its own comments too.
- **Description** `extract_components()`, line 557: its example fits
  `r(time) * r(person) + r(item) * r(person)`, without the time by item effect that
  `compute_shrout()` needs. The help of `compute_shrout()` has the model with all six effects since
  2026-12-21 (`+ r(time) * r(item)`). Fix: the same model in this example, so that the two help
  pages agree.
- **Description** `report_alpha()`, line 364: in the bootstrap sheet the column `ase` holds psych's
  Q (.17-.43), not a standard error (.03 in total statistics; ase = sqrt(Q / n)), but its comment
  says "alpha standard error". Fix: rename it q with its own comment, or put sqrt(q / n) in it.
- **Description** `report_alpha()`, line 348: the g6(smc) comment gives the raw-variance lambda 6,
  but psych computes it from correlations: .692, against .646 from the comment's formula. Fix:
  "Guttman's lambda 6 from the correlation matrix: 1 - sum(1 - smc) / sum(R)".
- **Description** `report_alpha()`, lines 373-391: n is not "complete cases" but the answers to
  the item (180 of 200); miss is the share of respondents who skipped the item; sd of the total
  is the SD of mean scores by default. response_freq matches no column (the columns are named
  1-5). Fix: correct the texts and put the frequency comment on the answer columns.
- **Description** `report_alpha()`, line 411: items reversed by `reverse` show as "X2." instead of
  "X2-", because `data.frame()` makes the names syntactic. Fix: `check.names = FALSE`.
- **Description** `report_alpha()`, lines 462-474 and 384: "item statistics" uses raw_alpha for
  the scale's alpha, while "if dropped" calls it scale_alpha and uses raw_alpha for the alpha
  without the item. The key scores matches no sheet, and dimension, items, question and goodfit
  have no comment. Fix: name it scale_alpha on both sheets and add the
  missing comments.

### GLM_LDA.R

- **Failure** `report_lda()`, line 26: `stats::get_all_vars(model$call, ...)` fails on
  `MASS::lda(x = , grouping = )` ('could not find function "lda"') and on a transformed response
  such as `factor(Species) ~ .` ("object 'Species' not found"). Fix: `observed <-
  factor(stats::model.response(stats::model.frame(model)), levels = model$lev)`, which also
  removes the extra class on infert; for x/grouping fits, use `model$call$grouping`.
- **Description** `report_lda()`, line 23: the column SDV holds the singular values (iris: 48.64,
  4.58), not SDs, and the proportion of trace (.9912, .0088) is missing. The Descriptives sheet
  has no comments. Fix: rename it singular_value, add `model$svd^2 / sum(model$svd^2)`, and add
  comments.
- **Description** `report_lda()`, line 25: `predict(model)` without newdata gives resubstitution
  accuracy (iris .98, infert .75), which is optimistic, and nothing says so. Fix: say it in
  `@description` and the sheet title; optionally add a leave-one-out table from
  `update(model, CV = TRUE)$class`.

### GLM_HLR.R

- **Description** `report_hlr()`, lines 47-56: the random-effect likelihood-ratio tests are on the
  boundary, so the chi-square p values are conservative. 300 simulations with no group variance:
  1.3% had p < .05 (3.0% with p / 2). The sheet has no note. Fix: a comment on p.value, or a
  mixture-p column, `0.5 * pchisq(LR, df - 1) + 0.5 * pchisq(LR, df)` (upper tail).
- **Description** `report_hlr()`, line 8: `@param factorlist` says "Numeric predictor index", but
  factorlist is only used to drop incomplete cases (lines 29-30) and is in no model. The example
  uses case as both predictor and random effect. Fix: rewrite the `@param`, and use a real
  grouping column, such as `lme4::sleepstudy` with `random_effect = "Subject"`.

### GLM_ANOVA.R

- **Calculation** `report_factorial_anova()`, line 1004: for within and mixed designs
  `sjstats::anova_stats()` uses the last stratum's residual as the error of every term. Help example
  data, W1 (p = .496): partial.etasq .264 vs .020 (`effectsize::eta_squared()`), cohens.f .599 vs
  .141, power 1.000. Residuals rows get effect sizes too. Fix: per-stratum effect sizes with
  effectsize, drop Residuals rows, power with the stratum's error df.
- **Calculation** `report_factorial_anova()`, lines 947-950: `within_covariates` and
  `between_covariates` are made factors and grouping columns, so they have no effect. DV2 with
  covariates DV3, DV4: W1 F .0671, p .935, the same as `ez::ezANOVA()` without covariates; ez with
  numeric covariates gives F .219, p .804. Fix: convert and group only wid, within, within_full and
  between; keep covariates numeric.
- **Calculation** `compute_one_way_test()`, line 391 (also 105-107, 237-238 in
  `compute_kruskal_wallis_test()`, `compute_friedman_test()`): `all.vars()` drops transformations.
  `log(mpg) ~ factor(cyl)` gives F 39.698 (raw mpg); `oneway.test()` on log(mpg) gives F 39.312,
  p 5.52e-09. The formula column still says log(mpg). Fix: build the data with
  `stats::model.frame()`, or `stop()` on function calls in the formula.
- **Failure** `compute_friedman_test()`, `compute_kruskal_wallis_test()`, `compute_one_way_test()`,
  `report_oneway()`, lines 105-107, 238, 391-393, 598-600: a tibble fails with "cannot xtfrm data
  frames"; a data.table fails in Friedman. `readxl::read_excel()` returns tibbles. Fix:
  `df <- as.data.frame(df)` first, or take columns with `df[[name]]`.
- **Failure** `report_factorial_anova()`, line 1007: `within_full` with a factor not in `within`
  fails with "No variable named W2 in the reference grid", the use `@param within_full` describes.
  Fix: `iv <- unique(c(within, between))` at line 1007 and the same at line 951.
- **Failure** `compute_posthoc()`, lines 1457-1461: `tapply()` uses the raw x and y, not the
  complete cases of line 1456. One NA in bp_before (df_blood_pressure, by agegrp) makes every Tukey
  t and p NA, df 117; right: df 116, p .370, 4.7e-05, .0054. An unused factor level fails ("length
  of 'dimnames' [1] not equal to array extent"). Fix: `cc <- complete.cases(x, y)`,
  `x <- droplevels(factor(x[cc]))`, `y <- y[cc]`, and use them in every `tapply()`.
- **Failure** `report_oneway()`, line 638: when every combination is skipped,
  `df_fisher$bonferroni_p <- adjustment` fails with "replacement has 1 row, data has 0"
  (`cbind(mtcars, id = 1:32)`, dv = 1, iv = 12). Fix: if `nrow(df_fisher) == 0`, stop with a clear
  message.
- **Failure** `compute_one_way_test()`, line 405: with `var.equal = TRUE` a group of one gives
  ss_error, F and p NA (0 * NA). y = 1,2,3 | 4,6,7 | 9,10 | 12: `aov()` gives F 25.31, p .00189.
  `report_oneway()` filters such groups. Fix: `ss_error <- sum((y - ave(y, g))^2)`, or stop when
  any n < 2.
- **Description** `report_factorial_anova()`, line 907: the default `white.adjust = TRUE` removes
  ges in within and mixed designs too (and SSn, SSd in between designs). `@param white.adjust` says
  it affects only between-only designs; `@param observed` and `@return` describe ges. Fix: pass
  `white.adjust = TRUE` to ez only without within factors, or correct the help.
- **Description** `report_manova()`, line 1147: the four tests, the only table in Excel ("critical"
  sheet), use sequential Type I SSCP; the help says "for every term". mtcars unbalanced, cyl:
  Pillai .826 (Type I) vs .787 (car Type III). Fix: say "sequential (Type I)" in @description,
  @return and the title, or use `car::Anova(type = "III")`; write the Type III table to Excel too.
- **Description** `report_oneway()`, line 582: the Homogeneity note warns only about Levene, but
  Bartlett is worse, and Levene uses `center = mean` (line 606). Exponential data, equal variances,
  3 x 20: false alarms .17 (mean Levene), .04 (median), .39 (Bartlett). Fix: `center = median`, and
  a note that Bartlett assumes normality; update roxygen line 504.
- **Description** `report_oneway()`, line 697: the Welch sheet gets the Fisher comments, so its
  pseudo values are called "Sum of Squares". mtcars mpg ~ gear: Welch ss_effect 48.30, ss_error
  20.35; true sums of squares 483.2, 642.8. Fix: a Welch comment list ("not a sum of squares: MS x
  df", numerator/denominator of Welch's F, effect sizes converted from F).
- **Description** `compute_one_way_test()`, line 417: Welch rows say "Assuming
  heteroscedasticity"; Welch does not assume unequal variances. Fix: "Not assuming
  homoscedasticity (Welch)", "Assuming homoscedasticity (Fisher)" at line 408, and roxygen line 303.
- **Description** `report_oneway()`, lines 694-719: p cells are red at p < .05, but significant uses
  the Bonferroni cut-off. mtcars dv mpg, disp, iv gear, carb (cut-off .0125): Fisher disp ~ carb
  p .0257 is red with significant FALSE. Fix: `critical = list(p = paste0("<", adjustment))`, or
  shade the significant column.
- **Description** `report_oneway()`, line 656: the Descriptives sheet includes groups the tests
  dropped (line 599). mtcars carb 6 and 8 (n 1) are listed; the tests use levels 1-4. Fix: compute
  the descriptives on the filtered data, or add a note on the sheet.
- **Description** `report_oneway()`, line 629 (`compute_posthoc()`, lines 1468, 1482): Tukey and
  Games-Howell sheets give |t| with no direction and no mean difference (3:4 t 4.62, matches
  `TukeyHSD()`). t, df and p have no comments. Fix: add diff and signed t, name the direction
  ("4-3"), and comment t, df (N - k or Welch) and p (adjusted, studentized range).
- **Description** `report_oneway()`, line 666: the p column has no comment on any of the six
  sheets; also missing: method and power (Fisher, Welch), H, epsilonsq (Kruskal), Test, Statistic,
  df_1, df_2 (Homogeneity), LEVEL. Fix: add these keys to `comment_text` and
  `comment_fisher_welch`.
- **Description** `report_factorial_anova()`, line 932: the "Levene test" columns hold the
  median-centered (Brown-Forsythe) test. mtcars mpg ~ cyl * am: F 2.736, p .041 =
  `car::leveneTest(center = median)`; mean-centered gives 2.954, p .031. One test over all cells is
  copied to every row (line 993). Fix: say Brown-Forsythe across all cells; show it once.
- **Description** `report_factorial_anova()`, lines 909-938: Effect, F, p and ges have no comment
  on the ANOVA sheets. statistic/p.value on the effect size sheet are Type I F without HC3 (am 2.68
  vs 5.03 on the ANOVA sheet), and power is observed power. Fix: add F, p, Effect and ges keys;
  explain power and "F (Type I, no HC3)".
- **Description** `report_manova()`, line 1147: the column `Group` holds model terms ((Intercept),
  cyl, am, cyl:am, Residuals), with no comment. Fix: rename it `term` and mention it in @return.

### GLM_ANOVA_PLOT.R

- **Failure** `plot_interaction()`, line 297: a DV with fewer than two complete cases stops with
  "undefined columns selected" (mtcars with qsec all NA, dv = c(1, 7), iv = 8:9).
  `plot_oneway()` handles it (lines 142-144). Fix: keep only names in `names(plot_data_df)`, as
  `plot_oneway()` does.
- **Description** `plot_interaction()`, line 228: the legend drops IV2 levels longer than 25
  characters: colors map wrapped labels, but `breaks` lists unwrapped levels. Line 238 passes the
  data column to `labs(color =)`. Fix: `breaks = str_wrap(levels(...), width = 25)`, or wrap via
  `labels =`; set the legend title once with `name =`.
- **Description** `plot_interaction()`, lines 244, 249, 254: only the error bars are dodged
  (`position_dodge(0.1)`), so they sit beside their points (x 0.975/1.025 vs 1). Fix: dodge
  `geom_point()` and `geom_line()` the same way, or drop the dodge.
- **Description** `plot_oneway_diagnostics()`, line 347: groups with one observation are dropped
  silently (mtcars carb: "observations=30"). The help page doesn't say so. Fix: say it in
  @description and name the dropped groups in the caption.
- **Description** `plot_interaction()`, line 152, and `plot_oneway()`, line 100: captions say
  "Bars are confidence intervals" without 95%. The roxygen says "every unique pair", but each pair
  is plotted twice (am_vs_mpg, vs_am_mpg). Fix: "Bars are 95% confidence intervals of the mean";
  say both orders are plotted, or drop the reversed pairs.

### GLM_MEANS.R

- **Calculation** `report_wtests()`, lines 507-511: its own copy of the exact-Z bug listed for
  `compute_wilcoxon_effect_size()`. `wilcox.test()` keeps `exact = NULL`, so for small samples r
  comes from an exact p. y = 1:12 vs 101:112: rwf r = 1.011; `wilcox.test(exact = FALSE, correct =
  FALSE)` and `rstatix::wilcox_effsize()` give .849. Fix: set `args_two_sided$exact <- FALSE` and
  `$correct <- FALSE`, or call the fixed `compute_wilcoxon_effect_size()`.
- **Calculation** `compute_wilcoxon_effect_size()`, line 334: add to the existing exact-Z item.
  Since R 4.6.0 `wilcox.test()` runs the exact test with ties too when n < 50, so the bug is not
  limited to data without ties, and `correct = FALSE` has no effect. Data with ties, n = 75: rwf r
  = .1839 with either `correct`, rstatix .1843. Fix: `exact = FALSE, correct = FALSE`.
- **Failure** `report_ttests()`, `report_wtests()`, lines 222 and 485: both fail on a tibble with
  "cannot xtfrm data frames", because `tempdata[, independent]` stays a tibble. A numeric iv on a
  data.frame works, so this replaces the lead "may fail on a numeric iv". Fix: `df <-
  as.data.frame(df)` at the start, or use `tempdata[[independent]]`.
- **Failure** `report_ttests()`, `report_wtests()`, lines 230 and 493: column names with spaces
  ("blood pressure", "age group") fail with "unexpected symbol" in the pasted formula. Fix: put the
  names in backticks, or use `stats::reformulate()`.
- **Failure** `report_ttests()`, `report_wtests()`, lines 232 and 496: one level with a single
  case (groups of 10, 12 and 1) stops the whole report ("not enough 'y' observations", or
  Bartlett's "at least 2 observations"); no row comes back for the valid pair. Fix: skip such pairs
  with a message, or `tryCatch()` and write NA.
- **Description** `compute_cohens_d()`, `report_ttests()`, `report_wtests()`, lines 55, 240, 503
  (comments 199, 462; @return 100-102, 380-382): `sd_pooled` is `sqrt((sd1^2 + sd2^2) / 2)`, not
  the pooled SD, so d is d_av (`effectsize::cohens_d(pooled_sd = FALSE)`). `report_ttests(df_insurance,
  charges, iv = 4)`, children 0/2/3 vs 5: rwf .401/.661/.720, pooled d .302/.503/.558. The
  examples compare with `pooled_sd = TRUE`, equal only when n1 = n2. Fix: use the n-weighted pooled
  SD (also fixes the listed r), or rename the column and say d_av.
- **Description** `report_wtests()`, lines 521-522 (comments 454-455): CI_l and CI_u are the CI of
  the Hodges-Lehmann location shift, not of a mean difference, and the exact test gives its own
  level (a "99.3 percent" interval on 30 vs 45 values with ties). Neither the level nor the
  estimate is in the table. Fix: add `estimate` and `conf_level` columns and say so in the comments.
- **Description** `report_ttests()`, `report_wtests()`, lines 204, 209, 467, 472: Bartlett's test
  is read as "significant values indicate heteroscedasticity", but it assumes normality. Equal
  variances, n = 40 + 40: p < .05 in 26% (exponential) and 35% (t(3)) of samples, against 4-5% for
  `car::leveneTest(center = median)`. Fix: use Brown-Forsythe, or say Bartlett needs normal data.
- **Description** `report_wtests()`, line 545: the Wilcoxon results go to a sheet named "t test".
  Fix: `sheet = "wilcoxon test"`.
- **Description** `compute_wilcoxon_effect_size()`, lines 290-291 and 327: the description speaks
  of "the alternative used", but `alternative` is hard-coded, and passing it fails with "matched by
  multiple actual arguments". Fix: say it always uses the two-sided test, or add an `alternative`
  argument that r ignores.
- **Description** `report_ttests()`, `report_wtests()`, lines 277-278 and 543-544: `bonferroni_p`
  holds the adjusted alpha 0.05 / k (0.00833 on every row of iris, 6 rows), not
  `p.adjust(p, "bonferroni")`. Fix: rename it `bonferroni_alpha` (needs your OK), or add a
  `p_bonferroni` column.
- **Description** `report_ttests()`, `report_wtests()`, comments at lines 191-194, 202-203, 451-452,
  457, 465-466: W's comment doesn't say it is the Mann-Whitney U of level1; the t test's CI doesn't
  say mean1 - mean2, its level, or -Inf/Inf when one-sided; K-squared and Bartlett's df share one
  text; `method` has an empty comment box; the `df` key of `report_wtests()` matches no column.
  Fix: write these comments, drop the `df` key.

### GLM_CORRELATION.R

- **Calculation** `report_correlation()`, line 158: with `y`, `p_lower_adjusted` shows unadjusted p
  values of other pairs under wrong labels. mtcars[, 1:3] vs [, 4:6]: "wt-hp" = 1.29e-10, the
  unadjusted p of mpg-wt (Holm 1.04e-09 in `result$p.adj`); "wt-drat" = 1.22e-07, unadjusted
  cyl-wt (Holm 6.09e-07). `symmetric_matrix()` relabels the rows. Fix: with `y`, use
  `data.frame(result$p.adj)`.
- **Calculation** `report_correlation()`, line 147: for Kendall, the CI and se also use Pearson's
  formulas (the p values are already listed). mtcars mpg-qsec, tau = .315: rwf CI [-.037, .598],
  se .173; Fieller et al. (1957) [.081, .516]; bootstrap [.089, .521], SE .109. Fix: CI
  `tanh(atanh(tau) +/- z * sqrt(.437 / (n - 4)))`, or leave out CI, se and t for Kendall.
- **Failure** `report_correlation()`, line 155: with `y`, every `*_lower` table keeps only the
  lower triangle of the x-by-y matrix. mtcars[, 1:3] vs [, 4:6]: `r_lower` shows 3 of the 9
  correlations of `cor(x, y)`; the ci table has all 9. The scatterplots show x-x pairs only. Fix:
  with `y`, keep the full matrices, and draw x-y scatterplots or none. Also move the lead "fails
  when x and y differ in columns" (line 158) to confirmed.
- **Description** `report_correlation()`, lines 179-180: the p and p_adjusted sheets use
  `numFmt = "#0.00"`, so p = 1.13e-06 reads 0.00. With `y`, the CI sheet gets a duplicate `r.1`
  column from `result$ci.adj`. Fix: `"0.000"` or `"0.00E+00"`; take only `lower.adj` and
  `upper.adj` from `ci.adj`.
- **Description** `compute_power_r()`, line 67: column `p` holds alpha (0.05 on every row); the
  caption doesn't name the alternative ("greater" gives .497 at n = 30, two-sided .371);
  `compute_power_r_matrix()` (line 101) has no column for min/max/mean/median. Fix: rename to
  `sig_level`, add the alternative to the caption, add a `statistic` column.
- **Description** `report_choric_serial()`, lines 211 and 240-243: `...` is documented as passed
  to `psych::polychoric` but goes to all four functions; `polyserial()` and `biserial()` take no
  `...`, so `global = FALSE` fails with "unused argument". Fix: document tetrachoric/polychoric
  only, and don't pass `...` to the other two.
- **Description** `plot_corrplot()`, line 9: `fill_limits` is documented as "lower and upper limit",
  but line 25 uses 3 values: lower, midpoint, upper. Fix: "lower limit, midpoint and upper limit
  of the fill scale".

### EXPLORE_ASSUMPTIONS.R

- **Calculation** `outlier_summary()`, line 535: z uses the sample's own mean and SD, so |z| <=
  (n-1)/sqrt(n). 3.29 can't be reached for n <= 12, 2.58 for n <= 8, 1.96 for n <= 5.
  `c(rep(0, 9), 100)` gives 0% beyond 3.29 (z = 2.85). Fix: say so in @details (Shiffler, 1988), or
  return NA for the unreachable columns.
- **Failure** `report_normality_tests()`, line 425: add to the listed factor failure. A character
  column is not dropped either: it warns "NAs introduced by coercion" and is reported as "OUT OF
  BOUNDS SAMPLE SIZE" with n = 20. Fix: `df <- df[, sapply(df, is.numeric), drop = FALSE]`, as
  `plot_boxplot()` does.
- **Failure** `report_normality_tests()`, line 505: when every column is skipped and `file` is
  given, it fails with "undefined columns selected" in `excel_critical_value()`. A constant column
  is reported as a sample-size problem, here and in `plot_normality_diagnostics()` (line 86). Fix:
  write the xlsx only when rows exist; give zero variance its own message.
- **Description** `plot_boxplot()`, line 388: the caption "Observations=" is `nrow(df)`, NAs
  included. rnorm(40) plus 10 NAs gives 50; mtcars mpg with 20 NAs gives 32, but the box holds 12.
  Fix: show the non-missing count of each variable.
- **Description** `report_normality_tests()`, line 505: the xlsx shows p with 2 decimals. mtcars
  hp: Shapiro-Wilk .0488 shows "0.05" in red, Shapiro-Francia .0548 "0.05" uncolored. Fix: format
  p as `"0.000"`.
- **Description** `report_normality_tests()`, line 425: a vector input is labeled "df" in all 7
  rows. Fix: use the `data_name` / `is_vector` pattern of the plot functions.
- **Description** `plot_histogram()`, lines 251-253: with one numeric column the name is set to
  "", so the x label and list name are empty (`mtcars[, "mpg", drop = FALSE]`, vectors). Fix:
  remove `names(df)[1] <- ""` and use the `plot_qq()` pattern for vectors.
- **Description** `plot_histogram()`, line 261: `xlims` drops values from the bars silently, but
  the caption still counts them: mtcars hp with c(0, 150) plots 19 values, caption says 32. Fix:
  `coord_cartesian(xlim = xlims)`, or document it.
- **Description** `outlier_summary()`, line 515: the help calls 1.96, 2.58 and 3.29 the "95 %, 99 %
  and 99.9 % tails"; they are the two-sided 5, 1 and 0.1 % tails, and the code uses >=, not
  "exceeds". The calculation is right. Fix: reword the help.
- **Description** `report_normality_tests()`, lines 494-497: the note "Significant values indicate
  deviation from normality" is defined but never used (`instruction = ""`); the statistic column
  mixes eight statistics without a comment. Fix: pass `instruction = message`, add header comments.
- **Description** `plot_normality_diagnostics()`, line 92: the PDF is named "file_title.pdf"
  ("pnd_.pdf" with the default title), and the title is not in the PDF metadata, while the help
  says "as the PDF title". Fix: say it is added to the file name, or skip it when empty.
- **Description** `report_normality_tests()`, line 416: it now always returns invisible NULL
  (with `file` it used to return 1), but never the results. Fix: return
  `invisible(list(result = result_df))`, update @return, and in pwf's make_reference.R take
  `result` from it in place of the body trick.
- **Description** `plot_histogram()`, `plot_qq()`, lines 217 and 291: the help says "A progress
  bar is printed", but `pb = FALSE` by default. Fix: "when pb = TRUE", or delete the sentence.

### GLM_LINEAR_REGRESSION.R

- **Failure** `report_regression()`, line 282: the VIF sheet disappears without a message for any
  model with a factor or an interaction. `car::vif(type = "predictor")` then returns a GVIF table,
  `1 / vif_result` fails inside `try(silent = TRUE)`. `lm(mpg ~ factor(cyl) + wt)` and
  `lm(mpg ~ qsec * hp)` give 0 rows; `car::vif()` works (GVIF 2.58 for cyl and wt). Fix: report
  GVIF, Df and GVIF^(1/(2*Df)) (compare with sqrt(10)), and `message()` when VIF fails.
- **Failure** `report_regression()`, line 278: fails for an `lm` fitted with
  `na.action = na.exclude` on data with NAs ("residuals include missing values" in
  `durbinWatsonTest`). Fix: if `inherits(model$na.action, "exclude")`, refit with
  `stats::update(model, na.action = stats::na.omit)`.
- **Failure** `report_regression()`, line 340: the Call sheet pastes the call element by element.
  `data = mtcars[mtcars$am == 1, ]` gives 4 rows starting "lm(mpg ~ wt,data=[)"; `subset = am == 1`
  is lost (shows data=mtcars, though 13 of 32 rows were used). Fix:
  `paste(deparse(model$call), collapse = " ")`.
- **Failure** `plot_scatterplot()`, line 114: the y = 0 line is drawn when x spans 0, not y, so
  with x in [-2, 2] and y near 10 the y axis runs from 0 and squashes the points. Fix: test
  `tempdata[, 2]` on line 114.
- **Description** `report_regression()`, lines 250 and 321: the ANOVA sheet is `anova(model)`,
  sequential (type I) tests, but its comment and title describe the overall model against the
  baseline. `lm(mpg ~ qsec + hp + wt)`: qsec F = 29.71, p = 8.1e-06; in the order wt + hp + qsec,
  F = 1.35, p = .255. The overall F(3, 28) = 47.15, p = 4.5e-11 is in no sheet nor `result$r`.
  Fix: add the overall F, df and p to `result$r`; describe the rows as type I tests (or use
  `car::Anova(type = 2)`).
- **Description** `report_regression()`, lines 331 and 391-397: the Durbin-Watson columns are
  named dw.r, dw.dw, dw.p, dw.alternative, but the comment keys are r, dw, p, so no column comment
  reaches the sheet (only the A1 title). Fix: key the comments as dw.r, dw.dw, dw.p (the tests
  read these names), or rename the columns and update test-GLM_LINEAR_REGRESSION.R lines 155-158.
- **Description** `report_regression()`, line 283: the VIF table has rows 1..k, no predictor
  names, because `car::vif(type = "predictor")` returns an unnamed vector. With 10 mtcars
  predictors, nothing shows that row 2 (VIF 21.6) is disp. Fix: use `car::vif(model)`, or set the
  row names to the term labels.
- **Description** `report_regression()`, line 302: the Diagnostics column "effects" is
  `model$effects` (Q'y), not a per-case value: the intercept's -113.65 sits on the row Mazda RX4.
  Fix: drop it from the diagnostics; return it on its own if wanted.
- **Description** `report_regression()`, line 278: the Durbin-Watson p is a bootstrap p
  (1000 reps, no seed) that changes between runs: .072, .066, .056 for three seeds, against the
  exact p = .059 of `lmtest::dwtest()`. Nothing says so. Fix: describe it as a bootstrap p, or
  use `lmtest::dwtest(model, alternative = "two.sided")`.
- **Description** `report_regression()`, line 414: standardized residuals beyond +-1.96 are
  called problematic and highlighted, but about 5% of cases fall there in a correct model (4.9%
  in a simulation, n = 1000). Same in the @note (line 175). Fix: say about 5% beyond 1.96 and 1%
  beyond 2.58 are expected; highlight at +-3.29 (Field et al., 2012).
- **Description** `report_regression()`, line 416: "Cook's distance indicates leverage" (also the
  @note, line 185). Cook's D measures influence: residual and leverage combined. Fix: "measures
  the influence of a case on the model as a whole; values > 1 are a concern".
- **Description** `report_regression()`, line 417: the average leverage is given as (k+1)/n with
  k predictors. It is p/n, p = number of coefficients: `lm(mpg ~ factor(cyl) + wt)` has mean hat
  .125 = 4/32, not .094. "Between 0 and 1" is between 1/n and 1 with an intercept. Fix: write p/n
  with p = `length(coef(model))`.
- **Description** `report_regression()`, line 420: the DFFITS comment describes the raw change in
  the fitted value, but `stats::dffits()` is scaled: Mazda RX4 raw -0.2696, column -0.2756. Fix:
  "change in the predicted value when the case is left out, in standard errors".
- **Description** `report_regression()`, line 264: "average VIF greater than 1" flags every model
  (VIF >= 1; independent predictors give 1.00004). The tolerance cut-offs .1/.2 are credited to
  "Field & Myers(2012)". Fix: "substantially greater than 1 (Bowerman & O'Connell, 1990)" and
  "tolerance below .1 serious, below .2 potential problem (Menard, 1995)".
- **Description** `report_regression()`, line 245: the "standardized" comment omits that the
  outcome is in SDs too, and the 2.5 %/97.5 % columns are commented just "Confidence Intervals",
  though they bound the unstandardized Estimate. Fix: say both.
- **Description** `plot_scatterplot()`, line 84: the caption's "Angle" is in data units, without a
  unit, so it matches the drawn line only with `coord_equal = TRUE`; the `degrees > 180` branch
  (lines 85-87) never runs, since `atan()` lies in (-90, 90). Fix: show the angle only with equal
  axes or label it so; remove the dead branch.

### GLM_LOGISTIC_REGRESSION.R

- **Calculation** `report_logistic()`, lines 282 and 285: with a factor outcome,
  `as.numeric(model$model[, 1])` gives 1/2 against predicted 0/1, so every classification table
  is wrong. infert `case_f ~ age + parity + spontaneous`: a 3x3 Confusion Matrix, accuracy 0.66;
  the 0/1 outcome gives [138 35; 27 48], accuracy 0.75. Fix: `observed <- as.numeric(model$y)`;
  for validation data, `y == levels(y)[2]`.
- **Calculation** `report_logistic()`, lines 216-217: Cox-Snell and Nagelkerke R2 use n = number of
  rows. infert `case ~ spontaneous + induced` as 248 rows gives .137/.190 (as DescTools), but as 16
  weighted rows with the same deviance gives .898/.898. Fix: use `logLik()` of the model and the
  null model, with `n <- sum(model$prior.weights)`, or `DescTools::PseudoR2()`.
- **Calculation** `output_compare_model_logistic()`, line 101: no check that both models use the
  same cases. infert with `spontaneous[1:30] = NA`, `case ~ age` (248) against
  `case ~ age + spontaneous` (218): X^2 = 104.97, df = 31, p = 5.7e-10; `anova()` stops. Fix: stop
  when `nobs(model1) != nobs(model2)`, or use `anova(model1, model2, test = "Chisq")`.
- **Calculation** `report_logistic()`, line 285: with `validation_data`, `get_all_vars()[, 1]`
  reads the raw variable, not the response. `I(mpg > 20) ~ wt` gives a 29x29 Confusion Matrix of
  mpg values. Fix: `model.response(model.frame(formula(model), validation_data))`, then 0/1.
- **Calculation** `report_logistic()`, line 291: with `validation_data`, the cut-off is tuned on
  the validation data itself, so the held-out results are optimistic. infert 124/124 split: the
  training cut is .350, rwf's is .461; validation accuracy .694 against .782. Fix: choose the cut
  on the training data, apply it to the validation data, and write the cut in the sheets.
- **Failure** `output_compare_model_logistic()`, line 102: model1 must be the smaller nested
  model, and the help doesn't say so. Reversed order gives X^2 = -37.13, df = -2, p = NaN
  (`anova()`: 37.13, df 2, p = 8.65e-09). The help example compares the non-nested `case ~ age`
  and `case ~ education` (p = 1). `1 - pchisq()` underflows to 0, also at line 207 of
  `report_logistic()`. Fix: order the models or stop when df <= 0, use
  `pchisq(lower.tail = FALSE)`, and use a nested example.
- **Failure** `report_logistic()`, line 253: an aliased coefficient makes it stop ("differing
  number of rows: 3, 4"): `summary()` drops aliased terms, `exp(coef())` keeps them as NA. Fix:
  `"Odds Ratio" = exp(model_summary$coefficients[, "Estimate"])`.
- **Failure** `report_logistic()`, line 282: a `cbind(successes, failures)` outcome makes it stop
  ("all arguments must have the same length"). Fix: stop with a clear message for non-binary
  responses, or expand grouped data to cases.
- **Failure** `report_logistic()`, line 232: a model fitted with `na.action = na.exclude` makes it
  stop ("differing number of rows: 243, 248"): the residuals are padded to 248 rows. Fix: build
  scores from unpadded values, or pad `model$model` the same way.
- **Description** `report_logistic()`, lines 326, 328 and 330: the residual cut-off notes and "VIFs
  over 10 are problematic" are passed as unnamed `comment =` strings, which `excel_generic_format()`
  drops; those three sheets get no comment. Fix: pass them as `title =`, or as comments named after
  the columns.
- **Description** `report_logistic()`, line 201: the rule "dfbeta >= 1" (and @note, lines 138-139)
  is for standardized DFBETAS, but the columns are unstandardized `dfbeta()` (max .218 against
  dfbetas .522 on infert), which depend on units. Fix: report `dfbetas()` with the rule, or drop
  the cut-off.
- **Description** `report_logistic()`, line 237: "residuals" are working residuals, not y - p,
  and "effects" is Q'y, not a per-case value (its first values belong to the coefficients). Fix:
  rename to working_residuals or use response residuals, drop effects, and say which residuals in
  @return.
- **Description** `report_logistic()`, line 299: the Confusion Matrix title says "Rows: Expected",
  but the rows are predicted classes; the cut-off used (.4376 on infert) is not in the workbook,
  and the "p" row and column are unexplained. Fix: "Rows: predicted, columns: observed;
  cut-off = <value>; p column = precision, p row = recall, corner = accuracy".
- **Description** `report_logistic()`, line 219: "Hosmer and Lemeshow R^2" is McFadden's R2 (.1156)
  and reads like the Hosmer-Lemeshow test, which rwf doesn't compute; the X^2 sheet calls it "R2"
  and its note doesn't say it is a test against the intercept-only model. The header's R^2L (line
  8) is 1 minus the computed value, and BIC (line 10) should be -2LL + k log(n). Fix: relabel,
  rewrite the note and both formulas.
- **Description** `report_logistic()`, line 202: the average leverage (k+1)/n (also @note, lines
  140-145) is wrong with factors: `case ~ education + age` has sum of hat values 4, not 3. Fix:
  p/n with p = `model$rank`.
- **Description** `report_logistic()`, line 159: the help examples pass gaussian, poisson and quasi
  models, whose output is still labeled "Odds Ratio" and logistic pseudo R2. The
  `plot_logistic_model()` @param says "outcome should be last", but the outcome is found by name.
  Fix: stop unless binomial with logit link, drop those examples, fix the @param.

### GLM_EFA.R

- **Calculation** `report_efa()`, lines 777-786: the score adequacy sheet uses psych's `model$R2`,
  which is too low for oblique rotations (oblimin, psych's default). bfi[1:15], 3 oblimin factors:
  correlation .80 .84 .78, where sqrt(diag(S'R^-1 S)) gives .891 .868 .883; minimum_correlation
  .28 .40 .23 should be .59 .51 .56. Varimax is right. Fix: `S <- unclass(model$Structure)`;
  `r2 <- diag(t(S) %*% solve(model$r, S))`, then sqrt(r2) and 2 * r2 - 1.
- **Calculation** `compute_residual_stats()`, line 289: with two matrices, RMSR and the count of
  large residuals use the full matrix, diagonal and both triangles. mtcars[, 1:5], one factor:
  RMSR .1357 against psych's rms .0490; count 7 against 1; proportion 1.40 against .10. Fix: use
  `(model - data)[upper.tri(model)]`; update test-GLM_EFA.R:120-127; drop "or covariance" from
  the help.
- **Calculation** `report_efa()`, line 786: for `principal()` models the score adequacy sheet shows
  r2 below 1 and adequate FALSE (bfi[1:15], 3 oblimin components: correlation .89 .90 .87), but
  component scores are exact: diag(S'R^-1 S) = 1 1 1. Fix: the diag(S'R^-1 S) fix above gives 1;
  or skip the sheet when `model$fm` is NULL.
- **Calculation** `model_loadings()`, lines 240-248: loadings are rounded to 2 decimals before the
  cut. With cut = .30, a loading of 0.296 shows as 0.3, while `compute_item_checks()` calls it not
  salient. Through `compute_efa_cfa()` (cut = 0.001) every loading under 0.005 becomes NA (bfi E3
  P2F1 is -0.0024 in psych) and the returned loadings are rounded. Fix: apply the cut to the
  unrounded values, then round; `efa_loadings()` can use cut = 0. This replaces the A4 (-0.0017)
  entry under compute_efa_cfa().
- **Calculation** `report_efa()`, line 789: complete_cases and missing_percent use every column of
  `df`, not the items. `report_efa(model, df = psych::bfi)` for a bfi[, 1:15] model shows 2236 and
  0.93%; the items have 2563 and 0.73%. Fix: use
  `df[, intersect(colnames(model$r), colnames(df)), drop = FALSE]`, or say `df` must hold only the
  items.
- **Calculation** `report_efa()`, line 722: `principal()` stores no `nh`, so with missing data
  harmonic_n and Bartlett's N are the row count. bfi[1:15]: 2800 and chi square 10631.24, where
  fa() gives 2762.26 and 10487.59. Fix: when `model$nh` is NULL,
  `np <- psych::pairwiseCount(df[, colnames(model$r)])`; `nh <- 1 / mean(1 / np)` (whole matrix,
  as psych does).
- **Failure** `plot_loadings()`, line 83: `sort = TRUE` has no effect. After melt, `variable` is
  character, so the axis is alphabetical (A1 ... O5), not psych::fa.sort's N1 N2 N3 N5 N4 E2 ....
  Fix: `factor(loadings$variable, levels = rev(load$variable))`, and the same levels for variable
  and relation in the correlation heatmap.
- **Failure** `plot_loadings()`, line 75: `data.frame(model$r, ...)` runs check.names, so items
  named "a-1", "a 3", "1a4" become a.1, a.3, X1a4 on the x axis only, and the columns are sorted
  by the changed names. Fix: `check.names = FALSE`, and the same factor levels for relation and
  variable.
- **Description** `compute_factor_reliability()`, line 498, and `report_efa()`, line 675: omega is
  (sum |pattern loading|)^2 / 1'R1, not McDonald's omega total, so it falls below alpha. bfi, 5
  oblimin factors: .554 against alpha .762 (psych::omega one-factor .764). Yet the help (line 472)
  and the Excel comment say alpha is at most omega, and the omega < .70 flag (line 930) marks the
  factor unreliable. Fix: use `psych::omega(R_items, nfactors = 1)$omega.tot` per factor, or
  reword both texts.
- **Description** `plot_loadings()`, line 102: the stacked chart plots abs(loading) summed across
  factors under "Loading". bfi A1's -0.41 is drawn positive, and the bar length is neither a
  loading nor a communality. Fix: plot signed loadings (dodge or facets), or say in the title that
  the bars are stacked absolute loadings.
- **Description** `report_efa()`, lines 632 and 772: for N < 50, .75 is called the significant or
  critical loading for this N, but Hair et al. (2010) start at 50. Every mtcars example (N = 32)
  hits it. Fix: say in the comment and title that the sample is below Hair's table and .75 is a
  floor, or return NA with a message.
- **Description** `report_efa()`, line 942: the communalities sheet's title is
  `instruction_kaiser`, which is mostly about eigenvalues and the residual histogram; the
  eigenvalues sheet has no title. Fix: move the Kaiser and eigenvalue sentences to the eigenvalues
  sheet, the histogram sentence to residual stats, and keep only the communality part here.

### GLM_SEM.R

- **Failure** `report_cfa()`, line 362: a CFA fitted from `sample.cov` and `sample.nobs` stops at
  `lavaan::predict()` ("sample statistics were used for fitting and newdata is empty"), so nothing
  is returned. Fix: compute the scores only when `model@Data@data.type == "full"`; otherwise use
  an empty data frame and skip the Scores sheet.
- **Failure** `simulate_cfa_fit()`, lines 479-480: one fit that does not converge stops the whole
  simulation: `lavaan::inspect(fit, "fit")` errors and future_lapply passes it up. Common at
  minnobs = 50 with weak loadings. Fix: wrap the fit in tryCatch; when it fails or
  `lavInspect(fit, "converged")` is FALSE, return NA indices and a converged column.
- **Description** `report_cfa()`, lines 362-366: the Scores sheet renames the items X1..Xp and
  numbers rows 1..n. After listwise deletion (10 NAs in 100 cases), row 3 holds case 4, and every
  row after is shifted; with groups the items are V1..V9 and rows are sorted by group. Fix: name
  columns with `lavaan::lavNames(model, "ov")`, add a case column from
  `lavInspect(model, "case.idx")`, and say in @return that only used cases appear.
- **Description** `report_cfa()`, line 361: the Sample_Covariance sheet has columns X1..X5 and no
  item names; two groups sit side by side unlabeled (9 x 18); with `missing = "ML"` it is not the
  H1 matrix lavaan fits (ITEM1 variance 1.500 against 1.485). Fix: use
  `lavaan::lavInspect(model, "sampstat")` and its `$cov` per group.
- **Description** `simulate_cfa_fit()`, lines 417-418 and 430-431: "bootstrapped from the observed
  correlation structure" is wrong. The data are drawn with `MASS::mvrnorm()` from the pairwise
  covariance and the means: no rows are resampled, and non-normality is lost. Fix: say "simulated
  from a multivariate normal with the means and covariance of df".
- **Description** `simulate_cfa_fit()`, lines 408-410: "repeatedly" and "useful for power
  analysis" overstate it: each sample size gets one data set and one fit, so the curve is sampling
  noise, and no power is computed. Fix: add a `reps` argument with mean indices and the share
  meeting cut-offs, or say it fits one simulated data set per sample size.
- **Description** `report_cfa()`, line 360: `free.remove = FALSE` lists the 10 free parameters in
  Modification_Indices too, with mi of about 0, sepc.all up to 1.000 and decision "(i)". Fix: use
  lavaan's default `free.remove = TRUE`.
- **Description** `report_cfa()`, lines 392-395: Fit_Indices, Parameters and Modification_Indices
  use numFmt "#0.00", so p = .0038 shows as 0.00, p = .049 as 0.05, RMSEA .055 as 0.06 and npar as
  11.00. The stored values are exact. Fix: numFmt "0.000", or a p value format for the pvalue
  columns.
- **Description** `plot_cfa_gg()`, line 149: in "eq" mode, the factor covariance arcs get empty
  labels (HS model with labels a and b: the visual-textual arc shows "" for est 0.42), while
  loadings fall back to the estimate. Fix: use the same `ifelse(is.na(label) | label == "", ...)`
  fallback as lines 123-127.
- **Description** `plot_cfa()`, lines 269-273: the help calls plot_cfa a "drop-in replacement for
  plot_cfa()" with "same keys as the original". Fix: say it draws the diagram in circle, tree and
  spring layouts with unstandardized, standardized and labeled parameters, keyed
  `<layout>_<estimates|standard_estimates|parameters_with_equality_constraints>`, failed plots
  dropped.
- **Description** `simulate_cfa_fit()`, lines 464-468: the "Correlation-based: resample from
  observed data" example builds `df` but never calls `simulate_cfa_fit(df = df)`. Fix: add the
  call (for example minnobs = 50, maxnobs = 500, stepping = 150) and say "simulate from the
  covariance matrix of the observed data".
- **Other** `report_cfa()`, line 343: `options(fit = ...)` has no effect: lavaan never reads it, and
  the sheet holds all 50 `fitMeasures()`. AGFI, AICc and CAIC are not lavaan names. Fix: drop the
  line; for a short list use `lavaan::fitMeasures(model, c("chisq", "df", "pvalue", "cfi", ...))`.

### GLM_VALIDITY.R

- **Calculation** `compute_efa_cfa()`, line 261: lavaan fixes the first loading to +1, so when a
  dimension's first item is reverse keyed, the CFA loadings and scores are reversed. bfi:
  cor(cfa_scores, reverse-scored mean) is -0.965 for A and -0.993 for E; the used_items_cfa_score
  sheet gives A-C -0.25 where the mean scores give +0.26. Fix: in the lavaan syntax only, put a
  forward item first (`order(dimensions$key[...])`; key = -1 is forward); say in @details that the
  EFA sign is psych's choice.
- **Failure** `compute_efa_cfa()`, lines 261-263: item names with spaces make every CFA fail
  silently ("a name that contains spaces must be quoted" becomes "Skipping the CFA of C"); all CFA
  columns are NA and cfa_scores has 0 columns, while the EFA runs. Fix: fit on a copy with
  `make.names(unique = TRUE)` names and map them back before the merges, then document it.
- **Failure** `compute_efa_cfa()`, lines 387 and 459: numeric dimension codes are used as column
  positions. Codes 2 and 3 stop with "new columns would leave holes"; codes 1 and 2 give columns
  named V1 and V2. Fix: `dimensions$dimension <- as.character(dimensions$dimension)` after line
  141.
- **Description** `compute_efa_cfa()`, line 284: Model 5 is reported as valid when the solution is
  improper. bfi A: RI variance -0.846 (post.check FALSE), standardized_RI 1.03, yet CFI .971 is
  shown as ordinary. RI_u is the loading fixed at 1, and the RI variance is in no output. Fix:
  check `lavInspect(model_ri, "post.check")` and flag or blank Model 5; report the RI variance;
  comment RI_u as "fixed to 1".
- **Description** `compute_efa_cfa()`, lines 255 and 423-425: column n is the row number within
  the dimension (bfi A: A3 = 1 ... A1 = 5, then 6-7 for fit rows), not a sample size, and has no
  comment; dimension and variable get empty comment boxes. Fix: rename n (for example "row") or
  comment it, describe it in @return (line 70), and fill or remove the empty comments. (Empty
  comments not double-checked.)
- **Description** `compute_efa_cfa()`, line 350: the CFA_RI_Coefficients sheet has merge-suffix
  columns ri.x (unstandardized, always 1) and ri.y (standardized), with no comments. Fix: name them
  ri and ri_std at lines 340 and 343, like lambda and lambda_std.
- **Description** `compute_efa_cfa()`, line 447: the CFA rows give RMSEA.CI.LOWER and UPPER but
  not the level (lavaan's is 90%), while the EFA rows show RMSEA_CONF. Fix: add "rmsea.ci.level"
  to names_fit and desired_order (lines 331 and 374), or write "90% confidence interval" in the
  comment and @return.

### GLM_IRT_T.R

- **Calculation** `compute_ability()`, lines 507-523: with `plot = TRUE` the repeat loops multiply
  `product` and `product_map` by 10 until their maxima reach .1, and these scaled values are
  returned in `product` and `icc`. Help example, pattern c(1,0,1,0,1,0,1,0): max(product) is
  6.42e-4 with `plot = FALSE`, 0.642 with `plot = TRUE`; `icc$map` is multiplied by 1e4. The ML and
  MAP estimates are not affected. Fix: rescale copies for the plot only and return the unscaled
  likelihood and posterior in both modes.
- **Failure** `compute_scores()`, line 573: a row with an NA gives `which()` = integer(0), and `c()`
  drops it, so later scores shift up a row. Help example, 4 rows, row 2 with one NA: 3 scores,
  those of rows 1, 3 and 4. Tied maxima add values (2 rows give 4). With `plot = TRUE` an NA stops
  at line 509. Fix: in `compute_ability()` sum the log-likelihood over non-missing comparisons and
  use `which.max()`; return NA when none is answered; fill `rep(NA_real_, nrow(mydata))` by index.
- **Failure** `cfa_icc_index()`, line 368: `nitems / nfactors` is not checked.
  `cfa_icc_index(nitems = 10, nfactors = 3)` returns 1, 4.33, 7.67, ... without a warning, so items
  are silently repeated or skipped. (The nfactors = 1 bug is already listed.) Fix:
  `if (nitems %% nfactors != 0) stop("nitems must be a multiple of nfactors")`.
- **Failure** `compute_icc_thurstonian()`, line 456: the loop takes `gamma[i]` and `psi[i]` without
  a length check. The help example's 12 gammas and psis with its 8 lambdas give 8 curves with the
  wrong thresholds for curves 3-8, and no error. `compute_ability()` and `compute_scores()` pass it
  on. Fix: `stopifnot(length(gamma) == length(lambda), length(psi) == length(lambda))`.
- **Failure** `score_tirt()`, lines 806-807: patterns are aligned to `lambda` by name, but `tau`,
  `theta_diag` and `nu` are used by position even when named. A reversed named `tau` changes the
  scores by up to 0.56, with no warning. lavInspect() output comes in lambda's order, so only
  vectors the user builds are at risk. Fix: reorder named vectors with `[rownames(lambda)]`, and
  stop if a name is missing.
- **Failure** `compute_solve()`, line 917: the test `M[pivot, i] == 0` catches only exact zeros.
  For `matrix(c(.1, .2, ..., .9), 3)`, `solve()` stops (rcond 5.8e-18), but `compute_solve()`
  returns an "inverse" with entries up to 3.6e16. @details (line 872) says it stops.
  `score_tirt_pattern()` inverts Psi with it. Fix: stop when
  `abs(M[pivot, i]) < n * .Machine$double.eps * max(abs(a))`.
- **Failure** `score_tirt()`, line 1048: with one trait, `apply()` returns a vector, `t()` makes it
  1 x n, and `colnames(scores) <-` stops ("length of 'dimnames' [2] not equal to array extent").
  Fix: build the result with `do.call(rbind, lapply(...))`, then set the dimnames.
- **Description** `score_tirt_pattern()`, line 792: the help example uses
  `as.numeric(triplets[1, ])`, in the data's column order (i1i2 i1i3 i2i3 ...), while `lambda` rows
  are in another order (i1i2 i1i3 i4i5 ...). It gives (-0.26, 0.09, -0.66); the aligned pattern and
  `score_tirt()` row 1 give (0.30, -1.21, 0.14). Fix: `triplets[1, rownames(pars$lambda)]`, and
  reorder named patterns inside the function.
- **Description** `compute_ability()`, line 471 (also lines 388, 437, 541): `icc_cfa()` drops the
  -lambda_k * eta_b term, so the "single dimension" score holds the other traits at 0 and is biased.
  Simulation, 3 independent traits: the trait-1 MAP score correlates .78 with eta1 and -.11 and
  -.10 with eta2 and eta3. The help doesn't say so. Fix: say it in @details of the four functions,
  point to `score_tirt()` and add the formula.
- **Description** `icc_cfa()`, `compute_icc_thurstonian()`, `compute_ability()`, line 392: gamma,
  lambda and psi are per comparison, not per item. psi is the pair variance psi_i^2 + psi_k^2 (the
  help example's psi give item variance 1); thurstonianIRT's psi is an SD. lambda must be -lambda_k
  when the scored item is second in the pair. Fix: reword @param psi, lambda and gamma this way, and
  @return "one column per comparison".
- **Description** `score_tirt_pattern()`, `score_tirt()`, lines 752-755: the likelihood uses only
  diag(Theta) and ignores the residual covariances of pairs in a block (largest 1.43). Scores match
  `predict(fit, local_independence = TRUE)` within 0.0003, but differ from default `predict()` by
  up to 0.23. The comment at line 627 says it reproduces `predict()`. Fix: state local independence
  in @details and the comment.
- **Description** `score_tirt_pattern()`, line 728: "binary / ordinal" is wrong; the likelihood is
  Bernoulli 0/1. Other codes give scores with no warning: person 1 coded 1/2 gives (5.59, -4.89,
  -4.98) against (0.30, -1.21, 0.14) coded 0/1. Fix: say "binary (0/1)" and stop when a response is
  not 0, 1 or NA.
- **Description** `extract_tirt_params()`, line 655: the help says `Lambda` (lines 637-655, comment
  at 631), but the function returns `lambda` (line 721), so `pars$Lambda` is NULL. Fix: write
  `lambda` everywhere.
- **Description** `compute_ability()`, line 505: when the likelihood is monotone, `ability_ml` is
  the end of the grid. Pattern c(1,1,0,0,1,1,1,1) gives 6 on seq(-6, 6, .1) and 10 on
  seq(-10, 10, .1). The help doesn't say estimates are grid values. Fix: return NA (or +-Inf with a
  warning) at a grid end; say in @param eta and @return that estimates are grid values.
- **Description** `response_dimension()`, line 338: `dimensions` is the size of each group, not the
  number of dimensions. For blocks of 4 the call needs 6. Fix: @param dimensions "number of elements
  in each group, such as comparisons per block (3 for triplets, 6 for blocks of 4)"; @param items
  "positions to pick within each group".
- **Description** `check_heywood()`, line 1155: check 2 tests `~*~` rows, which in lavaan are scaling
  factors (i1i2 ~*~ i1i2 = 0.40), not residual variances (i1i2 ~~ i1i2 = 2.43). They can't be
  negative, so the check never fires; check 1 already covers these. @details lines 1103-1104 are
  wrong too. Fix: remove check 2 or relabel it, and fix @details.
- **Description** `compute_solve()`, lines 886-900: the examples check the solution with `%%`
  (modulo). `A %% x` gives [0.2 0.2; 0.4 0]; `A %*% x` gives b. Fix: write `\%*\%` in the roxygen.
- **Description** `check_heywood()`, line 1171: the header "STANDARDIZED LOADINGS > 1" also lists
  loadings below -1 (`abs(est.std) > 1`). The "# Programmatic use" example repeats
  `verbose = TRUE`. Fix: print "OUTSIDE [-1, 1]" and use `verbose = FALSE` in that example.
- **Description** `compute_map()`, line 581: the title "Simulate prior distribution" is wrong:
  nothing is simulated; it returns normal prior weights on a grid. Fix: title "Compute normal prior
  weights on a grid".

### GLM_IRT.R

- **Calculation** `report_irt()`, line 124: `residuals(model, type = "Q3")` without
  `rotate = "none"` pairs oblimin-rotated EAP scores with unrotated slopes in models with more than
  one factor. 10 unidimensional 2PL items, N 1000, fitted with 2 factors: Item_2-Item_3 Q3 = 0.55,
  mean 0.39; by hand (and `rotate = "none"`) -0.135, mean -0.08. One-factor models are right. Fix:
  add `rotate = "none"` and a 2-factor test.
- **Description** `report_irt()`, line 98: the Excel comment calls `d` "difficulty", but in
  `coef(IRTpars = FALSE)` it is the intercept: higher d = easier item; b = -d/a1. mirt::LSAT7:
  cor(proportion correct, d) = +.98. TODO.md lists this only for the article. Fix: d = "intercept
  (easiness); difficulty b = -d/a1", or add a b column from `coef(IRTpars = TRUE)`.
- **Description** `report_irt()`, line 101: the G2 sheet calls `model@Fit` G2 "PARSCALE's G^2", but
  it is the full-table likelihood ratio; PARSCALE's G2 is item fit. Its TLI, CFI and RMSEA get SEM
  cut-offs though the table is sparse: 12 items, N 1500 gives G2 2285, df 4071, p 1, RMSEA 0. Fix:
  describe it as the LR G2 against the saturated pattern table and say it is valid only for few
  items and large N; point to M2.
- **Description** `report_irt()`, line 126: Q3 "min"/"max" come from the lower triangle, so each row
  and column covers only half of an item's pairs. Item_2's row max is -0.099 against a full max of
  -0.025. Fix: compute extremes on the full matrix with the diagonal NA, one min/max per item;
  update test-GLM_IRT.R lines 108-127.
- **Description** `report_irt()`, line 156: the M2 sheet title says "M2 ... when all data are
  dichotomous", but the sheet holds M2* and is written for polytomous data too. Fix: "M2* (Cai &
  Hansen, 2013); equals M2 (Maydeu-Olivares & Joe, 2006) when all items are dichotomous. RMSEA_5 and
  RMSEA_95: 90% CI".
- **Description** `report_irt()`, line 118: comment keys AICc, DIC and "SRMR(SRMSR)" match no column
  (mirt 1.49 has SRMSR), and the item fit sheet (S_X2, df.S_X2, RMSEA.S_X2, p.S_X2) gets no
  comments. Fix: rename the key to SRMSR; add keys for M2, p, RMSEA_5, RMSEA_95 and the S_X2
  columns; drop AICc and DIC.
- **Description** `report_irt()`, line 100, and `compute_unidimensional_theta()` @param i
  (GLM_IRT_U.R, line 9): u is called "inattentiveness", but it is the upper asymptote; 1 - u is the
  slip rate. Fix: u = "upper asymptote (1 - u: probability of a slip)"; @param i "upper asymptote
  (1 = no inattention)".
- **Description** `report_irt()`, line 158: the Q3 color scale runs red to green from min to max, so
  large positive Q3 (local dependence) is green. The title calls Q3 a test with cut-offs ".7 to .1";
  under local independence Q3 is about -1/(k-1). Fix: reverse the colors; title "Yen's Q3 residual
  correlations; values .2 above the mean Q3 suggest local dependence (Christensen et al., 2017)".
- **Description** `plot_irt_onefactor()`, line 4: the title "Return data for irt plots" is wrong: it
  returns a ggplot. The "total" facet puts test information and expected total score on one
  unlabeled y axis. Fix: title "Plot item and test information and expected scores"; separate
  facets or label the axes.
- **Other** `report_irt()`, line 134: `itemfit()` and `M2()` with `na.rm = TRUE` use only complete
  rows, while the coefficients use all rows. 8 items, N 600, 8% NA: item fit and M2 use 319 rows,
  and no sheet gives the N. Fix: write the N in the sheet titles, or use `impute = 10` when the
  data have NAs.
- **Other** `report_irt()`, line 120: `options(fit.indices = ...)` changes the user's session and is
  never restored; nothing reads it. Fix: remove the line or add `on.exit(options(pt), add = TRUE)`.

### GLM_IRT_U.R

- **Calculation** `compute_unidimensional_ability()`, line 109: the loop breaks on |delta| < 1e-4
  before applying the step, so the result lags by up to 1e-4. Example 3 says "SHOULD RETURN
  0.0860506" (the `optimize()` value) but returns 0.0861454. Fix: apply the step, then test, or
  correct the documented value.
- **Failure** `compute_unidimensional_ability()`, line 83: only `g = NULL` is expanded. With
  `g = .2` and 12 items, `g[i]` is NA for i > 1 and it stops at line 109. Fix:
  `g <- if (is.null(g)) rep(0, length(u)) else rep_len(g, length(u))`, and check the lengths of a
  and b.
- **Description** `compute_info_1pl()`, `compute_info_2pl()`, `compute_info_3pl()`, line 176: they
  use D = 1 (equal to `mirt::iteminfo()`), while `compute_unidimensional_theta()` and
  `compute_unidimensional_ability()` default to d = 1.702. 2PL a = 1.5, b = 1 at theta 1: 0.5625,
  against 1.63 with D = 1.702 (SE 1.33 against 0.78). No help page says so. Fix: add `d = 1`, or
  state the metric in @param a; add the formulas.
- **Description** `compute_info_1pl()`, `compute_info_2pl()`, `compute_info_3pl()`,
  `compute_se_theta()`, lines 143, 170, 172, 174, 202, 221: examples call one item's information
  "# test information". Fix: "# item information", or sum items for test information.

### FUNCTIONS_TRAIN_TEST.R

- **Calculation** `compute_proportion_accurate()`, lines 510-512: the weighted kappas are wrong on
  short scales too, not only with 10+ categories. `irr::kappa2(sort.levels = TRUE)` sorts labels
  as text: codes -2..2 sort as -1 -2 0 1 2. On 200 pairs, rwf gives linear .670 and squared .811;
  numeric order and `psych::cohen.kappa()` give .748 and .902. Ordered factor low < medium <
  high: .412/.365 against .592/.728. All three kappas are also wrong when one vector is numeric and
  the other a factor or text (found 2026-12-22): `as.matrix()` of the data frame pads the numbers
  to one width, so " 1" and "1" are different classes. Observed `c(1, 10, 1, 10, 2, 2, 10, 1)` and
  predicted `factor(c(1, 10, 10, 1, 2, 2, 10, 2))`: unweighted .127 instead of .442 (both numeric),
  linear -.032 instead of .429; the accuracy (.625) is right. Fix for both:
  code both vectors as integers in one level order and use `sort.levels = FALSE`, or compute the
  kappas from `cmatrix`.
- **Calculation** `result_confusion_performance()`, lines 181-182 and 192-193:
  `ifelse(predicted > i, 1, 0)` assumes the outcome is coded 0/1. Coded 1/2, `confusion()`
  builds a 3x3 table, Overall (.77) counts only label 1 and Mean_proportion is about .29;
  no/yes gives all zeros. No warning. Fix: `lv <- sort(unique(observed))`, stop unless 2 levels,
  predict `lv[2]`/`lv[1]`; document that the second level is the positive class.
- **Calculation** `result_confusion_performance()`, lines 190-192: the cut is picked on
  proportions rounded to 2 decimals, so ties are common. n = 1000, seeds 1-15: 7 seeds returned
  several cuts (seed 2: 6 cuts, a caption of 6 strings); in 5 none was the unrounded best. The
  final matrix uses `mean()` of the tied cuts (.6317 in seed 2), which is none of them. Fix:
  use unrounded proportions and one cut, `cut_points[which.max(mean_proportion)]`.
- **Calculation** `compute_proportion_accurate()`, line 498: "one class away" uses only the
  levels that occur. Observed `c(1, 2, 4, 4, 2, 1)`, predicted `c(2, 4, 4, 2, 2, 1)`: no 3, so 2
  and 4 count as adjacent and `cm_off_diagonal` is 1.00 against .667 within one scale point. The
  help page says so since 2026-12-22. Left (your call): a `levels` argument passed to
  `confusion()` and the kappa weights.
- **Calculation** `confusion_matrix_percent()`, lines 612-618: the loop runs over the sum row too,
  so the p cells of the sum row and column always read 1.00. Line 618 turns NaN into 0: with
  observed `c(1, 2, 3, 3)`, predicted `c(1, 2, 2, 2)`, class 3 (never predicted) gets precision
  0.00 instead of undefined. Fix: loop to `dimensions[1] - 1`, put NA in the sum cells, keep NA.
- **Failure** `plot_confusion_extended()`, line 753: one NA makes TP, FP, Precision, Sensitivity,
  Specificity, Accuracy and Prevalence NA, and the caption reads "Observations: NA". Observed
  `c(0, 1, 1, 0, NA, 1)`: only FN, TN and NPV get values; `compute_proportion_accurate()` gives
  the complete-case accuracy .80. Fix: drop incomplete pairs at the top.
- **Failure** `k_fold()`, `k_sample()`, lines 265-266 and 362-364: a factor outcome (iris
  Species) stops with "'label' must be a numeric variable"; a single factor predictor (infert
  `case ~ education`) stops with "'data' has class 'character'". One numeric predictor gives a
  vector without column names. Fix: `train[, predictors, drop = FALSE]` everywhere, and
  `label = as.numeric(outcome) - 1` for factors or a clear `stop()`.
- **Failure** `k_fold()`, `k_sample()`, lines 256 and 343: `mpg ~ .` stops with "undefined
  columns selected", because `all.vars(model_formula[[3]])` is ".". Fix:
  `predictors <- setdiff(names(df), outcome)` after `stats::get_all_vars()`.
- **Failure** `confusion_matrix_percent()`, line 609: with one class
  (`observed = predicted = c(1, 1, 1)`) it stops with "dim(X) must have a positive length", and
  so do `plot_confusion()` and `result_confusion_performance()`. Fix: `rowSums()`/`colSums()` or
  `drop = FALSE`.
- **Description** `result_confusion_performance()`, lines 183-184: the column names are reversed.
  Column_Observed.* is the precision of the predicted rows (NPV, PPV) and Row_Predicted.* is the
  recall of the observed columns (specificity, sensitivity). infert, cut .4376: Column_Observed
  .80/.64 = 138/173, 48/75. Same in the plot legend and in the test's
  `reference_cut_performance()` (lines 486-489). Fix: names like `precision_<level>` and
  `recall_<level>`, add sheet comments, update the test.
- **Description** `compute_proportion_accurate()`, line 516: the column name `cm_off_diagonal`
  and the caption "Accuracy with off diagonals" of `plot_confusion()` (line 681) say
  "off-diagonal", but the value is the share on or next to the diagonal (.737 =
  `mean(abs(o - p) <= 1)`; the off-diagonal share is .677). The help pages say what it is since
  2026-12-22. Fix: rename the column `cm_adjacent` and the caption "Adjacent accuracy" (needs your
  OK; pwf follows).
- **Description** `result_confusion_performance()`, about line 198: the plot caption
  "Observations:" is `nrow(df_cut_performance)`, the number of cut points (71 for n = 248, part of
  the known test skip at line 517). The y axis says "Proportion Correct" for lines that are
  accuracy, PPV, NPV, sensitivity and specificity. Fix: count complete pairs; label the lines by
  measure.
- **Description** `result_confusion_performance()`, lines 189-191: the cut maximizes the mean of
  the four class-wise precision and recall values (Mean_proportion), not the proportion correct
  that `@return` names, and that mean is not plotted (melted before it is added). Fix: say so in
  `@return` and `@details`, and plot Mean_proportion or name the criterion in the caption.
- **Description** `confusion_matrix_percent()`, line 563: `@title` and `@description` promise row
  and column percentages; the cells stay counts, with only a p column (precision) and p row
  (recall). The `@note` (lines 568-579) lists 11 binary measures the function doesn't return.
  Fix: title "Confusion matrix with sums, precision and recall"; move the `@note` to
  `plot_confusion_extended()` (your call).
- **Other** `plot_confusion()`, line 653: `cmatrixp` is computed and never used, and with one
  class it is what makes the plot stop (see `confusion_matrix_percent()`, line 609). Since
  2026-12-22 the help page no longer promises row and column percentages. Fix: delete the line
  (needs your OK), or show the percentages in the tiles.
- **Description** `plot_separability()`, line 123: "Observations" is `nrow(df)`, so it counts
  rows with an NA class or prediction, which the densities leave out. Fix:
  `sum(stats::complete.cases(observed, predicted))`, as `plot_roc()` does since 2026-12-21.
- **Description** `recode_scale_dummy()`, line 407: `@return` doesn't say that factors with
  `categories` or more levels and logical columns are dropped, and a constant numeric column
  becomes NaN (0/0 at line 451). Fix: document the dropped columns (or keep them) and set constant
  columns to 0 or warn.

### FUNCTIONS_EXCEL.R

- **Calculation** `excel_generic_format()`, lines 79, 90, 93: with duplicated column names,
  `which(names(df) == i)` styles every column of that name and "#0" wins: in
  `data.frame(a = c(1.25, 2.75), a = c(1, 2), check.names = FALSE)` 1.25 shows as 1 and 2.75 as 3,
  and the comment goes on B1 and C1. No caller with duplicated names is known. Fix: loop over
  column positions.
- **Calculation** `excel_critical_value()`, line 287: openxlsx ties a rule to its cell only if its
  first two characters have no capital letter, so "=TRUE" highlights every non-NA cell, while
  "=2" becomes C2=2. GLM_EFA.R:928 works around it with "<>FALSE". Fix: build the reference in
  rwf with `openxlsx::int2col()`, or document the limit in the roxygen.
- **Failure** `excel_critical_value()`, line 268: a matrix `df` is not turned into a data frame,
  so no data cell is formatted, header styles go on columns 2-13 of a 3x4 matrix and comments are
  dropped. `report_lda()` passes matrices (GLM_LDA.R:33 and 36). Fix:
  `df <- data.frame(df, check.names = FALSE)` at the top, as `excel_matrix()` does (line 177).
- **Failure** `excel_critical_value()`, lines 278 and 285: a `critical` name that matches no
  column stops with "undefined columns selected", while unmatched `comment` names are skipped
  (line 71). Fix: `critical <- critical[intersect(names(critical), names(df))]`.
- **Description** `excel_confusion_matrix()`, line 408: the default title "Rows: Expected Columns:
  Observed" calls the predicted rows "Expected", so a reader can swap precision and recall. The
  margins "sum" and "p" (p column precision, p row recall, corner accuracy) are not explained, and
  "p" reads as a p value. Used by `report_lda()`, `report_logistic()` and the xgboost report.
  Fix: "Rows: predicted class. Columns: observed class. p column: precision; p row: recall;
  bottom right: accuracy", or rename the margins in `confusion_matrix_percent()`.
- **Description** `excel_generic_format()`, lines 73 and 78: comment boxes have a fixed size.
  Header comments are 100 columns wide (`width = 100`), and the title comment is the default
  2x4-cell box even for a 330-character title, as in `report_efa()`. Checked in the VML anchors,
  not in Excel. Fix: size boxes from the text, such as `width = 5`,
  `height = max(3, ceiling(nchar(text) / 45))`.
- **Description** `excel_generic_format()`, line 9: `@param df` says integer columns get
  whole-number format; really any numeric column whose values are all whole gets "#0", and one
  with an NA among whole values gets no style. Fix: reword, and use `all(..., na.rm = TRUE)`,
  which also fixes the known NA skip (test-FUNCTIONS_EXCEL.R:101).

### EXPLORE_DESCRIPTIVES.R

- **Failure** `plot_response_frequencies()`, line 594: the loop runs over `names(df[, factor_index])`,
  which is `NULL` for one column. The help example with `factor_index = 1` on df_ocean N returns 0
  plots; `1:2` returns 2. The captions (lines 601, 607) read "Observations:19719". Fix: loop over
  `names(df)[factor_index]` with `df[[i]]`, and use `paste("Observations:", ...)`.
- **Failure** `response_frequency()`, line 290: `unique()` keeps `NA`, so a 1-10 item with one `NA`
  has 11 "options" > `max = 10` and returns `NULL` without a message. Fix:
  `uniqueitems <- sort(unique(stats::na.omit(as.vector(unlist(df)))))`.
- **Failure** `response_frequency()`, line 292: the guard tests the range of the data. A 99 missing
  code returns `NULL` even with `uniqueitems = 1:5` (a 6 there goes to `miss`), and a 0/20 item
  returns `NULL` too. The help says out-of-range values go to `miss`. Fix: when `uniqueitems` is
  given, test only `length(uniqueitems) > max`.
- **Failure** `response_frequency()`, line 287: `min(df, na.rm = TRUE)` fails on factor or text
  Likert items ("only defined on a data frame with all numeric-alike variables"). Fix: run the
  range test only for numeric columns; otherwise use the levels and `length(uniqueitems) > max`.
- **Description** `compute_descriptives()`, line 65: the Excel comment on `se` calls it the
  dispersion of observations from the mean. It is sd / sqrt(n) (1.065 for mtcars mpg), the standard
  error of the mean. Fix: "standard error of the mean, sd / sqrt(n): how precisely the sample mean
  estimates the population mean; it gets smaller as n grows".
- **Description** `compute_descriptives()` and `compute_aggregate()`, lines 29, 59, 125: `mad` is
  called the median absolute deviation, but `stats::mad()` is scaled by 1.4826 (mpg: 5.41 against a
  raw 3.65). Fix: "scaled median absolute deviation, 1.4826 * median(|x - median|); estimates the
  SD for normal data" in the comment and both help pages.
- **Description** `compute_descriptives()`, line 64: the kurtosis comment speaks of flat and sharp
  peaks; kurtosis measures the tails (Westfall, 2014; rwf's own `compute_kurtosis()` help). Fix:
  "excess kurtosis (0 for a normal distribution); positive values indicate heavier tails than
  normal, negative values lighter tails".
- **Description** `plot_mosaic()`, line 539: both axes say "Proportion", the fill label is the
  first variable though the colors are levels of the second, the legend has no title, and the
  default `title = ""` gives "\nA By B". Fix: label x and y with the variable names, set
  `fill = str_aes(y)`, show the legend title, drop the leading newline.
- **Description** `response_frequency()`, line 252: `@return` says "percent of respondents", but
  the columns are percent of valid responses (1,2,2,3,NA,5,9 gives 20/40/20/0/20, miss 28.6 of 7).
  `miss` counts `NA` too. Fix: "percent of valid responses"; `miss`: "missing or out-of-range
  values, as a share of all cases".
- **Description** `compute_frequencies()`, line 183: "one row per observed level", but unused
  factor levels appear with frequency 0. Fix: say "one row per level (unused factor levels too,
  with 0)", or use `droplevels()`.
- **Description** `compute_descriptives()`, lines 52, 66: the levels comment calls the categories
  "variables"; IQR is "the range around the median", but it is the width Q0.75 - Q0.25 (7.375 for
  mpg) and not centered on the median. Fix: "group (category) of the independent variable" and
  "interquartile range, Q0.75 - Q0.25: width of the interval that holds the middle 50%".
- **Other** `plot_mosaic()`, line 538: with one observed level, the label "Second Level is Not
  Available" is drawn at x = 0 though its bar is dropped (data a = x,x,x,NA, b = p,q,q,q). This
  also explains the "2 rows removed" warning; the plot does use complete cases. Fix:
  `geom_text(data = plotData[plotData$marginVar1 > 0, ], ...)`.

### EXPLORE_TIME_SERIES.R

- **Calculation** `plot_acf()`, lines 90, 96, 102: `na.action = stats::na.exclude` deletes internal
  NAs and joins the neighbors, so lags across a gap shift. ts(c(1,5,2,6,3,7,NA,4,8,5,9,6,10,7,11)):
  ACF lags 1-4 .036, .714, -.134, .446 against .058, .673, .000, .279 with `stats::na.pass`. Fix:
  use `stats::na.pass` in all three calls and say in the help that NAs are skipped pairwise.
- **Calculation** `ts_smoothing()`, line 226: for `type = "default"`, bandwidths below .5 round to
  width 0 and `stats::filter()` returns all zeros, so flat lines at 0 are drawn (50 of 200 widths
  in the examples' sweep). Fix: draw only when `round(i) >= 2`, and say in the help that start and
  stop are window widths for "default".
- **Failure** `compute_moving_average()`, line 286: on a tibble `df[rows, col]` is a tibble, so all
  cells come back `NA`; a matrix comes back unchanged. One `NA` makes every window around it `NA`
  (c(1,2,NA,4,5,6,7), w = 1: 1.5 NA NA NA 5 6 6.5), not documented. Fix: use `df[[column_index]]`
  or `as.data.frame(df)`, and document the NA rule.
- **Failure** `ts_smoothing()`, line 222: `z` starts at 1 and is incremented before use, so colors
  run from `line.colors[2]` to `line.colors[n + 1]`; the last curve (bandwidth = stop) gets `NA`
  and is not drawn. Fix: set `z <- 0`, or index colors with `seq_along(smoothing)`.
- **Description** `plot_ts()`, line 40: the caption counts NAs (ts(c(1,2,NA,4,5,NA,7)) gives
  "Observations 7", 5 observed), and the x axis says "Time index" but shows time; `ts_smoothing()`
  (line 218) uses the same label. Fix: `sum(!is.na(df$value))`, and label the axis "Time".

### FUNCTIONS_STATISTICAL.R

- **Calculation** `compute_confidence_interval()`, line 265: the 95% half-width uses
  `qnorm(0.975)` with an estimated SD. Coverage is 87.8% for n = 5, 91.8% for n = 10, 94.0% for
  n = 30; n = 5 gives 0.942 against `t.test()` 1.335. Fix: `qt(0.975, df = n - 1) * s / sqrt(n)`,
  change the help to "t distribution with n - 1 df", and update
  test-FUNCTIONS_STATISTICAL.R:227-233.
- **Calculation** `compute_standard()`, lines 91, 99-102: `round()` rounds half to even, so band
  boundaries are treated unevenly. Sten gives 2, 4, 6, 8 at z = -1.5, -0.5, 0.5, 1.5 but goes up at
  -1, 0, 1; stanine likewise. Fix: `pmin(pmax(floor(2 * z + 6), 1), 10)` and
  `pmin(pmax(floor(2 * z + 5.5), 1), 9)`; update test-FUNCTIONS_STATISTICAL.R:51-54.
- **Description** `compute_disattenuation()`, line 171: `@details` says reliability is
  var(T) / var(T + E); the code uses var(T) / (var(T) + var(E)), leaving out cov(T, E). Help
  example: .348 and .583 against .542 and .539; result .131 against .109. Fix: align the text or
  the code; say it needs simulated true scores, or accept r, rxx and ryy.
- **Description** `compute_standard()`, line 124: `type = "cumulative_density"` is `cumsum()`; the
  example calls it `cdf`, but on seq(-6, 6, .01) it is 50.2 at z = 0 and ends at 100. Fix: multiply
  by the step (.01) in the example and say so in the item text.
- **Description** `compute_skewness()`, `compute_kurtosis()`, lines 188, 216: the notes say the
  results match e1071 `type = 2`; they match type 3 and `psych::describe()` (mtcars hp: .7260 and
  -.1356; type 2 gives .7994 and .2752). Fix: write "type = 3 (their default)", in pwf too.

### ML_NLP.R

- **Calculation** `stat_word_char()`, line 157: spelling and word counts run after `clear_text()`
  lowercases and splits on punctuation. "I don't think it isn't fine." gives 1 error ("isn"),
  8 words, min_char 1; "Monday in England with John." gives 2 errors. `hunspell::hunspell()` on the
  original finds 0. Fix: spell-check the original text, keep contractions whole, and say "US
  English" in `@return`.
- **Calculation** `clear_stopwords()`, line 49: the regex tries "you" before "you're", so
  contractions leave fragments: "you're right" gives "re right", "we've gone" gives "ve gone".
  `tm::removeWords()` gives "right" and "gone". Fix: build the regex from
  `sort(stopwords, decreasing = TRUE)` and lowercase the text first.
- **Failure** `stat_word_char()`, line 160: empty or digit-only texts give mean_char `NaN`,
  max_char `-Inf`, min_char `Inf`, with warnings. Fix: return `NA` when a text has no words.
- **Description** `compute_text_similarity()`, line 119: `tversky` uses alpha = beta = .5, which is
  the Sorensen-Dice coefficient. intersect and setdiff count distinct words, lengtht1 and lengtht2
  count tokens, and the match is case sensitive. Fix: name the column `dice` or document all of
  this in `@return`.
- **Description** `tag_pos()`, line 78: a vector is joined and tagged as one sentence and returned
  as one string, so "Fruit" mid-vector is tagged NNP. Fix: tag each element with a sentence
  annotator, or document that the texts are combined.
- **Description** `compute_tversky_index()`, line 197: two empty sets give `NaN`, and with
  alpha = beta = 0 any overlapping sets give 1, against "range [0, 1], 1 for identical sets". Fix:
  return `NA` or 1 for empty sets, and say "1 for identical sets when alpha and beta are > 0".
- **Description** `clear_text()`, line 5: digits and punctuation are replaced by spaces, not
  removed: "Don't" gives "don t", "e-mail" gives "e mail". Fix: say "Replaces ... with spaces", or
  delete apostrophes without a space.
- **Other** `stat_word_char()`, line 159: `future_sapply()` warns "UNRELIABLE VALUE ...
  unexpectedly generated random numbers" on the first call; tests hide it with `quietly()`. Fix:
  add `future.seed = TRUE`, or use `vapply()`.

### ML_XGBOOST.R

- **Failure** `plot_trees_xgboost()`, line 63: the file is `paste0(getwd(), "/", file, ".html")`,
  so an absolute path, as in its own commented examples, fails in `saveWidget()`. Fix:
  `paste0(file, ".html")` as in `report_xgboost()`, and say "at <file>.html" in the help.
- **Failure** `report_xgboost()`, line 234: a model from `xgboost::xgboost()` (class "xgboost",
  "xgb.Booster") passes the check on line 164, then `predict()` fails on the DMatrix. Fix: reject
  that class in the check with a message pointing to `xgb.train()`.
- **Description** `report_xgboost()`, line 247: "R squared" is cor(observed, predicted)^2, so
  biased predictions keep it: Boston fold 1 .823 against 1 - SSE/SST .778; with predictions +10
  still .823 against -.88. The help says so since 2026-12-22, and gives "Mean error" as
  predicted - observed. Left (your call): compute 1 - SSE/SST, or rename the rows, such as
  "Mean error (predicted - observed)".
- **Description** `report_xgboost()`, line 392: the Confusion Matrix sheet uses a data-driven cut
  (.424 on infert fold 1, accuracy .64 against .60 at 0.5) that the workbook never states (the
  help says so since 2026-12-22), and its title says "Rows: Expected" though rows are predicted
  classes. Fix: title with "Rows: Predicted (cut-off ...)", or build it at 0.5.
- **Description** `plot_trees_xgboost()`, line 6: "keeping the 10 most important features" is
  wrong; `features_keep` keeps up to 10 features at each node position, ranked by Gain. Fix: say
  so.
- **Other** `report_xgboost()`, line 384: `plots$performance` and `plots$regression` are lists
  with tables as well as plots (the help says so since 2026-12-22), and `report_pdf()` prints
  those tables to the console when `file` is given. Fix: store `perf_obj$plot_performance` and
  keep the tables in `result`.
- **Other** `report_xgboost()`, lines 117-118: it imports `stringr::str_replace_all`,
  `stringr::fixed` and `xgboost::xgb.ggplot.importance` but uses none of them (GLM_SEM.R imports
  the two stringr functions too). Delete them? (your call)

### DATA.R

- **Description** `df_personality`, line 174: the help says items are rated 1-6. The data and the
  BFI-44 use 1-5 (counts 1-5: 2275, 2803, 4144, 5896, 3933), with a single 6 in pers03. Reverse
  keying with 7 - x gives wrong scores. Fix: write "1-5 Likert scale"; set the 6 in pers03 to NA
  when the data are rebuilt, or note it.
- **Description** `df_ocean`, line 304: the help gives source 6 = other, also in the details
  (line 370). The data have 1-5 and no 6: code 5 (3527 rows, 18%) is not documented. Fix: write
  5 = other source or no referrer in both places, after checking the codebook.
- **Description** `df_ocean`, line 295: "only participants 13 and older" and "missing coded as 0",
  but 83 ages are > 100 (max 999999999, birth years such as 1992 and 1994), and country has 369
  "(nu" and 8 NA, no 0. Fix: say so in the help, or set them to NA when the data are rebuilt.
- **Description** `df_co2`, line 265: the help, copied from `datasets::CO2`, calls Plant an ordered
  factor and Type and Treatment factors. All three are character, because ENVIRONMENT/DATA.R reads
  co2.csv with `read.csv()`. Fix: rebuild from `as.data.frame(datasets::CO2)`, or write "character".
- **Description** `df_responses`, line 528: "Number of friends" and "Interests or hobbies"
  (line 551) are 1-5 ratings, not counts. The help names only "" as missing, but the 140 numeric
  columns have 571 NA. Fix: describe them as 1-5 ratings and add "numeric columns use NA for
  missing answers".

### FUNCTIONS.R

- **Calculation** `remove_nc()`, line 207: `apply()` runs on `as.matrix(df)`, so next to a text
  column numbers are formatted to 7 digits. `n = c(1000000.1, 1000000.2, 1000000.3)` (SD 0.1) is
  dropped as zero variance; on its own it is kept. The text "Inf" also becomes NA. Fix: work
  column by column: `vapply(df, function(x) length(unique(stats::na.omit(x))) > 1, logical(1))`.
- **Failure** `padNA()`, `c_bind()`, line 278: with `first = FALSE`, `rbind()` takes column types
  from the all-NA padding, so a factor comes back as character and a Date as numbers (18262), with
  no warning. `first = TRUE` keeps them. The existing TODO item says it "fails": correct it. Fix:
  build the padding from df: `pad <- df[rep(NA_integer_, rowsneeded - nrow(df)), , drop = FALSE]`.
- **Failure** `change_data_type()`, line 87: `type = "numeric"` turns logical and Date columns into
  all NA, because `as.numeric("TRUE")` is NA. `report_correlation()` calls it on x
  (GLM_CORRELATION.R:146), so a logical variable comes out all NA. Fix: convert through text only
  for factors and character columns; use `as.numeric(x)` otherwise.
- **Failure** `rbind_all()`, line 129: a factor or Date column that only df2 has comes back as
  character or numbers (18262), since `df1[, df2_diff] <- NA` adds logical columns. Same cause as
  `padNA()`. Fix: add the missing columns with the class of df2's column, e.g.
  `df2[[col]][NA_integer_][seq_len(nrow(df1))]`, or use `plyr::rbind.fill()`.
- **Description** `round_dataframe()`, line 37: integer columns come back as double, though
  @return says "the same structure as df"; `type = "Round"` or any unknown type returns df unrounded
  without an error. Fix: `type <- match.arg(type, c("round", "ceiling", "floor", "tenth"))`, and
  keep integer columns or say in @return that they become double.
- **Description** `c_bind()`, line 309: @return says single-column inputs are named
  `<object_name>`, but a one-column data frame gets the prefix: `one <- data.frame(v = 1:2)` gives
  "one_v". Fix: write "`<object_name>` for vectors and `<object_name>_<colname>` for the columns of
  data frames and matrices".

### FUNCTIONS_CHECK_DATAFRAME.R

- **Calculation** `cdf()`, line 104: Date and POSIXct columns go through the `is.double()` branch,
  so MIN and MAX show as day counts: the help example gives 14610 and 18262, not 2010-01-01 and
  2020-01-01, also in the Excel sheet. `cdff()` is right. Fix: handle Date and POSIXt before
  `is.double()`, as `cdff()` does.
- **Calculation** `cdf()`, `cdff()`, lines 159-160 (cdff 334-335): `substr(MIN, 1, name_length)`
  cuts numbers as text. With `name_length = 8`, 1.234567e-10 shows as "1.234567" and 123456789 as
  "12345678". The Excel file is right. Fix: cut only text MIN and MAX; format numbers with
  `signif()` or `format(digits = )`; never `substr()` a number.
- **Description** `cdf()`, `cdff()`, line 22: "na: Count of NA values" also counts NaN (counted
  again in NAN); FIN counts factors, logicals and dates but not text; RANGE is the number of
  distinct values, NA and NaN included; "N Uniques" counts NA. An all-NA column gives MIN Inf in
  `cdf()`. Fix: describe each column as computed (or rename RANGE to N_DISTINCT); return NA for MIN
  and MAX of empty columns.
- **Description** `cdf()`, `cdff()`, line 154 (cdff 328): `excel_critical_value(numFmt = "#0.00")`
  puts "#0.00" on SD, MIN and MAX, so MIN 0.001 and MAX 0.004 show as 0.00 in Excel. Fix: use the
  "General" format for MIN and MAX.

### FUNCTIONS_GENERATE_DATA.R

- **Calculation** `generate_correlation_matrix()`, line 169: the fix the skipped test expects
  (off-diagonals from U(0.1, 1)) cannot work: such matrices pass `chol()` in 80% of draws at 3x3,
  12% at 5x5 and 0% at 8x8 and 10x10. The target is nrows x nrows, not documented. Line 174 is
  dead. Fix: `cov2cor(crossprod(matrix(stats::rnorm(k * k * 2), ncol = k)))`; add an argument for
  the number of variables; test positive-definiteness.
- **Failure** `simulate_correlation_from_sample()`, line 207: `nrows = 1` returns a 3 x 1 data
  frame with the variables as rows and a mangled column name, because `MASS::mvrnorm()` returns a
  vector. Fix: `data.frame(matrix(MASS::mvrnorm(...), nrow = nrows, dimnames = list(NULL,
  colnames(cordata_cov))))`.
- **Failure** `generate_missing()`, line 232: a matrix gets no NAs, because `names()` of a matrix is
  NULL and `for (i in names(df))` never runs. Fix: loop over `seq_len(ncol(df))`, or stop on a
  matrix.
- **Failure** `generate_factor()`, line 72: `type = "balanced"` with nrows = 10 and 3 levels returns
  9 rows without a warning. The balanced columns are identical and sorted (A A A B B B ...), not
  sampled. Fix: stop when `nrows %% length(vector) != 0`, or fill the rest; shuffle each column, or
  say they are sorted.
- **Description** `generate_data()`, line 33: "uniform" draws from the sequence min:max:
  `min = 0.5, max = 3` gives only 0.5, 1.5, 2.5, and `min = 0.1, max = 1` only 0.1, the cause of
  the known `generate_correlation_matrix()` skip. `type = "Normal"` returns all NA. Fix: say
  "random integers from min:max" or add `stats::runif()`; use `match.arg(type)`.

### FUNCTIONS_KEYS.R

- **Calculation** `questions_by_keys()`, line 20: `which(match(key, i) %in% key)` checks whether 1
  is in key, not `key == i`. `key = c(2, 3, 2, 3)` gives three `integer(0)` instead of dimension 2 =
  1, 3 and dimension 3 = 2, 4. A key with NA fails; the list has no names. Same in
  `questions_dimensions_dataframe()`. Fix: `which(key == i)`, `seq_len(max(key, na.rm = TRUE))`, and
  name the list.

### FUNCTIONS_MATRIX.R

- **Failure** `display_upper_lower_triangle()`, line 90: with data frames and `diagonal = "upper"`
  it stops with "'list' object cannot be coerced to type 'double'" (`diag()` on a data frame, also
  line 92). `diagonal = c(1, NA, 3)` fails with "the condition has length > 1" (line 87). Fix:
  `diag(as.matrix(m_upper))`; test keywords with `is.character(diagonal) && length(diagonal) == 1`.

### FUNCTIONS_PLOT.R

- **Failure** `plot_multiplot()`, line 78: the loop already draws every page; line 78 prints them
  all again. On screen and devices with a display list, 4 plots with cols = 2 give 2 pages instead
  of 1 (`pdf()` is not affected). Callers include GLM_CORRELATION.R:102. Fix: delete line 78.
- **Description** `report_pdf()`, line 180: @return says NULL, but with `print_plot = TRUE` the
  `purrr::walk()` at lines 218-222 returns the plot list invisibly. Fix: end with
  `return(invisible(NULL))`, or document the list.

### FUNCTIONS_RECODE.R

- **Failure** `dummy_arrange()`, line 78: pieces are not trimmed, so `c("A,B", "B", "A, B")` gives
  separate " B" and "B" columns. Raw output of `generate_multiple_response_vector()` (", "
  separators) splits every answer this way; the examples hide it with `gsub()`. Fix:
  `result[] <- lapply(result, trimws)` after splitting, or split on `"\\s*,\\s*"`.
- **Failure** `drop_levels()`, line 128: with `factor_index` on a character column, `levels()` is
  NULL, so the only level is "Other" and all values become NA, with no warning. Fix: convert with
  `factor()` first, or stop when the column is not a factor.
- **Description** `swap()`, line 35: the help says it reverse-scores Likert items "across the
  observed range", but it reverses the distinct values that occur. `swap(c(1, 2, 3, 4, 2))` gives
  4 3 2 1 3, not 6 - x = 5 4 3 2 4; `swap(c(1, 2, 5))` gives 5 2 1, not min + max - x = 5 4 1. Fix:
  add min and max arguments and return `min + max - vector`, or rewrite the help.
- **Description** `drop_levels()`, line 127: `table() <= minimum_frequency` collapses a level with
  exactly the minimum frequency: A and B with 10 cases each and `minimum_frequency = 10` both become
  "Other". The help says "less than or equal", but the name suggests a level at the minimum is kept.
  Fix: use `<`, or say it in @param.

### FUNCTIONS_STRINGS.R

- **Calculation** `str_wrap()`, line 372: `strwrap(width = w)` keeps lines shorter than w, while
  `stringr::str_wrap()`, which it replaces, allows w characters. "aaaa bbbb cccc" with width 14:
  rwf wraps it, stringr keeps one line. Fix: `strwrap(x, width = width + 1)`.
- **Description** `output_separator()`, line 250: `print(instruction)` shows `[1] "...\n..."`
  with quotes and literal `\n`, on the console and in the .log; long text is not wrapped. Strings
  such as GLM_EFA.R:701-702 contain `\n`. Fix: `cat(strwrap(instruction, width =
  getOption("width")), sep = "\n")` for instruction and string.

### FUNCTIONS_UNIX_TIME.R

- **Calculation** `decompose_datetime()`, line 61: MILLISECOND holds the digits after the decimal
  point as text: 15.05 s gives "05" (should be 50), 15.5 s gives "5" (500). @return doesn't name
  the column. Fix: `round((as.numeric(dt) %% 1) * 1000)`, or rename it FRACTION_SECOND; document it.
- **Failure** `decompose_datetime()`, line 62: with the default `format = ""`, character input
  such as "2020-03-01 08:15:00" or "2026-01-15" becomes today's date (2026-12-20) with no time
  columns and no warning. The known test skip covers only numeric input. Fix: pass format to
  `as.POSIXct()` only when `nzchar(format)`; add a test with an ISO date-time.
- **Description** `decompose_datetime()`, line 83: `cut(hour, c(-1, 5, 13, 16, 20, 23))` gives
  Morning 6-13, Noon 14-16, Afternoon 17-20, so 12:30 and 13:30 are "Morning" and 20:30
  "Afternoon". @param breaks doesn't say which hours get which label. Fix: choose the hours (e.g.
  breaks `c(-1, 5, 11, 13, 17, 23)`), document them, and update the tests.
- **Description** `decompose_datetime()`, line 81: JULIAN is `julian(dt)`, a difftime of days since
  1970-01-01 (20468.6 for 2026-01-15 14:30), not the Julian day (2461056.1) or the day of the year
  (15). Fix: use `format(dt, "%j")`, or rename it DAYS_SINCE_1970 and say so in the help.
- **Description** `decompose_datetime()`, line 26: @param tz says only "Timezone", but POSIXct
  input is converted to it: Athens 14:30 gives HOUR 12 and "Morning" with the default GMT. Fix:
  "time zone in which the parts are given; other date-times are converted to it (default GMT)".

### IRR/IRR_coeff2.r

- **Calculation** `kappa2.table()` and 8 others, line 37: the two-sided p value has no `abs()`:
  `2*(1-pt(coef/stderr, n-1))`. On `matrix(c(2,8,8,2),2)` kappa is -0.60 with p 1.9967 (Krippendorff
  -0.56, p 1.9945). Lines 37, 93, 145, 203, 260 here and IRR_coeff3.dist.r 46, 116, 189, 247; the
  .raw functions are right. Fix: `pt(abs(coef/stderr), ...)` in all nine (`n.tot-1` in
  `krippen.alpha.dist()`).
- **Calculation** `kappa2.table()` and the other .table functions, line 35: the SE divides by n,
  the matching .raw function by n - 1. On anxiety raters 1 and 2 (n = 20) the coefficients agree but
  SE differs by sqrt(20/19) = 1.026 (kappa2 0.119271 vs conger 0.122370). The .table SE equals
  `psych::cohen.kappa()`. Fix: use one denominator, or say so in the header comments.
- **Failure** `kappa2.table()`, `scott2.table()`, `gwet.ac1.table()`, `krippen2.table()`, line 21:
  a table given as a data frame (as from `read.csv()`) stops with "requires numeric/complex
  matrix/vector arguments". `bp2.table()` works. Fix: `ratings <- as.matrix(ratings)` first.
- **Description** `krippen2.table()`, line 240: "Percent agreement" prints the adjusted
  (1 - 1/2n)pa + 1/2n: 0.3175 for anxiety raters 1 and 2, whose observed agreement is 0.30. In all
  these files the "Percent" values are proportions. Fix: print pa0 as observed agreement and pa as
  adjusted; write "Proportion", and "weighted" when weights are used.

### IRR/IRR_coeff3.dist.r

- **Calculation** `gwet.ac1.dist()`, `fleiss.kappa.dist()`, `krippen.alpha.dist()`,
  `bp.coeff.dist()`, line 24: any text weights become `diag(q)`, so `weights = "quadratic"` silently
  gives the unweighted coefficient: AC1 0.031 instead of AC2 0.535 (the .raw function with
  "quadratic" and `quadratic.weights(1:6)` agree). Lines 24-26, 91-93, 158-160, 227-229. Fix: build
  the weights from the text, or stop when it is not "unweighted".
- **Failure** `krippen.alpha.dist()`, line 156: `f <- n/N` comes before `n <- nrow(agree.mat)`
  (line 168). In a clean session it stops with "object 'n' not found"; with a global n it uses that
  (n = 5, N = 100: SE 0.04621 vs 0.04241 from `krippen.alpha.raw()`). Fix: `f <- n.tot/N`.
- **Description** header comments, line 148: the reference names both the 3rd and 4th edition of
  Gwet (2014); raw.r:221-222 cites the 3rd as 2012 and raw.r:219 cites Gwet (2010). Comments say
  "gwet's ac1" in the Fleiss, Krippendorff and BP functions (raw.r 172, 281, 497, 505; dist.r 103,
  175, 231, 239). `kappa2.table()` takes weights but cites only Cohen (1960). Fix: cite the 4th
  edition (2014), name the right coefficient, add Cohen (1968).

### IRR/IRR_coeff3.raw.r

- **Calculation** `gwet.ac1.raw()`, `fleiss.kappa.raw()`, `krippen.alpha.raw()`,
  `conger.kappa.raw()`, `bp.coeff.raw()`, line 24: text or factor ratings get categories in the order
  they first appear, and weights use that order. 10 x 3 data coded low/mid/high with "high" in row 1,
  quadratic weights: AC2 0.265 vs 0.706 for the numeric codes (Fleiss 0.198 vs 0.679). Factor levels
  are ignored. Fix: use factor levels; add a categ argument; warn when text has no order.
- **Calculation** `bp.coeff.raw()`, `gwet.ac1.raw()` and the other .raw functions, line 31: q
  counts only observed categories. A 1-5 scale with only 1-3 used: BP 0.400 vs 0.500 with 5
  categories, AC1 0.403 vs 0.521. irrCAC does the same unless categ.labels is given. Fix: add a
  categ argument for the full scale; at least say in the header that q is the observed categories.
- **Failure** all five .raw functions, line 81: a custom weights matrix with `print = TRUE` (the
  default) stops with "the condition has length > 1" from `if (weights == "unweighted")` (lines 81,
  197, 307, 431, 525). The "Custom Weights" branch is never reached. Fix:
  `is.character(weights) && weights == "unweighted"`.
- **Failure** `gwet.ac1.raw()`, `fleiss.kappa.raw()`, line 64: an all-NA row divides by 0, so
  everything after pa is NaN (lines 64 and 169). Conger and BP keep the row in n (Conger p 0.6788 vs
  0.6794); Krippendorff's p changes slightly. Fix: drop rows with no rating at the start of each
  .raw function, empty strings included.

### IRR/IRR_weights.r

- **Calculation** `ratio.weights()`, line 87: with a 0 category the diagonal is 0/0, so
  `ratio.weights(0:3)[1, 1]` is NaN and every ratio-weighted coefficient is NaN. With the diagonal
  set to 1, `krippen.alpha.raw()` gives 0.548872, equal to `irr::kripp.alpha(method = "ratio")`.
  Fix: `diag(weights) <- 1` after the loop.

### OTHER/HRV.R

- **Calculation** `signal()`, line 185: band powers are about 41% too low. `hammingfactor` (1.586)
  is an amplitude correction (power needs 2.52), and the zero-padded length is the denominator. On
  one 480-sample window: rwf total 746.6, window variance 1265.0, correct normalization 1266.0. LF/HF
  is not affected. Fix: `2 * sum(band) / (sizesp * sum(hamming^2))`; drop `hammingfactor`.
- **Calculation** `time.domain()`, `time.domain.data.frame()`, lines 266 and 328: TINN =
  area/maxhist is half the base of a triangle with that area and height (2 * area/maxhist; Task Force
  1996): 82.37 vs 164.75 on 600 simulated intervals. RHRV may use area/maxhist too (not checked).
  Fix: `TINN = 2 * area / maxhist`, or fit the triangle by least squares.
- **Calculation** `RR()`, line 32: `rr[1] <- rr[2]` duplicates the first interval, so
  `time.domain()` adds a fake zero difference: RMSSD 64.631 vs 64.685 and SDNN 45.156 vs 45.179 on
  the true intervals. `HR()` pads the same way. Fix: in `time.domain()` use
  `rr <- 1000 * diff(mydata)`; keep the padding only for interpolation.
- **Failure** `signal()`, `hrv.interpolate()`, line 188: the file does not parse: spaces were
  stripped, so `for(iin1:nw)` gives "unexpected ':'" and line 146 `elsefun=splinefun(...)` assigns a
  variable. Messages read "Numberofbeats:", "Windowingsignal" (lines 143, 181, 251). Fix:
  `for (i in 1:nw) {`, `else fun <- splinefun(...)`, and put the spaces back in the messages.
- **Description** `signal()`, line 166: default bands are RHRV's (ULF 0-0.03, VLF 0.03-0.05, LF
  0.05-0.15 Hz), not the Task Force's (ULF <= 0.003, VLF 0.003-0.04, LF 0.04-0.15). A 0.045 Hz
  tone gives VLF 691.9 and LF 48.2. Fix: ULFmax = 0.003, VLFmin = 0.003, VLFmax = 0.04, LFmin =
  0.04, or say in the help that the bands are RHRV's.
- **Description** `time.domain()`, `time.domain.data.frame()`, line 282: SDANN and SDNNIDX use
  size = 100 s windows, not the standard 300 s, and `time.domain.data.frame()` uses 1 ms bins, not
  7.8125 ms: HRV_index 54.55 vs 10.54 from `time.domain()` on the same beats. Fix: size = 300 and
  interval = 7.8125, or name the window and bin width in the help.

### OTHER/ML_BOOST.R

- **Calculation** `report_boost()`, line 79: `validation_data` is never used:
  `predict(model, n.trees = n.trees)` has no newdata, so it returns training-set predictions. The
  default n.trees = 5000 can exceed `model$n.trees`, and `terms = terms` stores `stats::terms`. Fix:
  `predict(model, newdata = validation_data, n.trees = min(n.trees, model$n.trees), type =
  "response")`, or drop the argument. (gbm not installed; found by reading the code.)

### OTHER/ML_NN.R

- **Other** `report_nn()` examples, line 23: `recode_scale_dummy()` scales the whole data before
  `k_fold()`, so the test rows set the min and max, and the outcome medv is scaled too (mean 0.39),
  so errors are not in its units. Fix: split first, scale the test fold with the training min and
  max, and leave the outcome unscaled.

### OTHER/ML_RANDOM_FOREST.R

- **Failure** `report_random_forest()`, line 100: with the default `file = NULL`,
  `if (!file == "")` stops with "argument is of length zero". With a file it returns a character, not
  the result list. A confusion matrix is built for regression forests too (line 57). Fix:
  `if (!is.null(file))`, end with `return(result)`, and build the confusion matrix only for
  classification.
- **Description** `report_random_forest()`, line 63: for regression forests %IncMSE and
  IncNodePurity are labeled "Mean Decrease Accuracy" and "Mean Decrease Gini", and line 65 divides
  the second by 100 without saying so (lstat 13707.66 plotted as 137.08). The error plot puts MSE
  and pseudo R-squared on one axis (line 88). Fix: use `colnames(model$importance)`, drop the /100,
  and use facets.

### OTHER/ML_SVM.R

- **Description** `report_svm()`, line 30: observed is numeric 0/1 and predicted a factor, so the
  confusion matrix gets an all-zero class "2" (3 x 3). The 0/1 cells are right. Same in
  ML_RANDOM_FOREST.R lines 55-57. Fix: `observed <- factor(observed, levels = levels(predicted))`.

### OTHER/ML_TREE.R

- **Calculation** `report_tree_tree()`, line 85: each class-probability column is compared with the
  raw labels, not with `observed == class i`. For a 0/1 outcome the class-0 block is inverted:
  accuracy 0.53 vs 0.81 for class 1 (reference 0.80, rpart on df_titanic). Lines 40-52 run at top
  level when the file is sourced. Fix: `observed_i <- as.numeric(observed == colnames(predicted)[i])`
  in the loop; comment out lines 40-52. (tree not installed; checked by reading the code.)

### OTHER/ML_TREE_RPART.R

- **Failure** `report_rtree()`, line 77: `rpart(medv ~ ., Boston)` without `x = TRUE` fails at
  line 77 ("differing number of rows: 506, 0"), even with `fast = TRUE`. With `x = TRUE`,
  `fast = FALSE` fails at line 91: result has no data and no `confusion_matrix$df.train`. Fix: build
  data without `model$x`, add `data = data` to result, and compute or drop the "Predict" sheet.
- **Description** `report_rtree()`, line 87: the CP and Frame sheets use numFmt "#0", so CP 0.4527,
  rel error 0.5473 and xerror 0.6354 show as 0, 1, 1 in Excel (line 88 for Frame). Fix: "#0.0000"
  for CP and "#0.00" or per column for Frame.

## Warnings

The tests run the report functions inside `quietly()`, which hides their warnings and
messages, so `test()` shows none of these. To see them, run the tests on a scratch copy whose
`helper-quietly.R` lets warnings and messages through. Found that way on 2026-12-20:

- `geom_line(size = 1)` in [FUNCTIONS_TRAIN_TEST.R](working_functions/FUNCTIONS_TRAIN_TEST.R),
  line 195: ggplot2 wants `linewidth`.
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
