# Plot trees for xgboost::xgb.train

Uses
[`xgboost::xgb.plot.multi.trees`](https://rdrr.io/pkg/xgboost/man/xgb.plot.multi.trees.html)
to draw the trees of an xgboost model combined into one diagram (keeping
the 10 most important features) and saves it as a self-contained
`<file>.html` in the working directory. Works with xgboost 3 and with
older versions.

## Usage

``` r
plot_trees_xgboost(model, train, file = "xgboost")
```

## Arguments

- model:

  object from xgboost::xgb.train

- train:

  Train dataset; its column names label the features. With xgboost 3
  they are used only when the model itself has no feature names and the
  number of columns matches the number of model features.

- file:

  output filename

## Value

Called for its side effect of writing `<file>.html`; returns the value
of
[`htmlwidgets::saveWidget`](https://rdrr.io/pkg/htmlwidgets/man/saveWidget.html)
invisibly.

## Examples

``` r
infert_formula <- formula(case ~ education + spontaneous + induced)
boston_formula <- formula(medv ~ crim + zn + indus + chas + nox + rm + age +
  dis + rad + tax + ptratio + black + lstat)
train_test_classification <- k_fold(df = infert, model_formula = infert_formula)
#> Fold Cases: 1 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
#> Fold Cases: 2 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
#> Fold Cases: 3 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
#> Fold Cases: 4 Train: 224 Test: 24 Total: 248 Unique Train: 224 Unique Test: 24 
#> Fold Cases: 5 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
#> Fold Cases: 6 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
#> Fold Cases: 7 Train: 224 Test: 24 Total: 248 Unique Train: 224 Unique Test: 24 
#> Fold Cases: 8 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
#> Fold Cases: 9 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
#> Fold Cases: 10 Train: 223 Test: 25 Total: 248 Unique Train: 223 Unique Test: 25 
train_test_regression <- k_fold(df = MASS::Boston, model_formula = boston_formula)
#> Fold Cases: 1 Train: 455 Test: 51 Total: 506 Unique Train: 455 Unique Test: 51 
#> Fold Cases: 2 Train: 455 Test: 51 Total: 506 Unique Train: 455 Unique Test: 51 
#> Fold Cases: 3 Train: 456 Test: 50 Total: 506 Unique Train: 456 Unique Test: 50 
#> Fold Cases: 4 Train: 455 Test: 51 Total: 506 Unique Train: 455 Unique Test: 51 
#> Fold Cases: 5 Train: 456 Test: 50 Total: 506 Unique Train: 456 Unique Test: 50 
#> Fold Cases: 6 Train: 455 Test: 51 Total: 506 Unique Train: 455 Unique Test: 51 
#> Fold Cases: 7 Train: 456 Test: 50 Total: 506 Unique Train: 456 Unique Test: 50 
#> Fold Cases: 8 Train: 455 Test: 51 Total: 506 Unique Train: 455 Unique Test: 51 
#> Fold Cases: 9 Train: 456 Test: 50 Total: 506 Unique Train: 456 Unique Test: 50 
#> Fold Cases: 10 Train: 455 Test: 51 Total: 506 Unique Train: 455 Unique Test: 51 
xgb_classification <- xgboost::xgb.train(
  data = train_test_classification$xgb$f1$train,
  watchlist = train_test_classification$xgb$f1$watchlist,
  eta = .1,
  nthread = 8,
  nround = 20,
  objective = "binary:logistic"
)
#> Warning: Passed invalid function arguments: eta, nthread. These should be passed as a list to argument 'params'. Conversion from argument to 'params' entry will be done automatically, but this behavior will become an error in a future version.
#> Warning: Parameter 'watchlist' has been renamed to 'evals'. This warning will become an error in a future version.
#> Warning: Argument 'objective' is only for custom objectives. For built-in objectives, pass the objective under 'params'. This warning will become an error in a future version.
#> [1]  train-logloss:0.619019  test-logloss:0.630670 
#> [2]  train-logloss:0.602749  test-logloss:0.634285 
#> [3]  train-logloss:0.588981  test-logloss:0.637716 
#> [4]  train-logloss:0.577298  test-logloss:0.641837 
#> [5]  train-logloss:0.567337  test-logloss:0.646605 
#> [6]  train-logloss:0.558820  test-logloss:0.651732 
#> [7]  train-logloss:0.551521  test-logloss:0.657095 
#> [8]  train-logloss:0.545254  test-logloss:0.662592 
#> [9]  train-logloss:0.539849  test-logloss:0.668262 
#> [10] train-logloss:0.535150  test-logloss:0.673974 
#> [11] train-logloss:0.531061  test-logloss:0.680023 
#> [12] train-logloss:0.527480  test-logloss:0.685570 
#> [13] train-logloss:0.524355  test-logloss:0.691035 
#> [14] train-logloss:0.521610  test-logloss:0.696342 
#> [15] train-logloss:0.519091  test-logloss:0.700743 
#> [16] train-logloss:0.516864  test-logloss:0.705072 
#> [17] train-logloss:0.514884  test-logloss:0.709310 
#> [18] train-logloss:0.513132  test-logloss:0.713440 
#> [19] train-logloss:0.511570  test-logloss:0.717364 
#> [20] train-logloss:0.510182  test-logloss:0.721270 
xgb_regression <- xgboost::xgb.train(
  data = train_test_regression$xgb$f1$train,
  watchlist = train_test_regression$xgb$f1$watchlist,
  eta = .3,
  nthread = 8,
  nround = 20
)
#> Warning: Passed invalid function arguments: eta, nthread. These should be passed as a list to argument 'params'. Conversion from argument to 'params' entry will be done automatically, but this behavior will become an error in a future version.
#> Warning: Parameter 'watchlist' has been renamed to 'evals'. This warning will become an error in a future version.
#> [1]  train-rmse:6.750049 test-rmse:7.581764 
#> [2]  train-rmse:5.103212 test-rmse:5.768808 
#> [3]  train-rmse:3.946658 test-rmse:4.563984 
#> [4]  train-rmse:3.124086 test-rmse:3.809011 
#> [5]  train-rmse:2.510834 test-rmse:3.236092 
#> [6]  train-rmse:2.064738 test-rmse:2.970711 
#> [7]  train-rmse:1.721453 test-rmse:2.847443 
#> [8]  train-rmse:1.494603 test-rmse:2.734092 
#> [9]  train-rmse:1.291290 test-rmse:2.686179 
#> [10] train-rmse:1.172139 test-rmse:2.658406 
#> [11] train-rmse:1.068707 test-rmse:2.637839 
#> [12] train-rmse:0.989944 test-rmse:2.636519 
#> [13] train-rmse:0.907192 test-rmse:2.637598 
#> [14] train-rmse:0.817124 test-rmse:2.619947 
#> [15] train-rmse:0.779937 test-rmse:2.603074 
#> [16] train-rmse:0.735878 test-rmse:2.590058 
#> [17] train-rmse:0.680616 test-rmse:2.586516 
#> [18] train-rmse:0.646376 test-rmse:2.584424 
#> [19] train-rmse:0.599441 test-rmse:2.574058 
#> [20] train-rmse:0.547203 test-rmse:2.568671 
# xgboost::xgb.plot.multi.trees(model=xgb_classification,features_keep=2)
# plot_trees_xgboost(model=xgb_classification,
#                    train=train_test_classification$xgb$f1,
#                    file=file.path(tempdir(),"Classification"))
# plot_trees_xgboost(model=xgb_regression,
#                    train=train_test_regression$xgb$f1,
#                    file=file.path(tempdir(),"Regression"))
```
