# Train test sampling

Splits a data frame into train, test and validation sets for model
evaluation, and prepares the matching xgboost data objects.

## Usage

``` r
k_sample(df, model_formula, k = 1)
```

## Arguments

- df:

  Dataframe containing the dataset to be split.

- model_formula:

  Model formula specifying the predictors and outcome variable.

- k:

  Integer. Number of folds (random groups of rows); each fold is split
  into its own train, test and validation sets. Defaults to 1 (one split
  of the whole data frame).

## Value

list with

- f:

  the samples: `index` (the row numbers of `train`, `test` and
  `validation`), `train`, `test`, `validation`, `x_test`, `y_test`,
  `x_validation` and `y_validation`, each a list with one element per
  fold (`fold1`, `fold2`, ...)

- index:

  the fold of each row

- model_formula:

  the model formula

- variables:

  names of the variables in the model formula

- predictors:

  names of the predictors

- outcome:

  name of the outcome

- xgb:

  xgboost data for each fold: `train`, `test` and `validation` DMatrix
  objects, `evals`, `watchlist`, `ytrain`, `ytest` and `yvalidation`

## Details

The rows are randomly assigned to `k` folds of (nearly) equal size.
Within each fold the rows are shuffled and split into a train set (half
of the fold), a test set (a quarter) and a validation set (the remaining
quarter). With `k = 1` the whole data frame forms one such split. This
is not k-fold cross-validation: the folds do not rotate, and each fold's
sets come only from that fold's rows.

The function prepares data objects for xgboost model training and
evaluation, including train, test, and validation datasets and xgboost
DMatrix objects.

## Examples

``` r
# Example with the 'infert' dataset
infert_formula <- formula(case ~ education + spontaneous + induced)
result <- k_sample(df = infert, k = 10, model_formula = infert_formula)
#> Fold Cases: 1 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
#> Fold Cases: 2 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
#> Fold Cases: 3 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
#> Fold Cases: 4 Train: 12 Test: 6 Validation: 6 Total: 24 Unique Train: 12 Unique Test: 6 Unique Validation: 6 
#> Fold Cases: 5 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
#> Fold Cases: 6 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
#> Fold Cases: 7 Train: 12 Test: 6 Validation: 6 Total: 24 Unique Train: 12 Unique Test: 6 Unique Validation: 6 
#> Fold Cases: 8 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
#> Fold Cases: 9 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 
#> Fold Cases: 10 Train: 12 Test: 6 Validation: 7 Total: 25 Unique Train: 12 Unique Test: 6 Unique Validation: 7 

# Example with the 'mtcars' dataset
model_formula <- formula(mpg ~ cyl + disp + hp + drat + wt + qsec + vs + am + gear + carb)
result <- k_sample(df = mtcars, k = 10, model_formula = model_formula)
#> Fold Cases: 1 Train: 2 Test: 1 Validation: 1 Total: 4 Unique Train: 2 Unique Test: 1 Unique Validation: 1 
#> Fold Cases: 2 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
#> Fold Cases: 3 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
#> Fold Cases: 4 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
#> Fold Cases: 5 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
#> Fold Cases: 6 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
#> Fold Cases: 7 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
#> Fold Cases: 8 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
#> Fold Cases: 9 Train: 1 Test: 1 Validation: 1 Total: 3 Unique Train: 1 Unique Test: 1 Unique Validation: 1 
#> Fold Cases: 10 Train: 2 Test: 1 Validation: 1 Total: 4 Unique Train: 2 Unique Test: 1 Unique Validation: 1 
```
