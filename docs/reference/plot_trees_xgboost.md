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
#> [1]  train-logloss:0.624985  test-logloss:0.611445 
#> [2]  train-logloss:0.613624  test-logloss:0.597721 
#> [3]  train-logloss:0.604076  test-logloss:0.585969 
#> [4]  train-logloss:0.596022  test-logloss:0.575852 
#> [5]  train-logloss:0.589209  test-logloss:0.567102 
#> [6]  train-logloss:0.583435  test-logloss:0.559506 
#> [7]  train-logloss:0.578532  test-logloss:0.552889 
#> [8]  train-logloss:0.574365  test-logloss:0.547107 
#> [9]  train-logloss:0.570818  test-logloss:0.542042 
#> [10] train-logloss:0.567798  test-logloss:0.537595 
#> [11] train-logloss:0.564453  test-logloss:0.531838 
#> [12] train-logloss:0.561555  test-logloss:0.526626 
#> [13] train-logloss:0.559039  test-logloss:0.521917 
#> [14] train-logloss:0.556838  test-logloss:0.516168 
#> [15] train-logloss:0.554907  test-logloss:0.512332 
#> [16] train-logloss:0.553207  test-logloss:0.507522 
#> [17] train-logloss:0.551700  test-logloss:0.503103 
#> [18] train-logloss:0.550376  test-logloss:0.499032 
#> [19] train-logloss:0.549200  test-logloss:0.495280 
#> [20] train-logloss:0.548164  test-logloss:0.492854 
xgb_regression <- xgboost::xgb.train(
  data = train_test_regression$xgb$f1$train,
  watchlist = train_test_regression$xgb$f1$watchlist,
  eta = .3,
  nthread = 8,
  nround = 20
)
#> Warning: Passed invalid function arguments: eta, nthread. These should be passed as a list to argument 'params'. Conversion from argument to 'params' entry will be done automatically, but this behavior will become an error in a future version.
#> Warning: Parameter 'watchlist' has been renamed to 'evals'. This warning will become an error in a future version.
#> [1]  train-rmse:6.902904 test-rmse:6.068925 
#> [2]  train-rmse:5.202952 test-rmse:4.736800 
#> [3]  train-rmse:4.010086 test-rmse:3.900373 
#> [4]  train-rmse:3.136182 test-rmse:3.383686 
#> [5]  train-rmse:2.530804 test-rmse:3.163671 
#> [6]  train-rmse:2.062673 test-rmse:2.927875 
#> [7]  train-rmse:1.704702 test-rmse:2.769968 
#> [8]  train-rmse:1.464288 test-rmse:2.668417 
#> [9]  train-rmse:1.285944 test-rmse:2.645345 
#> [10] train-rmse:1.161525 test-rmse:2.621884 
#> [11] train-rmse:1.059830 test-rmse:2.591692 
#> [12] train-rmse:0.976452 test-rmse:2.567655 
#> [13] train-rmse:0.913317 test-rmse:2.561622 
#> [14] train-rmse:0.852563 test-rmse:2.540556 
#> [15] train-rmse:0.779709 test-rmse:2.496115 
#> [16] train-rmse:0.748530 test-rmse:2.487178 
#> [17] train-rmse:0.701617 test-rmse:2.474804 
#> [18] train-rmse:0.669313 test-rmse:2.462853 
#> [19] train-rmse:0.627343 test-rmse:2.475253 
#> [20] train-rmse:0.600362 test-rmse:2.470632 
# xgboost::xgb.plot.multi.trees(model=xgb_classification,features_keep=2)
# plot_trees_xgboost(model=xgb_classification,
#                    train=train_test_classification$xgb$f1,
#                    file=file.path(tempdir(),"Classification"))
# plot_trees_xgboost(model=xgb_regression,
#                    train=train_test_regression$xgb$f1,
#                    file=file.path(tempdir(),"Regression"))
```
