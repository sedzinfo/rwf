# TODO

## Package

- **`rwf/rwf/R` is behind `working_functions`**: the restyle of 2026-12-12 (7c8a839) is only
  in `working_functions`. Run `generate_package.R`, then rebuild the site.
- **Test leftovers**: `rwf/rwf/tests/testthat/testthat-problems.rds` is tracked, and
  `_snaps/` is an empty folder. testthat never reads them, and `.Rbuildignore` doesn't leave
  them out of the tarball.
- **CI** (`.github/workflows/r.yml`): Ubuntu only, and no `workflow_dispatch`.
- The `Title` in DESCRIPTION is not in title case. No `NEWS.md`.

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
