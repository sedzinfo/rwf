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
#> [1]  train-logloss:0.620232  test-logloss:0.626207 
#> [2]  train-logloss:0.604934  test-logloss:0.626685 
#> [3]  train-logloss:0.591994  test-logloss:0.628479 
#> [4]  train-logloss:0.581074  test-logloss:0.630836 
#> [5]  train-logloss:0.571815  test-logloss:0.632749 
#> [6]  train-logloss:0.563941  test-logloss:0.635058 
#> [7]  train-logloss:0.557232  test-logloss:0.637660 
#> [8]  train-logloss:0.551323  test-logloss:0.640503 
#> [9]  train-logloss:0.546237  test-logloss:0.643463 
#> [10] train-logloss:0.541855  test-logloss:0.646489 
#> [11] train-logloss:0.538077  test-logloss:0.650015 
#> [12] train-logloss:0.534815  test-logloss:0.653015 
#> [13] train-logloss:0.531998  test-logloss:0.655979 
#> [14] train-logloss:0.529564  test-logloss:0.658885 
#> [15] train-logloss:0.527460  test-logloss:0.661715 
#> [16] train-logloss:0.525640  test-logloss:0.664456 
#> [17] train-logloss:0.524048  test-logloss:0.667719 
#> [18] train-logloss:0.522664  test-logloss:0.670171 
#> [19] train-logloss:0.521478  test-logloss:0.672533 
#> [20] train-logloss:0.520416  test-logloss:0.675279 
xgb_regression <- xgboost::xgb.train(
  data = train_test_regression$xgb$f1$train,
  watchlist = train_test_regression$xgb$f1$watchlist,
  eta = .3,
  nthread = 8,
  nround = 20
)
#> Warning: Passed invalid function arguments: eta, nthread. These should be passed as a list to argument 'params'. Conversion from argument to 'params' entry will be done automatically, but this behavior will become an error in a future version.
#> Warning: Parameter 'watchlist' has been renamed to 'evals'. This warning will become an error in a future version.
#> [1]  train-rmse:6.799453 test-rmse:7.192728 
#> [2]  train-rmse:5.146473 test-rmse:5.577780 
#> [3]  train-rmse:3.956004 test-rmse:4.478034 
#> [4]  train-rmse:3.094232 test-rmse:3.949402 
#> [5]  train-rmse:2.515570 test-rmse:3.635890 
#> [6]  train-rmse:2.073310 test-rmse:3.516317 
#> [7]  train-rmse:1.764972 test-rmse:3.346646 
#> [8]  train-rmse:1.516872 test-rmse:3.145553 
#> [9]  train-rmse:1.346731 test-rmse:3.077972 
#> [10] train-rmse:1.196429 test-rmse:3.054576 
#> [11] train-rmse:1.106009 test-rmse:3.030274 
#> [12] train-rmse:1.019220 test-rmse:3.000457 
#> [13] train-rmse:0.950982 test-rmse:2.975096 
#> [14] train-rmse:0.907211 test-rmse:2.986047 
#> [15] train-rmse:0.847805 test-rmse:3.019113 
#> [16] train-rmse:0.774774 test-rmse:2.983501 
#> [17] train-rmse:0.725854 test-rmse:2.948619 
#> [18] train-rmse:0.690719 test-rmse:2.973858 
#> [19] train-rmse:0.654495 test-rmse:2.954213 
#> [20] train-rmse:0.629798 test-rmse:2.947597 
# xgboost::xgb.plot.multi.trees(model=xgb_classification,features_keep=2)
# plot_trees_xgboost(model=xgb_classification,
#                    train=train_test_classification$xgb$f1,
#                    file=file.path(tempdir(),"Classification"))
# plot_trees_xgboost(model=xgb_regression,
#                    train=train_test_regression$xgb$f1,
#                    file=file.path(tempdir(),"Regression"))
```
