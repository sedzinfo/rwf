# TODO

What is left to do in rwf. Line numbers are those of 2026-12-24 (commit 458ed600), except in
`working_functions`, where they are those of 2026-12-26, after the long lines of the examples were
broken, and in the working_examples files fixed on 2026-12-24, where they are those of the fixed
files.

- **Worst first** ranks the worst items. **Package** covers the whole package. **Code** has one
  part per file of `working_functions`, with the folders IRR/, OTHER/ and ENVIRONMENT/ last. Then
  come **Articles**, **working_examples** and **How to check**.
- In each file the items come in this order: Calculation (a wrong number), Failure (an error, or
  a wrong result for some input), Output (what the tables, sheets, logs and plots show), Docs
  (help pages), Warning, Code (dead code, imports, tests), Not checked.
- Each item ends with a fix. "(your call)" marks a fix that changes the output, renames or
  deletes something.
- Every fix in rwf also goes into pwf.
- When an item of **Worst first** is fixed, it comes out of both places. A new Calculation or
  Failure item gets its place in the list, or in the counts above it.

## Worst first

The open Calculation and Failure items, ranked on 2026-12-24 by the harm they do. Of 301 items,
3 have severity 5, 44 severity 4, 116 severity 3, 132 severity 2 and 6 severity 1. Output, Docs,
Warning, Code and Not checked items are not ranked. Each line gives severity/reach, the size of
the fix, and "checked" when the item was reproduced in R; the others were scored from their text.

- Severity: 5 wrong numbers from an exported function on ordinary input; 4 wrong numbers on less
  common input or from a secondary function, or an error on ordinary input; 3 an error on less
  common input, wrong numbers only in edge cases, or in an article or a working example; 2 an
  error on rare input, or output that misleads; 1 cosmetic.
- Reach: 3 a core function, or one that report_* functions or the articles call; 2 another
  exported function; 1 a helper, an article or a working example.

Severity 5 and 4, worst first (severity 3 to 1 are only in the parts of their files):

1. `report_efa()`, GLM_EFA.R (5/3, small, checked): the score adequacy is wrong for oblique
   rotations, psych's default oblimin included (.80 .84 .78 instead of .89 .87 .88).
2. `report_logistic()`, GLM_LOGISTIC_REGRESSION.R (5/3, small, checked): with a factor outcome
   every classification table is wrong (a 3 x 3 confusion matrix, accuracy .66 instead of .75).
3. `report_factorial_anova()`, GLM_ANOVA.R (5/3, medium, checked): in within and mixed designs,
   partial eta squared, Cohen's f and power use the last stratum's error (B1 .70 instead of
   .81), and the Residuals rows get them too.
4. `report_normality_tests()`, EXPLORE_ASSUMPTIONS.R (4/3, small, checked): stops on a factor or
   Date column (iris), and reports a text column as a sample-size problem.
5. `cdf()`, FUNCTIONS_CHECK_DATAFRAME.R (4/3, small, checked): Date and POSIXct MIN and MAX show
   as day or second counts, and a date in the first column turns the other columns' MIN and MAX
   into dates.
6. `cdf()`, FUNCTIONS_CHECK_DATAFRAME.R (4/3, small, checked): ISO dates stored as text sort
   wrongly, so MIN and MAX are wrong.
7. `cdf()`, FUNCTIONS_CHECK_DATAFRAME.R (4/3, small, checked): stops on an all-NA column that is
   not double, such as the empty column `read.csv()` makes. Items 5 to 7 share one fix.
8. `dummy_arrange()`, FUNCTIONS_RECODE.R (4/3, small, checked): answers written "A, B" give
   separate " B" and "B" columns and split the counts.
9. `drop_levels()`, FUNCTIONS_RECODE.R (4/3, small, checked): on a tibble every value of each
   factor column becomes NA.
10. `compute_confidence_interval()`, FUNCTIONS_STATISTICAL.R (4/3, small, checked): z instead of
    t, so the 95% interval covers 88% at n = 5.
11. `k_fold()`, `k_sample()`, FUNCTIONS_TRAIN_TEST.R (4/3, small, checked): a formula with a dot
    (`mpg ~ .`) stops them.
12. `compute_one_way_test()`, GLM_ANOVA.R (4/3, small, your call, checked): Welch's power is too
    high (.9997 instead of .855).
13. `compute_one_way_test()`, `compute_kruskal_wallis_test()`, `compute_friedman_test()`,
    `report_oneway()`, GLM_ANOVA.R (4/3, small): a tibble stops them.
14. `plot_oneway()`, `plot_oneway_diagnostics()`, GLM_ANOVA_PLOT.R (4/3, small): on a tibble the
    first draws nothing and the second stops.
15. `report_correlation()`, GLM_CORRELATION.R (4/3, small): with `y`, p_lower_adjusted shows the
    unadjusted p values of other pairs.
16. `report_efa()`, GLM_EFA.R (4/3, small): for `principal()` models the score adequacy shows r2
    below 1, though component scores are exact. The fix of item 1 fixes it.
17. `compute_factor_reliability()`, GLM_EFA.R (4/3, small): on a `principal()` model omega comes
    out near 1 (.9995 against alpha .730).
18. `report_irt()`, GLM_IRT.R (4/3, small): with more than one factor, Q3 pairs rotated scores
    with unrotated slopes (0.61 instead of -0.09).
19. `plot_irt_onefactor()`, GLM_IRT.R (4/3, small): with 10 or more items, Item_1's curve adds
    Item_10's.
20. `report_regression()`, GLM_LINEAR_REGRESSION.R (4/3, small): a weighted model stops or gets a
    garbage coefficient table, and an aliased coefficient stops it.
21. `compute_wilcoxon_effect_size()`, `report_wtests()`, GLM_MEANS.R (4/3, small): Z comes from
    the exact p below n = 50, so r is off and can pass 1.
22. `report_ttests()`, GLM_MEANS.R (4/3, small, checked): r is wrong when group sizes and SDs
    differ (.108 instead of .091).
23. `report_ttests()`, `report_wtests()`, GLM_MEANS.R (4/3, small): a tibble stops them.
24. `compute_mean_sd_alpha()`, GLM_RELIABILITY.R (4/3, small): with `divisor`, missing answers
    count as 0.
25. `compute_raw_alpha()`, GLM_RELIABILITY.R (4/3, small): a matrix gives a wrong alpha (.136
    instead of .180).
26. `report_alpha()`, GLM_RELIABILITY.R (4/3, small): stops on an item with more than 10
    different answers.
27. `report_alpha()`, GLM_RELIABILITY.R (4/3, small): a `reverse` list whose names don't match the
    scales reverses nothing (alpha .457 instead of .715).
28. `clear_stopwords()`, ML_NLP.R (4/3, small): capitalized stopwords stay, and contractions leave
    fragments.
29. `compute_proportion_accurate()`, FUNCTIONS_TRAIN_TEST.R (4/3, medium): the weighted kappas
    order the classes as text, so codes such as 1-10 give wrong kappas.
30. `result_confusion_performance()`, FUNCTIONS_TRAIN_TEST.R (4/3, medium): an outcome not coded
    0/1 gives wrong tables.
31. `recode_scale_dummy()`, FUNCTIONS_TRAIN_TEST.R (4/3, medium): several ordinary layouts stop it
    or code it wrongly.
32. `compute_one_way_test()`, `compute_kruskal_wallis_test()`, `compute_friedman_test()`,
    GLM_ANOVA.R (4/3, medium): a transformation in the formula is dropped (`log(mpg) ~
    factor(cyl)` tests raw mpg).
33. `report_factorial_anova()`, GLM_ANOVA.R (4/3, medium, your call): with `within_covariates`
    the covariates take the IV's effect (its SS drops from 500.7 to 296.7).
34. `report_correlation()`, GLM_CORRELATION.R (4/3, medium): Kendall's p values, CI and se use
    Pearson's formulas (p .079 instead of .012).
35. `report_regression()`, GLM_LINEAR_REGRESSION.R (4/3, medium): the VIF table is empty for any
    model with a factor or an interaction.
36. `report_logistic()`, GLM_LOGISTIC_REGRESSION.R (4/3, medium): frequency weights give a wrong
    pseudo R2 (.898 instead of .137) and wrong tables.
37. `report_logistic()`, GLM_LOGISTIC_REGRESSION.R (4/3, medium): with `validation_data` the
    cut-off is chosen on the validation data, so its accuracy is optimistic (.742 against .685).
38. `plot_mtmm()`, GLM_RELIABILITY.R (4/3, medium): the methods' scores are paired by row, not by
    subject.
39. `stat_word_char()`, ML_NLP.R (4/3, medium): contractions add words and false spelling errors,
    and proper nouns count as misspelled.
40. `decompose_datetime()`, FUNCTIONS_UNIX_TIME.R (4/2, small, checked): a date-time string
    becomes today's date, and numbers are counted from today.
41. `compute_residual_stats()`, GLM_EFA.R (4/2, small): with two matrices RMSR is .1357 instead of
    .0490.
42. `rank_to_binary()`, GLM_IRT_T.R (4/2, small): a missing rank counts as a lost comparison, text
    is compared as strings, and factors give 0.
43. `output_compare_model_logistic()`, GLM_LOGISTIC_REGRESSION.R (4/2, small): models fitted on
    different cases give a meaningless chi-square test.
44. `compute_efa_cfa()`, GLM_VALIDITY.R (4/2, small): a reverse-keyed first item flips the sign of
    that dimension's CFA correlations.
45. `report_xgboost()`, ML_XGBOOST.R (4/2, small): multi-class objectives get a wrong accuracy or
    no metrics.
46. `compute_scores()`, GLM_IRT_T.R (4/2, medium): a row with a missing response is dropped, so
    the later scores go to the wrong respondents.
47. `compute_unidimensional_ability()`, GLM_IRT_U.R (4/2, medium): for the 3PL, Newton-Raphson
    can stop at the theta limit, which looks like a valid estimate.

## Package

- **`vignettes/` at the root of the repository**: the old home of the articles, emptied on
  2026-11-02 (commit 5b453a88, "delete vignettes") when they moved to `rwf/vignettes/articles`.
  What is left is ignored by git (lines 7-13 of `.gitignore`), and nothing uses it:
  `rsconnect/` (RStudio's records of the articles published on RPubs, needed only to update
  those pages), `MNIST_cache/` (the knitr cache of EXAMPLE_MNIST, whose source is now in
  `~/GitHub/vignettes/quarto/example`) and `EXAMPLE_REGULARIZED_REGRESSION.html` (built in July
  2026 from a source now in the same folder). Fix: delete the folder and lines 7-13 of
  `.gitignore` (your call).
- **vignettes repository**: its four copies of `code_rwf.R` (cat_irt_eap, example, illustration,
  validation; identical) still define `proportion_accurate()`, renamed
  `compute_proportion_accurate()`, and `getfwp()`, which rwf no longer has. No page calls either.
  Fix: update the copies when you ask (ENVIRONMENT/ENVIRONMENT.R lines 14-16 once wrote them).
- **gtools**: only `cdf()` uses it now, for MIN and MAX of columns that are not double (see
  FUNCTIONS_CHECK_DATAFRAME.R, lines 108-109, for the dates it sorts wrong). With
  `sort_labels()` there, gtools leaves Imports. Two tests use gtools: line 118 of
  test-FUNCTIONS_CHECK_DATAFRAME.R checks `gtools::mixedsort()` itself, and line 254 of
  test-GLM_IRT_T.R uses `gtools::permutations(3, 3)`. Fix: drop the first test; move gtools to
  Suggests for the second, or list the 6 orderings by hand.
- **Install scripts at the root**: `bash_dependensies.sh` looks replaced by
  `bash_install_dependencies.sh`, which does more. `bash_install_dependencies.sh` names itself
  `install_dependencies.sh` in its usage line (line 6). The README mentions only
  `dependencies.R`. Fix: delete `bash_dependensies.sh` (your call), correct the usage line and
  name the bash script in the README.
- **Names without a verb**: these 32 exports start with a noun, but AGENTS.md wants a verb first,
  such as `compute_`. Fix: rename them (your call, one by one), and pwf follows.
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
- **Site**: the site was rebuilt, but the knitr caches of 14 articles (163 files, NLP among them)
  were kept, so those pages may show what older code printed: for example EXPLORE_ASSUMPTIONS.md
  line 236 still shows `## NULL` after `report_normality_tests()`, which today returns
  invisibly. `docs/reference/proportion_accurate.html` and `.md` have no function behind them
  (renamed `compute_proportion_accurate()`). Fix: rebuild with
  `~/GitHub/shell_scripts/r/r_pkgdown_all.sh rwf`, which deletes stale caches first; delete
  the two proportion_accurate pages (your call).
- **Help pages**: the long example lines of 77 help pages were broken in `working_functions` on
  2026-12-26, but `rwf/R` and `rwf/man` still have them. Fix: run `generate_package.R`.
- **`file.remove()` before saving**: 17 functions remove an existing workbook before
  `openxlsx::saveWorkbook(overwrite = TRUE)`, which replaces it anyway, so the tests can't tell
  whether the line is there (for example GLM_LDA.R line 36, ML_XGBOOST.R line 400).
  `report_efa()` needs its own (GLM_EFA.R line 961): its `saveWorkbook()` at line 1010 has no
  `overwrite = TRUE`, and without the removal it stops with "File already exists!". Fix: delete
  the 17 lines and add `overwrite = TRUE` in `report_efa()` (your call).
- **CI** (`.github/workflows/r.yml`): Ubuntu only, and no `workflow_dispatch`. Windows is checked
  only by R-universe, after a push, and its Windows checks once caught two tests that failed on
  every Windows machine. Fix: add `windows-latest` to the matrix and `workflow_dispatch` to `on:`.
- **DESCRIPTION**: the `Title` is not in title case, and there is no `NEWS.md`. Fix: the
  `tools::toTitleCase()` form, "Statistical Reporting and Visualization for Common Methods"; add
  a NEWS.md.
- **Skipped tests of bugs**: 49 tests in `rwf/tests/testthat` are switched off with
  `skip("rwf bug: ...")`, and the reason says what the bug is (grep `rwf bug` to list them). Two
  of them pass now: test-FUNCTIONS_MATRIX.R:88 and test-FUNCTIONS_ENVIRONMENT.R:373 (see those
  files). Fix: once a bug is fixed, delete its `skip()` line, and the test then checks the fix.
- **Docs** DESCRIPTION says `R (>= 3.5)` and both READMEs "R 3.5 or newer", but
  `trimws(whitespace = )` (FUNCTIONS.R lines 90 and 93) needs R 3.6, and today's Imports need
  more: MASS 7.3-66 R 4.4.0, xgboost R 4.3.0, ggplot2, ggpubr, mirt and others R 4.1. Fix: raise
  both to the R that today's Imports need (4.4 with this MASS).
- **Docs** the examples of 15 help pages use Suggests packages without
  `if (requireNamespace(...))`, so they stop where those are not installed: effectsize
  (`compute_aov_es`, `compute_cohens_d`, `compute_friedman_test`, `compute_one_way_test`,
  `report_ttests`), rstatix (`compute_friedman_test`, `compute_kruskal_wallis_test`,
  `compute_posthoc`, `compute_wilcoxon_effect_size`), rcompanion, lsr, e1071
  (`compute_skewness`, `compute_kurtosis`), forecast (`plot_ts`), lme4 (`report_hlr`) and
  thurstonianIRT (`extract_tirt_params`, `score_tirt`, `score_tirt_pattern`). The code itself
  calls no Suggests package. Fix: wrap those lines in
  `if (requireNamespace("pkg", quietly = TRUE))`.
- **Docs** PDF manual: 29 lines outside the examples run past the right margin, because LaTeX
  breaks code only at a space and a formula only where it is told to. The worst are the usage of
  `excel_confusion_matrix()` (135 points; the default of `title` is one long string, which
  `R CMD check --as-cran` notes too), @return of `plot_cfa()` (126), the formulas of the fit
  indices in @details of `report_efa()` (82), `@param reverse` of `report_alpha()` and
  @description of `str_split_fixed()` (72 each). Fix: reword them, and put such a formula on two
  lines.
- **Docs** READMEs: the first line is `# rwf`, where AGENTS.md wants `# rwf: what it is`. Fix:
  `# rwf: statistical reporting and visualization for common methods`; change both READMEs.
- **Docs** DESCRIPTION: AGENTS.md gives the role `ctb` to the people thanked in the
  Acknowledgments, but `Authors@R` has only the owner, while the READMEs now thank the holders of
  the 13 data sets. Fix: add as `ctb` those whose data stay in rwf once the licenses item of
  DATA.R is settled; Andy Field (discovr, GPL-3) can go in now (your call).
