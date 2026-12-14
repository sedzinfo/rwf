# TODO

## Package

- **`rwf/rwf/R` is behind `working_functions`**: the restyle of 2026-12-12 (7c8a839) is only
  in `working_functions`. Run `generate_package.R`, then rebuild the site.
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

## Warnings

- `geom_line(size = 1)` in [FUNCTIONS_TRAIN_TEST.R](working_functions/FUNCTIONS_TRAIN_TEST.R),
  line 247: ggplot2 wants `linewidth`.
- `future::availableCores()` in
  [FUNCTIONS_CHECK_DATAFRAME.R](working_functions/FUNCTIONS_CHECK_DATAFRAME.R), lines 86 and
  217, is deprecated: use `parallelly::availableCores()`.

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