- **Docs** READMEs, Acknowledgments: "Some working examples outside the package adapt the code of
  others" lists ILLUSIONS.R, COLOR PALETTES.R and ROCINFO.R, but not the examples whose files now
  credit others: ridge_regression.R (Michal Oleszak's tutorial and his momisc package), MSEM.R
  (Francis L. Huang's multilevel CFA note, mcfa2.R and data), NLP_PARSE.R (Rorschach's Stack
  Overflow answer, CC BY-SA 3.0) and MPLUS.R (Thuy Nguyen's mplus.R, Muthen & Muthen), nor
  shap.R and HRV_Beats.R, whose credits are still to be added (see their items under
  **working_examples**). Fix: add them to README.md and rwf/README.md, MPLUS.R only if it stays
  (see its license item).
- **Not checked**: the steps that install packages or run on GitHub: the apt and R installs of
  the three bash scripts, `install.packages()` in `dependencies.R`, `devinstall.R` and the two
  workflows.

## Code

### [DATA.R](working_functions/DATA.R)

- **Docs** licenses: rwf is GPL-3, but most data sets come without a license that allows that,
  and pwf ships the same data. Not compatible: `df_admission` (UCLA allows redistribution only
  "for nonprofit purposes"), `df_blood_pressure` (StataCorp's bpwide.dta; its site allows use and
  copies "for informational purposes only") and the BFI item text in the help of
  `df_personality` (copyright Oliver P. John, "for non-commercial uses only"). No license
  stated: `df_crop_yield` and `df_responses_state` (made by Corey Bryant, whose README says only
  that anyone may download and use them), `df_insurance` (Brett Lantz; Packt's copies of the
  same records, rounded and with the column `expenses`, are MIT), `df_ocean` and `df_sexual_comp`
  (openpsychometrics.org; Kaggle's ODbL is the uploader's label), `df_personality` (Ken Butler's
  teaching file, from an unknown study) and `df_titanic` (Vanderbilt gives "permission ... to
  anyone wishing to use the data sets" with a credit line; the terms of Encyclopedia Titanica,
  its source, were not checked). Clear: `df_automotive_data` (CC BY 4.0), `df_co2` (part of
  R), `df_difficile` (GPL-3 through discovr) and `df_responses` (CC0). Fix: ask the holders for
  permission or an open license (UCLA OARC, StataCorp, Corey Bryant, Brett Lantz or Packt, the
  Open-Source Psychometrics Project, Ken Butler, the Berkeley Personality Lab), replace those
  data with data rwf simulates, or drop the BFI item text and keep the keys (your call).
- **Docs** `df_ocean`, details: the paragraphs on the Big Five are Wikipedia's (CC BY-SA). They
  came through the Kaggle page in 2020, when Wikipedia used CC BY-SA 3.0; the help credits them,
  but only CC BY-SA 4.0 is one-way compatible with GPL-3. Fix: rewrite them in your own words
  (your call).
- **Not checked**: Lantz's book on how the insurance data were made (Packt's site refused the
  request; the help calls them simulated, as the help pages of the R packages liver and
  hecstatmod do); which answer labels the `df_personality` survey showed (the BFI's "disagree
  strongly" to "agree strongly", or IPIP's "very inaccurate" to "very accurate", as Butler
  writes); whether a 0 in `df_sexual_comp` means an unanswered item (its codebook names only
  1-4).

### [EXPLORE_ASSUMPTIONS.R](working_functions/EXPLORE_ASSUMPTIONS.R)

- **Calculation** `outlier_summary()`, line 549: z uses the sample's own mean and SD, so |z| <=
  (n-1)/sqrt(n). 3.29 can't be reached for n <= 12, 2.58 for n <= 8, 1.96 for n <= 5.
  `c(rep(0, 9), 100)` gives 0% beyond 3.29 (z = 2.85). Fix: say so in @details (Shiffler,
  1988), or return NA for the unreachable columns.
- **Failure** `plot_normality_diagnostics()`, line 85, with `file`: the plots are kept with
  `recordPlot()`, which records nothing when the display list of the device is off, as with
  `pdf()` and the default device of Rscript. `report_pdf()`
  ([FUNCTIONS_PLOT.R](working_functions/FUNCTIONS_PLOT.R), line 230) then writes 1 blank page
  in place of 3 for mtcars[, 1:3]; `dev.control("enable")` before the call gives the 3 pages.
  Test: test-EXPLORE_ASSUMPTIONS.R:68, skipped until the fix (run by hand, it finds 1 blank
  page); :56 passes on that blank page, as it checks only the page size. Fix: call
  `dev.control("enable")` before drawing.
- **Failure** `plot_normality_diagnostics()`, lines 85 and 93: each panel is drawn as it is made
  and then replayed by `report_pdf()` (its `print_plot` is `TRUE`), so 3 columns draw 6 pages.
  The replay also restores the recorded `par(mfrow = c(2, 2), adj = .01)`, even where the display
  list is off, so line 92 is undone: after a call made under `par(mfrow = c(1, 3))` the device
  stays 2 x 2. Fix: pass `print_plot = FALSE` and restore the caller's `par()` with `on.exit()`.
- **Failure** `report_normality_tests()`, lines 436 and 477: a factor column stops it with
  "Calling var(x) on a factor x is defunct". A character column is not dropped either: it warns
  "NAs introduced by coercion" and is reported as "OUT OF BOUNDS SAMPLE SIZE". A Date column
  stops it too ("is.numeric(x) is not TRUE"), and so do numbers stored as text. Fix:
  `df <- df[, sapply(df, is.numeric), drop = FALSE]`, as `plot_boxplot()` does.
- **Failure** `report_normality_tests()`, line 518: when every column is skipped
  (`data.frame(a = 1:5)`) and `file` is given, it fails with "undefined columns selected" in
  `excel_critical_value()`. A constant column is reported as a sample-size problem (line 493),
  and so in `plot_normality_diagnostics()` (line 87). Fix: write the xlsx only when rows exist;
  give zero variance its own message.
- **Failure** `plot_outlier()`, lines 164-188: an unknown `method` ("iqr") stops with "object
  'df_outlier' not found". Fix: `method <- match.arg(method, c("mean", "median", "boxplot"))`.
- **Failure** `plot_normality_diagnostics()`, lines 45-93, with `file`: the PDF pages are replays
  of the plots drawn first on the current device, so a device under about 3.1 in tall or 2.1 in
  wide (a short RStudio Plots pane) stops the first `hist()` with "figure margins too large" and
  no PDF is written, though the PDF itself would be `w` x `h`. The two fixes above keep the
  replay, so they don't remove this. Fix (your call): with `file`, open
  `cairo_pdf(width = w, height = h)` before the loop and draw each page there, which also ends
  the blank and repeated pages above; or say in @details how large the current device must be.
- **Failure** `plot_normality_diagnostics()`, `plot_outlier()`, `plot_qq()`, `plot_boxplot()`
  (lines 50 and 56, 145 and 152, 316 and 321, 381 and 387): a vector given as an expression that
  `deparse()` splits in two, such as `df$reaction_time_ms[df$condition == "incongruent" &
  df$age > 18]`, stops with "'names' attribute [2] must be the same length as the vector [1]".
  The items below that copy this pattern into `plot_histogram()` and `report_normality_tests()`
  would copy the bug. Fix: `data_name <- paste(deparse(substitute(df)), collapse = " ")`
  (`deparse1()` needs R 4.0, and DESCRIPTION says R >= 3.5).
- **Output** `plot_histogram()`, line 285, always prints its plots, and so do `plot_outlier()`
  (line 212) and `plot_qq()` (line 354). `report_efa()` lets `plot_histogram()` draw on a null
  device ([GLM_EFA.R](working_functions/GLM_EFA.R), lines 893-897). Fix (your call): a
  `print_plot` argument, as in `plot_loadings()`.
- **Output** `plot_histogram()`, lines 260-263: with `pb = TRUE`, the maximum of the progress bar
  counts the id column that the function adds, but the loop stops before it, so with 3 variables
  the bar ends at 75%. Test: test-EXPLORE_ASSUMPTIONS.R:233, skipped until the fix (its body
  still ends at 75%). Fix: `max = length(df) - 1`.
- **Output** `plot_boxplot()`, line 393: the caption "Observations=" is `nrow(df)`, NAs
  included. rnorm(40) plus 10 NAs gives 50. Fix (your call): show the non-missing count of each
  variable.
- **Output** `report_normality_tests()`, line 518: the xlsx shows p with 2 decimals. mtcars hp:
  Shapiro-Wilk .0488 shows "0.05" in red, Shapiro-Francia .0548 "0.05" uncolored. Fix (your
  call): format p as `"0.000"`.
- **Output** `report_normality_tests()`, line 436: a vector input is labeled "df" in all 7 rows.
  Fix (your call): use the `data_name` / `is_vector` pattern of the plot functions.
- **Output** `plot_histogram()`, lines 256-258: with one numeric column the name is set to "",
  so the x label and the list name are empty (`mtcars[, "mpg", drop = FALSE]`, vectors). Fix
  (your call): remove `names(df)[1] <- ""` and use the `plot_qq()` pattern for vectors.
- **Output** `report_normality_tests()`, `plot_normality_diagnostics()`, `plot_outlier()`,
  `plot_qq()`, `plot_boxplot()` (lines 436, 53, 148, 319, 384): `data.frame(df)` renames
  columns, so "my var" shows as "my.var", "b-c" as "b.c" and a duplicated "a" as "a.1";
  `plot_histogram()` keeps "my var" (`check.names = FALSE`). Fix (your call): add
  `check.names = FALSE` to the five calls.
- **Output** `plot_outlier()`, lines 150 and 189: the row names go on the "Observation ID" axis
  as text, so they are sorted as strings: `plot_outlier(c(1:11, 30))` shows 1, 10, 11, 12, 2,
  3, ... Fix (your call): `id <- factor(row.names(df), levels = row.names(df))`.
- **Output** `report_normality_tests()`, line 521: it always returns invisible NULL, never the
  results. Fix (your call): return `invisible(list(result = result_df))`, update @return (line
  421), and in pwf's make_reference.R take `result` from it in place of the body trick.
- **Output** `plot_normality_diagnostics()`, lines 45 and 74-84: the title and the summary lines
  (Variable=, Observations=, ...) are drawn in the outer margin with `line = -1`, but
  `par("oma")` is 0, so "Variable=" sits on the bottom edge of the Boxplot panel, where its
  lowest tick label can cover it (faithful's eruptions "1.5", quakes' long "165"). In a 7 x 5 in
  pane a long variable name runs under the Q-Q panel, and the title, 4 px from the top in the
  size of the panel titles, reads as part of "Histogram". Fix:
  `par(mfrow = c(2, 2), adj = .01, oma = c(5, 0, 1.5, 0), mar = c(3.5, 4, 2.5, 1),
  mgp = c(2.2, 0.8, 0))`, then `title(main = title, outer = TRUE, line = 0.5)` and the summary
  with `mtext(..., side = 1, line = 0:4, outer = TRUE, adj = 0.01)`.
- **Output** `plot_normality_diagnostics()`, lines 79-81, and the captions of `plot_outlier()`
  (lines 199-201), `plot_histogram()` (275-277) and `plot_qq()` (346-348): mean, SD and median
  are rounded to 2 decimals, so a variable on a small scale shows "Mean=0", "SD=0", "Median=0"
  (`rnorm(50, 0.003, 0.0005)`), though columns with zero variance are not drawn (line 68). Fix:
  `signif(x, 3)`.
- **Output** `plot_normality_diagnostics()`, line 77: "Variable=" shows `str_aes(i)`, not the
  column name: BMI shows as "Bmi", HbA1c as "Hba1c", and x_1 and x.1 both as "X 1". `plot_qq()`
  and `plot_histogram()` show the name as it is, so the article labels one variable
  "heavy_tails" and "Heavy tails". Fix (your call): `"\nVariable=", i`, as `plot_qq()` does.
- **Output** `plot_outlier()`, line 191: `geom_text_repel()` gets only the outlier rows and no
  seed, so the labels avoid only each other, move at each print, and can sit by the wrong point
  or across the dashed lines, with no segment to their point (mtcars with method "median":
  "Honda Civic" by the Fiat X1-9 point; the article's plot_outlier-4.png). Fix: label every row,
  with "" for the others, and `ggrepel::geom_text_repel(aes(label = label), seed = 1,
  direction = "x", min.segment.length = 0, max.overlaps = Inf, size = 2.8)`.
- **Output** `plot_outlier()`, lines 150, 189 and 204-205: the "Observation ID" axis has a label
  and a grid line for every row, so above about 30 rows (at 7 x 5 in) the labels overlap, and at
  150 rows (iris) they merge into a dark bar on a grey panel; the article's 100 rows overlap too.
  Fix: above about 30 rows, drop that axis's text, ticks and grid lines, and let the labels name
  the outliers.
- **Output** `plot_outlier()`, lines 190 and 205-208: the points take ggplot2's default colors
  with the legend removed: ordinary points red and outliers teal (2.69:1 and 2.27:1 against
  white), so with no outliers every point is red. The center line and both cut-offs are the same
  black dashed line, with no key. Fix: `scale_colour_manual(values = c("FALSE" = "grey55",
  "TRUE" = "red3"))`, and name the lines in the caption ("Lines:mean, mean +/- 2 SD", ...).
- **Output** `plot_qq()`, line 338: `stat_qq(alpha = .1)` draws the points in #E5E5E5 (1.25:1
  against white), so the lone tail points, which show non-normality, are the faintest marks, and
  8 points are hard to find. Fix: drop `alpha` (or use 0.5 to show ties).
- **Output** `plot_qq()`, lines 337-350: the axis titles are ggplot2's fallback "theoretical" and
  "sample", and the variable is named only in the caption, while `plot_histogram()` and
  `plot_outlier()` put it on the value axis. Fix (your call):
  `labs(x = "Theoretical quantiles", y = names(df)[i])`, and drop "Variable=" from the caption.
- **Output** `plot_histogram()`, lines 266 and 280-282: with `xlims`, `lims()` centers the first
  and last bins on the limits, so those two bars stick out and are dropped with the values inside
  the limits that they hold. The article's call (`bins = 20`, `xlims = c(0, 60)`) draws 18 bars
  and loses a bar of 52 values, though @param `xlims` says only values outside are dropped and the
  alt text (EXPLORE_ASSUMPTIONS.rmd:80) says 20 bars. Fix:
  `breaks = seq(xlims[1], xlims[2], length.out = bins + 1)` when `xlims` is given; update
  @param `xlims` and the alt text.
- **Output** `plot_histogram()`, lines 265-272: the count axis gets fractional breaks for small
  counts (0.25, 0.50, 0.75 for n = 8; 2.5 and 7.5 for n = 100). Fix (your call):
  `scale_y_continuous(breaks = function(x) unique(floor(pretty(x))))`.
- **Output** the captions of `plot_outlier()`, `plot_histogram()`, `plot_qq()` and
  `plot_boxplot()` (lines 196-202, 273-278, 343-349, 393) write "Observations=" ("Observations=
  32" in `plot_boxplot()`) and start with "\n", so their first line is empty and takes height
  from the panel (a Q-Q panel of a 2 x 2 `plot_multiplot()` at 7 x 5 in is 1.03 in tall next to
  a 0.77 in caption). rwf's other plots write "Observations:" with no leading newline. Fix:
  `paste0("Method:", method, "\nObservations:", ...)` and so on, without the leading "\n";
  update test-EXPLORE_ASSUMPTIONS.R:158-159 and :229.
- **Output** `plot_boxplot()`, lines 389-395: all columns share one value axis, so a column with
  a small range shrinks to a sliver (mtcars: cyl, 4 to 8, next to disp, up to 472; at base_size
  14 a black bar). Fix (your call): a `scales` argument that draws one panel per column
  (`facet_wrap(~variable, scales = "free", ncol = 1)` without `coord_flip()`), or say in
  @description that the columns should share a unit.
- **Docs** Help pages without a formula for what they compute: `report_normality_tests()` (only
  Lilliefors's D; the article has the other six), `outlier_summary()` (z and the percentage),
  `plot_qq()` (plotting positions and the line), `plot_normality_diagnostics()` (Sturges breaks,
  density bandwidth) and `plot_boxplot()` (fences). Fix: copy the formulas of
  EXPLORE_ASSUMPTIONS.rmd into @details.
- **Warning** `report_normality_tests()`, line 482: on strongly skewed data `nortest::cvm.test()`
  warns "p-value is smaller than 7.37e-10, cannot be computed more accurately" (the article's
  skewed variable, `rexp(300, .1)` after `set.seed(1)` and `rnorm(300)`), and the table shows
  p = 7.37e-10 as if exact. Fix: catch the warning and add "p < 7.37e-10" to the instruction.
- **Code** `outlier_summary()`, lines 557-561: the first `result` (rows "|z-score| > 1.96" ...)
  is overwritten at line 562 and never used. `remove_outliers()`: `@importFrom stats IQR`
  (line 587) is no longer used. Fix: delete both (your call).
- **Not checked**: in RStudio itself. Its Plots pane was emulated with `png()` plus
  `dev.control("enable")` and with X11 under xvfb-run: `plot_normality_diagnostics()` with `file`
  then writes its 3 pages, with the problems listed above.

### [EXPLORE_DESCRIPTIVES.R](working_functions/EXPLORE_DESCRIPTIVES.R)

- **Calculation** `compute_aggregate()`, line 153: the "trimmed mean" row uses
  `mean(trim = .5)`, which is the median, so it repeats the median row (mtcars mpg by am: 17.3
  and 22.8; the 10% trimmed means are 17.12 and 24.38). The help (line 126) says 50% trimmed
  mean; `compute_descriptives()` uses 10%. `report_factorial_anova()` takes its descriptives
  from it ([GLM_ANOVA.R](working_functions/GLM_ANOVA.R), line 1037). Fix: `trim = .1` and "10%
  trimmed mean" in the help, and change test-EXPLORE_DESCRIPTIVES.R:111, whose reference
  `mean(x, trim = .5)` repeats the bug (your call).
- **Failure** `compute_descriptives()`, lines 77 and 89: a factor or text `dv` is described by
  its level codes without a word: factor(c("lo", "hi", "lo", "mid")) gives mean 2.00, min 1,
  max 3 (codes hi = 1, lo = 2, mid = 3); c("a", "b", "c", "a") gives mean 1.75. Fix: skip
  non-numeric `dv` columns with a message, or stop.
- **Failure** `compute_aggregate()`, lines 155-157: a group whose values are all NA gets min
  `Inf`, max `-Inf` and range `-Inf`, with 4 warnings ("no non-missing arguments to min")
  (x = 1, 2, NA, NA by g = 1, 1, 2, 2). Fix: return NA when a group has no values.
- **Failure** `compute_aggregate()`, line 149: a grouping column with a space ("grp x") stops
  `plyr::ddply()` with "unexpected symbol", and `data.frame()` renames a summarized "my var" to
  "my.var". Fix: pass the groups as `plyr::as.quoted()` of backquoted names, or use
  `stats::aggregate()`; add `check.names = FALSE`.
- **Failure** `compute_crosstable()` (line 380), `plot_crosstable()` (line 456) and
  `plot_mosaic()` (line 520) stop on a tibble with "cannot xtfrm data frames", and
  `plot_response_frequencies()` (line 594) with "Aesthetics must be either length 1",
  because `df[, name]` stays a tibble. `compute_crosstable()` with one column in
  `factor_index` stops with "undefined columns selected". Fix: `df <- as.data.frame(df)` at the
  top; stop with a message when there is no pair.
- **Failure** `response_frequency()`, line 290: `unique()` keeps `NA`, so a 1-10 item with one
  `NA` has 11 "options" > `max = 10` and returns `NULL` without a message. Fix:
  `uniqueitems <- sort(unique(stats::na.omit(as.vector(unlist(df)))))`.
- **Failure** `response_frequency()`, line 292: the guard tests the range of the data. A 99
  missing code returns `NULL` even with `uniqueitems = 1:5` (a 6 there goes to `miss`), and a
  0/20 item returns `NULL` too. The help says out-of-range values go to `miss`. Fix: when
  `uniqueitems` is given, test only `length(uniqueitems) > max`.
- **Failure** `response_frequency()`, line 287: `min(df, na.rm = TRUE)` fails on factor or text
  Likert items ("only defined on a data frame with all numeric-alike variables"). Fix: run the
  range test only for numeric columns; otherwise use the levels and `length(uniqueitems) > max`.
- **Failure** `response_frequency()`, lines 299-314: an unknown `type` ("counts") stops with
  "object 'result' not found". Fix: `type <- match.arg(type, c("percent", "frequency",
  "proportion", "all"))`.
- **Failure** `plot_response_frequencies()`, line 593: the loop runs over
  `names(df[, factor_index])`, which is `NULL` for one column, so the help example
  `factor_index = 1` on df_ocean N returns 0 plots (`1:2` returns 2). Test:
  test-EXPLORE_DESCRIPTIVES.R:441, which still fails. Fix: loop over `names(df)[factor_index]`
  with `df[[i]]`.
- **Failure** `plot_mosaic()`, line 520: a pair with no complete cases (a = x, NA, y; b = NA, p,
  NA) still gives 2 empty plots, "Observations: 0", with 4 "Don't know how to automatically
  pick scale for object of type <table>" messages and "Removed 1 row" warnings. Fix: skip the
  pair when `nrow(tempdata) == 0`.
- **Output** `plot_mosaic()`, line 538: with one observed level, the label "Second Level is Not
  Available" is drawn at x = 0 though its bar is dropped (a = x, x, x, NA; b = p, q, q, q). Its
  rows have `var2height` 0/0 = NaN, which also gives the "Removed 2 rows containing missing
  values" warning on every such call; the plot does use complete cases. Fix: keep only rows
  with `marginVar1 > 0` in `plotData`.
- **Output** `plot_crosstable()`, `plot_mosaic()` and `plot_response_frequencies()` (lines 470,
  556, 612) always print their plots, as `plot_histogram()` does. The captions of
  `plot_response_frequencies()` (lines 600, 606) read "Observations:19719", without a space.
  Fix (your call): a `print_plot` argument; `paste("Observations:", ...)`.
- **Docs** `plot_crosstable()` and `plot_mosaic()` (lines 402 and 483): @description says a
  progress bar is displayed during computation; it is only with `pb = TRUE`. Fix: add "when
  `pb = TRUE`".
- **Docs** Help pages without a formula for what they compute: `compute_descriptives()` and
  `compute_aggregate()` (which skewness and kurtosis: type 3, m3 / s^3 and m4 / s^4 - 3 with the
  sample SD s; se, mad). Fix: add the formulas to @details.
- **Not checked**: the look of the plots (colors, legends, label placement) beyond their data.

### [EXPLORE_TIME_SERIES.R](working_functions/EXPLORE_TIME_SERIES.R)

- **Calculation** `plot_acf()`, lines 91, 97, 103: `na.action = stats::na.exclude` deletes
  internal NAs and joins the neighbors, so lags across a gap shift.
  ts(c(1,5,2,6,3,7,NA,4,8,5,9,6,10,7,11)): ACF lags 1-4 .036, .714, -.134, .446 against .058,
  .673, .000, .279 with `stats::na.pass` (PACF .036, .714, -.340, -.046 against .058, .672,
  -.094, -.312). Fix: use `stats::na.pass` in all three calls and in the help (line 56) say
  that NAs are skipped pairwise.
- **Calculation** `ts_smoothing()`, line 227: for `type = "default"`, bandwidths below .5 round
  to width 0 and `stats::filter()` returns all zeros, so flat lines at 0 are drawn (50 of 200
  widths in the examples' sweep; 99 more round to width 1 and redraw the raw series). Fix: draw
  only when `round(i) >= 2`, and say in the help that start and stop are window widths for
  "default".
- **Failure** `compute_moving_average()`, line 287: on a tibble `df[rows, col]` is a tibble, so
  all cells come back `NA` with 5 warnings; a matrix comes back unchanged. One `NA` makes every
  window around it `NA` (c(1,2,NA,4,5,6,7), w = 1: 1.5 NA NA NA 5 6 6.5), not documented. Fix:
  use `df[[column_index]]` or `as.data.frame(df)`, and document the NA rule.
- **Failure** `ts_smoothing()`, lines 223-225: `z` starts at 1 and is incremented before use, so
  colors run from `line.colors[2]` to `line.colors[n + 1]`; the last curve (bandwidth = stop)
  gets `NA` and is not drawn (start 1, stop 3, step 1: colors green, blue, NA). Fix: set
  `z <- 0`, or index colors with `seq_along(smoothing)`.
- **Failure** `plot_acf()`, lines 113-129: a multivariate ts (`ts(cbind(a, b))`) stops with
  "`geom_line()` requires the following missing aesthetics: y", since `acf()` returns a 3-d
  array. `plot_ts()` (line 36) stacks the two series into one line of 60 points with
  "Observations 60". Fix: stop with a message for more than one column, or loop over columns.
- **Output** `plot_ts()`, line 41: the caption counts NAs (ts(c(1,2,NA,4,5,NA,7)) gives
  "Observations 7", 5 observed), and the x axis says "Time index" but shows time;
  `ts_smoothing()` (line 219) uses the same label. Fix (your call): `sum(!is.na(df$value))`,
  and label the axis "Time".
- **Docs** `ts_smoothing()`: `start`, `stop` and `step` (lines 161-165) don't say their units,
  which differ by `type`: the kernel bandwidth is in the time units of the series (years for
  monthly data, so 1/24 redraws the raw UKDriverDeaths series unchanged), lowess `f` is a share
  of the series, `spar` a penalty, and "default" a window width in observations. Fix: say so
  under `@param type`.
- **Docs** `plot_ts()` example, line 26: `geom_vline(size = 1)` warns "Using `size` aesthetic
  for lines was deprecated in ggplot2 3.4.0". Fix: `linewidth = 1`.
- **Docs** Help pages without a formula for what they compute: `plot_acf()` (the ACF,
  autocovariance and PACF; only the bounds have one), `ts_smoothing()` (the running mean and
  the trend models) and `compute_moving_average()`. Fix: add the formulas to @details.
- **Code** `ts_smoothing()`, line 221: `stop <- n <- length(smoothing)` overwrites the argument
  `stop`, which is not used again. Fix: `n <- length(smoothing)` (your call).
- **Not checked**: the look of the plots (colors, legends, label placement) beyond their data.

### [FUNCTIONS.R](working_functions/FUNCTIONS.R)

- **Calculation** `remove_nc()`, line 213: `apply()` runs on `as.matrix(df)`, so next to a text,
  factor or Date column numbers are formatted to 7 digits. `n = c(1000000.1, 1000000.2,
  1000000.3)` (SD 0.1) next to a text column is dropped as zero variance; on its own it is kept.
  The text "Inf" also becomes NA (lines 198-199). Fix: work column by column:
  `vapply(df, function(x) length(unique(stats::na.omit(x))) > 1, logical(1))`.
- **Failure** `change_data_type()`, line 93: `type = "numeric"` turns logical and Date columns
  into all NA, with "NAs introduced by coercion", because `as.numeric("TRUE")` is NA.
  `report_correlation()` calls it on x (GLM_CORRELATION.R:167), so a logical variable comes out
  all NA (`data.frame(a = mtcars$am == 1, b = mtcars$mpg)`: r of a is NA). Fix: convert
  through text only for factors and character columns; use `as.numeric(x)` otherwise.
- **Failure** `padNA()`, `c_bind()`, line 284: with `first = FALSE`, `rbind()` takes column types
  from the all-NA padding, so a factor comes back as character and a Date as numbers (18262), with
  no warning. `first = TRUE` keeps them. Fix: build the padding from df:
  `pad <- df[rep(NA_integer_, rowsneeded - nrow(df)), , drop = FALSE]`.
- **Failure** `rbind_all()`, lines 134-135: a factor or Date column that only df2 has comes back
  as character or numbers (18262), since `df1[, df2_diff] <- NA` adds logical columns;
  `plyr::rbind.fill()` keeps the factor and the Date. Same cause as `padNA()`. Fix: add the
  missing columns with the class of the other input's column, e.g.
  `df2[[col]][NA_integer_][seq_len(nrow(df1))]`, or use `plyr::rbind.fill()`.
- **Failure** `min_max_index()`, lines 404-405: returns no indices when the vector has an NA:
  `c(1, NA, 3, 3, 0)` gives `integer(0)` for both, not max 3, 4 and min 5. Fix:
  `max(vector, na.rm = TRUE)` and `min(vector, na.rm = TRUE)`.
- **Docs** `round_dataframe()`, lines 41-54: integer columns come back as double, though @return
  says "the same structure as df"; `type = "Round"` or any unknown type returns df unrounded
  without an error. `change_data_type(type = "Numeric")` (line 88) also returns df unchanged.
  Fix: `type <- match.arg(type, ...)` in both, and keep integer columns or say in @return that
  they become double.
- **Docs** `c_bind()`, lines 313-316: @return says single-column inputs are named
  `<object_name>`, but a one-column data frame gets the prefix: `one <- data.frame(v = 1:2)` gives
  "one_v". Fix: write "`<object_name>` for vectors and `<object_name>_<colname>` for the columns
  of data frames and matrices".
- **Docs** `remove_nc()`, line 155: @param df says data frame, but GLM_IRT.R:190-191 passes
  vectors, where the replacement works (`c(1, NA, Inf, -Inf, NaN)` with `value = 0` gives
  1 0 0 0 0), while `remove_rows = TRUE` stops with "dim(X) must have a positive length" and
  `remove_cols = TRUE` with "'x' must be an array of at least two dimensions". Fix: say that
  vectors are accepted for the replacement only, or stop with a clear message.
- **Warning** test-FUNCTIONS.R, lines 376-390: when the tests are started as `Rscript script.R`
  (a relative path), the test changes the working directory first, so `normalizePath()` warns
  twice ("No such file or directory", lines 382 and 386) and the test compares two wrong paths.
  These `get_script_directory()` tests (lines 364-402) belong to FUNCTIONS_ENVIRONMENT.R, whose
  own tests (test-FUNCTIONS_ENVIRONMENT.R:235-264) check the same. Fix: move or drop them
  (your call); build `expected` from an absolute `--file=` path.
- **Code** `remove_nc()`, line 200: `df[df == NaN] <- value` never changes anything, since
  `x == NaN` is always NA and line 195 has already replaced NaN; lines 196-197 and 212 are
  commented-out code. Fix: delete them (your call).

### [FUNCTIONS_CHECK_DATAFRAME.R](working_functions/FUNCTIONS_CHECK_DATAFRAME.R)

- **Calculation** `cdf()`, lines 108-109: Date and POSIXct columns take the `is.double()` branch,
  and `rbind()` of the rows then gives MIN and MAX the class of the first row: after a numeric
  column they show as numbers (the help example gives 14610 and 18262 for 2010-01-01 and
  2020-01-01; a POSIXct gives 1577872800), and a POSIXct after a Date column loses its time
  (2020-01-01 10:00:00 shows as 2020-01-01). Also in the Excel sheet. `cdff()` is right. Worse, a
  Date or POSIXct as the first column gives the MIN and MAX of every later column the date class:
  `cdf(ggplot2::economics)` shows pce MIN 1971-05-22 (true 506.7), and a later integer, text or
  factor column stops it with "character string is not in a standard unambiguous format". Fix:
  format Date and POSIXt as text before `is.double()`, as `cdff()` does. One internal helper
  that returns MIN and MAX as text fixes this item and the next two.
- **Calculation** `cdf()`, lines 108-109: `gtools::mixedsort()` reads "-12" as minus twelve, so
  for the text column c("2026-01-05", "2026-12-22", "2025-07-01") MAX is 2026-01-05.
  `sort_labels()` (FUNCTIONS.R) sorts them right. Fix: use `sort_labels()` and update @note
  (lines 56-58); gtools then leaves Imports (`@importFrom`, line 62; see **gtools** under
  Package).
- **Calculation** `cdf()`, `cdff()`, lines 162-164 (cdff 341-343): `substr(MIN, 1, name_length)`
  cuts numbers as text. With `name_length = 8`, 1.234567e-10 shows as "1.234567" and 123456789 as
  "12345678". The Excel file is right. Fix: cut only text MIN and MAX; format numbers with
  `signif()` or `format(digits = )`; never `substr()` a number.
- **Failure** `cdf()`, line 109: a column without any value that is not double (all-NA logical
  or text, or any text column of a 0-row data frame) stops the function with "arguments imply
  differing number of rows: 1, 0", since indexing by `length(...)` = 0 gives `character(0)`.
  `read.csv()` reads an empty column as logical NA, so `cdf(read.csv(...))` fails on such files.
  `cdff()` gives NA. Fix: `labels <- sort_labels(unique(y))`, then `labels[1]` and
  `rev(labels)[1]`, which are NA when there is no value; `utils::tail(x, 1)` alone doesn't help,
  since `tail(character(0), 1)` is still `character(0)`.
- **Failure** `cdf()`, line 145: with `nuniques > 0`, a list column stops it with "'x' must be
  atomic" (`sort()` of a list). `cdff()` sorts the values as text. Fix: as in `cdff()` (line 298).
- **Output** `cdf()`, `cdff()`, lines 145 and 298: UNIQUES of a POSIXct column prints a time at
  midnight as a bare date: "2020-01-01 10:00:00, 2020-01-02". Fix: format POSIXt values with
  "%Y-%m-%d %H:%M:%S", as cdff does for MIN and MAX (lines 266-267).
- **Output** `cdf()`, `cdff()`, lines 158-159 (cdff 336-337):
  `excel_critical_value(numFmt = "#0.00")` puts "#0.00" on MIN and MAX, so MIN 0.001 and MAX 0.004
  show as 0.00 in Excel. Fix: use the "General" format for MIN and MAX.
- **Docs** `cdf()`, `cdff()`, lines 20-27 and 39-42: "na: Count of NA values" also counts NaN
  (counted again in NAN): c(1, NaN, NA) gives na 2, NAN 1; FIN counts factors, logicals and dates
  but not text; RANGE is the number of distinct values, NA and NaN included; the "N Uniques" count
  includes NA: c(1, 2, NA) with `nuniques = 2` gives "3 Uniques". Fix: describe each column as
  computed (or rename RANGE to N_DISTINCT, your call).
- **Warning** `cdf()`, lines 105-109: an all-NA numeric column prints "no non-missing arguments to
  min; returning Inf" and the same for max, and shows MEAN NaN, MIN Inf and MAX -Inf. `cdff()`
  gives NA without warnings. Fix: return NA for MEAN, MIN and MAX of empty columns, as `cdff()`.
- **Not checked** `cdf()` and `cdff()` with `parallel = TRUE`: not run (it starts a worker per
  core); the code was only read.

### [FUNCTIONS_ENVIRONMENT.R](working_functions/FUNCTIONS_ENVIRONMENT.R)

- **Failure** `get_script_directory()`, line 310: a relative `--file=` path is resolved against
  the current working directory, so in a script started as `Rscript gsd/s.R` that calls
  `setwd(tempdir())` first, it returns "gsd/" and `normalizePath()` warns "No such file or
  directory". The test at test-FUNCTIONS.R:376-390 hits this under `Rscript script.R`. The `~+~`
  item below is about the same line. Fix: say in the help that it must run before any
  `setwd()`, or keep the first result in a package environment (your call).
- **Failure** `write_txt()`, lines 141-155: with `file`, the two sinks are removed only after
  `input` has run, so an error in `input` leaves the output sink open and the messages going to
  the .log: `write_txt({print(1); stop("boom")}, file = f)` leaves 1 output sink and message
  connection 3 (stderr is 2), and the console stays silent. Fix: `on.exit()` with both `sink()`
  calls right after opening them.
- **Failure** `get_script_directory()`, line 310: Rscript passes the spaces of the script's path
  as `~+~`. `get_fwd()` turns them back into spaces (line 255), `get_script_directory()` doesn't,
  so for "a b/s.R" it returns ".../a~+~b/", which doesn't exist, and `normalizePath()` warns.
  Fix: the `gsub("~+~", " ", ..., fixed = TRUE)` of `get_fwd()`; then the skip() at
  test-FUNCTIONS_ENVIRONMENT.R:268 can go.
- **Docs** `write_txt()`, lines 130 and 134: the help says each call appends to the .log and the
  echo shows everything written so far, but `sink()` opens the connection in "w" mode: after
  `write_txt("first", file = f)` and `write_txt("second", file = f)` the log holds only
  `[1] "second"`. Fix: say that each call replaces the file, or open it with `open = "a"`
  (your call).
- **Docs** `remove_user_packages()`, lines 84-87: the help says it returns a named list
  invisibly; `sapply()` returns it visibly, and every element is NULL, so the console prints one
  `$pkg NULL` per package. Fix: `invisible(names(remove_packages))`, or describe what it returns.
- **Docs** `combine_files()`, lines 185-200: every line of the example is commented out, so the
  help page has no example that runs (AGENTS.md asks for one). Fix: uncomment it; it writes only
  to `tempdir()`.
- **Code** test-FUNCTIONS_ENVIRONMENT.R:373: `combine_files()` now writes an empty file when
  nothing matches (line 218), and the test passes without its skip(). Fix: delete the skip()
  line.
- **Not checked**: `install_all_packages()` and `remove_user_packages()` were read, not run:
  they install and remove packages. `environment_options()` was not run (it changes the
  session's options). `get_fwd()` and `get_script_directory()` in RStudio and on Windows.

### [FUNCTIONS_EXCEL.R](working_functions/FUNCTIONS_EXCEL.R)

- **Calculation** `excel_generic_format()`, lines 92, 103, 106: with duplicated column names,
  `which(names(df) == i)` styles every column of that name and "#0" wins: in
  `data.frame(a = c(1.25, 2.75), a = c(1, 2), check.names = FALSE)` 1.25 shows as 1 and 2.75 as 3
  (LibreOffice, values as shown), and one comment covers B1 and C1. No caller with duplicated
  names is known. Fix: loop over column positions.
- **Calculation** `excel_critical_value()`, lines 293-294 and 300: openxlsx ties a rule to its cell
  only if its first two characters have no capital letter, so "=TRUE" stays the formula `=TRUE`
  and highlights every non-NA cell, while "=2" becomes `B2=2`. GLM_EFA.R:990-991 works around it
  with "<>FALSE". Fix: build the reference in rwf with `openxlsx::int2col()`, or document the
  limit in `@param critical`.
- **Failure** `excel_generic_format()`, lines 95-96 and 106: columns that are not numeric count as
  whole numbers (`all(NULL)` is TRUE), so Date and POSIXct columns get the "#0" format, which
  replaces the date format of `writeData()`. 2026-01-05 and 2026-12-22 show as 46027 and 46378
  (LibreOffice, values as shown); `writeData()` alone shows "yyyy/mm/dd hh:mm:ss". Fix: apply "#0"
  and `numFmt` only to `is.numeric()` columns.
- **Failure** `excel_critical_value()`, lines 281-284: a matrix `df` is not turned into a data
  frame, so no data cell is formatted, header styles go on columns 1-7 of a 3x2 matrix, comments
  are dropped, and it warns 15 times ("NAs introduced by coercion to integer range", "no
  non-missing arguments to min"). `excel_generic_format()`'s `@param df` says a matrix is fine.
  `report_lda()` passes matrices (GLM_LDA.R:38 and 41). Fix:
  `df <- data.frame(df, check.names = FALSE)` at the top, as `excel_matrix()` does (line 190).
- **Failure** `excel_critical_value()`, lines 291 and 298: a `critical` name that matches no
  column stops with "undefined columns selected", while unmatched `comment` names are skipped
  (line 84). Fix: `critical <- critical[intersect(names(critical), names(df))]`.
- **Failure** `report_dataframe()`, lines 483-489: an unknown `type` ("Matrix") writes a workbook
  with one empty sheet, "Sheet 1", and only the openxlsx warning "Workbook does not contain any
  worksheets". Fix: `type <- match.arg(type, c("critical_value", "matrix"))`.
- **Output** `excel_matrix()`, lines 195 and 201: the diagonal style is added with
  `stack = FALSE`, so diagonal cells lose their border and number format: in
  `mtcars[1:3, c("mpg", "wt", "qsec")]` the diagonal shows 21, 2.875 and 18.61 next to 21.00 and
  2.62; a correlation diagonal shows 1 next to 0.90. With `conditional_formatting = TRUE` the
  color scale covers the diagonal too (B2:E5), so the red fill doesn't show (LibreOffice draws it
  green) and the 1s set the green end. Fix: `stack = TRUE`; leave the diagonal out of the color
  scale (your call).
- **Docs** `report_dataframe()`, lines 445 and 479: ".xlsx" is always added to `file`, so
  `file = "out.xlsx"` writes out.xlsx.xlsx. `@param file` doesn't say so. Fix: say "file name
  without extension", or add ".xlsx" only when missing.
- **Code** `excel_confusion_matrix()`, line 431: the color scale covers A1:D4 (header row and row
  names included) instead of the counts B2:D4 (skip at test-FUNCTIONS_EXCEL.R:312). Users see no
  difference, since text cells take no color. Fix: `cols = 2:(ncol(df) - 1), rows =
  2:(nrow(df) - 1)`, then delete the skip.
- **Code** `data_frame_index()`, line 507: `m` is never used. Lines 306-398 are an older
  `excel_critical_value()`, commented out. Fix: delete them (your call).
- **Code** `excel_generic_format()`, `excel_critical_value()` and `excel_confusion_matrix()`
  (lines 86-111, 289-300 and 425-433) call openxlsx's `createComment()`, `writeComment()`,
  `freezePane()`, `modifyBaseFont()`, `createStyle()`, `addStyle()`, `setColWidths()` and
  `conditionalFormatting()` without `openxlsx::`, which AGENTS.md asks for. In the package
  `@importFrom` covers them, but with the working_functions sourced on their own,
  `report_xgboost()` stops with 'could not find function "freezePane"'. Fix: write `openxlsx::`
  before each call.
- **Not checked**: how Excel draws the comments (width 5 and the height formula of lines 86 and
  91): no Excel here, and LibreOffice doesn't draw hidden comments. Whether any report function
  writes duplicated column names: the about 170 calls were not traced.

### [FUNCTIONS_GENERATE_DATA.R](working_functions/FUNCTIONS_GENERATE_DATA.R)

- **Calculation** `generate_correlation_matrix()`, line 193: the default target is all 0.1 off the
  diagonal, because `generate_data(min = 0.1, max = 1, type = "uniform")` draws from 0.1:1, which
  is just 0.1 (skip at test-FUNCTIONS_GENERATE_DATA.R:186). The fix the test expects
  (off-diagonals from U(0.1, 1)) cannot work: such matrices pass `chol()` in 79% of draws at 3x3,
  13% at 5x5 and 0% at 8x8 and 10x10. The target is nrows x nrows, not documented. Line 198 is
  dead. Fix: `cov2cor(crossprod(matrix(stats::rnorm(k * k * 2), ncol = k)))`; add an argument for
  the number of variables; test positive-definiteness.
- **Calculation** `generate_data(type = "uniform")`, line 33: with `min == max`,
  `sample(min:max, ...)` is `sample(5, ...)`, which draws from 1:5. `min = 5, max = 5` gives the
  values 1 to 5 (47, 40, 34, 39, 40 of 200); `min = 3, max = 3` gives 1 to 3. Fix:
  `rep(min, nrows)` when `min == max`, or `(min:max)[sample.int(length(min:max), nrows, TRUE)]`.
- **Failure** `simulate_correlation_from_sample()`, line 233: `nrows = 1` returns a 3 x 1 data
  frame with the variables as rows and a mangled column name, because `MASS::mvrnorm()` returns a
  vector. Fix: `data.frame(matrix(MASS::mvrnorm(...), nrow = nrows, dimnames = list(NULL,
  colnames(cordata_cov))))`.
- **Failure** `generate_missing()`, line 258: a matrix gets no NAs, because `names()` of a matrix is
  NULL and `for (i in names(df))` never runs. Fix: loop over `seq_len(ncol(df))`, or stop on a
  matrix.
- **Failure** `generate_factor()`, line 92: `type = "balanced"` with nrows = 10 and 3 levels returns
  9 rows without a warning. The balanced columns are identical and sorted (A A A B B B ...), not
  sampled. An unknown type ("Random") returns a data frame with 0 rows. Fix: stop when
  `nrows %% length(vector) != 0`, or fill the rest; shuffle each column, or say they are sorted;
  `match.arg(type)`.
- **Failure** `generate_string()`, line 125, and `generate_multiple_response_vector()`, line 158:
  `for (i in 1:n)` runs for n = 0, so `vector_length = 0` gives one string and `length = 0` gives
  two answers instead of `character(0)`. Fix: `seq_len()`, or `vapply()` over `seq_len(n)`.
- **Docs** `generate_data()`, lines 13-18 and 33: "uniform" draws from the sequence min:max:
  `min = 0.5, max = 3` gives only 0.5, 1.5, 2.5, and `min = 0.1, max = 1` only 0.1, the cause of
  the `generate_correlation_matrix()` skip. `type = "Normal"` returns all NA. Fix: say
  "random integers from min:max" or add `stats::runif()`; use `match.arg(type)`.
- **Docs** `simulate_correlation_from_sample()`, lines 210-212 and 231: the help says missing
  values are handled pairwise, but a pairwise covariance matrix need not be positive definite,
  and then `MASS::mvrnorm()` stops with "'Sigma' is not positive definite". Three 12-row columns
  with NAs in different rows give pairwise r of 1.17, 1.17 and -1.17 (eigenvalues 3.10, 3.10,
  -1.90). Fix: say so in `@param cordata`, or use complete cases or a nearest positive-definite
  matrix.
- **Code** `generate_factor()`, line 94: `result <- factor(df, levels = vector)` is overwritten at
  line 99 before use. Fix: delete line 94 (your call).

### [FUNCTIONS_KEYS.R](working_functions/FUNCTIONS_KEYS.R)

- **Calculation** `questions_by_keys()`, line 20: `which(match(key, i) %in% key)` checks whether 1
  is in key, not `key == i`. `key = c(2, 3, 2, 3)` gives three `integer(0)` instead of dimension
  2 = 1, 3 and dimension 3 = 2, 4. A key with NA fails ("NA/NaN argument"); the list has no names,
  though `@return` says it is named. `questions_dimensions_dataframe()` returns 0 rows for that
  key. Fix: `which(key == i)`, `seq_len(max(key, na.rm = TRUE))`, and name the list.

### [FUNCTIONS_MATHEMATICAL.R](working_functions/FUNCTIONS_MATHEMATICAL.R)

- **Docs** `rad2deg()`, `deg2rad()`: the help pages give no formula (AGENTS.md asks for one).
  Fix: add `\deqn{\text{degrees} = \text{radians} \times 180 / \pi}` and its inverse.

### [FUNCTIONS_MATRIX.R](working_functions/FUNCTIONS_MATRIX.R)

- **Failure** `display_upper_lower_triangle()`, lines 95-100: with data frames and
  `diagonal = "upper"` or `"lower"` it stops with "'list' object cannot be coerced to type
  'double'" (`diag()` on a data frame). `diagonal = c(1, NA, 3)` fails with "the condition has
  length > 1" (line 95). Fix: `diag(as.matrix(m_upper))`; test the keywords with
  `is.character(diagonal) && length(diagonal) == 1`.
- **Failure** `matrix_triangle()`, `symmetric_matrix()`: a misspelled `type = "Lower"` stops
  with "object 'md' not found" (line 46); `duplicate = "Lower"` returns the matrix unchanged,
  not symmetric, without a message (lines 145-150). Fix: `match.arg()` for both.
- **Code** `matrix_triangle()`, line 48: never runs, because `as.matrix()` always gives `dim`.
  Fix: delete the `if` and its `else` (your call).
- **Code** test-FUNCTIONS_MATRIX.R, line 88: the bug of this `skip()` is fixed (dimnames such as
  "item 1" and "x-y" are kept, an unnamed matrix stays unnamed), and the test passes. Fix: delete
  the `skip()` line.

### [FUNCTIONS_PLOT.R](working_functions/FUNCTIONS_PLOT.R)

- **Failure** `plot_multiplot()`, line 87: the loop already draws every page; line 87 prints them
  all again. On screen and devices with a display list, 4 plots with cols = 2 give 2 pages instead
  of 1 (`png()` with `dev.control("enable")`: 2 files; without: 1). Callers include
  GLM_CORRELATION.R:120. Fix: delete line 87.
- **Failure** `plot_multiplot()`, line 84: `recordPlot()` records nothing when the display list
  is off, as with `pdf()` and the default device of Rscript. There the returned pages are empty
  (display list length 0), and `report_pdf(plotlist = plot_multiplot(...), file = )` writes a
  blank page. Same cause as the `plot_normality_diagnostics()` item of
  EXPLORE_ASSUMPTIONS.R. Fix: `grDevices::dev.control("enable")` before drawing, or return grobs
  (`gridExtra::arrangeGrob()`).
- **Failure** `plot_multiplot()`, line 71: a layout with NA for an empty cell, such as
  `matrix(c(1, NA, 2, 3), 2)`, stops with "NA/NaN argument". Fix: `max(layout, na.rm = TRUE)`, or
  say in `@param layout` that empty cells need a number above the plot count.
- **Failure** `plot_duplicate_y_axis()`, lines 147-159: it stops when the y title is blank
  (`theme(axis.title.y = element_blank())`: "invalid argument to unary operator") and on faceted
  plots (`facet_wrap(~am)`: "`pos` must be a whole number, not an empty numeric vector"). Fix:
  skip the title when it is a zeroGrob; take the rightmost panel column (`max(pp$r)`), or say
  in the help that facets are not supported.
- **Failure** `report_pdf()`, lines 229-234: `grDevices::dev.off()` makes the next open device
  current, not the one that was current before the call. With two devices open and the higher
  one current (RStudio's pane as device 2 and the user's own `pdf()` as 3), the replays (lines
  236-240) draw on device 2, and the user's next `dev.off()` closes the pane, not their file.
  With `plot_normality_diagnostics()` device 2 is also left at 2 x 2, and empty recordings clear
  the plot it showed. Callers that pass `file` include GLM_ANOVA.R:692, GLM_CORRELATION.R:188,
  GLM_EFA.R:902 and GLM_LINEAR_REGRESSION.R:286. Fix: `old_device <- grDevices::dev.cur()`
  before `cairo_pdf()`, and after `dev.off()` `if (old_device > 1) grDevices::dev.set(old_device)`,
  both in `on.exit()`, as GLM_EFA.R:893-900 does.
- **Docs** `report_pdf()`, line 192: `@return` says NULL, but with `print_plot = TRUE` the
  `purrr::walk()` at lines 237-239 returns the plot list invisibly. Fix: end with
  `return(invisible(NULL))`, or document the list.
- **Warning** the examples of `plot_multiplot()` (line 31) and `report_pdf()` (line 207) use
  `geom_smooth(size = 1)`: ggplot2 warns "Using `size` aesthetic for lines was deprecated". Fix:
  `linewidth = 1`.

### [FUNCTIONS_RECODE.R](working_functions/FUNCTIONS_RECODE.R)

- **Failure** `dummy_arrange()`, line 71: pieces are not trimmed, so `c("A,B", "B", "A, B")` gives
  separate " B" and "B" columns. Raw output of `generate_multiple_response_vector()` (", "
  separators) splits every answer this way; the examples hide it with `gsub()`. Fix:
  `pieces[] <- trimws(pieces)` right after the split, before `remove_nc()`: trimming after it
  stops on "A, " (the blank piece becomes a column named ""), and splitting on `"\\s*,\\s*"`
  keeps the outer spaces of " A , B ".
- **Failure** `dummy_arrange()`, lines 83-86: the columns are text "1" and "0", though @return
  says 1 and 0 (skip at test-FUNCTIONS_RECODE.R:113); with one distinct response,
  `c("A", "A", NA)` returns the text vector "1" "1" "0", not a data frame (skip at line 119). Fix:
  `mydata[] <- lapply(mydata, function(x) as.numeric(!is.na(x)))` and
  `mydata[, sort(names(mydata)), drop = FALSE]`; then delete both `skip()` lines.
- **Failure** `drop_levels()`, line 128: with `factor_index` on a character column, `levels()` is
  NULL, so the only level is "Other" and all values become NA, with no warning. Fix: convert with
  `factor()` first, or stop when the column is not a factor.
- **Failure** `drop_levels()`, lines 127-130: on a tibble every value becomes NA without a
  warning: `tibble(f = factor(c(rep("A", 10), "B")))` with `minimum_frequency = 2` gives 11 NA
  (a data frame gives A 10, Other 1), because `df[, i]` of a tibble is a tibble. Fix: use
  `df[[i]]` throughout.
- **Output** `drop_levels()`, line 128: "Other" is added after the last level, so in an ordered
  factor Low < Mid < High with Mid collapsed, Other ranks above High. Fix: say so in @return, or
  keep ordered factors unordered after collapsing (your call).
- **Docs** `swap()`, lines 24-30: the help says it reverse-scores Likert items "across the
  observed range", but it reverses the distinct values that occur. `swap(c(1, 2, 3, 4, 2))` gives
  4 3 2 1 3, not 6 - x = 5 4 3 2 4; `swap(c(1, 2, 5))` gives 5 2 1, not min + max - x = 5 4 1.
  @param says numeric, but text works (the article uses it) and a factor stops with "adding class
  "factor" to an invalid object". Fix: add min and max arguments and return
  `min + max - vector`, or rewrite the help as the article does.
- **Docs** `drop_levels()`, line 127: `table() <= minimum_frequency` collapses a level with
  exactly the minimum frequency: A and B with 10 cases each and `minimum_frequency = 10` both
  become "Other". The help says "less than or equal", but the name suggests a level at the minimum
  is kept. Fix: use `<` (your call), or say it in @param.
- **Docs** `flatten_list()`, lines 8-9: @return promises a `.id` column, but an unnamed list
  (`list(list(x = 1), list(x = 2))`) gives none. Fix: say ".id when the list has names".
- **Docs** `swap()`, `dummy_arrange()`, `drop_levels()`: the help pages give no formula; the
  article FUNCTIONS_RECODE has them. Fix: copy them into @details.

### [FUNCTIONS_STATISTICAL.R](working_functions/FUNCTIONS_STATISTICAL.R)

- **Calculation** `compute_confidence_interval()`, line 316: the 95% half-width uses
  `qnorm(0.975)` with an estimated SD. Coverage is 87.8% for n = 5, 91.8% for n = 10, 94.0% for
  n = 30; n = 5 gives 0.942 against `t.test()` 1.335. Fix: `qt(0.975, df = n - 1) * s / sqrt(n)`,
  change the help (lines 303, 305) to "t distribution with n - 1 df", and update
  test-FUNCTIONS_STATISTICAL.R:255-262 and the article (lines 173-186).
- **Calculation** `compute_standard()`, lines 96, 104-107: `round()` rounds half to even, so band
  boundaries are treated unevenly. Sten gives 2, 4, 6, 8 at z = -1.5, -0.5, 0.5, 1.5 (should be
  3, 5, 7, 9) but goes up at -1, 0, 1; stanine gives 2, 2, 4, 4, 6, 6, 8, 8 at z = -1.75, -1.25,
  ..., 1.75 (should be 2, 3, ..., 9). Fix: `pmin(pmax(floor(2 * z + 6), 1), 10)` and
  `pmin(pmax(floor(2 * z + 5.5), 1), 9)`; update test-FUNCTIONS_STATISTICAL.R:51-54 and the
  article (lines 23, 58-59).
- **Calculation** `compute_standard(type = "percent")`, line 116: divides by the maximum whatever
  its sign. `c(-4, -2, -1)` gives 400, 200, 100; `c(-2, 1, 4)` gives -50, 25, 100. `type = "all"`
  with `input = "standard"` fills the percent column from z-scores (-100 at z = -6). Fix: return
  NA (or stop) when any value is negative, and say in `@param type` that it needs a ratio scale
  (your call).
- **Failure** `compute_standard()`, lines 83-88 and 89-144: `input` and `type` are not checked.
  An unknown `input` leaves `z` undefined, so R takes a `z` from the caller's workspace: with
  `z <- c(100, 200, 300)` in the global environment, `compute_standard(1:3, input = "raw")`
  returns 100 200 300 with no error. An unknown `type` stops with "object 'result' not found".
  Fix: `type <- match.arg(type, c("z", "uz", ...))` and `input <- match.arg(input, ...)`.
- **Docs** `compute_disattenuation()`, lines 209-211: `@details` says reliability is true-score
  variance over "total observed variance", var(T + E); the code (lines 222-223) uses var(T) /
  (var(T) + var(E)), leaving out cov(T, E). Help example: .348 and .583 against .542 and .539;
  result .131 against .109. Fix: align the text or the code; say it needs simulated true scores,
  or accept r, rxx and ryy.
- **Docs** `compute_standard()`, line 129: `type = "cumulative_density"` is `cumsum()`; the example
  (lines 71-79) calls it `cdf`, but on seq(-6, 6, .01) it is 50.2 at z = 0 and ends at 100. Fix:
  multiply by the step (.01) in the example, and say so in `@param type` (line 49).
- **Docs** `compute_skewness()`, `compute_kurtosis()`, lines 239, 267: the notes say the results
  match e1071 `type = 2`; they match type 3 and `psych::describe()` (mtcars hp: .7260 and -.1356;
  type 2 gives .7994 and .2752). The article already says type 3. Fix: write "type = 3", in pwf
  too.
- **Docs** `compute_standard()`, lines 26-57: the help page gives no formula for any of its 12
  types (AGENTS.md asks for one); the article has them (lines 53-67). Fix: copy the article's
  table into `@details`.

### [FUNCTIONS_STRINGS.R](working_functions/FUNCTIONS_STRINGS.R)

- **Calculation** `str_wrap()`, line 383: `strwrap(width = w)` keeps lines shorter than w, while
  `stringr::str_wrap()`, which it replaces, allows w characters. "aaaa bbbb cccc" with width 14:
  rwf wraps it, stringr keeps one line; width 9 gives three lines against stringr's two. Fix:
  `strwrap(x, width = width + 1)`.
- **Failure** `str_split()`, line 52: the matrix gets as many columns as the first string has
  parts, so other strings shift. `c("a/b", "c/d/e/f")` gives three rows (a b, c d, e f) with no
  warning; `c("a/b/c", "d/e")` recycles "a" into row 2; `c("a/b", NA)` gives a row NA, "a". The
  help only says it "assumes" equal parts; `decompose_datetime()` calls it
  (FUNCTIONS_UNIX_TIME.R:66). Fix: pad each row with NA to the longest, as
  `stringr::str_split_fixed()` does.
- **Failure** `str_split_df()`, line 97: on a tibble, `df[, index]` is a tibble and
  `as.character()` deparses it: `tibble(x = c("1/a", "2/b"))` gives the columns
  `c("1 a", "2 b")` and 1/a in place of 1 and a. Fix: `df[[index]]`.
- **Failure** `call_to_string()`, lines 217-223: it reads `$call` and `$Call`, so a call object
  (or any object without them) gives the string "NULL". `report_irt()` passes `model@Call`
  (GLM_IRT.R:204), so its `model_call` is always "NULL". Fix: `if (is.call(model))
  deparse(model)`, and stop when no call is found; update test-FUNCTIONS_STRINGS.R:205.
- **Failure** `str_sub()` (line 116) and `str_split_df()` (line 91): a `type` they don't know,
  such as "middle" or "col", stops with "object 'result' not found". Fix: `match.arg(type)`.
- **Failure** `str_aes()`, line 190: the list has "&nbsp" without ";", so the HTML entity
  "&nbsp;" leaves a ";": "x&nbsp;y" gives "X ;y". Fix: put "&nbsp;" before "&nbsp" in the list.
- **Output** `call_to_string()`, line 218: `toString(deparse())` joins the lines of a long call
  with ", ", so `report_logistic()`'s Call sheet shows
  "glm(formula=case~education+stratum,family=binomial,,data=infert)". `report_efa()` and
  `report_irt()` use it too. Fix: `paste(deparse(model$call), collapse = "")`.
- **Output** `output_separator()`, lines 257 and 260: `print()` shows `[1] "..."` with
  quotes, on the console and in the .log, and long text is not wrapped. A `\n` in the text
  shows as a literal `\n`: the Durbin-Watson instruction of `report_regression()` has one by
  accident (see GLM_LINEAR_REGRESSION.R). Fix:
  `cat(strwrap(instruction, width = getOption("width")), sep = "\n")` for instruction and
  string.
- **Docs** `str_pad()`, line 492: the default is `side = "right"`; stringr's, which these
  functions replace, is "left". With rwf attached after stringr, `str_pad("7", 2, pad = "0")`
  gives "70" in place of "07", and "1" with width 3 gives "100". Fix: default "left", as stringr
  (your call), or warn in @param side.
- **Code** test-FUNCTIONS_STRINGS.R:218: the skipped long-call test expects "lm(...", but it
  builds the model with `stats::lm()`, so the call starts "stats::lm(" and the test fails even
  after the comma is fixed. Fix: expect "stats::lm(formula=...".

### [FUNCTIONS_TRAIN_TEST.R](working_functions/FUNCTIONS_TRAIN_TEST.R)

- **Calculation** `compute_proportion_accurate()`, lines 520-522: `irr::kappa2(sort.levels = TRUE)`
  sorts labels as text, so the weighted kappas are wrong. Codes -2..2, 200 pairs: linear .670,
  squared .811 against .748, .902 (`psych::cohen.kappa()`); 1-10 ratings: .381/.419 against
  .678/.898; ordered low < medium < high and the help example also differ. Numeric against factor
  input pads " 1" vs "1": observed `c(1, 10, 1, 10, 2, 2, 10, 1)`, predicted
  `factor(c(1, 10, 10, 1, 2, 2, 10, 2))` gives unweighted .127 (right: .442). Fix: integer codes in
  `confusion()` order with `sort.levels = FALSE`, or kappas from `cmatrix`; delete the skip() at
  test-FUNCTIONS_TRAIN_TEST.R:231.
- **Calculation** `result_confusion_performance()`, lines 184-185 and 195-196:
  `ifelse(predicted > i, 1, 0)` assumes the outcome is coded 0/1. Coded 1/2, `confusion()` builds a
  3x3 table, Overall (.48) counts only label 1 and Mean_proportion is .245; no/yes gives all zeros;
  observed all 1 gives a "0" class. No warning. Fix: `lv <- sort(unique(observed))`, stop unless 2
  levels, predict `lv[2]`/`lv[1]`; document that the second level is the positive class.
- **Calculation** `result_confusion_performance()`, lines 193-196: the cut is picked on proportions
  rounded to 2 decimals, so ties are common. `pr <- runif(1000); ob <- rbinom(1000, 1, pr)`, step
  .01, seeds 1-15: 5 seeds gave several cuts (seed 4: 6 cuts, a caption of 6 strings, six
  vertical lines). The final matrix uses `mean()` of the tied cuts (.4652 in seed 4), while the
  unrounded best is .4702. infert `glm(case ~ spontaneous + induced)`: 8 tied cuts. Fix: unrounded
  proportions and one cut, `cut_points[which.max(mean_proportion)]`.
- **Calculation** `compute_proportion_accurate()`, line 508 (your call): "one class away" uses only
  the levels that occur. Observed `c(1, 2, 4, 4, 2, 1)`, predicted `c(2, 4, 4, 2, 2, 1)`: no 3, so 2
  and 4 count as adjacent and `cm_off_diagonal` is 1.00 against .667 within one scale point. The
  help page says so. Fix: a `levels` argument passed to `confusion()` and the kappa weights.
- **Calculation** `confusion_matrix_percent()`, lines 627-634: the loop runs over the sum row too,
  so the p cells of the sum row and column always read 1.00. Line 634 turns NaN into 0: observed
  `c(1, 2, 3, 3)`, predicted `c(1, 2, 2, 2)`: class 3 (never predicted) gets precision 0.00
  instead of undefined. Fix: loop to `dimensions[1] - 1`, put NA in the sum cells, keep NA.
- **Failure** `plot_confusion_extended()`, lines 765-776: one NA makes TP, FP, Precision,
  Sensitivity, Specificity, Accuracy and Prevalence NA, and the caption reads "Observations: NA".
  Observed `c(0, 1, 1, 0, NA, 1)`: only FN, TN and NPV get values. Fix: drop incomplete pairs at
  the top.
- **Failure** `plot_confusion_extended()`, lines 767-770: `sort()` orders the labels as text, so for
  9 and 10 the default positive class is 9, not 10 as `confusion()` orders them (skip() at
  test-FUNCTIONS_TRAIN_TEST.R:332). A `positive` that is not in the data (`positive = 2` with 0/1)
  stops with "`breaks` and `labels` must have the same length." Fix: `sort_labels()`, and
  `stop()` unless `positive %in% lvls`; then delete the skip().
- **Failure** `k_fold()`, `k_sample()`, lines 268-271 and 365-371: a factor outcome (iris
  Species) stops with "'label' must be a numeric variable"; a single factor predictor (infert
  `case ~ education`) stops with "'data' has class 'character'". One numeric predictor gives an
  `x_test` vector without a column name. Fix: `train[, predictors, drop = FALSE]` everywhere, and
  `label = as.numeric(outcome) - 1` for factors or a clear `stop()`.
- **Failure** `k_fold()`, `k_sample()`, lines 261 and 350: `mpg ~ .` stops with "undefined columns
  selected", because `all.vars(model_formula[[3]])` is ".". Fix:
  `predictors <- setdiff(all.vars(stats::reformulate(attr(stats::terms(model_formula, data = df),
  "term.labels"))), outcome)`; `setdiff(names(df), outcome)` would keep subtracted terms
  (`mpg ~ . - cyl` would keep cyl).
- **Failure** `k_fold()`, `k_sample()`, lines 270 and 369: an NA in the outcome stops in
  `xgb.DMatrix()` with "Label contains NaN" (mtcars with 3 mpg set to NA). Fix: drop rows with a
  missing outcome first, with a message, or `stop()` with a clear text.
- **Failure** `k_sample()`, lines 354-358: a fold of 1 or 2 rows stops with "subscript out of
  bounds" (`k_sample(mtcars[1:6, ], mpg ~ wt + hp, k = 3)`), because `sv()` of one row returns one
  group; and `sample(which(index == i))` permutes `1:n` when a fold has one row. `k_fold()` with
  `k` above the rows (`k_fold(mtcars[1:5, ], mpg ~ wt, k = 10)`, line 257) makes empty folds and
  stops in xgboost ("Input pointer misalignment"). Fix: `stop()` unless every fold has 4 or more
  rows (`k_sample()`) or `k <= nrow(df)` (`k_fold()`).
- **Failure** `confusion_matrix_percent()`, lines 623-624: with one class
  (`observed = predicted = c(1, 1, 1)`) it stops with "dim(X) must have a positive length", and so
  does `plot_confusion()`. Fix: `rowSums()`/`colSums()` or `drop = FALSE`.
- **Failure** `recode_scale_dummy()`, lines 442-458: four bugs that tests skip
  (test-FUNCTIONS_TRAIN_TEST.R:708, 715, 722, 729): two factors with the same number of levels stop
  with "second argument must be a list"; one qualifying factor among several dummy codes each
  element; `&&`/`|` precedence on line 449 dummy codes any lone factor whatever `categories`; a lone
  numeric column is lost. A tibble stops with "(subscript) logical subscript too long". Fix: index
  with `drop = FALSE` and `lapply()`, `(a && b) || c` written out; then delete the four skip()s.
- **Failure** `plot_separability()`, lines 120 and 126: rows with an NA class are drawn as a third,
  gray density with an NA legend entry, and "Observations" is `nrow(df)`, so it counts them (40
  complete rows and 6 NA classes: three curves, "Observations:46"). Fix: keep
  `stats::complete.cases(observed, predicted)` rows, as `plot_roc()` does.
- **Output** `result_confusion_performance()`, lines 186-187: the column names are reversed.
  Column_Observed.* is the precision of the predicted rows (NPV, PPV) and Row_Predicted.* is the
  recall of the observed columns (specificity, sensitivity). infert
  `glm(case ~ spontaneous + induced)`, step .01: Column_Observed.1 .80 = 113/141 (row 0),
  Row_Predicted.1 .68 = 113/165 (column 0). Same in the plot legend and in the test's
  `reference_cut_performance()` (lines 485-488). Fix: names like `precision_<level>` and
  `recall_<level>`, update the test (your call).
- **Output** `result_confusion_performance()`, line 183: the cut points run from the lowest to the
  highest prediction by `step`, so predictions that span less than `step` give one cut point.
  `glm(case ~ education, family = binomial, data = infert)` predicts .3333 to .3362: with
  `report_logistic()`'s step .01 the table has one row, the plot has no lines, and ggplot2 warns
  "Each group consists of only one observation" (14 times in `report_logistic()`'s help examples).
  Fix: use `sort(unique(predicted))` as cut points, or `seq(0, 1, by = step)` for probabilities.
- **Output** `compute_proportion_accurate()`, line 525: the column name `cm_off_diagonal` and the
  caption "Accuracy with off diagonals" of `plot_confusion()` (line 699) say "off-diagonal", but
  the value is the share on or next to the diagonal (.75 = `mean(abs(o - p) <= 1)`; the
  off-diagonal share is .667). Fix: rename the column `cm_adjacent` and the caption "Adjacent
  accuracy" (your call; pwf follows).
- **Output** `result_confusion_performance()`, lines 203-204: the caption "Observations:" is
  `nrow(df_cut_performance)`, the number of cut points (60 for infert's 248 rows; skip() at
  test-FUNCTIONS_TRAIN_TEST.R:516). The y axis says "Proportion Correct" for lines that are
  accuracy, precision and recall. Fix: count complete pairs; label the axis "Proportion"; then
  delete the skip() (your call).
- **Output** `recode_scale_dummy()`, line 451 (your call): with one factor the dummy columns carry
  only the mangled level: infert's education gives `X6.11yrs`, `X12..yrs`, `X0.5yrs`, not
  `education.0-5yrs`, while two or more factors give `f.A`, `g.x`. Fix: prefix the variable name
  in the one-factor branch too.
- **Docs** `result_confusion_performance()`, lines 139-145 and 150-163: the cut maximizes the mean
  of the four class-wise precision and recall values (Mean_proportion), not the proportion correct
  that `@return` names, and that mean is not plotted (melted at line 192, before it is added at
  line 193). `@details` says the caption shows the number of observations. Fix: say so in
  `@return` and `@details`, and plot Mean_proportion or name the criterion in the caption.
- **Docs** `confusion_matrix_percent()`, lines 573-574: `@title` and `@description` promise row
  and column percentages; the cells stay counts, with only a p column (precision) and p row
  (recall). The `@note` (lines 578-589) lists 11 binary measures the function doesn't return.
  Fix: title "Confusion matrix with sums, precision and recall"; move the `@note` to
  `plot_confusion_extended()` (your call).
- **Docs** `recode_scale_dummy()`, lines 413-414: `@return` doesn't say that factors with
  `categories` or more levels and logical columns are dropped (`l = c(TRUE, FALSE, TRUE, TRUE)`
  vanishes), and a constant numeric column becomes NaN (0/0 at line 458). `@param categories` says
  "must have" where the code needs fewer than `categories`. Fix: document the dropped columns (or
  keep them) and set constant columns to 0 or warn.
- **Docs** Help pages without a formula for what they compute (AGENTS.md asks for formula,
  `@return` and example): `result_confusion_performance()` (precision, recall, Mean_proportion),
  `confusion_matrix_percent()` (the p row, p column and accuracy), `recode_scale_dummy()`
  ((x - min) / (max - min)). Fix: add them.
- **Warning** `result_confusion_performance()`, lines 198-199: `geom_line(size = 1)` and
  `geom_vline(size = 1)` warn "Using `size` aesthetic for lines was deprecated in ggplot2 3.4.0"
  on every call, also inside `report_xgboost()` and `report_logistic()`. Fix: `linewidth = 1`.
- **Warning** `k_fold()`, `k_sample()`, lines 280-287 and 383-393: every call prints one line per
  fold with `cat()`, which `suppressMessages()` can't silence; the help pages don't say so. Fix:
  `message()`, or a `verbose = FALSE` argument (your call).
- **Code** `plot_confusion()`, line 672: `cmatrixp` is computed and never used, and with one class
  it is what makes the plot stop. `result_confusion_performance()`: the `confusion()` call on line
  184 is thrown away, `cmatrix` on line 195 is never used, and `theme(legend.title = ...)` on line
  206 is undone by `theme_bw()` on line 209. Fix: delete them (your call).

### [FUNCTIONS_UNIX_TIME.R](working_functions/FUNCTIONS_UNIX_TIME.R)

- **Calculation** `decompose_datetime()`, lines 57-59: MILLISECOND holds the digits after the
  decimal point as text: 15.05 s gives "05" (should be 50), 15.5 s gives "5" (500). @return
  doesn't name the column. Fix: `round((as.numeric(dt) %% 1) * 1000)`, or rename it
  FRACTION_SECOND (your call); document it.
- **Calculation** `convert_excel_unix_timestamp()`, lines 13-14: reads Excel dates in the 1900
  system (25569) but writes them in the 1904 system (24107), so the two results don't convert
  back to each other: Unix 0 gives 24107, not 25569 (skip at test-FUNCTIONS_UNIX_TIME.R:32). The
  help page says so. Fix: use 25569 in both, or add an argument for the date system (your call).
- **Failure** `decompose_datetime()`, line 58: the default `format = ""` goes to `as.POSIXct()`,
  so character input such as "2020-03-01 08:15:00" or "2026-01-15" becomes today's date with no
  time columns, and numeric input counts from today, not from `origin`: 1e9 gives 2058-09-01, not
  2001-09-09 (skip at test-FUNCTIONS_UNIX_TIME.R:102). No warning. Fix: pass `format` only when
  `nzchar(format)`; add a test with an ISO date-time.
- **Failure** `decompose_datetime()`, line 58: a Date is turned into midnight UTC and then shown
  in `tz`: `as.Date("2026-01-15")` with `tz = "America/New_York"` gives 2026-01-14 19:00, and
  with `tz = "Europe/Athens"` adds the time 02:00. Fix: for Date input use
  `as.POSIXct(format(x), tz = tz)`.
- **Failure** `decompose_datetime()`, lines 59-66: the parts come from `as.character()` of each
  value, which leaves out 00:00:00 and fractions of a second when a value has none, so a vector
  that mixes them is split into misaligned columns, with a recycling warning: midnight next to
  13:45:30 gives HOUR "2020" (skip at test-FUNCTIONS_UNIX_TIME.R:111); 13:45:16 next to
  13:45:15.5 gives MILLISECOND "2020". Fix: take the parts with `format(dt, "%Y")` and so on.
- **Failure** `decompose_datetime()`, lines 61-65: missing values become blank strings, so
  FULL_DATE is "-  -  " (skip at test-FUNCTIONS_UNIX_TIME.R:127). Fix: give NA parts.
- **Failure** `decompose_datetime()`, line 81: the hour comes from `as.character(dt)`, which has
  no time at midnight, so DAY_PERIOD is NA for every Date, as the help example
  `decompose_datetime(x = d1, extended = TRUE)` shows (skip at test-FUNCTIONS_UNIX_TIME.R:170).
  Fix: `as.integer(format(dt, "%H"))`.
- **Docs** `decompose_datetime()`, lines 21-30: MONTH and WEEKDAY follow the LC_TIME locale (in
  el_GR: "Ιανουαρίου", "Πέμπτη") while QUARTER and DAY_PERIOD stay English; every column is text
  (MONTH_NUMERIC is "01"); `format` does nothing for Date input, yet the examples at lines 48-55
  pass it with Dates. Fix: say so in @return and @param format; drop `format` from those
  examples.
- **Docs** `convert_excel_unix_timestamp()`: the help page gives no formula (AGENTS.md asks for
  one). Fix: add `\deqn{u = (e - 25569) \times 86400}` and the formula of the other direction.
- **Code** `decompose_datetime()`, lines 58-59: `na.rm = TRUE` is passed to `as.POSIXct()`, which
  ignores it, and the pattern lists "." twice. Fix: delete both (your call).

### [GLM_ANOVA.R](working_functions/GLM_ANOVA.R)

- **Calculation** `report_factorial_anova()`, line 1089: for within and mixed designs
  `sjstats::anova_stats()` uses the last stratum's residual as the error of every term. Help
  example data, dv DV2, within W1 and W2: W1 partial.etasq .008 vs .013
  (`effectsize::eta_squared()`), cohens.f .091 vs .117; W2 .017 vs .042. Mixed design (DV1, W1
  within, B1 between): B1 .703 vs .808 (`afex::aov_ez()`). Residuals rows get effect sizes and
  power too (id Residuals: partial.etasq .319, power 1.000; .999 on the GLM_ANOVA article). Fix:
  take the effect sizes from ez's own table (run it with `detailed = TRUE`), which pairs each
  effect with its stratum's error: pes = SSn / (SSn + SSd), f = sqrt(pes / (1 - pes)), power with
  ncp = f^2 (DFn + DFd + 1), as sjstats does; drop the Residuals and (Intercept) rows.
- **Calculation** `compute_one_way_test()`, lines 406-408 (also 109-111 and 241-244 in
  `compute_kruskal_wallis_test()` and `compute_friedman_test()`): `all.vars()` drops
  transformations. `log(mpg) ~ factor(cyl)` gives F 39.698 (raw mpg); `oneway.test()` on log(mpg)
  gives F 39.312, p 5.52e-09. `mpg ~ interaction(cyl, am)` tests cyl alone: Kruskal H 25.75, df 2,
  while `kruskal.test()` gives H 26.18, df 5, p 8.2e-05. The formula column still shows the
  formula as given. Fix: build the data with `stats::model.frame()`, or `stop()` on function
  calls in the formula.
- **Calculation** `compute_one_way_test()`, lines 443-445: Welch's power uses lambda = f^2 N with
  f from Welch's F and df, which is F df1 N / df_error; with Welch's small df_error this
  overstates it. Three groups of 5, 8 and 12 with SDs 1, 3, 0.5 (`set.seed(1)`): F 8.24, df 2
  and 8.08, p .011, power .9997 (lambda 51.0); lambda = F df1 = 16.5 gives .855. With no effect,
  samples with .04 < p < .06 get mean power .965 (Welch) against .645 (Fisher). Fix: lambda =
  `statistic * df_effect` for Welch, or leave power out of the Welch row (your call).
- **Calculation** `compute_kruskal_wallis_test()`, lines 131-140, and `compute_friedman_test()`,
  lines 270-272: the percentile bootstrap intervals of epsilonsq and kendall_w never include 0,
  since the statistic can't be negative (rstatix's percentile intervals do the same). With no
  effect (3 groups of 15; 12 blocks of 4) the lower limit was above 0 in 200 of 200 samples,
  while p < .05 in 4% and 5.5%. One sample: p .49, epsilonsq .032, CI [.002, .240];
  `effectsize::rank_epsilon_squared()` gives [0, 1]. Fix: a one-sided interval as effectsize
  gives, or a sentence on the help pages (your call).
- **Calculation** `report_factorial_anova()`, `within_covariates`: the data are averaged per
  participant and cell (line 1035) before ez, so each participant's covariate slope is fit on 9
  cell means that carry the IV1 effect. In the GLM_ANOVA article (r4), covariates unrelated to
  DV1 (r = .000 and .012) cut the IV1 SS from 500.7 to 296.7 and raise its error SS from 17.9 to
  52.0; ez on the raw rows gives 476.6. The help page describes the method but not this. Fix: a
  pooled within-cell slope, or a warning on the help page (your call).
- **Failure** `compute_friedman_test()`, `compute_kruskal_wallis_test()`,
  `compute_one_way_test()`, `report_oneway()`, lines 109-111, 242-247, 406-408, 631-633: a
  tibble fails with "cannot xtfrm data frames". `readxl::read_excel()` returns tibbles. Fix:
  `df <- as.data.frame(df)` first, or take columns with `df[[name]]`.
- **Failure** `compute_posthoc()`, lines 1575-1580: `tapply()` uses the raw x and y, not the
  complete cases of line 1575. One NA in bp_before (df_blood_pressure, by agegrp) makes every
  Tukey t and p NA, df 117; right: df 116, p .370, 4.7e-05, .0054. An unused factor level fails
  ("length of 'dimnames' [1] not equal to array extent"). Fix: `cc <- complete.cases(x, y)`,
  `x <- droplevels(factor(x[cc]))`, `y <- y[cc]`, use them in every `tapply()`, and drop the
  "Missing values are not removed" paragraph of the help page (lines 1536-1538).
- **Failure** `report_oneway()`, lines 670-671: when every combination is skipped,
  `df_fisher$bonferroni_p <- adjustment` fails with "replacement has 1 row, data has 0"
  (`cbind(mtcars, id = 1:32)`, dv = 1, iv = 12). Fix: if `nrow(df_fisher) == 0`, stop with a
  clear message.
- **Failure** `compute_one_way_test()`, line 420: with `var.equal = TRUE` a group of one gives
  ss_error, F and p NA (0 * NA). y = 1,2,3 | 4,6,7 | 9,10 | 12: `aov()` gives F 25.31, p .00189.
  `report_oneway()` filters such groups. Fix: `ss_error <- sum((y - ave(y, g))^2)`, or stop when
  any n < 2.
- **Failure** `report_oneway()`, line 635: `formula(paste0(cors, "~", factors))` breaks on names
  that are not syntactic. A dv named "blood pressure" stops with "unexpected symbol"; "bp-before"
  stops with "undefined columns selected". `compute_one_way_test()` itself takes
  `` `bp-before` ~ age `` (F 22.79). Fix: `stats::reformulate(paste0("`", factors, "`"),
  response = as.name(cors))` or backticks in the pasted text.
- **Failure** `report_factorial_anova()`, lines 1058-1075: the ez call is pasted as text with
  bare names, so a dv "DV-1" stops with '"DV" is not a variable in the data frame provided', and
  a factor "W 1" with "unexpected numeric constant". Fix: rename the columns with `make.names()`
  before ez and back in the tables, or stop with a clear message.
- **Failure** `compute_aov_es()`, line 1440: with an aliased term, Type II and III tables have
  rows with Df 0 and NA sums of squares, so `ss_total` is NA and etasq, omegasq and epsilonsq are
  NA for every term. `aov(mpg ~ cyl + cyl2 + am)` with cyl2 a copy of cyl, `ss = "II"`: am etasq
  NA, partial_etasq .122. Type I drops the aliased term and works. Fix: drop the Df 0 rows
  first, or `sum(..., na.rm = TRUE)`.
- **Failure** `compute_kruskal_wallis_test()`, lines 119-123, and `compute_one_way_test()`, line
  409: one group gives H 0, df 0, p 1 (Kruskal) and F NaN with a `qf()` "NaNs produced" warning
  (one-way); `kruskal.test()` and `oneway.test()` stop ("all observations are in the same group",
  "not enough groups"). Fix: `if (k < 2) stop("need at least two groups")`.
- **Output** `report_factorial_anova()`, line 982: the default `white.adjust = TRUE` removes ges
  in within and mixed designs too (and SSn, SSd in between designs), so `observed` has no effect
  then. The help page says so. With `white.adjust = FALSE` ges matches `afex::aov_ez()` (mixed
  design, observed B1: W1 .402, B1 .600). Fix: pass `white.adjust = TRUE` to ez only when every
  factor is between-subjects, so that within and mixed designs keep ges (your call).
- **Output** `report_oneway()`, line 639: Levene uses `center = mean`. Exponential data, equal
  variances, 3 x 20: false alarms .18 (mean Levene), .04 (median). The help page and the sheet
  note warn about it. Fix: `center = median`, and update the notes at lines 527-530, 615 and
  742 (your call).
- **Output** `report_oneway()`, lines 761-790: p cells are red at p < .05, but significant uses
  the Bonferroni cut-off. mtcars dv mpg, disp, iv gear, carb (cut-off .0125): Fisher disp ~ carb
  p .0257 is red with significant FALSE. The help page and the column notes say so. Fix:
  `critical = list(p = paste0("<", adjustment))`, or shade the significant column (your call).
- **Output** `report_oneway()`, lines 662-663 (`compute_posthoc()`, lines 1587-1588 and
  1599-1600): Tukey and Games-Howell sheets give |t| with no direction and no mean difference
  (30-45:60+ t 4.63, matches `TukeyHSD()`). The help page and the t note say so. Fix: add diff
  and signed t, and name the direction ("60+ - 30-45") (your call).
- **Output** `report_factorial_anova()`, line 1078: Levene's test (median-centered, one test over
  all cells) is copied to every row of the ANOVA table. The help page and the column notes say
  so. Fix: show it once (your call).
- **Output** `report_manova()`, line 1247: the column `Group` holds model terms ((Intercept),
  cyl, am, cyl:am, Residuals). The help page and the sheet note say so. Fix: rename it `term`
  (your call).
- **Docs** `report_manova()`, examples, lines 1233-1245: `model_between` has one predictor, not
  two and their interaction: the formula drops the second `round(rnorm(24), 0)` as a copy of the
  first. The data have no `set.seed()`, so the output changes on every run, and `model_mixed` has
  only between-subjects factors (npk's N, P and K). Fix: two named factors in a data frame, a
  seed, and a name such as `model_factorial`, as the GLM_ANOVA article has.
- **Docs** `report_oneway()`, lines 690-697 and `@param` lines 487-488: `plot_means` and
  `plot_diagnostics` say they write the plots to a PDF file; with `file = NULL` there is no file
  and the result has no plots. The plots are printed on the current device in any case, since
  `plot_oneway()` and `plot_oneway_diagnostics()` always print (mtcars, dv = 1, iv = 9:10: 4
  pages, with or without `file`). Fix: say that the PDFs need `file` and that the plots are also
  printed.
- **Docs** `report_factorial_anova()`, lines 875-877: the help page doesn't say that the post hoc
  tests of within-subjects factors use the pooled error of their stratum and so assume
  sphericity (help data, DV1, W1 within, B1 between: W1 SE .151, df 66; `afex` multivariate:
  SE .149-.154, df 33), that comparisons across strata use Satterthwaite df (98.7), or that the
  "descriptives" sheet describes the participant-cell means, not the raw rows (W1 = A: SD 0.997;
  raw rows 1.296). Fix: one sentence each.
- **Docs** Help pages without a formula for what they compute (AGENTS.md asks for one; all
  have `@return` and examples): `report_oneway()` (Levene's and Bartlett's statistics) and
  `report_factorial_anova()` (the effect sizes of omnibus_effect_size, Mauchly's W and the
  Greenhouse-Geisser and Huynh-Feldt epsilons). Fix: add them to the details.
- **Warning** `report_factorial_anova()`: every factorial call prints emmeans' "NOTE: Results may
  be misleading due to involvement in interactions" once per main effect (line 1100), and
  between designs ez's "Coefficient covariances computed by hccm()". The help examples r1, r3
  and r4 (lines 949-974) pass `within_full` equal to `within`, so ez also warns "Collapsing data
  to cell means first using variables supplied to within_full"; without it the results are
  identical. Fix: drop `within_full` from those examples; wrap the emmeans call in
  `suppressMessages()` (your call).
- **Code** `report_factorial_anova()`: `return_aov` (line 982) must be TRUE; FALSE stops with "no
  applicable method for 'anova' applied to an object of class NULL". Lines 1106-1110 are a
  commented-out diagnostic plot. Fix: drop the argument and pass `return_aov = TRUE` to ez;
  delete the comment (your call).
- **Not checked**: the Excel sheets beyond their names and the notes in the code (how the
  comments and colors look in Excel); the plots of `report_oneway()` beyond the page count and
  size of the PDFs (they come from GLM_ANOVA_PLOT.R); ez's covariate adjustment beyond the
  between-subjects case of the help page and the within case above.

### [GLM_ANOVA_PLOT.R](working_functions/GLM_ANOVA_PLOT.R)

- **Failure** `plot_interaction()`, line 322: a DV with fewer than two complete cases stops with
  "undefined columns selected" (mtcars with qsec all NA, dv = c(1, 7), iv = 8:9).
  `plot_oneway()` handles it (lines 154-157). Fix: keep only names in `names(plot_data_df)`, as
  `plot_oneway()` does.
- **Failure** `plot_oneway()`, line 83: a tibble gives no plot and prints `NULL`: `tempdata[, iv]`
  stays a one-column tibble, so `length(unique())` is 1 and every IV looks like one group
  (`plot_oneway(tibble::as_tibble(mtcars), dv = 1, iv = 9)`). `plot_oneway_diagnostics()` stops
  on a tibble with "cannot xtfrm data frames" (lines 375-377). `readxl::read_excel()` returns
  tibbles. Fix: `df <- as.data.frame(df)` at the start of all three functions.
- **Failure** all three functions: a column name with a space stops them with "unexpected
  symbol" (mtcars with `names(df)[9] <- "trans mission"`, dv = 1, iv = 9). `Rmisc::summarySE()`
  (lines 84, 228) and the formula of line 379 parse the names. Fix: work on `make.names()`
  copies and put the original names back in the labels; backticks in line 379.
- **Failure** `plot_interaction()`, lines 291 and 296: with one IV (`iv = 9`) it warns "provided
  32 variables to replace 1 variables" and returns empty lists, without saying that it needs two
  IVs. Fix: `stop()` with a message when `length(iv) < 2`.
- **Output** `plot_oneway()` and `plot_oneway_diagnostics()`, lines 160 and 409: a pair that gives
  no plot (an IV with one level, a tibble) prints `NULL` in the console, from `print(NULL)`.
  Fix: print only the plots that are not `NULL` (your call).
- **Output** `plot_interaction()`, line 253: the legend drops IV2 levels longer than 25
  characters: colors map wrapped labels, but `breaks` lists unwrapped levels (IV2 levels "a very
  long level name that is longer than 25" and "short": the legend shows only "short"). Line 263
  passes the data column to `labs(color =)`. Fix (your call): `breaks = str_wrap(levels(...),
  width = 25)`, or wrap via `labels =`; set the legend title once with `name =`.
- **Output** `plot_interaction()`, lines 269, 274, 279: only the error bars are dodged
  (`position_dodge(0.1)`), so they sit beside their points (x 0.975/1.025 vs 1). Fix (your call):
  dodge `geom_point()` and `geom_line()` the same way, or drop the dodge.
- **Docs** `plot_oneway_diagnostics()`, lines 355-356: @return says "a named list of ggplot
  objects"; the elements are ggfortify `ggmultiplot` S4 objects (6 panels in `@plots`), and
  `NULL` for a pair with fewer than two groups of two. `plot_oneway()` and `plot_interaction()`
  don't say that such pairs give `NULL` either. Fix: say so in the three @return sections.
- **Docs** No formula: `plot_oneway()` and `plot_interaction()` don't give the formulas of their
  bars (se = sd / sqrt(N), ci = qt(0.975, N - 1) * se, from `Rmisc::summarySE()`), and
  `plot_oneway_diagnostics()` doesn't name its model, `lm(dv ~ factor(iv))`. All three have
  @return and examples. Fix: add them to @details.
- **Warning** `plot_oneway()` and `plot_interaction()`, lines 84 and 228: `Rmisc::summarySE()`
  warns "NaNs produced" for every pair with a cell of one observation (`qt(0.975, df = 0)`); sd,
  se and ci of that cell are NA and it has no error bar. `plot_oneway(mtcars, dv = 1, iv = 11)`
  (carb 6 and 8 have one car each) warns once, `plot_interaction(mtcars, dv = 1, iv = c(2, 10))`
  twice. Fix: `suppressWarnings()` around the call, and name the cells without a bar in the
  caption, as `plot_oneway_diagnostics()` does.
- **Code** Future plans: the three functions (lines 133-147, 300-315 and 394-405) set the plan to
  `sequential` afterwards instead of restoring the caller's, as `cdf()` and `cdff()` do (a
  caller's `plan(sequential, gc = TRUE)` comes back as `plan(sequential)`), and an error in a
  worker leaves the multisession plan running. They count workers with
  `parallel::detectCores()`, which ignores `options(mc.cores)`, and `parallel` is not in
  DESCRIPTION's Imports. The same holds for `plot_scatterplot()`
  ([GLM_LINEAR_REGRESSION.R](working_functions/GLM_LINEAR_REGRESSION.R), lines 146-159) and
  `simulate_cfa_fit()` ([GLM_SEM.R](working_functions/GLM_SEM.R), lines 451-463). Fix:
  `old_plan <- future::plan(...)`, `on.exit(future::plan(old_plan))`, and
  `parallelly::availableCores()`.
- **Code** `plot_oneway()`, line 159: `plots = invisible(plots)` inside `list()` does nothing.
  Fix: `plots = plots` (your call).
- **Not checked**: the parallel branches with more than one worker (they start
  `detectCores()` = 32 workers here); with one worker (`detectCores` mocked) they give the same
  summaries and captions as the sequential branch.

### [GLM_CORRELATION.R](working_functions/GLM_CORRELATION.R)

- **Calculation** `report_correlation(method = "kendall")`, line 168: `psych::corr.test()`
  computes the p values, CI and se of Kendall's tau with Pearson's formulas (its default
  `normal = TRUE`). mtcars mpg and qsec: p = .079, while `cor.test(method = "kendall")` gives
  .012; mpg and drat .0074 against .00024. tau = .315: CI [-.037, .598], se .173; Fieller et al.
  (1957) [.081, .516]. Fix: `corr.test(normal = FALSE)` for p, and CI
  `tanh(atanh(tau) +/- z * sqrt(.437 / (n - 4)))`, or leave out CI, se and t for Kendall.
- **Calculation** `report_correlation()`, line 179: with `y`, `p_lower_adjusted` shows unadjusted
  p values of other pairs under wrong labels. mtcars[, 1:3] vs [, 4:6]: "wt-hp" = 1.29e-10, the
  unadjusted p of mpg-wt (Holm 1.04e-09 in `result$p.adj`); "wt-drat" = 1.22e-07, unadjusted
  cyl-wt (Holm 6.09e-07). `symmetric_matrix()` relabels the rows. Fix: with `y`, use
  `data.frame(result$p.adj)`.
- **Failure** `report_correlation()`, lines 176-182: with `y`, every `*_lower` table keeps only
  the lower triangle of the x-by-y matrix. mtcars[, 1:3] vs [, 4:6]: `r_lower` shows 3 of the 9
  correlations of `cor(x, y)`; the ci table has all 9. The scatterplots show x-x pairs only.
  When x and y have different numbers of columns, the report stops with "length of 'dimnames'
  [1] not equal to array extent" in `symmetric_matrix()` (line 179). Fix: with `y`, keep the
  full matrices, and draw x-y scatterplots or none; then delete the `skip()` lines 287 and 296
  of test-GLM_CORRELATION.R, whose tests still fail.
- **Failure** `compute_power_r()`, line 80: `for (i in 10:n)` counts down when n < 10, so
  `n = 5` gives the sample sizes 10, 9, ..., 5. `@param n` ("number of observations") doesn't
  say that n is the largest sample size of the curve. Fix: stop when n < 10, or use
  `seq(min(10, n), n)`; say in `@param n` what n is.
- **Failure** `report_choric_serial()`, lines 256-267: an unknown `type`, such as
  "Polychoric", stops with "object 'result' not found". Fix:
  `type <- match.arg(type, c("tetrachoric", "polychoric", "polyserial", "biserial"))`.
- **Output** `report_correlation()`, line 167: `data.frame()` changes names with spaces, so
  "blood pressure" comes back as `blood.pressure` in every table and sheet. Fix:
  `data.frame(..., check.names = FALSE)`.
- **Output** `report_correlation()`, lines 198-204: every sheet gets the same red-yellow-green
  scale from its own minimum through median to maximum, with no legend. Red marks the most
  negative r on the r sheet, the weakest r² on r_squared, the smallest (most significant) p on
  p and p_adjusted, and the smallest n on N. Fix (your call): color r by |r| from a fixed scale,
  color p by a cut such as < .05, and leave t, N and SE plain.
- **Output** `report_correlation()`, lines 200-201: the p and p_adjusted sheets use
  `numFmt = "#0.00"`, so p = 1.29e-10 reads 0.00. With `y`, the CI sheet gets a duplicate `r.1`
  column from `result$ci.adj` (line 183). Fix (your call): `"0.000"` or `"0.00E+00"`; take only
  `lower.adj` and `upper.adj` from `ci.adj`.
- **Output** `compute_power_r()`, line 82: column `p` holds alpha (0.05 on every row; the help
  page says so); `compute_power_r_matrix()` (line 119) has no column that says which of
  min/max/mean/median a row belongs to. Fix (your call): rename it `sig_level`, add a
  `statistic` column.
- **Docs** `report_correlation()`, `@return` (line 149): it doesn't say what the columns of `ci`
  are (lower, r, upper, p, lower.adj, upper.adj), and `n_lower` is a single number `n` when all
  pairs have the same n, not a lower triangle (lines 170-174). Fix: list the `ci` columns and
  say when `n_lower` is one number.
- **Docs** `report_choric_serial()`, example at line 239: 10 random 0/1 rows make
  `psych::tetrachoric()` print "A cell entry of 0 was replaced with correct = 0.5" up to three
  times and warn "Matrix was not positive definite, smoothing was done". Fix:
  `generate_data(nrows = 200, ...)`, or use `psych::lsat6` as the article does.
- **Docs** Formulas: `compute_power_r()` and `compute_power_r_matrix()` (the arctanh
  approximation of `pwr::pwr.r.test()`), `report_correlation()` (t, se and the Fisher z CI) and
  `report_choric_serial()` give no formula for what they compute. Fix: add the formulas to
  `@details` with `\deqn{}`.
- **Code** `plot_corrplot()`, lines 46-49: `legend.position = "none"` hides the legend, so
  `legend.justification` and the whole `guides(fill = guide_colorbar(...))` do nothing.
  `report_correlation()`, line 192: `results <- list(scatterplot, correlation_result)` is never
  used. Lines 127-131, 214-216 and 293-296 are notes and old calls with no code behind them
  (partial and semi-partial correlation). Fix: delete them, or show the legend (your call).
- **Not checked**: how Excel itself draws the color scales (only the XML rules were read).

### [GLM_EFA.R](working_functions/GLM_EFA.R)

- **Calculation** `report_efa()`, lines 839-848: the score adequacy sheet uses psych's `model$R2`,
  which is too low for oblique rotations (oblimin, psych's default). bfi[1:15], 3 oblimin factors:
  correlation .80 .84 .78, where sqrt(diag(S'R^-1 S)) gives .891 .868 .883; minimum_correlation
  .28 .40 .23 should be .59 .51 .56. Varimax is right. Fix: `S <- unclass(model$Structure)`;
  `r2 <- diag(t(S) %*% psych::Pinv(model$r) %*% S)`, as psych does (`solve()` stops when a
  pairwise r is not positive definite), then sqrt(r2) and 2 * r2 - 1. Update
  test-GLM_EFA.R:376-377, which checks `model$R2`.
- **Calculation** `report_efa()`, lines 839-848: for `principal()` models the score adequacy sheet
  shows r2 below 1 and adequate FALSE (bfi[1:15], 3 oblimin components: correlation .89 .90 .87),
  but component scores are exact: diag(S'R^-1 S) = 1 1 1. Fix: the diag(S'R^-1 S) fix above gives
  1; or skip the sheet when `model$fm` is NULL.
- **Calculation** `compute_residual_stats()`, lines 328-334: with two matrices, RMSR and the count
  of large residuals use the full matrix, diagonal and both triangles, and the proportion divides
  by `nrow()`. mtcars[, 1:5], one factor: RMSR .1357 against psych's rms .0490; count 7 against 1;
  proportion 1.40 against .10. Fix: use `(model - data)[upper.tri(model)]` and `mean()`; delete
  the skip() at test-GLM_EFA.R:143, update lines 133-140, and drop "or covariance" from the help.
- **Calculation** `model_loadings()`, lines 273-281: loadings are rounded to 2 decimals before the
  cut. bfi[1:25], 5 varimax factors, cut = .30: C5 on MR2 is 0.296 and shows as 0.3, while
  `compute_item_checks()` calls it not salient. Through `compute_efa_cfa()` (cut = 0.001) every
  loading under 0.005 becomes NA (bfi[1:1000] E3 P2F1 is -0.0014 in psych). Fix: apply the cut
  to the unrounded values, then round; then delete the skip() at test-GLM_VALIDITY.R:314.
- **Calculation** `report_efa()`, lines 851 and 856: complete_cases and missing_percent use every
  column of `df`, not the items. `report_efa(model, df = psych::bfi)` for a bfi[, 1:15] model
  shows 2236 and 0.93%; the items have 2563 and 0.73%. Fix: use
  `df[, intersect(colnames(model$r), colnames(df)), drop = FALSE]`, or say `df` must hold only
  the items.
- **Calculation** `report_efa()`, line 782: `principal()` stores no `nh`, so with missing data
  harmonic_n and Bartlett's N are the row count. bfi[1:15]: 2800 and chi square 10631.24, where
  fa() gives 2762.26 and 10487.59. Fix: when `model$nh` is NULL,
  `np <- psych::pairwiseCount(df[, colnames(model$r)])`; `nh <- 1 / mean(1 / np)`.
- **Calculation** `report_efa()`, lines 782-785 and 857: a model fitted with `covar = TRUE` keeps
  the covariances in `model$r`, and `psych::KMO()` and `cortest.bartlett()` then correlate the
  columns of that matrix. mtcars[, 1:6], 2 factors: every MSA is 0.5 (0.83 on the correlations),
  Bartlett's chi square NaN (207.1), the determinant 1466749 (0.00064), the mean communality 2940;
  psych prints "matrix is not invertible". Fix: `stats::cov2cor(as.matrix(model$r))` for the
  tests, or stop on covariance models.
- **Calculation** `compute_factor_reliability()`, line 547: on a `principal()` model omega uses
  component loadings, which hold the unique variance too, so it comes out near 1. bfi C1-C5, one
  component: omega .9995, alpha .730, psych's omega total .731; four items correlated .3: exactly
  1. bfi[1:25], 5 varimax components: O .923 against alpha .608. `report_efa()` shows it in the
  reliability sheet. Fix: NA for models without `fm`, or omega from a one-factor `fa()`.
- **Failure** `compute_item_checks()`, lines 477-479: fails for every `psych::fa(fm = "ols")`
  model with "arguments imply differing number of rows: 0, 11" (mtcars, 2 factors), because psych
  leaves the factor columns of ols loadings unnamed, so `colnames(loadings)[primary]` is NULL.
  `report_efa()` stops on ols models for the same reason. pwf names the columns X1, X2, ....
  Fix: name unnamed columns `paste0("X", seq_len(ncol(loadings)))`; add a test.
- **Failure** `plot_loadings()`, line 107: `sort = TRUE` has no effect. After melt, `variable` is
  character, so the axis is alphabetical (A1 ... O5), not psych::fa.sort's N1 N2 N3 N5 N4 E2 ....
  Fix: `factor(loadings$variable, levels = rev(load$variable))`, and the same levels for variable
  and relation in the correlation heatmap.
- **Failure** `plot_loadings()`, lines 99-100: `data.frame(model$r, ...)` runs check.names, so the
  heatmap columns of items named "a-1", "a 2", "1a3" become a.1, a.2, X1a3 and are sorted by the
  changed names: the 1s leave the diagonal (1a3 is the first row and the last column). Fix:
  `check.names = FALSE`, and the same factor levels for relation and variable.
- **Failure** `plot_loadings()`, lines 95-98: `matrix_type = "all"` is not refused; the bars then
  stack each item's pattern and structure loading (mtcars[, 1:6], 2 factors: wt on MR1 is
  0.94 + 0.92 = 1.86) under the title "All Matrix". Fix: stop unless matrix_type is "pattern" or
  "structure".
- **Failure** `report_efa()`, line 931: with `cut = NULL` and a model without `n.obs` (a
  correlation matrix), `model_loadings(cut = NULL)` stops with "give cut", though the help says
  that the item checks then use .40. `cut = 0` runs. Fix: pass `if (is.null(cut)) 0 else cut`
  to `model_loadings()`, or say in @param that NULL needs a sample size.
- **Output** `compute_factor_reliability()`, line 547: omega is (sum |pattern loading|)^2 / 1'R1,
  not McDonald's omega total (the help says so), and it falls below alpha: bfi[1:25], 5 oblimin
  factors, E: .554 against alpha .762 and psych's omega total .764. The .70 flag of
  `report_efa()` (line 992) applies to it. Fix (your call):
  `psych::omega(R_items, nfactors = 1)$omega.tot` per factor.
- **Output** `report_efa()`, lines 925-929: `data.frame()` runs check.names, so item names with
  spaces become a.1, a.2 ... in the columns of `correlations` and of the r sheet, while its rows
  keep "a 1", "a 2". Fix (your call): `check.names = FALSE` in the three `data.frame()` calls.
- **Output** `report_efa()`, line 882: the parallel analysis title says "call set.seed() before
  report_efa() to repeat the results", but on Linux psych simulates with mclapply and set.seed()
  alone does not repeat them (mtcars, 2 factors: fa_random differs by up to about 0.1 between two
  runs with `set.seed(12345)`; identical with `RNGkind("L'Ecuyer-CMRG")` too). Fix (your call):
  add the RNGkind() note, as the help of `compute_parallel_analysis()` has it.
- **Docs** `compute_residual_stats()` has no formula for RMSR and the proportion of large
  residuals (the article has them), and `report_efa()` gives none for psych's TLI, which uses
  F/df: (M0 - Mm) / (M0 - 1/nm). Fix: add both formulas to @details.
- **Code** leftovers, which may be notes: in `plot_loadings()`,
  `ncolours`, `colfunc` and `palette_color_complementary` (lines 91-93) serve only the
  commented-out line 130, `names_order` (line 105) only the commented-out line 110, and
  `if (is.null(xlim))` (lines 111-113) never runs, because `xlim` is ggplot2's function. In
  `report_efa()`, `instruction_kmo` (lines 769-774) is not used. The loadings sheet puts the
  variance accounted labels in a column named `row.names.model.Vaccounted.` (line 933). Fix:
  delete the unused lines and give that column a plain name (your call).
- **Code** `report_efa()`, line 961, needs its `file.remove()`: its `saveWorkbook()` at line 1010
  has no `overwrite = TRUE`, and without the removal it stops with "File already exists!". Fix:
  `overwrite = TRUE` at line 1010, then the removal can go (your call).
- **Code** test-GLM_EFA.R: the colors and `base_size` of the heatmap of `plot_loadings()` are not
  tested (lines 224-231 test the bar plot only): the heatmap comes inside a `ggpubr::ggarrange()`
  object, which ggplot2 4.0 can't take apart. Fix: return the heatmap on its own too, and test it.
- **Not checked** the Excel conditional formatting as Excel draws it (no Excel here: the rules
  were read from the code), and the PDF of `report_efa()` beyond one model.

### [GLM_HLR.R](working_functions/GLM_HLR.R)

- **Failure** `report_hlr()`, line 31: `temp` keeps only the outcome, `factorlist` and the
  predictor, so the models can't find `random_effect` unless it is also in `factorlist`:
  sleepstudy with `factorlist = 2` stops ("object 'Subject' not found"). The skip() at
  test-GLM_HLR.R:72 still fails this way. Fix: add `which(names(df) == random_effect)` to the
  columns; then delete that skip().
- **Failure** `report_hlr()`, lines 36-39: formulas are built by pasting names, so an outcome named
  "reaction time" stops ("unexpected symbol"). Fix: wrap names in backticks, or
  `stats::reformulate()`.
- **Failure** `report_hlr()`, lines 41-43: an error in the `gls()` or the first two `lme()` fits
  stops the whole report and loses every outcome. Two outcomes, the second constant within each
  of 10 groups: "system is computationally singular"; the first alone works. Fix: fit each
  outcome inside `tryCatch()`, `message()` the error and go on.
- **Failure** `report_hlr()`, lines 51-52: when the random-slope model fails, its row is dropped
  with no message: 38 of 100 simulated data sets without random slopes (20 groups of 6) lost it.
  Fix: `message()` the outcome and the error.
- **Output** `report_hlr()`, line 60: the `call` column shows rwf's internal names, such as
  `nlme::gls(model = formula(fbaseline), data = temp, method = "ML")`. Fix (your call): drop it;
  `fixed` and `random` already give the models.
- **Code** `report_hlr()`: `counter` (lines 29, 33) and the commented-out progress bar (lines 28,
  34, 62) serve nothing; `anova_intercept_predictor` (line 46) and `anova_random_intercept_slope`
  (line 54) are never used; line 53 fits the random-slope model a second time (use `res`); `anova
  <- NULL` on line 26 serves nothing. Fix (your call): delete them.

### [GLM_IRT.R](working_functions/GLM_IRT.R)

- **Calculation** `report_irt()`, line 188: `residuals(model, type = "Q3")` without
  `rotate = "none"` pairs oblimin-rotated EAP scores with unrotated slopes in models with more
  than one factor. 10 unidimensional 2PL items, N 1000, fitted with 2 factors: Item_2-Item_3
  Q3 = 0.61, mean 0.60; by hand from unrotated scores (and `rotate = "none"`) -0.087, mean -0.094.
  One-factor models are right. Fix: add `rotate = "none"` and a 2-factor test.
- **Calculation** `plot_irt_onefactor()`, line 75: items are picked with `grep(i, model_names)`,
  so Item_1's information curve is the sum of Item_1 and Item_10 (0.50 against mirt's 0.34 at
  theta 0), and Q1's includes Q1a; names with regex characters can match anything. Fix:
  `which.items = match(i, model_names)`; then delete the skip at test-GLM_IRT.R:58.
- **Failure** `report_irt()`, line 187: a `multipleGroup()` model stops with "replacement has
  length zero", because `coef()` returns one list per group and `$items` is NULL. 10 items, two
  groups of 500. Fix: report each group (`coef(model)[[g]]$items`), or stop with a clear message
  that only single-group models are supported.
- **Failure** `report_irt()`, line 204: `call_to_string(model@Call)` passes a call, which
  `call_to_string()` can't read (see FUNCTIONS_STRINGS.R), so `model_call` is always the string
  "NULL"; `deparse(model@Call)` gives `mirt::mirt(data = d, model = 1, verbose = FALSE)`. Fix:
  `paste(deparse(model@Call), collapse = "")`, or let `call_to_string()` take calls.
- **Output** `report_irt()`, line 162: the Excel comment calls `d` "difficulty", but in
  `coef(IRTpars = FALSE)` it is the intercept: higher d = easier item; b = -d/a1. mirt::LSAT7:
  cor(proportion correct, d) = +.97. Fix (your call): d = "intercept (easiness); difficulty
  b = -d/a1", or add a b column from `coef(IRTpars = TRUE)`.
- **Output** `report_irt()`, line 165: the G2 sheet calls `model@Fit` G2 "PARSCALE's G^2", but it
  is the full-table likelihood ratio; PARSCALE's G2 is item fit. Its TLI, CFI and RMSEA get SEM
  cut-offs though the table is sparse: 12 items, N 1500 gives G2 1685, df 4071, p 1, RMSEA 0.
  Fix (your call): describe it as the LR G2 against the saturated pattern table, valid only for
  few items and large N; point to M2.
- **Output** `report_irt()`, lines 189-195: Q3 "min"/"max" come from the lower triangle, so each
  row and column covers only part of an item's pairs, and Item_1's row is NA. 10 items: Item_2's
  row max is -0.063 against a full max of -0.026. GLM_IRT.rmd line 125 calls them "each item's
  min/max residual correlation with any other item". Fix (your call): extremes on the full matrix
  with the diagonal NA, one min/max per item; update test-GLM_IRT.R lines 118-139.
- **Output** `report_irt()`, line 220: the M2 sheet title says "M2 ... when all data are
  dichotomous", but the sheet holds `M2*` and is written for polytomous data too. Fix (your call):
  "`M2*` (Cai & Hansen, 2013); equals M2 (Maydeu-Olivares & Joe, 2006) when all items are
  dichotomous. RMSEA_5 and RMSEA_95: 90% CI".
- **Output** `report_irt()`, lines 167-182: comment keys AICc, DIC and "SRMR(SRMSR)" match no
  column (the M2 column is SRMSR), and M2, p, RMSEA_5, RMSEA_95, HQ, logLik and the item fit
  columns (S_X2, df.S_X2, RMSEA.S_X2, p.S_X2) get no comment. The RMSEA key ("<0.07") also lands
  on the M2 sheet, whose RMSEA2 has its own cut-offs (.05 close, .089 adequate; Maydeu-Olivares &
  Joe, 2014). Fix (your call): key SRMSR; add keys for the missing columns; drop AICc and DIC.
- **Output** `report_irt()`, line 164, `compute_unidimensional_theta()` @param i (GLM_IRT_U.R,
  line 9) and GLM_IRT.rmd line 124: u is called "inattentiveness", but it is the upper asymptote;
  1 - u is the slip rate, so u = 1 means no inattention. Fix (your call): u = "upper asymptote
  (1 - u: probability of a slip)"; @param i "upper asymptote (1 = no inattention)".
- **Output** `report_irt()`, line 222: the Q3 color scale (`excel_matrix()`,
  FUNCTIONS_EXCEL.R line 195) runs red to green from min to max, so large positive Q3 (local
  dependence) is green. The title calls Q3 a test with cut-offs ".7 to .1"; under local
  independence Q3 is about -1/(k-1). Fix (your call): reverse the colors; title "Yen's Q3 residual
  correlations; values .2 above the mean Q3 suggest local dependence (Christensen et al., 2017)".
- **Output** `report_irt()`, line 185: the Coefficients sheet holds only `$items`, so the latent
  mean and variance are left out. For a Rasch model the variance is the scale (2.285 for 10
  items, N 1000); it shows only in Coefficients Oblimin, as row "12" with .id "cov". Fix (your
  call): add a GroupPars sheet from `coef(model, simplify = TRUE)[c("means", "cov")]`.
- **Output** `report_irt()`, lines 196 and 198: `itemfit()` and `M2()` with `na.rm = TRUE` use only
  complete rows, while the coefficients use all rows. 8 items, N 600, 8% NA: item fit and M2 use
  310 rows, and no sheet gives the N. Fix (your call): write the N in the sheet titles, or use
  `impute = 10` when the data have NAs.
- **Output** `plot_irt_onefactor()`, line 72: `names(data.frame(...))` changes item names, so
  "item 1" shows as "item.1" in the legend. Fix (your call): `colnames(model@Data$data)`.
- **Docs** `plot_irt_onefactor()`, line 4: the title "Return data for irt plots" is wrong: it
  returns a ggplot. The "total" facet puts test information and expected total score on one
  unlabeled y axis. A 2-factor model stops with mirt's "Theta does not have the correct number of
  dimensions"; @param model doesn't say one factor. Fix: title "Plot item and test information
  and expected scores"; separate facets or label the axes; say "unidimensional mirt model".
- **Docs** the help pages of `plot_irt_onefactor()` (test information as the sum of item
  information, expected score as the sum of expected item scores) and `report_irt()` (Q3 as the
  correlation of the residuals u - P(theta)) give no formula. Both have @return and examples.
  Fix: add the formulas.
- **Warning** `report_irt()`, lines 192-195: the Q3 column extremes of the last item have no
  values, so they get `Inf` and `-Inf` with 4 "no non-missing arguments" warnings per call (the
  built GLM_IRT page shows them). Lines 190-191 clean the row extremes; the columns are not.
  Fix: wrap them in `remove_nc(..., value = NA)` as well, or compute extremes on the full matrix.
- **Warning** `report_irt()`, line 198: `itemfit(model, na.rm = TRUE)` makes mirt print "Data does
  not contain missing values. Continuing normally" and "Sample size after row-wise response data
  removal: 500" on every call, even without NAs. Fix: pass `na.rm = TRUE` only when
  `anyNA(model@Data$data)`.
- **Warning** `report_irt()`, line 188: `residuals(type = "Q3")` prints mirt's "Q3 summary
  statistics" and the whole Q3 matrix on every call (10 lines for 5 items). Fix: add
  `verbose = FALSE`.
- **Code** `report_irt()`, line 184: `options(fit.indices = ...)` changes the user's session and
  is never restored; nothing reads it. Fix: remove the line.
- **Code** lines 229-280: a block of commented notes and mirt slot names (`irt_onefactor@Call`
  ...) with no code. Fix (your call): delete it.
- **Not checked**: the M2 cut-offs (Maydeu-Olivares & Joe, 2014) and Christensen et al. (2017)
  are cited from memory (no network here).

### [GLM_IRT_T.R](working_functions/GLM_IRT_T.R)

- **Calculation** `compute_ability()`, lines 537-553: with `plot = TRUE` the repeat loops multiply
  `product` and `product_map` by 10 until their maxima reach .1, and these scaled values are
  returned in `product` and `icc`. Help example, pattern c(1,0,1,0,1,0,1,0): max(product) is
  6.42e-4 with `plot = FALSE`, 0.642 with `plot = TRUE`; `icc$map` is multiplied by 1e4. The ML
  and MAP estimates are not affected. The compute_ability figure of the article shows the scaled
  curves. Fix: rescale copies for the plot only and return the unscaled values in both modes.
- **Failure** `increase_index()`, line 88: with `blocks = 1`, `for (i in 2:blocks)` runs for 2 and
  1, and `increase_index(1, 3)` gives three rows in place of one. Fix:
  `for (i in seq_len(blocks)[-1])`; then delete the skip() at test-GLM_IRT_T.R:123.
- **Failure** `rank3_to_triplets()`, lines 318-329: `result[cond, ]$item1 <- value` stops with
  "replacement has 1 row, data has 0" when a response pattern doesn't occur in the data (two
  rows, orderings 1-2-3 and 3-1-2). Fix: `result$item1[which(cond)] <- value` in all 12 lines;
  then delete the skip() at test-GLM_IRT_T.R:267.
- **Failure** `cfa_icc_index()`, lines 368-370: `nfactors = 1` loops over 2:1, so
  `cfa_icc_index(3, 1)` gives 1 2 3 4 5 6. `nitems / nfactors` is not checked either:
  `cfa_icc_index(nitems = 10, nfactors = 3)` returns 1, 4.33, 7.67, ... without a warning. Fix:
  `seq_len(nfactors)[-1]`, and `if (nitems %% nfactors != 0) stop("nitems must be a multiple of
  nfactors")`; then delete the skip() at test-GLM_IRT_T.R:303.
- **Failure** `compute_scores()`, line 603: a row with an NA gives `which()` = integer(0), and `c()`
  drops it, so later scores shift up a row. Help example, 4 rows, row 2 with one NA: 3 scores,
  those of rows 1, 3 and 4. Tied maxima add values (zero loadings, flat prior: 2 rows give 242).
  With `plot = TRUE` an NA stops at line 539. Fix: in `compute_ability()` sum the log-likelihood
  over non-missing comparisons and use `which.max()`; return NA when none is answered; fill
  `rep(NA_real_, nrow(mydata))` by index.
- **Failure** `compute_scores()`, line 602: `as.numeric()` turns factor columns into their codes,
  so 0/1 factors are scored as 1/2: rows all 0 and all 1 of the help example give 0.4 and 1.4 in
  place of -0.8 and 0.4. `compute_ability()` accepts any code (all 2s gives 1.4). Fix: convert
  with `as.numeric(as.character())` and stop when a response is not 0, 1 or NA.
- **Failure** `compute_ability()`, lines 530-535 and 538-553: the likelihood is a plain product,
  so in long tests it underflows to 0 at every grid point. 1,500 comparisons: `ability_ml` and
  `ability_map` hold all 121 grid values (600 comparisons still work, max 2.7e-193); with
  `plot = TRUE` the loop `product * 10` never ends. Fix: work with the sum of log-likelihoods and
  subtract its maximum before `exp()`.
- **Failure** `compute_icc_thurstonian()`, line 480: the loop takes `gamma[i]` and `psi[i]` without
  a length check. The help example's 12 gammas and psis with its 8 lambdas give 8 curves with the
  wrong thresholds for curves 3-8 (curve 3: 0.886 against 0.326 at eta 0), and no error.
  `compute_ability()` and `compute_scores()` pass it on. Fix:
  `stopifnot(length(gamma) == length(lambda), length(psi) == length(lambda))`.
- **Failure** `rank_to_binary()`, line 171: an NA becomes an answer: row (NA, 1, 2) gives i12 = 0,
  i13 = 0, and 1, 1 with `reverse = FALSE`. Text columns compare as strings: (10, 9, 1) as text
  gives i12 = 0, as numbers 1. Factor columns warn "'>' not meaningful for factors" and give all
  0. Fix: set NA when either value is NA; stop unless the columns are numeric.
- **Failure** `rank_df_to_binary()`, lines 202-204: `blocks <- length(mydata) / items` is not
  checked, so 4 columns with `items = 3` give the 3 comparisons of the first block and column 4 is
  dropped without a warning. Fix: stop when `ncol(mydata) %% items != 0`.
- **Failure** `compute_solve()`, line 947: the test `M[pivot, i] == 0` catches only exact zeros.
  For `matrix(seq(.1, .9, .1), 3)`, `solve()` stops ("exactly singular"), but `compute_solve()`
  returns an "inverse" with entries up to 2.4e16. @details (line 902) says it stops.
  `score_tirt_pattern()` inverts Psi with it. Fix: stop when
  `abs(M[pivot, i]) < n * .Machine$double.eps * max(abs(a))`.
- **Failure** `compute_solve()`, lines 962-963: `M[, (n + 1):ncol(M)]` drops dimensions, so a 1 x 1
  `a` gives 0.25 in place of a 1 x 1 matrix and `b` 1 x 2 gives a vector; line 963 also turns a
  one-column matrix `b` into a vector, while @return promises a matrix. Fix: `drop = FALSE`, and
  drop only when `b` was a vector; then delete the skip() at test-GLM_IRT_T.R:496.
- **Failure** `score_tirt()`, lines 1060-1071: patterns are aligned to `lambda` by name, but `tau`,
  `theta_diag` and `nu` are used by position even when named (`score_tirt_pattern()` lines
  836-837). A reversed named `tau` changes the scores by up to 0.56, with no warning. lavInspect()
  output comes in lambda's order, so only vectors the user builds are at risk. Fix: reorder named
  vectors with `[rownames(lambda)]`, and stop if a name is missing.
- **Failure** `score_tirt()`, line 1080: with one trait, `apply()` returns a vector, `t()` makes it
  1 x n, and `colnames(scores) <-` stops ("length of 'dimnames' [2] not equal to array extent").
  Fix: build the result with `do.call(rbind, lapply(...))`, then set the dimnames.
- **Failure** `score_tirt_pattern()`, line 839: Psi is not checked. A Psi that is not positive
  definite (correlations -.88, -.98, .38; smallest eigenvalue -0.14) makes the prior unbounded,
  and the scores of the thurstonianIRT triplets data come out near 1e153 with no warning.
  @param Psi says "positive definite". Fix: stop when `chol(Psi)` fails.
- **Failure** `extract_tirt_params()`, lines 724-751: a `family = "gaussian"` fit has no `tau`, so
  `tau` comes back as 12 NA (names NA) without a warning, and `score_tirt()` then stops with
  "initial value in 'vmmin' is not finite"; the scorer is probit only. On a multigroup fit,
  `lavInspect()` gives one list per group, and every element comes back NULL or empty. Fix: stop
  when `est$tau` is NULL or `est` has groups; say "binary, single-group fits" in the help.
- **Failure** `check_heywood()`, lines 1198 and 1209: an NA `est.std` (a latent variance fixed or
  estimated below 0) gives NA in the logical index, so the tables get rows of NA. `f ~~ -0.3*f`
  with 4 loadings: 4 all-NA rows under "STANDARDIZED LOADINGS > 1" and "4 extreme standardized
  loading(s)", with no names. Fix: `which(abs(std$est.std) > 1)`, and list NA standardized values
  as "could not be standardized".
- **Output** `rank_df_to_binary()`, line 205: the columns of every block after the first are named
  i12.1, i13.1, i23.1, ..., so they don't say which items they compare (6 items: i12.1 is i4 vs
  i5). Fix (your call): name them with the item numbers of the data, as `name_triplet_pairs()`
  does.
- **Output** `check_heywood()`, line 1203: the header "STANDARDIZED LOADINGS > 1" also lists
  loadings below -1 (`abs(est.std) > 1`). Fix (your call): print "OUTSIDE [-1, 1]".
- **Docs** `score_tirt_pattern()`, line 822: the help example uses `as.numeric(triplets[1, ])`, in
  the data's column order (i1i2 i1i3 i2i3 ...), while `lambda` rows are in another order (i1i2
  i1i3 i4i5 ...). It gives (-0.26, 0.09, -0.66); the aligned pattern and `score_tirt()` row 1 give
  (0.30, -1.21, 0.14). Fix: `triplets[1, rownames(pars$lambda)]`, and reorder named patterns
  inside the function.
- **Docs** `compute_ability()`, line 495 (also `compute_scores()` line 571, `icc_cfa()` line 388,
  `compute_icc_thurstonian()` line 449): the "single dimension" score drops the -lambda_k * eta_b
  term of the other trait in each pair, so it holds the other traits at 0, and it treats the
  comparisons of a block as independent. 8 triplets, 500 people, true parameters: against
  `score_tirt()` r = .97, largest difference 0.89, RMSE to the true traits .81 against .75. Fix:
  say it in @details of the four functions, point to `score_tirt()` and add the formula.
- **Docs** `icc_cfa()`, `compute_icc_thurstonian()`, `compute_ability()`, line 392: gamma, lambda
  and psi are per comparison, not per item. psi is the pair variance psi_i^2 + psi_k^2 (the help
  example's psi give item variance 1); thurstonianIRT's psi is an SD. lambda must be -lambda_k
  when the scored item is second in the pair. Fix: reword @param psi, lambda and gamma this way,
  and @return "one column per comparison".
- **Docs** `compute_ability()`, line 535: when the likelihood is monotone, `ability_ml` is the end
  of the grid. Pattern c(1,1,0,0,1,1,1,1) gives 6 on seq(-6, 6, .1) and 10 on seq(-10, 10, .1).
  The help doesn't say estimates are grid values. Fix: return NA (or +-Inf with a warning) at a
  grid end; say in @param eta and @return that estimates are grid values.
- **Docs** `score_tirt_pattern()`, `score_tirt()`, lines 782-785: the likelihood uses only
  diag(Theta) and ignores the residual covariances of pairs in a block (largest 1.43). Scores
  match `predict(fit, local_independence = TRUE)` within 0.0003, but differ from default
  `predict()` by up to 0.24. The comment at line 657 says it reproduces `predict()`. Fix: state
  local independence in @details and the comment.
- **Docs** `score_tirt_pattern()`, line 758: "binary / ordinal" is wrong; the likelihood is
  Bernoulli 0/1. Other codes give scores with no warning: person 1 coded 1/2 gives (5.59, -4.89,
  -4.98) against (0.30, -1.21, 0.14) coded 0/1. Fix: say "binary (0/1)" and stop when a response
  is not 0, 1 or NA.
- **Docs** `extract_tirt_params()`, line 685: the help says `Lambda` (lines 667-685, comment at
  661), but the function returns `lambda` (line 751), so `pars$Lambda` is NULL. Fix: write
  `lambda` everywhere.
- **Docs** `response_dimension()`, line 338: `dimensions` is the size of each group, not the number
  of dimensions. For blocks of 4 the call needs 6. Elements past the last full group are dropped:
  `response_dimension(1:10, 3, c(1, 2))` gives 1 2 4 5 7 8. Fix: @param dimensions "number of
  elements in each group, such as comparisons per block (3 for triplets, 6 for blocks of 4)";
  @param items "positions to pick within each group"; say the length must be a multiple.
- **Docs** `check_heywood()`, line 1187: check 2 tests `~*~` rows, which in lavaan are scaling
  factors (i1i2 ~*~ i1i2 = 0.40), not residual variances (i1i2 ~~ i1i2 = 2.43). They can't be
  negative, so the check never fires; check 1 already covers these. @details lines 1135-1136 are
  wrong too. The "# Programmatic use" example (line 1165) repeats `verbose = TRUE`. Fix: remove
  check 2 or relabel it, fix @details, and use `verbose = FALSE` in that example.
- **Docs** `compute_solve()`, lines 916-930: the examples check the solution with `%%` (modulo).
  `A %% x` gives [0.2 0.2; 0.4 0]; `A %*% x` gives b. Fix: write `\%*\%` in the roxygen.
- **Docs** `compute_map()`, line 611: the title "Simulate prior distribution" is wrong: nothing is
  simulated; it returns normal prior weights on a grid. Fix: title "Compute normal prior weights
  on a grid".
- **Docs** `score_tirt()`, lines 1039-1046: the example builds `triplets_long` a second time,
  identical to the first and never used. Fix: delete these lines.
- **Docs** help pages without a formula for what they compute (all have @return and an example):
  `icc_cfa()`, `compute_icc_thurstonian()`, `compute_ability()`, `compute_scores()`,
  `compute_map()`, `score_tirt_pattern()` (@details gives it in words), `score_tirt()`. Fix: add
  P = pnorm((lambda * eta - gamma) / sqrt(psi)), the grid likelihood and posterior, the
  normalized normal weights, and the log posterior that `score_tirt_pattern()` maximizes.
- **Code** `name_triplet_pairs()`, line 286: `return(character(0))` never runs, because both kinds
  of input are cut to a multiple of 3 first. Fix (your call): delete lines 285-287.
- **Code** `score_tirt_pattern()`, line 858: `hessian = TRUE` makes `optim()` compute a Hessian
  for every person that is never used. Commented-out code: `get_mplus_thu_3t()` (lines 627-654),
  `# iPsi<-solve(Psi)` (line 838) and `tirt_diagnose()` (lines 1083-1104). Fix (your call): drop
  `hessian = TRUE` and delete the commented-out code.
- **Not checked**: how the plots of `plot_icc_thurstonian()` and `compute_ability(plot = TRUE)`
  look (drawn on a null device only); `extract_tirt_params()` on Mplus or Stan fits.

### [GLM_IRT_U.R](working_functions/GLM_IRT_U.R)

- **Calculation** `compute_unidimensional_ability()`, lines 137-166: Newton-Raphson takes full
  steps, and for the 3PL the second derivative of the log-likelihood can be positive, so it
  walks away from the maximum and stops at a limit of `lim_theta`, which looks like a valid
  estimate. 15 simulated 3PL items (seed 3): 37 of 192 patterns end more than .02 from the
  maximum, for example -6 where the maximum is at 1.31; with the 2PL none of 183. Fix: Fisher
  scoring (expected information) with step halving, or `optimize()` over `lim_theta`.
- **Calculation** `compute_unidimensional_ability()`, lines 156-164: perfect and zero scores have
  no finite estimate and get the limits of `lim_theta` with a = 1, but not always. The loop stops
  after 9 steps, so 3 items with a = 2 give ±3.86 in place of ±6. With a = 300 the probabilities
  underflow, the step is NaN, and the loop stops at its start value 0 (or 1 with
  `lim_theta = c(1, 2)`). Fix: return the limits for all-0 and all-1 patterns up front; then
  delete the skip at test-GLM_IRT_U.R:167.
- **Calculation** `compute_unidimensional_ability()`, line 159: the loop breaks on |delta| < 1e-4
  before applying the step, so the result lags by up to 1e-4. Example 1 says "SHOULD RETURN
  0.48402574" and returns 0.4840150; example 3 says 0.0860506 (the `optimize()` value) and
  returns 0.0861454. Fix: apply the step, then test, or correct the documented values.
- **Failure** `compute_unidimensional_ability()`, lines 133-145: only `g = NULL` is expanded. With
  `g = .2` and 12 items `g[i]` is NA for i > 1; an unanswered item (`u` with an NA) or an `a`
  shorter than `u` does the same. All stop at line 159 with "missing value where TRUE/FALSE
  needed". Fix: `g <- if (is.null(g)) rep(0, length(u)) else rep_len(g, length(u))`, check the
  lengths of a and b, and drop items whose response is NA.
- **Docs** `compute_info_1pl()`, `compute_info_2pl()`, `compute_info_3pl()`, lines 196-264: they
  use D = 1 (equal to `mirt::iteminfo()`), while `compute_unidimensional_theta()` and
  `compute_unidimensional_ability()` default to d = 1.702. 2PL a = 1.5, b = 1 at theta 1: 0.5625,
  against 1.63 with D = 1.702 (SE 1.33 against 0.78). No help page says so. Fix: add `d = 1`, or
  state the metric in @param a.
- **Docs** `compute_info_1pl()`, `compute_info_2pl()`, `compute_info_3pl()`,
  `compute_se_theta()`, lines 193, 221, 224, 227, 256, 276: examples call one item's information
  "# test information". Fix: "# item information", or sum items for test information.
- **Docs** `compute_unidimensional_theta()` line 10 and `compute_unidimensional_ability()` line 98:
  @param d names 1.749 and 1.702 without sources. 1.702 makes the logistic closest to the normal
  ogive in the largest difference (Haley, 1952); 1.749 minimizes the Kullback-Leibler divergence
  (Savalei, 2006; numerically 1.7488). Fix: name both, with the references.
- **Docs** the help pages of `compute_unidimensional_theta()` (the 4PL formula),
  `compute_unidimensional_ability()` (the log-likelihood and the Newton-Raphson step),
  `compute_info_1pl()`, `compute_info_2pl()` and `compute_info_3pl()` give no formula;
  `compute_se_theta()` gives it in words. All have @return and examples. Fix: add the formulas
  (GLM_IRT_U.rmd has them).
- **Code** `compute_unidimensional_theta()`, line 86: `denom[denom == 0] <- 1e-22` never runs,
  because `1 + exp(x)` is at least 1. `compute_unidimensional_ability()`, line 124:
  `computations` is never used; lines 146-152 are the commented-out code that filled it. Fix (your
  call): delete them.
- **Not checked**: the Savalei (2006) reference is cited from memory (no network here); the 1.7488
  was computed.

### [GLM_LDA.R](working_functions/GLM_LDA.R)

- **Failure** `report_lda()`, line 31: `stats::get_all_vars(model$call, ...)` fails on
  `MASS::lda(x = , grouping = )` ('could not find function "lda"') and on a transformed response
  such as `factor(Species) ~ .` ("object 'Species' not found"). Fix: `observed <-
  factor(stats::model.response(stats::model.frame(model)), levels = model$lev)`; for x/grouping
  fits, use `model$call$grouping`.
- **Output** `report_lda()`, line 24: the column SDV holds the singular values (iris: 48.64,
  4.58), not SDs; the help and the cell comment now say so, but the proportion of trace (.9912,
  .0088) is still missing. Fix (your call): rename it singular_value and add
  `model$svd^2 / sum(model$svd^2)`.
- **Output** `report_lda()`, line 29: `toString(deparse(call))` joins the lines of a long call
  with ", ", so `lda(Species ~ Sepal.Length + ... + Petal.Width, data = iris, prior = ...)` shows
  as "...+Petal.Length+,Petal.Width,...". Removing all spaces also changes strings in the call.
  Fix: `paste(deparse(model$call), collapse = "")`.
- **Code** lines 48-64: two "NOTES" banners hold commented-out notes. Fix (your call): delete.

### [GLM_LINEAR_REGRESSION.R](working_functions/GLM_LINEAR_REGRESSION.R)

- **Failure** `plot_scatterplot()`, lines 146-155: on a machine with one core, `1 * 4` is below
  the number of plots, so the parallel branch runs with `multisession` and 1 worker, which future
  runs in the main session; each `pdf(NULL)` (line 154) stays open. One `simulate_cfa_fit()` call
  (42 plots) leaves 43 devices open; the second call, and the `simulate_cfa_fit()` help example,
  stop with "too many open devices". It also prints "Parallel processing with 1 workers for 42
  plots". Fix: use the parallel branch only with 2 or more workers, and close the device in the
  worker (`on.exit(grDevices::dev.off())`).
- **Failure** `report_regression()`, line 327: the coefficient table takes `summary(model)[[4]]`,
  which is the weights for a weighted `lm`. `lm(mpg ~ wt + qsec, weights = cyl)` stops
  ("differing number of rows: 32, 3"); `lm(mpg ~ wt, weights = cyl)` silently gives a 33-row table
  of residuals and recycled CIs. An aliased coefficient stops it too ("3, 4"): `confint()` keeps the
  NA row. Fix: `coef(summary(model))`, and drop NA rows of `confint()`.
- **Failure** `report_regression()`, line 294: the VIF sheet disappears without a message for any
  model with a factor or an interaction. `car::vif(type = "predictor")` then returns a GVIF table,
  `1 / vif_result` fails inside `try(silent = TRUE)`. `lm(mpg ~ factor(cyl) + wt)` and
  `lm(mpg ~ qsec * hp)` give 0 rows; `car::vif()` works (GVIF 2.58 for cyl and wt). Fix: report
  GVIF, Df and GVIF^(1/(2*Df)) (compare with sqrt(10)), and `message()` when VIF fails.
- **Failure** `report_regression()`, line 290: fails for an `lm` fitted with
  `na.action = na.exclude` on data with NAs ("residuals include missing values" in
  `durbinWatsonTest`). Fix: if `inherits(model$na.action, "exclude")`, refit with
  `stats::update(model, na.action = stats::na.omit)`.
- **Failure** `report_regression()`, line 352: the Call sheet pastes the call element by element.
  `data = mtcars[mtcars$am == 1, ]` gives 4 rows starting "lm(mpg ~ wt,data=[)"; `subset = am == 1`
  and `weights` are lost (shows data=mtcars, though 13 of 32 rows were used). Fix:
  `paste(deparse(model$call), collapse = " ")`.
- **Failure** `plot_scatterplot()`, line 123: the y = 0 line is drawn when x spans 0, not y, so
  with x in [-2, 2] and y near 10 the y axis runs from -0.52 to 11 and squashes the points
  (9.3 to 10.5). Fix: test `tempdata[, 2]` on line 123.
- **Failure** `plot_scatterplot()`, lines 91-96: a constant predictor stops it with "missing
  value where TRUE/FALSE needed": the slope is NA, so `degrees > 180` is NA
  (`data.frame(x = rep(1, 10), y = 1:10)`). With `method = "loess"` it runs, but the caption still
  gives the equation and angle of a straight line that the plot doesn't draw (lines 97-105 check
  only `formula`). Fix: leave out the slope, equation and angle when the slope is NA or `method`
  is not `lm`.
- **Failure** `plot_scatterplot()`, lines 126-132: with `coord_equal = TRUE` the scale limits are
  the data range, so ggplot2 drops the parts of the line and band outside it. Six points
  (x = 1:6, y = 1, 5, 2, 6, 3, 6): 29 of 80 lower and 46 upper band ends are dropped. In the
  article's first figure (mpg, cyl) the line stops at mpg 28.5 of 33.9. Fix: pass the limits to
  `coord_equal(xlim = , ylim = )` in place of `scale_*_continuous(limits = )`.
- **Failure** `plot_scatterplot()`, line 143: pairs are named `x_y` through row names, so
  columns `a_b`, `c`, `a`, `b_c` give "a_b_c" twice and it stops ("duplicate 'row.names' are not
  allowed"). Fix: name the list with `make.unique()`, or use `paste(x, y, sep = " ~ ")`.
- **Output** `report_regression()`, line 331: for a model without an intercept `r_squared` is
  `summary.lm()`'s uncentered R2, and nothing says so: `lm(mpg ~ 0 + wt + qsec)` gives .979, while
  1 - RSS / sum((y - mean(y))^2) is .742. Its VIF table is also empty. Fix (your call): add a note
  to the r sheet and help page when the model has no intercept.
- **Output** `report_regression()`, line 331: the overall F(3, 28) = 47.15, p = 4.5e-11 of
  `lm(mpg ~ qsec + hp + wt)` is in no sheet nor `result$r`. Fix (your call): add the overall F,
  df and p to `result$r`.
- **Output** `report_regression()`, line 295: the VIF table has rows 1..k, no predictor names,
  because `car::vif(type = "predictor")` returns an unnamed vector. With 10 mtcars predictors,
  nothing shows that row 2 (VIF 21.6) is disp. Fix (your call): use `car::vif(model)`, or set the
  row names to the term labels.
- **Output** `report_regression()`, line 314: the Diagnostics column "effects" is
  `model$effects` (Q'y), not a per-case value: the intercept's -113.65 sits on the row Mazda RX4.
  Fix (your call): drop it from the diagnostics; return it on its own if wanted.
- **Output** `report_regression()`, line 433: standardized residuals beyond +-1.96 are still
  highlighted, though about 5% of cases fall there in a correct model (5.2% in a simulation,
  n = 1000); the help and the cell comment now say so. Fix (your call): highlight at +-3.29
  (Field et al., 2012).
- **Output** `report_regression()`, lines 267-268: the Durbin-Watson instruction has a line break
  and 24 spaces inside the string, so the log and the Excel title show
  "residuals.\n                        \nA value". Fix: join the two lines of the string.
- **Output** `report_regression()`, line 282: `deparse(model$terms)` gives two strings for a long
  formula, and the caption of the diagnostics plot shows only the first: "eval ~ female +
  minority + non_native + age + tenure_track +" in the vignettes' EXAMPLE_HIERARCHICAL_REGRESSION.
  Fix: `paste(deparse(model$terms), collapse = "")`.
- **Docs** `plot_scatterplot()`, line 27: `@param all_orders` doesn't say that it is ignored when
  `combinations` is given (line 137). Fix: say so.
- **Docs** `report_regression()`, lines 174 and 180: `@param model` reads "object ml" (an `lm`);
  `@param file` doesn't say that it writes file.log, file.xlsx and the PDF. Fix: reword.
- **Docs**: the help pages of `plot_scatterplot()` (Pearson r, R2, line equation, angle =
  atan(b) in degrees) and `report_regression()` (standardized b = b sd(x) / sd(y), tolerance,
  Durbin-Watson) give no formula. Both have `@return` and examples. Fix: add `@details` formulas.
- **Warning** `report_regression()`, line 294: every call with two or more predictors prints car's
  "VIFs computed for predictors" ("GVIFs computed for predictors" with a factor); a weighted model
  also warns "type = 'predictor' is available only for unweighted linear models", and a model
  without an intercept "No intercept: (G)VIFs may not be sensible". Fix: `suppressMessages()`
  around `car::vif()`, and check weights and intercept first.
- **Warning** `plot_scatterplot()`, line 113: `geom_rug(size = 0.1)` warns that ggplot2 wants
  `linewidth`. `report_correlation()` calls it too. Fix: `linewidth = 0.1`.
- **Warning** the parallel branch of `plot_scatterplot()` (line 154) leaves graphics devices open
  in the workers: future warns that the futures "added, removed, or modified devices". It also
  sets the plan to `sequential` afterwards (line 159) instead of restoring the caller's, counts
  workers with `parallel::detectCores()` (line 146), which ignores `options(mc.cores)`, and
  `parallel` is not in DESCRIPTION's Imports. Fix: `dev.off()` in the worker, `on.exit()` to
  restore the old plan, as `cdf()` does.
- **Code** `plot_scatterplot()`, lines 94-96: the `degrees > 180` branch never runs, since
  `atan()` lies in (-90, 90). `report_regression()`: `anova <- NULL` (line 254) and the
  commented-out Deviance sheet (line 400); lines 441-449 are commented-out polynomial regression
  notes. Fix (your call): delete them.
- **Not checked**: the parallel branch of `plot_scatterplot()` was read, not run (it starts one
  worker per core when there are more than 4 pairs per core, with no argument to turn it off).

### [GLM_LOGISTIC_REGRESSION.R](working_functions/GLM_LOGISTIC_REGRESSION.R)

- **Calculation** `report_logistic()`, lines 366 and 369: with a factor outcome,
  `as.numeric(model$model[, 1])` gives 1/2 against predicted 0/1, so every classification table
  is wrong. infert `case_f ~ age + parity + spontaneous`: a 3x3 Confusion Matrix, accuracy 0.66;
  the 0/1 outcome gives [138 35; 27 48], accuracy 0.75. The validation path fails the same way.
  Fix: `observed <- as.numeric(model$y)`; for validation data, take y with
  `stats::model.response(stats::model.frame(model$terms, validation_data))`, which keeps
  transformations such as `factor(case)` that `get_all_vars()` skips, and count every level but
  the first level of the training outcome as 1, as `glm()` does.
- **Calculation** `report_logistic()`, lines 300-301, 366 and 383: the Cox-Snell and Nagelkerke
  R2 use n = number of rows, and the classification counts rows, so frequency weights are lost.
  infert `case ~ spontaneous + induced` as 248 rows: .137/.190 (as DescTools), accuracy .68; as
  16 rows with `weights = n` (same coefficients): .898/.898, a 16-case table, accuracy .50. Fix:
  `n <- sum(model$prior.weights)` (or `DescTools::PseudoR2()`), and weight the tables.
- **Calculation** `output_compare_model_logistic()`, line 117: no check that both models use the
  same cases. infert with `spontaneous[1:30] = NA`, `case ~ age` (248) against
  `case ~ age + spontaneous` (218): X^2 = 104.97, df = 31, p = 5.7e-10; `anova()` stops. Fix: stop
  when `nobs(model1) != nobs(model2)`, or use `anova(model1, model2, test = "Chisq")`.
- **Calculation** `report_logistic()`, line 369: with `validation_data`, `get_all_vars()[, 1]`
  reads the raw variable, not the response. `I(mpg > 20) ~ wt` gives a 29x29 Confusion Matrix of
  mpg values. Fix: `model.response(model.frame(formula(model), validation_data))`, then 0/1.
- **Calculation** `report_logistic()`, line 375: with `validation_data`, the cut-off is tuned on
  the validation data itself, so the held-out results are optimistic. infert 124/124 split
  (`set.seed(1)`), four predictors: the training cut is .637, rwf's is .364; validation accuracy
  .685 against .742. Fix: choose the cut on the training data and apply it to the validation
  data.
- **Failure** `output_compare_model_logistic()`, lines 118-119: model1 must be the smaller nested
  model, and the help doesn't say so. Reversed order gives X^2 = -37.13, df = -2, p = NaN
  (`anova()`: 37.13, df 2, p = 8.65e-09). The help example compares the non-nested `case ~ age`
  and `case ~ education` (X^2 = -0.0008, p = 1). `1 - pchisq()` underflows to 0, also at line 291
  of `report_logistic()`. Fix: order the models or stop when df <= 0, use
  `pchisq(lower.tail = FALSE)`, and use a nested example.
- **Failure** `report_logistic()`, line 337: an aliased coefficient makes it stop ("differing
  number of rows: 3, 4"): `summary()` drops aliased terms, `exp(coef())` keeps them as NA. Fix:
  `"Odds Ratio" = exp(model_summary$coefficients[, "Estimate"])`.
- **Failure** `report_logistic()`, line 366: a `cbind(successes, failures)` outcome makes it stop
  ("all arguments must have the same length"). Fix: stop with a clear message for non-binary
  responses, or expand grouped data to cases.
- **Failure** `report_logistic()`, line 316: a model fitted with `na.action = na.exclude` makes it
  stop ("differing number of rows: 243, 248"): the residuals are padded to 248 rows. Fix: build
  scores from unpadded values, or pad `model$model` the same way.
- **Failure** `report_logistic()`, lines 176-263: the description now says it is meant for
  binomial logit models, but the examples still pass gaussian, poisson and quasi models, whose
  output is labeled "Odds Ratio" and logistic pseudo R2. With `file`, gaussian and quasi models
  stop ("undefined columns selected": the p column is `Pr(>|t|)`, line 404). For quasipoisson the
  model chi-square ignores the dispersion: InsectSprays `count ~ spray` 310.7, p = 0, where
  `anova(test = "F")` gives F = 41.2 (dispersion 1.51). Fix (your call): stop unless binomial
  with the logit link, and drop those examples.
- **Failure** `plot_logistic_model()`, line 66: a factor outcome (`"no"`/`"yes"`) is drawn on a
  discrete axis: `stat_smooth()` fits "no" (coded 1) as a flat line at the "no" row and fails for
  "yes" with only the warning "Failed to fit group 2 ... y values must be 0 <= y <= 1", so no
  logistic curve is drawn. Fix: turn the outcome into 0/1 (second level = 1) before `melt()`.
- **Output** `report_logistic()`, line 326: the dfbeta columns are unstandardized `dfbeta()` (max
  .340 against dfbetas .514 on infert `case ~ age + parity + spontaneous + induced`); the help
  now says the cut-off of 1 doesn't apply to them. Fix (your call): report `dfbetas()`.
- **Output** `report_logistic()`, lines 321 and 323: "residuals" are working residuals, not
  y - p, and "effects" is Q'y, not a per-case value (the help now says so). Fix (your call):
  rename to working_residuals or use response residuals, and drop effects.
- **Output** `report_logistic()`, lines 360 and 414: with a factor predictor `car::vif()` gives
  GVIF, so the VIF sheet has columns VIF.GVIF, VIF.Df and VIF.GVIF^(1/(2*Df)) under the title
  "VIFs over 10 are problematic"; for the last column the matching cut is sqrt(10) = 3.16. Fix:
  name the columns GVIF, Df, GVIF^(1/(2*Df)) and give both cut-offs in the title.
- **Docs** `report_logistic()`, line 135: `@param fast` says it "will not output individual
  scores and residuals", but it only skips the "scores residuals" sheet: `result$scores` is still
  computed and returned (248 rows), and without `file` it changes nothing. Fix: say so.
- **Docs** `plot_logistic_model()`, line 42: each curve is a separate one-predictor logistic
  regression drawn by `stat_smooth()`, not a fitted model of all predictors. Fix: say so.
- **Docs**: no formula on the help pages of `compute_y_logistic()` (1 / (1 + exp(-(a + b x)))),
  `output_compare_model_logistic()` (X^2 = D1 - D2, df = df1 - df2) and `report_logistic()`
  (McFadden, Cox-Snell and Nagelkerke R2). All have `@return` and examples. The examples of
  `compute_y_logistic()` (lines 29-31) pass the arguments by position. Fix: add `@details`
  formulas and name the arguments.
- **Warning** `plot_logistic_model()`, line 66: `stat_smooth()` has no `formula`, so ggplot2
  prints "using formula = 'y ~ x'". The help example's data (lines 52-58) separate the outcome
  completely, so `glm()` also warns "fitted probabilities numerically 0 or 1 occurred". Fix:
  `formula = y ~ x`; use example data that overlap.
- **Warning** `report_logistic()`, lines 310-313: `try()` is not silent and the check counts
  columns of `model$model`, which include `(weights)`: a weighted one-predictor model prints
  "Error in vif.default(model) : model contains fewer than 2 terms", and an aliased model "there
  are aliased coefficients". Fix: `length(attr(terms(model), "term.labels")) > 1` and
  `try(silent = TRUE)`.
- **Code** `report_logistic()`, line 282: `rstandard <- rstudent <- dfbeta <- dffits <- hatvalues
  <- NULL` serves nothing (calls skip non-functions); line 338 is a commented-out `confint()`;
  lines 421-498 are commented-out notes. Fix (your call): delete them.

### [GLM_MEANS.R](working_functions/GLM_MEANS.R)

- **Calculation** `compute_wilcoxon_effect_size()`, line 363, and its copy in `report_wtests()`,
  lines 540-544: Z comes from the p value of `wilcox.test()`, which keeps `exact = NULL`. Since R
  4.6.0 the test is exact for n < 50 with ties too, so r = |Z| / sqrt(N) is off and can exceed 1.
  y = 1:12 vs 101:112: both give r = 1.011, `rstatix::wilcox_effsize()` .849. Ties, 35 vs 40
  values of 1-5 (`set.seed(2)`): .0782 with either `correct`, rstatix .0786. Fix: call
  `wilcox.test(exact = FALSE, correct = FALSE)` for Z, and let `report_wtests()` call the fixed
  function.
- **Calculation** `report_ttests()`, line 289: the formula for `r` gives the point-biserial r only
  when `d` uses the n-weighted pooled SD, but `d` uses `sqrt((sd1^2 + sd2^2) / 2)` (line 264).
  With unequal groups `r` is off: 10 vs 40 cases (`set.seed(1)`, `rnorm(10)` vs
  `rnorm(40, .3, 2)`) give r = .108, while the correlation of the outcome with the group is .091.
  Fix: compute r from the pooled SD, or as `t / sqrt(t^2 + df)` from the Student t (.091), not
  from `ttest$statistic`, which is Welch's. Add the 10 vs 40 case to test-GLM_MEANS.R:181, which
  passes only because its groups are equal.
- **Calculation** `compute_wilcoxon_effect_size()`, line 362: with `Pair(x, y) ~ 1` or `y ~ 1`,
  `wilcox.test()` drops zero differences from Z, but n counts them. 20 pairs with 4 zero
  differences (`set.seed(4)`, see the repro): rwf .434 (Z 1.943 from 16 pairs over sqrt(20));
  rstatix (coin, Pratt) .382; Z over sqrt(16) .486. Fix: divide by the number of non-zero
  differences, or use coin's Pratt method (your call).
- **Failure** `report_ttests()`, `report_wtests()`, lines 246 and 518: both fail on a tibble with
  "cannot xtfrm data frames", because `tempdata[, independent]` stays a tibble. A numeric iv on a
  data.frame works. Fix: `df <- as.data.frame(df)` at the start, or use
  `tempdata[[independent]]`.
- **Failure** `report_ttests()`, `report_wtests()`, lines 254 and 526: column names with spaces
  ("blood pressure", "age group") fail with "unexpected symbol" in the pasted formula. Fix: put
  the names in backticks, or use `stats::reformulate()`.
- **Failure** `report_ttests()`, `report_wtests()`, lines 256-257 and 528-529: one pair that the
  test can't run stops the whole report, and no row comes back for the valid pairs. Groups of
  10, 12 and 1: "not enough 'y' observations" (Bartlett's "at least 2 observations" in
  `report_wtests()`); two constant groups next to a third: "data are essentially constant"; an
  iv with one level: "n < m" from `combn()` (lines 248 and 520). Fix: skip such pairs with a
  message, or `tryCatch()` and write NA; stop with a clear message for one level.
- **Failure** `compute_wilcoxon_effect_size()`, line 353: `subset` in `...` stops it with "..1
  used in an incorrect context", and n (line 362) would ignore it anyway. `mtcars`,
  `mpg ~ am, subset = cyl != 6`: error; rstatix on the subset .594. Fix: subset `data` before
  the call, or say in `@param ...` that `subset` and `na.action` are not supported.
- **Output** `compute_cohens_d()`, `report_ttests()`, `report_wtests()`, lines 61, 264, 536: the
  column `sd_pooled` is `sqrt((sd1^2 + sd2^2) / 2)`, not the pooled SD, so d is d_av; the help
  pages and Excel comments say so, but the column is still named `sd_pooled`.
  `report_ttests(df_insurance, dv = 7, iv = 4)`, children 0/2/3 vs 5: rwf .401/.661/.720,
  pooled d .302/.503/.558. Fix (your call): use the n-weighted pooled SD (also fixes r), or
  rename the columns (sd_average, d_av).
- **Output** `report_wtests()`, lines 554-555: the exact test gives CI_l and CI_u its own level
  (98.1% on 30 vs 45 values with ties, `set.seed(3)`), and neither the level nor the
  Hodges-Lehmann estimate (-3) is in the table; only the help page says so. Fix (your call): add
  `estimate` and `conf_level` columns.
- **Output** `report_ttests()`, `report_wtests()`, lines 300-302 and 575-577: `bonferroni_p`
  holds the adjusted alpha 0.05 / k (0.00833 on every row of iris, 6 rows), not
  `p.adjust(p, "bonferroni")` (Sepal.Width versicolor-virginica: .0109). Fix (your call): rename
  it `bonferroni_alpha`, or add a `p_bonferroni` column.
- **Docs** `compute_cohens_d()`, `compute_wilcoxon_effect_size()`, lines 15-17 and 318-320:
  `@param formula` says paired tests are not supported, "as with" the formula methods of
  `t.test()` and `wilcox.test()`, but both take `Pair(x, y) ~ 1` in current R.
  `compute_wilcoxon_effect_size(Pair(x, y) ~ 1)` and `(y ~ 1)` work;
  `compute_cohens_d(Pair(mpg, qsec) ~ 1, mtcars)` stops with "subscript out of bounds". Fix:
  document the one-sample and paired formulas of `compute_wilcoxon_effect_size()`; make
  `compute_cohens_d()` stop with a clear message.
- **Docs** `report_wtests()`, example at line 474: passes `var.equal = TRUE`, which
  `wilcox.test()` ignores without a word (the table is identical without it). Fix: drop it, or
  pass `exact = FALSE`.
- **Docs** Formulas: `report_ttests()` gives no formula for `r` (line 110 says "derived from d
  using the function formula"); `compute_cohens_d()`, `compute_wilcoxon_effect_size()` and the
  `sd_pooled` and `d` rows give theirs as plain text, not in `@details` with `\deqn{}`. Fix: add
  `\deqn{r = d / \sqrt{d^2 + (n_1 + n_2 - 2)(1/n_1 + 1/n_2)}}` and move the others to
  `@details`.
- **Code** commented-out code in `report_ttests()` (lines 240, 244, 247, 255, 266-268, 299) and
  `report_wtests()` (lines 512, 516, 519, 527, 539, 574): an old progress bar, old calls and a
  Hedges' g formula. Fix: delete them (your call).
- **Not checked**: the Wilcoxon CI bounds under the R 4.6 exact test with ties (only their level
  was checked): no reference implementation of the conditional exact CI is installed.

### [GLM_RELIABILITY.R](working_functions/GLM_RELIABILITY.R)

- **Calculation** `compute_mean_sd_alpha()`, lines 269-270: with `divisor`,
  `rowSums(na.rm = TRUE)` counts missing answers as 0 and an all-NA row as a score of 0. 6x3 data,
  one all-NA row, `divisor = 1`: Mean 10.5, SD 5.21 against 12.6 and 0.89 on complete cases. This
  branch also names the column "Mean", while `@return` says MEAN (skip at
  test-GLM_RELIABILITY.R:140). Fix: `rowMeans(df, na.rm = TRUE) * ncol(df) / divisor`, name the
  column MEAN, and delete the skip.
- **Calculation** `extract_components()`, line 622: `vc_percent` uses `abs(VC)`, so negative
  variance estimates count as positive "Explained variance (%)". 3 times x 3 items x 8 persons,
  `set.seed(1)`, person effect plus noise: time -0.027 shows as 1.57%, and person as 39.5% (41.6%
  with negatives set to 0). Fix: `pmax(VC, 0) / sum(pmax(VC, 0), na.rm = TRUE) * 100`; keep VC
  signed in the table and say so.
- **Calculation** `report_alpha()`, line 447: without both `mini` and `maxi`,
  `psych::reverse.code()` reverses each item on its own observed range: a 1-5 item seen only from
  1 to 4 gets mean 2.27 instead of 3.27, and the scale mean is 2.795 instead of 3.128. `mini = 1`
  alone gives the same result. The help page says so. Fix (your call): warn when `reverse` is
  given without both `mini` and `maxi`.
- **Calculation** `report_alpha()`, lines 450-454: when `eigen()` fails (a constant item), the
  eigenvalues stay NA and `length(NA[NA > 1])` gives kaiser_criterion = 1; the `try()` also
  prints "infinite or missing values in 'x'". Fix: `try(..., silent = TRUE)` and
  `if (anyNA(eigenvalues)) NA else sum(eigenvalues > 1)`.
- **Calculation** `compute_raw_alpha()`, line 176: k is `length(df)`, which is n * k for a matrix.
  bfi C1-C4, first 200 rows, complete cases: .180 on the data frame and on `psych::alpha()`, .136
  on `as.matrix()`. `compute_alpha_diagnostics()` (lines 215-224) stops on a matrix with
  "incompatible dimensions". Fix: `ncol(df)` and `colnames()`, or `as.data.frame()` at the top.
- **Calculation** `plot_mtmm()`, lines 69-70: trait and method are split at the first dot. With
  keys t.1, t.2, t.3 every trait becomes "t", and all 15 off-diagonal cells of 3 traits x 2
  methods are "validity" instead of 3/6/6. The plot is silently wrong. Fix: keep trait and method
  in a lookup table built in the loop instead of parsing the column names (splitting at the last
  dot breaks method names with a dot).
- **Calculation** `plot_mtmm()`, lines 52-56: `subject` is not used to pair the methods, though
  `@param subject` says so; scores are paired by row position within each method. Two methods,
  same data plus noise: a.m1 with a.m2 is .984 with rows in id order, -.063 with the m2 rows
  shuffled; a subject missing in one method stops it ("replacement has 50 rows, data has 99").
  Skip at test-GLM_RELIABILITY.R:445 (.07 against .63). Fix: one data frame of scores per method
  with the subject column, `merge()` them by subject; delete the skip.
- **Failure** `report_alpha()`, lines 493-504: when an item has more than 10 different answers,
  `psych::alpha()` gives no response frequencies and the function stops with "arguments imply
  differing number of rows: 1, 3, 0". Items scored 0-10 fail; 1-10 works. Passing psych's
  `max = 20` doesn't help, because `max` partly matches `maxi`. Fix: add `result$response.freq`
  only when it is not NULL; name psych's `max` in the help page.
- **Failure** `report_alpha()`, line 520: when no scale has 2 or more items, `result` is never
  made and the function stops with "object 'result' not found" (`key = list(a = "A1", b = "C1")`).
  Fix: stop with a clear message before the loop, or keep a has_boot flag.
- **Failure** `report_alpha()`, line 446: a `reverse` whose names don't match the scale names is
  ignored without a word. With `key = NULL` the scale is named "dimension", so
  `reverse = list(c(-1, 1, 1, 1, 1))` reverses nothing: bfi A1-A5 (first 200 rows, complete
  cases) give alpha .457 instead of .715. Fix: stop when `names(reverse)` don't cover
  `names(key)`, or accept an unnamed list of the same length as `key`.
- **Failure** `report_alpha()` and `compute_raw_alpha()`: factor or character items stop with
  messages that don't say why ("non-numeric argument to binary operator" from psych;
  "is.numeric(x) || is.logical(x) is not TRUE"). Fix: check that the items are numeric and stop
  with a clear message.
- **Failure** `plot_mtmm()`, lines 52-56: a tibble stops it with "replacement has 0 items, need
  200", because `df[, subject]` and `df[, method]` stay tibbles. Fix: `df <- as.data.frame(df)`
  at the top.
- **Failure** `key_to_cfa_model()`, lines 130-133: a factor name with a space gives syntax lavaan
  rejects ("f 2 =~ x3+x4"), and `gsub(",", "")` deletes commas inside item names ("a,b" becomes
  "ab"). Fix: build each line with `paste0(i, " =~ ", paste(key[[i]], collapse = " + "))` and
  join with "\n"; stop on names that are not syntactic, or quote them.
- **Output** `report_alpha()`, lines 493-504: answer categories that one scale never uses but
  another does are NA (blank in Excel), not 0. Help example: f2 shows NA for the answers 1 and 9,
  which no item of f2 got. Fix (your call): set the NA proportions of the frequency columns to 0.
- **Output** `report_alpha()`, lines 437-443: the progress bar runs one scale ahead: `counter`
  starts at 1 and is raised before the first update, so it sends 2 to n + 1 with max n. With 2
  scales the bar shows 100% before the second; with one scale (the default) it stays at 0%. Fix:
  start `counter` at 0.
- **Output** `extract_components()`, line 632: the axis reads "Explained variance (%)", but the
  bars are each component's share of the total variance, Residuals included. Fix (your call):
  "Share of variance (%)".
- **Docs** `report_alpha()`: `@return` doesn't say that the `ase` column of `result_boot` is
  psych's Q, not a standard error (help example: .186 to .250 against .015 in `result_total`; the
  Excel comment at line 542 says so). Fix: say so in `@return`, or rename the column there.
- **Docs** `extract_components()`: on unbalanced data mixlm's expected mean squares use the mean
  group size, not the n0 of the ANOVA estimator. One-way, 10 persons with 2-8 answers,
  `set.seed(5)`: person VC 2.015 (mean n 4.4) against 2.061 (n0 4.30) and 1.927 from
  `lme4::lmer()`. Fix: say in `@details` that the components are mixlm's ANOVA estimates and that
  they are approximate on unbalanced data.
- **Docs** the help pages of `compute_mean_sd_alpha()` (mean and SD of the row means, or of the
  row sums / divisor) and `extract_components()` (vc_percent) give no formula. Fix: add them in
  `@details`.
- **Code** `compute_raw_alpha()`, line 173: `diagonal` is not used; lines 167-172 are a
  commented-out tetrachoric branch, and line 134 of `key_to_cfa_model()` a commented-out
  `make.names()`. In `report_alpha()`, the comment keys `alpha_drop` and `scores` (lines 411 and
  417) match no column. Fix (your call): delete them.
- **Not checked** how the `plot_mtmm()` and `extract_components()` plots look and the Excel colors
  of `report_alpha()` beyond what the tests check: no one viewed the images or the workbook.

### [GLM_SEM.R](working_functions/GLM_SEM.R)

- **Failure** `report_cfa()`, line 360: a CFA fitted from `sample.cov` and `sample.nobs` stops at
  `lavaan::predict()` ("sample statistics were used for fitting and newdata is empty"), so nothing
  is returned. Fix: compute the scores only when `model@Data@data.type == "full"`; otherwise use
  an empty data frame and skip the Scores sheet.
- **Failure** `simulate_cfa_fit()`, lines 459-460: one fit that does not converge stops the whole
  simulation: `lavaan::inspect(fit, "fit")` errors ("fit measures not available if model did not
  converge") and future_lapply passes it up. `F =~ 0.15*X1 + 0.15*X2 + 0.15*X3`, n = 50: 8 of 40
  fits fail. The error also leaves the plan at multisession with all cores (line 451, no
  `on.exit()`). Fix: wrap the fit in tryCatch; when it fails or `lavInspect(fit, "converged")` is
  FALSE, return NA indices and a converged column; restore the plan with `on.exit()`.
- **Failure** `plot_cfa_gg()`, lines 123-127: `what = "eq"` stops for a model without labels
  ("replacement has 0 rows, data has 9"): `parameterEstimates()` then has no label column, and
  `ifelse()` on NULL gives `logical(0)`. `plot_cfa()` catches it with a "Skipping" message and
  returns 6 of the 9 plots. Fix: `lab <- edge_df$label; if (is.null(lab)) lab <- ""`; then delete
  the skips at test-GLM_SEM.R:83 and 169 and rewrite GLM_SEM.rmd lines 70 and 91 ("It needs a
  model with labeled parameters", "`fit` gives 6 diagrams").
- **Failure** `plot_cfa_gg()`, lines 106 and 137-138: only loadings and factor covariances are
  drawn. Regressions (`~`) and residual covariances of items are left out without a word: for
  `textual ~ visual` (std .44) and `x1 ~~ x4` (.17) on HolzingerSwineford1939 the plot has no
  arrow for either. Fix: draw `~` rows as arrows and observed `~~` rows as arcs, or say in
  @description that only `=~` and factor `~~` are drawn.
- **Failure** `plot_cfa_gg()`, lines 106-134: with a multigroup fit every edge is drawn once per
  group at the same place, so group 2's labels cover group 1's. HS, `group = "school"`: 18 labels
  for 9 loadings; visual-x1 shows .887 and .677 on top of each other. Fix: add a `group` argument
  (default 1) and filter `pe$group`, or stop with a message for multigroup fits.
- **Output** `report_cfa()`, lines 360-364: the Scores sheet renames the items X1..Xp and numbers
  rows 1..n. After listwise deletion (10 NAs in 100 cases) row 3 holds case 4, and every row after
  is shifted; with groups the items are V1..V9 and rows are stacked by group. The @return says
  so. Fix (your call): name columns with `lavaan::lavNames(model, "ov")` and add a case column
  from `lavInspect(model, "case.idx")`.
- **Output** `report_cfa()`, line 359: the Sample_Covariance sheet has columns X1..X5 and no item
  names; two groups sit side by side unlabeled (9 x 18, X1..X9, X1.1..X9.1); with
  `missing = "ML"` it is not the H1 matrix lavaan fits (ITEM1 variance 2.484 against 2.453). The
  @return says so. Fix (your call): use `lavaan::lavInspect(model, "sampstat")` and its `$cov`
  per group, with item names.
- **Output** `report_cfa()`, line 358: `free.remove = FALSE` lists the 21 free parameters of the HS
  model among the modification indices (75 rows against lavaan's 54), with mi below 1e-10,
  |sepc.all| up to 1 and decision "(i)". GLM_SEM.rmd line 127 shows them too, under "the largest
  values are the parameters most likely to improve fit if freed". Fix (your call): lavaan's
  default `free.remove = TRUE`.
- **Output** `report_cfa()`, lines 390-397: every sheet uses numFmt "#0.00", so the HS chi-square
  p = 8.5e-09 and rmsea.pvalue .00066 show as 0.00, RMSEA .092 as 0.09 and npar as 21.00. The
  stored values are exact. Fix (your call): numFmt "0.000", or a p value format for the pvalue
  columns.
- **Output** `plot_cfa_gg()`, line 149: in "eq" mode the factor covariance arcs get empty labels
  (HS model with labels a and b: the visual-textual arc shows "" for est 0.42), while loadings
  fall back to the estimate. Fix (your call): the same `ifelse(is.na(label) | label == "", ...)`
  fallback as lines 123-127.
- **Warning** `report_cfa()`, lines 342-354: `lavaan::inspect()` gets `add.class`, `add.labels`,
  `drop.list.single.group` and `list.by.group`, which lavaan 0.7.4 reports as unknown: 16
  warnings per single-group call, 32 in the help example. Fix: `lavaan::lavInspect()`, which takes
  them.
- **Warning** `plot_cfa_gg()`, line 236: the em dash (`\u2014`) in the title can't be drawn by
  `pdf()`, so printing on a pdf device (the default device of Rscript) gives one "conversion
  failure ... substituted for —" warning per plot: 6 per `report_cfa()` call on the HS model.
  Fix: use " - ".
- **Warning** `plot_cfa_gg()`, lines 181 and 258: `geom_label(label.size = 0)` is deprecated
  since ggplot2 3.5.0 (`linewidth`). ggplot2 4.0.5 warns only when called from the global
  environment or tests, not from rwf. Fix: `linewidth = 0`.
- **Warning** `simulate_cfa_fit()`, lines 451 and 463: it sets the plan to sequential afterwards
  instead of restoring the caller's (a `multisession` plan with 2 workers is sequential after the
  call), and counts workers with `parallel::detectCores()`, which ignores `options(mc.cores)`.
  `parallel` is not in DESCRIPTION's Imports. Fix: `old <- future::plan(...)`,
  `on.exit(future::plan(old), add = TRUE)`, and `parallelly::availableCores()`.
- **Code** `report_cfa()`, line 341: `options(fit = ...)` has no effect: lavaan never reads it, the
  sheet holds all 50 `fitMeasures()`, AGFI, AICc and CAIC are not lavaan names, and the option
  stays set in the user's session. Fix: drop the line, then delete the skip at
  test-GLM_SEM.R:271; for a short list use `lavaan::fitMeasures(model, c("chisq", "df", ...))`.
- **Code** lines 15-16 and 324: the imports `lavaan::lavNames`, `ggplot2::annotate`,
  `ggplot2::scale_x_continuous`, `ggplot2::scale_y_continuous` and `stats::predict` are not used
  (the code calls `lavaan::predict()`; the other files that use these take all of ggplot2). Fix
  (your call): drop them from the @importFrom lines.
- **Not checked**: `simulate_cfa_fit()` with real workers: it starts one per core (32 here), so it
  ran only with `parallel::detectCores()` mocked to 1; the article's simulation chunk (100 fits)
  was not run.

### [GLM_VALIDITY.R](working_functions/GLM_VALIDITY.R)

- **Calculation** `compute_efa_cfa()`, line 263: lavaan fixes the first loading to +1, so when a
  dimension's first item is reverse keyed, the CFA loadings and scores are reversed. bfi[1:1000]:
  cor(cfa_scores, reverse-scored mean) is -0.969 for A and -0.995 for E; the used_items_cfa_score
  sheet gives A-C -0.30 where the mean scores give +0.29. The help example shows it too. Fix: in
  the lavaan syntax only, put a forward item first (key = -1 is forward); say in @details that
  the EFA sign is psych's choice.
- **Failure** `compute_efa_cfa()`, lines 263-265: item names with spaces make every CFA fail
  ("a name that contains spaces must be quoted", then "Skipping the CFA of Q"); all CFA columns
  are NA and cfa_scores has 0 columns, while the EFA runs. Fix: fit on a copy with
  `make.names(unique = TRUE)` names and map them back before the merges, then document it.
- **Failure** `compute_efa_cfa()`, lines 389 and 462: numeric dimension codes are used as column
  positions. Codes 2 and 3 stop with "new columns would leave holes after existing columns";
  codes 1 and 2 give columns named V1 and V2. Fix:
  `dimensions$dimension <- as.character(dimensions$dimension)` after line 143.
- **Output** `compute_efa_cfa()`, lines 283-295: Model 5 is reported as valid when the solution is
  improper; the RI_s comment warns, but nothing flags it. bfi[1:1000] A: RI variance -2.71
  (post.check FALSE), standardized_RI up to 1.60, RI_s all NA, yet CFI .990 is shown as
  ordinary. The RI variance is in no output. Fix (your call): check
  `lavInspect(model_ri, "post.check")` and flag or blank Model 5; report the RI variance.
- **Output** `compute_efa_cfa()`, line 352: the CFA_RI_Coefficients sheet has the merge-suffix
  columns ri.x (unstandardized, always 1) and ri.y (standardized), explained only in comments
  (line 502). Fix (your call): name them ri and ri_std at lines 342 and 345, like lambda and
  lambda_std, and update the comments.
- **Output** `compute_efa_cfa()`, lines 473 and 506: the used_items_item_correlation sheet has the
  columns Var1 and Var2, the default names of `reshape2::melt()`, and a first column of melt's row
  numbers (130, 162, 18 ...), which mean nothing. Fix (your call):
  `varnames = c("var1", "var2")`, as `plot_corrplot()` and `plot_mtmm()` do, and
  `row.names(mtrc) <- NULL`; pwf (`_lower_triangle_long()`) and test-GLM_VALIDITY.R:440 follow.
- **Code** `compute_efa_cfa()`, lines 360-362: the theta and intercept of Model 5 are merged into
  `u_cfa_ri` and then dropped by the column selection at line 422. Line 482 removes the workbook,
  though `saveWorkbook(overwrite = TRUE)` at line 513 replaces it anyway. Fix (your call): delete
  them.
- **Not checked** the Excel colors as Excel draws them (no Excel here), and `compute_efa_cfa()`
  on the whole of df_ocean (only its help example on 2000 rows was run, to save time).

### [ML_NLP.R](working_functions/ML_NLP.R)

- **Calculation** `stat_word_char()`, line 157: spelling and word counts run after `clear_text()`
  lowercases and splits on punctuation. "I don't think it isn't fine." gives 1 error ("isn"),
  8 words (6 in the text), min_char 1; "Monday in England with John." gives 2 errors (monday,
  england). `hunspell::hunspell()` on the original finds 0. Fix: spell-check the original text,
  keep contractions whole, and say "US English" in `@return`.
- **Calculation** `clear_stopwords()`, line 49: the regex tries "you" before "you're", and it runs
  before the text is lowercased: "you're right" gives "re right", "we've gone" "ve gone", "The
  cat sat on the mat" "the cat sat mat". `tm::removeWords()` on lowercase text gives "right",
  "gone" and "cat sat mat". Fix: lowercase first and build the regex from
  `sort(stopwords, decreasing = TRUE)`; then the skip() at test-ML_NLP.R:57 can go.
- **Calculation** `clear_stopwords()`, line 51: the perl regex has no `(*UCP)`, so `\b` sees only
  ASCII letters. Stopwords that start or end with another letter stay, and short ones are cut
  out of longer words: German "über", Greek "και", "είναι", "στο", French "était", Spanish "él",
  "está" stay; French "là" goes (stopword "l", then the one-letter rule). `tm::removeWords()`
  uses `(*UCP)`. Fix: `(*UCP)` in `str_replace_all()` (its skip at test-FUNCTIONS_STRINGS.R:324).
- **Failure** `stat_word_char()`, lines 160-163: empty or digit-only texts give mean_char `NaN`,
  max_char `-Inf`, min_char `Inf`, with 4 warnings; NA counts as 1 word with NA statistics. Fix:
  return 0 words and `NA` statistics when a text has no words or is NA.
- **Failure** `clear_stopwords()`, line 49: the stopwords go into the regex unescaped: stopword
  "a.b" removes "axb", and "f(" stops with "invalid regular expression". Fix: escape them, or
  say in @param stopwords that they are regular expressions.
- **Failure** `tag_pos()`, lines 78-82: "" or `character(0)` stops with openNLP's "no word token
  annotations found"; NA is tagged as the word "NA/NNP". Fix: return empty results for empty
  text and drop NA.
- **Docs** `compute_text_similarity()`, lines 95 and 119: `@return` doesn't say that `tversky`
  uses alpha = beta = .5 (the Sorensen-Dice coefficient), that intersect and setdiff count
  distinct words while lengtht1 and lengtht2 count tokens, or that the match is case sensitive:
  `c("The", "cat", "cat")` against `c("the", "cat")` gives intersect 1, setdiff1 1, lengtht1 3.
  Fix: name the column `dice` (your call), or say all this in `@return`.
- **Docs** `tag_pos()`, line 78: a vector is pasted into one text, tagged as one sentence and
  returned as one string, so the elements change each other's tags: `c("I saw her", "Duck")`
  tags "her" PRP, alone PRP$; `c("Time flies", "Like an arrow")` tags "flies" VBZ, alone NNS. The
  page doesn't say it needs Java and openNLPdata (Suggests). Fix: tag each element, or document
  that the texts are combined; name both needs.
- **Docs** `compute_tversky_index()`, lines 197 and 233: two empty sets give `NaN`, and with
  alpha = beta = 0 any overlapping sets give 1, against "range [0, 1], 1 for identical sets".
  Fix: return `NA` or 1 for empty sets, and say "1 for identical sets when alpha and beta are
  > 0".
- **Docs** `clear_text()`, line 5: digits and punctuation are replaced by spaces, not removed:
  "Don't" gives "don t", "e-mail" gives "e mail". Fix: say "Replaces ... with spaces", or delete
  apostrophes without a space.
- **Code** `clear_stopwords()`, line 33: `@importFrom tm stopwords` is not used (the default is
  `stopwords::stopwords()`), and nothing else in the package calls tm, so DESCRIPTION imports tm
  for nothing; only test-ML_NLP.R:47 uses `tm::removeWords()`. Fix: drop the tag and move tm to
  Suggests.
- **Code** the examples (lines 13-17, 39-43, 69-73, 101-105) have 12 Lorem Ipsum lines whose
  trailing spaces separate words inside a string. styler strips them on every run, which changes
  the text; the strings also hold a newline, so `compute_text_similarity()` gets tokens such as
  "\nchunks". Fix: build each text with `paste()`. That also shortens these 12 lines, the only
  ones of rwf's examples that are still over 80 characters.

### [ML_XGBOOST.R](working_functions/ML_XGBOOST.R)

- **Failure** `plot_trees_xgboost()`, line 69: the file is `paste0(getwd(), "/", file, ".html")`,
  so an absolute path, as in its own commented examples, fails in `saveWidget()` ("path[1]=
  \"<wd>//tmp/.../out\": No such file or directory"). Fix: `paste0(file, ".html")` as in
  `report_xgboost()`, and say "at <file>.html" in the help.
- **Failure** `report_xgboost()`, lines 175 and 245: a model from `xgboost::xgboost()` (class
  "xgboost", "xgb.Booster") passes the check, then `predict()` stops: "Predictions on
  'xgb.DMatrix' objects are not supported with 'xgboost' class". Fix: reject that class in the
  check with a message pointing to `xgb.train()`.
- **Failure** `report_xgboost()`, lines 243-251: with a tibble as `validation_data`,
  `validation_data[, label]` stays a tibble, `is.numeric()` is FALSE, and the validation metrics
  and the Confusion Matrix sheet are silently left out (infert fold 1: none, against N 62, AUC
  .596 with a data frame). A factor 0/1 outcome stops with "'x' must be numeric" in
  `plot_scatterplot()` (line 247). Fix: `observed <- validation_data[[label]]`; turn a two-level
  factor into 0/1 or `stop()` with a clear text.
- **Failure** `report_xgboost()`, lines 196 and 262-280: multi-class objectives aren't handled.
  `multi:softmax` on iris (accuracy .987) gets a Confusion Matrix of `predicted > cut` against 3
  classes: accuracy .67, class 2 never predicted. `multi:softprob` returns a 150x3 matrix of
  predictions, no metrics and no confusion matrix, with no message. Fix: `stop()` for `multi:`
  objectives, or build the confusion matrix from the predicted class.
- **Output** `report_xgboost()`, line 258 (your call): "R squared" is cor(observed, predicted)^2
  (as `caret::postResample()` gives), so biased predictions keep it: Boston (300 rows) fold 1 .648
  against 1 - SSE/SST .632; with predictions + 10 still .648 against -.733. The help page says
  so, the sheet doesn't. Fix: compute 1 - SSE/SST, or name the row "Squared correlation".
- **Output** `report_xgboost()`, lines 403-404: the Confusion Matrix sheet uses the cut that
  `result_confusion_performance()` picks (.630 on infert fold 1, accuracy .69 against .63 at 0.5),
  which the workbook never states (the help page says so). Fix: put the cut in the sheet title,
  or build the sheet at 0.5 like the Validation Metrics.
- **Docs** `plot_trees_xgboost()`, line 6: "keeping the 10 most important features" is wrong;
  `features_keep` keeps up to 10 features at each node position, ranked by Gain. Fix: say so.
- **Docs** `plot_trees_xgboost()`, lines 20-52: the example has no working call of the function
  (all three are commented out), passes `train = ...$xgb$f1`, a list, not a data set, and its
  `xgb.train()` calls give 5 warnings under xgboost 3.2 (`eta` and `nthread` as arguments,
  `watchlist` renamed `evals`, `objective` outside `params`) and use `nthread = 8`. Fix: write it
  like the `report_xgboost()` example, with `file = file.path(tempdir(), "trees")` after the
  line-63 fix.
- **Warning** `report_xgboost()`, line 395: `plots$performance` and `plots$regression` are lists
  with tables as well as plots (the help page says so), and `report_pdf()` prints those tables to
  the console when `file` is given, twice: once for the PDF and once for `print_plot = TRUE`.
  Fix: store `perf_obj$plot_performance` and keep the tables in `result`.
- **Code** `report_xgboost()`, line 123: it imports `xgboost::xgb.ggplot.importance` and
  `xgboost::xgb.model.dt.tree` but uses neither. Fix: delete them (your call).
- **Not checked** `report_xgboost()` and `plot_trees_xgboost()` with xgboost < 3: only xgboost
  3.2.1.1 is installed.

### [IRR/IRR_coeff3.raw.r](working_functions/IRR/IRR_coeff3.raw.r)

- **Calculation** `bp.coeff.raw()` lines 731-732 and `gwet.ac1.raw()` lines 117-120 (also
  `bp.coeff.dist()` line 382 and `gwet.ac1.dist()` line 75): a subject rated by one rater gets a
  term of 0, so it adds about coefficient^2 to the variance, though it does not enter pa. 7
  subjects, row 7 rated once: BP 0.667 both ways, SE 0.2357 with the row and 0.2108 without. 300
  subjects (`set.seed(3)`, see the repro), 3 rated once, quadratic: BP SE 0.01040 against a
  jackknife 0.00923, AC2 0.01052 against 0.00896; without the 3 rows both equal the jackknife.
  This is Gwet's published formula. Fix: compute the variance on the subjects rated twice or
  more, as `krippen.alpha.raw()` does (your call).
- **Calculation** the five .raw functions, lines 55-59 (`gwet.ac1.raw()`; the same block in the
  others): factor columns with different levels give `categ` as the union in column order, not
  the scale order, and the weights follow it. A first column with levels high, low
  (alphabetical) and two with low, mid, high: quadratic AC2 0.100 against 0.700 with
  `categ = c("low", "mid", "high")`. Fix: warn and ask for `categ` when the levels differ.
- **Failure** the five .raw functions, lines 98-101: a rating that is not in `categ` is dropped
  as if missing, with no message. A 9 among 1-3 with `categ = 1:3`: Fleiss 0.8218, the same as
  with NA there. A factor column next to numeric ones takes `categ` from the factor levels, so a
  10 in a numeric column is dropped: Fleiss 1.000 against 0.760 with all columns numeric. Fix:
  warn (or stop) and list the values not in `categ`.
- **Failure** `krippen.alpha.raw()`, lines 403-404: `agree.mat[(ri.vec >= 2), ]` drops to a
  vector when one subject is rated twice or more, or when there is one category, and the
  function stops with "non-conformable arrays" (or "arguments"); the other coefficients give
  NaN for one category. Fix: `drop = FALSE` on both lines; the same in
  [IRR_coeff3.dist.r](working_functions/IRR/IRR_coeff3.dist.r) lines 268-269.
- **Failure** the five .raw functions, lines 74-91 (and the `switch()` of the .dist functions):
  an unknown `weights` name, such as "Quadratic", silently gives identity weights, yet prints
  "Gwet's AC2 Coefficient" and "Weights: Quadratic": 0.252 against 0.629 for "quadratic".
  Fix: `match.arg()` on the names; stop on others.
- **Output** `gwet.ac1.raw()`, line 127: the title follows the text "unweighted", so
  `weights = diag(3)` prints "Gwet's AC2 Coefficient" for AC1; `gwet.ac1.table()` tests the
  weights themselves. `gwet.ac1.dist()` (line 98) prints no proportion agreement or chance
  agreement when unweighted, though `@param print` says it does. Fix: test
  `abs(sum(weights.mat) - q) > 1e-13` as the .table functions do, and always print pa and pe.
- **Warning** all .raw, .dist and .table functions: `N` smaller than the number of subjects makes
  the variance negative, so SE and p are NaN with "In sqrt(var.ac1): NaNs produced" (N = 3,
  8 subjects). Fix: stop when `N < n`.
- **Not checked** the df of the Krippendorff p value (`n.tot - 1` against `n - 1` of the
  subjects rated twice or more): no published reference at hand. The coefficients were not
  compared with irrCAC (only with irr, psych, a manual alpha, the formulas and a jackknife).

### [IRR/IRR_weights.r](working_functions/IRR/IRR_weights.r)

- **Docs** `identity.weights()`, `quadratic.weights()`, `linear.weights()`, `radical.weights()`,
  `circular.weights()`, `bipolar.weights()` and `ordinal.weights()` have no roxygen block (only
  `ratio.weights()` has one), though the examples of the coefficient functions call
  `quadratic.weights()`; `trim()` (IRR_coeff3.raw.r line 12) has none either. Fix: add title,
  formula (Gwet 2014, ch. 3), return and an example to each before they enter the package.
- **Docs** license and credit: the three coefficient files name Kilem Gwet as author in a header
  comment (2015 AgreeStat scripts) with no license line; IRR_weights.r (his weights.gen.r) has
  no credit at all, and no help page says the code is adapted from his. Fix: credit the source
  in each file and in @details, and, if the files enter the package, add Gwet to Authors@R
  (ctb, cph) after checking that his terms (irrCAC is GPL) allow GPL (>= 3).

### [OTHER/HRV.R](working_functions/OTHER/HRV.R)

- **Calculation** `time.domain()` line 335 and `time.domain.data.frame()` line 417: IRRR is the
  interquartile range of the successive differences, not of the RR intervals, as RHRV 5.0.0 has
  it (`IQR(RR)`). 800 simulated beats: 79.22 against RHRV 56.91; all other measures equal RHRV.
  Fix: `irrr <- stats::IQR(rr)`, and define IRRR in @details.
- **Calculation** `time.domain()` lines 308-309 and `time.domain.data.frame()` lines 393-394: a
  record shorter than `size` has no window, yet SDNNIDX is 0, not NA, and RRWindowMean and
  RRWindowSD are 0 (60 s of beats, `size = 100`); RHRV does the same. Fix: start both vectors as
  `numeric(0)` and return NA for SDANN and SDNNIDX when there is no window.
- **Calculation** `signal()`, line 233: `seq(0, freqhr / 2, length.out = n_fft / 2)` labels FFT
  bin k as k * freqhr / (n_fft - 2), not k * freqhr / n_fft, so bin 51 (0.398 Hz) is labeled
  0.4 and left out of HF. A 0.39 Hz sine: HF share 0.822 against 0.997 with the right grid
  (0.214 against 0.786 at 0.398 Hz). Fix: `freqs <- (0:(n_fft / 2 - 1)) * freqhr / n_fft`.
- **Calculation** `time.domain()` lines 296-297 (also lines 381-382): `numofbins = 10` gives 9
  bins, because the breaks are `numofbins` long (RHRV gives 10). Fix: `interval <- (max_rr -
  min_rr) / (numofbins - 1)` and `len = numofbins + 1`.
- **Calculation** `hrv.filter()`, lines 71 and 75 (also 109 and 113):
  `hr[max(index - long, 1):index - 1]` is `(max(index - long, 1):index) - 1`, so the running
  mean uses `long + 1` beats (51 at index 60: beats 9 to 59). Fix: `max(index - long, 1):(index
  - 1)`.
- **Failure** `signal()`, line 209: `hrv.interpolate()` sets the heart rate to 0 inside gaps of
  more than 30 s, and `1000 / (0 / 60)` is Inf, so every window over the gap is NaN: 14 of 54
  windows for 800 beats with a 40 s gap, with no message. Fix: skip or flag windows with a 0
  and warn.
- **Docs** `HR()`, `RR()`, `build.hr.rr()`, `hrv.filter()` and `hrv.filter.data.frame()` have
  placeholder roxygen ("TITLE", "DESCRIPTION", an empty `@param`, `@keywordsHRV`), so they have
  no help page. The `time.domain()` example has 480 s of beats with `size = 300`, so it prints
  "There is no window or just one window" and SDANN is NA. Neither help says the result has one
  row per window with the overall measures repeated. `signal()`'s @details says the total power
  "equals the variance of the window"; it is the Hamming-weighted mean square (957.9 against
  945.9). Fix: write the help pages; use `size = 100` or more beats in the example.
- **Code** `time.domain()`: `hr` (line 292) and `n_rrs` (line 328) are not used; lines 312-315
  set NA and are overwritten at once (also 397-400 and `n_rrs` line 410 in
  `time.domain.data.frame()`). `mini`, `maxi` and `fixed` of `hrv.filter()` and
  `hrv.filter.data.frame()`, `scale`, `bandtolerance` and `relative` of `signal()` and `verbose`
  of `time.domain.data.frame()` do nothing. Fix: delete them (your call).
- **Not checked** whether `hrv.filter()` should keep the same beats as RHRV's `FilterNIHR()`,
  whose C code is not readable here: on 800 beats with an extra and a missed beat each removes 3
  beats, but not the same ones; with 15 extra beats in 1,000, rwf keeps 985 and RHRV 993. The
  window fix above does not change this.

### [OTHER/ML_BOOST.R](working_functions/OTHER/ML_BOOST.R)

- **Failure** `report_boost()`, line 102 (also `report_nn()` ML_NN.R line 77 and
  `report_tree_tree()` ML_TREE.R line 138): the PDF is always written, so `file = ""` (and
  `file = NULL` for `report_nn()`) writes a hidden ".pdf" in the working directory. Fix: write
  the PDF only when `file` is given, as the Excel file.
- **Output** `report_boost()`, line 70: `summary(model, plot = TRUE)` draws a bar plot on the
  current device (Rplots.pdf under Rscript) besides the report. Fix: `plot = FALSE`.
- **Output** `report_boost()`, line 61: the "Error" plot draws `oobag_improve`, an improvement
  in deviance, on the same axis as the training error. Fix: plot it apart or drop it (your
  call).
- **Warning** `report_boost()`, line 61: with the default `train.fraction = 1`, `valid.error` is
  all NA, so ggplot2 warns "Removed 50 rows containing missing values" (50 trees). Fix: drop the
  column when it is all NA.
- **Code** `report_boost()`: `variable_names` (line 57) is not used, and the importance of lines
  58-59 is overwritten on line 70. Fix: delete them (your call).

### [OTHER/ML_NN.R](working_functions/OTHER/ML_NN.R)

- **Code** `report_nn()`, lines 74-75: the result list has `net.result` twice. Fix: drop the
  second.

### [OTHER/ML_RANDOM_FOREST.R](working_functions/OTHER/ML_RANDOM_FOREST.R)

- **Failure** `report_random_forest()`: it works only on forests fitted as in its example. A
  default `randomForest()` stops at line 79 ("arguments imply differing number of rows: 4, 0";
  regression 13, 0); a classification forest without `xtest` stops at line 110 ("1, 0"), one
  without `proximity = TRUE` at line 112 ("no proximity measures available"), and one with
  `xtest` but no `keep.forest = TRUE` at line 72 ("No forest component"). Fix: delete line 79
  (overwritten on line 81), skip the Test rows and the outliers when they are missing, and say
  in `@param model` what the forest needs.

### [OTHER/ML_SVM.R](working_functions/OTHER/ML_SVM.R)

- **Failure** `report_svm()`, line 38: a model fitted with `x` and `y` instead of a formula stops
  with 'could not find function "svm.default"'. Fix: take the outcome from `model$terms` and
  stop with a clear message when there are none.
- **Docs** `report_svm()`: `w`, `h` and `base_size` are documented as PDF settings, but no PDF
  is written. The example tunes 200 costs (7 s) and never uses the result, and makes
  `boston_formula` and `train_test_regression` without using them. Fix: drop the unused
  arguments (your call) and the unused example lines, or add the regression example.
- **Code** `report_svm()`, line 48: `model_call` is not used. Fix: delete it or return it.

### [OTHER/ML_TREE.R](working_functions/OTHER/ML_TREE.R)

- **Failure** `report_tree_tree()`, line 135: with the outcome stored as a factor column
  (`case ~ ...` on a factor `case`), `plot_scatterplot()` stops with "'x' must be numeric"; the
  example works only because it writes `factor(case)` in the formula. Fix: call
  `plot_scatterplot()` only for regression trees.
- **Output** `report_tree_tree()`, lines 106-115: the confusion matrix stacks one block per class
  (that class against the others, each with its own cut), but nothing says which block is which
  class: 8 rows labeled 0, 1, sum, p, 0, 1, sum, p for a 0/1 outcome. For classification the PDF
  also gets scatterplots of the class probabilities (observed_X0, X0_X1). Fix: add a class
  column; drop the scatterplots for classification.
- **Output** `report_tree_tree()`, line 143: `print(plots)` prints the whole list to the
  console, data frames included (84 lines for a 0/1 tree). Fix: print each plot.
- **Docs** `report_tree_tree()`: `@param fast` says error values are not saved, but `fast` is
  not used, and `correlation` in @return is always an empty data frame. The example makes
  `train_test_classification` and `train_test_regression` twice (lines 39-48). Fix: drop
  `fast` and `correlation` (your call) and the repeated lines.
- **Code** `report_tree_tree()`: `confusion`, `confusion_performance` (lines 96-97) and
  `model_call` (line 100) are not used. Fix: delete them (your call).

### [OTHER/ML_TREE_RPART.R](working_functions/OTHER/ML_TREE_RPART.R)

- **Failure** `report_rtree()`, lines 70-71: `plot_importance` and `plot_prune` are not printed
  inside the function, so the PDF has 2 pages without them; they are printed on the screen
  device after `dev.off()` (lines 79-80). Fix: `print()` them before `dev.off()` and delete
  lines 74-80.
- **Output** `report_rtree()`, lines 49-52 and 74-80: the cp plots are drawn three times, and
  the console gets the cp table three times, two "NULL" and the list returned by
  `rpart.plot()` (130 lines for a titanic tree). Fix: draw them only into the PDF.
- **Warning** `report_rtree()`, lines 51, 67 and 76: `rsq.rpart()` on a classification tree
  warns "may not be applicable for this method" three times (help example too). Fix: call it
  only when `model$method == "anova"`.
- **Code** `report_rtree()`: `minimun_size` (line 35) and `initial_model` (line 36) are not
  used, and `levels(names)` on line 46 is NULL (`names` is the base function). Fix: delete them
  (your call).

### [ENVIRONMENT/DATA.R](working_functions/ENVIRONMENT/DATA.R)

- **Failure** lines 90-91: `read.csv()` reads the text "NA" as missing, and in ocean.csv "NA" is
  the ISO code of Namibia (8 rows; the source's own missing code is "(nu", 369 rows), so
  `df_ocean$country` loses Namibia. Fix: `na.strings = character(0)` in that `read.csv()`, then
  change the country item of `df_ocean`'s help; pwf's `load_dataset()` reads "NA" as missing
  too, so it follows (your call: it changes the data).
- **Output** the data keep values that are not data, which the help pages now describe: in
  `df_ocean`, 83 ages over 100 and the countries "(nu" (369) and "" (1); in `df_sexual_comp`,
  the ages 999, 123 and 100 and 195 answers of 0; in `df_personality`, a 6 in pers03 (row 180);
  in `df_responses`, a height of 62 (row 677). All are in the original data. And `df_co2` has
  Plant, Type and Treatment as character, where `datasets::CO2` has factors. Fix: set them to NA
  in this script and rebuild `df_co2` from `as.data.frame(datasets::CO2)`; then update the help
  pages and pwf's data (your call: it changes the data).
- **Code** lines 66-83 download from github.com/researchpy/Data-sets, which is now
  github.com/Corey-Bryant/Data-sets; the old address works only through GitHub's redirect. Fix:
  use the new one.

### [ENVIRONMENT/ENVIRONMENT.R](working_functions/ENVIRONMENT/ENVIRONMENT.R)

- **Failure** line 27 sources `ENVIRONMENT_GENERATE_PACKAGE.R`, which no longer exists (renamed
  in d1c84b54), so sourcing the whole file stops there with an error. `generate_package.R` at
  the root looks like its successor. Fix: delete the line, or source `generate_package.R`
  (your call).
- **Failure** lines 14-16: `combine_files()` writes to `vignettes/R/code_rwf.R` at the root of
  the repository, a folder deleted in 5b453a88, so it stops with "cannot open file". The copies
  now live in ~/GitHub/vignettes/quarto/*/R/code_rwf.R. Fix: point it there, or drop the call
  (your call).
- **Code** lines that do nothing in R 4.6: `r_irr_files` (lines 22-23) is never used;
  `memory.size()` and `memory.limit()` (lines 62-63) only warn "no longer supported";
  `showMethods(alpha)` and `getMethod(alpha)` (lines 69-70) fail, as `psych::alpha` is not an
  S4 generic. Fix: delete them (your call).
- **Not checked**: the reticulate lines 31-35 (Python paths of one machine).

### [ENVIRONMENT/PACKAGES_OPEN.R](working_functions/ENVIRONMENT/PACKAGES_OPEN.R)

- **Code** line 13 lists "splines", a base package that `install.packages()` can't install, and
  line 14 "roxygen", which is not installed here (roxygen2 is) and is archived on CRAN. Fix:
  drop "splines", write "roxygen2" (your call).
- **Not checked**: whether its other packages are still on CRAN (no network here).

## Articles

### [EXPLORE_ASSUMPTIONS.rmd](rwf/vignettes/articles/EXPLORE_ASSUMPTIONS.rmd)

- Line 188 says IQR is always Q0.75 - Q0.25, whatever `probs` is, and the formula at line 184
  uses it. `remove_outliers()` takes the fence width from the `probs` quantiles
  (EXPLORE_ASSUMPTIONS.R, line 598): x = c(1:20, 40) with `probs = c(.1, .9)` has fences -21
  and 43 and keeps 40; the article's rule gives -12 and 34 and drops it. Fix: write
  IQR = Q_p2 - Q_p1, and say so in the help page of `remove_outliers()` too.
- **Plots shown twice**: `plot_histogram()`, `plot_qq()` and `plot_outlier()` print each plot as
  they make it (see `plot_histogram()` under EXPLORE_ASSUMPTIONS.R), so each plot appears alone
  and again in the `plot_multiplot()` grid (chunks at lines 74, 88, 162), and
  plot_histogram_options (line 80) shows the same histogram twice. Fix: `fig.keep = "last"` on
  those chunks and shorter `fig.alt` lists to match.
- The built page (docs/articles/EXPLORE_ASSUMPTIONS.md) is stale: report_normality_tests shows
  8 tests per variable with the removed Kolmogorov-Smirnov row, an empty instruction line and
  `## NULL`; today's code gives 7 tests and the "Significant values indicate ..." line. Fix:
  rebuild with `r_pkgdown_all.ps1` (it clears the knitr cache).

### [FUNCTIONS_STATISTICAL.rmd](rwf/vignettes/articles/FUNCTIONS_STATISTICAL.rmd)

- The article covers every function of the file but `compute_scaling()`; its description (line 3)
  and list of functions (line 15) leave it out too. Fix: add a section with its formula and a
  check against a hand computation (your call).

### [FUNCTIONS_TRAIN_TEST.rmd](rwf/vignettes/articles/FUNCTIONS_TRAIN_TEST.rmd)

- **No `set.seed()`**: the chunks plot_roc, plot_separability, plot_confusion_performance, kfold,
  ksample and confusion_percent draw random data or folds without a seed, so their numbers change
  at every build. Fix: `set.seed()` at the top of the options chunk.
- Line 76: the second `result_confusion_performance()` example passes 3 classes (1, 2, 3), which
  the function can't handle: the page shows a 4x4 table with an empty "0" class and accuracy .17.
  Fix: delete the example, or give it a 0/1 outcome.
- Lines 83 and 93: `factor(case) ~ ...` suggests that a factor outcome works; `get_all_vars()`
  drops the `factor()` and the outcome stays numeric (a real factor stops, see `k_fold()` above).
  Line 96, `k_sample(mtcars, k = 10)`, makes folds of 3-4 rows with train sets of 1-2 rows. Fix:
  `case ~ ...`, and `k = 2` for mtcars.
- Lines 3 and 15 call `k_sample()` cross-validation; its help page says it is not. Line 100,
  "Scale all data between 0 and 1", leaves out that factors are dummy coded (education becomes
  three columns). Line 63 says the function evaluates the proportion correct; the cut it picks
  maximizes Mean_proportion. The Proportion Accurate chunk (line 115) shows the text-order kappas
  (.929/.980 against .921/.976, see `compute_proportion_accurate()`). Fix: reword.

### [GLM_ANOVA.rmd](rwf/vignettes/articles/GLM_ANOVA.rmd)

- Line 16 says each section shows rwf output next to that of established packages; the sections
  Report One-Way ANOVA, Report Factorial ANOVA, MANOVA and Post Hoc show rwf output only. Fix:
  say which sections are checked, or add `TukeyHSD()`, `car::Anova()` and `ez::ezANOVA()`.
- Line 51: "All should agree" holds for the Fisher row only. The Welch row
  (`var.equal = FALSE`) has the F and p of `oneway.test()`, but its SS (32.28 against 34.61),
  eta-squared (0.523 against 0.350 of `lsr` and `sjstats`) and power differ, by design (see
  GLM_ONE_WAY, "Welch effect sizes"). Fix: say that the Welch effect sizes are converted from F.
- Lines 92-93 and 126-143: r2 and r3 call IV1 and IV2 between-subjects factors, but every `id`
  has all nine IV1 x IV2 cells. ez warns that the ids are not unique across the between factors
  and makes each cell its own participant, so 80 participants become 720 (error df 711 on the
  built page); the chunk hides the warning (`warning=FALSE`). Fix: give each id one cell for r2
  and r3 (for example `id = seq_len(nrow(df))` before averaging), or call them what they are.
- Lines 85 and 94, r4: covariates that are unrelated to DV1 (r = .000 and .012) cut the IV1 sum
  of squares from 500.7 (r1) to 296.7, raise its error SS from 17.9 to 52.0 and the A - B
  difference from -1.04 to -0.80. The page shows this without a word (see the
  `within_covariates` item under GLM_ANOVA.R). Fix: explain it, or pick covariates that are
  related to the DV.
- The built page is older than the code: its report_oneway tables still have the method names
  "Assuming homoscedasticity" and "Assuming heteroscedasticity" (now "... (Fisher)" and "Not
  assuming homoscedasticity (Welch)") and the old homogeneity note ("Levene test depends on
  normality"), and r4 shows r1's numbers (IV1 SSn 500.667; the **Site** item under Package).
  Fix: rebuild the page.

### [GLM_COMPUTE_AOV_ES.rmd](rwf/vignettes/articles/GLM_COMPUTE_AOV_ES.rmd)

- Line 100: "Models with an `Error()` term have several error strata, and the function only reads
  the first." `compute_aov_es()` stops on such a model: `aov(y ~ cond + Error(id/cond))` gives
  "cannot coerce class 'c("summary.aov", "listof")' to a data.frame" with `ss = "I"` and "no
  applicable method for 'vcov'" with "II" and "III". Fix: "The function does not take models
  with an `Error()` term."

### [GLM_COMPUTE_POSTHOC.rmd](rwf/vignettes/articles/GLM_COMPUTE_POSTHOC.rmd)

- Line 187: `rstatix::tukey_hsd()` splits the comparison names at "-", so with the age groups
  "30-45" and "46-59" its table shows the pairs as "59 - 46", "30 - 60+" and "46 - 60+" (with
  the warning "Expected 2 pieces", hidden by `warning=FALSE`). The p values are right and match
  rwf by row. Fix: say so under the chunk, or print only `p.adj`.

### [GLM_CORRELATION.rmd](rwf/vignettes/articles/GLM_CORRELATION.rmd)

- Line 101 says the `scatterplot` argument "additionally returns" the scatterplots, but
  `report_correlation()` only draws them (or writes them to the PDF); its result has no plots.
  Fix: "draws".
- Line 82 prints `result_matrix$plot`, a list of recorded plots, so the built page shows a stray
  `## [[1]]` after the figure, which `compute_power_r_matrix()` has already drawn. Fix: drop
  line 82, or wrap it in `invisible()`.
- The article has no Formulas and no References section, unlike GLM_MEANS: Pearson's r is the
  only formula; the t, se, Fisher z CI, Holm adjustment, power approximation and the latent
  correlations have none, and Holm (1979), Fisher (1921) and Olsson (1979) are not cited. Fix:
  add both sections.

### [GLM_EFA.rmd](rwf/vignettes/articles/GLM_EFA.rmd)

- **Article** line 23: "`plot_loadings` produces a heatmap of factor loadings"; the heatmap shows
  the correlations, and the loadings are bar charts. Fix: "a heatmap of the correlations next to
  bar charts of the loadings".
- **Article** line 35 (fig.alt): two alt texts say the bars run "from purple for negative to green
  for positive loadings"; it is the reverse: a loading of -0.9 is green (#649433), +0.9 purple
  (#653395). Fix: swap the colors in both alt texts.
- **Article** no `set.seed()` in the plot_loadings chunk (line 35): its three
  `generate_correlation_matrix()` data sets change at every build, so the alt texts give only
  rough values. The report_efa chunk (line 122) has `set.seed(12345)`, but on Linux that does not
  repeat the parallel analysis (built page fa_random 0.4508 for the first factor, today 0.5884),
  though line 119 says it does. Fix: `set.seed()` in the plot_loadings chunk;
  `RNGkind("L'Ecuyer-CMRG")` before `set.seed(12345)`, and say so at line 119.
- **Article** the built page (docs/articles/GLM_EFA.md) shows empty strings for the loadings below
  the cut in the three `model_loadings()` tables; today's code gives NA, as line 91 says. Fix:
  rebuild.

### [GLM_FRIEDMAN.rmd](rwf/vignettes/articles/GLM_FRIEDMAN.rmd)

- Lines 251 and 314-334 (effectsize and row order): the text says `effectsize::kendalls_w` gives
  a different W when the rows are not sorted by block, but the table under it shows 0.818012 for
  the original order, the sorted rows and the matrix, on the built page and today
  (effectsize 1.0.3); shuffled rows of `df_co2` also give rwf's 0.829. Fix: drop the section,
  the sorting in `check_friedman()` and the advice of line 334, or name the effectsize version
  that had the problem.

### [GLM_IRT.rmd](rwf/vignettes/articles/GLM_IRT.rmd)

- Line 92 (plot_lowdisc fig.alt): "the information is below 0.06 everywhere", but the test
  information reaches 0.069 at theta 0.1 (item information stays below 0.058). Fix: "below 0.07".

### [GLM_IRT_T.rmd](rwf/vignettes/articles/GLM_IRT_T.rmd)

- Line 106 says `rank3_to_triplets()` gives "1 = best, 3 = worst". By the article's own rule
  (line 77: higher value = ranked first) it is the other way round: 3 is the item with the
  largest value (row 1: i3 = 2.78 gets 3, i2 = 1.88 gets 1), as its help says. Fix: "1 = lowest,
  3 = highest".
- Line 152: "all-right the highest" is wrong. Comparisons 3 and 4 load negatively, so pattern
  c(1,1,0,0,1,1,1,1) gives MAP 1.5 against 0.4 for all 1s. Forced-choice answers are not right
  or wrong either. Fix: name the patterns "all 0", "all 1" and say what each scores.
- Line 69: `increase_index()` is said to underlie both `generate_matrix_lambda_hat()` and
  `generate_matrix_A()`; only `generate_matrix_A()` (and `rank_df_to_binary()`) use it. Fix:
  reword.
- Lines 20 and 211 say `score_tirt()` reproduces `thurstonianIRT::predict()`. It does so only with
  `local_independence = TRUE` (within 0.0003); default `predict()` differs by up to 0.24, as line
  177 says. Fix: add "with `local_independence = TRUE`" in both places.
- Line 156 lists `Lambda` among the parts `extract_tirt_params()` returns; the element is
  `lambda`. Fix: `lambda`.
- Line 34: "item i beating item j contributes a row" and "the full design (**lambda**) matrix":
  the rows of A code every pair whatever the answer, and A is not the loading matrix; the pairs'
  loadings are A times the item loadings (Brown & Maydeu-Olivares, 2011). Fix: reword.
- Line 124, alt text of the icc figure: the curves cross 0.5 between -1.41 and 1.06 (gamma /
  lambda), not "between about -1 and 1.2". Fix: "between about -1.4 and 1.1".

### [GLM_IRT_U.rmd](rwf/vignettes/articles/GLM_IRT_U.rmd)

- Lines 135 and 178: "All three match to at least 6 decimal places" and "validated exactly", but
  the built page (and today's code) prints match = 0 for examples 1 and 3 (0.4840150 against
  0.4840257; 0.0861454 against 0.0860506); see the line 159 item of GLM_IRT_U.R. Fix: correct the
  text, or fix the function and rebuild.
- Line 157: guessing lowers information "because a nonzero floor ... makes wrong answers less
  diagnostic of low ability". It is the other way round: under the 3PL a wrong answer carries the
  same score as under the 2PL (-a P*), while a correct answer carries less, since it may be a
  guess (a = 1.5, b = 1, g = .2, theta .5: 0.57 against 1.02). Fix: "makes correct answers less
  diagnostic of high ability, since they may be guesses".

### [GLM_LINEAR_REGRESSION.rmd](rwf/vignettes/articles/GLM_LINEAR_REGRESSION.rmd)

- Line 67 says the report has "model fit statistics (R², adjusted R², F, p)" and VIFs, and line
  72 that the interaction model shows "whether collinearity among interaction terms is flagged in
  the VIF output". `result$r` has no F or p, and the VIF table of `mpg ~ qsec * hp * wt * drat` is
  empty (the built page prints `$vif` with 0 rows). It also says the function "fits" a model; it
  reports a fitted one. Fix: correct the text, or fix the two `report_regression()` items first.
- The `all_orders = TRUE` example (line 45) also passes `combinations`, which
  `plot_scatterplot()` uses instead, so it draws one plot (cyl against mpg), not both orders as
  line 34 says. The `mpg`-`mpg` combination of the example before it (line 44) draws nothing.
  Fix: drop `combinations` from the line 45 call, and drop the `mpg`-`mpg` pair.
- **No `set.seed()`**: the two simulations (lines 47-54) draw random data without a seed, so
  their numbers change at every build. Fix: `set.seed()` before line 47.

### [GLM_LOGISTIC_REGRESSION.rmd](rwf/vignettes/articles/GLM_LOGISTIC_REGRESSION.rmd)

- The built page is stale: its code fits `case ~ spontaneous`, but the printed
  `result_X2_logistic`, `result_R2_logistic`, coefficients, VIF and `score_descriptives` are
  those of the old `case ~ education` models (X^2 = 0.0023, p = .999, rows "Hosmer and Lemeshow
  R^2" and education6-11yrs). Today's code gives X^2 = 32.41, p = 1.2e-08, McFadden .103, Cox-Snell
  .123, Nagelkerke .170. Fix: rebuild with `r_pkgdown_all.ps1`, which clears the knitr caches.
- Line 37 calls 1 - deviance / null deviance "Hosmer-Lemeshow R²_L"; `report_logistic()` now
  labels it McFadden. Fix: use McFadden's name.
- Line 83 says the fitted curve of `pc2` rises more steeply than that of `pc1`. Both curves fall,
  since the outcome is 1 for the low values, and both predictors separate the outcome completely:
  `glm()` warns that fitted probabilities of 0 or 1 occurred, and the slopes are arbitrary (pc1's,
  -14.0, is steeper than pc2's, -3.97). Fix: rewrite the sentence, or use overlapping data.
- Lines 131 and 168 present the validation results as an out-of-sample estimate, but the
  cut-off is tuned on the held-out rows (see `report_logistic()`, line 291), so they are
  optimistic too. Fix: reword, or fix the function first.
- The "Family Robustness" section (lines 148-162) says `report_logistic()` works across
  families; its help now says it is meant for binomial logit models, and with `file` the gaussian
  model stops. Fix: drop the section if the function is limited to binomial models.

### [GLM_MEANS.rmd](rwf/vignettes/articles/GLM_MEANS.rmd)

- The `method` rows of both tables (lines 99 and 149) still read "name of method should be
  displayed here". Line 121 says the Wilcoxon test compares group medians, which line 59
  qualifies: only when both groups have the same shape. Line 132 passes `var.equal = FALSE` to
  `report_wtests()`, which hands it to `wilcox.test()`, where it does nothing. Fix: name the
  tests; "compares whether values in one group tend to be larger"; drop line 132.
- The tables say "Huge 12.0" for d (lines 111 and 161); Sawilowsky (2009) and the help page say
  2.0. They call `sd_pooled` the "pooled standard deviation" and `d` "Cohen's d" (lines 104-105
  and 154-155), but they are the average SD and d_av (line 224 has the right formula). Lines
  115 and 165 say a significant Bartlett p "indicates heteroscedasticity"; the help page warns
  that the test is sensitive to non-normality. Fix: 2.0; "average standard deviation" and
  "Cohen's d_av"; copy the Bartlett wording of the help page.
- Line 236 gives r = d / sqrt(d^2 + N^2 / (n1 n2)), but the code uses
  d / sqrt(d^2 + (N - 2)(1 / n1 + 1 / n2)): sex in `df_insurance`, 662 vs 676, gives .05729
  against the printed .05734. Line 320 gives d with the pooled s_p, which is not the reported d.
  Line 306 takes Z from p, but `report_wtests()` always takes it from a two-sided test, whatever
  `alternative` is. Fix: write the formulas the code uses.
- The references list Borenstein et al. (2009), Dunn (1961), Rosenthal (1991) and Satterthwaite
  (1946), which the text never cites; Bonferroni (1936) and Hodges and Lehmann (1963) are only
  named, without a citation. Fix: cite them where the formulas for r, the Welch df, Bonferroni
  and the Hodges-Lehmann CI are, or drop them.

### [GLM_ONE_WAY.rmd](rwf/vignettes/articles/GLM_ONE_WAY.rmd)

- Line 185 (Observed power): "a study with p=0.05 always has an observed power of about 0.5"
  holds for tests with 1 degree of freedom. With three groups of 20, the page's own simulation
  gives 0.61 at p = .05 (the formula gives 0.607; 0.517 for two groups, 0.748 for six groups of
  20), so its dashed lines at p = .05 and power 0.5 don't meet on the curve. Fix: "about 0.5
  with two groups, and more with more groups", and draw the line at the power for df 2, 57.
- The built page is older than the code: the `method` column reads "Assuming homoscedasticity"
  and "Assuming heteroscedasticity", now "Assuming homoscedasticity (Fisher)" and "Not assuming
  homoscedasticity (Welch)". Fix: rebuild the page.

### [GLM_PLOT_ANOVA.rmd](rwf/vignettes/articles/GLM_PLOT_ANOVA.rmd)

- Line 67: the call with three IVs is called "a three-way interaction plot"; `plot_interaction()`
  draws six two-way plots, one for each ordered pair of sex, agegrp and treatment, so no plot
  shows whether the treatment effect differs across sex and age together. The same line says
  `base_size = 20` scales the text up, and line 68 that `order_factor = TRUE` reorders the
  levels: both are the defaults, so the calls change nothing. Fix: reword.
- Lines 38 and 86-88: the SE bars of the long data (line 50) and the diagnostics treat the 240
  rows of 120 patients as independent: the bars of `treatment` show between-patient spread, not
  the precision of the within-patient change. Line 86 says the residuals-by-level panel
  "directly tests" equal variances (it is a plot, not a test), and line 88 that the three factors
  are checked "simultaneously" (each gets its own one-way model). Fix: reword, and say the
  `treatment` plots ignore the pairing.

### [GLM_RELIABILITY.rmd](rwf/vignettes/articles/GLM_RELIABILITY.rmd)

- **Article** line 30 says alpha of .80 or more is enough for applied or clinical decisions.
  Nunnally and Bernstein (1994, p. 265) ask .80 for basic research and at least .90 (.95
  desirable) when important decisions are made about people. Fix: say so, with the reference.
- **Article** the page cites Cortina (1993), Campbell and Fiske (1959), Cranford et al. (2006) and
  Shrout and Lane (2012) but has no reference list. Fix: add a `## References` section.

### [GLM_SEM.rmd](rwf/vignettes/articles/GLM_SEM.rmd)

- **Plots shown twice**: `simulate_cfa_fit()` prints its plots, one for each fit measure (43 on
  the built page), and the simulate_cfa_fit_plots chunk shows four of them again.
  Fix: `fig.show = "hide"` on the simulate_cfa_fit chunk (line 190) drops the repeats; shorten its
  `fig.alt` to match.
- **No `set.seed()`**: the cfa_model (line 51) and simulate_cfa_fit (line 190) chunks draw random
  data without a seed, so their numbers change at every build; the alt texts give only rough
  values. Fix: `set.seed()` before each (`future.seed = TRUE` makes the simulation follow it).
- Line 188 says `simulate_cfa_fit()` with `df` resamples "from an observed dataset's correlation
  structure". It draws multivariate normal data with the means and covariances of `df`; no rows
  are resampled, so skew is lost (exponential data: skew 1.94 in `df`, -0.27 simulated), as the
  help page says. Fix: use the help page's wording.

### [NLP.rmd](rwf/vignettes/articles/NLP.rmd)

- **Remove stopwords** (line 41): the built page, and today's code, keep the stopwords "all",
  "it" and "the" at the start of lines 3-5, because they are capitalized in the input (see
  `clear_stopwords()` under ML_NLP.R). Fix: rebuild after the fix.
- **Text Statistics** (line 78): the page shows 32 words (the text has 31: "don't" counts as
  "don" and "t"), min_char 1 (the "t"), and 4 spelling errors: lorem, ipsum and two British
  spellings (humour, randomised) checked as US English (see `stat_word_char()` under ML_NLP.R).
  Fix: rebuild after the fix, or say what the numbers count.
- **Text Similarity** (lines 59-72): the texts are split on spaces without `clear_text()`, so
  "Internet" and "Internet." count as two words, and `text` (lines 62-63) is built but not
  used. Fix: split `clear_text(text)` and drop the unused `text` lines, in the help example of
  `compute_text_similarity()` too.

## working_examples

### [ANOVA.R](working_examples/ANOVA.R)

- **Calculation** `report_anova_mixed()`, line 347: the model formula is
  `y ~ g*w +( subject /( w ))`, with no `Error()` term and `subject` left numeric, so subject is a
  fixed covariate and every F uses the wrong error term. 12 subjects, 2 groups, 3 times: g gives
  F = 6.83, p = .014, w gives F = 0.74; `aov(y ~ g*w + Error(subject/w))` gives F(1, 10) = 2.97,
  p = .115 and F(2, 20) = 3.26. Fix: build `Error(subject/(w))` with subject as a factor, or use
  the package's `report_factorial_anova()`.
- **Calculation** `report_anova_between()`, line 138: the Type III rows depend on the global
  `contrasts` option. With the default treatment contrasts, `disp ~ vs*am` on mtcars gives vs
  SS = 147,253, F = 34.7; after `report_anova_within()` or `report_anova_mixed()` ran (lines 243
  and 331 set `contr.sum` and never restore it) the same call gives 166,792, F = 39.3, which
  matches `car::Anova(type = 3)` with sum contrasts. Fix: fit with sum contrasts inside the
  function and restore the option with `on.exit()`.
- **Failure** lines 58-64: the three `aov()` templates use columns `y`, `w1`, `w2`, `b1`, `b2`
  that `data_long` lacks ("object 'y' not found"), and `car::Anova(aov_age_time)` stops ("no
  applicable method for 'vcov'" on an aovlist). Fix: comment the templates out and drop line 64,
  or use `summary(aov_age_time)`.
- **Docs** lines 84-388: `report_anova_between()`, `report_anova_within()` and
  `report_anova_mixed()` are old copies with `@export` tags; the package no longer has them (it
  has `report_factorial_anova()`), and sourcing the file next to rwf gives a second, older set of
  ANOVA reports. Fix: delete the three copies or mark them as old notes (your call).
- **Code** `effect_size()`, line 73: `ms_total` is computed and never used. Fix: delete it.

### [cat_eap_common.R](working_examples/cat_eap_common.R)

- **Docs** The six model files call `density_function()` and `integrate_cat()`, but no file says
  to source cat_eap_common.R first: with cat_eap_grm.R sourced alone, `compute_eap_grm()` stops
  with "could not find function density_function". Fix: say it in the header of each model file.
- **Docs** `density_function()` (line 32) and `integrate_cat()` (line 52) have no @return and no
  formula (normal density; trapezoid rule sum((y[i]+y[i+1])/2*(x[i+1]-x[i]))). Fix: add both.

### [cat_eap_dichotomous.R](working_examples/cat_eap_dichotomous.R)

- **Failure** `compute_likelihood_dichotomous()`, `compute_eap_dichotomous()`,
  `compute_eap_se_dichotomous()`, lines 196, 225, 273: an `x` shorter than the bank is recycled
  with no error: `compute_eap_dichotomous(bank, 1)` on the 5-item help bank gives 1.350, the EAP
  of five correct answers, not 0.027 (item 1 only). The polytomous files instead use only the
  first `length(x)` items, and an NA in `x` gives NA in all files. catR does the same. Fix: stop
  when `length(x) != nrow(bank)` or `anyNA(x)`, in all six model files.
- **Docs** `compute_ii_dichotomous()`, line 99: the example calls `Ii(theta=0,bank)`, which no
  file defines, so it stops with "could not find function Ii". Fix:
  `compute_ii_dichotomous(theta=0,bank)`.
- **Docs** `compute_eap_se_dichotomous()`, line 268, and EXAMPLE 1, lines 325-334: they pass
  theta = 0 for every pattern, so they print the root mean squared deviation around 0, not the
  standard error: 00000 gives 1.673 at 0 against 1.002 at its EAP -1.340; 11111 gives 1.694
  against 1.023. The help lacks the note of the polytomous files. Fix: pass the EAP, as the
  other files do, and copy their note.
- **Docs** @param bank of all six functions says only "item parameters": the code needs four
  columns a, b, c, d, and a 2PL bank with two columns stops with "subscript out of bounds". The
  @description of `compute_pi_dichotomous()` (line 20) names the first and second
  derivatives; it also returns d3Pi. Fix: name the four columns and the third derivative.
- **Docs** Help pages without @return: `compute_likelihood_dichotomous()` (line 194),
  `compute_eap_dichotomous()` (223), `compute_eap_se_dichotomous()` (269). Without a formula:
  `compute_pi_dichotomous()` (the 4PL curve), `compute_eap_dichotomous()` and
  `compute_eap_se_dichotomous()` (the quadrature ratios). Fix: add them.

### [cat_eap_ggrm.R](working_examples/cat_eap_ggrm.R)

- **Docs** EXAMPLE 1, lines 379, 381, 383, 385, 387: they call `eap_se_ggrm()`, which does not
  exist, so each line stops with "could not find function". Fix: `compute_eap_se_ggrm()`.
- **Docs** Help pages without @return and without a formula: `compute_likelihood_ggrm()`
  (line 248), `compute_eap_ggrm()` (277), `compute_eap_se_ggrm()` (323). Fix: add them.
- **Not checked** Line 348 (only items 2 and 5 fit the sliders of the GRM tab) and the
  shinyapps.io links in the EXAMPLES header of all six model files: no network here.

### [cat_eap_grm.R](working_examples/cat_eap_grm.R)

- **Docs** Help pages without @return and without a formula: `compute_likelihood_grm()`
  (line 244), `compute_eap_grm()` (275), `compute_eap_se_grm()` (323). Fix: add them.

### [cat_eap_nrm.R](working_examples/cat_eap_nrm.R)

- **Docs** Help pages without @return and without a formula: `compute_likelihood_nrm()`
  (line 292), `compute_eap_nrm()` (329), `compute_eap_se_nrm()` (380). Fix: add them.

### [cat_eap_pcm.R](working_examples/cat_eap_pcm.R)

- **Docs** `compute_pi_pcm()`, lines 20-22 and 61-63: the help says it returns the first
  derivatives (Pi and dPi), but it also returns d2Pi and d3Pi, which with D = 1.702 are too small
  by D^2 and D^3 (2.897 and 4.930), not only by D as the note says for dPi.
  `compute_ii_pcm()`, line 138: @return lists only Ii, but it also returns dIi and d2Ii. Fix:
  list them and their D scaling.
- **Docs** Help pages without @return and without a formula: `compute_likelihood_pcm()`
  (line 243), `compute_eap_pcm()` (278), `compute_eap_se_pcm()` (325). Fix: add them.

### [cat_eap_rsm.R](working_examples/cat_eap_rsm.R)

- **Calculation** `compute_pi_rsm()`, lines 71-73, and `compute_ii_rsm()`: with D other than 1
  the derivatives leave D out (`gamma*v` instead of `gamma*D*v`), as catR does: with D = 1.702,
  help bank, theta = 0.3, item 1 gets dPi(cat0) -0.0152 against -0.0259 by finite differences,
  and Ii 0.136 against 0.395 (a factor D^2 = 2.897). Item choice and EAP do not change. The PCM
  file says this in its help; this file does not. Fix: multiply by D, or copy the PCM note
  (your call).
- **Failure** `compute_next_item_rsm()`, lines 177-179: with `randomesque` 0 or 0.5, `k` is below
  1, `top` holds one item, and `sample(top, 1)` draws from `1:top`: at theta = 0 on the help
  bank, 200 calls gave items 1, 2, 3, 4 (54, 51, 39, 56 times) instead of item 4 (catR, and the
  other five files). Fix: `k<-max(1,min(floor(randomesque),length(available)))` and
  `top[sample.int(k,1)]`, as in the other files.
- **Docs** `compute_next_item_rsm()`, lines 157-159: the note says the most informative item is
  the one whose lambdaj is closest to theta. That holds only for thresholds symmetric around 0:
  with deltas 1, 2, 3, 4 and lambdas 0 and -2.5, at theta = 0 item 1 (closest) has information
  0.304 and item 2 has 0.924; the function and catR pick item 2. Fix: say the curves are shifted
  copies, so the choice depends only on theta - lambdaj, peaking near lambdaj + mean(delta).
- **Docs** Help pages without @return and without a formula: `compute_likelihood_rsm()`
  (line 206), `compute_eap_rsm()` (234), `compute_eap_se_rsm()` (279). Fix: add them.

### [CLASS.R](working_examples/CLASS.R)

- **Docs** line 1: the code comes from J. Christopher Bare's blog post (linked), but no license
  is given. Fix: check the post's terms and add the author and license, or keep the file out of
  the public repository (your call).

### [FUNCTIONS_NLP.R](working_examples/FUNCTIONS_NLP.R)

- **Calculation** `compute_cllsa()`, line 239: `mcs` is the mean of the whole `multicos()` matrix,
  so the diagonal 1s (each word with itself) count, and the term vectors `lsar$dk` are not scaled
  by the singular values. With the example's `dimcalc_raw()` the rows of `dk` are orthonormal, so
  every pair of distinct words has cosine 0 and `mcs` is just 1 / (number of words): the example
  gives 0.5 for the dog-and-cat documents and 1 for the pasta ones, though "dog" and "cat" always
  occur together (cosine 1 with `dk %*% diag(sk)`). Fix: use `lsar$dk %*% diag(lsar$sk)` as
  `tvectors` and average only `mc[upper.tri(mc)]`; update the @note (lines 189-190), which
  recommends `dimcalc_raw()`.
- **Output** `tag_pos_df()`, line 143: `gsub("[[:punct:]]", "", ...)` turns `PRP$` into `PRP`
  and `WP$` into `WP`, so possessive pronouns are counted as personal pronouns. "I like my dog
  and she likes her cat." has PRP 2 and PRP$ 2; the function reports PRP 4. Fix: remove only
  tags that are all punctuation, for example `tags[grepl("[[:alnum:]]", tags)]` (your call).
- **Docs** `remove_misspelled()`, lines 49-50: the @note tells users to call
  `future::plan(future::sequential)` afterwards, but line 58 already does that on exit; it also
  replaces any plan the user had set before the call. Fix: drop the advice from the note and
  restore the user's plan with `oplan <- future::plan(future::multisession)` and
  `on.exit(future::plan(oplan))` (lines 57-58).

### [GLM_ANOVA_PLOT_DOSNOW.R](working_examples/GLM_ANOVA_PLOT_DOSNOW.R)

- **Failure** `plot_oneway()`, line 61: calls `wrapper()`, which exists neither here nor in rwf;
  every call stops: `plot_oneway(df = mtcars, dv = 2, iv = 9)` gives 'could not find function
  "wrapper"'. Fix: use `str_wrap(..., width = width)`, as the package version does.
- **Docs** lines 1-378: `plot_oneway()`, `plot_interaction()` and `plot_oneway_diagnostics()` are
  old doSNOW copies of the functions in `GLM_ANOVA_PLOT.R`, with `@export` tags; sourcing the
  file masks the package versions. Fix: delete the file or mark it as an old note (your call).

### [HRV_Beats.R](working_examples/HRV_Beats.R)

- **Failure** lines 5, 60, 87 and 197-198: the data (`beats2`, `beats`, `100.csv`) come from
  `/home/dimitrios/Dropbox (Psycholate)/dimitrios/Working/PROJECTS/juul/data/`, which is on no
  disk of this machine (the old Dropbox copy on `/mnt/WD4` has only `archive/juul.zip`, without
  them), so line 5 stops with "cannot open file". The script runs on stand-ins: the RHRV
  tutorial's `example.beats` and MIT-BIH record 100 from PhysioNet, converted to CSV in mV. Fix:
  point the paths at those public files, or restore your data (your call).
- **Failure** line 14: `CalculateEmbeddingDim(numberPoints = 5000, timeLag = 1000,
  maxEmbeddingDim = 15)` can't work with any record: the embedding is built from `numberPoints`
  RR values only, and 15 dimensions at lag 1000 need more than 14,000 of them, so it stops with
  "subscript out of bounds". Fix: lower `timeLag` (line 261 uses 100) or raise `numberPoints`
  above 15 times the lag (your call).
- **Failure** lines 41, 42, 288, 289 and 294: `ggplot()` is called, but the script never loads
  ggplot2 and `library(RHRV)` doesn't attach it, so each line stops with 'could not find function
  "ggplot"'. With ggplot2 loaded they run, but warn "Use of `HRD$DATA` is discouraged". Fix:
  `library(ggplot2)` after line 1, and `aes(x = TIME, y = DATA, colour = TYPE)`.
- **Failure** lines 44-55: the list of RHRV `Calculate*()` functions stops at every line. Line 44
  (`CalculateApEn()`) stops with "attempt to select less than one element in integerOneIndex",
  and lines 45-46 with "There are no non-linear analysis structures! Create some using
  CreateNonLinearAnalysis()". Line 47 replaces `hrv.data` with the embedding dimension (a
  number), so lines 48-55 stop with "$ operator is invalid for atomic vectors"; lines 54 and 55
  would do the same with the spectrogram matrix and the time lag. Even after
  `CreateNonLinearAnalysis()`, 7 of the 10 other calls stop with their default arguments on
  RHRV's example beats, and `CalculateApEn()`, `CalculateFracDim()` and
  `CalculateRfromCorrelation()` are deprecated. Fix: comment the block out as a list of
  functions, or replace it with the nonlinear analysis of lines 128-155 (your call).
- **Failure** lines 233 and 291: `cairo_pdf()` writes into `OUTPUT/PLOTS`, which the script
  doesn't create, so in any other working directory it stops with "unable to start device
  'cairo_pdf'". Fix: `dir.create("OUTPUT/PLOTS", recursive = TRUE, showWarnings = FALSE)` before
  line 233.
- **Failure** lines 246 and 252: line 246 writes the peaks to `peaks.csv` (a header and five
  columns), but line 252 loads a file named `peaks`, and `LoadBeatAscii()` reads one column of
  beat times in seconds. It stops with "cannot open file 'peaks'", and the RHRV calls after it
  (lines 253-272) stop too. Fix: after line 246, `write.table(peaks$si0.0027777.sec, "peaks",
  row.names = FALSE, col.names = FALSE)`.
- **Output** lines 107-121: the results are labeled "Apnea mean" and "Normal mean", as in the RHRV
  tutorial's apnea example, though the episodes here are Before, During and After. Line 108
  prints the mean heart rate outside Before as "Apnea mean", and lines 117 and 121 print mean ULF
  power under the same labels. Fix: name the measure, tag and side in each label, for example
  "Mean HR outside Before: ".
- **Docs** much of the file, and lines 84-181 almost line by line, follows the tutorial "Getting
  started with RHRV" (García, Otero, Vila, Méndez, Rodríguez-Liñares and Lado, 2014,
  <http://rhrv.r-forge.r-project.org/tutorial/tutorial.pdf>), with no credit. The tutorial states
  no license (RHRV itself is GPL-2). `nonlinearHB.beats` and `example2.beats` (lines 125 and 160)
  are the tutorial's files from the same folder. Fix: credit the tutorial and its authors in a
  comment and say where the two beats files come from; for the license, ask the authors or keep
  the file out of the public repository (your call).
- **Warning** line 2: `rm(hrv.data)` runs before `hrv.data` exists, so a fresh session warns
  "object 'hrv.data' not found". Fix: `if (exists("hrv.data")) rm(hrv.data)`, or drop the line,
  since line 3 overwrites `hrv.data` (your call).
- **Warning** lines 10, 12, 257 and 259 pass `verbose = TRUE`, and lines 67, 72, 93, 96, 102 and
  103 pass `Tag =`. RHRV 5.0.0 warns "verbose: deprecated argument. Using SetVerbose() instead."
  and "Tag: deprecated argument. Using Tags instead." Fix: drop `verbose = TRUE` (lines 4 and 251
  already call `SetVerbose()`) and write `Tags =` on those six lines.

### [hyperparameter_tuning.R](working_examples/hyperparameter_tuning.R)

- **Calculation** lines 52, 71, 82, 99, 106, 126, 134 and 163: caret's `xgbLinear` (6.0-94 and
  7.1-0) passes only `lambda` and `alpha` to xgboost: no `eta` and no `booster = "gblinear"`.
  With caret 7.1-0 and xgboost 3.2.1.1 the models are tree boosters (`gbtree`, eta 0.3), and eta
  0.001, 0.01, 1 and 100 give identical predictions. So the five searches tune an eta that
  changes nothing (PSO ended at eta 1000), and "Linear" in the plot titles is wrong. Fix (your
  call): pass `booster = "gblinear"` to every `train()` and drop eta from the searches, or use a
  copy of `caret::getModelInfo("xgbLinear", regex = FALSE)$xgbLinear` whose `fit` adds
  `booster = "gblinear"` and `eta = param$eta`, as `method = <copy>`.
- **Failure** lines 91-95: `GA::ga(parallel = n_cores)` forks its workers after line 29
  registered the socket cluster and after the main process ran xgboost (the final fits of lines
  52 and 71). In the forked workers `train()` sends its resamples over the parent's cluster
  connections, and xgboost hangs in a fork whose parent has used several OpenMP threads. On 2
  cores the search stops with 'task 1 failed - "error reading from connection"' or hangs.
  Afterwards the cluster is broken and foreach runs sequentially; lines 97-100, 168-180, 217-221
  and 250 fail, and line 222 keeps the Random Search RMSE, MAE and R-squared, so the test table
  (lines 243-249) shows them again as the Genetic Algorithm row. `allowParallel = FALSE` with
  `nthread = 1` still hung, because caret builds the xgb.DMatrix and predicts with xgboost's
  default threads. Fix: `parallel = FALSE`; caret then spreads each evaluation's resamples over
  the cluster (checked: the whole script then runs, 46 s on 2 cores).
- **Output** lines 100, 127, 128 and 164: `stringr::str_remove_all(Sys.time(), pattern = ":")`
  gives file names with a space and fractional seconds, such as "GA_XGBoost_Linear_model_2026-12-24
  123318.027309.rds". Fix: `format(Sys.time(), "%Y%m%d_%H%M%S")`.
- **Output** lines 109-118: `set.seed(1)` doesn't make the Differential Evolution search repeat.
  With `parallelType=1`, DEoptim evaluates in new worker processes, where caret draws its folds
  from unseeded random streams. Two runs of the script gave a DE test R-squared of 0.8604 and
  0.8082, while the other four searches repeated exactly. Fix: `parallelType=0` (checked: two
  runs with the same seed then match).
- **Output** lines 214-215 and 241-242: the plot titles read "Random Seach" and "Particle Swarm
  Optimisation". Fix: "Random Search" and "Particle Swarm Optimization", as in the tables (lines
  175 and 245).
- **Docs** line 43: "partioning" should read "partitioning", and the comment describes the split
  on line 34, not the `trainControl()` lines under it. Fix: correct the spelling and move the
  comment above line 34.
- **Warning** lines 52, 71, 82, 99, 106, 126, 134 and 163: `silent=1` is not an xgboost parameter
  any more, and xgboost 3.2.1.1 prints 'Parameters: { "silent" } are not used.' for every fit
  (hundreds of times per run). Fix: `verbosity = 0` (checked: no message).
- **Warning** lines 59, 61 and 63: `geom_line(size=1)` warns "Using `size` aesthetic for lines was
  deprecated in ggplot2 3.4.0". Fix: `linewidth = 1`.
- **Code** lines 6, 14, 16 and 19: readr, GGally, broom and tictoc are loaded but not used (the
  times use `Sys.time()`). Fix: drop the four `library()` calls (your call).
- **Code** lines 28 and 111-118: xgboost starts one OpenMP thread per core (32 here) in every
  worker, so the cluster's workers and DEoptim's (one per core each) oversubscribe the machine.
  On 2 workers the grid search took 23.4 s, and 2.9 s with `OMP_NUM_THREADS=1`. Fix:
  `Sys.setenv(OMP_NUM_THREADS = 1)` before `makeCluster()` (line 28); DEoptim's workers inherit
  it too.
- **Code** line 28: the cluster is never stopped, so its workers (one per core) stay until R
  exits. Fix: `stopCluster(cluster)` at the end.

### [ICD10.R](working_examples/ICD10.R)

- **Output** lines 25, 33 and 35: the maps leave out Alaska and Hawaii, which have data (Alaska's
  63.7 in 2017 is the 7th highest of 51), because `map_data("state")` has only the lower 48
  states and DC. The title and legend also say "AADR" without explaining that it is the
  age-adjusted death rate per 100,000. Fix: say both in a caption and the legend title, or draw
  all 50 states, for example with the usmap package (your call).

### [MLR.R](working_examples/MLR.R)

- **Warning** lines 19 and 103: `as.formula()` gets a character vector of length 2, and R 4.6
  warns "Using formula(x) is deprecated when x is a character vector of length > 1". Fix:
  `reformulate(names(essay_feat)[9:length(essay_feat)], response = "total")` and
  `reformulate(names(df)[2:length(df)], response = predictor)`, which give the same formulas.
- **Warning** lines 28, 41-45, 47, 85, 89-93, 95, 112, 115-119 and 121: mlr 2.19.4, the newest
  version on CRAN, calls `xgboost::xgb.train()` the old way, and xgboost 3.2 warns three times at
  every fit, inside `tuneParams()` too: "Argument 'objective' is only for custom objectives",
  "Parameter 'watchlist' has been renamed to 'evals'" and "Passed invalid function arguments:
  eval_metric, booster, eta, ...", all "will become an error in a future version". mlr is retired
  (its README points to mlr3), so a later xgboost will stop the script. Fix: move the script to
  mlr3 with mlr3learners and mlr3tuning, or tune with xgboost directly (your call).
- **Warning** lines 30-38 and 53: the tuning set has no `requires`, so the dart parameters
  (`sample_type`, `normalize_type`, `rate_drop`, `skip_drop`) are drawn for every booster, and
  `gamma` and `max_depth` for gblinear too; at every fit with booster gbtree or gblinear xgboost
  prints "Parameters: { "gamma", "max_depth", "normalize_type", ... } are not used". Line 53 also
  passes the tuned `nrounds` inside `params`, where `xgb.train()` ignores it (line 55 sets 100).
  Fix: `requires = quote(booster == "dart")` on the four dart parameters and
  `requires = quote(booster != "gblinear")` on `gamma` and `max_depth`; on line 53,
  `tuned_params$x[names(tuned_params$x) != "nrounds"]`, and `nrounds = tuned_params$x$nrounds` on
  line 55 if the tuned value was meant (your call).
- **Code** lines 72-74: they work around two `k_fold()` failures listed under
  FUNCTIONS_TRAIN_TEST.R (a factor outcome, and a `.` formula): `survived` goes back to 0/1 for
  `k_fold()`, and the formula names every column. Fix: once `k_fold()` handles both, delete lines
  72-74 and give line 75 the formula `survived ~ .` (your call).
- **Not checked**: the data of lines 8-9 (`essay_feat.RD`, `tsr.RD`) are only in `graduace.zip`
  of the old Dropbox archive on the WD4 drive, which is encrypted (AES, needs your password), so
  lines 8-15 did not run and the regression sections (lines 19-60 and 101-125) ran only on
  stand-in data. Fix: extract the two files to `rworking/projects/graduace/data/` and run the
  script.

### [MPLUS.R](working_examples/MPLUS.R)

- **Failure** with Mplus 8.2 GH5 files (140 calls on 16 test models, 110 ran):
  `mplus.get.estimated_means()` with `classidx` (object 'i' not found);
  `mplus.plot.estimated_probabilities()` for one variable and `mplus.plot.timeseries.observed()`
  with `idnum` (object 'yy' not found); `mplus.compute.irt.iic()` (object 'flabels' not found);
  `mplus.plot.irt.icc()` and `mplus.plot.irt.iic()` for all items and `mplus.plot.irt.tic()`
  (subscript out of bounds); `mplus.list.bayesian.predictive.labels()`,
  `mplus.get.bayesian.predictive.pvalue_type()` and both predictive plots (Mplus 8.2 stores the
  labels as datasets, not attributes); the three plausible-value functions (they look for
  `bayesian_data/plausible`, Mplus 8.2 writes `plausible_histogram`);
  `mplus.get.survival.baseline.values()`, `mplus.get.survival.basehazard.values()` and
  `mplus.get.discrete.survival.baseline.values()` without `classnum` (they open
  `estimated_survival` or `basehazard`, Mplus 8.2 writes `estimated_survival1` and `basehazard1`);
  `mplus.plot.sensitivity()` without `zvalue` for an effect with Z values (object 'zvalues' not
  found); `mplus.compute.timeseries.acf()` (`if (true)`, and that branch never fills `ac`);
  `mplus.list.sensitivity.zvalues()` (HDF5 error when a model has no Z values).
  `mplus.plot.irt.tic()` takes `xvar` and `uvar` names only in lower case, `mplus.plot.irt.iic()`
  several `uvar` names only in lower case, and `mplus.list.cluster.idnums()` the cluster name only
  in upper case. The six supporting functions at the end of the file
  (`mplus.get.group.attribute()` and the others) close the GH5 file only when they succeed: after
  a failed call, later calls warn "An open HDF5 file handle exists" and R segfaulted at exit. The
  2024 mplus.R of statmodel.com fixes the means, probabilities, IRT, predictive, continuous
  survival and sensitivity plot failures. Fix: decide with the license item; if the file stays,
  port those fixes with credit and close the files with `on.exit()`, or list the limits in the
  header (your call).
- **Docs** license: MPLUS.R is Thuy Nguyen's mplus.R of 2017-10-17 (Muthen & Muthen), from
  <https://www.statmodel.com/mplus-R/>, and was added to this repository on 2023-11-15 (7c35bbca);
  the repository is public and GPL-3. Nothing allows publishing it: the file, the page (now and
  in 2018) and the Mplus R tutorial state no license; the site has no terms of use (its Terms &
  Conditions cover purchases); the Mplus Single-User License Agreement covers "the copyrighted
  computer program Mplus and the accompanying written materials" and says "Unauthorized copying
  of Mplus and the accompanying written materials is expressly forbidden"; the order pages end
  "Copyright 2026 Muthen & Muthen." Fix: ask Muthen & Muthen for permission; or take the file out
  of the public repository (it stays in the git history); or replace it with lines that download
  MplusPlotsUI.zip from that page and source its mplus.R (that version fails on the individual
  data and time series of Mplus 8.2 files). MplusAutomation (CRAN, LGPL-3) reads GH5 files with
  `readModels(what = "gh5")`, without plots (your call).

### [MSEM.R](working_examples/MSEM.R)

- **Docs** license: Francis L. Huang's code and data state no license: his repository
  <https://github.com/flh3/mcfa> has no LICENSE file, and neither its README, mcfa2.R nor his note
  gives one; his website (francish.netlify.app) is CC BY-NC-SA 4.0, which GPL-3 cannot take.
  MSEM.R holds no copy of his function or data (it downloads them when it runs), but its seven
  lavaan models are those of his note. Fix: ask him for an open license, or keep the file as it
  is, credited (your call).
- **Code** suggestion: lavaan fits two-level CFA from the raw data (`level: 1` and `level: 2`
  blocks with `cluster = "sid"`), as Huang's page notes. On raw.csv it comes close to the Mplus
  results of his note: one between factor, chi-square (17) = 140.15 (Mplus 140.12), RMSEA .043,
  SRMR within .022, between .055; two between factors, chi-square (16) = 86.96 (Mplus 86.93),
  where the manual setup of MSEM.R gives 142.47 and 85.67. Fix: add these two fits at the end of
  MSEM.R for comparison (your call).

### [NLP_PARSE.R](working_examples/NLP_PARSE.R)

- **Failure** line 12: `itunesr::getReviews(756904853, "GB", 1)` stops with "attempt to set an
  attribute on NULL" when Apple's review feed is empty, so nothing after it runs. The feed comes
  and goes: the same request, with "GB" or "gb", gave 50 reviews and a few minutes later none.
  When the feed has reviews, `getReviews()` stops anyway ("replacement has 0 rows, data has 49"),
  because it also reads the feed's XML form for the dates, and that form was empty in 17 of 18
  requests. itunesr has been archived on CRAN since 2020. `paRsing()` and `parse2graph()` work on
  reviews read with jsonlite. Fix: parse a fixed sentence so the script runs offline, or read the
  JSON feed with `jsonlite::fromJSON()` (`$feed$entry$content$label`) and stop with a clear
  message when it has no reviews (your call).
- **Output** line 56: `sub("\\d+", "", V(g)$name)` removes the first digits in a name, not only
  the number that line 35 appends to each word, so numbers in a sentence lose their labels: in "I
  gave it 5 stars in 2024 but version 3.2 crashes." the leaves 5 and 2024 are blank and 3.2 reads
  ".229". Fix: append the number after a separator (`paste0(words, "_",
  seq.int(length(words)))`, and `"TOP_1"` at line 41) and remove only it
  (`sub("_\\d+$", "", V(g)$name)`), together with the Warning fix below, since `parse2graph()`
  must then be restyled as a whole; keep the credit.
- **Warning** line 57: `layout.reingold.tilford` is deprecated since igraph 2.1.0 ("Please use
  `layout_as_tree()` instead"). The script shows no warning because igraph calls it from inside,
  but a later igraph may drop it. Fix: `layout = layout_as_tree`. `parse2graph()` must then be
  restyled as a whole (AGENTS.md), its nested `edgemaker()` and `g()` included; keep the credit.

### [prometheus.R](working_examples/prometheus.R)

- **Not checked**: needs the Prometheus server (line 20); only its reply (the `humidity` series)
  is unchecked.

### [ridge_regression.R](working_examples/ridge_regression.R)

- **Calculation** line 48: the AIC/BIC degrees of freedom use the penalty `lambda` on `X_scaled`.
  But glmnet's ridge at `lambda` is the ridge on `X_scaled` with penalty `(n - 1) * lambda / s_y`,
  where `s_y` is the standard deviation of `y` with divisor n. So df is too high: at lambda 9.11
  the loop uses 4.60 while the fit has 2.28, and `lambda_bic` is 5.21 instead of 3.59
  (`lambda_aic` stays 2.48). Fix: `ld <- (nrow(X_scaled) - 1) * lambdas_to_try[lambda] /
  sqrt(mean((y - mean(y))^2)) * diag(ncol(X_scaled))`.
- **Calculation** `hridge()`, lines 96-110: it fits no intercept, and only `y` is centered, not
  `X`, so at larger lambdas it fits worse than a ridge with an intercept: at lambda 100 R-squared
  is 0.770 against 0.807 with centered `X` (0.868 against 0.869 at the script's lambda 0.001;
  momisc does the same). Fix: center `X` with `scale(X, scale = FALSE)` before `hridge()` (your
  call).
- **Calculation** `hridge()`, lines 101-103: `stats::optim()`'s default Nelder-Mead stops at its
  500-iteration limit (convergence 1) above the minimum of the loss. At lambda 0.001 it reaches a
  loss of 150.6 instead of 148.7, so R-squared is 0.866 instead of 0.868; at lambda 100, 419.4
  instead of 290.2 and 0.723 instead of 0.770. Fix: `method = "BFGS"` in `stats::optim()`, or the
  closed form `solve(crossprod(x) + lambda * diag(weights), crossprod(x, y))`.
- **Output** lines 78-79 and 136-137: the coefficient-path plots draw 10 variables in 6 recycled
  colors, and their legends say `col = 1:6`, so cyl and vs, disp and am, hp and gear, and drat and
  carb share a color and can't be told apart. Fix: give `plot()` and `legend()` the same 10
  colors, such as `col = grDevices::hcl.colors(10, "Dark 3")`.
- **Docs** lines 2-14: the file is Michal Oleszak's tutorial "Regularization: Ridge, Lasso and
  Elastic Net" (DataCamp, 2018; the same code is in understanding_regularization.Rmd of his
  repository <https://github.com/MichalOleszak/blogs>) almost line for line. The banner credits
  both, but only the heteroskedastic ridge part (lines 84-110) has a license: GPL (>= 2), in his
  package momisc. Neither the tutorial nor the blogs repository states a license, DataCamp's terms
  of use allow no copying or republishing unless they expressly allow it, and rwf is public. Fix:
  ask him (or DataCamp) for permission, or rewrite the ridge, lasso and elastic net parts in your
  own code (your call).
- **Warning** lines 149-153: `train()` warns "There were missing values in resampled performance
  measures.": one of its 25 random tuning pairs (alpha 0.95, lambda 6.67) gets a NaN R-squared in
  resampling. The choice, made by RMSE, is unaffected. Fix: none needed; to silence it, give
  `train()` a `tuneGrid` with smaller lambdas (your call).
- **Code** line 19: `library(dplyr)` loads a package that the file no longer uses, since the
  tutorial's pipes became base R. Fix: delete the line (your call).
- **Code** line 45: `betas` is no longer used, since the residuals now come from
  `predict(model, X)`. Fix: delete the line (your call).

### [shap.R](working_examples/shap.R)

- **Output** lines 9-12: `bike.RData` now also has `casual` and `registered`, which add up to `cnt`
  in all 728 rows, `instant` (`days_since_2011` + 1) and `dteday` (728 dates). Line 9 keeps them,
  so the model predicts `cnt` from its own parts: the SHAP summary of line 12 ranks `registered`
  (mean absolute SHAP value 1348) and `casual` (452) first, then `instant` (32), and `bike_x` has
  759 columns, 727 of them `dteday` dummies. Fix:
  `select(bike, -days_since_2011, -cnt, -yr, -casual, -registered, -instant, -dteday)`, which
  leaves 29 columns and ranks `cnt_2d_bfr`, `atemp`, `hum` and `temp` first (your call).
- **Docs** lines 8-11 follow Pablo Casas's `shap_analysis.R` (github.com/pablo14/shap-values, the
  code of his post "How to interpret SHAP values in R"), which has no license, and line 8 loads
  `bike.RData` from Christoph Molnar's interpretable-ml-book repository (its code is MIT; the data
  are the UCI Bike Sharing data of Hadi Fanaee-T, CC BY 4.0), with no credit. Lines 15-16 follow
  the `shap.values()` example of SHAPforxgboost 0.1.x (Yang Liu, Allan Just and Michael Mayer;
  MIT). Fix: credit all three in a comment and keep SHAPforxgboost's MIT notice; for lines 9-11,
  ask Pablo Casas for a license or rewrite them (your call).

### [SOUND.R](working_examples/SOUND.R)

- **Failure** lines 34, 37, 42 and 45: `rgl.viewpoint()` is defunct in rgl 1.3.36 ("Use
  'view3d' instead"). Fix: `view3d()`.
- **Failure** lines 50-52: `degrees` is never defined, and `/file_directory/filename` is a
  placeholder path. Fix: define `degrees` and a real folder, or delete the loop (your call).
- **Not checked**: lines 1-32 were not run.

### [TZOKER.R](working_examples/TZOKER.R)

- **Calculation** lines 69-70: `permutations(45, 5)` counts ordered draws: 146,611,080 rows
  (about 2.9 GB of integers, more while it is built), where a ticket is an unordered set:
  `choose(45, 5)` = 1,221,759 (24,435,180 with the JOKER). Fix: `choose(45, 5)`, or
  `gtools::combinations()` if the list is needed.
- **Failure** lines 2, 34-42 and 55-63: `R/Data/Delimited/TZOKER.csv` is missing, and
  `themeplot`, `colourcode`, `size` and `multiplot()` are never defined (rwf has
  `plot_multiplot()`). Fix: define them or use `theme_bw()`, a color and `plot_multiplot()`.
- **Output** lines 29-34 and 50-55: the plots titled "ΠΕΝΤΑΔΑ" (the five numbers) are drawn from
  `freq` after lines 29 and 50 replaced it with the JOKER counts: 300 fake draws give 20 bars that
  sum to 300 instead of 45 bars that sum to 1,500. Fix: plot the five numbers before overwriting
  `freq`, or use two names (your call).

### [CLIMATE.R](working_examples/illustrations/CLIMATE.R)

- **Calculation** line 555: the sentinel filter `. > 900` also removes every real sea-level
  pressure, which is about 1013 hPa after the division of line 552: 10132 and 09987 both become
  NA, so `slp` is always NA. Fix: test the raw sentinel instead,
  `slp = ifelse(air_pressure == "99999", NA, ...)`, or use `> 2000` for `slp`.
- **Output** line 431: `remove_nc(m, value = -1)` turns months without data (the current year's
  later months, NA from "***" at line 292) into -1 °C, which the heatmap then shows as a cold
  month. Fix: leave them NA (highcharter shows empty cells) (your call).
- **Not checked**: every section reads from the network (NSIDC, NASA GISS, NOAA ISD via rnoaa),
  so the plots and the numbers in the caption of line 309 were not checked.

### [COLOR PALETTES.R](working_examples/illustrations/COLOR%20PALETTES.R)

- **Docs**: the script is Earl F. Glynn's ColorChart.R (Stowers Institute, 2004-2005), and it has
  never had a license: not on its page, in the script, in his 2013 copy at
  github.com/EarlGlynn/colorchart or in his R-help post. The terms of use of the Stowers
  Institute's website forbid copying and publishing its content. Without a license, a public
  repository needs his permission to share it. The color chart page of the vignettes repository
  has the same script. Fix: ask him for a license (for example in an issue on
  github.com/EarlGlynn/colorchart), write a color chart of your own instead, or keep the file out
  of the public repository (your call). If the file goes, its line in the Acknowledgments of both
  READMEs goes too.

## How to check

- Change no code while checking. Work in a scratch folder with a copy of the package: copy
  `rwf/DESCRIPTION`, `rwf/NAMESPACE`, `rwf/data`, `rwf/tests` and `rwf/man` there, and the
  top-level `.R` files of `working_functions` into its `R/`. Then
  `roxygen2::roxygenise(".", roclets = c("rd", "namespace"))` in the copy rebuilds the help
  pages and NAMESPACE from today's code.
- Start each script with `library(ggplot2)`,
  `pkgload::load_all("<copy>", export_all = TRUE, quiet = TRUE)` and `future::plan("sequential")`:
  this loads every function, internal ones too, and the `df_*` data sets. Run one R process at a
  time: `timeout 900 Rscript script.R` (R 4.6.2 at `/usr/bin/Rscript`). On Windows run
  `"C:/Program Files/R/R-4.6.2/bin/Rscript.exe" script.R`; there `Rscript -e` runs only the
  first line.
- Keep data small and never pass `parallel = TRUE`. Some functions start one worker per core by
  themselves: the three plot functions of GLM_ANOVA_PLOT.R and `plot_scatterplot()` above 4 pairs
  per core, and `simulate_cfa_fit()`. To test those branches, mock `parallel::detectCores()` to 1
  with `testthat::with_mocked_bindings(..., .package = "parallel")`, and close the graphics
  devices between calls. Train xgboost models with `params = list(nthread = 1)`.
- Open a null device first (`pdf(NULL)`), since many plot functions always print. Plots recorded
  under `pdf()` or Rscript's default device are empty unless `dev.control("enable")` runs first.
  Count the pages of a PDF with `pdftools::pdf_info()` (or `pdfinfo`) and look at them with
  `pdftools::pdf_render_page()` (or `pdftoppm`).
- Help-page examples: `tools::Rd2ex("<copy>/man/<topic>.Rd", ex, commentDontrun = TRUE)`, then
  `source(ex, echo = TRUE)`. One test file: `devtools::test("<copy>", filter = "^<FILE>$")`. To
  check a fix, delete its `skip("rwf bug: ...")` line in the copy. The tests run the reports
  inside `quietly()`, so catch warnings and messages with `withCallingHandlers()`. Package
  checks: `R CMD build --no-build-vignettes --no-manual <copy>`, then
  `_R_CHECK_FORCE_SUGGESTS_=false R CMD check --no-manual rwf_0.1.0.tar.gz`.
- Articles call `library(rwf)`, which may be older than `working_functions`: extract their chunks
  with `knitr::purl()` and run them on the copy.
- Files outside the package (`IRR/`, `OTHER/`, `ENVIRONMENT/`, `working_examples/`) are
  `source()`d in a fresh session. IRR/ needs all four files, and each cat_eap model file needs
  `cat_eap_common.R` first. Run a script one expression at a time with
  `parse(file, keep.source = TRUE)` and `tryCatch()`, so that one failing line doesn't hide the
  next. Skip the lines that need the network, missing files or packages, and the parallel
  searches (hyperparameter_tuning.R, `compute_cllsa()` and `tag_pos_df()` start one worker per
  core).
- Excel: read the values with `openxlsx::read.xlsx()` and the formatting with
  `openxlsx::loadWorkbook()` (`$styleObjects`, `$worksheets[[i]]$conditionalFormatting`).
  `soffice --headless --convert-to csv file.xlsx` writes the values as they are shown.
- Compare with another package or the published formula. Installed: psych, lavaan, mirt, car,
  effectsize, rstatix, DescTools, pROC, irr, thurstonianIRT, coin, e1071, lsr, emmeans, ez,
  sjstats, MASS, boot, lme4, nlme, xgboost, caret, hunspell, forecast, GPArotation, catR, tm,
  openNLP, nortest, pwr, RHRV, semTools, irrCAC, WRS2, MBESS, ltm, eRm, TAM, rhdf5, pdftools,
  rstan and Mplus 8.2 (`mplus` on the PATH, /opt/mplus/8.2).
- psych's parallel analysis and `psych::alpha(n.iter = )` simulate with `mclapply()` on Linux and
  macOS: set `RNGkind("L'Ecuyer-CMRG")` before `set.seed()` to repeat their results.
